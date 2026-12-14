///|
/// Decay curve shapes for numeric and date-based relevance reranking.
#derive(Eq, Debug)
pub(all) enum DecayCurve {
  /// Smooth exponential drop-off: `exp(ln(decay) * (dist / scale))`.
  Exponential
  /// Bell-shaped Gaussian drop-off: `exp(ln(decay) * (dist / scale)^2)`.
  Gaussian
  /// Piecewise linear drop-off reaching 0 beyond `scale / (1 - decay)`:
  /// `max(0, 1 - (1 - decay) * (dist / scale))`.
  Linear
}

///|
/// Configuration for numeric or ISO-8601 date decay reranking.
///
/// - `origin`: Reference point with decay factor `1.0` (e.g., current year `2026.0`,
///   or epoch day from `parse_iso_date_days("2026-12-14")`).
/// - `scale`: Distance from `origin ± offset` at which the decay factor equals `decay`.
/// - `offset`: Grace window around `origin` where decay factor stays `1.0` (default `0.0`).
/// - `decay`: Factor value at distance `offset + scale`, typically `0.5` (half-life).
/// - `weight`: Blending strength in `[0.0, 1.0]`. Final multiplier is
///   `(1.0 - weight) + weight * factor` (`0.0` = no-op, `1.0` = pure multiplicative decay).
/// - `missing_factor`: Fallback factor in `[0.0, 1.0]` when a document lacks the field
///   or its metadata value cannot be parsed as a number or ISO-8601 date.
#derive(Eq, Debug)
pub(all) struct DecayConfig {
  curve : DecayCurve
  origin : Double
  scale : Double
  offset : Double
  decay : Double
  weight : Double
  missing_factor : Double
}

///|
fn clamp_unit(x : Double) -> Double {
  if x < 0.0 {
    0.0
  } else if x > 1.0 {
    1.0
  } else {
    x
  }
}

///|
/// Construct a sanitized `DecayConfig`.
pub fn DecayConfig::new(
  curve~ : DecayCurve = Exponential,
  origin~ : Double,
  scale~ : Double,
  offset~ : Double = 0.0,
  decay~ : Double = 0.5,
  weight~ : Double = 0.5,
  missing_factor~ : Double = 0.5,
) -> DecayConfig {
  let eff_scale = if scale <= 0.0 { 1.0 } else { scale }
  let eff_offset = if offset < 0.0 { 0.0 } else { offset }
  let eff_decay = match curve {
    Linear =>
      if decay < 0.0 {
        0.0
      } else if decay >= 1.0 {
        0.999999
      } else {
        decay
      }
    Exponential | Gaussian =>
      if decay <= 1.0e-9 {
        1.0e-9
      } else if decay >= 1.0 {
        0.999999
      } else {
        decay
      }
  }
  {
    curve,
    origin,
    scale: eff_scale,
    offset: eff_offset,
    decay: eff_decay,
    weight: clamp_unit(weight),
    missing_factor: clamp_unit(missing_factor),
  }
}

///|
/// Convenience constructor for exponential decay reranking.
pub fn DecayConfig::exponential(
  origin~ : Double,
  scale~ : Double,
  offset~ : Double = 0.0,
  decay~ : Double = 0.5,
  weight~ : Double = 0.5,
  missing_factor~ : Double = 0.5,
) -> DecayConfig {
  DecayConfig::new(
    curve=Exponential,
    origin~,
    scale~,
    offset~,
    decay~,
    weight~,
    missing_factor~,
  )
}

///|
/// Convenience constructor for Gaussian decay reranking.
pub fn DecayConfig::gaussian(
  origin~ : Double,
  scale~ : Double,
  offset~ : Double = 0.0,
  decay~ : Double = 0.5,
  weight~ : Double = 0.5,
  missing_factor~ : Double = 0.5,
) -> DecayConfig {
  DecayConfig::new(
    curve=Gaussian,
    origin~,
    scale~,
    offset~,
    decay~,
    weight~,
    missing_factor~,
  )
}

///|
/// Convenience constructor for linear decay reranking.
pub fn DecayConfig::linear(
  origin~ : Double,
  scale~ : Double,
  offset~ : Double = 0.0,
  decay~ : Double = 0.5,
  weight~ : Double = 0.5,
  missing_factor~ : Double = 0.5,
) -> DecayConfig {
  DecayConfig::new(
    curve=Linear,
    origin~,
    scale~,
    offset~,
    decay~,
    weight~,
    missing_factor~,
  )
}

///|
fn parse_fixed_uint(chars : Array[Char], start : Int32, len : Int32) -> Int32? {
  if start < 0 || len <= 0 || start + len > chars.length() {
    return None
  }
  let mut acc = 0
  for i = 0; i < len; i = i + 1 {
    let c = chars[start + i]
    if !c.is_ascii_digit() {
      return None
    }
    acc = acc * 10 + (c.to_int() - '0'.to_int())
  }
  Some(acc)
}

