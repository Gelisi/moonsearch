///|
/// Deterministic, zero-dependency bilingual (English + CJK) dense text embedder
/// using signed feature hashing (Weinberger et al., 2009) over:
/// 1. Analyzed lexical tokens (Porter-stemmed EN + CJK unigrams/bigrams)
/// 2. Subword ASCII character trigrams (for typo & morphological resilience)
/// 3. L2 unit normalization so Cosine similarity maps directly to dot product.
pub struct HashEmbedder {
  dim : Int32
  tokenizer : @tokenizer.Tokenizer
}

///|
pub fn HashEmbedder::new(
  dim? : Int32 = 128,
  tokenizer? : @tokenizer.Tokenizer = @tokenizer.Tokenizer::new(),
) -> HashEmbedder {
  let eff_dim = if dim < 16 { 16 } else { dim }
  { dim: eff_dim, tokenizer }
}

///|
fn fnv1a_64(s : String, salt : UInt64) -> UInt64 {
  let mut h : UInt64 = 14695981039346656037UL ^ salt
  for c in s {
    let code = c.to_int().to_uint64()
    h = (h ^ (code & 0xFFUL)) * 1099511628211UL
    let hi = (code >> 8) & 0xFFUL
    if hi != 0UL {
      h = (h ^ hi) * 1099511628211UL
    }
  }
  h
}

///|
fn add_hashed_feature(
  vec : Array[Double],
  dim : Int32,
  feature : String,
  weight : Double,
) -> Unit {
  let h1 = fnv1a_64(feature, 0xA5A5A5A5A5A5A5A5UL)
  let h2 = fnv1a_64(feature, 0x5A5A5A5A5A5A5A5AUL)
  let bucket = (h1 % dim.to_uint64()).to_int()
  let sign = if (h2 & 1UL) == 0UL { 1.0 } else { -1.0 }
  vec[bucket] += sign * weight
}

///|
fn accumulate_text_features(
  embedder : HashEmbedder,
  vec : Array[Double],
  text : String,
  field_weight : Double,
) -> Unit {
  let tokens = embedder.tokenizer.tokenize(text)
  for tok in tokens {
    let t = tok.text
    let base_w = if tok.is_cjk {
      if t.length() >= 2 {
        1.6 * field_weight
      } else {
        0.9 * field_weight
      }
    } else {
      1.5 * field_weight
    }
    add_hashed_feature(vec, embedder.dim, "T:" + t, base_w)

    // Subword ASCII trigrams give morphological & typo tolerance
    if !tok.is_cjk {
      let chars = t.to_array()
      if chars.length() >= 3 {
        let padded : Array[Char] = ['<']
        for ch in chars {
          padded.push(ch)
        }
        padded.push('>')
        for i = 0; i + 2 < padded.length(); i = i + 1 {
          let sb = StringBuilder()
          sb.write_char('G')
          sb.write_char(':')
          sb.write_char(padded[i])
          sb.write_char(padded[i + 1])
          sb.write_char(padded[i + 2])
          add_hashed_feature(vec, embedder.dim, sb.to_string(), 0.7 * field_weight)
        }
      }
    }
  }
}

///|
/// Embed a single text string into a unit-normalized `dim`-dimensional vector.
pub fn HashEmbedder::embed(self : HashEmbedder, text : String) -> Array[Double] {
  let vec : Array[Double] = Array::make(self.dim, 0.0)
  accumulate_text_features(self, vec, text, 1.0)
  normalize(vec)
}

///|
/// Embed a structured document (`title`, `body`, `tags`) with higher weight on title & tags.
pub fn HashEmbedder::embed_document(
  self : HashEmbedder,
  title : String,
  body : String,
  tags? : Array[String] = [],
) -> Array[Double] {
  let vec : Array[Double] = Array::make(self.dim, 0.0)
  accumulate_text_features(self, vec, title, 2.0)
  accumulate_text_features(self, vec, body, 1.0)
  for tag in tags {
    accumulate_text_features(self, vec, tag, 1.8)
  }
  normalize(vec)
}
