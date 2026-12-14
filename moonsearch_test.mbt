///|
test "end-to-end markdown rag chunking and bilingual retrieval" {
  let engine = @moonsearch.SearchEngine::new()
  let md =
    #|# MoonBit WASM Handbook
    #|
    #|## Hybrid Retrieval
    #|
    #|Combining BM25 lexical scoring with vector embeddings improves RAG precision.
    #|
    #|## 中文支持
    #|
    #|MoonSearch 原生支持中英双语分词、倒排索引和离线浏览器搜索。
  let chunks = engine.add_markdown("handbook", md, tags=["moonbit", "rag"])
  assert_eq(chunks.length(), 2)
  assert_eq(engine.doc_count(), 2)

  let en_hits = engine.search("BM25 RAG precision")
  assert_eq(en_hits.length(), 2)
  assert_eq(en_hits[0].doc_id, "handbook#0")
  assert_true(en_hits[0].score > en_hits[1].score)

  let zh_hits = engine.search("中英双语 离线")
  assert_eq(zh_hits.length(), 1)
  assert_eq(zh_hits[0].doc_id, "handbook#1")

  let phrase_hits = engine.search_phrase("lexical scoring")
  assert_eq(phrase_hits.length(), 1)
  assert_eq(phrase_hits[0].doc_id, "handbook#0")

  // Query DSL integration through SearchEngine facade
  match
    engine.search_dsl("parent_doc:handbook AND (中文 OR \"lexical scoring\")") {
    Ok(dsl_hits) => assert_eq(dsl_hits.length(), 2)
    Err(_) => fail("expected valid DSL query")
  }
  match engine.search_dsl("tag:rag AND -中文") {
    Ok(dsl_hits) => {
      assert_eq(dsl_hits.length(), 1)
      assert_eq(dsl_hits[0].doc_id, "handbook#0")
    }
    Err(_) => fail("expected valid DSL query")
  }
  let lenient_hits = engine.search_dsl_lenient("(\"unclosed BM25")
  assert_true(lenient_hits.length() >= 1)
  assert_eq(lenient_hits[0].doc_id, "handbook#0")

  // Embedded HNSW semantic vector search integration
  assert_eq(engine.vector_count(), 2)
  let sem_en = engine.search_semantic(
    "vector embeddings RAG precision",
    limit=2,
  )
  assert_eq(sem_en.length(), 2)
  assert_eq(sem_en[0].id, "handbook#0")
  let sem_zh = engine.search_semantic(
    "中文双语离线浏览器搜索",
    limit=2,
  )
  assert_eq(sem_zh[0].id, "handbook#1")

  // Hybrid RRF + MMR + Metadata Filter + Highlighting end-to-end integration
  let hyb = engine.search_hybrid(
    "中英双语 离线搜索",
    limit=2,
    filter=Some(@hybrid.Filter::Eq("parent_doc", "handbook")),
    mmr_lambda=Some(0.7),
  )
  assert_true(hyb.length() >= 1)
  assert_eq(hyb[0].doc_id, "handbook#1")
  assert_true(hyb[0].snippet.contains("<mark>"))

  let facets = engine.facets(["parent_doc", "tags"])
  match facets.get("parent_doc") {
    Some(bs) => assert_eq(bs[0], { value: "handbook", count: 2, })
    None => fail("expected parent_doc facet")
  }

  // Binary Base64 snapshot & JSON persistence round-trip
  let b64 = engine.to_snapshot_base64()
  match @moonsearch.SearchEngine::from_snapshot_base64(b64) {
    Ok(restored) => {
      assert_eq(restored.doc_count(), engine.doc_count())
      assert_eq(restored.vector_count(), engine.vector_count())
      assert_eq(restored.search("BM25 RAG precision"), en_hits)
      assert_eq(restored.search("中英双语 离线"), zh_hits)
    }
    Err(_) => fail("snapshot restore failed")
  }

  let exported = engine.export_json()
  let engine2 = @moonsearch.SearchEngine::new()
  assert_eq(engine2.import_json(exported), Ok(2))
  assert_eq(engine2.search("BM25 RAG precision"), en_hits)
}

