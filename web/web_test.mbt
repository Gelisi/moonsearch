///|
test "web bridge initializes bilingual demo, searches all modes, and exports snapshots" {
  let stats = @web.ms_init_demo()
  assert_true(stats.contains("\"doc_count\":10"))
  assert_true(stats.contains("\"vector_count\":10"))

  // Hybrid RRF (English)
  let hyb_en = @web.ms_search_json(
    "BM25F hybrid vector", "hybrid_rrf", 5, "", "", 70,
  )
  assert_true(hyb_en.contains("\"error\":\"\""))
  assert_true(hyb_en.contains("moonsearch-arch"))
  assert_true(hyb_en.contains("<mark>"))

  // Hybrid RRF (Chinese + lang filter)
  let hyb_zh = @web.ms_search_json(
    "浏览器离线向量检索", "hybrid_rrf", 5, "zh", "", 100,
  )
  assert_true(hyb_zh.contains("zh-vector-quantize"))
  assert_false(hyb_zh.contains("moonsearch-arch"))

  // Query DSL mode + syntax error reporting
  let dsl_ok = @web.ms_search_json(
    "title:BM25F OR tag:crc32", "dsl", 5, "", "", 100,
  )
  assert_true(dsl_ok.contains("bm25f-ranking"))
  assert_true(dsl_ok.contains("binary-codec-msch"))

  let dsl_err = @web.ms_search_json("(unclosed \"quote", "dsl", 5, "", "", 100)
  assert_false(dsl_err.contains("\"error\":\"\""))

  // Fuzzy, semantic, phrase, tfidf modes
  assert_true(
    @web.ms_search_json("retrival", "fuzzy", 5, "", "", 100).contains(
      "moonsearch-arch",
    ),
  )
  assert_true(
    @web.ms_search_json("offline WASM search", "semantic", 5, "", "", 100).contains(
      "\"hits\":[{",
    ),
  )
  assert_true(
    @web.ms_search_json("exact phrase", "phrase", 5, "", "", 100).contains(
      "bm25f-ranking",
    ),
  )
  assert_true(
    @web.ms_search_json("CRC32", "tfidf", 5, "", "", 100).contains(
      "binary-codec-msch",
    ),
  )

  // Suggest & Facets
  assert_true(@web.ms_suggest_json("moon", 5).contains("moonbit"))
  let facets = @web.ms_facets_json("", "")
  assert_true(facets.contains("\"value\":\"zh\",\"count\":4"))
  assert_true(facets.contains("\"value\":\"en\",\"count\":6"))

  // Snapshot round-trip through Base64 + CRC32 verification
  let snap_b64 = @web.ms_export_snapshot_b64()
  assert_true(snap_b64.length() > 100)
  let cleared = @web.ms_reset()
  assert_true(cleared.contains("\"doc_count\":0"))
  let restored = @web.ms_import_snapshot_b64(snap_b64)
  assert_true(restored.contains("\"ok\":true"))
  assert_true(restored.contains("\"doc_count\":10"))

  // Corrupted Base64 snapshot cleanly returns ok:false
  let bad = @web.ms_import_snapshot_b64("AAAA!!!!")
  assert_true(bad.contains("\"ok\":false"))

  // Add document, add markdown, remove document, JSON export/import
  assert_true(
    @web.ms_add_document(
      "custom1", "Custom Doc", "Hello MoonBit", "custom,demo", "en", "core",
    ).contains("\"doc_count\":11"),
  )
  assert_true(
    @web.ms_add_markdown("md1", "# Top\n\n## Sub\n\nMarkdown chunk body.", "md").contains(
      "\"chunks\":1",
    ),
  )
  assert_true(@web.ms_remove_document("custom1").contains("\"removed\":true"))

  let corpus = @web.ms_export_corpus_json()
  let _ = @web.ms_reset()
  let imp = @web.ms_import_corpus_json(corpus)
  assert_true(imp.contains("\"ok\":true"))
  assert_true(imp.contains("\"imported\":11"))
}

