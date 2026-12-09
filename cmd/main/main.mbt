///|
fn main {
  let engine = @moonsearch.SearchEngine::new()
  let doc =
    #|# MoonSearch Engine
    #|
    #|## Full-Text BM25F & Query DSL
    #|
    #|MoonSearch provides multi-field BM25F ranking, boolean Query DSL, exact phrase queries, and typo-tolerant fuzzy search.
    #|
    #|## 中文混合检索与离线向量召回
    #|
    #|原生支持中英双语分词、Markdown 标题感知分块、HNSW 向量检索与 RRF/MMR 融合重排，可直接编译为超轻量 WASM 运行在浏览器。
  let chunks = engine.add_markdown("intro", doc, tags=["moonbit", "wasm", "rag"])
  println(
    "Indexed chunks: \{chunks.length()}, vectors: \{engine.vector_count()}, vocab: \{engine.vocab_size()}",
  )

  for hit in engine.search("BM25F fuzzy search") {
    println("[BM25F] \{hit.doc_id} score=\{hit.score}")
  }
  match engine.search_dsl("parent_doc:intro AND (中文 OR \"exact phrase\")") {
    Ok(hits) =>
      for h in hits {
        println("[DSL] \{h.doc_id} score=\{h.score}")
      }
    Err(e) => println("[DSL ERROR] \{e.message}")
  }
  for
    hit in engine.search_hybrid(
      "中文 混合检索 WASM",
      limit=2,
      mmr_lambda=Some(0.7),
    ) {
    println("[HYBRID] \{hit.doc_id} score=\{hit.score} snippet=\{hit.snippet}")
  }

  let snap = engine.to_snapshot_base64()
  match @moonsearch.SearchEngine::from_snapshot_base64(snap) {
    Ok(restored) =>
      println(
        "[SNAPSHOT] MSCH Base64 len=\{snap.length()} chars, restored_docs=\{restored.doc_count()}",
      )
    Err(_) => println("[SNAPSHOT] restore failed")
  }
}
