///|
test "hnsw: tombstone healing keeps entry point live and preserves recall after batch deletions" {
  let items = synth_vectors(160, 16, 20261217UL)
  let idx = @vector.HnswIndex::new(
    config=@vector.HnswConfig::new(
      m=12,
      m_max0=24,
      ef_construction=64,
      ef_search=48,
      metric=Cosine,
      seed=888UL,
    ),
  )
  for p in items {
    idx.upsert(p.0, p.1)
  }
  // Delete an entry-point-adjacent spread including the original entry slot 0.
  let mut removed = 0
  let mut i = 0
  while i < 160 {
    if i == 0 || i % 4 == 0 || i % 17 == 0 {
      if idx.remove(items[i].0) {
        removed += 1
      }
    }
    i += 1
  }
  assert_true(removed >= 40)
  assert_eq(idx.len(), 160 - removed)
  assert_eq(idx.tombstone_count(), removed)
  assert_true(idx.entry_point >= 0)
  assert_false(idx.deleted[idx.entry_point])
  for p in items {
    if p.0 == "v0" || p.0 == "v4" || p.0 == "v17" {
      assert_true(idx.get_vector(p.0) is None)
    }
  }

  // Live graph references must not point at deleted slots.
  let mut s = 0
  while s < idx.ids.length() {
    if !idx.deleted[s] {
      for layers in idx.neighbors[s] {
        for nb in layers {
          assert_false(idx.deleted[nb])
        }
      }
    }
    s += 1
  }

  // Recall against the live-only exact scan should remain high after healing.
  let live_queries = [1, 9, 33, 57, 91, 129]
  let mut rec = 0.0
  for qi in live_queries {
    let q = items[qi].1
    let approx = idx.search(q, k=10)
    let exact = idx.exact_scan(q, k=10)
    assert_true(approx.length() >= 10)
    rec += @vector.recall_at_k(approx, exact)
  }
  assert_true(rec / live_queries.length().to_double() >= 0.85)
}

///|
test "hnsw: compact purge tombstones, stays deterministic, and handles empty rebuild" {
  let items = synth_vectors(90, 12, 20261218UL)
  let cfg = @vector.HnswConfig::new(
    m=10,
    m_max0=20,
    ef_construction=48,
    ef_search=32,
    metric=L2,
    seed=321UL,
  )
  let idx = @vector.HnswIndex::new(config=cfg)
  for p in items {
    idx.upsert(p.0, p.1)
  }
  for i in 0..<30 {
    if i % 3 == 0 {
      let _ = idx.remove(items[i].0)
    }
  }
  let live_before = idx.live_entries()
  idx.compact()
  assert_eq(idx.tombstone_count(), 0)
  assert_eq(idx.len(), live_before.length())
  assert_eq(idx.live_entries(), live_before)

  // A fresh index built from the same live entries with the same seed must match.
  let fresh = @vector.HnswIndex::new(config=cfg)
  for p in live_before {
    fresh.upsert(p.0, p.1)
  }
  assert_eq(idx.entry_point, fresh.entry_point)
  for qi in [1, 17, 43, 77] {
    let q = items[qi].1
    assert_eq(idx.search(q, k=7), fresh.search(q, k=7))
  }

  // Upsert after compact and remove-all -> compact to empty are safe.
  idx.upsert("late", [
    0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
  ])
  assert_true(idx.get_vector("late") is Some(_))
  let all_ids : Array[String] = []
  for p in idx.live_entries() {
    all_ids.push(p.0)
  }
  for id in all_ids {
    assert_true(idx.remove(id))
  }
  assert_eq(idx.len(), 0)
  idx.compact()
  assert_eq(idx.tombstone_count(), 0)
  assert_eq(idx.search([1.0, 0.0], k=3), [])
  assert_eq(idx.exact_scan([1.0, 0.0], k=3), [])
}
