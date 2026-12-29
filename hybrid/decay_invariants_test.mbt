///|
test "decay invariant: Gaussian vs Exponential crossover at dist == scale" {
  let exp_cfg = @hybrid.DecayConfig::exponential(
    origin=0.0,
    scale=10.0,
    decay=0.5,
    weight=1.0,
  )
  let gauss_cfg = @hybrid.DecayConfig::gaussian(
    origin=0.0,
    scale=10.0,
    decay=0.5,
    weight=1.0,
  )
  let lin_cfg = @hybrid.DecayConfig::linear(
    origin=0.0,
    scale=10.0,
    decay=0.5,
    weight=1.0,
  )

  // Inside scale (0 < d < 10): (d/s)^2 < (d/s), so Gaussian > Exponential
  let g_in = @hybrid.compute_decay_factor(5.0, gauss_cfg)
  let e_in = @hybrid.compute_decay_factor(5.0, exp_cfg)
  assert_true(g_in > e_in)

  // Outside scale (d > 10): (d/s)^2 > (d/s), so Gaussian < Exponential
  let g_out = @hybrid.compute_decay_factor(15.0, gauss_cfg)
  let e_out = @hybrid.compute_decay_factor(15.0, exp_cfg)
  assert_true(g_out < e_out)

  // Linear drops below both Exponential and Gaussian far from origin (hits 0 at d=20)
  let l_far = @hybrid.compute_decay_factor(25.0, lin_cfg)
  let e_far = @hybrid.compute_decay_factor(25.0, exp_cfg)
  assert_eq(l_far, 0.0)
  assert_true(e_far > 0.0)
}

///|
test "decay invariant: extreme or degenerate DecayConfig values are sanitized without NaN" {
  let bad_configs : Array[@hybrid.DecayConfig] = [
    @hybrid.DecayConfig::new(
      curve=Exponential,
      origin=10.0,
      scale=0.0,
      offset=-5.0,
      decay=0.0,
      weight=-1.0,
      missing_factor=2.5,
    ),
    @hybrid.DecayConfig::new(
      curve=Gaussian,
      origin=10.0,
      scale=-3.0,
      offset=0.0,
      decay=1.5,
      weight=3.0,
      missing_factor=-0.4,
    ),
    @hybrid.DecayConfig::new(
      curve=Linear,
      origin=10.0,
      scale=-1.0,
      offset=-1.0,
      decay=-0.5,
      weight=0.5,
      missing_factor=0.5,
    ),
  ]
  for cfg in bad_configs {
    assert_true(cfg.scale > 0.0)
    assert_true(cfg.offset >= 0.0)
    assert_true(cfg.weight >= 0.0 && cfg.weight <= 1.0)
    assert_true(cfg.missing_factor >= 0.0 && cfg.missing_factor <= 1.0)
    for x in [-1000.0, 0.0, 10.0, 11.0, 1000.0] {
      let f = @hybrid.compute_decay_factor(x, cfg)
      assert_true(f >= 0.0 && f <= 1.0)
    }
  }
}

///|
test "decay invariant: parse_iso_date_days obeys Gregorian century leap-year rules" {
  // 1900 and 2100 are NOT leap years; 2000 and 2400 ARE leap years
  assert_eq(@hybrid.parse_iso_date_days("1900-02-29"), None)
  assert_true(@hybrid.parse_iso_date_days("2000-02-29") is Some(_))
  assert_eq(@hybrid.parse_iso_date_days("2100-02-29"), None)
  assert_true(@hybrid.parse_iso_date_days("2400-02-29") is Some(_))

  // Verify 2000-02-28 -> 2000-02-29 -> 2000-03-01 are strictly consecutive days
  let d1 = @hybrid.parse_iso_date_days("2000-02-28").unwrap()
  let d2 = @hybrid.parse_iso_date_days("2000-02-29").unwrap()
  let d3 = @hybrid.parse_iso_date_days("2000-03-01").unwrap()
  assert_eq(d2 - d1, 1.0)
  assert_eq(d3 - d2, 1.0)
}

///|
test "decay invariant: apply_decay tie-breaks deterministically in lexicographic order and handles empty hits" {
  let cfg = @hybrid.DecayConfig::exponential(
    origin=2026.0,
    scale=2.0,
    weight=0.5,
  )
  assert_eq(@hybrid.apply_decay([], Map([]), "year", cfg), [])

  let docs : Map[String, @inverted.Document] = Map([
    (
      "doc_10",
      @inverted.Document::new(
        "doc_10",
        "A",
        "B",
        metadata=Map([("year", "2026")]),
      ),
    ),
    (
      "doc_2",
      @inverted.Document::new(
        "doc_2",
        "A",
        "B",
        metadata=Map([("year", "2026")]),
      ),
    ),
    (
      "doc_1",
      @inverted.Document::new(
        "doc_1",
        "A",
        "B",
        metadata=Map([("year", "2026")]),
      ),
    ),
  ])
  let mk = fn(id : String) -> @hybrid.HybridHit {
    {
      doc_id: id,
      score: 1.0,
      lexical_score: 0.8,
      vector_score: 0.2,
      lexical_rank: 1,
      vector_rank: 1,
      matched_terms: ["a"],
      snippet: "snip",
    }
  }
  let res = @hybrid.apply_decay(
    [mk("doc_2"), mk("doc_10"), mk("doc_1")],
    docs,
    "year",
    cfg,
  )
  // True lexicographic order: "doc_1" < "doc_10" < "doc_2"
  assert_eq(res[0].doc_id, "doc_1")
  assert_eq(res[1].doc_id, "doc_10")
  assert_eq(res[2].doc_id, "doc_2")
}

///|
test "decay invariant: apply_decay preserves ranks, channel scores, matched_terms, and snippet verbatim" {
  let doc = @inverted.Document::new(
    "keep",
    "Title",
    "Body",
    metadata=Map([("year", "2024")]),
  )
  let orig : @hybrid.HybridHit = {
    doc_id: "keep",
    score: 2.0,
    lexical_score: 1.5,
    vector_score: 0.91,
    lexical_rank: 2,
    vector_rank: 3,
    matched_terms: ["alpha", "beta"],
    snippet: "hello <mark>alpha</mark>",
  }
  let cfg = @hybrid.DecayConfig::exponential(
    origin=2026.0,
    scale=2.0,
    decay=0.5,
    weight=1.0,
  )
  let out = @hybrid.apply_decay([orig], Map([("keep", doc)]), "year", cfg)
  assert_eq(out.length(), 1)
  // At distance=2 == scale, factor=0.5, weight=1.0 -> score halved from 2.0 to 1.0
  let diff = if out[0].score >= 1.0 {
    out[0].score - 1.0
  } else {
    1.0 - out[0].score
  }
  assert_true(diff < 1.0e-9)
  assert_eq(out[0].lexical_score, 1.5)
  assert_eq(out[0].vector_score, 0.91)
  assert_eq(out[0].lexical_rank, 2)
  assert_eq(out[0].vector_rank, 3)
  assert_eq(out[0].matched_terms, ["alpha", "beta"])
  assert_eq(out[0].snippet, "hello <mark>alpha</mark>")
}
