///|
test "e2e: full CjkDict + Markdown + Range DSL + Filtered Hybrid + RAG Context + SQ8 Snapshot pipeline" {
  let engine = @moonsearch.SearchEngine::new(
    tokenizer_config=@tokenizer.TokenizerConfig::bilingual_dict(),
    chunker_config=@chunker.ChunkerConfig::new(max_chars=220, overlap_chars=20),
    vector_dim=64,
  )
  let md =
    #|# MoonSearch 架构白皮书
    #|
    #|## 倒排索引与词典分词
    #|纯离线搜索引擎内置双向最大匹配分词器与倒排索引，消除跨词二元语法噪声。
    #|
    #|## 向量检索与标量量化
    #|向量数据库支持预过滤检索、标量量化与余弦相似度计算，适合边缘计算场景。
    #|
    #|## 检索增强生成与快照
    #|大语言模型知识库可通过混合检索与二进制快照在浏览器离线运行。
  let chunks = engine.add_markdown("whitepaper", md, tags=["中文", "rag"])
  assert_true(chunks.length() >= 3)

  // Range DSL over generated chunk_index metadata
  let range_hits = engine
    .search_dsl("parent_doc:whitepaper AND chunk_index:[0 TO 1]")
    .unwrap()
  assert_eq(range_hits.length(), 2)

  // Filtered hybrid retrieval with bilingual synonyms + MMR
  let ctx = engine.retrieve_rag_context(
    "LLM 向量检索 标量量化",
    limit=4,
    filter=Some(@hybrid.Filter::ContainsTag("rag")),
    mmr_lambda=Some(0.7),
    synonyms=Some(@tokenizer.SynonymMap::default_tech()),
    context_config=@hybrid.RagContextConfig::new(max_chars=450, max_chunks=3),
  )
  assert_true(ctx.citations.length() >= 1)
  assert_true(ctx.total_chars <= 450)

  // Persist to SQ8 MSCH v2 snapshot and restore cleanly
  let bytes = engine.to_snapshot_bytes(quantize_vectors=true)
  let restored = @moonsearch.SearchEngine::from_snapshot_bytes(
    bytes,
    tokenizer_config=@tokenizer.TokenizerConfig::bilingual_dict(),
  ).unwrap()
  assert_eq(restored.doc_count(), engine.doc_count())
  assert_eq(restored.vector_count(), engine.vector_count())
  assert_true(restored.search("倒排索引 标量量化").length() >= 1)
}

///|
test "e2e: document update replaces old tags, metadata, body, and vector with zero ghost hits" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=8)
  let m1 : Map[String, String] = Map([])
  m1.set("status", "draft")
  m1.set("year", "2024")
  engine.add_document_with_vector(
    "doc1",
    "Old Draft Title",
    "obsolete legacy content",
    [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    tags=["legacy"],
    metadata=m1,
  )

  let m2 : Map[String, String] = Map([])
  m2.set("status", "published")
  m2.set("year", "2026")
  engine.add_document_with_vector(
    "doc1",
    "Published Modern Engine",
    "fresh production moonbit content",
    [0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    tags=["release"],
    metadata=m2,
  )

  assert_eq(engine.doc_count(), 1)
  assert_eq(engine.vector_count(), 1)
  assert_eq(engine.search("obsolete"), [])
  assert_eq(engine.search("production").length(), 1)
  assert_eq(engine.search_dsl("status:draft").unwrap(), [])
  assert_eq(
    engine.search_dsl("status:published AND year:>=2026").unwrap().length(),
    1,
  )
  assert_eq(engine.facets(["tags"]).get("tags").unwrap().length(), 1)
  assert_eq(engine.facets(["tags"]).get("tags").unwrap()[0].value, "release")
}

///|
test "e2e: soft delete removes doc consistently from lexical, DSL, vector, facets, and snapshots" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=16)
  engine.add_document("keep", "MoonBit Core", "stays alive", tags=["keep"])
  engine.add_document("drop", "Temp Entry", "ephemeral xylophone", tags=["drop"])
  assert_true(engine.remove("drop"))
  assert_false(engine.remove("drop"))

  assert_eq(engine.doc_count(), 1)
  assert_eq(engine.vector_count(), 1)
  assert_true(engine.get_document("drop") is None)
  assert_eq(engine.search("xylophone"), [])
  assert_eq(engine.search_dsl("tag:drop").unwrap(), [])
  assert_eq(engine.search_semantic("xylophone", limit=5).length(), 1)
  assert_eq(engine.search_semantic("xylophone", limit=5)[0].id, "keep")

  // Snapshot skips tombstones cleanly
  let restored = @moonsearch.SearchEngine::from_snapshot_bytes(
    engine.to_snapshot_bytes(),
  ).unwrap()
  assert_eq(restored.doc_count(), 1)
  assert_eq(restored.all_doc_ids(), ["keep"])
}

