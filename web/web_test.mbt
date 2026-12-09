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
