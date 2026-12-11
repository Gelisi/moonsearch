///|
fn mk_hybrid_hit(id : String, score : Double) -> @hybrid.HybridHit {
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
test "fuse_ranked_lists performs N-way weighted RRF and tracks per-channel ranks" {
  let ch1 = ["d1", "d2", "d3"]
  let ch2 = ["d2", "d4", "d1"]
  let ch3 = ["d2", "d3", "d5"]
  let fused = @hybrid.fuse_ranked_lists(
    [(ch1, 1.0), (ch2, 1.0), (ch3, 1.0)],
    k=60.0,
    limit=4,
  )
  assert_eq(fused.length(), 4)
  // d2 appears at ranks [2, 1, 1] across all 3 channels -> strictly #1
  assert_eq(fused[0].doc_id, "d2")
  assert_eq(fused[0].channel_ranks, [2, 1, 1])
  // d1 appears in ch1 (#1) and ch2 (#3), absent in ch3 (-1)
  let mut found_d1 = false
  for h in fused {
    if h.doc_id == "d1" {
      found_d1 = true
      assert_eq(h.channel_ranks, [1, 3, -1])
    }
  }
  assert_true(found_d1)
}

///|
test "fuse_ranked_lists deduplicates repeated doc IDs inside a single channel and honors weights" {
  let fused = @hybrid.fuse_ranked_lists(
    [(["a", "a", "b"], 1.0), (["c", "b"], 3.0)],
    k=10.0,
    limit=3,
  )
  // Channel 2 carries 3x weight so "c" (#1 in ch2: 3/11) beats "a" (#1 in ch1: 1/11)
  assert_eq(fused[0].doc_id, "b") // rank 2 in ch1 (1/12) + rank 2 in ch2 (3/12) = 4/12 > 3/11
  assert_eq(fused[1].doc_id, "c")
  assert_eq(fused[2].doc_id, "a")
  assert_eq(fused[2].channel_ranks, [1, -1])
}

///|
test "IR evaluation metrics: MRR@K, Precision@K, Recall@K, and Average Precision" {
  let hits = [
    mk_hybrid_hit("irrel1", 0.9),
    mk_hybrid_hit("rel1", 0.8),
    mk_hybrid_hit("irrel2", 0.7),
    mk_hybrid_hit("rel2", 0.6),
    mk_hybrid_hit("rel3", 0.5),
  ]
  let rel : Map[String, Double] = Map([])
  rel.set("rel1", 2.0)
  rel.set("rel2", 1.0)
  rel.set("rel3", 1.0)
  rel.set("rel4_missed", 1.0)

  // First relevant hit is at rank 2 -> MRR = 0.5
  assert_true((@hybrid.mrr_at_k(hits, rel, k=5) - 0.5).abs() < 1.0e-12)
  assert_eq(@hybrid.mrr_at_k(hits, rel, k=1), 0.0)

  // Top-4 has 2 relevant -> P@4 = 0.5, R@4 = 2/4 = 0.5
  assert_true((@hybrid.precision_at_k(hits, rel, k=4) - 0.5).abs() < 1.0e-12)
  assert_true((@hybrid.recall_at_k(hits, rel, k=4) - 0.5).abs() < 1.0e-12)
  // Top-5 has 3 of 4 relevant -> R@5 = 0.75
  assert_true((@hybrid.recall_at_k(hits, rel, k=5) - 0.75).abs() < 1.0e-12)

  // AP = (1/2 + 2/4 + 3/5) / 4 = (0.5 + 0.5 + 0.6) / 4 = 0.4
  let ap = @hybrid.average_precision(hits, rel)
  assert_true((ap - 0.4).abs() < 1.0e-12)
}

///|
test "IR evaluation metrics handle empty lists and zero-relevance maps safely" {
  let empty_rel : Map[String, Double] = Map([])
  let hits = [mk_hybrid_hit("d1", 1.0)]
  assert_eq(@hybrid.mrr_at_k(hits, empty_rel), 0.0)
  assert_eq(@hybrid.precision_at_k(hits, empty_rel), 0.0)
  assert_eq(@hybrid.recall_at_k(hits, empty_rel), 0.0)
  assert_eq(@hybrid.average_precision(hits, empty_rel), 0.0)
  assert_eq(@hybrid.fuse_ranked_lists([]), [])
}
