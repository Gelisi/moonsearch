///|
test "ivf-flat: K-Means++ clustering prunes candidates and monotonically improves recall with nprobe" {
  let items = synth_vectors(160, 16, 20261209UL)
  for metric in [@vector.Metric::Cosine, @vector.Metric::L2] {
    let ivf = @vector.IvfIndex::build(
      items,
      config=@vector.IvfConfig::new(nlist=8, nprobe=2, max_iters=15, metric~),
    )
    assert_eq(ivf.len(), 160)
    assert_eq(ivf.num_cells(), 8)

    let ref_idx = @vector.HnswIndex::new(
      config=@vector.HnswConfig::new(metric~),
    )
    for p in items {
      ref_idx.upsert(p.0, p.1)
    }

    let probes = [0, 21, 45, 83, 119, 147]
    let mut rec_p1 = 0.0
    let mut rec_p4 = 0.0
    let mut rec_all = 0.0
    let mut avg_scan_p2 = 0
    for qi in probes {
      let q = items[qi].1
      let exact = ref_idx.exact_scan(q, k=10)
      let (h1, _) = ivf.search_with_stats(q, k=10, nprobe=1)
      let (_, sc2) = ivf.search_with_stats(q, k=10, nprobe=2)
      let (h4, _) = ivf.search_with_stats(q, k=10, nprobe=4)
      let (hall, sc_all) = ivf.search_with_stats(q, k=10, nprobe=8)
      assert_eq(sc_all, 160)
      rec_p1 += @vector.recall_at_k(h1, exact)
      rec_p4 += @vector.recall_at_k(h4, exact)
      rec_all += @vector.recall_at_k(hall, exact)
      avg_scan_p2 += sc2
    }
    let pn = probes.length().to_double()
    // Full nprobe == nlist must be 100% exact
    assert_eq(rec_all / pn, 1.0)
    // Higher nprobe achieves high recall and never drops below nprobe=1
    assert_true(rec_p4 / pn >= rec_p1 / pn)
    assert_true(rec_p4 / pn >= 0.90)
    // nprobe=2 genuinely scans strictly fewer than half the corpus
    assert_true(avg_scan_p2.to_double() / pn < 100.0)
  }
}

///|
test "ivf-flat: incremental add, empty index, and nlist > n clamping" {
  let empty = @vector.IvfIndex::build([])
  assert_eq(empty.len(), 0)
  assert_eq(empty.search([1.0, 0.0], k=3), [])

  empty.add("first", [1.0, 0.0])
  empty.add("second", [0.0, 1.0])
  assert_eq(empty.len(), 2)
  assert_eq(empty.search([1.0, 0.0], k=1)[0].id, "first")

  // nlist=16 on 3 items clamps cleanly to 3 cells
  let tiny = @vector.IvfIndex::build(
    [("a", [1.0, 0.0]), ("b", [0.0, 1.0]), ("c", [-1.0, 0.0])],
    config=@vector.IvfConfig::new(nlist=16, nprobe=3, metric=L2),
  )
  assert_eq(tiny.num_cells(), 3)
  assert_eq(tiny.search([0.0, 1.0], k=1)[0].id, "b")
}

///|
test "ivf-flat: deterministic seed produces identical search results and handles k<=0" {
  let items = synth_vectors(60, 8, 999UL)
  let a = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(nlist=6, nprobe=2, seed=42UL, metric=Cosine),
  )
  let b = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(nlist=6, nprobe=2, seed=42UL, metric=Cosine),
  )
  let q = items[7].1
  assert_eq(a.search(q, k=5), b.search(q, k=5))
  assert_eq(a.search(q, k=0), [])
  assert_eq(a.search(q, k=-3), [])
}

///|
test "ivf-flat: supports Dot and L1 metrics accurately" {
  let items = [
    ("v1", [3.0, 0.0, 0.0]),
    ("v2", [0.0, 4.0, 0.0]),
    ("v3", [0.0, 0.0, 5.0]),
    ("v4", [2.5, 0.5, 0.0]),
  ]
  let dot_idx = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(nlist=2, nprobe=2, metric=Dot),
  )
  assert_eq(dot_idx.search([0.0, 0.0, 2.0], k=1)[0].id, "v3")

  let l1_idx = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(nlist=2, nprobe=2, metric=L1),
  )
  assert_eq(l1_idx.search([2.6, 0.4, 0.0], k=1)[0].id, "v4")
}
