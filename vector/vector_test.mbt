///|
fn approx_eq(a : Double, b : Double, eps~ : Double = 1.0e-6) -> Bool {
  (a - b).abs() <= eps
}

///|
fn synth_vectors(
  count : Int32,
  dim : Int32,
  seed : UInt64,
) -> Array[(String, Array[Double])] {
  let mut state = seed
  let next_f = fn() -> Double {
    state = state ^ (state << 13)
    state = state ^ (state >> 7)
    state = state ^ (state << 17)
    let u = (state >> 11).to_double() / 9007199254740992.0
    u * 2.0 - 1.0
  }
  // Build 4 cluster centroids so nearest-neighbor structure is realistic
  let centroids : Array[Array[Double]] = []
  for ci = 0; ci < 4; ci = ci + 1 {
    ignore(ci)
    let c : Array[Double] = Array::make(dim, 0.0)
    for d = 0; d < dim; d = d + 1 {
      c[d] = next_f() * 2.0
    }
    centroids.push(c)
  }
  let out : Array[(String, Array[Double])] = []
  for i = 0; i < count; i = i + 1 {
    let c = centroids[i % 4]
    let v : Array[Double] = Array::make(dim, 0.0)
    for d = 0; d < dim; d = d + 1 {
      v[d] = c[d] + next_f() * 0.45
    }
    out.push(("v\{i}", v))
  }
  out
}

///|
test "metrics: dot, norm, normalize, cosine, L2, L1" {
  let a = [3.0, 4.0]
  let b = [4.0, 3.0]
  assert_true(approx_eq(@vector.dot(a, b), 24.0))
  assert_true(approx_eq(@vector.l2_norm(a), 5.0))
  let ua = @vector.normalize(a)
  assert_true(approx_eq(@vector.l2_norm(ua), 1.0))
  assert_true(approx_eq(@vector.cosine_similarity(a, a), 1.0))
  assert_true(approx_eq(@vector.cosine_similarity(a, [-3.0, -4.0]), -1.0))
  assert_true(approx_eq(@vector.cosine_similarity([1.0, 0.0], [0.0, 1.0]), 0.0))
  assert_true(approx_eq(@vector.l2_distance([0.0, 0.0], a), 5.0))
  assert_true(approx_eq(@vector.l1_distance([1.0, 2.0], [4.0, -2.0]), 7.0))
}

///|
test "metrics: zero vectors are safe and never produce NaN" {
  let z = [0.0, 0.0, 0.0]
  assert_eq(@vector.normalize(z), [0.0, 0.0, 0.0])
  assert_eq(@vector.cosine_similarity(z, [1.0, 2.0, 3.0]), 0.0)
  assert_true(approx_eq(@vector.distance(z, z, L2), 0.0))
  assert_true(approx_eq(@vector.similarity(z, z, L2), 1.0))
}

///|
test "metrics: distance and similarity ordering across all four metrics" {
  let q = [1.0, 0.0]
  let near = [0.9, 0.1]
  let far = [-0.5, 0.8]
  for
    m in [
      @vector.Metric::Cosine,
      @vector.Metric::Dot,
      @vector.Metric::L2,
      @vector.Metric::L1,
    ] {
    assert_true(@vector.distance(q, near, m) < @vector.distance(q, far, m))
    assert_true(@vector.similarity(q, near, m) > @vector.similarity(q, far, m))
  }
}

///|
test "sq8: encode/decode bounds and asymmetric distance accuracy" {
  let data = synth_vectors(60, 16, 12345UL)
  let raw : Array[Array[Double]] = []
  for p in data {
    raw.push(p.1)
  }
  let qz = @vector.Sq8Quantizer::fit(raw)
  assert_eq(qz.dim, 16)
  assert_eq(qz.compression_ratio(), 8.0)

  let v0 = raw[0]
  let codes = qz.encode(v0)
  assert_eq(codes.length(), 16)
  let dec = qz.decode(codes)
  for d = 0; d < 16; d = d + 1 {
    // Max quantization error per dim <= span / 255 / 2 ~ 0.03
    assert_true((v0[d] - dec[d]).abs() < 0.05)
  }

  let query = raw[1]
  let exact_l2_sq = @vector.l2_distance_sq(query, v0)
  let approx_l2_sq = qz.asymmetric_l2_sq(query, codes)
  assert_true((exact_l2_sq - approx_l2_sq).abs() < 0.6)

  let exact_dot = @vector.dot(query, v0)
  let approx_dot = qz.asymmetric_dot(query, codes)
  assert_true((exact_dot - approx_dot).abs() < 0.6)
}

