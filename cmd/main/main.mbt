///|
fn main {
  let engine = @moonsearch.SearchEngine::new()
  let doc =
    #|# MoonSearch Engine
    #|
    #|## Full-Text BM25F & Query DSL
    #|
    #|MoonSearch provides multi-field BM25F ranking, boolean and numeric range Query DSL, exact phrase queries, and typo-tolerant fuzzy search.
    #|
    #|## 中文混合检索与离线向量召回
    #|
    #|原生支持中英双语分词、中英同义词扩展、Markdown 标题感知分块、HNSW/IVF-Flat 向量检索与 RRF/MMR 融合重排，可直接编译为超轻量 WASM 运行在浏览器。
  let chunks = engine.add_markdown("intro", doc, tags=["moonbit", "wasm", "rag"])
  println(
    "Indexed chunks: \{chunks.length()}, vectors: \{engine.vector_count()}, vocab: \{engine.vocab_size()}",
  )

  for hit in engine.search("BM25F fuzzy search") {
    println("[BM25F] \{hit.doc_id} score=\{hit.score}")
  }
  match engine.explain("intro#0", "BM25F fuzzy") {
    Some(exp) => println("[EXPLAIN]\n\{exp.to_pretty_string()}")
    None => ()
  }
  match engine.did_you_mean("fuzzzy rankng") {
    Some(sug) =>
      println(
        "[DID YOU MEAN] '\{sug.original_query}' -> '\{sug.suggested_query}'",
      )
    None => ()
  }
  match
    engine.search_dsl(
      "parent_doc:intro AND chunk_index:[0 TO 1] AND (中文 OR \"exact phrase\")",
    ) {
    Ok(hits) =>
      for h in hits {
        println("[DSL RANGE] \{h.doc_id} score=\{h.score}")
      }
    Err(e) => println("[DSL ERROR] \{e.message}")
  }

  let ctx = engine.retrieve_rag_context(
    "中文 混合检索 WebAssembly",
    limit=3,
    mmr_lambda=Some(0.7),
  )
  println(
    "[RAG CONTEXT] citations=\{ctx.citations.length()}, chars=\{ctx.total_chars}",
  )

  let snap_full = engine.to_snapshot_base64(quantize_vectors=false)
  let snap_sq8 = engine.to_snapshot_base64(quantize_vectors=true)
  match @moonsearch.SearchEngine::from_snapshot_base64(snap_sq8) {
    Ok(restored) =>
      println(
        "[SNAPSHOT v2] lossless=\{snap_full.length()} chars, sq8=\{snap_sq8.length()} chars, restored_docs=\{restored.doc_count()}",
      )
    Err(_) => println("[SNAPSHOT v2] restore failed")
  }
}