///|
test "e2e: shard merge followed by JSON export/import preserves corpus integrity" {
  let s1 = @moonsearch.SearchEngine::new()
  s1.add_document("a", "Shard One", "Alpha moonbit text", tags=["s1"])
  let s2 = @moonsearch.SearchEngine::new()
  s2.add_document("b", "Shard Two", "Beta vector text", tags=["s2"])
  let _ = s1.merge(s2)

  let json = s1.export_json()
  let fresh = @moonsearch.SearchEngine::new()
  assert_eq(fresh.import_json(json), Ok(2))
  assert_eq(fresh.doc_count(), 2)
  assert_eq(fresh.search("alpha")[0].doc_id, "a")
  assert_eq(fresh.search("beta")[0].doc_id, "b")
}

///|
test "e2e: search_multi_query respects metadata filter and bilingual synonyms" {
  let engine = @moonsearch.SearchEngine::new()
  let m1 : Map[String, String] = Map([])
  m1.set("env", "prod")
  engine.add_document(
    "p1",
    "LLM WebAssembly Runtime",
    "Production vector retrieval for LLM agents.",
    metadata=m1,
  )
  let m2 : Map[String, String] = Map([])
  m2.set("env", "dev")
  engine.add_document(
    "d1",
    "LLM WebAssembly Sandbox",
    "Development vector retrieval prototype.",
    metadata=m2,
  )
  let hits = engine.search_multi_query(
    ["大模型", "wasm 向量"],
    filter=Some(@hybrid.Filter::Eq("env", "prod")),
    synonyms=Some(@tokenizer.SynonymMap::default_tech()),
  )
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].doc_id, "p1")
}

///|
test "e2e: facade handles BM25F, BM25+, and TF-IDF search + explain parity" {
  let engine = @moonsearch.SearchEngine::new()
  engine.add_document(
    "a", "MoonBit Vector Search", "Fast BM25F and vector search.",
  )
  engine.add_document("b", "SQLite Storage", "B-tree pages and WAL durability.")
  for
    m in [
      @inverted.ScoringModel::Bm25,
      @inverted.ScoringModel::Bm25Plus(delta=1.0),
      @inverted.ScoringModel::TfIdf,
    ] {
    let hits = engine.search("moonbit vector", model=m)
    assert_eq(hits.length(), 1)
    let exp = engine.explain("a", "moonbit vector", model=m).unwrap()
    assert_true((exp.total_score - hits[0].score).abs() < 1.0e-12)
  }
}

///|
test "e2e: search_dsl_lenient recovers gracefully from malformed user input" {
  let engine = @moonsearch.SearchEngine::new()
  engine.add_document(
    "d1", "MoonBit Search", "Zero dependency hybrid retrieval.",
  )
  let hits = engine.search_dsl_lenient("(((\"moonbit hybrid")
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].doc_id, "d1")
}

///|
test "e2e: search_vector_filtered honors custom embeddings and returns exact filtered nearest neighbor" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=3)
  let m1 : Map[String, String] = Map([])
  m1.set("group", "a")
  engine.add_document_with_vector(
    "a1",
    "A1",
    "body",
    [1.0, 0.0, 0.0],
    metadata=m1,
  )
  let m2 : Map[String, String] = Map([])
  m2.set("group", "b")
  engine.add_document_with_vector(
    "b1",
    "B1",
    "body",
    [0.99, 0.1, 0.0],
    metadata=m2,
  )
  engine.add_document_with_vector(
    "b2",
    "B2",
    "body",
    [0.0, 0.0, 1.0],
    metadata=m2,
  )

  let res = engine.search_vector_filtered(
    [1.0, 0.0, 0.0],
    @hybrid.Filter::Eq("group", "b"),
    limit=1,
  )
  assert_eq(res.length(), 1)
  assert_eq(res[0].id, "b1")
}