///|
test "sq8 index: achieves high recall vs exact brute force on cosine & L2" {
  let items = synth_vectors(80, 16, 98765UL)
  let q = items[3].1

  let sq_cos = @vector.Sq8Index::build(items, metric=Cosine)
  assert_eq(sq_cos.len(), 80)
  let sq_hits = sq_cos.search(q, k=10)
  assert_eq(sq_hits.length(), 10)
  assert_eq(sq_hits[0].id, "v3")

  let exact_idx = @vector.HnswIndex::new(
    config=@vector.HnswConfig::new(metric=Cosine),
  )
  for p in items {
    exact_idx.upsert(p.0, p.1)
  }
  let exact_hits = exact_idx.exact_scan(q, k=10)
  let rec = @vector.recall_at_k(sq_hits, exact_hits)
  assert_true(rec >= 0.8)

  let sq_l2 = @vector.Sq8Index::build(items, metric=L2)
  let sq_l2_hits = sq_l2.search(q, k=5)
  assert_eq(sq_l2_hits[0].id, "v3")
}

///|
test "vp-tree: 100% exact recall on L2, L1, and Cosine with real node pruning" {
  let items = synth_vectors(100, 8, 20261209UL)
  let query = items[17].1

  for metric in [@vector.Metric::L2, @vector.Metric::L1, @vector.Metric::Cosine] {
    let vp = @vector.VpTree::build(items, metric~)
    assert_eq(vp.len(), 100)
    let (vp_hits, visited) = vp.search_with_stats(query, k=10)
    assert_eq(vp_hits.length(), 10)
    assert_eq(vp_hits[0].id, "v17")

    let ref_idx = @vector.HnswIndex::new(
      config=@vector.HnswConfig::new(metric~),
    )
    for p in items {
      ref_idx.upsert(p.0, p.1)
    }
    let exact_hits = ref_idx.exact_scan(query, k=10)
    let rec = @vector.recall_at_k(vp_hits, exact_hits)
    assert_eq(rec, 1.0)
    // Verify genuine triangle-inequality pruning visits strictly fewer than all 100 nodes
    assert_true(visited < 100)
  }
}

///|
test "vp-tree: handles empty, single-item, and k > n edge cases" {
  let empty = @vector.VpTree::build([])
  assert_eq(empty.len(), 0)
  assert_eq(empty.search([1.0, 0.0], k=5), [])

  let single = @vector.VpTree::build([("only", [1.0, 2.0])], metric=L2)
  let hits = single.search([1.0, 2.0], k=5)
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].id, "only")
  assert_true(approx_eq(hits[0].distance, 0.0))
}

///|
test "hnsw: deterministic build, high recall@10 on Cosine and L2" {
  let items = synth_vectors(120, 16, 424242UL)
  for metric in [@vector.Metric::Cosine, @vector.Metric::L2] {
    let idx = @vector.HnswIndex::new(
      config=@vector.HnswConfig::new(
        m=12,
        m_max0=24,
        ef_construction=64,
        ef_search=48,
        metric~,
        seed=777UL,
      ),
    )
    for p in items {
      idx.upsert(p.0, p.1)
    }
    assert_eq(idx.len(), 120)

    let mut total_recall = 0.0
    let probes = [0, 15, 37, 64, 99]
    for qi in probes {
      let q = items[qi].1
      let approx = idx.search(q, k=10)
      let exact = idx.exact_scan(q, k=10)
      assert_eq(approx.length(), 10)
      assert_eq(approx[0].id, items[qi].0)
      total_recall += @vector.recall_at_k(approx, exact)
    }
    let avg_recall = total_recall / probes.length().to_double()
    assert_true(avg_recall >= 0.90)
  }
}

