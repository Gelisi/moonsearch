///|
/// A single token-level spelling correction suggested from corpus vocabulary.
#derive(Eq, Debug)
pub(all) struct SpellCorrection {
  original : String
  suggestion : String
  distance : Int32
  doc_freq : Int32
}

///|
/// Full "Did You Mean?" query spelling suggestion computed against live corpus terms.
#derive(Eq, Debug)
pub(all) struct SpellSuggestion {
  original_query : String
  suggested_query : String
  corrections : Array[SpellCorrection]
}

///|
fn has_ascii_letter(s : String) -> Bool {
  for c in s {
    if c.is_ascii_alphabetic() {
      return true
    }
  }
  false
}

///|
fn first_char_or_zero(s : String) -> Int32 {
  let arr = s.to_array()
  if arr.is_empty() {
    0
  } else {
    arr[0].to_int()
  }
}

///|
fn extract_surface_words(text : String, seen : Map[String, Bool]) -> Unit {
  let sb = StringBuilder()
  let flush = fn() -> Unit {
    let w = sb.to_string()
    sb.reset()
    if w.length() >= 3 && has_ascii_letter(w) {
      seen.set(w.to_lower(), true)
    }
  }
  for c in text {
    if @tokenizer.is_word_char(c) {
      sb.write_char(c)
    } else if sb.to_string().length() > 0 {
      flush()
    }
  }
  if sb.to_string().length() > 0 {
    flush()
  }
}

///|
fn build_surface_vocab_df(index : InvertedIndex) -> Map[String, Int32] {
  let df : Map[String, Int32] = Map([])
  for opt_doc in index.docs {
    match opt_doc {
      None => ()
      Some(doc) => {
        let seen : Map[String, Bool] = Map([])
        extract_surface_words(doc.title, seen)
        extract_surface_words(doc.body, seen)
        for tag in doc.tags {
          extract_surface_words(tag, seen)
        }
        for w, _ in seen {
          df.set(w, df.get(w).unwrap_or(0) + 1)
        }
      }
    }
  }
  df
}

///|
fn is_better_candidate(
  cand : String,
  cand_dist : Int32,
  cand_df : Int32,
  cand_same_first : Bool,
  cand_len_diff : Int32,
  best : String,
  best_dist : Int32,
  best_df : Int32,
  best_same_first : Bool,
  best_len_diff : Int32,
) -> Bool {
  if cand_dist != best_dist {
    return cand_dist < best_dist
  }
  if cand_df != best_df {
    return cand_df > best_df
  }
  if cand_same_first != best_same_first {
    return cand_same_first
  }
  if cand_len_diff != best_len_diff {
    return cand_len_diff < best_len_diff
  }
  cand.compare(best) < 0
}

///|
/// Suggest corpus-grounded spelling corrections ("Did You Mean?") for misspelled
/// query words using bounded Damerau-Levenshtein distance and surface document frequency.
///
/// Returns `None` if the index is empty, all query words already match the corpus,
/// or no candidate exists within `max_edits`.
pub fn InvertedIndex::suggest_correction(
  self : InvertedIndex,
  query : String,
  max_edits~ : Int32 = 2,
) -> SpellSuggestion? {
  if self.live_docs == 0 || max_edits <= 0 {
    return None
  }
  let surface_df = build_surface_vocab_df(self)
  if surface_df.is_empty() {
    return None
  }

  let out_sb = StringBuilder()
  let corrections : Array[SpellCorrection] = []
  let chars = query.to_array()
  let n = chars.length()
  let mut i = 0

  while i < n {
    if !@tokenizer.is_word_char(chars[i]) {
      out_sb.write_char(chars[i])
      i += 1
      continue
    }

    let word_sb = StringBuilder()
    while i < n && @tokenizer.is_word_char(chars[i]) {
      word_sb.write_char(chars[i])
      i += 1
    }
    let orig = word_sb.to_string()
    let lower = orig.to_lower()

    if lower.length() < 3 || !has_ascii_letter(lower) {
      out_sb.write_string(orig)
      continue
    }

    // Already present as exact surface word
    if surface_df.get(lower) is Some(_) {
      out_sb.write_string(orig)
      continue
    }

    // Stopword or stemmed form already matches live postings
    let analyzed = self.tokenizer.terms(lower)
    if analyzed.is_empty() {
      out_sb.write_string(orig)
      continue
    }
    let mut matched_live = false
    for t in analyzed {
      if self.live_df(t) > 0 {
        matched_live = true
        break
      }
    }
    if matched_live {
      out_sb.write_string(orig)
      continue
    }

    let eff_max = if lower.length() <= 4 && max_edits > 1 {
      1
    } else {
      max_edits
    }
    let lower_first = first_char_or_zero(lower)
    let mut found = false
    let mut best_word = ""
    let mut best_dist = eff_max + 1
    let mut best_df = 0
    let mut best_same_first = false
    let mut best_len_diff = 999

    for cand, cdf in surface_df {
      match fuzzy_distance_bounded(lower, cand, eff_max) {
        None => ()
        Some(dist) => {
          if dist <= 0 {
            continue
          }
          let same_first = first_char_or_zero(cand) == lower_first
          let ld = lower.length() - cand.length()
          let abs_ld = if ld < 0 { -ld } else { ld }
          if !found ||
            is_better_candidate(
              cand, dist, cdf, same_first, abs_ld, best_word, best_dist, best_df,
              best_same_first, best_len_diff,
            ) {
            found = true
            best_word = cand
            best_dist = dist
            best_df = cdf
            best_same_first = same_first
            best_len_diff = abs_ld
          }
        }
      }
    }

    if found {
      out_sb.write_string(best_word)
      corrections.push({
        original: orig,
        suggestion: best_word,
        distance: best_dist,
        doc_freq: best_df,
      })
    } else {
      out_sb.write_string(orig)
    }
  }

  if corrections.is_empty() {
    None
  } else {
    Some({
      original_query: query,
      suggested_query: out_sb.to_string(),
      corrections,
    })
  }
}