///|
test "engine external custom embeddings integrate with hybrid fusion and snapshot persistence" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=4)
  engine.add_document_with_vector(
    "v1",
    "Alpha Guide",
    "General notes on systems.",
    [1.0, 0.0, 0.0, 0.0],
    tags=["sys"],
  )
  engine.add_document_with_vector(
    "v2",
    "Beta Guide",
    "General notes on databases.",
    [0.0, 1.0, 0.0, 0.0],
    tags=["db"],
  )

  let v_hits = engine.search_vector([0.95, 0.05, 0.0, 0.0], limit=2)
  assert_eq(v_hits[0].id, "v1")

  let hyb = engine.search_hybrid(
    "databases",
    query_vector=Some([0.0, 1.0, 0.0, 0.0]),
    strategy=@hybrid.FusionStrategy::Linear(
      lexical_weight=0.5,
      vector_weight=0.5,
    ),
  )
  assert_eq(hyb[0].doc_id, "v2")

  // Snapshot preserves exact 4D custom vectors
  let snap = engine.to_snapshot_bytes()
  match @moonsearch.SearchEngine::from_snapshot_bytes(snap) {
    Ok(reloaded) => {
      let v_hits2 = reloaded.search_vector([0.95, 0.05, 0.0, 0.0], limit=2)
      assert_eq(v_hits2[0].id, "v1")
    }
    Err(_) => fail("custom vector snapshot restore failed")
  }
}

///|
test "engine soft delete, compaction, and snapshot exclusion of tombstones" {
  let engine = @moonsearch.SearchEngine::new()
  engine.add_document(
    "d1", "MoonBit Core", "Fast static language compiling to WASM.",
  )
  engine.add_document(
    "d2", "Deprecated Draft", "Old draft scheduled for deletion.",
  )
  engine.add_document(
    "d3", "Hybrid Search", "Combining BM25F with HNSW vectors.",
  )
  assert_eq(engine.doc_count(), 3)
  assert_eq(engine.vector_count(), 3)

  assert_true(engine.remove("d2"))
  assert_false(engine.remove("d2"))
  assert_eq(engine.doc_count(), 2)
  assert_eq(engine.vector_count(), 2)

  engine.compact()
  assert_eq(engine.doc_count(), 2)
  assert_eq(engine.search("Deprecated").length(), 0)
  assert_eq(engine.search_semantic("Deprecated").length(), 2)
  for vh in engine.search_semantic("Deprecated") {
    assert_true(vh.id != "d2")
  }

  // Snapshot contains only the 2 live documents
  match
    @moonsearch.SearchEngine::from_snapshot_bytes(engine.to_snapshot_bytes()) {
    Ok(restored) => assert_eq(restored.doc_count(), 2)
    Err(_) => fail("snapshot restore failed")
  }
}

///|
test "engine hybrid search supports ZScore strategy, metadata range filter, and no-highlight mode" {
  let engine = @moonsearch.SearchEngine::new()
  let m1 : Map[String, String] = Map([])
  m1.set("year", "2026")
  let m2 : Map[String, String] = Map([])
  m2.set("year", "2020")
  engine.add_document(
    "new",
    "MoonBit Search",
    "Modern WASM hybrid search engine.",
    metadata=m1,
  )
  engine.add_document(
    "old",
    "Old Search",
    "Legacy search engine notes.",
    metadata=m2,
  )

  let hits = engine.search_hybrid(
    "search engine",
    strategy=@hybrid.FusionStrategy::ZScore(
      lexical_weight=0.6,
      vector_weight=0.4,
    ),
    filter=Some(@hybrid.Filter::Range(key="year", min=Some(2024.0), max=None)),
    highlight=false,
  )
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].doc_id, "new")
  assert_eq(hits[0].snippet, "")
}

///|
test "engine handles invalid snapshot bytes and base64 errors cleanly" {
  assert_true(
    @moonsearch.SearchEngine::from_snapshot_base64("not!valid!b64!")
    is Err(MalformedBase64),
  )
  assert_true(
    @moonsearch.SearchEngine::from_snapshot_bytes([b'\x00', b'\x01'])
    is Err(TruncatedInput),
  )
}

