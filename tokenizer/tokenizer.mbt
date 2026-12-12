///|
/// A single analyzed token with its logical term position and character offsets
/// in the original source text.
#derive(Eq, Debug)
pub struct Token {
  text : String
  position : Int32
  start_offset : Int32
  end_offset : Int32
  is_cjk : Bool
}

///|
/// Configuration for the bilingual CJK + English text analyzer.
#derive(Eq, Debug)
pub(all) struct TokenizerConfig {
  lowercase : Bool
  stem_english : Bool
  remove_stopwords : Bool
  cjk_bigrams : Bool
  cjk_unigrams : Bool
  min_token_len : Int32
  max_token_len : Int32
  custom_stopwords : Array[String]
  cjk_dict : CjkDict?
}

///|
/// Create the default bilingual tokenizer configuration:
/// - ASCII lowercasing enabled
/// - English Porter stemming enabled
/// - English & Chinese stopword removal enabled
/// - CJK unigrams + sliding bigrams enabled for high recall & precision
pub fn TokenizerConfig::default() -> TokenizerConfig {
  {
    lowercase: true,
    stem_english: true,
    remove_stopwords: true,
    cjk_bigrams: true,
    cjk_unigrams: true,
    min_token_len: 1,
    max_token_len: 64,
    custom_stopwords: [],
    cjk_dict: None,
  }
}

///|
/// Strict configuration suitable for exact/phrase analysis without stemming or stopword removal.
pub fn TokenizerConfig::exact() -> TokenizerConfig {
  {
    lowercase: true,
    stem_english: false,
    remove_stopwords: false,
    cjk_bigrams: true,
    cjk_unigrams: true,
    min_token_len: 1,
    max_token_len: 64,
    custom_stopwords: [],
    cjk_dict: None,
  }
}

///|
/// Bilingual configuration powered by `CjkDict` bidirectional maximum-matching
/// Chinese word segmentation (defaults to `CjkDict::default_tech()`).
/// Set `keep_unigrams=true` for multi-granularity indexing (dictionary word + constituent chars).
pub fn TokenizerConfig::bilingual_dict(
  dict~ : CjkDict = CjkDict::default_tech(),
  keep_unigrams~ : Bool = false,
) -> TokenizerConfig {
  {
    lowercase: true,
    stem_english: true,
    remove_stopwords: true,
    cjk_bigrams: false,
    cjk_unigrams: keep_unigrams,
    min_token_len: 1,
    max_token_len: 64,
    custom_stopwords: [],
    cjk_dict: Some(dict),
  }
}

///|
/// Check whether a Unicode code point lies in CJK Unified Ideographs / Extension A / Compatibility blocks.
pub fn is_cjk_char(c : Char) -> Bool {
  let code = c.to_int()
  (code >= 0x4E00 && code <= 0x9FFF) ||
  (code >= 0x3400 && code <= 0x4DBF) ||
  (code >= 0xF900 && code <= 0xFAFF) ||
  (code >= 0x3040 && code <= 0x30FF) || // Hiragana & Katakana
  (code >= 0xAC00 && code <= 0xD7AF) // Hangul syllables
}

///|
/// Check whether a character can form part of an ASCII/Latin alphanumeric word.
pub fn is_word_char(c : Char) -> Bool {
  c.is_ascii_alphabetic() || c.is_ascii_digit() || c == '_'
}

///|
fn is_custom_stopword(word : String, list : Array[String]) -> Bool {
  for w in list {
    if w == word {
      return true
    }
  }
  false
}

///|
fn normalize_ascii_char(c : Char, lowercase : Bool) -> Char {
  if lowercase && c.is_ascii_uppercase() {
    c.to_ascii_lowercase()
  } else {
    c
  }
}

///|
/// Stateful bilingual text analyzer with cached custom stopword lookup.
pub struct Tokenizer {
  config : TokenizerConfig
}

///|
pub fn Tokenizer::new(
  config~ : TokenizerConfig = TokenizerConfig::default(),
) -> Tokenizer {
  { config, }
}

