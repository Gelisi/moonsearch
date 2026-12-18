///|
fn mk_eval_hit(id : String, score : Double) -> @hybrid.HybridHit {
  {
    doc_id: id,
    score,
    lexical_score: score,
    vector_score: 0.0,
    lexical_rank: 1,
    vector_rank: -1,
    matched_terms: [],
    snippet: "",
  }
}

///|
test "evaluate_batch computes exact macro-averaged IR metrics across queries" {
  let c1 = @hybrid.EvalCase::new("q1", Map([("d1", 2.0), ("d2", 1.0)]))
  let c2 = @hybrid.EvalCase::new("q2", Map([("d3", 1.0)]))

  // q1: perfect top-2 [d1, d2] -> NDCG@2=1.0, MRR@2=1.0, AP@2=1.0, P@2=1.0, R@2=1.0
  let r1 = [mk_eval_hit("d1", 0.9), mk_eval_hit("d2", 0.8)]
  // q2: [miss, d3] -> rank 2 -> MRR@2=0.5, AP@2=0.5, P@2=0.5, R@2=1.0
  let r2 = [mk_eval_hit("miss", 0.7), mk_eval_hit("d3", 0.6)]

  let report = @hybrid.evaluate_batch([r1, r2], [c1, c2], k=2)
  assert_eq(report.query_count, 2)
  assert_eq(report.k, 2)
  assert_true((report.mean_mrr - 0.75).abs() < 1.0e-12)
  assert_true((report.mean_map - 0.75).abs() < 1.0e-12)
  assert_true((report.mean_precision - 0.75).abs() < 1.0e-12)
  assert_true((report.mean_recall - 1.0).abs() < 1.0e-12)
  assert_true(report.mean_ndcg > 0.8 && report.mean_ndcg < 1.0)
}

///|
test "evaluate_batch handles empty cases and invalid k safely" {
  let empty_report = @hybrid.evaluate_batch([], [], k=5)
  assert_eq(empty_report.query_count, 0)
  assert_eq(empty_report.mean_ndcg, 0.0)

  let c1 = @hybrid.EvalCase::new("q1", Map([("d1", 1.0)]))
  let bad_k = @hybrid.evaluate_batch([[mk_eval_hit("d1", 1.0)]], [c1], k=0)
  assert_eq(bad_k.query_count, 0)
}

///|
test "multi_channel_to_hybrid_hits preserves fused scores and channel ranks" {
  let fused = @hybrid.fuse_ranked_lists(
    [(["a", "b"], 1.0), (["b", "c"], 1.0)],
    k=60.0,
    limit=3,
  )
  let hybrid_hits = @hybrid.multi_channel_to_hybrid_hits(fused)
  assert_eq(hybrid_hits.length(), 3)
  assert_eq(hybrid_hits[0].doc_id, "b")
  assert_eq(hybrid_hits[0].lexical_rank, 2)
  assert_eq(hybrid_hits[0].vector_rank, 1)
  assert_true(hybrid_hits[0].score > hybrid_hits[1].score)
}
