///|
fn approx_eq(a : Double, b : Double, eps : Double) -> Bool {
  let d = if a >= b { a - b } else { b - a }
  d <= eps
}

///|
test "parse_iso_date_days handles Unix epoch, leap years, timestamps, and invalid dates" {
  assert_eq(@hybrid.parse_iso_date_days("1970-01-01"), Some(0.0))
  assert_eq(@hybrid.parse_iso_date_days("1970-01-02"), Some(1.0))
  assert_eq(@hybrid.parse_iso_date_days("1969-12-31"), Some(-1.0))

  // Leap year 2024 vs non-leap 2025
  let feb28_24 = @hybrid.parse_iso_date_days("2024-02-28").unwrap()
  let feb29_24 = @hybrid.parse_iso_date_days("2024-02-29").unwrap()
  let mar01_24 = @hybrid.parse_iso_date_days("2024-03-01").unwrap()
  assert_eq(feb29_24 - feb28_24, 1.0)
  assert_eq(mar01_24 - feb29_24, 1.0)
  assert_eq(@hybrid.parse_iso_date_days("2025-02-29"), None)

  // Full year span (2025 non-leap = 365 days, 2024 leap = 366 days)
  let y24 = @hybrid.parse_iso_date_days("2024-01-01").unwrap()
  let y25 = @hybrid.parse_iso_date_days("2025-01-01").unwrap()
  let y26 = @hybrid.parse_iso_date_days("2026-01-01").unwrap()
  assert_eq(y25 - y24, 366.0)
  assert_eq(y26 - y25, 365.0)

  // ISO-8601 timestamp suffix accepted; malformed dates rejected
  assert_eq(
    @hybrid.parse_iso_date_days("2026-12-14T18:30:00Z"),
    @hybrid.parse_iso_date_days("2026-12-14"),
  )
  assert_eq(
    @hybrid.parse_iso_date_days("2026-12-14 08:00:00"),
    @hybrid.parse_iso_date_days("2026-12-14"),
  )
  assert_eq(@hybrid.parse_iso_date_days("2026-12-14extra"), None)
  assert_eq(@hybrid.parse_iso_date_days("2026-13-01"), None)
  assert_eq(@hybrid.parse_iso_date_days("2026-04-31"), None)
  assert_eq(@hybrid.parse_iso_date_days("not-a-date"), None)

  // parse_decay_value handles both numeric strings and ISO dates
  assert_eq(@hybrid.parse_decay_value("2026"), Some(2026.0))
  assert_eq(@hybrid.parse_decay_value(" -4.25 "), Some(-4.25))
  assert_eq(
    @hybrid.parse_decay_value("2026-06-01"),
    @hybrid.parse_iso_date_days("2026-06-01"),
  )
}

///|
test "compute_decay_factor satisfies exact calibration, grace offset, symmetry, and monotonicity" {
  let curves : Array[@hybrid.DecayConfig] = [
    @hybrid.DecayConfig::exponential(
      origin=100.0,
      scale=10.0,
      offset=2.0,
      decay=0.5,
      weight=1.0,
    ),
    @hybrid.DecayConfig::gaussian(
      origin=100.0,
      scale=10.0,
      offset=2.0,
      decay=0.5,
      weight=1.0,
    ),
    @hybrid.DecayConfig::linear(
      origin=100.0,
      scale=10.0,
      offset=2.0,
      decay=0.5,
      weight=1.0,
    ),
  ]

  for cfg in curves {
    // At origin and within offset window -> exact 1.0
    assert_true(
      approx_eq(@hybrid.compute_decay_factor(100.0, cfg), 1.0, 1.0e-12),
    )
    assert_true(
      approx_eq(@hybrid.compute_decay_factor(98.0, cfg), 1.0, 1.0e-12),
    )
    assert_true(
      approx_eq(@hybrid.compute_decay_factor(102.0, cfg), 1.0, 1.0e-12),
    )

    // At origin ± (offset + scale) -> exact `decay` (0.5)
    assert_true(approx_eq(@hybrid.compute_decay_factor(88.0, cfg), 0.5, 1.0e-9))
    assert_true(
      approx_eq(@hybrid.compute_decay_factor(112.0, cfg), 0.5, 1.0e-9),
    )

    // Symmetry and strict monotonic non-increase away from origin
    let mut prev = 1.0
    for step = 1; step <= 30; step = step + 1 {
      let lo = @hybrid.compute_decay_factor(100.0 - step.to_double(), cfg)
      let hi = @hybrid.compute_decay_factor(100.0 + step.to_double(), cfg)
      assert_true(approx_eq(lo, hi, 1.0e-12))
      assert_true(lo <= prev + 1.0e-12)
      assert_true(lo >= 0.0 && lo <= 1.0)
      prev = lo
    }
  }

  // Linear curve clamps cleanly to 0.0 beyond 2 * scale when decay=0.5
  let lin = curves[2]
  assert_true(approx_eq(@hybrid.compute_decay_factor(78.0, lin), 0.0, 1.0e-12))
  assert_true(approx_eq(@hybrid.compute_decay_factor(0.0, lin), 0.0, 1.0e-12))
}

