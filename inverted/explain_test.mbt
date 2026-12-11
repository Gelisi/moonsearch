///|
test "explain matches exact BM25F and TF-IDF search scores within 1e-12" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "d1",
      "MoonBit Search Engine",
      "Fast embedded BM25F fulltext search in WebAssembly.",
      tags=["moonbit", "wasm"],
    ),
  )
  idx.upsert(
    @inverted.Document::new(
      "d2", "Database Storage Notes", "Write-ahead log and search tree structures for embedded storage.",
    ),
  )

  for model in [@inverted.ScoringModel::Bm25, @inverted.ScoringModel::TfIdf] {
    let query = "moonbit search embedded search"
    let hits = idx.search(query, model~)
    assert_true(hits.length() >= 1)
    for h in hits {
      match idx.explain(h.doc_id, query, model~) {
        Some(exp) => {
          assert_eq(exp.doc_id, h.doc_id)
          assert_true((exp.total_score - h.score).abs() < 1.0e-12)
          assert_eq(exp.total_live_docs, 2)
          assert_true(exp.terms.length() == 3) // deduplicated: moonbit, search, embed
          let pretty = exp.to_pretty_string()
          assert_true(pretty.contains(h.doc_id))
        }
        None => fail("expected Some explanation for live doc")
      }
    }
  }
}

///|
test "explain records zero-contribution terms and returns None for deleted/missing docs" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new("doc1", "Rust Notes", "Systems programming."),
  )
  match idx.explain("doc1", "rust nonexistent") {
    Some(exp) => {
      assert_eq(exp.terms.length(), 2)
      assert_true(exp.terms[0].term_score > 0.0)
      assert_eq(exp.terms[1].term_score, 0.0)
      assert_eq(exp.terms[1].doc_freq, 0)
    }
    None => fail("expected explanation")
  }
  assert_true(idx.explain("missing_id", "rust") is None)
  assert_true(idx.remove("doc1"))
  assert_true(idx.explain("doc1", "rust") is None)
}

///|
test "explain verifies title match receives strictly higher pseudo_tf than equal body match" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "title_hit", "MoonBit Guide", "General systems handbook.",
    ),
  )
  idx.upsert(
    @inverted.Document::new(
      "body_hit", "General Guide", "MoonBit systems handbook.",
    ),
  )
  match
    (idx.explain("title_hit", "moonbit"), idx.explain("body_hit", "moonbit")) {
    (Some(et), Some(eb)) => {
      assert_eq(et.terms[0].title_tf, 1)
      assert_eq(et.terms[0].body_tf, 0)
      assert_eq(eb.terms[0].title_tf, 0)
      assert_eq(eb.terms[0].body_tf, 1)
      assert_true(et.terms[0].pseudo_tf > eb.terms[0].pseudo_tf)
      assert_true(et.total_score > eb.total_score)
    }
    _ => fail("expected both explanations")
  }
}

///|
test "bm25plus adds lower-bound delta benefiting long documents and matches explain within 1e-12" {
  let idx = @inverted.InvertedIndex::new()
  // Very long document matching both query terms ("moonbit" and "vector")
  let filler = "general systems engineering handbook chapter paragraph details notes overview architecture design "
  let long_body = "\{filler}\{filler}\{filler}\{filler} moonbit vector"
  idx.upsert(@inverted.Document::new("long_both", "Handbook", long_body))
  // Short document matching only one query term ("moonbit") twice
  idx.upsert(
    @inverted.Document::new("short_one", "Note", "moonbit moonbit summary"),
  )
  idx.upsert(
    @inverted.Document::new("other_doc", "Unrelated", "database storage engine"),
  )

  let model = @inverted.ScoringModel::Bm25Plus(delta=1.0)
  let hits = idx.search("moonbit vector", model~)
  assert_eq(hits.length(), 2)
  // Long document matching BOTH terms beats short doc matching only one term under BM25+
  assert_eq(hits[0].doc_id, "long_both")

  // Explain matches exact BM25+ search scores within 1e-12
  for h in hits {
    match idx.explain(h.doc_id, "moonbit vector", model~) {
      Some(exp) => {
        assert_true((exp.total_score - h.score).abs() < 1.0e-12)
        assert_true(exp.to_pretty_string().contains("BM25+"))
      }
      None => fail("expected BM25+ explanation")
    }
  }

  // Every matched term under BM25+(delta=1.0) strictly exceeds plain BM25F by idf * delta
  let bm25_hits = idx.search("moonbit vector", model=Bm25)
  assert_true(hits[0].score > bm25_hits[0].score)
}