///|
test "engine suggest autocomplete and empty-engine safety" {
  let empty = @moonsearch.SearchEngine::new()
  assert_eq(empty.search("moonbit"), [])
  assert_eq(empty.search_hybrid("moonbit"), [])
  assert_eq(empty.search_semantic("moonbit"), [])
  assert_eq(empty.suggest("moon"), [])

  empty.add_document("a", "MoonBit MoonSearch", "Mooncakes package registry.")
  let sug = empty.suggest("moon", limit=5)
  assert_true(sug.length() >= 2)

  match empty.explain("a", "moonbit registry") {
    Some(exp) => {
      assert_true(exp.total_score > 0.0)
      assert_true(exp.to_pretty_string().contains("BM25F"))
    }
    None => fail("expected SearchEngine::explain result")
  }
}

///|
test "engine bilingual synonym expansion bridges EN/ZH vocabulary gaps while favoring exact matches" {
  let engine = @moonsearch.SearchEngine::new()
  engine.add_document(
    "exact_wasm", "WASM Runtime Guide", "Running compact WASM modules in browser sandboxes.",
  )
  engine.add_document(
    "syn_webasm", "WebAssembly Runtime Guide", "Running compact WebAssembly modules in browser sandboxes.",
  )
  engine.add_document(
    "en_llm", "LLM Context Engineering", "Managing token budgets for LLM applications.",
  )

  // Querying "wasm" retrieves both docs, with exact match ranked #1
  let wasm_hits = engine.search_with_synonyms("wasm")
  assert_eq(wasm_hits.length(), 2)
  assert_eq(wasm_hits[0].doc_id, "exact_wasm")
  assert_eq(wasm_hits[1].doc_id, "syn_webasm")
  assert_true(wasm_hits[0].score > wasm_hits[1].score)

  // Cross-lingual query "大模型" retrieves the English "LLM" document
  let zh_to_en = engine.search_with_synonyms("大模型")
  assert_eq(zh_to_en.length(), 1)
  assert_eq(zh_to_en[0].doc_id, "en_llm")
}

///|
test "engine executes numeric and date range Query DSL filters end-to-end" {
  let engine = @moonsearch.SearchEngine::new()
  let m1 : Map[String, String] = Map([])
  m1.set("year", "2024")
  m1.set("date", "2024-06-01")
  engine.add_document(
    "old_rag",
    "Legacy RAG Notes",
    "Early hybrid retrieval experiment.",
    tags=["rag"],
    metadata=m1,
  )
  let m2 : Map[String, String] = Map([])
  m2.set("year", "2026")
  m2.set("date", "2026-12-11")
  engine.add_document(
    "new_rag",
    "Modern MoonBit RAG Engine",
    "Hybrid BM25F and vector retrieval in WebAssembly.",
    tags=["rag"],
    metadata=m2,
  )

  match engine.search_dsl("tag:rag AND year:[2025 TO 2026]") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "new_rag")
    }
    Err(e) => fail("unexpected range DSL error: \{e.message}")
  }
  match engine.search_dsl("date:>=2026-01-01 AND retrieval") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "new_rag")
    }
    Err(e) => fail("unexpected date range DSL error: \{e.message}")
  }
}