///|
test "web bridge exposes explain, did_you_mean, bilingual synonyms, range DSL, RAG context, and SQ8 snapshots" {
  let stats = @web.ms_init_demo()
  assert_true(stats.contains("\"sq8_snapshot_bytes\":"))

  // Range DSL against year metadata
  let range_res = @web.ms_search_json(
    "year:[2026 TO 2026] AND tag:rag", "dsl", 10, "", "", 100,
  )
  assert_true(range_res.contains("\"error\":\"\""))
  assert_true(range_res.contains("moonsearch-arch"))
  assert_false(range_res.contains("rag-mmr-diversity"))

  // Cross-lingual synonym search ("大模型" matches English LLM doc)
  let syn_res = @web.ms_search_json("大模型", "synonyms", 10, "", "", 100)
  assert_true(syn_res.contains("rag-mmr-diversity"))
  let hyb_syn = @web.ms_search_json(
    "大模型 向量", "hybrid_synonyms", 5, "", "", 70,
  )
  assert_true(hyb_syn.contains("\"hits\":[{"))

  // Per-term BM25F & BM25+ score explanation
  let exp = @web.ms_explain_json("bm25f-ranking", "BM25F phrase", "bm25")
  assert_true(exp.contains("\"found\":true"))
  assert_true(exp.contains("\"model\":\"BM25F\""))
  assert_true(exp.contains("\"term_score\":"))
  let exp_plus = @web.ms_explain_json(
    "bm25f-ranking", "BM25F phrase", "bm25plus",
  )
  assert_true(exp_plus.contains("\"found\":true"))
  assert_true(exp_plus.contains("\"model\":\"BM25+"))
  assert_true(
    @web.ms_search_json("BM25F phrase", "bm25plus", 5, "", "", 100).contains(
      "bm25f-ranking",
    ),
  )
  assert_true(
    @web.ms_explain_json("nonexistent", "BM25F", "bm25").contains(
      "\"found\":false",
    ),
  )

  // Did You Mean spell suggestion (note: "retrival" appears verbatim in query-dsl-guide as an example)
  let dym = @web.ms_did_you_mean_json("hybrd quantizaton")
  assert_true(dym.contains("\"has_suggestion\":true"))
  assert_true(dym.contains("hybrid quantization"))
  assert_true(
    @web.ms_did_you_mean_json("BM25F hybrid").contains(
      "\"has_suggestion\":false",
    ),
  )

  // Budgeted RAG context assembly
  let rag = @web.ms_retrieve_rag_context_json(
    "BM25F hybrid vector", 4, "", "", 70, true, 650,
  )
  assert_true(rag.contains("[1]"))
  assert_true(rag.contains("\"citations\":[{"))

  // SQ8 compact snapshot round-trip is smaller than lossless snapshot
  let full_b64 = @web.ms_export_snapshot_b64()
  let sq8_b64 = @web.ms_export_snapshot_sq8_b64()
  assert_true(sq8_b64.length() < full_b64.length())
  let _ = @web.ms_reset()
  let imp_sq8 = @web.ms_import_snapshot_b64(sq8_b64)
  assert_true(imp_sq8.contains("\"ok\":true"))
  assert_true(imp_sq8.contains("\"doc_count\":10"))
}

///|
test "web bridge loads MoonSearch API docs corpus and exposes live CjkDict tokenizer inspector" {
  let stats = @web.ms_init_api_docs()
  assert_true(stats.contains("\"doc_count\":"))
  let api_hit = @web.ms_search_json(
    "CjkDict MIVF", "hybrid_rrf", 5, "", "", 100,
  )
  assert_true(
    api_hit.contains("pkg-tokenizer") || api_hit.contains("pkg-hybrid-codec"),
  )

  let zh_hit = @web.ms_search_json(
    "预过滤 零重聚类", "hybrid_rrf", 5, "zh", "", 100,
  )
  assert_true(zh_hit.contains("zh-api-handbook"))

  let dict_toks = @web.ms_tokenize_json(
    "搜索引擎支持倒排索引与检索增强生成", true,
  )
  let gram_toks = @web.ms_tokenize_json(
    "搜索引擎支持倒排索引与检索增强生成", false,
  )
  assert_true(dict_toks.contains("\"mode\":\"cjk_dict_bmm\""))
  assert_true(dict_toks.contains("\"搜索引擎\""))
  assert_true(dict_toks.contains("\"检索增强生成\""))
  assert_true(gram_toks.contains("\"mode\":\"cjk_1_2gram\""))
  // Dictionary mode emits strictly fewer tokens than unigram+bigram mode
  assert_true(dict_toks.length() < gram_toks.length())
}

