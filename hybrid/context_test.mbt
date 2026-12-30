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

///|
test "build_rag_context keeps a Unicode body and provenance when headers exhaust the budget" {
  let id = "指南/🌙#42"
  let title = "多语言检索使用说明"
  let body = "🌍搜索🚀MoonBit"
  let docs : Map[String, @inverted.Document] = Map([])
  let metadata : Map[String, String] = Map([])
  metadata.set("parent_doc", "指南")
  metadata.set("chunk_index", "42")
  docs.set(id, @inverted.Document::new(id, title, body, metadata~))
  let header = "[1] \{title} (\{id})\n"
  let header_len = header.to_array().length()
  for
    (budget, expected) in [
      (1, "🌍"),
      (3, "🌍搜索"),
      (4, "🌍..."),
      (5, "[1] 🌍"),
      (7, "[1] 🌍搜索"),
      (8, "[1] 🌍..."),
      (header_len, "[1] \{body}"),
      (header_len + 1, "\{header}🌍"),
      (header_len + 4, "\{header}🌍..."),
      (header_len + body.to_array().length(), "\{header}\{body}"),
    ] {
    let ctx = @hybrid.build_rag_context(
      [make_hit(id, 0.91)],
      docs,
      config=@hybrid.RagContextConfig::new(max_chars=budget),
    )
    assert_eq(ctx.prompt_text, expected)
    assert_eq(ctx.total_chars, expected.to_array().length())
    assert_true(ctx.total_chars <= budget)
    assert_eq(ctx.citations.length(), 1)
    let cite = ctx.citations[0]
    assert_eq(cite.char_len, ctx.total_chars)
    assert_eq(cite.index, 1)
    assert_eq(cite.doc_id, id)
    assert_eq(cite.parent_doc, "指南")
    assert_eq(cite.chunk_index, 42)
    assert_eq(cite.title, title)
    assert_eq(cite.score, 0.91)
    assert_eq(ctx.skipped_budget, 0)
  }
}

///|
test "build_rag_context skips empty bodies and counts Unicode separators only between included blocks" {
  let docs : Map[String, @inverted.Document] = Map([])
  docs.set("empty", @inverted.Document::new("empty", "标题", ""))
  docs.set("a", @inverted.Document::new("a", "A", "🌙好"))
  docs.set("b", @inverted.Document::new("b", "B", "Hi"))
  let hits = [make_hit("empty", 1.0), make_hit("a", 0.9), make_hit("b", 0.8)]
  for
    (budget, expected, count) in [
      (0, "", 0),
      (1, "🌙", 1),
      (5, "🌙好", 1),
      (6, "🌙好🚀|Hi", 2),
    ] {
    let ctx = @hybrid.build_rag_context(
      hits,
      docs,
      config=@hybrid.RagContextConfig::new(
        max_chars=budget,
        include_citations=false,
        separator="🚀|",
      ),
    )
    assert_eq(ctx.prompt_text, expected)
    assert_eq(ctx.total_chars, expected.to_array().length())
    assert_eq(ctx.citations.length(), count)
    if count > 0 {
      assert_eq(ctx.citations[0].doc_id, "a")
      assert_eq(ctx.skipped_budget, 2 - count)
    }
  }
}

///|
test "build_rag_context renumbers compact citations after parent grouping and uses remaining space" {
  let docs : Map[String, @inverted.Document] = Map([])
  let meta : Map[String, String] = Map([])
  meta.set("parent_doc", "guide")
  meta.set("chunk_index", "2")
  docs.set(
    "late",
    @inverted.Document::new(
      "late",
      "A title longer than the entire window",
      "🌙",
      metadata=meta,
    ),
  )
  docs.set("guide", @inverted.Document::new("guide", "A", "首"))
  let hits = [make_hit("late", 1.0), make_hit("guide", 0.9)]
  let expected = "[1] A (guide)\n首🚀[2] 🌙"
  let budget = expected.to_array().length()
  let ctx = @hybrid.build_rag_context(
    hits,
    docs,
    config=@hybrid.RagContextConfig::new(max_chars=budget, separator="🚀"),
  )
  assert_eq(ctx.prompt_text, expected)
  assert_eq(ctx.total_chars, budget)
  assert_eq(ctx.citations.length(), 2)
  assert_eq(ctx.citations[0].doc_id, "guide")
  assert_eq(ctx.citations[0].char_len, budget - 6)
  assert_eq(ctx.citations[1].doc_id, "late")
  assert_eq(ctx.citations[1].char_len, 5)
  let tight = @hybrid.build_rag_context(
    hits,
    docs,
    config=@hybrid.RagContextConfig::new(max_chars=budget - 1, separator="🚀"),
  )
  assert_eq(tight.prompt_text, "[1] 🌙")
  assert_eq(tight.skipped_budget, 1)
}

