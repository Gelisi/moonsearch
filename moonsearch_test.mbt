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
}
