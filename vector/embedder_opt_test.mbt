///|
fn ref_fnv1a(s : String, salt : UInt64) -> UInt64 {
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
fn ref_add(
  vec : Array[Double],
  dim : Int32,
  feature : String,
  weight : Double,
) -> Unit {
  let h1 = ref_fnv1a(feature, 0xA5A5A5A5A5A5A5A5UL)
  let h2 = ref_fnv1a(feature, 0x5A5A5A5A5A5A5A5AUL)
  let bucket = (h1 % dim.to_uint64()).to_int()
  let sign = if (h2 & 1UL) == 0UL { 1.0 } else { -1.0 }
  vec[bucket] += sign * weight
}

///|
fn ref_accumulate(
  emb : @vector.HashEmbedder,
  tok : @tokenizer.Tokenizer,
  vec : Array[Double],
  text : String,
  field_weight : Double,
) -> Unit {
  for t in tok.tokenize(text) {
    let term = t.text
    let base_w = if t.is_cjk {
      if term.length() >= 2 {
        1.6 * field_weight
      } else {
        0.9 * field_weight
      }
    } else {
      1.5 * field_weight
    }
    ref_add(vec, 64, "T:" + term, base_w)
    if !t.is_cjk {
      let chars = term.to_array()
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
          ref_add(vec, 64, sb.to_string(), 0.7 * field_weight)
        }
      }
    }
  }
  ignore(emb)
}

///|
test "embedder optimization is bit-compatible with string-building reference hashing" {
  let tok = @tokenizer.Tokenizer::new()
  let emb = @vector.HashEmbedder::new(dim=64, tokenizer=tok)
  let samples = [
    "WebAssembly hybrid retrieval", "中文向量离线检索", "MoonBit 引擎 v1 with running engines & typo retrival!",
    "a bb ccc ab abcd", "混合检索 BM25F RRF 2026",
  ]
  for s in samples {
    let actual = emb.embed(s)
    let ref_vec : Array[Double] = Array::make(64, 0.0)
    ref_accumulate(emb, tok, ref_vec, s, 1.0)
    let expected = @vector.normalize(ref_vec)
    assert_eq(actual.length(), 64)
    for i = 0; i < 64; i = i + 1 {
      assert_true((actual[i] - expected[i]).abs() < 1.0e-15)
    }
  }
  // Document embedding combines title/body/tags in exactly the same order/weights
  let actual_doc = emb.embed_document(
    "MoonBit Search",
    "中文混合检索 with running words",
    tags=["wasm", "向量", "rag"],
  )
  let ref_doc : Array[Double] = Array::make(64, 0.0)
  ref_accumulate(emb, tok, ref_doc, "MoonBit Search", 2.0)
  ref_accumulate(
    emb, tok, ref_doc, "中文混合检索 with running words", 1.0,
  )
  ref_accumulate(emb, tok, ref_doc, "wasm", 1.8)
  ref_accumulate(emb, tok, ref_doc, "向量", 1.8)
  ref_accumulate(emb, tok, ref_doc, "rag", 1.8)
  let expected_doc = @vector.normalize(ref_doc)
  for i = 0; i < 64; i = i + 1 {
    assert_true((actual_doc[i] - expected_doc[i]).abs() < 1.0e-15)
  }
  // Empty/whitespace still yields zero vector after optimization
  assert_eq(@vector.l2_norm(emb.embed("   ")), 0.0)
}