///|
test "hnsw: upsert updates vectors and remove excludes soft-deleted entries" {
  let idx = @vector.HnswIndex::new()
  idx.upsert("a", [1.0, 0.0, 0.0, 0.0])
  idx.upsert("b", [0.0, 1.0, 0.0, 0.0])
  idx.upsert("c", [0.0, 0.0, 1.0, 0.0])
  assert_eq(idx.len(), 3)

  // Move "b" right next to [1, 0, 0, 0]
  idx.upsert("b", [0.99, 0.01, 0.0, 0.0])
  assert_eq(idx.len(), 3)
  let hits1 = idx.search([1.0, 0.0, 0.0, 0.0], k=2)
  assert_eq(hits1[0].id, "a")
  assert_eq(hits1[1].id, "b")

  // Remove "a": now "b" must be #1 and "a" must vanish
  assert_true(idx.remove("a"))
  assert_false(idx.remove("a"))
  assert_eq(idx.len(), 2)
  assert_true(idx.get_vector("a") is None)
  let hits2 = idx.search([1.0, 0.0, 0.0, 0.0], k=5)
  assert_eq(hits2.length(), 2)
  assert_eq(hits2[0].id, "b")
}

///|
test "hnsw: empty index and custom ef override" {
  let empty = @vector.HnswIndex::new()
  assert_eq(empty.search([1.0, 0.0], k=3), [])
  assert_eq(empty.exact_scan([1.0, 0.0], k=3), [])

  let items = synth_vectors(40, 8, 555UL)
  let idx = @vector.HnswIndex::new()
  for p in items {
    idx.upsert(p.0, p.1)
  }
  let res = idx.search(items[10].1, k=5, ef=32)
  assert_eq(res.length(), 5)
  assert_eq(res[0].id, "v10")
}

///|
test "hash embedder: deterministic unit-norm bilingual EN/ZH semantic similarity" {
  let emb = @vector.HashEmbedder::new(dim=128)
  let v_moon = emb.embed_document(
    "MoonBit Embedded Search Engine",
    "BM25F inverted index, WebAssembly vector retrieval, and RAG chunking.",
    tags=["moonbit", "wasm", "rag"],
  )
  let v_cook = emb.embed_document(
    "Italian Pasta Recipe",
    "Boil fresh tomato basil sauce with olive oil and parmesan cheese.",
    tags=["cooking", "food"],
  )
  let v_zh_search = emb.embed_document(
    "中文混合搜索引擎",
    "支持中文分词、向量召回与浏览器离线检索。",
    tags=["搜索", "向量"],
  )

  // Deterministic and unit-length
  let v_moon_2 = emb.embed_document(
    "MoonBit Embedded Search Engine",
    "BM25F inverted index, WebAssembly vector retrieval, and RAG chunking.",
    tags=["moonbit", "wasm", "rag"],
  )
  assert_eq(v_moon, v_moon_2)
  assert_true(approx_eq(@vector.l2_norm(v_moon), 1.0))

  // English semantic query matches search doc far more closely than pasta doc
  let q_en = emb.embed("WebAssembly BM25 vector search engine")
  assert_true(
    @vector.cosine_similarity(q_en, v_moon) >
    @vector.cosine_similarity(q_en, v_cook) + 0.2,
  )

  // Subword trigram resilience: typo "WebAsembly retrival" still favors v_moon
  let q_typo = emb.embed("WebAsembly retrival")
  assert_true(
    @vector.cosine_similarity(q_typo, v_moon) >
    @vector.cosine_similarity(q_typo, v_cook) + 0.1,
  )

  // Chinese query favors Chinese search doc
  let q_zh = emb.embed("中文向量离线检索")
  assert_true(
    @vector.cosine_similarity(q_zh, v_zh_search) >
    @vector.cosine_similarity(q_zh, v_cook) + 0.2,
  )
}

