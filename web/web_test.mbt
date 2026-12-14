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
