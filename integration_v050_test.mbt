///|
test "e2e v0.5.0: CjkDict + custom synonyms + strict Hybrid DSL + ISO decay + MMR + RAG context" {
  let engine = @moonsearch.SearchEngine::new(
    tokenizer_config=@tokenizer.TokenizerConfig::bilingual_dict(),
    vector_dim=8,
  )
  engine.register_synonym_group(["pq8", "乘积量化"])
  engine.register_synonym_rule("mbt", ["moonbit"])

  engine.add_document_with_vector(
    "legacy_2022",
    "旧版向量检索架构",
    "MoonBit 倒排索引与标量量化支持旧版废弃接口 legacy。",
    [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    tags=["rag", "legacy"],
    metadata=Map([("published", "2022-05-01"), ("lang", "zh")]),
  )
  engine.add_document_with_vector(
    "modern_2025",
    "MoonBit 倒排索引与检索增强生成",
    "支持中文词典分词、倒排索引与标量量化，用于本地知识库。",
    [0.9, 0.43, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    tags=["rag"],
    metadata=Map([("published", "2025-03-01"), ("lang", "zh")]),
  )
  engine.add_document_with_vector(
    "modern_2026",
    "MoonBit 乘积量化与检索增强生成",
    "新版支持乘积量化、倒排索引与二进制快照，适配浏览器离线检索增强生成。",
    [0.88, 0.47, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    tags=["rag"],
    metadata=Map([("published", "2026-12-01"), ("lang", "zh")]),
  )

  // Custom synonym ("mbt pq8") finds modern_2026 via engine's registered synonyms
  let syn_hits = engine.search_with_synonyms("mbt pq8")
  assert_true(!syn_hits.is_empty())
  assert_eq(syn_hits[0].doc_id, "modern_2026")

  // Strict Hybrid DSL + ISO-8601 recency decay + RAG context assembly
  let today = @hybrid.parse_iso_date_days("2026-12-14").unwrap()
  let decay_cfg = @hybrid.DecayConfig::exponential(
    origin=today,
    scale=365.0,
    decay=0.5,
    weight=0.7,
  )
  let ctx = engine
    .retrieve_rag_context_dsl(
      "published:>=2024-01-01 AND 倒排索引 AND -legacy",
      limit=3,
      filter=Some(@hybrid.Filter::ContainsTag("rag")),
      decay=Some(("published", decay_cfg)),
      mmr_lambda=Some(0.75),
      query_vector=Some([1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]),
      strict_dsl=true,
      context_config=@hybrid.RagContextConfig::new(max_chars=800, max_chunks=3),
    )
    .unwrap()
  assert_eq(ctx.citations.length(), 2)
  assert_eq(ctx.citations[0].doc_id, "modern_2026")
  assert_false(ctx.prompt_text.contains("legacy_2022"))
}

///|
test "e2e v0.5.0: MSCH v3 SQ8 snapshot preserves metadata for post-restore strict Hybrid DSL and decay" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=16)
  engine.add_document(
    "d_old",
    "Hybrid Search Notes",
    "Hybrid vector retrieval engine archive.",
    tags=["core"],
    metadata=Map([("year", "2021")]),
  )
  engine.add_document(
    "d_new",
    "Hybrid Search Notes",
    "Hybrid vector retrieval engine modern release.",
    tags=["core"],
    metadata=Map([("year", "2026")]),
  )

  let bytes = engine.to_snapshot_bytes(quantize_vectors=true)
  let restored = @moonsearch.SearchEngine::from_snapshot_bytes(bytes).unwrap()
  let decay_cfg = @hybrid.DecayConfig::exponential(
    origin=2026.0,
    scale=2.0,
    decay=0.5,
    weight=0.8,
  )
  let hits = restored
    .search_hybrid_dsl(
      "year:>=2024 AND hybrid",
      limit=5,
      decay=Some(("year", decay_cfg)),
      strict_dsl=true,
    )
    .unwrap()
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].doc_id, "d_new")
}

///|
test "e2e v0.5.0: multi-shard merge preserves dates and vectors for decay and strict DSL" {
  let s1 = @moonsearch.SearchEngine::new(vector_dim=4)
  s1.add_document_with_vector(
    "s1_old",
    "Vector Retrieval",
    "Dense vector retrieval baseline.",
    [1.0, 0.0, 0.0, 0.0],
    metadata=Map([("year", "2020"), ("shard", "a")]),
  )
  let s2 = @moonsearch.SearchEngine::new(vector_dim=4)
  s2.add_document_with_vector(
    "s2_new",
    "Vector Retrieval",
    "Dense vector retrieval baseline.",
    [0.98, 0.2, 0.0, 0.0],
    metadata=Map([("year", "2026"), ("shard", "b")]),
  )
  assert_eq(s1.merge(s2), 1)
  assert_eq(s1.doc_count(), 2)

  let cfg = @hybrid.DecayConfig::linear(origin=2026.0, scale=3.0, weight=0.8)
  let hits = s1.search_hybrid(
    "vector retrieval",
    limit=2,
    decay=Some(("year", cfg)),
    query_vector=Some([1.0, 0.0, 0.0, 0.0]),
  )
  assert_eq(hits[0].doc_id, "s2_new")
  assert_eq(hits[1].doc_id, "s1_old")
}

///|
test "e2e v0.5.0: search_hybrid_dsl_lenient with strict_dsl=true recovers from malformed quotes safely" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=4)
  engine.add_document_with_vector(
    "doc_match",
    "MoonBit Search",
    "MoonBit hybrid search engine.",
    [1.0, 0.0, 0.0, 0.0],
  )
  engine.add_document_with_vector(
    "doc_unmatched",
    "Culinary Recipes",
    "Baking sourdough bread at home.",
    [0.99, 0.1, 0.0, 0.0],
  )
  // Unbalanced quote falls back cleanly; strict_dsl ensures doc_unmatched isn't leaked via vector
  let hits = engine.search_hybrid_dsl_lenient(
    "(\"unclosed MoonBit",
    limit=5,
    query_vector=Some([1.0, 0.0, 0.0, 0.0]),
    strict_dsl=true,
  )
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].doc_id, "doc_match")
}

///|
test "e2e v0.5.0: retrieve_rag_context with decay and BM25+ enforces budget and boosts fresh chunks" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=4)
  engine.add_document_with_vector(
    "stale_chunk",
    "RAG Guide",
    "MoonSearch RAG chunking and hybrid retrieval details for archived release.",
    [1.0, 0.0, 0.0, 0.0],
    metadata=Map([("year", "2021")]),
  )
  engine.add_document_with_vector(
    "fresh_chunk",
    "RAG Guide",
    "MoonSearch RAG chunking and hybrid retrieval details for current release.",
    [0.95, 0.3, 0.0, 0.0],
    metadata=Map([("year", "2026")]),
  )
  let cfg = @hybrid.DecayConfig::gaussian(
    origin=2026.0,
    scale=2.0,
    decay=0.5,
    weight=0.8,
  )
  let ctx = engine.retrieve_rag_context(
    "MoonSearch RAG hybrid",
    limit=2,
    decay=Some(("year", cfg)),
    mmr_lambda=None,
    query_vector=Some([1.0, 0.0, 0.0, 0.0]),
    model=@inverted.ScoringModel::Bm25Plus(delta=1.0),
    context_config=@hybrid.RagContextConfig::new(max_chars=130, max_chunks=2),
  )
  assert_eq(ctx.citations.length(), 1)
  assert_eq(ctx.citations[0].doc_id, "fresh_chunk")
  assert_true(ctx.total_chars <= 130)
}
