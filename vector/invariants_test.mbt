///|
fn det_vec(dim : Int32, seed : UInt64) -> Array[Double] {
  let mut st = seed
  let out : Array[Double] = Array::make(dim, 0.0)
  for d = 0; d < dim; d = d + 1 {
    st = st ^ (st << 13)
    st = st ^ (st >> 7)
    st = st ^ (st << 17)
    out[d] = (st >> 11).to_double() / 9007199254740992.0 * 2.0 - 1.0
  }
  out
}

///|
test "invariant: L2 and L1 distances satisfy identity, symmetry, non-negativity, and triangle inequality" {
  let vecs : Array[Array[Double]] = []
  for i = 0; i < 8; i = i + 1 {
    vecs.push(det_vec(12, (i + 1).to_uint64() * 2654435761UL))
  }
  for i = 0; i < vecs.length(); i = i + 1 {
    assert_eq(@vector.l2_distance(vecs[i], vecs[i]), 0.0)
    assert_eq(@vector.l1_distance(vecs[i], vecs[i]), 0.0)
    for j = 0; j < vecs.length(); j = j + 1 {
      let l2_ij = @vector.l2_distance(vecs[i], vecs[j])
      let l2_ji = @vector.l2_distance(vecs[j], vecs[i])
      assert_true(l2_ij >= 0.0)
      assert_true((l2_ij - l2_ji).abs() < 1.0e-12)
      let l1_ij = @vector.l1_distance(vecs[i], vecs[j])
      let l1_ji = @vector.l1_distance(vecs[j], vecs[i])
      assert_true(l1_ij >= 0.0)
      assert_true((l1_ij - l1_ji).abs() < 1.0e-12)
      for k = 0; k < vecs.length(); k = k + 1 {
        assert_true(
          l2_ij <=
          @vector.l2_distance(vecs[i], vecs[k]) +
          @vector.l2_distance(vecs[k], vecs[j]) +
          1.0e-9,
        )
        assert_true(
          l1_ij <=
          @vector.l1_distance(vecs[i], vecs[k]) +
          @vector.l1_distance(vecs[k], vecs[j]) +
          1.0e-9,
        )
      }
    }
  }
}

///|
test "invariant: cosine similarity stays in [-1, 1], is positive-scale invariant, and handles zero vectors" {
  let a = det_vec(16, 101UL)
  let b = det_vec(16, 202UL)
  let c = @vector.cosine_similarity(a, b)
  assert_true(c >= -1.000001 && c <= 1.000001)
  let scaled_b : Array[Double] = []
  for x in b {
    scaled_b.push(x * 7.5)
  }
  assert_true((@vector.cosine_similarity(a, scaled_b) - c).abs() < 1.0e-12)
  assert_eq(@vector.cosine_similarity([0.0, 0.0, 0.0], a), 0.0)
}

///|
test "invariant: SQ8 quantization reconstruction error stays within half-step bound per dimension" {
  let vecs : Array[Array[Double]] = []
  for i = 0; i < 40; i = i + 1 {
    vecs.push(det_vec(16, (i + 17).to_uint64() * 11400714819323198485UL))
  }
  let q = @vector.Sq8Quantizer::fit(vecs)
  for v in vecs {
    let dec = q.decode(q.encode(v))
    for d = 0; d < 16; d = d + 1 {
      let max_err = q.scales[d] * 0.5 + 1.0e-9
      assert_true((v[d] - dec[d]).abs() <= max_err)
    }
  }
}

///|
test "invariant: VP-Tree achieves 1.0 exact Recall@5 across L2, L1, and Cosine on random seeds" {
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < 80; i = i + 1 {
    items.push(("v_\{i}", det_vec(10, (i + 1).to_uint64() * 99991UL)))
  }
  for metric in [@vector.Metric::L2, @vector.Metric::L1, @vector.Metric::Cosine] {
    let vp = @vector.VpTree::build(items, metric~)
    let ref_idx = @vector.HnswIndex::new(
      config=@vector.HnswConfig::new(metric~),
    )
    for p in items {
      ref_idx.upsert(p.0, p.1)
    }
    for qi in [0, 19, 43, 71] {
      let q = items[qi].1
      let got = vp.search(q, k=5)
      let exact = ref_idx.exact_scan(q, k=5)
      assert_eq(@vector.recall_at_k(got, exact), 1.0)
    }
  }
}

///|
test "invariant: HnswIndex merge, soft-delete, and re-upsert preserve live invariants" {
  let a = @vector.HnswIndex::new()
  a.upsert("x", [1.0, 0.0, 0.0])
  a.upsert("y", [0.0, 1.0, 0.0])
  assert_true(a.remove("y"))
  assert_eq(a.len(), 1)
  assert_true(a.get_vector("y") is None)

  let b = @vector.HnswIndex::new()
  b.upsert("x", [0.0, 0.0, 1.0])
  b.upsert("z", [0.0, 1.0, 0.0])

  assert_eq(a.merge(b, overwrite=false), 1)
  assert_eq(a.len(), 2)
  assert_eq(a.get_vector("x").unwrap(), [1.0, 0.0, 0.0])
  assert_eq(a.merge(b, overwrite=true), 2)
  assert_eq(a.get_vector("x").unwrap(), [0.0, 0.0, 1.0])
}

///|
test "invariant: HashEmbedder is deterministic and produces unit L2 norm for non-empty bilingual text" {
  let emb = @vector.HashEmbedder::new(dim=64)
  for
    s in ["MoonBit WebAssembly", "纯零依赖中文检索", "Hybrid RAG BM25F"] {
    let v1 = emb.embed(s)
    let v2 = emb.embed(s)
    assert_eq(v1, v2)
    assert_eq(v1.length(), 64)
    assert_true((@vector.l2_norm(v1) - 1.0).abs() < 1.0e-9)
  }
  assert_eq(@vector.l2_norm(emb.embed("   ")), 0.0)
}
