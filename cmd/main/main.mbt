///|
fn main {
  let engine = @moonsearch.SearchEngine::new()
  let doc =
    #|# MoonSearch Engine
    #|
    #|## Full-Text BM25F
    #|
    #|MoonSearch provides fast multi-field BM25F ranking, exact phrase queries, and typo-tolerant fuzzy search.
    #|
    #|## 中文与 RAG 检索
    #|
    #|原生支持中英双语倒排索引与 Markdown 标题感知分块，可直接编译为超轻量 WASM 运行在浏览器与边缘设备。
  let chunks = engine.add_markdown("intro", doc, tags=["moonbit", "wasm", "rag"])
  println("Indexed chunks: \{chunks.length()}, vocab: \{engine.vocab_size()}")
  for hit in engine.search("BM25F fuzzy search") {
    println("[EN] \{hit.doc_id} score=\{hit.score}")
  }
  for hit in engine.search("中文 倒排索引 WASM") {
    println("[ZH] \{hit.doc_id} score=\{hit.score}")
  }
  for hit in engine.search_fuzzy("fuzxy serch", max_edits=1) {
    println("[FUZZY] \{hit.doc_id} score=\{hit.score}")
  }
}