///|
test "engine synonym-aware hybrid search, did_you_mean, and retrieve_rag_context" {
  let engine = @moonsearch.SearchEngine::new(
    chunker_config=@chunker.ChunkerConfig::new(max_chars=180, overlap_chars=20),
  )
  let md =
    #|# MoonBit RAG Manual
    #|
    #|## Introduction
    #|MoonSearch provides offline WebAssembly retrieval for LLM knowledge bases.
    #|
    #|## Vector Search
    #|HNSW and SQ8 scalar quantization deliver compact semantic similarity search.
    #|
    #|## Hybrid Ranking
    #|Combining BM25F with dense vectors via RRF improves LLM retrieval quality.
  let chunks = engine.add_markdown("manual", md, tags=["rag", "llm"])
  assert_true(chunks.length() >= 3)

  // Did You Mean corrects typo back to clean surface form
  match engine.did_you_mean("quantizaton retrival") {
    Some(sug) => assert_eq(sug.suggested_query, "quantization retrieval")
    None => fail("expected SearchEngine::did_you_mean suggestion")
  }

  // Cross-lingual hybrid query "大模型 向量" finds English LLM/Vector chunks via SynonymMap
  let hyb = engine.search_hybrid(
    "大模型 向量",
    limit=3,
    synonyms=Some(@tokenizer.SynonymMap::default_tech()),
  )
  assert_true(hyb.length() >= 1)
  assert_true(hyb[0].lexical_rank > 0)
  assert_true(hyb[0].snippet.contains("<mark>"))

  // One-shot RAG context assembly builds cited, parent-ordered prompt context within budget
  let ctx = engine.retrieve_rag_context(
    "WebAssembly LLM vector retrieval",
    limit=5,
    synonyms=Some(@tokenizer.SynonymMap::default_tech()),
    context_config=@hybrid.RagContextConfig::new(max_chars=500, max_chunks=4),
  )
  assert_true(ctx.citations.length() >= 2)
  assert_true(ctx.total_chars <= 500)
  assert_true(ctx.prompt_text.contains("[1]"))
  // Within parent "manual", chunk_index is monotonically increasing
  for i = 1; i < ctx.citations.length(); i = i + 1 {
    if ctx.citations[i].parent_doc == ctx.citations[i - 1].parent_doc {
      assert_true(
        ctx.citations[i].chunk_index >= ctx.citations[i - 1].chunk_index,
      )
    }
  }
}

///|
test "engine SQ8 compact snapshot round-trips smaller than lossless and preserves search" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=64)
  for i = 0; i < 20; i = i + 1 {
    engine.add_document(
      "sq_\{i}",
      "Hybrid Search Topic \{i}",
      "Embedded WebAssembly vector retrieval and BM25F scoring note \{i}.",
      tags=["wasm", "vector"],
    )
  }
  let full_b64 = engine.to_snapshot_base64(quantize_vectors=false)
  let sq8_b64 = engine.to_snapshot_base64(quantize_vectors=true)
  assert_true(sq8_b64.length() < full_b64.length())

  match @moonsearch.SearchEngine::from_snapshot_base64(sq8_b64) {
    Ok(restored) => {
      assert_eq(restored.doc_count(), 20)
      assert_eq(restored.vector_count(), 20)
      let hits = restored.search_hybrid("Hybrid Search Topic 7", limit=3)
      assert_true(hits.length() >= 1)
      assert_eq(hits[0].doc_id, "sq_7")
    }
    Err(_) => fail("expected SQ8 snapshot restore to succeed")
  }
}

///|
test "engine multi-shard merge, batch add_documents, get_document, and custom vector preservation" {
  let shard_en = @moonsearch.SearchEngine::new(vector_dim=4)
  let custom_v = [0.0, 1.0, 0.0, 0.0]
  shard_en.add_document_with_vector(
    "en1",
    "WebAssembly Engine",
    "Zero dependency WASM runtime.",
    custom_v,
    tags=["wasm"],
  )
  let batch = [
    @inverted.Document::new("shared", "Original V1", "first version content"),
  ]
  assert_eq(shard_en.add_documents(batch), 1)

  let shard_zh = @moonsearch.SearchEngine::new(vector_dim=4)
  shard_zh.add_document_with_vector(
    "zh1",
    "中文向量检索",
    "支持分片合并与自定义向量。",
    [1.0, 0.0, 0.0, 0.0],
    tags=["中文"],
  )
  shard_zh.add_document_with_vector(
    "shared",
    "Updated V2",
    "second version content",
    [0.0, 0.0, 1.0, 0.0],
  )

  // Merge without overwrite preserves Original V1
  let merged_keep = @moonsearch.SearchEngine::new(vector_dim=4)
  let _ = merged_keep.merge(shard_en)
  assert_eq(merged_keep.merge(shard_zh, overwrite=false), 1)
  assert_eq(merged_keep.doc_count(), 3)
  assert_eq(merged_keep.get_document("shared").unwrap().title, "Original V1")

  // Merge with overwrite replaces shared & preserves exact custom vectors from both shards
  assert_eq(shard_en.merge(shard_zh, overwrite=true), 2)
  assert_eq(shard_en.doc_count(), 3)
  assert_eq(shard_en.all_doc_ids().length(), 3)
  assert_eq(shard_en.get_document("shared").unwrap().title, "Updated V2")
  assert_eq(shard_en.search_vector([1.0, 0.0, 0.0, 0.0], limit=1)[0].id, "zh1")
  assert_eq(shard_en.search_vector([0.0, 1.0, 0.0, 0.0], limit=1)[0].id, "en1")
}

