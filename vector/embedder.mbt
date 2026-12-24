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
  dim~ : Int32 = 128,
  tokenizer~ : @tokenizer.Tokenizer = @tokenizer.Tokenizer::new(),
) -> HashEmbedder {
  let eff_dim = if dim < 16 { 16 } else { dim }
  { dim: eff_dim, tokenizer, }
}

///|
fn fnv1a_step(h : UInt64, c : Char) -> UInt64 {
  let code = c.to_int().to_uint64()
  let mut next = (h ^ (code & 0xFFUL)) * 1099511628211UL
  let hi = (code >> 8) & 0xFFUL
  if hi != 0UL {
    next = (next ^ hi) * 1099511628211UL
  }
  next
}

///|
/// Hash a `"<prefix>:" + text` feature directly without allocating the
/// concatenated string.
fn fnv1a_prefixed_text(prefix : Char, text : String, salt : UInt64) -> UInt64 {
  let mut h : UInt64 = 14695981039346656037UL ^ salt
  h = fnv1a_step(h, prefix)
  h = fnv1a_step(h, ':')
  for c in text {
    h = fnv1a_step(h, c)
  }
  h
}

///|
/// Hash a `"<prefix>:" + a + b + c` trigram feature without building a
/// StringBuilder or temporary String.
fn fnv1a_prefixed_trigram(
  prefix : Char,
  a : Char,
  b : Char,
  c : Char,
  salt : UInt64,
) -> UInt64 {
  let mut h : UInt64 = 14695981039346656037UL ^ salt
  h = fnv1a_step(h, prefix)
  h = fnv1a_step(h, ':')
  h = fnv1a_step(h, a)
  h = fnv1a_step(h, b)
  h = fnv1a_step(h, c)
  h
}

///|
fn add_hashed_pair(
  vec : Array[Double],
  dim : Int32,
  h1 : UInt64,
  h2 : UInt64,
  weight : Double,
) -> Unit {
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
    let token_h1 = fnv1a_prefixed_text('T', t, 0xA5A5A5A5A5A5A5A5UL)
    let token_h2 = fnv1a_prefixed_text('T', t, 0x5A5A5A5A5A5A5A5AUL)
    add_hashed_pair(vec, embedder.dim, token_h1, token_h2, base_w)

    // Subword ASCII trigrams give morphological & typo tolerance
    if !tok.is_cjk {
      let chars = t.to_array()
      let len = chars.length()
      if len >= 3 {
        for i = 0; i < len; i = i + 1 {
          let a = if i == 0 { '<' } else { chars[i - 1] }
          let b = chars[i]
          let c = if i + 1 == len { '>' } else { chars[i + 1] }
          let g_h1 = fnv1a_prefixed_trigram('G', a, b, c, 0xA5A5A5A5A5A5A5A5UL)
          let g_h2 = fnv1a_prefixed_trigram('G', a, b, c, 0x5A5A5A5A5A5A5A5AUL)
          add_hashed_pair(vec, embedder.dim, g_h1, g_h2, 0.7 * field_weight)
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
  tags~ : Array[String] = [],
) -> Array[Double] {
  let vec : Array[Double] = Array::make(self.dim, 0.0)
  accumulate_text_features(self, vec, title, 2.0)
  accumulate_text_features(self, vec, body, 1.0)
  for tag in tags {
    accumulate_text_features(self, vec, tag, 1.8)
  }
  normalize(vec)
}
