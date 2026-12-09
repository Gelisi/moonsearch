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