///|
test "hnsw + hash embedder end-to-end bilingual semantic retrieval" {
  let emb = @vector.HashEmbedder::new(dim=128)
  let idx = @vector.HnswIndex::new()
  let docs = [
    (
      "d_search", "MoonSearch Hybrid Engine", "BM25 inverted index and HNSW graph vector search.",
    ),
    (
      "d_zh", "浏览器离线向量检索", "纯 MoonBit 编译为 WASM 实现本地语义搜索与文档切块。",
    ),
    (
      "d_db", "SQL B-Tree Storage", "Transactional WAL recovery and relational join planning.",
    ),
    (
      "d_ui", "CSS Grid Layout Guide", "Responsive flexbox breakpoints and typography scales.",
    ),
  ]
  for d in docs {
    idx.upsert(d.0, emb.embed_document(d.1, d.2))
  }
  let en_hits = idx.search(emb.embed("HNSW vector inverted index"), k=2)
  assert_eq(en_hits[0].id, "d_search")
  let zh_hits = idx.search(emb.embed("WASM 本地语义搜索"), k=2)
  assert_eq(zh_hits[0].id, "d_zh")
}

///|
test "sq8: handles constant dimensions and empty input safely" {
  let empty_q = @vector.Sq8Quantizer::fit([])
  assert_eq(empty_q.dim, 0)
  assert_eq(empty_q.compression_ratio(), 1.0)

  let const_vecs = [[5.0, 1.0], [5.0, 3.0], [5.0, 2.0]]
  let q = @vector.Sq8Quantizer::fit(const_vecs)
  let code = q.encode([5.0, 2.0])
  let dec = q.decode(code)
  assert_true(approx_eq(dec[0], 5.0))
  assert_true((dec[1] - 2.0).abs() < 0.02)
}

///|
test "sq8 index: Dot and L1 metrics and empty index edge case" {
  let empty_sq = @vector.Sq8Index::build([])
  assert_eq(empty_sq.search([1.0, 0.0], k=3), [])

  let items = [
    ("a", [1.0, 0.0, 0.0]),
    ("b", [0.8, 0.2, 0.0]),
    ("c", [0.0, 0.0, 1.0]),
  ]
  let dot_idx = @vector.Sq8Index::build(items, metric=Dot)
  assert_eq(dot_idx.search([1.0, 0.0, 0.0], k=2)[0].id, "a")

  let l1_idx = @vector.Sq8Index::build(items, metric=L1)
  assert_eq(l1_idx.search([0.0, 0.0, 1.0], k=2)[0].id, "c")
}

///|
test "hnsw: supports Dot and L1 metrics and preserves live_entries" {
  let items = synth_vectors(60, 12, 88888UL)
  for metric in [@vector.Metric::Dot, @vector.Metric::L1] {
    let idx = @vector.HnswIndex::new(
      config=@vector.HnswConfig::new(metric~, seed=1234UL),
    )
    for p in items {
      idx.upsert(p.0, p.1)
    }
    let approx = idx.search(items[7].1, k=5)
    let exact = idx.exact_scan(items[7].1, k=5)
    assert_eq(approx.length(), 5)
    assert_true(@vector.recall_at_k(approx, exact) >= 0.8)
    assert_eq(idx.live_entries().length(), 60)
  }
}

///|
test "hnsw: seed=0 falls back safely and deterministic builds produce identical rankings" {
  let items = synth_vectors(45, 8, 31415UL)
  let a = @vector.HnswIndex::new(config=@vector.HnswConfig::new(seed=0UL))
  let b = @vector.HnswIndex::new(config=@vector.HnswConfig::new(seed=0UL))
  for p in items {
    a.upsert(p.0, p.1)
    b.upsert(p.0, p.1)
  }
  assert_eq(a.search(items[12].1, k=8), b.search(items[12].1, k=8))
}

///|
test "hash embedder: empty input produces zero vector and min dim clamps to 16" {
  let emb = @vector.HashEmbedder::new(dim=4)
  assert_eq(emb.dim, 16)
  let zero = emb.embed("   ")
  assert_eq(zero.length(), 16)
  assert_eq(@vector.l2_norm(zero), 0.0)
}

///|
test "recall_at_k edge cases: empty truth, partial overlap, exact match" {
  assert_eq(@vector.recall_at_k([], []), 1.0)
  let h1 : @vector.VectorHit = { id: "a", score: 1.0, distance: 0.0, }
  let h2 : @vector.VectorHit = { id: "b", score: 0.5, distance: 0.5, }
  let h3 : @vector.VectorHit = { id: "c", score: 0.2, distance: 0.8, }
  assert_eq(@vector.recall_at_k([h1, h2], [h1, h2]), 1.0)
  assert_eq(@vector.recall_at_k([h1, h3], [h1, h2]), 0.5)
}