///|
test "e2e: zero/negative limits and empty queries return empty across all facade APIs" {
  let engine = @moonsearch.SearchEngine::new()
  engine.add_document("d1", "Hello", "World")
  // InvertedIndex::search treats limit<=0 as unlimited; hybrid/vector/multi-query treat limit<=0 as empty
  assert_eq(engine.search("hello", limit=0).length(), 1)
  assert_eq(engine.search("", limit=5), [])
  assert_eq(engine.search_hybrid("hello", limit=0), [])
  assert_eq(engine.search_multi_query([], limit=5), [])
  assert_eq(engine.search_multi_query(["hello"], limit=0), [])
  assert_eq(engine.search_vector([1.0], limit=0), [])
  assert_true(engine.did_you_mean("") is None)
  assert_eq(
    engine.retrieve_rag_context(
      "hello",
      context_config=@hybrid.RagContextConfig::new(max_chars=0),
    ).citations.length(),
    0,
  )
}

///|
test "e2e: Unicode emoji and CJK/Latin mixed document round-trips through MSCH v2 and JSON" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=16)
  engine.add_document(
    "uni_🚀",
    "月兔 🌙 MoonBit 混合检索",
    "支持 Emoji 🔍 与多语种 日本語 한국어 检索。",
    tags=["🌙", "中文"],
  )
  let snap = engine.to_snapshot_base64(quantize_vectors=false)
  let r1 = @moonsearch.SearchEngine::from_snapshot_base64(snap).unwrap()
  assert_eq(
    r1.get_document("uni_🚀").unwrap().title,
    "月兔 🌙 MoonBit 混合检索",
  )

  let json = engine.export_json()
  let r2 = @moonsearch.SearchEngine::new(vector_dim=16)
  assert_eq(r2.import_json(json), Ok(1))
  assert_eq(r2.get_document("uni_🚀").unwrap().tags, ["🌙", "中文"])
}

///|
test "e2e: compact() reclaims tombstones without altering hybrid or fuzzy ranking" {
  let engine = @moonsearch.SearchEngine::new()
  for i = 0; i < 15; i = i + 1 {
    engine.add_document(
      "d\{i}",
      "Topic \{i}",
      "MoonBit retrieval benchmark item \{i}.",
    )
  }
  for i = 0; i < 10; i = i + 1 {
    let _ = engine.remove("d\{i}")
  }
  let before_hyb = engine.search_hybrid("retrieval benchmark", limit=5)
  let before_fuz = engine.search_fuzzy("retrival", max_edits=1, limit=5)
  engine.compact()
  assert_eq(engine.doc_count(), 5)
  assert_eq(engine.search_hybrid("retrieval benchmark", limit=5), before_hyb)
  assert_eq(engine.search_fuzzy("retrival", max_edits=1, limit=5), before_fuz)
}

///|
test "e2e: external dense query_vector overrides built-in HashEmbedder in search_hybrid" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=3)
  engine.add_document_with_vector("v_x", "Alpha", "generic note", [
    1.0, 0.0, 0.0,
  ])
  engine.add_document_with_vector("v_y", "Beta", "generic note", [0.0, 1.0, 0.0])
  engine.add_document_with_vector("v_z", "Gamma", "generic note", [
    0.0, 0.0, 1.0,
  ])

  let hits = engine.search_hybrid(
    "generic",
    limit=3,
    strategy=Rrf(k=60.0, lexical_weight=0.5, vector_weight=1.0),
    query_vector=Some([0.0, 1.0, 0.0]),
  )
  assert_eq(hits[0].doc_id, "v_y")
}

///|
test "e2e: facets with active filter narrow aggregated counts accurately" {
  let engine = @moonsearch.SearchEngine::new()
  let m1 : Map[String, String] = Map([])
  m1.set("lang", "zh")
  m1.set("tier", "core")
  engine.add_document("z1", "T", "B", tags=["rag"], metadata=m1)
  let m2 : Map[String, String] = Map([])
  m2.set("lang", "en")
  m2.set("tier", "core")
  engine.add_document("e1", "T", "B", tags=["rag", "wasm"], metadata=m2)

  let filtered = engine.facets(
    ["tier", "tags"],
    filter=Some(@hybrid.Filter::Eq("lang", "zh")),
  )
  assert_eq(filtered.get("tier").unwrap()[0].count, 1)
  assert_eq(filtered.get("tags").unwrap().length(), 1)
}

///|
test "e2e: import_json reports MalformedJson without mutating existing engine state" {
  let engine = @moonsearch.SearchEngine::new()
  engine.add_document("safe", "Safe Doc", "Preserved content.")
  assert_true(engine.import_json("{bad json") is Err(MalformedJson(_)))
  assert_eq(engine.doc_count(), 1)
  assert_eq(engine.get_document("safe").unwrap().title, "Safe Doc")
}
