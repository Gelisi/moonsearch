///|
test "filtered vector search: HNSW, VP-Tree, IVF-Flat, and SQ8 handle 5% selective predicates without starvation" {
  // 120 vectors where only 6 ("vip_0" .. "vip_5") satisfy the predicate (5% selectivity)
  let items : Array[(String, Array[Double])] = []
  let hnsw = @vector.HnswIndex::new(
    config=@vector.HnswConfig::new(metric=Cosine, seed=777UL),
  )
  let mut st = 20261212UL
  for i = 0; i < 120; i = i + 1 {
    let v : Array[Double] = Array::make(12, 0.0)
    for d = 0; d < 12; d = d + 1 {
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      v[d] = (st >> 11).to_double() / 9007199254740992.0 * 2.0 - 1.0
    }
    let id = if i % 20 == 0 { "vip_\{i / 20}" } else { "bg_\{i}" }
    items.push((id, v))
    hnsw.upsert(id, v)
  }

  let vp = @vector.VpTree::build(items, metric=Cosine)
  let ivf = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(nlist=8, nprobe=2, metric=Cosine),
  )
  let sq8 = @vector.Sq8Index::build(items, metric=Cosine)

  let is_vip = fn(id : String) -> Bool { id.has_prefix("vip_") }
  let q = items[0].1
  let exact = hnsw.exact_scan_filtered(q, is_vip, k=5)
  assert_eq(exact.length(), 5)

  // All 4 index structures return 5 valid VIP hits and achieve high/exact Recall@5
  let hnsw_hits = hnsw.search_filtered(q, is_vip, k=5)
  assert_eq(hnsw_hits.length(), 5)
  for h in hnsw_hits {
    assert_true(h.id.has_prefix("vip_"))
  }
  assert_eq(@vector.recall_at_k(hnsw_hits, exact), 1.0)

  let vp_hits = vp.search_filtered(q, is_vip, k=5)
  assert_eq(vp_hits.length(), 5)
  assert_eq(@vector.recall_at_k(vp_hits, exact), 1.0)

  let ivf_hits = ivf.search_filtered(q, is_vip, k=5, nprobe=2)
  assert_eq(ivf_hits.length(), 5)
  for h in ivf_hits {
    assert_true(h.id.has_prefix("vip_"))
  }
  assert_true(@vector.recall_at_k(ivf_hits, exact) >= 0.8)

  let sq8_hits = sq8.search_filtered(q, is_vip, k=5)
  assert_eq(sq8_hits.length(), 5)
  assert_true(@vector.recall_at_k(sq8_hits, exact) >= 0.8)
}

///|
test "filtered vector search handles impossible predicate (0 matches) and k<=0 cleanly" {
  let items = [("a", [1.0, 0.0]), ("b", [0.0, 1.0])]
  let hnsw = @vector.HnswIndex::new()
  for p in items {
    hnsw.upsert(p.0, p.1)
  }
  let vp = @vector.VpTree::build(items, metric=L2)
  let ivf = @vector.IvfIndex::build(items)
  let sq8 = @vector.Sq8Index::build(items)

  let never = fn(_id : String) -> Bool { false }
  assert_eq(hnsw.search_filtered([1.0, 0.0], never, k=5), [])
  assert_eq(vp.search_filtered([1.0, 0.0], never, k=5), [])
  assert_eq(ivf.search_filtered([1.0, 0.0], never, k=5), [])
  assert_eq(sq8.search_filtered([1.0, 0.0], never, k=5), [])
  assert_eq(vp.search_filtered([1.0, 0.0], fn(_) { true }, k=0), [])
}

///|
test "vp-tree filtered search preserves exactness on L2 and L1 metrics" {
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < 60; i = i + 1 {
    let x = (i % 10).to_double()
    let y = (i / 10).to_double()
    items.push(("n_\{i}", [x, y, x * 0.5 - y]))
  }
  let even_pred = fn(id : String) -> Bool {
    id.has_suffix("0") || id.has_suffix("2") || id.has_suffix("4")
  }
  for metric in [@vector.Metric::L2, @vector.Metric::L1] {
    let vp = @vector.VpTree::build(items, metric~)
    let hnsw = @vector.HnswIndex::new(config=@vector.HnswConfig::new(metric~))
    for p in items {
      hnsw.upsert(p.0, p.1)
    }
    let q = [4.2, 2.7, 0.1]
    let exact = hnsw.exact_scan_filtered(q, even_pred, k=6)
    let got = vp.search_filtered(q, even_pred, k=6)
    assert_eq(@vector.recall_at_k(got, exact), 1.0)
  }
}
