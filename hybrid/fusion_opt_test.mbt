///|
test "fuse_ranked_lists deduplicates repeated IDs per channel and preserves rank ordering" {
  let ch1 : Array[String] = ["a", "b", "b", "c"]
  let ch2 : Array[String] = ["b", "a", "d"]
  let channels : Array[(Array[String], Double)] = [(ch1, 1.0), (ch2, 2.0)]
  let out = @hybrid.fuse_ranked_lists(channels, k=60.0, limit=10)
  // Unique IDs in insertion order: a, b, c, d
  assert_eq(out.length(), 4)
  let by_id : Map[String, @hybrid.MultiChannelHit] = Map([])
  for h in out {
    by_id.set(h.doc_id, h)
  }
  let a = by_id.get("a").unwrap()
  let b = by_id.get("b").unwrap()
  let c = by_id.get("c").unwrap()
  let d = by_id.get("d").unwrap()
  assert_eq(a.channel_ranks, [1, 2])
  assert_eq(b.channel_ranks, [2, 1])
  assert_eq(c.channel_ranks, [3, -1])
  assert_eq(d.channel_ranks, [-1, 3])
  let score_a = 1.0 / 61.0 + 2.0 / 62.0
  let score_b = 1.0 / 62.0 + 2.0 / 61.0
  assert_true((a.score - score_a).abs() < 1.0e-12)
  assert_true((b.score - score_b).abs() < 1.0e-12)
  assert_eq(c.score, 1.0 / 63.0)
  assert_eq(d.score, 2.0 / 63.0)
  // b has the highest score (weighted 2.0 on rank 1), then a, d, c
  assert_eq(out.map(fn(h) { h.doc_id }), ["b", "a", "d", "c"])
  // limit truncation returns the top-K prefix
  let top2 = @hybrid.fuse_ranked_lists(channels, k=60.0, limit=2)
  assert_eq(top2.map(fn(h) { h.doc_id }), ["b", "a"])
}