///|
test "web bridge supports strict hybrid_dsl mode and exponential recency decay" {
  let _ = @web.ms_init_demo()

  // Strict Hybrid DSL enforces year:[2026 TO 2026] and -fuzzy across lexical + vector channels
  let hdsl = @web.ms_search_json(
    "year:[2026 TO 2026] AND (hybrid OR vector) AND -fuzzy", "hybrid_dsl", 10, "",
    "", 100,
  )
  assert_true(hdsl.contains("\"error\":\"\""))
  assert_true(hdsl.contains("moonsearch-arch"))
  // 2025 docs and query-dsl-guide (contains "fuzzy") must be strictly excluded
  assert_false(hdsl.contains("rag-mmr-diversity"))
  assert_false(hdsl.contains("query-dsl-guide"))

  // Malformed Hybrid DSL reports parse error cleanly
  let hdsl_err = @web.ms_search_json(
    "(unclosed \"hybrid", "hybrid_dsl", 5, "", "", 100,
  )
  assert_false(hdsl_err.contains("\"error\":\"\""))

  // Recency decay boosts 2026 docs over 2025 docs via ms_search_decay_json
  let with_decay = @web.ms_search_decay_json(
    "RAG chunk context", "hybrid_rrf", 5, "", "", 100, "year", 2026.0, 1.0, 80,
  )
  assert_true(with_decay.contains("\"error\":\"\""))
  assert_true(with_decay.contains("\"hits\":[{"))

  // Disabled decay (weight=0) matches ms_search_json exactly
  let no_decay = @web.ms_search_decay_json(
    "BM25F hybrid vector", "hybrid_rrf", 5, "", "", 70, "year", 2026.0, 1.0, 0,
  )
  let baseline = @web.ms_search_json(
    "BM25F hybrid vector", "hybrid_rrf", 5, "", "", 70,
  )
  assert_eq(no_decay, baseline)
}