///|
test "engine search_multi_query fuses bilingual query rewrites via N-way RRF" {
  let engine = @moonsearch.SearchEngine::new()
  engine.add_document(
    "consensus",
    "MoonBit Hybrid Vector Search",
    "Combines BM25F lexical search with HNSW vector embeddings in WebAssembly.",
    tags=["moonbit", "wasm", "vector"],
  )
  engine.add_document(
    "lex_only",
    "BM25F Text Scoring Guide",
    "Detailed field length normalization for BM25F.",
    tags=["bm25"],
  )
  engine.add_document(
    "vec_only",
    "HNSW Graph Construction",
    "Multi-layer small-world graph vector indexing.",
    tags=["vector"],
  )

  let fused = engine.search_multi_query(
    ["BM25F lexical search", "HNSW vector embeddings", "WebAssembly hybrid"],
    limit=3,
  )
  assert_eq(fused.length(), 3)
  // "consensus" hits across all 3 query rewrites and takes #1
  assert_eq(fused[0].doc_id, "consensus")
  assert_eq(fused[0].channel_ranks.length(), 3)
}

///|
test "engine with CjkDict bilingual_dict reduces lexicon noise and improves precision" {
  let dict_engine = @moonsearch.SearchEngine::new(
    tokenizer_config=@tokenizer.TokenizerConfig::bilingual_dict(),
  )
  let bigram_engine = @moonsearch.SearchEngine::new()

  let docs : Array[(String, String, String)] = [
    (
      "d1", "搜索引擎倒排索引架构", "纯离线搜索引擎支持倒排索引与检索增强生成。",
    ),
    (
      "d2", "向量数据库与标量量化", "向量数据库通过标量量化压缩嵌入向量并计算余弦相似度。",
    ),
  ]
  for d in docs {
    dict_engine.add_document(d.0, d.1, d.2)
    bigram_engine.add_document(d.0, d.1, d.2)
  }

  // Dictionary mode produces a much cleaner, smaller vocabulary without spurious cross-word bigrams
  assert_true(dict_engine.vocab_size() < bigram_engine.vocab_size())
  let hits = dict_engine.search("倒排索引 检索增强生成")
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].doc_id, "d1")
}

///|
test "engine pre-filtered vector and hybrid search never starve under 3% selective filters" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=32)
  // Insert 90 noisy English background docs + 3 rare target docs ("rare_zh")
  for i = 0; i < 90; i = i + 1 {
    let m : Map[String, String] = Map([])
    m.set("bucket", "noise")
    engine.add_document(
      "bg_\{i}",
      "MoonBit Search Engine Note \{i}",
      "Hybrid BM25F and HNSW vector search note \{i}.",
      metadata=m,
    )
  }
  for j = 0; j < 3; j = j + 1 {
    let m : Map[String, String] = Map([])
    m.set("bucket", "target")
    engine.add_document(
      "target_\{j}",
      "Rare Target \{j}",
      "Distinct niche documentation about quantum topology \{j}.",
      metadata=m,
    )
  }

  let f = @hybrid.Filter::Eq("bucket", "target")
  // Pre-filtered semantic search finds all 3 rare docs despite 90 closer background docs!
  let vec_hits = engine.search_semantic_filtered(
    "MoonBit Search Engine",
    f,
    limit=3,
  )
  assert_eq(vec_hits.length(), 3)
  for h in vec_hits {
    assert_true(h.id.has_prefix("target_"))
  }

  // Hybrid search with selective filter also retrieves all 3 target docs cleanly
  let hyb_hits = engine.search_hybrid(
    "MoonBit Search Engine",
    limit=3,
    filter=Some(f),
  )
  assert_eq(hyb_hits.length(), 3)
  for h in hyb_hits {
    assert_true(h.doc_id.has_prefix("target_"))
  }
}