///|
test "apply_decay reranks fresher documents ahead of stale documents and honors weight=0 & missing fallback" {
  let d_old = @inverted.Document::new(
    "doc_2022",
    "Old Architecture",
    "Hybrid search notes",
    metadata=Map([("published", "2022-01-01")]),
  )
  let d_new = @inverted.Document::new(
    "doc_2026",
    "New Architecture",
    "Hybrid search notes",
    metadata=Map([("published", "2026-12-01")]),
  )
  let d_missing = @inverted.Document::new(
    "doc_nodate", "Undated", "Hybrid search notes",
  )
  let docs : Map[String, @inverted.Document] = Map([
    ("doc_2022", d_old),
    ("doc_2026", d_new),
    ("doc_nodate", d_missing),
  ])

  let mk_hit = fn(id : String, score : Double) -> @hybrid.HybridHit {
    {
      doc_id: id,
      score,
      lexical_score: score,
      vector_score: 0.0,
      lexical_rank: 1,
      vector_rank: -1,
      matched_terms: ["hybrid"],
      snippet: "",
    }
  }

  // Old doc starts with slightly higher base score (1.05 vs 1.00)
  let hits = [
    mk_hit("doc_2022", 1.05),
    mk_hit("doc_2026", 1.0),
    mk_hit("doc_nodate", 1.0),
  ]
  let origin = @hybrid.parse_iso_date_days("2026-12-14").unwrap()

  // Exponential decay with 365-day half-life and weight=0.6 promotes 2026 doc to #1
  let cfg = @hybrid.DecayConfig::exponential(
    origin~,
    scale=365.0,
    decay=0.5,
    weight=0.6,
    missing_factor=0.3,
  )
  let reranked = @hybrid.apply_decay(hits, docs, "published", cfg)
  assert_eq(reranked.length(), 3)
  assert_eq(reranked[0].doc_id, "doc_2026")
  // doc_nodate gets multiplier (0.4 + 0.6 * 0.3) = 0.58 -> 0.58
  // doc_2022 is ~4.95 years old -> factor ~ 0.032 -> mult ~ 0.419 -> ~0.440
  assert_eq(reranked[1].doc_id, "doc_nodate")
  assert_eq(reranked[2].doc_id, "doc_2022")
  assert_true(reranked[0].score > reranked[1].score)
  assert_true(reranked[1].score > reranked[2].score)

  // weight=0.0 is an exact score identity
  let noop_cfg = @hybrid.DecayConfig::gaussian(origin~, scale=365.0, weight=0.0)
  let unchanged = @hybrid.apply_decay(hits, docs, "published", noop_cfg)
  assert_eq(unchanged[0].doc_id, "doc_2022")
  assert_true(approx_eq(unchanged[0].score, 1.05, 1.0e-12))
  assert_true(approx_eq(unchanged[1].score, 1.0, 1.0e-12))
}
