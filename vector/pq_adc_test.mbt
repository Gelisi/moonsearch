///|
test "PQ8 ADC optimization matches explicit lookup sums and truncated codes across metrics" {
  let vectors : Array[Array[Double]] = []
  let mut st = 424242UL
  for i = 0; i < 12; i = i + 1 {
    let v : Array[Double] = []
    for d = 0; d < 8; d = d + 1 {
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      v.push((st % 200UL).to_double() / 100.0 - 1.0)
    }
    ignore(i)
    vectors.push(v)
  }
  let query : Array[Double] = [0.3, -0.2, 0.8, 0.1, -0.5, 0.4, 0.2, -0.7]
  let metrics : Array[@vector.Metric] = [
    @vector.Metric::Cosine,
    @vector.Metric::Dot,
    @vector.Metric::L2,
    @vector.Metric::L1,
  ]
  for metric in metrics {
    let config = @vector.PqConfig::new(m=4, ksub=4, max_iters=8, metric~)
    let prepped : Array[Array[Double]] = []
    for v in vectors {
      match metric {
        Cosine => prepped.push(@vector.normalize(v))
        _ => prepped.push(v)
      }
    }
    let quantizer = @vector.PqQuantizer::fit(prepped, config~)
    let table = quantizer.build_distance_table(query, metric)
    let codes = quantizer.encode(prepped[0])
    let raw = quantizer.adc_distance(table, codes, metric)
    // Explicit manual table summation
    let mut acc = 0.0
    for s = 0; s < quantizer.m; s = s + 1 {
      acc += table[s][codes[s].to_int()]
    }
    let expected = match metric {
      Cosine => 0.5 * acc
      Dot => -acc
      L2 => if acc > 0.0 { acc.sqrt() } else { 0.0 }
      L1 => acc
    }
    assert_true((raw - expected).abs() < 1.0e-12)
    // Truncated malformed code array safely sums only the available prefix
    let short : Array[Byte] = [codes[0], codes[1]]
    let raw_short = quantizer.adc_distance(table, short, metric)
    let mut acc_short = 0.0
    for s = 0; s < 2; s = s + 1 {
      acc_short += table[s][short[s].to_int()]
    }
    let expected_short = match metric {
      Cosine => 0.5 * acc_short
      Dot => -acc_short
      L2 => if acc_short > 0.0 { acc_short.sqrt() } else { 0.0 }
      L1 => acc_short
    }
    assert_true((raw_short - expected_short).abs() < 1.0e-12)
    // Empty code array yields metric zero
    assert_eq(quantizer.adc_distance(table, [], metric), 0.0)
  }
}

///|
test "PqIndex search matches explicit ADC brute-force ranking across all metrics" {
  let vectors : Array[Array[Double]] = []
  let mut st = 77665541UL
  for i = 0; i < 24; i = i + 1 {
    let v : Array[Double] = []
    for d = 0; d < 8; d = d + 1 {
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      v.push((st % 200UL).to_double() / 100.0 - 1.0)
    }
    ignore(i)
    vectors.push(v)
  }
  let ids : Array[String] = []
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < vectors.length(); i = i + 1 {
    let id = "v_\{i}"
    ids.push(id)
    items.push((id, vectors[i]))
  }
  let query : Array[Double] = [0.2, -0.4, 0.6, 0.3, -0.1, 0.7, -0.5, 0.2]
  let metrics : Array[@vector.Metric] = [
    @vector.Metric::Cosine,
    @vector.Metric::Dot,
    @vector.Metric::L2,
    @vector.Metric::L1,
  ]
  for metric in metrics {
    let config = @vector.PqConfig::new(m=4, ksub=6, max_iters=10, metric~)
    let index = @vector.PqIndex::build(items, config~)
    let actual = index.search(query, k=6)
    // Recompute brute-force ADC ranking using the same trained quantizer and codes
    let prepped : Array[Array[Double]] = []
    for v in vectors {
      match metric {
        Cosine => prepped.push(@vector.normalize(v))
        _ => prepped.push(v)
      }
    }
    let quantizer = @vector.PqQuantizer::fit(prepped, config~)
    // PqIndex::build uses its own deterministic fit over the same prepped vectors
    let table = quantizer.build_distance_table(query, metric)
    let brute : Array[@vector.VectorHit] = []
    for i = 0; i < prepped.length(); i = i + 1 {
      let codes = quantizer.encode(prepped[i])
      let dist = quantizer.adc_distance(table, codes, metric)
      brute.push({
        id: ids[i],
        score: @vector.distance_to_similarity(dist, metric),
        distance: dist,
      })
    }
    let expected = @vector.sort_and_truncate_vector_hits(brute, 6)
    assert_eq(actual.length(), expected.length())
    for i = 0; i < actual.length(); i = i + 1 {
      assert_eq(actual[i].id, expected[i].id)
      assert_true((actual[i].distance - expected[i].distance).abs() < 1.0e-12)
      assert_true((actual[i].score - expected[i].score).abs() < 1.0e-12)
    }
  }
}