///|
test "search_hybrid_dsl fuses Query DSL with vector search and excludes negated highlights" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=4)
  let m2025 : Map[String, String] = Map([])
  m2025.set("year", "2025")
  let m2026 : Map[String, String] = Map([])
  m2026.set("year", "2026")
  engine.add_document_with_vector(
    "doc_new",
    "WASM Hybrid Engine",
    "Pure MoonBit hybrid retrieval with HNSW vector fusion and delta postings.",
    [1.0, 0.0, 0.0, 0.0],
    tags=["core"],
    metadata=m2026,
  )
  engine.add_document_with_vector(
    "doc_legacy",
    "Legacy Engine",
    "Pure MoonBit hybrid retrieval using legacy deprecated storage.",
    [0.9, 0.1, 0.0, 0.0],
    tags=["legacy"],
    metadata=m2025,
  )
  engine.add_document_with_vector(
    "doc_sem",
    "Semantic Vector Store",
    "Dense vector similarity with HNSW quantization and CRC32 snapshots.",
    [0.98, 0.02, 0.0, 0.0],
    tags=["core"],
    metadata=m2026,
  )

  match
    engine.search_hybrid_dsl(
      "year:[2026 TO 2027] AND (hybrid OR \"vector fusion\") AND -legacy",
      limit=3,
      query_vector=Some([1.0, 0.0, 0.0, 0.0]),
      model=@inverted.ScoringModel::Bm25Plus(delta=1.0),
    ) {
    Ok(hits) => {
      assert_true(hits.length() >= 2)
      assert_eq(hits[0].doc_id, "doc_new")
      // Negated term "legacy" must not be highlighted in snippets
      for h in hits {
        assert_true(!h.snippet.contains("<mark>legacy</mark>"))
      }
      assert_true(hits[0].snippet.contains("<mark>"))
    }
    Err(_) => fail("expected valid DSL query")
  }

  // Strict DSL returns Err on malformed syntax; lenient DSL falls back gracefully
  assert_true(engine.search_hybrid_dsl("(\"unclosed hybrid") is Err(_))
  let lenient_hits = engine.search_hybrid_dsl_lenient(
    "(\"unclosed hybrid",
    limit=2,
  )
  assert_true(lenient_hits.length() >= 1)

  // ScoringModel::Bm25Plus works through search_hybrid and retrieve_rag_context_dsl
  let bm25p_hits = engine.search_hybrid(
    "hybrid vector",
    limit=2,
    model=@inverted.ScoringModel::Bm25Plus(delta=1.0),
  )
  assert_true(bm25p_hits.length() >= 1)

  match
    engine.retrieve_rag_context_dsl(
      "year:>=2026 AND hybrid",
      limit=2,
      context_config=@hybrid.RagContextConfig::new(max_chars=500, max_chunks=2),
    ) {
    Ok(ctx) => assert_true(ctx.citations.length() >= 1)
    Err(_) => fail("expected valid RAG DSL context")
  }
}

