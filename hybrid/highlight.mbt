///|
/// Configuration for context-window snippet extraction and match highlighting.
#derive(Eq, Debug)
pub(all) struct HighlightConfig {
  max_chars : Int32
  open_tag : String
  close_tag : String
  ellipsis : String
}

///|
pub fn HighlightConfig::default() -> HighlightConfig {
  { max_chars: 160, open_tag: "<mark>", close_tag: "</mark>", ellipsis: "...", }
}

///|
pub fn HighlightConfig::new(
  max_chars~ : Int32 = 160,
  open_tag~ : String = "<mark>",
  close_tag~ : String = "</mark>",
  ellipsis~ : String = "...",
) -> HighlightConfig {
  { max_chars, open_tag, close_tag, ellipsis, }
}

///|
fn merge_spans(spans : Array[(Int32, Int32)]) -> Array[(Int32, Int32)] {
  if spans.is_empty() {
    return []
  }
  spans.sort_by(fn(a, b) { if a.0 != b.0 { a.0 - b.0 } else { a.1 - b.1 } })
  let merged : Array[(Int32, Int32)] = [spans[0]]
  for i = 1; i < spans.length(); i = i + 1 {
    let cur = spans[i]
    let last_idx = merged.length() - 1
    let last = merged[last_idx]
    if cur.0 <= last.1 {
      let new_end = if cur.1 > last.1 { cur.1 } else { last.1 }
      merged[last_idx] = (last.0, new_end)
    } else {
      merged.push(cur)
    }
  }
  merged
}

///|
fn is_boundary_char(c : Char) -> Bool {
  c == ' ' ||
  c == '\t' ||
  c == '\n' ||
  c == '\r' ||
  c == '，' ||
  c == '。' ||
  c == ',' ||
  c == '.'
}

///|
fn slice_chars(chars : Array[Char], start : Int32, end : Int32) -> String {
  let sb = StringBuilder()
  let lo = if start < 0 { 0 } else { start }
  let hi = if end > chars.length() { chars.length() } else { end }
  for i = lo; i < hi; i = i + 1 {
    sb.write_char(chars[i])
  }
  sb.to_string()
}

///|
/// Extract a best-matching context snippet from `text` and wrap all matched
/// token spans (English stemmed forms + overlapping CJK unigrams/bigrams merged
/// seamlessly) with `config.open_tag` / `config.close_tag`.
pub fn highlight_snippet(
  text : String,
  query_terms : Array[String],
  tokenizer~ : @tokenizer.Tokenizer = @tokenizer.Tokenizer::new(),
  config~ : HighlightConfig = HighlightConfig::default(),
) -> String {
  let chars = text.to_array()
  let n = chars.length()
  if n == 0 {
    return ""
  }
  let max_c = if config.max_chars < 20 { 20 } else { config.max_chars }

  // Build normalized query term lookup set
  let target_terms : Map[String, Bool] = Map([])
  for raw in query_terms {
    let norm_raw = raw.trim().to_owned().to_lower()
    if norm_raw.length() > 0 {
      target_terms.set(norm_raw, true)
    }
    for t in tokenizer.terms(raw) {
      target_terms.set(t, true)
    }
  }

  let raw_spans : Array[(Int32, Int32)] = []
  if !target_terms.is_empty() {
    let doc_tokens = tokenizer.tokenize(text)
    for tok in doc_tokens {
      if target_terms.get(tok.text) is Some(_) {
        if tok.start_offset >= 0 &&
          tok.end_offset <= n &&
          tok.start_offset < tok.end_offset {
          raw_spans.push((tok.start_offset, tok.end_offset))
        }
      }
    }
  }

  let spans = merge_spans(raw_spans)
  if spans.is_empty() {
    if n <= max_c {
      return text
    }
    let mut end = max_c
    while end > max_c / 2 && !is_boundary_char(chars[end - 1]) {
      end -= 1
    }
    if end <= max_c / 2 {
      end = max_c
    }
    return slice_chars(chars, 0, end).trim().to_owned() + config.ellipsis
  }

  // Choose the highest-density window of length `max_c` anchored near matched spans
  let mut win_start = 0
  let mut win_end = n
  if n > max_c {
    let mut best_count = -1
    let mut best_start = 0
    for s in spans {
      let cand_start_raw = s.0 - max_c / 4
      let cand_start = if cand_start_raw < 0 {
        0
      } else if cand_start_raw + max_c > n {
        n - max_c
      } else {
        cand_start_raw
      }
      let cand_end = cand_start + max_c
      let mut cnt = 0
      for sp in spans {
        if sp.0 >= cand_start && sp.1 <= cand_end {
          cnt += 1
        }
      }
      if cnt > best_count {
        best_count = cnt
        best_start = cand_start
      }
    }
    win_start = best_start
    win_end = if best_start + max_c > n { n } else { best_start + max_c }
    // Softly snap left edge forward past partial word unless it clips a highlighted span
    if win_start > 0 {
      let first_span_in = spans[0].0
      let mut s_adj = win_start
      let limit_adj = if win_start + 16 < first_span_in {
        win_start + 16
      } else {
        first_span_in
      }
      while s_adj < limit_adj && !is_boundary_char(chars[s_adj]) {
        s_adj += 1
      }
      if s_adj < limit_adj && is_boundary_char(chars[s_adj]) {
        win_start = s_adj + 1
      }
    }
  }

  let sb = StringBuilder()
  if win_start > 0 {
    sb.write_string(config.ellipsis)
  }
  let mut cursor = win_start
  for sp in spans {
    if sp.1 <= win_start || sp.0 >= win_end {
      continue
    }
    let lo = if sp.0 < win_start { win_start } else { sp.0 }
    let hi = if sp.1 > win_end { win_end } else { sp.1 }
    if lo > cursor {
      sb.write_string(slice_chars(chars, cursor, lo))
    }
    sb.write_string(config.open_tag)
    sb.write_string(slice_chars(chars, lo, hi))
    sb.write_string(config.close_tag)
    cursor = hi
  }
  if cursor < win_end {
    sb.write_string(slice_chars(chars, cursor, win_end))
  }
  if win_end < n {
    sb.write_string(config.ellipsis)
  }
  sb.to_string()
}
