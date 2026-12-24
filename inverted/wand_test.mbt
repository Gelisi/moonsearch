///|
fn assert_same_hits(
  label : String,
  got : Array[@inverted.SearchHit],
  want : Array[@inverted.SearchHit],
) -> Unit raise {
  if got.length() != want.length() {
    fail("\{label}: length mismatch got=\{got.length()} want=\{want.length()}")
  }
  let mut i = 0
  while i < got.length() {
    let g = got[i]
    let w = want[i]
    if g.doc_id != w.doc_id {
      fail("\{label}: rank \{i} doc mismatch got=\{g.doc_id} want=\{w.doc_id}")
    }
    if (g.score - w.score).abs() >= 1.0e-12 {
      fail("\{label}: rank \{i} score mismatch got=\{g.score} want=\{w.score}")
    }
    if g.matched_terms != w.matched_terms {
      fail(
        "\{label}: rank \{i} matched_terms mismatch got=\{g.matched_terms.join(",")} want=\{w.matched_terms.join(",")}",
      )
    }
    i += 1
  }
}

///|
test "WAND Top-K equals exhaustive across models, limits, queries, deletes, and compaction" {
  let idx = @inverted.InvertedIndex::new()
  let words = [
    "alpha", "beta", "gamma", "delta", "omega", "moon", "vector", "search", "rag",
    "检索", "混合", "向量",
  ]
  for i = 0; i < 240; i = i + 1 {
    let title_parts : Array[String] = []
    let body_parts : Array[String] = []
    let title_len = i % 4 + 1
    let body_len = i % 9 + 4
    let mut j = 0
    while j < title_len {
      title_parts.push(words[(i * 7 + j * 5 + 3) % words.length()])
      j += 1
    }
    let mut k = 0
    while k < body_len {
      body_parts.push(words[(i * 3 + k * 11 + 1) % words.length()])
      if (i + k) % 13 == 0 {
        body_parts.push("alpha")
      }
      k += 1
    }
    idx.upsert(
      @inverted.Document::new(
        "doc_\{i}",
        title_parts.join(" "),
        body_parts.join(" "),
        tags=[if i % 5 == 0 { "needle" } else { "other" }],
      ),
    )
  }
  // Soft deletions and in-place updates exercise versioned block-cache invalidation.
  for i = 0; i < 240; i = i + 1 {
    if i % 29 == 0 {
      let _ = idx.remove("doc_\{i}")
    } else if i % 41 == 0 {
      idx.upsert(
        @inverted.Document::new(
          "doc_\{i}",
          "alpha beta gamma",
          "updated content alpha vector search",
          tags=["needle", "updated"],
        ),
      )
    }
  }

  let models : Array[@inverted.ScoringModel] = [
    Bm25,
    Bm25Plus(delta=1.0),
    TfIdf,
  ]
  let queries = [
    "alpha", "alpha beta", "alpha alpha beta", "vector moon", "检索 混合", "alpha omega delta",
    "missing", "moon vector search rag",
  ]
  let limits = [1, 5, 10, 25]
  for model in models {
    for q in queries {
      for limit in limits {
        let got = idx.search(q, limit~, model~)
        let want = idx.search_exhaustive(q, limit~, model~)
        assert_same_hits(q, got, want)
      }
    }
  }

  // Compaction rebuilds slots and must keep WAND identical to exhaustive.
  idx.compact()
  for q in ["alpha", "alpha beta", "检索 混合", "moon vector"] {
    for model in models {
      let got = idx.search(q, limit=10, model~)
      let want = idx.search_exhaustive(q, limit=10, model~)
      assert_same_hits(q, got, want)
    }
  }

  // Block cache changes with state: add/remove after compaction still agrees.
  let _ = idx.remove("doc_1")
  idx.upsert(
    @inverted.Document::new("doc_new", "alpha alpha", "fresh vector alpha"),
  )
  let got = idx.search("alpha", limit=7)
  let want = idx.search_exhaustive("alpha", limit=7)
  assert_same_hits("post-mutation", got, want)
}

///|
test "WAND single-term block-max skips whole low-scoring blocks" {
  let idx = @inverted.InvertedIndex::new()
  for i = 0; i < 260; i = i + 1 {
    if i < 8 {
      idx.upsert(
        @inverted.Document::new(
          "high_\{i}",
          "needle needle needle needle",
          "needle needle needle needle needle needle",
        ),
      )
    } else {
      idx.upsert(
        @inverted.Document::new(
          "low_\{i}",
          "filler title",
          "noise noise noise noise noise noise needle",
        ),
      )
    }
  }
  let (hits, stats) = idx.search_with_stats("needle", limit=8)
  let want = idx.search_exhaustive("needle", limit=8)
  assert_same_hits("needle", hits, want)
  assert_true(stats.terms == 1)
  assert_true(stats.blocks_skipped >= 2)
  assert_true(stats.docs_evaluated < 150)
}

///|
test "WAND multi-term pivots prune without changing Top-K" {
  let idx = @inverted.InvertedIndex::new()
  for i = 0; i < 300; i = i + 1 {
    if i < 6 {
      idx.upsert(
        @inverted.Document::new(
          "rare_\{i}",
          "rare rare common",
          "rare common common common",
        ),
      )
    } else {
      idx.upsert(
        @inverted.Document::new(
          "common_\{i}",
          "common title",
          "common common common filler filler filler",
        ),
      )
    }
  }
  let (hits, stats) = idx.search_with_stats("rare common", limit=5)
  let want = idx.search_exhaustive("rare common", limit=5)
  assert_same_hits("rare common", hits, want)
  assert_true(stats.docs_evaluated < 300)
  assert_true(stats.prune_steps > 0 || stats.blocks_skipped > 0)
}

///|
test "WAND tie-breaking stays lexicographic and never prunes equal-score docs" {
  let idx = @inverted.InvertedIndex::new()
  for i = 0; i < 130; i = i + 1 {
    let id_num = i * 53 % 130
    idx.upsert(
      @inverted.Document::new(
        "id_\{id_num}",
        "same score title",
        "tie token equal body length",
      ),
    )
  }
  let got = idx.search("tie", limit=7)
  let want = idx.search_exhaustive("tie", limit=7)
  assert_same_hits("tie", got, want)
  // All scores are identical; Top-K must follow ascending doc_id lexicographic order.
  let mut i = 1
  while i < got.length() {
    assert_true(got[i - 1].doc_id.compare(got[i].doc_id) < 0)
    i += 1
  }
  // Also verify a smaller limit with a threshold right at the block bound.
  let got2 = idx.search("tie", limit=3)
  let want2 = idx.search_exhaustive("tie", limit=3)
  assert_same_hits("tie-3", got2, want2)
}

///|
test "WAND falls back safely for unlimited and oversized Top-K limits" {
  let idx = @inverted.InvertedIndex::new()
  for i = 0; i < 24; i = i + 1 {
    idx.upsert(
      @inverted.Document::new(
        "f_\{i}",
        if i % 3 == 0 {
          "alpha beta"
        } else {
          "alpha"
        },
        "alpha gamma search term",
      ),
    )
  }
  for limit in [-1, 0, 1, 24, 25, 1024] {
    let got = idx.search("alpha beta", limit~)
    let want = idx.search_exhaustive("alpha beta", limit~)
    assert_same_hits("fallback-limit", got, want)
  }
}
