///|
test "benchmark dataset is complete, unique, and relevance-grounded" {
  let docs = @lib.docs()
  let queries = @lib.queries()
  assert_eq(docs.length(), 12)
  assert_eq(queries.length(), 10)
  let doc_ids : Map[String, Bool] = Map([])
  for d in docs {
    assert_true(d.id.length() > 0)
    assert_true(d.title.length() > 0)
    assert_true(d.body.length() > 0)
    assert_false(doc_ids.contains(d.id))
    doc_ids.set(d.id, true)
  }
  let seen_queries : Map[String, Bool] = Map([])
  for q in queries {
    assert_true(q.id.length() > 0)
    assert_true(q.query.length() > 0)
    assert_false(seen_queries.contains(q.id))
    seen_queries.set(q.id, true)
    assert_true(q.relevance.length() >= 1)
    for id, score in q.relevance {
      assert_true(doc_ids.contains(id))
      assert_true(score > 0.0)
    }
  }
}

///|
test "benchmark percentile is deterministic and clamps bounds" {
  let values = [30.0, 10.0, 20.0, 40.0]
  assert_eq(@lib.percentile(values, 0.0), 10.0)
  assert_eq(@lib.percentile(values, 0.5), 20.0)
  assert_eq(@lib.percentile(values, 1.0), 40.0)
  assert_eq(@lib.percentile(values, -1.0), 10.0)
  assert_eq(@lib.percentile(values, 2.0), 40.0)
  assert_eq(@lib.percentile([], 0.5), 0.0)
  // Input is not mutated
  assert_eq(values, [30.0, 10.0, 20.0, 40.0])
}

///|
test "benchmark retrieval configs hit expected top docs and quality floors" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=64)
  let docs = @lib.docs()
  let queries = @lib.queries()
  let indexed = engine.add_documents(docs)
  assert_eq(indexed, 12)
  assert_eq(engine.doc_count(), 12)

  // Exact lexical anchor: top hit must be the canonical document.
  let bm25_hits = @lib.run_query(
    engine,
    "Block-Max WAND 剪枝 search_with_stats",
    5,
    @lib.BenchMode::Bm25,
  )
  assert_true(bm25_hits.length() >= 1)
  assert_eq(bm25_hits[0].doc_id, "wand-pruning")
  let plus_hits = @lib.run_query(
    engine,
    "MSCH v3 Delta 帧",
    5,
    @lib.BenchMode::Bm25Plus,
  )
  assert_true(plus_hits.any(fn(h) { h.doc_id == "msch-snapshot" }))

  let bm25_report = @lib.evaluate_mode(
    engine,
    queries,
    10,
    @lib.BenchMode::Bm25,
  )
  let hybrid_report = @lib.evaluate_mode(
    engine,
    queries,
    10,
    @lib.BenchMode::HybridRrf,
  )
  let syn_report = @lib.evaluate_mode(
    engine,
    queries,
    10,
    @lib.BenchMode::HybridSynonyms,
  )
  let mmr_report = @lib.evaluate_mode(
    engine,
    queries,
    10,
    @lib.BenchMode::HybridSynonymsMmr,
  )
  assert_eq(bm25_report.query_count, 10)
  assert_eq(bm25_report.k, 10)
  assert_true(bm25_report.mean_ndcg >= 0.75)
  assert_true(hybrid_report.mean_ndcg >= 0.75)
  assert_true(syn_report.mean_ndcg >= 0.85)
  assert_true(mmr_report.mean_ndcg >= 0.75)
  assert_true(syn_report.mean_mrr >= 0.8)
  assert_true(syn_report.mean_recall >= 0.8)

  // Deterministic: repeating evaluation returns identical metrics.
  let repeat = @lib.evaluate_mode(
    engine,
    queries,
    10,
    @lib.BenchMode::HybridSynonyms,
  )
  assert_eq(repeat, syn_report)
}