///|
fn is_leap_year(year : Int32) -> Bool {
  (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
}

///|
fn days_in_month(year : Int32, month : Int32) -> Int32 {
  if month == 2 {
    if is_leap_year(year) {
      29
    } else {
      28
    }
  } else if month == 4 || month == 6 || month == 9 || month == 11 {
    30
  } else if month >= 1 && month <= 12 {
    31
  } else {
    0
  }
}

///|
/// Parse an ISO-8601 date (`YYYY-MM-DD`, optionally followed by `T...` or ` ...`)
/// into proleptic Gregorian days since Unix epoch (`1970-01-01` -> `0.0`).
/// Validates leap years and calendar day bounds.
pub fn parse_iso_date_days(raw : String) -> Double? {
  let trimmed = raw.trim().to_owned()
  let chars = trimmed.to_array()
  if chars.length() < 10 || chars[4] != '-' || chars[7] != '-' {
    return None
  }
  if chars.length() > 10 {
    let sep = chars[10]
    if sep != 'T' && sep != 't' && sep != ' ' {
      return None
    }
  }
  let year = match parse_fixed_uint(chars, 0, 4) {
    Some(y) => y
    None => return None
  }
  let month = match parse_fixed_uint(chars, 5, 2) {
    Some(m) => m
    None => return None
  }
  let day = match parse_fixed_uint(chars, 8, 2) {
    Some(d) => d
    None => return None
  }
  if month < 1 || month > 12 {
    return None
  }
  let max_day = days_in_month(year, month)
  if day < 1 || day > max_day {
    return None
  }
  // Howard Hinnant's civil-from-days algorithm (proleptic Gregorian, 1970-01-01 = 0)
  let y_adj = if month <= 2 { year - 1 } else { year }
  let era = if y_adj >= 0 { y_adj / 400 } else { (y_adj - 399) / 400 }
  let yoe = y_adj - era * 400
  let m_adj = if month > 2 { month - 3 } else { month + 9 }
  let doy = (153 * m_adj + 2) / 5 + day - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  let epoch_days = era * 146097 + doe - 719468
  Some(epoch_days.to_double())
}

///|
/// Parse a metadata string for decay scoring: tries signed decimal number first
/// (e.g. `"2026"`, `"4.8"`, `"-12.5"`), then falls back to ISO-8601 date days
/// (`"2026-12-14"` or `"2026-12-14T08:30:00Z"`).
pub fn parse_decay_value(raw : String) -> Double? {
  match parse_signed_double(raw) {
    Some(v) => Some(v)
    None => parse_iso_date_days(raw)
  }
}

///|
/// Compute the raw decay factor in `[0.0, 1.0]` for a numeric or epoch-day `value`.
pub fn compute_decay_factor(value : Double, config : DecayConfig) -> Double {
  let scale = if config.scale <= 0.0 { 1.0 } else { config.scale }
  let offset = if config.offset < 0.0 { 0.0 } else { config.offset }
  let diff = if value >= config.origin {
    value - config.origin
  } else {
    config.origin - value
  }
  let dist = if diff > offset { diff - offset } else { 0.0 }
  if dist <= 0.0 {
    return 1.0
  }
  let ratio = dist / scale
  let raw = match config.curve {
    Exponential => {
      let d = if config.decay <= 1.0e-9 {
        1.0e-9
      } else if config.decay >= 1.0 {
        0.999999
      } else {
        config.decay
      }
      @math.exp(@math.ln(d) * ratio)
    }
    Gaussian => {
      let d = if config.decay <= 1.0e-9 {
        1.0e-9
      } else if config.decay >= 1.0 {
        0.999999
      } else {
        config.decay
      }
      @math.exp(@math.ln(d) * ratio * ratio)
    }
    Linear => {
      let d = if config.decay < 0.0 {
        0.0
      } else if config.decay >= 1.0 {
        0.999999
      } else {
        config.decay
      }
      1.0 - (1.0 - d) * ratio
    }
  }
  clamp_unit(raw)
}

///|
/// Re-score and deterministically re-sort `hits` by applying a numeric or ISO-date
/// decay function over metadata field `key`.
///
/// Each hit's score becomes `hit.score * ((1.0 - weight) + weight * factor)`.
pub fn apply_decay(
  hits : Array[HybridHit],
  docs : Map[String, @inverted.Document],
  key : String,
  config : DecayConfig,
) -> Array[HybridHit] {
  if hits.is_empty() {
    return []
  }
  let w = clamp_unit(config.weight)
  let mf = clamp_unit(config.missing_factor)
  let out : Array[HybridHit] = []
  for h in hits {
    let factor = match docs.get(h.doc_id) {
      None => mf
      Some(doc) =>
        match lookup_field(doc, key) {
          None => mf
          Some(raw) =>
            match parse_decay_value(raw) {
              Some(v) => compute_decay_factor(v, config)
              None => mf
            }
        }
    }
    let multiplier = 1.0 - w + w * factor
    out.push({
      doc_id: h.doc_id,
      score: h.score * multiplier,
      lexical_score: h.lexical_score,
      vector_score: h.vector_score,
      lexical_rank: h.lexical_rank,
      vector_rank: h.vector_rank,
      matched_terms: h.matched_terms,
      snippet: h.snippet,
    })
  }
  out.sort_by(fn(a, b) {
    if a.score > b.score {
      -1
    } else if a.score < b.score {
      1
    } else {
      lex_compare(a.doc_id, b.doc_id)
    }
  })
  out
}