///|
test "strict_dsl=true blocks negated and out-of-range docs even when vectors match identically" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=4)
  let m2024 : Map[String, String] = Map([("year", "2024"), ("tier", "core")])
  let m2026 : Map[String, String] = Map([("year", "2026"), ("tier", "core")])
  let m2026_guide : Map[String, String] = Map([
    ("year", "2026"),
    ("tier", "guide"),
  ])

  // doc_legacy has an IDENTICAL vector to the query vector [1,0,0,0],
  // but contains "legacy" and has year=2024.
  engine.add_document_with_vector(
    "doc_legacy",
    "Legacy Hybrid Engine",
    "Hybrid vector retrieval with legacy index format.",
    [1.0, 0.0, 0.0, 0.0],
    metadata=m2024,
  )
  engine.add_document_with_vector(
    "doc_modern_core",
    "Modern Hybrid Engine",
    "Hybrid vector retrieval with PQ8 and MPQ8 binary snapshots.",
    [0.8, 0.6, 0.0, 0.0],
    metadata=m2026,
  )
  engine.add_document_with_vector(
    "doc_modern_guide",
    "Modern Hybrid Guide",
    "Hybrid vector tutorial for offline browser apps.",
    [0.7, 0.7, 0.0, 0.0],
    metadata=m2026_guide,
  )

  // Strict DSL enforces BOTH year:>=2026 and -legacy across lexical AND vector channels
  match
    engine.search_hybrid_dsl(
      "year:>=2026 AND hybrid AND -legacy",
      limit=5,
      query_vector=Some([1.0, 0.0, 0.0, 0.0]),
      strict_dsl=true,
    ) {
    Ok(hits) => {
      assert_eq(hits.length(), 2)
      for h in hits {
        assert_true(h.doc_id != "doc_legacy")
        assert_true(h.vector_rank > 0)
      }
    }
    Err(_) => fail("expected valid strict hybrid DSL query")
  }

  // strict_dsl=true composes cleanly with @hybrid.Filter
  let only_core = @hybrid.Filter::Eq("tier", "core")
  match
    engine.search_hybrid_dsl(
      "year:>=2026 AND hybrid",
      limit=5,
      filter=Some(only_core),
      query_vector=Some([1.0, 0.0, 0.0, 0.0]),
      strict_dsl=true,
    ) {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_modern_core")
    }
    Err(_) => fail("expected valid strict hybrid DSL + filter query")
  }

  // Strict DSL with zero lexical matches must return empty (never leak unfiltered vectors)
  match
    engine.search_hybrid_dsl(
      "year:>=2030 AND hybrid",
      limit=5,
      query_vector=Some([1.0, 0.0, 0.0, 0.0]),
      strict_dsl=true,
    ) {
    Ok(hits) => assert_eq(hits.length(), 0)
    Err(_) => fail("expected valid strict DSL query")
  }
}

///|
test "engine recency decay promotes fresher docs pre-truncation and custom synonym registration works" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=4)
  engine.register_synonym_group(["mbt", "moonbit"])
  engine.register_synonym_rule("pq", ["quantization"])

  let m_old : Map[String, String] = Map([("published", "2021-01-15")])
  let m_new : Map[String, String] = Map([("published", "2026-12-01")])
  engine.add_document_with_vector(
    "old_doc",
    "MoonBit Search Guide",
    "MoonBit search engine quantization architecture with MoonBit search notes.",
    [1.0, 0.0, 0.0, 0.0],
    metadata=m_old,
  )
  engine.add_document_with_vector(
    "new_doc",
    "MoonBit Search Guide",
    "MoonBit search engine quantization architecture.",
    [0.95, 0.31, 0.0, 0.0],
    metadata=m_new,
  )

  // Custom registered synonyms work directly in search_with_synonyms without passing a map
  let mbt_hits = engine.search_with_synonyms("mbt pq")
  assert_eq(mbt_hits.length(), 2)

  // Without decay, old_doc wins because of higher TF and exact query vector match
  let base = engine.search_hybrid(
    "MoonBit search",
    limit=1,
    query_vector=Some([1.0, 0.0, 0.0, 0.0]),
  )
  assert_eq(base[0].doc_id, "old_doc")

  // With inline ISO-date exponential decay, new_doc promotes to #1 even with limit=1
  let origin = @hybrid.parse_iso_date_days("2026-12-14").unwrap()
  let decay_cfg = @hybrid.DecayConfig::exponential(
    origin~,
    scale=365.0,
    decay=0.5,
    weight=0.75,
  )
  let fresh = engine.search_hybrid(
    "MoonBit search",
    limit=1,
    decay=Some(("published", decay_cfg)),
    query_vector=Some([1.0, 0.0, 0.0, 0.0]),
  )
  assert_eq(fresh.length(), 1)
  assert_eq(fresh[0].doc_id, "new_doc")

  // Standalone rerank_with_decay also promotes new_doc over old_doc
  let both = engine.search_hybrid(
    "MoonBit search",
    limit=2,
    query_vector=Some([1.0, 0.0, 0.0, 0.0]),
  )
  let reranked = engine.rerank_with_decay(both, "published", decay_cfg)
  assert_eq(reranked[0].doc_id, "new_doc")
  assert_eq(reranked[1].doc_id, "old_doc")
}
