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
}
