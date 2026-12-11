///|
test "spellcheck corrects single-edit and transposition typos to clean surface words" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "d1",
      "MoonSearch Hybrid Retrieval Architecture",
      "Embedded BM25F inverted indexing and scalar quantization for vector search.",
      tags=["moonbit", "retrieval"],
    ),
  )
  idx.upsert(
    @inverted.Document::new(
      "d2",
      "Vector Quantization Guide",
      "Fast retrieval using HNSW and SQ8 quantization.",
      tags=["vector", "retrieval"],
    ),
  )

  match idx.suggest_correction("retrival quantizaton") {
    Some(sug) => {
      assert_eq(sug.suggested_query, "retrieval quantization")
      assert_eq(sug.corrections.length(), 2)
      assert_eq(sug.corrections[0].original, "retrival")
      assert_eq(sug.corrections[0].suggestion, "retrieval")
      assert_eq(sug.corrections[0].distance, 1)
      assert_eq(sug.corrections[0].doc_freq, 2)
      assert_eq(sug.corrections[1].original, "quantizaton")
      assert_eq(sug.corrections[1].suggestion, "quantization")
    }
    None => fail("expected spelling suggestion")
  }
}

///|
test "spellcheck returns None when all terms match corpus or are stopwords" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "d1", "MoonBit Retrieval", "Searching documents quickly with inverted indexes.",
    ),
  )
  assert_true(idx.suggest_correction("the moonbit retrieval") is None)
  // Inflected stem ("searching" -> "search", "searched" -> "search") matches live postings
  assert_true(idx.suggest_correction("searched") is None)
}

///|
test "spellcheck preserves CJK tokens and ranks higher-DF candidate on tie" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("d1", "Vector Engine", "vector search"))
  idx.upsert(@inverted.Document::new("d2", "Vector Index", "vector memory"))
  idx.upsert(@inverted.Document::new("d3", "Sector Note", "sector layout"))

  // "vectr" -> "vector" (dist 1) while preserving surrounding Chinese words
  match idx.suggest_correction("中文 vectr 检索") {
    Some(sug) => {
      assert_eq(sug.suggested_query, "中文 vector 检索")
      assert_eq(sug.corrections.length(), 1)
      assert_eq(sug.corrections[0].suggestion, "vector")
    }
    None => fail("expected bilingual spellcheck suggestion")
  }

  // "bector" is edit distance 1 from both "vector" (df=2) and "sector" (df=1) -> picks higher DF "vector"
  match idx.suggest_correction("bector") {
    Some(sug) => assert_eq(sug.suggested_query, "vector")
    None => fail("expected tie-broken suggestion")
  }
}

///|
test "spellcheck ignores soft-deleted vocabulary and empty index" {
  let idx = @inverted.InvertedIndex::new()
  assert_true(idx.suggest_correction("retrival") is None)
  idx.upsert(@inverted.Document::new("d1", "Legacy", "obsolete terminology"))
  let _ = idx.remove("d1")
  assert_true(idx.suggest_correction("obsolet") is None)
}
