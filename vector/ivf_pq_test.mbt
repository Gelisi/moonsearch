///|
test "ivf-pq8: residual ADC search probes cells, improves recall, and is deterministic" {
  let items = synth_vectors(140, 16, 20261215UL)
  let cfg = @vector.IvfPqConfig::new(
    ivf=@vector.IvfConfig::new(nlist=8, nprobe=2, max_iters=15, metric=Cosine),
    pq=@vector.PqConfig::new(
      m=4,
      ksub=16,
      max_iters=12,
      metric=Cosine,
      seed=77UL,
    ),
  )
  let idx = @vector.IvfPq8Index::build(items, config=cfg)
  assert_eq(idx.len(), 140)
  assert_eq(idx.num_cells(), 8)
  assert_true(idx.compression_ratio() > 8.0)

  let oracle = @vector.HnswIndex::new()
  for p in items {
    oracle.upsert(p.0, p.1)
  }
  let probes = [0, 21, 45, 83, 119]
  let mut rec_all = 0.0
  let mut rec_probe = 0.0
  let mut scan_probe = 0
  for qi in probes {
    let q = items[qi].1
    let exact = oracle.exact_scan(q, k=10)
    let all = idx.search(q, k=10, nprobe=8)
    let (p2, scanned) = idx.search_with_stats(q, k=10, nprobe=2)
    assert_eq(all.length(), 10)
    assert_eq(p2.length(), 10)
    rec_all += @vector.recall_at_k(all, exact)
    rec_probe += @vector.recall_at_k(p2, exact)
    scan_probe += scanned
  }
  let pn = probes.length().to_double()
  assert_true(rec_all / pn >= 0.70)
  assert_true(rec_probe / pn >= 0.45)
  assert_true(scan_probe.to_double() / pn < 100.0)

  // All-cell probe visits every slot exactly once and includes self top-1 for probes.
  let (h_all, scanned_all) = idx.search_with_stats(items[0].1, k=5, nprobe=8)
  assert_eq(scanned_all, 140)
  assert_eq(h_all[0].id, items[0].0)

  // Deterministic rebuild yields identical results and invalid k returns empty.
  let idx2 = @vector.IvfPq8Index::build(items, config=cfg)
  assert_eq(
    idx.search(items[7].1, k=5, nprobe=2),
    idx2.search(items[7].1, k=5, nprobe=2),
  )
  assert_eq(idx.search(items[0].1, k=0), [])
  assert_eq(idx.search(items[0].1, k=-2), [])
}

///|
test "ivf-pq8: empty index, incremental add, and filtered adaptive probing" {
  let empty = @vector.IvfPq8Index::build([])
  assert_eq(empty.len(), 0)
  assert_eq(empty.num_cells(), 0)
  assert_eq(empty.search([1.0, 0.0], k=3), [])
  empty.add("ignored", [1.0, 0.0])
  assert_eq(empty.len(), 0)

  let items = synth_vectors(100, 16, 20261216UL)
  let cfg = @vector.IvfPqConfig::new(
    ivf=@vector.IvfConfig::new(nlist=6, nprobe=2, max_iters=12, metric=L2),
    pq=@vector.PqConfig::new(m=4, ksub=16, max_iters=10, metric=L2, seed=99UL),
  )
  let base : Array[(String, Array[Double])] = []
  let mut i = 0
  while i < 80 {
    base.push(items[i])
    i += 1
  }
  let idx = @vector.IvfPq8Index::build(base, config=cfg)
  assert_eq(idx.len(), 80)
  while i < 100 {
    idx.add(items[i].0, items[i].1)
    i += 1
  }
  assert_eq(idx.len(), 100)
  let new_hits = idx.search(items[95].1, k=5, nprobe=6)
  assert_true(new_hits.length() == 5)
  assert_true(new_hits.any(fn(h) { h.id == items[95].0 }))

  let is_vip = fn(id : String) -> Bool { id.has_suffix("0") }
  let vip_hits = idx.search_filtered(items[0].1, is_vip, k=5, nprobe=2)
  assert_true(vip_hits.length() == 5)
  for h in vip_hits {
    assert_true(is_vip(h.id))
  }
  let never = fn(_id : String) -> Bool { false }
  assert_eq(idx.search_filtered(items[0].1, never, k=5), [])
  assert_eq(idx.search_filtered(items[0].1, is_vip, k=0), [])
}

///|
test "ivf-pq8: supports Dot and L1 metrics with residual ADC" {
  let items = [
    ("v1", [3.0, 0.0, 0.0, 0.0]),
    ("v2", [0.0, 4.0, 0.0, 0.0]),
    ("v3", [0.0, 0.0, 5.0, 0.0]),
    ("v4", [2.5, 0.5, 0.0, 0.0]),
    ("v5", [0.0, 0.0, 0.0, 6.0]),
  ]
  for metric in [@vector.Metric::Dot, @vector.Metric::L1] {
    let idx = @vector.IvfPq8Index::build(
      items,
      config=@vector.IvfPqConfig::new(
        ivf=@vector.IvfConfig::new(nlist=2, nprobe=2, metric~),
        pq=@vector.PqConfig::new(m=2, ksub=5, max_iters=12, metric~, seed=11UL),
      ),
    )
    let q = if metric == Dot {
      [0.0, 0.0, 2.0, 0.0]
    } else {
      [2.6, 0.4, 0.0, 0.0]
    }
    let hits = idx.search(q, k=5, nprobe=2)
    assert_eq(hits.length(), 5)
    assert_eq(hits[0].id, if metric == Dot { "v3" } else { "v4" })
  }
}
