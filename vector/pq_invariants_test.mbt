///|
fn approx_close(a : Double, b : Double, eps : Double) -> Bool {
  let d = if a >= b { a - b } else { b - a }
  d <= eps
}

///|
test "pq invariant: ADC lookup-table distance matches exact distance to decoded centroid vector" {
  let vecs : Array[Array[Double]] = []
  let mut st = 99887766UL
  for i = 0; i < 40; i = i + 1 {
    ignore(i)
    let v : Array[Double] = Array::make(12, 0.0)
    for d = 0; d < 12; d = d + 1 {
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      v[d] = (st >> 11).to_double() / 9007199254740992.0 * 2.0 - 1.0
    }
    vecs.push(v)
  }
  let q = vecs[3]
  for
    metric in [
      @vector.Metric::L2,
      @vector.Metric::L1,
      @vector.Metric::Dot,
      @vector.Metric::Cosine,
    ] {
    let quant = @vector.PqQuantizer::fit(
      vecs,
      config=@vector.PqConfig::new(m=4, ksub=8, max_iters=10, metric~),
    )
    let table = quant.build_distance_table(q, metric)
    let q_norm = @vector.normalize(q)
    for i = 0; i < 10; i = i + 1 {
      let code = quant.encode(vecs[i])
      let adc = quant.adc_distance(table, code, metric)
      let dec = quant.decode(code)
      let expected = match metric {
        L2 => @vector.l2_distance(q, dec)
        L1 => @vector.l1_distance(q, dec)
        Dot => -@vector.dot(q, dec)
        Cosine => 0.5 * @vector.l2_distance_sq(q_norm, dec)
      }
      assert_true(approx_close(adc, expected, 1.0e-9))
    }
  }
}

///|
test "pq invariant: deterministic seed yields identical codebooks and codes" {
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < 24; i = i + 1 {
    let v : Array[Double] = Array::make(16, 0.0)
    v[i % 16] = 1.0
    v[(i * 3 + 1) % 16] = 0.4
    items.push(("v_\{i}", v))
  }
  let cfg = @vector.PqConfig::new(
    m=4,
    ksub=6,
    max_iters=10,
    metric=L2,
    seed=42UL,
  )
  let a = @vector.PqIndex::build(items, config=cfg)
  let b = @vector.PqIndex::build(items, config=cfg)
  assert_eq(a.quantizer, b.quantizer)
  assert_eq(a.codes, b.codes)
  assert_eq(a.search(items[7].1, k=5), b.search(items[7].1, k=5))
}

///|
test "pq invariant: from_parts reconstructs quantizer and index identically" {
  let items = [
    ("a", [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]),
    ("b", [6.0, 5.0, 4.0, 3.0, 2.0, 1.0]),
    ("c", [1.0, 0.0, 1.0, 0.0, 1.0, 0.0]),
    ("d", [0.0, 1.0, 0.0, 1.0, 0.0, 1.0]),
  ]
  let orig = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=3, ksub=2, metric=L2),
  )
  let rebuilt_q = @vector.PqQuantizer::from_parts(
    orig.quantizer.dim,
    orig.quantizer.codebooks,
  )
  assert_eq(rebuilt_q, orig.quantizer)
  let rebuilt = @vector.PqIndex::from_parts(
    orig.config,
    rebuilt_q,
    orig.ids,
    orig.codes,
  )
  assert_eq(
    rebuilt.search([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], k=4),
    orig.search([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], k=4),
  )
}

///|
test "pq invariant: non-divisible dimensions and m > dim clamp safely" {
  let vecs = [
    [1.0, 0.0, 0.0, 0.0, 0.0],
    [0.0, 1.0, 0.0, 0.0, 0.0],
    [0.0, 0.0, 1.0, 0.0, 0.0],
  ]
  // m=12 > dim=5 must clamp to m=5 with sub_lens=[1,1,1,1,1]
  let q_clamped = @vector.PqQuantizer::fit(
    vecs,
    config=@vector.PqConfig::new(m=12, ksub=3, metric=L2),
  )
  assert_eq(q_clamped.m, 5)
  assert_eq(q_clamped.sub_lens, [1, 1, 1, 1, 1])

  // D=17 split across m=5 -> [4, 4, 3, 3, 3]
  let v17 : Array[Array[Double]] = []
  for i = 0; i < 6; i = i + 1 {
    let row = Array::make(17, 0.0)
    row[i] = 1.0
    v17.push(row)
  }
  let q17 = @vector.PqQuantizer::fit(
    v17,
    config=@vector.PqConfig::new(m=5, ksub=4, metric=Cosine),
  )
  assert_eq(q17.sub_lens, [4, 4, 3, 3, 3])
  assert_eq(q17.decode(q17.encode(v17[0])).length(), 17)
}

///|
test "pq invariant: search_filtered respects selective predicates and empty matches" {
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < 50; i = i + 1 {
    let v = Array::make(8, 0.0)
    v[i % 8] = 1.0
    items.push((if i % 10 == 0 { "rare_\{i}" } else { "common_\{i}" }, v))
  }
  let pq = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=4, ksub=8, metric=Cosine),
  )
  let rare = pq.search_filtered(
    items[0].1,
    fn(id) { id.has_prefix("rare_") },
    k=5,
  )
  assert_eq(rare.length(), 5)
  for h in rare {
    assert_true(h.id.has_prefix("rare_"))
  }
  // Never-matching predicate returns empty
  assert_eq(pq.search_filtered(items[0].1, fn(_) { false }, k=5), [])
}

///|
test "pq invariant: compression ratio equals 8 * dim / m across subspace configurations" {
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < 12; i = i + 1 {
    let v = Array::make(64, 0.0)
    v[i] = 1.0
    items.push(("d_\{i}", v))
  }
  let pq4 = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=4, ksub=4),
  )
  let pq8 = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=8, ksub=4),
  )
  let pq16 = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=16, ksub=4),
  )
  let pq32 = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=32, ksub=4),
  )
  assert_eq(pq4.compression_ratio(), 128.0)
  assert_eq(pq8.compression_ratio(), 64.0)
  assert_eq(pq16.compression_ratio(), 32.0)
  assert_eq(pq32.compression_ratio(), 16.0)
}
