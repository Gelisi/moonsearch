///|
test "invariant: Damerau-Levenshtein obeys identity, symmetry, transposition=1, and bounded exactness" {
  let pairs = [
    ("moonbit", "moonbit"),
    ("retrieval", "retrival"),
    ("hybrid", "hyrbid"),
    ("vector", "sector"),
    ("wasm", "webassembly"),
    ("搜索", "检索"),
    ("", "abc"),
  ]
  for p in pairs {
    let (a, b) = p
    assert_eq(@inverted.damerau_levenshtein(a, a), 0)
    assert_eq(@inverted.damerau_levenshtein(b, b), 0)
    let dab = @inverted.damerau_levenshtein(a, b)
    let dba = @inverted.damerau_levenshtein(b, a)
    assert_eq(dab, dba)
    assert_true(dab >= 0)
    for max_d in [0, 1, 2, 3] {
      let bounded = @inverted.fuzzy_distance_bounded(a, b, max_d)
      if dab <= max_d {
        assert_eq(bounded, Some(dab))
      } else {
        assert_eq(bounded, None)
      }
    }
  }
  assert_eq(@inverted.damerau_levenshtein("ab", "ba"), 1)
}

///|
test "invariant: upsert idempotency and compact equivalence across search, phrase, explain, suggest" {
  let idx = @inverted.InvertedIndex::new()
  for rep = 0; rep < 3; rep = rep + 1 {
    ignore(rep)
    idx.upsert(
      @inverted.Document::new(
        "d1",
        "MoonBit Hybrid Search",
        "Exact phrase matching and BM25F scoring.",
        tags=["moonbit"],
      ),
    )
    idx.upsert(
      @inverted.Document::new(
        "d2",
        "Vector Quantization",
        "SQ8 and HNSW vector indexing.",
        tags=["vector"],
      ),
    )
    idx.upsert(
      @inverted.Document::new("temp", "Temporary", "ephemeral deleted content"),
    )
    let _ = idx.remove("temp")
  }
  assert_eq(idx.doc_count(), 2)
  let before_s = idx.search("moonbit scoring")
  let before_p = idx.search_phrase("exact phrase")
  let before_e = idx.explain("d1", "moonbit scoring")
  let before_sug = idx.suggest("moon")

  idx.compact()
  assert_eq(idx.doc_count(), 2)
  assert_eq(idx.search("moonbit scoring"), before_s)
  assert_eq(idx.search_phrase("exact phrase"), before_p)
  assert_eq(idx.explain("d1", "moonbit scoring"), before_e)
  assert_eq(idx.suggest("moon"), before_sug)
}

///|
test "invariant: PrefixTrie search_prefix matches naive linear filter across mixed vocabulary" {
  let trie = @inverted.PrefixTrie::new()
  let words = [
    "moon", "moonbit", "moonsearch", "mooncakes", "model", "metric", "vector", "vptree",
    "varint", "检索", "检索增强", "检索系统", "向量", "向量索引",
  ]
  for i = 0; i < words.length(); i = i + 1 {
    trie.insert(words[i], weight=1)
  }
  let _ = trie.remove("model")
  let active : Array[String] = []
  for w in words {
    if w != "model" {
      active.push(w)
    }
  }

  for pref in ["m", "mo", "moon", "v", "检索", "向量", "nope"] {
    let got = trie.search_prefix(pref)
    let expected : Array[String] = []
    for w in active {
      if w.has_prefix(pref) {
        expected.push(w)
      }
    }
    expected.sort_by(fn(a, b) { a.compare(b) })
    assert_eq(got, expected)
  }
}

///|
test "invariant: phrase proximity slop monotonicity hits(0) <= hits(1) <= hits(3)" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("p0", "T", "alpha beta gamma"))
  idx.upsert(@inverted.Document::new("p1", "T", "alpha x beta gamma"))
  idx.upsert(@inverted.Document::new("p3", "T", "alpha x y z beta gamma"))

  let h0 = idx.search_phrase("alpha beta", slop=0).length()
  let h1 = idx.search_phrase("alpha beta", slop=1).length()
  let h3 = idx.search_phrase("alpha beta", slop=3).length()
  assert_eq(h0, 1)
  assert_eq(h1, 2)
  assert_eq(h3, 3)
  assert_true(h0 <= h1 && h1 <= h3)
}

///|
test "invariant: explain term scores sum exactly to total_score across BM25F, BM25+, and TF-IDF" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "doc1", "MoonBit Search Architecture", "BM25F scoring and vector hybrid retrieval in WebAssembly.",
    ),
  )
  idx.upsert(
    @inverted.Document::new(
      "doc2", "General Notes", "Other storage notes without vector.",
    ),
  )
  let models : Array[@inverted.ScoringModel] = [
    Bm25,
    Bm25Plus(delta=0.75),
    TfIdf,
  ]
  for m in models {
    match idx.explain("doc1", "moonbit hybrid vector unknown", model=m) {
      Some(exp) => {
        let mut sum = 0.0
        for t in exp.terms {
          sum += t.term_score
        }
        assert_true((sum - exp.total_score).abs() < 1.0e-12)
      }
      None => fail("expected Some explanation")
    }
  }
}

///|
test "invariant: InvertedIndex self-merge is idempotent" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("a", "Alpha", "moonbit search"))
  idx.upsert(@inverted.Document::new("b", "Beta", "vector retrieval"))
  let before = idx.search("moonbit")
  let _ = idx.merge(idx, overwrite=false)
  assert_eq(idx.doc_count(), 2)
  assert_eq(idx.search("moonbit"), before)
}

///|
test "invariant: stopword-only and empty queries return empty results safely" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("a", "Title", "Some real body text."))
  assert_eq(idx.search(""), [])
  assert_eq(idx.search("the and or of"), [])
  assert_eq(idx.search_phrase(""), [])
  assert_eq(idx.search_fuzzy(""), [])
  assert_eq(idx.suggest(""), [])
}