///|
test "web bridge exposes multi-query search, multi-query RAG context, and IR evaluation" {
  let _ = @web.ms_init_demo()

  // Multi-query hybrid search accepts newline-separated rewrites and returns highlighted hits
  let multi = @web.ms_search_multi_query_json(
    "BM25F hybrid vector\n向量 混合 检索 BM25F", 5, "", "", 70, true, 60.0,
  )
  assert_true(multi.contains("\"error\":\"\""))
  assert_true(multi.contains("\"mode\":\"multi_query_rrf\""))
  assert_true(multi.contains("\"rrf_k\":60"))
  assert_true(
    multi.contains(
      "\"queries\":[\"BM25F hybrid vector\",\"向量 混合 检索 BM25F\"]",
    ),
  )
  assert_true(multi.contains("\"hits\":[{"))
  assert_true(multi.contains("moonsearch-arch"))
  assert_true(multi.contains("zh-vector-quantize"))
  assert_true(multi.contains("<mark>"))

  // Multi-query search applies language filters and handles empty input gracefully
  let zh_multi = @web.ms_search_multi_query_json(
    "BM25F hybrid vector\n向量 混合 检索 BM25F", 5, "zh", "", 100, false, 60.0,
  )
  assert_true(zh_multi.contains("zh-vector-quantize"))
  assert_false(zh_multi.contains("moonsearch-arch"))
  let empty_multi = @web.ms_search_multi_query_json(
    " , \n ", 5, "", "", 100, false, 60.0,
  )
  assert_true(empty_multi.contains("\"queries\":[]"))
  assert_true(empty_multi.contains("\"hits\":[]"))

  // Multi-query RAG context fans out across rewrites and returns cited prompt context
  let rag = @web.ms_retrieve_rag_multi_query_json(
    "BM25F hybrid vector\n向量 混合 检索 BM25F", 4, "", "", 70, true, 700,
  )
  assert_true(
    rag.contains(
      "\"queries\":[\"BM25F hybrid vector\",\"向量 混合 检索 BM25F\"]",
    ),
  )
  assert_true(rag.contains("\"prompt_text\":\"[1]"))
  assert_true(rag.contains("\"citations\":[{"))
  assert_true(rag.contains("\"doc_id\":\"zh-vector-quantize\""))
  assert_true(rag.contains("\"total_chars\":"))

  // Online IR evaluation lab: single-query vs multi-query report + positive deltas
  let suite =
    #|BM25F phrase proximity slop || BM25F phrase proximity slop | Boolean query DSL numeric ranges wildcards fuzzy matching || bm25f-ranking:1,query-dsl-guide:1
    #|CRC32 checksum binary snapshot || CRC32 checksum binary snapshot | 索引持久化 防篡改 快照 JSON || binary-codec-msch:1,zh-snapshot-storage:1
    #|diversity || diversity | MMR redundant context windows || rag-mmr-diversity:1
    #|索引 || 索引 | 持久化 快照 JSON || zh-snapshot-storage:1
    #|VP-Tree HNSW IVF SQ8 || VP-Tree HNSW IVF SQ8 | 浏览器 离线 向量 检索 标量量化 || vector-hnsw-vptree:1,zh-vector-quantize:1
  let report = @web.ms_evaluate_batch_json(suite, 5, "", "", true)
  assert_true(report.contains("\"error\":\"\""))
  assert_true(report.contains("\"k\":5"))
  assert_true(report.contains("\"query_count\":5"))
  assert_true(report.contains("\"single\":{\"mean_ndcg\":"))
  assert_true(report.contains("\"multi\":{\"mean_ndcg\":"))
  assert_true(report.contains("\"delta\":{\"ndcg\":"))
  assert_true(report.contains("\"single_ranked\":[{"))
  assert_true(report.contains("\"multi_ranked\":[{"))
  assert_true(report.contains("\"rewrites\":["))
  // Default demo suite demonstrates a positive multi-query gain over single-query retrieval
  assert_false(report.contains("\"delta\":{\"ndcg\":-"))
  assert_false(report.contains(",\"mrr\":-"))

  // Malformed suite lines report a descriptive error rather than crashing
  let bad_suite = @web.ms_evaluate_batch_json(
    "missing separators", 5, "", "", false,
  )
  assert_true(bad_suite.contains("\"error\":\"line 1:"))
  assert_true(bad_suite.contains("\"query_count\":0"))
  let empty_suite = @web.ms_evaluate_batch_json(
    "  \n# comment only\n", 5, "", "", false,
  )
  assert_true(empty_suite.contains("\"error\":\"evaluation suite is empty\""))
}

///|
test "web bridge supports external Transformers.js vectors, HNSW/PQ8 search, and hybrid fusion" {
  ignore(@web.ms_reset())
  assert_true(
    @web.ms_add_document_with_vector(
      "v1", "MoonBit Vector Search", "External embeddings in HNSW.", "1,0,0,0", "vec,core",
      "en", "core",
    ).contains("\"ok\":true"),
  )
  assert_true(
    @web.ms_add_document_with_vector(
      "v2", "Product Quantization", "PQ8 compresses vectors into bytes.", "0,1,0,0",
      "vec", "en", "core",
    ).contains("\"dim\":4"),
  )
  assert_true(
    @web.ms_add_document_with_vector(
      "v3", "Hybrid Retrieval", "BM25F fused with dense vectors.", "0,0,1,0", "vec",
      "en", "guide",
    ).contains("\"doc_count\":3"),
  )
  assert_true(
    @web.ms_add_document_with_vector(
      "v4", "中文语义向量检索", "来自 BGE-small-zh 的真实中文向量示例。",
      "0,0,0,1", "向量,中文", "zh", "core",
    ).contains("\"ok\":true"),
  )

  let dense = @web.ms_search_vector_json("1,0,0,0", 1, "", "")
  assert_true(dense.contains("\"error\":\"\""))
  assert_true(dense.contains("\"mode\":\"external_vector\""))
  assert_true(dense.contains("v1"))
  assert_false(dense.contains("\"doc_id\":\"v2\""))

  let filtered = @web.ms_search_vector_json("0,0,0,1", 2, "zh", "")
  assert_true(filtered.contains("v4"))
  assert_false(filtered.contains("\"doc_id\":\"v1\""))

  let hybrid = @web.ms_search_hybrid_vector_json(
    "vector search", "1,0,0,0", 3, "", "", 100,
  )
  assert_true(hybrid.contains("\"mode\":\"hybrid_external_vector\""))
  assert_true(hybrid.contains("v1"))
  assert_true(hybrid.contains("\"vector_rank\":1"))

  let pq = @web.ms_search_vector_pq8_json("0,1,0,0", 2, "", "")
  assert_true(pq.contains("\"mode\":\"external_vector_pq8\""))
  assert_true(pq.contains("\"compression_ratio\":"))
  assert_true(pq.contains("v2"))

  // Invalid vectors fail cleanly
  assert_true(
    @web.ms_search_vector_json("not,a,vector", 2, "", "").contains(
      "invalid query vector",
    ),
  )
  assert_true(
    @web.ms_add_document_with_vector("bad", "Bad", "Body", "1,,2", "", "", "").contains(
      "\"ok\":false",
    ),
  )
  assert_true(
    @web.ms_search_vector_pq8_json("", 2, "", "").contains(
      "invalid query vector",
    ),
  )

  // Empty PQ8 corpus returns empty hits with a valid compression ratio
  ignore(@web.ms_reset())
  let empty_pq = @web.ms_search_vector_pq8_json("1,0", 2, "", "")
  assert_true(empty_pq.contains("\"hits\":[]"))
  assert_true(empty_pq.contains("\"compression_ratio\":1.0"))
}

