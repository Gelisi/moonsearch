///|
fn make_clustered_vectors(
  count : Int32,
  dim : Int32,
  clusters : Int32,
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
  for ci = 0; ci < clusters; ci = ci + 1 {
    ignore(ci)
    let c : Array[Double] = Array::make(dim, 0.0)
    for d = 0; d < dim; d = d + 1 {
      c[d] = next_f() * 2.5
    }
    centroids.push(c)
  }
  let out : Array[(String, Array[Double])] = []
  for i = 0; i < count; i = i + 1 {
    let c = centroids[i % clusters]
    let v : Array[Double] = Array::make(dim, 0.0)
    for d = 0; d < dim; d = d + 1 {
      v[d] = c[d] + next_f() * 0.35
    }
    out.push(("vec_\{i}", v))
  }
  out
}

///|
fn main {
  println("=================================================================")
  println("  MoonSearch v0.5.0 Reproducible Evaluation & Benchmark Suite")
  println("=================================================================")

  // 1. Vector ANN Recall@10 & Pruning Benchmark (500 x 16D clustered corpus)
  let n_vecs = 500
  let dim = 16
  let items = make_clustered_vectors(n_vecs, dim, 12, 20261211UL)
  let probes : Array[Int32] = []
  for p = 0; p < 20; p = p + 1 {
    probes.push(p * 24 + 5)
  }

  let vp_l2 = @vector.VpTree::build(items, metric=L2)
  let vp_cos = @vector.VpTree::build(items, metric=Cosine)
  let sq8_cos = @vector.Sq8Index::build(items, metric=Cosine)
  let ivf_cos = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(
      nlist=12,
      nprobe=3,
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
  let mut ivf_p3_rec = 0.0
  let mut ivf_p3_scan = 0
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
    let (ivf_h, ivf_sc) = ivf_cos.search_with_stats(q, k=10, nprobe=3)
    ivf_p3_rec += @vector.recall_at_k(ivf_h, exact_cos)
    ivf_p3_scan += ivf_sc
    hnsw_ef16 += @vector.recall_at_k(hnsw.search(q, k=10, ef=16), exact_cos)
    hnsw_ef32 += @vector.recall_at_k(hnsw.search(q, k=10, ef=32), exact_cos)
    hnsw_ef64 += @vector.recall_at_k(hnsw.search(q, k=10, ef=64), exact_cos)
  }

  let pn = probes.length().to_double()
  println(
    "\n[1] Vector Index Evaluation (N=\{n_vecs}, D=\{dim}, K=10, \{probes.length()} probes)",
  )
  println(
    "  VP-Tree (L2)       : Recall@10=\{vp_l2_rec / pn} | avg_visited=\{vp_l2_vis.to_double() / pn}/\{n_vecs}",
  )
  println(
    "  VP-Tree (Cosine)   : Recall@10=\{vp_cos_rec / pn} | avg_visited=\{vp_cos_vis.to_double() / pn}/\{n_vecs}",
  )
  println(
    "  SQ8 ADC (Cosine)   : Recall@10=\{sq8_rec / pn} | payload_compression=\{sq8_cos.quantizer.compression_ratio()}x",
  )
  println(
    "  IVF-Flat (12c, p=3): Recall@10=\{ivf_p3_rec / pn} | avg_scanned=\{ivf_p3_scan.to_double() / pn}/\{n_vecs}",
  )
  println("  HNSW-lite (ef=16)  : Recall@10=\{hnsw_ef16 / pn}")
  println("  HNSW-lite (ef=32)  : Recall@10=\{hnsw_ef32 / pn}")
  println("  HNSW-lite (ef=64)  : Recall@10=\{hnsw_ef64 / pn}")

  // 2. Bilingual EN/ZH RAG Retrieval NDCG@5, Cross-Lingual Synonyms & MMR Diversity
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
      ["rag", "chunker", "llm"],
    ),
    (
      "rag_mmr",
      "MMR Diversity Reranking for LLM Context",
      "Maximal Marginal Relevance removes near-duplicate passages from top-K LLM RAG context windows.",
      ["rag", "mmr", "llm"],
    ),
    (
      "wasm_edge",
      "Compact WebAssembly Edge Search Runtime",
      "Running zero-dependency WebAssembly search modules inside browser workers and edge sandboxes.",
      ["wasm", "edge"],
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
      "MSCH v3 Binary Snapshot Codec with SQ8, Delta Frames and CRC32",
      "Varint and delta encoding compress inverted posting lists while SQ8 quantizes vectors and CRC32 detects corruption.",
      ["codec", "crc32", "sq8"],
    ),
    (
      "dsl_spec",
      "Lucene-Style Boolean and Range Query DSL",
      "Supports AND, OR, NOT, field filters, numeric range intervals, phrase proximity slop, wildcards, and fuzzy edit distance.",
      ["dsl", "query", "range"],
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
    (
      "大模型 wasm",
      [("rag_mmr", 3.0), ("rag_chunk", 2.5), ("wasm_edge", 2.5)],
    ),
  ]

  let mut bm25_ndcg = 0.0
  let mut bm25p_ndcg = 0.0
  let mut syn_ndcg = 0.0
  let mut vec_ndcg = 0.0
  let mut rrf_ndcg = 0.0
  let mut rrf_syn_ndcg = 0.0
  let mut rrf_syn_mrr = 0.0
  let mut rrf_syn_ap = 0.0
  let mut mmr_ndcg = 0.0
  let mut rrf_div = 0.0
  let mut mmr_div = 0.0
  let default_syns = @tokenizer.SynonymMap::default_tech()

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
    let bm25p_only = @hybrid.fuse_hits(
      engine.search(q, limit=5, model=Bm25Plus(delta=1.0)),
      [],
      limit=5,
    )
    let syn_only = @hybrid.fuse_hits(
      engine.search_with_synonyms(q, synonyms=default_syns, limit=5),
      [],
      limit=5,
    )
    let vec_only = @hybrid.fuse_hits(
      [],
      engine.search_semantic(q, limit=5),
      limit=5,
    )
    let hyb_rrf = engine.search_hybrid(q, limit=5, highlight=false)
    let hyb_rrf_syn = engine.search_hybrid(
      q,
      limit=5,
      synonyms=Some(default_syns),
      highlight=false,
    )
    let hyb_mmr = engine.search_hybrid(
      q,
      limit=5,
      mmr_lambda=Some(0.6),
      synonyms=Some(default_syns),
      highlight=false,
    )

    bm25_ndcg += @hybrid.ndcg_at_k(lex_only, rel_map, k=5)
    bm25p_ndcg += @hybrid.ndcg_at_k(bm25p_only, rel_map, k=5)
    syn_ndcg += @hybrid.ndcg_at_k(syn_only, rel_map, k=5)
    vec_ndcg += @hybrid.ndcg_at_k(vec_only, rel_map, k=5)
    rrf_ndcg += @hybrid.ndcg_at_k(hyb_rrf, rel_map, k=5)
    rrf_syn_ndcg += @hybrid.ndcg_at_k(hyb_rrf_syn, rel_map, k=5)
    rrf_syn_mrr += @hybrid.mrr_at_k(hyb_rrf_syn, rel_map, k=5)
    rrf_syn_ap += @hybrid.average_precision(hyb_rrf_syn, rel_map, k=5)
    mmr_ndcg += @hybrid.ndcg_at_k(hyb_mmr, rel_map, k=5)

    let rrf_ids : Array[String] = []
    for h in hyb_rrf_syn {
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
    "\n[2] Bilingual & Cross-Lingual RAG Evaluation (NDCG@5, MRR@5, MAP & Diversity)",
  )
  println("  Lexical BM25F only           : NDCG@5=\{bm25_ndcg / qn}")
  println("  Lexical BM25+ (delta=1.0)    : NDCG@5=\{bm25p_ndcg / qn}")
  println("  Lexical BM25F + Synonyms     : NDCG@5=\{syn_ndcg / qn}")
  println("  Vector HNSW only             : NDCG@5=\{vec_ndcg / qn}")
  println("  Hybrid RRF (k=60)            : NDCG@5=\{rrf_ndcg / qn}")
  println(
    "  Hybrid RRF + Synonyms        : NDCG@5=\{rrf_syn_ndcg / qn} | MRR@5=\{rrf_syn_mrr / qn} | MAP@5=\{rrf_syn_ap / qn} | diversity=\{rrf_div / qn}",
  )
  println(
    "  Hybrid RRF + Syn + MMR (0.6) : NDCG@5=\{mmr_ndcg / qn} | diversity=\{mmr_div / qn}",
  )

  // 3. PrefixTrie Autocomplete Pruning vs Full Vocabulary Scan
  let trie_prefixes = ["hyb", "vec", "rag", "wa", "检索"]
  let mut trie_visited_total = 0
  let mut trie_hits_total = 0
  for pref in trie_prefixes {
    let (hits, vis) = engine.index.suggest_with_stats(pref, limit=8)
    trie_visited_total += vis
    trie_hits_total += hits.length()
  }
  let vocab_n = engine.vocab_size()
  let avg_vis = trie_visited_total.to_double() /
    trie_prefixes.length().to_double()
  println("\n[3] PrefixTrie Autocomplete Pruning")
  println(
    "  Vocab size=\{vocab_n} | avg_trie_nodes_visited=\{avg_vis} across \{trie_prefixes.length()} prefixes (total_suggestions=\{trie_hits_total})",
  )

  // 4. Binary MSCH v3 Snapshot Persistence (Lossless f64 vs SQ8 Compact)
  // Build a 40-doc corpus to show realistic vector payload savings
  let snap_engine = @moonsearch.SearchEngine::new()
  for i = 0; i < 40; i = i + 1 {
    let base = corpus[i % corpus.length()]
    snap_engine.add_document(
      "\{base.0}_\{i}",
      "\{base.1} #\{i}",
      base.2,
      tags=base.3,
    )
  }
  let snap_lossless = snap_engine.to_snapshot_bytes(quantize_vectors=false)
  let snap_sq8 = snap_engine.to_snapshot_bytes(quantize_vectors=true)
  let ratio = @codec.posting_compression_ratio(snap_engine.index)
  let sq8_saving = snap_lossless.length().to_double() /
    snap_sq8.length().to_double()
  let verified_postings = match @codec.decode_snapshot(snap_sq8) {
    Ok(s) => s.postings.length() == s.vocab_count && s.vectors_quantized
    Err(_) => false
  }
  let ok_restore = match
    @moonsearch.SearchEngine::from_snapshot_bytes(snap_sq8) {
    Ok(restored) => restored.doc_count() == snap_engine.doc_count()
    Err(_) => false
  }
  println("\n[4] Binary MSCH v3 Snapshot Persistence (40 docs x 128D vectors)")
  println(
    "  Corpus docs=\{snap_engine.doc_count()}, vocab=\{snap_engine.vocab_size()}, vectors=\{snap_engine.vector_count()}",
  )
  println(
    "  Lossless f64 MSCH v3 : \{snap_lossless.length()} bytes | posting_compression=\{ratio}x",
  )
  println(
    "  SQ8 Compact  MSCH v3 : \{snap_sq8.length()} bytes (\{sq8_saving}x smaller total snapshot)",
  )
  println(
    "  Verified postings + CRC32 + SQ8 round-trip : postings_ok=\{verified_postings} | restore_ok=\{ok_restore}",
  )

  // 5. Pre-Filtered vs Naive Post-Filtered Vector Search under 5% Filter Selectivity
  let is_sel = fn(id : String) -> Bool {
    // 25 out of 500 vectors (5% selectivity: vec_0, vec_20, vec_40, ...)
    id.has_suffix("0") &&
    (
      id == "vec_0" ||
      id.has_suffix("20") ||
      id.has_suffix("40") ||
      id.has_suffix("60") ||
      id.has_suffix("80") ||
      id.has_suffix("00")
    )
  }
  let mut post_rec = 0.0
  let mut pre_hnsw_rec = 0.0
  let mut pre_vp_rec = 0.0
  let mut pre_ivf_rec = 0.0
  for qi in probes {
    let q = items[qi].1
    let exact_f = hnsw.exact_scan_filtered(q, is_sel, k=5)
    // Naive post-filter on top-20 unfiltered HNSW results
    let raw20 = hnsw.search(q, k=20)
    let post_hits : Array[@vector.VectorHit] = []
    for h in raw20 {
      if is_sel(h.id) && post_hits.length() < 5 {
        post_hits.push(h)
      }
    }
    post_rec += @vector.recall_at_k(post_hits, exact_f)
    pre_hnsw_rec += @vector.recall_at_k(
      hnsw.search_filtered(q, is_sel, k=5),
      exact_f,
    )
    pre_vp_rec += @vector.recall_at_k(
      vp_cos.search_filtered(q, is_sel, k=5),
      exact_f,
    )
    pre_ivf_rec += @vector.recall_at_k(
      ivf_cos.search_filtered(q, is_sel, k=5, nprobe=3),
      exact_f,
    )
  }
  println("\n[5] Filtered Vector Search (N=500, 5% Filter Selectivity, K=5)")
  println("  Naive Post-Filter (top-20) : Recall@5=\{post_rec / pn}")
  println("  Pre-Filtered HNSW          : Recall@5=\{pre_hnsw_rec / pn}")
  println("  Pre-Filtered VP-Tree       : Recall@5=\{pre_vp_rec / pn}")
  println("  Pre-Filtered IVF-Flat      : Recall@5=\{pre_ivf_rec / pn}")

  // 6. MIVF Standalone Zero-Reclustering Binary Persistence
  let mivf_full = @codec.encode_ivf_snapshot(ivf_cos, quantize=false)
  let mivf_sq8 = @codec.encode_ivf_snapshot(ivf_cos, quantize=true)
  let mivf_ratio = mivf_full.length().to_double() /
    mivf_sq8.length().to_double()
  let mivf_ok = match @codec.decode_ivf_snapshot(mivf_sq8) {
    Ok(rest) =>
      rest.len() == ivf_cos.len() && rest.num_cells() == ivf_cos.num_cells()
    Err(_) => false
  }
  println(
    "\n[6] MIVF Zero-Reclustering IVF-Flat Persistence (500 x 16D, 12 cells)",
  )
  println("  Lossless f64 MIVF : \{mivf_full.length()} bytes")
  println(
    "  SQ8 Compact  MIVF : \{mivf_sq8.length()} bytes (\{mivf_ratio}x smaller) | restore_ok=\{mivf_ok}",
  )

  // 7. CjkDict Bidirectional Word Segmentation vs CJK 1+2-Gram
  let zh_sample = "纯零依赖搜索引擎支持倒排索引、向量数据库、标量量化、余弦相似度与检索增强生成。"
  let gram_tok = @tokenizer.Tokenizer::new()
  let dict_tok = @tokenizer.Tokenizer::new(
    config=@tokenizer.TokenizerConfig::bilingual_dict(),
  )
  let g_cnt = gram_tok.terms(zh_sample).length()
  let d_cnt = dict_tok.terms(zh_sample).length()
  let reduction = (1.0 - d_cnt.to_double() / g_cnt.to_double()) * 100.0
  println("\n[7] CjkDict Bidirectional Word Segmentation")
  println(
    "  CJK 1+2-gram tokens=\{g_cnt} -> CjkDict BMM tokens=\{d_cnt} (-\{reduction}% token noise)",
  )

  // 8. PQ8 Product Quantization (ADC) & MPQ8 Zero-Retraining Persistence (500 x 32D)
  let items32 = make_clustered_vectors(500, 32, 12, 20261214UL)
  let hnsw32 = @vector.HnswIndex::new(
    config=@vector.HnswConfig::new(metric=Cosine, seed=2026UL),
  )
  for p in items32 {
    hnsw32.upsert(p.0, p.1)
  }
  let pq8 = @vector.PqIndex::build(
    items32,
    config=@vector.PqConfig::new(m=8, ksub=32, max_iters=15, metric=Cosine),
  )
  let pq16 = @vector.PqIndex::build(
    items32,
    config=@vector.PqConfig::new(m=16, ksub=32, max_iters=15, metric=Cosine),
  )
  let mut pq8_rec = 0.0
  let mut pq16_rec = 0.0
  let mut pq8_top1 = 0
  let mut pq16_top1 = 0
  for qi in probes {
    let q = items32[qi].1
    let exact32 = hnsw32.exact_scan(q, k=10)
    let r8 = pq8.search(q, k=10)
    let r16 = pq16.search(q, k=10)
    pq8_rec += @vector.recall_at_k(r8, exact32)
    pq16_rec += @vector.recall_at_k(r16, exact32)
    if !r8.is_empty() && r8[0].id == items32[qi].0 {
      pq8_top1 += 1
    }
    if !r16.is_empty() && r16[0].id == items32[qi].0 {
      pq16_top1 += 1
    }
  }
  let raw32_bytes = 500 * 32 * 8
  let mpq8_bytes = @codec.encode_pq_snapshot(pq8)
  let mpq16_bytes = @codec.encode_pq_snapshot(pq16)
  let mpq8_ratio = raw32_bytes.to_double() / mpq8_bytes.length().to_double()
  let mpq16_ratio = raw32_bytes.to_double() / mpq16_bytes.length().to_double()
  let mpq8_exact_restore = match @codec.decode_pq_snapshot(mpq8_bytes) {
    Ok(rest) =>
      rest.search(items32[5].1, k=10) == pq8.search(items32[5].1, k=10)
    Err(_) => false
  }
  println(
    "\n[8] PQ8 Product Quantization & MPQ8 Persistence (N=500, D=32, 20 probes)",
  )
  println(
    "  PQ8 (M=8,  ksub=32): Recall@10=\{pq8_rec / pn} | self@1=\{pq8_top1}/\{probes.length()} | payload=\{pq8.compression_ratio()}x | MPQ8=\{mpq8_bytes.length()} B (\{mpq8_ratio}x vs raw f64) | exact_restore=\{mpq8_exact_restore}",
  )
  println(
    "  PQ8 (M=16, ksub=32): Recall@10=\{pq16_rec / pn} | self@1=\{pq16_top1}/\{probes.length()} | payload=\{pq16.compression_ratio()}x | MPQ8=\{mpq16_bytes.length()} B (\{mpq16_ratio}x vs raw f64)",
  )

  // 9. Recency Decay Reranking & Strict Hybrid DSL Soundness
  let rec_engine = @moonsearch.SearchEngine::new(vector_dim=8)
  let years = ["2021-01-10", "2023-06-15", "2025-03-20", "2026-12-01"]
  for i = 0; i < years.length(); i = i + 1 {
    let m : Map[String, String] = Map([
      ("published", years[i]),
      ("status", if i == 0 { "legacy" } else { "active" }),
    ])
    rec_engine.add_document_with_vector(
      "doc_\{i}",
      "MoonSearch Hybrid Architecture",
      if i == 0 {
        "MoonSearch hybrid vector architecture legacy edition."
      } else {
        "MoonSearch hybrid vector architecture."
      },
      [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
      metadata=m,
    )
  }
  let today_days = @hybrid.parse_iso_date_days("2026-12-14").unwrap()
  let decay_cfg = @hybrid.DecayConfig::exponential(
    origin=today_days,
    scale=365.0,
    decay=0.5,
    weight=0.7,
  )
  let base_top = rec_engine.search_hybrid(
    "MoonSearch hybrid",
    limit=4,
    query_vector=Some([1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]),
    highlight=false,
  )
  let fresh_top = rec_engine.search_hybrid(
    "MoonSearch hybrid",
    limit=4,
    decay=Some(("published", decay_cfg)),
    query_vector=Some([1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]),
    highlight=false,
  )
  let strict_hits = rec_engine
    .search_hybrid_dsl(
      "published:>=2023-01-01 AND hybrid AND -legacy",
      limit=4,
      decay=Some(("published", decay_cfg)),
      query_vector=Some([1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]),
      highlight=false,
      strict_dsl=true,
    )
    .unwrap()
  println("\n[9] ISO-8601 Recency Decay & Strict Hybrid DSL Soundness")
  println(
    "  Baseline #1=\{base_top[0].doc_id} (score=\{base_top[0].score}) -> With 365d Decay #1=\{fresh_top[0].doc_id} (score=\{fresh_top[0].score})",
  )
  println(
    "  Strict Hybrid DSL (`published:>=2023-01-01 AND -legacy`): returned \{strict_hits.length()}/4 docs, top1=\{strict_hits[0].doc_id}",
  )

  // 10. Block-Max WAND Top-K Pruning on a 10K-document synthetic corpus
  let pruning_index = build_pruning_corpus(10000, 2000, 40)
  let pruning_queries = [
    bench_word_of(0),
    bench_word_of(1),
    bench_word_of(2),
    bench_word_of(5),
    "\{bench_word_of(0)} \{bench_word_of(3)}",
    "\{bench_word_of(1)} \{bench_word_of(2)}",
    "\{bench_word_of(0)} \{bench_word_of(1)} \{bench_word_of(4)}",
    "\{bench_word_of(10)} \{bench_word_of(11)}",
    "\{bench_word_of(0)} \{bench_word_of(8)}",
    "\{bench_word_of(3)} \{bench_word_of(7)}",
  ]
  let pruning_iters = 3
  let wand_lat : Array[Double] = []
  let exh_lat : Array[Double] = []
  let ratios : Array[Double] = []
  let mut all_match = true
  let mut max_err = 0.0
  let mut pruning_steps = 0
  for q in pruning_queries {
    let (got, stats) = pruning_index.search_with_stats(q, limit=10)
    let want = pruning_index.search_exhaustive(q, limit=10)
    if got.length() != want.length() {
      all_match = false
    }
    let mut j = 0
    while j < got.length() && j < want.length() {
      if got[j].doc_id != want[j].doc_id {
        all_match = false
      }
      let err = (got[j].score - want[j].score).abs()
      if err > max_err {
        max_err = err
      }
      j += 1
    }
    pruning_steps += stats.prune_steps + stats.blocks_skipped
    let t0 = @corebench.monotonic_clock_start()
    let mut i = 0
    while i < pruning_iters {
      ignore(pruning_index.search(q, limit=10))
      i += 1
    }
    let wt = @corebench.monotonic_clock_end(t0) / pruning_iters.to_double()
    let t1 = @corebench.monotonic_clock_start()
    let mut e = 0
    while e < pruning_iters {
      ignore(pruning_index.search_exhaustive(q, limit=10))
      e += 1
    }
    let et = @corebench.monotonic_clock_end(t1) / pruning_iters.to_double()
    wand_lat.push(wt)
    exh_lat.push(et)
    if wt > 0.0 {
      ratios.push(et / wt)
    }
  }
  wand_lat.sort_by(fn(a, b) { a.compare(b) })
  exh_lat.sort_by(fn(a, b) { a.compare(b) })
  ratios.sort_by(fn(a, b) { a.compare(b) })
  let nq = wand_lat.length()
  let med_idx = nq / 2
  let p99_idx = if nq > 0 { nq - 1 } else { 0 }
  let med_speedup = if wand_lat[med_idx] > 0.0 {
    exh_lat[med_idx] / wand_lat[med_idx]
  } else {
    0.0
  }
  let p99_speedup = if wand_lat[p99_idx] > 0.0 {
    exh_lat[p99_idx] / wand_lat[p99_idx]
  } else {
    0.0
  }
  println(
    "\n[10] Block-Max WAND Top-K Pruning (N=10000 docs, K=10, \{nq} queries)",
  )
  println(
    "  Exactness: all_topk_match=\{all_match} | max_score_err=\{max_err} | pruning_steps=\{pruning_steps}",
  )
  println(
    "  WAND median=\{wand_lat[med_idx]}us p99=\{wand_lat[p99_idx]}us | Exhaustive median=\{exh_lat[med_idx]}us p99=\{exh_lat[p99_idx]}us",
  )
  println(
    "  Speedup median=\{med_speedup}x p99=\{p99_speedup}x | query_ratios min=\{ratios[0]}x max=\{ratios[nq - 1]}x",
  )
}

