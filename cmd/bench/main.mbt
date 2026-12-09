///|
fn make_clustered_vectors(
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
  let centroids : Array[Array[Double]] = []
  for ci = 0; ci < 6; ci = ci + 1 {
    ignore(ci)
    let c : Array[Double] = Array::make(dim, 0.0)
    for d = 0; d < dim; d = d + 1 {
      c[d] = next_f() * 2.5
    }
    centroids.push(c)
  }
  let out : Array[(String, Array[Double])] = []
  for i = 0; i < count; i = i + 1 {
    let c = centroids[i % 6]
    let v : Array[Double] = Array::make(dim, 0.0)
    for d = 0; d < dim; d = d + 1 {
      v[d] = c[d] + next_f() * 0.4
    }
    out.push(("vec_\{i}", v))
  }
  out
}

///|
fn main {
  println("=================================================================")
  println("  MoonSearch v0.1.0 Reproducible Evaluation & Benchmark Suite")
  println("=================================================================")

  // 1. Vector ANN Recall@10 & VP-Tree Pruning Benchmark (200 x 16D clustered corpus)
  let n_vecs = 200
  let dim = 16
  let items = make_clustered_vectors(n_vecs, dim, 20261209UL)
  let probes = [0, 17, 33, 51, 79, 102, 128, 155, 177, 193]

  let vp_l2 = @vector.VpTree::build(items, metric=L2)
  let vp_cos = @vector.VpTree::build(items, metric=Cosine)
  let sq8_cos = @vector.Sq8Index::build(items, metric=Cosine)
  let ivf_cos = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(
      nlist=8,
      nprobe=2,
      max_iters=15,
      metric=Cosine,
    ),
  )
  let hnsw = @vector.HnswIndex::new(
    config=@vector.HnswConfig::new(
      m=12,
      m_max0=24,
      ef_construction=64,
      ef_search=48,
      metric=Cosine,
      seed=2026UL,
    ),
  )
  let hnsw_l2 = @vector.HnswIndex::new(
    config=@vector.HnswConfig::new(metric=L2, seed=2026UL),
  )
  for p in items {
    hnsw.upsert(p.0, p.1)
    hnsw_l2.upsert(p.0, p.1)
  }

  let mut vp_l2_rec = 0.0
  let mut vp_l2_vis = 0
  let mut vp_cos_rec = 0.0
  let mut vp_cos_vis = 0
  let mut sq8_rec = 0.0
  let mut ivf_p2_rec = 0.0
  let mut ivf_p2_scan = 0
  let mut hnsw_ef16 = 0.0
  let mut hnsw_ef32 = 0.0
  let mut hnsw_ef64 = 0.0

  for qi in probes {
    let q = items[qi].1
    let exact_cos = hnsw.exact_scan(q, k=10)
    let exact_l2 = hnsw_l2.exact_scan(q, k=10)

    let (vl, vis_l) = vp_l2.search_with_stats(q, k=10)
    vp_l2_rec += @vector.recall_at_k(vl, exact_l2)
    vp_l2_vis += vis_l

    let (vc, vis_c) = vp_cos.search_with_stats(q, k=10)
    vp_cos_rec += @vector.recall_at_k(vc, exact_cos)
    vp_cos_vis += vis_c

    sq8_rec += @vector.recall_at_k(sq8_cos.search(q, k=10), exact_cos)
    let (ivf_h, ivf_sc) = ivf_cos.search_with_stats(q, k=10, nprobe=2)
    ivf_p2_rec += @vector.recall_at_k(ivf_h, exact_cos)
    ivf_p2_scan += ivf_sc
    hnsw_ef16 += @vector.recall_at_k(hnsw.search(q, k=10, ef=16), exact_cos)
    hnsw_ef32 += @vector.recall_at_k(hnsw.search(q, k=10, ef=32), exact_cos)
    hnsw_ef64 += @vector.recall_at_k(hnsw.search(q, k=10, ef=64), exact_cos)
  }

  let pn = probes.length().to_double()
  println(
    "\n[1] Vector Index Evaluation (N=\{n_vecs}, D=\{dim}, K=10, \{probes.length()} probes)",
  )
  println(
    "  VP-Tree (L2)      : Recall@10=\{vp_l2_rec / pn} | avg_visited=\{vp_l2_vis.to_double() / pn}/\{n_vecs}",
  )
  println(
    "  VP-Tree (Cosine)  : Recall@10=\{vp_cos_rec / pn} | avg_visited=\{vp_cos_vis.to_double() / pn}/\{n_vecs}",
  )
  println(
    "  SQ8 ADC (Cosine)  : Recall@10=\{sq8_rec / pn} | payload_compression=\{sq8_cos.quantizer.compression_ratio()}x",
  )
  println(
    "  IVF-Flat (8c, p=2): Recall@10=\{ivf_p2_rec / pn} | avg_scanned=\{ivf_p2_scan.to_double() / pn}/\{n_vecs}",
  )
  println("  HNSW-lite (ef=16) : Recall@10=\{hnsw_ef16 / pn}")
  println("  HNSW-lite (ef=32) : Recall@10=\{hnsw_ef32 / pn}")
  println("  HNSW-lite (ef=64) : Recall@10=\{hnsw_ef64 / pn}")

  // 2. Bilingual EN/ZH RAG Retrieval NDCG@5 & MMR Diversity Evaluation
  let engine = @moonsearch.SearchEngine::new()
  let corpus : Array[(String, String, String, Array[String])] = [
    (
      "rag_core",
      "Hybrid BM25F and Vector RAG Retrieval",
      "Combining BM25F lexical search with HNSW vector embeddings via RRF maximizes RAG precision and recall.",
      ["rag", "bm25", "vector"],
    ),
    (
      "rag_dup",
      "Hybrid BM25F and Vector RAG Overview",
      "Combining BM25F lexical search with HNSW vector embeddings via RRF improves RAG precision and recall.",
      ["rag", "bm25", "vector"],
    ),
    (
      "rag_chunk",
      "Markdown Heading-Aware RAG Chunking",
      "Hierarchical heading breadcrumbs and sentence-boundary sliding overlap preserve semantic context for LLM retrieval.",
      ["rag", "chunker"],
    ),
    (
      "rag_mmr",
      "MMR Diversity Reranking for LLM Context",
      "Maximal Marginal Relevance removes near-duplicate passages from top-K RAG context windows.",
      ["rag", "mmr"],
    ),
    (
      "zh_rag",
      "中英双语混合检索与向量召回实战",
      "纯 MoonBit 引擎融合 BM25 关键词打分与向量相似度，实现离线浏览器知识库检索与高亮摘要。",
      ["中文", "rag", "向量"],
    ),
    (
      "zh_chunk",
      "中文 Markdown 文档分块与高亮策略",
      "按中文句号问号切分长文档并合并重叠二元语法跨度，输出整洁的上下文匹配摘要。",
      ["中文", "rag", "切片"],
    ),
    (
      "codec_bin",
      "MSCH Binary Snapshot Codec with CRC32",
      "Varint and delta encoding compress inverted posting lists while CRC32 detects bit-level corruption.",
      ["codec", "crc32"],
    ),
    (
      "dsl_spec",
      "Lucene-Style Boolean Query DSL",
      "Supports AND, OR, NOT, field filters, phrase proximity slop, wildcards, and fuzzy edit distance.",
      ["dsl", "query"],
    ),
    (
      "sql_wal",
      "Relational Database WAL Recovery",
      "Write-ahead logging guarantees ACID durability for B-tree page storage engines.",
      ["database", "sql"],
    ),
    (
      "css_grid",
      "Responsive Web Typography and CSS Grid",
      "Modern browser layouts use fluid grid tracks and accessible color contrast ratios.",
      ["css", "frontend"],
    ),
  ]
  for doc in corpus {
    engine.add_document(doc.0, doc.1, doc.2, tags=doc.3)
  }

  let queries : Array[(String, Array[(String, Double)])] = [
    (
      "hybrid BM25F vector RAG retrieval",
      [
        ("rag_core", 3.0),
        ("rag_dup", 2.0),
        ("rag_mmr", 2.0),
        ("rag_chunk", 1.5),
        ("zh_rag", 1.0),
      ],
    ),
    (
      "中文 离线 向量 混合检索",
      [("zh_rag", 3.0), ("zh_chunk", 2.0), ("rag_core", 1.0)],
    ),
    ("varint delta CRC32 snapshot compression", [("codec_bin", 3.0)]),
  ]

  let mut bm25_ndcg = 0.0
  let mut vec_ndcg = 0.0
  let mut rrf_ndcg = 0.0
  let mut mmr_ndcg = 0.0
  let mut rrf_div = 0.0
  let mut mmr_div = 0.0

  let all_vecs : Map[String, Array[Double]] = Map([])
  for entry in engine.vector_index.live_entries() {
    all_vecs.set(entry.0, entry.1)
  }

  for qpair in queries {
    let (q, rel_list) = qpair
    let rel_map : Map[String, Double] = Map([])
    for r in rel_list {
      rel_map.set(r.0, r.1)
    }

    let lex_only = @hybrid.fuse_hits(engine.search(q, limit=5), [], limit=5)
    let vec_only = @hybrid.fuse_hits(
      [],
      engine.search_semantic(q, limit=5),
      limit=5,
    )
    let hyb_rrf = engine.search_hybrid(q, limit=5, highlight=false)
    let hyb_mmr = engine.search_hybrid(
      q,
      limit=5,
      mmr_lambda=Some(0.6),
      highlight=false,
    )

    bm25_ndcg += @hybrid.ndcg_at_k(lex_only, rel_map, k=5)
    vec_ndcg += @hybrid.ndcg_at_k(vec_only, rel_map, k=5)
    rrf_ndcg += @hybrid.ndcg_at_k(hyb_rrf, rel_map, k=5)
    mmr_ndcg += @hybrid.ndcg_at_k(hyb_mmr, rel_map, k=5)

    let rrf_ids : Array[String] = []
    for h in hyb_rrf {
      rrf_ids.push(h.doc_id)
    }
    let mmr_ids : Array[String] = []
    for h in hyb_mmr {
      mmr_ids.push(h.doc_id)
    }
    rrf_div += @hybrid.average_pairwise_diversity(rrf_ids, all_vecs)
    mmr_div += @hybrid.average_pairwise_diversity(mmr_ids, all_vecs)
  }

  let qn = queries.length().to_double()
  println(
    "\n[2] Bilingual RAG Quality Evaluation (NDCG@5 & Pairwise Diversity)",
  )
  println("  Lexical BM25F only      : NDCG@5=\{bm25_ndcg / qn}")
  println("  Vector HNSW only        : NDCG@5=\{vec_ndcg / qn}")
  println(
    "  Hybrid RRF (k=60)       : NDCG@5=\{rrf_ndcg / qn} | diversity=\{rrf_div / qn}",
  )
  println(
    "  Hybrid RRF + MMR (0.6)  : NDCG@5=\{mmr_ndcg / qn} | diversity=\{mmr_div / qn}",
  )

  // 3. Binary MSCH Snapshot Compression & Integrity Verification
  let snap_bytes = engine.to_snapshot_bytes()
  let ratio = @codec.posting_compression_ratio(engine.index)
  let ok = match @moonsearch.SearchEngine::from_snapshot_bytes(snap_bytes) {
    Ok(restored) => restored.doc_count() == engine.doc_count()
    Err(_) => false
  }
  println("\n[3] Binary MSCH Snapshot Persistence")
  println(
    "  Corpus docs=\{engine.doc_count()}, vocab=\{engine.vocab_size()}, vectors=\{engine.vector_count()}",
  )
  println(
    "  Snapshot size=\{snap_bytes.length()} bytes | posting_compression=\{ratio}x | crc32_roundtrip=\{ok}",
  )
}