///|
test "source rounds respect hit order, deduplication, filtering and standalone documents" {
  let docs : Map[String, @inverted.Document] = Map([])
  for
    (id, source) in [
      ("a2", "a"),
      ("a1", "a"),
      ("b0", "b"),
      ("b1", "b"),
      ("a0", "a"),
    ] {
    docs.set(
      id,
      @inverted.Document::new(
        id,
        id,
        id,
        metadata=Map([("parent_doc", source)]),
      ),
    )
  }
  docs.set("c", @inverted.Document::new("c", "c", "c"))
  docs.set("d", @inverted.Document::new("d", "d", "d"))
  let hits = [
    make_hit("missing", 1.0),
    make_hit("b1", 0.1),
    make_hit("a2", 0.9),
    make_hit("a2", 0.89),
    make_hit("a1", 0.8),
    make_hit("a0", 0.7),
    make_hit("b0", 0.6),
    make_hit("c", 0.5),
    make_hit("d", 0.5),
    make_hit("b1", 0.5),
  ]
  let ctx = @hybrid.build_rag_context(
    hits,
    docs,
    diverse_sources=true,
    config=@hybrid.RagContextConfig::new(min_score=0.5),
  )
  assert_eq(ctx.citations.map(c => c.doc_id), ["a2", "b0", "c", "d", "a1", "b1"])
  assert_eq(ctx.skipped_score, 1)
  assert_eq(ctx.skipped_budget, 1)
  assert_eq(ctx.citations[5].index, 6)
  assert_eq(ctx.citations[5].score, 0.5)
  assert_eq(ctx.total_chars, ctx.prompt_text.char_length())
}

///|
test "a source gets to try its next fitting chunk before another source repeats" {
  let docs : Map[String, @inverted.Document] = Map([])
  for
    (id, source, body) in [
      ("a1", "a", "甲"),
      ("a2", "a", "乙"),
      ("b1", "b", "超出预算"),
      ("b2", "b", "🌙"),
    ] {
    docs.set(
      id,
      @inverted.Document::new(
        id,
        id,
        body,
        metadata=Map([("parent_doc", source)]),
      ),
    )
  }
  let hits = ["a1", "a2", "b1", "b2"].map(id => make_hit(id, 0.8))
  let ctx = @hybrid.build_rag_context(
    hits,
    docs,
    diverse_sources=true,
    config=@hybrid.RagContextConfig::new(
      max_chars=3,
      include_citations=false,
      separator="|",
    ),
  )
  assert_eq(ctx.prompt_text, "甲|🌙")
  assert_eq(ctx.citations.map(c => c.doc_id), ["a1", "b2"])
  assert_eq(ctx.skipped_budget, 2)
  assert_eq(ctx.total_chars, 3)
}

///|
test "source rounds keep filling when only one source remains" {
  let docs : Map[String, @inverted.Document] = Map([])
  let hits : Array[@hybrid.HybridHit] = []
  for i = 0; i < 12; i = i + 1 {
    let id = "guide#\{i}"
    docs.set(
      id,
      @inverted.Document::new(
        id,
        "手册",
        "检索🌙",
        metadata=Map([("parent_doc", "guide")]),
      ),
    )
    hits.push(make_hit(id, 0.8))
  }
  for budget in [0, 1, 7, 99, 224, 225, 233, 500] {
    let config = @hybrid.RagContextConfig::new(
      max_chars=budget,
      max_chunks=12,
      group_by_parent=false,
    )
    let ctx = @hybrid.build_rag_context(
      hits,
      docs,
      config~,
      diverse_sources=true,
    )
    assert_eq(ctx, @hybrid.build_rag_context(hits, docs, config~))
    assert_true(ctx.total_chars <= budget)
    assert_eq(ctx.total_chars, ctx.prompt_text.char_length())
    if budget == 500 {
      assert_eq(ctx.citations.length(), 12)
    }
  }
}
