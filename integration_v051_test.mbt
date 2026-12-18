///|
test "e2e v0.5.1: retrieve_rag_context_multi_query bridges bilingual rewrites into cited RAG context" {
  let engine = @moonsearch.SearchEngine::new(
    tokenizer_config=@tokenizer.TokenizerConfig::bilingual_dict(),
    vector_dim=16,
  )
  let guide_md = "# Edge Vector Retrieval Guide\n\n## PQ8 Quantization\nPQ8 compresses embeddings 16x to 64x using subspace codebooks and O(M) lookup tables.\n\n## MPQ8 Snapshots\nMPQ8 binary persistence restores quantized indexes with CRC32 verification and zero retraining."
  let _ = engine.add_markdown("edge_guide", guide_md, tags=["vector", "rag"])
  engine.add_document(
    "other_doc",
    "CSS Grid Layout",
    "Responsive browser layout guide for static sites.",
    tags=["web"],
  )

  let hits = engine.search_multi_query_hybrid(
    ["PQ8 subspace codebooks", "MPQ8 持久化 CRC32 校验"],
    limit=3,
    synonyms=Some(engine.synonyms),
  )
  assert_true(hits.length() >= 2)
  assert_true(hits[0].snippet.contains("<mark>"))

  let ctx = engine.retrieve_rag_context_multi_query(
    ["PQ8 subspace codebooks", "MPQ8 持久化 CRC32 校验"],
    limit=3,
    synonyms=Some(engine.synonyms),
    context_config=@hybrid.RagContextConfig::new(max_chars=1200, max_chunks=2),
  )
  assert_eq(ctx.citations.length(), 2)
  assert_true(ctx.prompt_text.contains("[1]"))
  assert_true(ctx.prompt_text.contains("PQ8"))
  assert_false(ctx.prompt_text.contains("CSS Grid"))
}

///|
test "e2e v0.5.1: evaluate_retrieval benchmarks hybrid synonym fusion vs pure lexical retrieval" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=16)
  engine.register_synonym_group(["wasm", "webassembly"])
  engine.register_synonym_group(["llm", "大模型"])

  engine.add_document(
    "d_wasm",
    "WebAssembly Edge Runtime",
    "Run zero-dependency hybrid retrieval inside browser workers.",
    tags=["runtime"],
  )
  engine.add_document(
    "d_llm",
    "大模型 本地检索",
    "面向智能体上下文窗口的预算控制与引用拼装。",
    tags=["rag"],
  )
  engine.add_document(
    "d_noise",
    "Legacy SQL Driver",
    "Connect relational pools over TCP sockets.",
    tags=["db"],
  )

  let suite = [
    @hybrid.EvalCase::new("wasm browser worker", Map([("d_wasm", 2.0)])),
    @hybrid.EvalCase::new("llm 上下文 引用", Map([("d_llm", 2.0)])),
  ]

  let no_syn_report = engine.evaluate_retrieval(suite, k=3)
  let syn_report = engine.evaluate_retrieval(
    suite,
    k=3,
    synonyms=Some(engine.synonyms),
  )
  assert_eq(syn_report.query_count, 2)
  assert_eq(syn_report.k, 3)
  assert_true(syn_report.mean_ndcg >= no_syn_report.mean_ndcg)
  assert_true((syn_report.mean_mrr - 1.0).abs() < 1.0e-12)
  assert_true((syn_report.mean_recall - 1.0).abs() < 1.0e-12)
}
