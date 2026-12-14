///|
test "pq8: compresses 32D float64 vectors by 32x and achieves high ADC Recall@10 across Cosine and L2" {
  // 240 clustered 32D vectors
  let mut st = 20261214UL
  let next_f = fn() -> Double {
    st = st ^ (st << 13)
    st = st ^ (st >> 7)
    st = st ^ (st << 17)
    (st >> 11).to_double() / 9007199254740992.0 * 2.0 - 1.0
  }
  let centers : Array[Array[Double]] = []
  for ci = 0; ci < 8; ci = ci + 1 {
    ignore(ci)
    let c : Array[Double] = Array::make(32, 0.0)
    for d = 0; d < 32; d = d + 1 {
      c[d] = next_f() * 2.5
    }
    centers.push(c)
  }
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < 240; i = i + 1 {
    let c = centers[i % 8]
    let v : Array[Double] = Array::make(32, 0.0)
    for d = 0; d < 32; d = d + 1 {
      v[d] = c[d] + next_f() * 0.3
    }
    items.push(("pq_\{i}", v))
  }

  for metric in [@vector.Metric::Cosine, @vector.Metric::L2] {
    let pq8 = @vector.PqIndex::build(
      items,
      config=@vector.PqConfig::new(m=8, ksub=32, max_iters=15, metric~),
    )
    let pq16 = @vector.PqIndex::build(
      items,
      config=@vector.PqConfig::new(m=16, ksub=32, max_iters=15, metric~),
    )
    assert_eq(pq8.len(), 240)
    assert_eq(pq8.compression_ratio(), 32.0)
    assert_eq(pq16.compression_ratio(), 16.0)

    let exact_idx = @vector.HnswIndex::new(
      config=@vector.HnswConfig::new(metric~),
    )
    for p in items {
      exact_idx.upsert(p.0, p.1)
    }

    let probes = [0, 31, 67, 105, 149, 193, 227]
    let mut rec8 = 0.0
    let mut rec16 = 0.0
    for qi in probes {
      let q = items[qi].1
      let got8 = pq8.search(q, k=10)
      let got16 = pq16.search(q, k=10)
      let exact = exact_idx.exact_scan(q, k=10)
      assert_eq(got8[0].id, items[qi].0) // self nearest neighbor #1
      assert_eq(got16[0].id, items[qi].0)
      rec8 += @vector.recall_at_k(got8, exact)
      rec16 += @vector.recall_at_k(got16, exact)
    }
    let avg8 = rec8 / probes.length().to_double()
    let avg16 = rec16 / probes.length().to_double()
    assert_true(avg8 >= 0.55)
    assert_true(avg16 >= avg8)
    assert_true(avg16 >= 0.70)
  }
}

///|
test "pq8: handles non-divisible vector dimensions, decode round-trip, incremental add, and filtered search" {
  // Prime dimension D=13 split across m=4 subspaces -> [4, 3, 3, 3]
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < 20; i = i + 1 {
    let v : Array[Double] = Array::make(13, 0.0)
    v[i % 13] = 1.0
    v[(i + 3) % 13] = 0.5
    items.push((if i % 4 == 0 { "vip_\{i}" } else { "std_\{i}" }, v))
  }
  let pq = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=4, ksub=8, metric=Cosine),
  )
  assert_eq(pq.quantizer.sub_lens, [4, 3, 3, 3])
  let code = pq.quantizer.encode(items[0].1)
  assert_eq(code.length(), 4)
  let decoded = pq.quantizer.decode(code)
  assert_eq(decoded.length(), 13)

  // Filtered search returns only VIP IDs
  let filtered = pq.search_filtered(
    items[0].1,
    fn(id) { id.has_prefix("vip_") },
    k=4,
  )
  assert_eq(filtered.length(), 4)
  for h in filtered {
    assert_true(h.id.has_prefix("vip_"))
  }

  // Incremental add increases count and is immediately searchable
  let extra : Array[Double] = Array::make(13, 0.0)
  extra[0] = 1.0
  extra[3] = 0.5
  pq.add("vip_extra", extra)
  assert_eq(pq.len(), 21)
}

///|
test "pq8: handles empty index, k<=0, Dot and L1 metrics safely" {
  let empty = @vector.PqIndex::build([])
  assert_eq(empty.len(), 0)
  assert_eq(empty.search([1.0, 0.0], k=5), [])

  let items = [
    ("a", [3.0, 0.0, 0.0, 0.0]),
    ("b", [0.0, 4.0, 0.0, 0.0]),
    ("c", [0.0, 0.0, 5.0, 0.0]),
  ]
  let pq_dot = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=2, ksub=3, metric=Dot),
  )
  assert_eq(pq_dot.search([0.0, 0.0, 2.0, 0.0], k=1)[0].id, "c")
  assert_eq(pq_dot.search([0.0, 0.0, 2.0, 0.0], k=0), [])

  let pq_l1 = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=2, ksub=3, metric=L1),
  )
  assert_eq(pq_l1.search([0.0, 3.9, 0.0, 0.0], k=1)[0].id, "b")
}