///|
/// Tokenize a string into analyzed `Token` values with exact positions and character offsets.
pub fn Tokenizer::tokenize(self : Tokenizer, text : String) -> Array[Token] {
  let chars = text.to_array()
  let n = chars.length()
  let tokens : Array[Token] = []
  let mut pos = 0
  let mut i = 0

  while i < n {
    let c = chars[i]
    if is_cjk_char(c) {
      // Collect contiguous CJK run
      let run_start = i
      while i < n && is_cjk_char(chars[i]) {
        i += 1
      }
      let run_len = i - run_start

      match self.config.cjk_dict {
        Some(dict) => {
          let segs = dict.segment_bidirectional_chars(chars, run_start, run_len)
          for seg in segs {
            let (word, s_off, e_off) = seg
            let mut emitted_at_pos = false
            let skip = self.config.remove_stopwords &&
              (
                is_chinese_stopword(word) ||
                is_custom_stopword(word, self.config.custom_stopwords)
              )
            if !skip {
              tokens.push({
                text: word,
                position: pos,
                start_offset: s_off,
                end_offset: e_off,
                is_cjk: true,
              })
              emitted_at_pos = true
            }
            if self.config.cjk_unigrams && e_off - s_off > 1 {
              for ch_idx = s_off; ch_idx < e_off; ch_idx = ch_idx + 1 {
                let uni = chars[ch_idx].to_string()
                let skip_u = self.config.remove_stopwords &&
                  (
                    is_chinese_stopword(uni) ||
                    is_custom_stopword(uni, self.config.custom_stopwords)
                  )
                if !skip_u {
                  tokens.push({
                    text: uni,
                    position: pos,
                    start_offset: ch_idx,
                    end_offset: ch_idx + 1,
                    is_cjk: true,
                  })
                  emitted_at_pos = true
                }
              }
            }
            if emitted_at_pos {
              pos += 1
            }
          }
        }
        None =>
          // Emit CJK unigrams and sliding bigrams aligned by logical position
          for k = 0; k < run_len; k = k + 1 {
            let ch_idx = run_start + k
            let uni = chars[ch_idx].to_string()
            let mut emitted_at_pos = false

            if self.config.cjk_unigrams {
              let skip = self.config.remove_stopwords &&
                (
                  is_chinese_stopword(uni) ||
                  is_custom_stopword(uni, self.config.custom_stopwords)
                )
              if !skip {
                tokens.push({
                  text: uni,
                  position: pos,
                  start_offset: ch_idx,
                  end_offset: ch_idx + 1,
                  is_cjk: true,
                })
                emitted_at_pos = true
              }
            }

            if self.config.cjk_bigrams && k + 1 < run_len {
              let sb = StringBuilder()
              sb.write_char(chars[ch_idx])
              sb.write_char(chars[ch_idx + 1])
              let bi = sb.to_string()
              let skip_bi = self.config.remove_stopwords &&
                (
                  is_chinese_stopword(bi) ||
                  is_custom_stopword(bi, self.config.custom_stopwords)
                )
              if !skip_bi {
                tokens.push({
                  text: bi,
                  position: pos,
                  start_offset: ch_idx,
                  end_offset: ch_idx + 2,
                  is_cjk: true,
                })
                emitted_at_pos = true
              }
            }

            if emitted_at_pos {
              pos += 1
            }
          }
      }
    } else if is_word_char(c) {
      let start = i
      let sb = StringBuilder()
      while i < n && is_word_char(chars[i]) {
        sb.write_char(normalize_ascii_char(chars[i], self.config.lowercase))
        i += 1
      }
      let raw = sb.to_string()
      let raw_len = raw.length()
      if raw_len >= self.config.min_token_len &&
        raw_len <= self.config.max_token_len {
        let skip = self.config.remove_stopwords &&
          (
            is_english_stopword(raw) ||
            is_custom_stopword(raw, self.config.custom_stopwords)
          )
        if !skip {
          let final_term = if self.config.stem_english {
            stem_english(raw)
          } else {
            raw
          }
          if final_term.length() >= self.config.min_token_len {
            tokens.push({
              text: final_term,
              position: pos,
              start_offset: start,
              end_offset: i,
              is_cjk: false,
            })
            pos += 1
          }
        }
      }
    } else {
      i += 1
    }
  }

  tokens
}

///|
/// Convenience helper returning only the normalized term strings.
pub fn Tokenizer::terms(self : Tokenizer, text : String) -> Array[String] {
  let toks = self.tokenize(text)
  let out : Array[String] = []
  for t in toks {
    out.push(t.text)
  }
  out
}

///|
/// Convenience helper returning deduplicated term frequency counts.
pub fn Tokenizer::term_frequencies(
  self : Tokenizer,
  text : String,
) -> Map[String, Int32] {
  let freqs : Map[String, Int32] = Map([])
  for t in self.tokenize(text) {
    let prev = freqs.get(t.text).unwrap_or(0)
    freqs.set(t.text, prev + 1)
  }
  freqs
}
