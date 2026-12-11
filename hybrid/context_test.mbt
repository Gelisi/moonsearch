///|
fn make_hit(doc_id : String, score : Double) -> @hybrid.HybridHit {
  {
    doc_id,
    score,
    lexical_score: score,
    vector_score: 0.0,
    lexical_rank: 1,
    vector_rank: -1,
    matched_terms: [],
    snippet: "",
  }
}

///|
test "build_rag_context groups chunks by parent_doc in ascending chunk_index order" {
  let docs : Map[String, @inverted.Document] = Map([])
  let m1 : Map[String, String] = Map([])
  m1.set("parent_doc", "guide")
  m1.set("chunk_index", "2")
  docs.set(
    "guide#2",
    @inverted.Document::new(
      "guide#2",
      "Hybrid Retrieval",
      "Chunk two explains RRF fusion.",
      metadata=m1,
    ),
  )
  let m2 : Map[String, String] = Map([])
  m2.set("parent_doc", "other")
  m2.set("chunk_index", "0")
  docs.set(
    "other#0",
    @inverted.Document::new(
      "other#0",
      "Codec Overview",
      "Varint compression details.",
      metadata=m2,
    ),
  )
  let m3 : Map[String, String] = Map([])
  m3.set("parent_doc", "guide")
  m3.set("chunk_index", "0")
  docs.set(
    "guide#0",
    @inverted.Document::new(
      "guide#0",
      "Introduction",
      "Chunk zero introduces MoonSearch.",
      metadata=m3,
    ),
  )

  // Retrieval order puts guide#2 first, other#0 second, guide#0 third
  let hits = [
    make_hit("guide#2", 0.95),
    make_hit("other#0", 0.80),
    make_hit("guide#0", 0.72),
  ]
  let ctx = @hybrid.build_rag_context(hits, docs)
  assert_eq(ctx.citations.length(), 3)
  // Parent "guide" wins top priority (0.95), and within "guide", chunk 0 precedes chunk 2!
  assert_eq(ctx.citations[0].doc_id, "guide#0")
  assert_eq(ctx.citations[0].index, 1)
  assert_eq(ctx.citations[1].doc_id, "guide#2")
  assert_eq(ctx.citations[1].index, 2)
  assert_eq(ctx.citations[2].doc_id, "other#0")
  assert_eq(ctx.citations[2].index, 3)
  assert_true(ctx.prompt_text.contains("[1] Introduction (guide#0)"))
  assert_true(ctx.prompt_text.contains("[2] Hybrid Retrieval (guide#2)"))
}

///|
test "build_rag_context respects max_chars budget, min_score threshold, and deduplication" {
  let docs : Map[String, @inverted.Document] = Map([])
  docs.set("a", @inverted.Document::new("a", "Doc A", "Short body A."))
  docs.set(
    "b",
    @inverted.Document::new(
      "b", "Doc B", "A much longer second document body that should overflow a tight character budget.",
    ),
  )
  docs.set("c", @inverted.Document::new("c", "Doc C", "Low score doc."))

  let hits = [
    make_hit("a", 0.9),
    make_hit("a", 0.85), // duplicate id
    make_hit("b", 0.8),
    make_hit("c", 0.1), // below min_score
  ]
  let cfg = @hybrid.RagContextConfig::new(
    max_chars=60,
    max_chunks=5,
    min_score=0.5,
  )
  let ctx = @hybrid.build_rag_context(hits, docs, config=cfg)
  assert_eq(ctx.citations.length(), 1)
  assert_eq(ctx.citations[0].doc_id, "a")
  assert_true(ctx.total_chars <= 60)
  assert_eq(ctx.skipped_budget, 1)
  assert_eq(ctx.skipped_score, 1)
}

///|
test "build_rag_context safely truncates oversized top chunk and supports plain mode" {
  let docs : Map[String, @inverted.Document] = Map([])
  docs.set(
    "big",
    @inverted.Document::new(
      "big", "Big", "MoonSearch provides bilingual Chinese and English hybrid RAG retrieval directly inside WebAssembly.",
    ),
  )
  let cfg = @hybrid.RagContextConfig::new(max_chars=45, include_citations=false)
  let ctx = @hybrid.build_rag_context([make_hit("big", 1.0)], docs, config=cfg)
  assert_eq(ctx.citations.length(), 1)
  assert_true(ctx.total_chars <= 45)
  assert_true(ctx.prompt_text.has_suffix("..."))
  assert_false(ctx.prompt_text.contains("[1]"))
}

///|
test "build_rag_context handles empty inputs and CJK character counts accurately" {
  let docs : Map[String, @inverted.Document] = Map([])
  docs.set(
    "zh",
    @inverted.Document::new(
      "zh", "中文标题", "纯零依赖混合检索引擎",
    ),
  )
  assert_eq(@hybrid.build_rag_context([], docs).citations.length(), 0)
  let ctx = @hybrid.build_rag_context(
    [make_hit("zh", 0.88)],
    docs,
    config=@hybrid.RagContextConfig::new(include_citations=false),
  )
  assert_eq(ctx.total_chars, 10)
  assert_eq(ctx.prompt_text, "纯零依赖混合检索引擎")
}