///|
fn bench_word_of(idx : Int32) -> String {
  let letters = "abcdefghijklmnopqrstuvwxyz".to_array()
  let buf : Array[Char] = ['t']
  let mut n = idx + 1
  while n > 0 {
    n -= 1
    buf.push(letters[n % 26])
    n = n / 26
  }
  String::from_array(buf)
}

///|
fn build_pruning_corpus(
  docs : Int32,
  vocab : Int32,
  body_len : Int32,
) -> @inverted.InvertedIndex {
  let idx = @inverted.InvertedIndex::new()
  let mut state = 88172645463325252UL
  let next_u64 = fn() -> UInt64 {
    state = state ^ (state << 13)
    state = state ^ (state >> 7)
    state = state ^ (state << 17)
    state
  }
  let vocab_d = vocab.to_double()
  let mut i = 0
  while i < docs {
    let body_parts : Array[String] = []
    let mut j = 0
    while j < body_len {
      let u = (next_u64() >> 11).to_double() / 9007199254740992.0
      let wi = (u * u * vocab_d).to_int().clamp(min=0, max=vocab - 1)
      body_parts.push(bench_word_of(wi))
      j += 1
    }
    let title_parts : Array[String] = []
    let mut t = 0
    while t < 4 {
      let u = (next_u64() >> 11).to_double() / 9007199254740992.0
      let wi = (u * u * vocab_d).to_int().clamp(min=0, max=vocab - 1)
      title_parts.push(bench_word_of(wi))
      t += 1
    }
    idx.upsert(
      @inverted.Document::new(
        "doc_\{i}",
        title_parts.join(" "),
        body_parts.join(" "),
      ),
    )
    i += 1
  }
  idx
}
