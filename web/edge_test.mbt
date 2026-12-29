///|
test "web edge: ms_search_json handles zero limit, empty query, and unknown mode fallback" {
  let _ = @web.ms_init_demo()
  let res = @web.ms_search_json("BM25F", "unknown_mode", 0, "", "", 100)
  assert_true(res.contains("\"error\":\"\""))
  assert_true(res.contains("\"hits\":[{"))
  let empty = @web.ms_search_json("", "bm25", 5, "", "", 100)
  assert_true(empty.contains("\"hits\":[]"))
}

///|
test "web edge: ms_facets_json respects active lang and tier filters" {
  let _ = @web.ms_init_demo()
  let zh_core = @web.ms_facets_json("zh", "core")
  assert_true(zh_core.contains("\"value\":\"zh\""))
  assert_false(zh_core.contains("\"value\":\"en\""))
  assert_false(zh_core.contains("\"value\":\"guide\""))
}

///|
test "web edge: ms_retrieve_rag_context_json handles tight budget and empty matches" {
  let _ = @web.ms_init_demo()
  let tight = @web.ms_retrieve_rag_context_json(
    "BM25F", 5, "", "", 70, false, 120,
  )
  assert_true(tight.contains("\"citations\":[{"))
  let none = @web.ms_retrieve_rag_context_json(
    "xyzzy_no_match_999", 5, "nonexistent_lang", "", 100, false, 500,
  )
  assert_true(none.contains("\"citations\":[]"))
}

///|
test "web edge: ms_tokenize_json handles empty string and mixed ASCII+CJK offsets" {
  assert_true(@web.ms_tokenize_json("", true).contains("\"count\":0"))
  let mixed = @web.ms_tokenize_json("WASM 搜索引擎", true)
  assert_true(mixed.contains("\"wasm\""))
  assert_true(mixed.contains("\"搜索引擎\""))
  assert_true(mixed.contains("\"is_cjk\":true"))
  assert_true(mixed.contains("\"is_cjk\":false"))
}

///|
test "web edge: ms_import_corpus_json and ms_import_snapshot_b64 return ok:false cleanly on bad input" {
  let _ = @web.ms_init_demo()
  assert_true(@web.ms_import_corpus_json("not json").contains("\"ok\":false"))
  assert_true(@web.ms_import_snapshot_b64("QUFB").contains("\"ok\":false"))
}

///|
test "web edge: ms_explain_json supports tfidf model and missing document safely" {
  let _ = @web.ms_init_demo()
  let tfidf = @web.ms_explain_json("bm25f-ranking", "BM25F", "tfidf")
  assert_true(tfidf.contains("\"model\":\"TF-IDF\""))
  assert_true(tfidf.contains("\"found\":true"))
  let missing = @web.ms_explain_json("ghost", "BM25F", "tfidf")
  assert_true(missing.contains("\"found\":false"))
}