///|
test "Markdown JS bindings share parent IDs, support replacement and preserve stats" {
  ignore(@web.ms_reset())
  assert_eq(@web.ms_index_markdown("guide", "# A\nAlpha\n# B\nObsolete", ""), 2)
  let res = @web.ms_add_markdown("guide", "# A\nAlpha", "new")
  assert_true(res.contains("\"chunks\":1"))
  assert_true(res.contains("\"doc_count\":1"))
  assert_true(res.contains("\"vector_count\":1"))
  let hits = @web.ms_search_json("obsolete", "hybrid_dsl", 4, "", "", 100)
  assert_true(hits.contains("\"hits\":[]"))
  assert_eq(@web.ms_remove_markdown("guide"), "{\"removed\":1}")
  assert_eq(@web.ms_remove_markdown("guide"), "{\"removed\":0}")
  assert_true(@web.ms_stats_json().contains("\"doc_count\":0"))
  assert_true(@web.ms_stats_json().contains("\"vector_count\":0"))
}

///|
test "web patch writes require a checkpoint and reject unrecorded edits" {
  ignore(@web.ms_reset())
  assert_true(
    @web.ms_update_markdown_delta_json("guide", "one", "").contains(
      "\"ok\":false",
    ),
  )
  assert_true(@web.ms_stats_json().contains("\"doc_count\":0"))
  ignore(@web.ms_index_markdown("guide", "# A\nOne\n# B\nTwo", ""))
  ignore(@web.ms_export_snapshot_b64())
  let report = @web.ms_update_markdown_delta_json("guide", "# A\nOne", "")
  assert_true(report.contains("\"ok\":true"))
  assert_true(report.contains("\"unchanged\":1"))
  assert_true(report.contains("\"removed\":1"))
  assert_true(report.contains("\"delta\":\"TVND"))
  ignore(@web.ms_index_markdown("other", "Ordinary edit", ""))
  assert_true(@web.ms_apply_delta_b64("bad").contains("base snapshot first"))
  assert_true(
    @web.ms_update_markdown_delta_json("guide", "pending", "").contains(
      "\"ok\":false",
    ),
  )
  assert_true(@web.ms_export_corpus_json().contains("Ordinary edit"))
}

///|
test "web replays a MoonBit patch once, rejects a corrupt or repeated frame" {
  let source = @moonsearch.SearchEngine::new()
  ignore(source.add_markdown("guide", "Original"))
  let base = source.to_snapshot_base64()
  let (_, delta) = source.update_markdown_delta_base64("guide", "Changed")
  assert_true(@web.ms_import_snapshot_b64(base).contains("\"ok\":true"))
  assert_true(@web.ms_apply_delta_b64("!").contains("\"ok\":false"))
  assert_true(@web.ms_export_corpus_json().contains("Original"))
  assert_true(@web.ms_apply_delta_b64(delta).contains("\"upserted\":1"))
  assert_true(@web.ms_apply_delta_b64(delta).contains("\"ok\":false"))
  assert_true(@web.ms_export_corpus_json().contains("Changed"))
}
