///|
fn make_doc(
  id : String,
  title : String,
  body : String,
  tags : Array[String],
  pairs : Array[(String, String)],
) -> @inverted.Document {
  let meta : Map[String, String] = Map([])
  for p in pairs {
    meta.set(p.0, p.1)
  }
  @inverted.Document::new(id, title, body, tags~, metadata=meta)
}

///|
test "rrf fusion lifts dual-channel consensus document to rank 1" {
  let lex : Array[@inverted.SearchHit] = [
    { doc_id: "only_lex", score: 9.5, matched_terms: ["bm25"], },
    { doc_id: "both", score: 7.0, matched_terms: ["bm25", "rag"], },
    { doc_id: "tail", score: 2.0, matched_terms: ["rag"], },
  ]
  let vec : Array[@vector.VectorHit] = [
    { id: "only_vec", score: 0.92, distance: 0.08, },
    { id: "both", score: 0.89, distance: 0.11, },
  ]

  let fused = @hybrid.fuse_hits(lex, vec, limit=5)
  assert_eq(fused.length(), 4)
  assert_eq(fused[0].doc_id, "both")
  assert_eq(fused[0].lexical_rank, 2)
  assert_eq(fused[0].vector_rank, 2)
  assert_true(fused[0].score > fused[1].score)
}

///|
test "linear min-max fusion respects lexical vs vector weights" {
  let lex : Array[@inverted.SearchHit] = [
    { doc_id: "a", score: 10.0, matched_terms: ["x"], },
    { doc_id: "b", score: 1.0, matched_terms: ["x"], },
  ]
  let vec : Array[@vector.VectorHit] = [
    { id: "b", score: 0.95, distance: 0.05, },
    { id: "a", score: 0.10, distance: 0.90, },
  ]

  let lex_heavy = @hybrid.fuse_hits(
    lex,
    vec,
    strategy=Linear(lexical_weight=0.8, vector_weight=0.2),
  )
  assert_eq(lex_heavy[0].doc_id, "a")

  let vec_heavy = @hybrid.fuse_hits(
    lex,
    vec,
    strategy=Linear(lexical_weight=0.2, vector_weight=0.8),
  )
  assert_eq(vec_heavy[0].doc_id, "b")
}

///|
test "z-score fusion is invariant to raw score scaling" {
  let lex_small : Array[@inverted.SearchHit] = [
    { doc_id: "d1", score: 3.0, matched_terms: ["a"], },
    { doc_id: "d2", score: 2.0, matched_terms: ["a"], },
    { doc_id: "d3", score: 1.0, matched_terms: ["a"], },
  ]
  let lex_scaled : Array[@inverted.SearchHit] = [
    { doc_id: "d1", score: 300.0, matched_terms: ["a"], },
    { doc_id: "d2", score: 200.0, matched_terms: ["a"], },
    { doc_id: "d3", score: 100.0, matched_terms: ["a"], },
  ]
  let vec : Array[@vector.VectorHit] = [
    { id: "d2", score: 0.9, distance: 0.1, },
    { id: "d1", score: 0.5, distance: 0.5, },
    { id: "d3", score: 0.1, distance: 0.9, },
  ]
  let strat = @hybrid.FusionStrategy::ZScore(
    lexical_weight=0.5,
    vector_weight=0.5,
  )
  let r1 = @hybrid.fuse_hits(lex_small, vec, strategy=strat)
  let r2 = @hybrid.fuse_hits(lex_scaled, vec, strategy=strat)
  assert_eq(r1[0].doc_id, r2[0].doc_id)
  assert_true((r1[0].score - r2[0].score).abs() < 1.0e-9)
}

///|
test "ndcg_at_k scores ideal order as 1.0 and degraded order strictly lower" {
  let rel : Map[String, Double] = Map([])
  rel.set("best", 3.0)
  rel.set("mid", 2.0)
  rel.set("low", 1.0)

  let ideal : Array[@hybrid.HybridHit] = [
    {
      doc_id: "best",
      score: 3.0,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 1,
      vector_rank: 1,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "mid",
      score: 2.0,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 2,
      vector_rank: 2,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "low",
      score: 1.0,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 3,
      vector_rank: 3,
      matched_terms: [],
      snippet: "",
    },
  ]
  let reversed : Array[@hybrid.HybridHit] = [ideal[2], ideal[1], ideal[0]]
  assert_true((@hybrid.ndcg_at_k(ideal, rel, k=3) - 1.0).abs() < 1.0e-9)
  assert_true(@hybrid.ndcg_at_k(reversed, rel, k=3) < 0.85)
}

///|
test "mmr reranking demotes near-duplicate RAG chunks and increases diversity" {
  let hits : Array[@hybrid.HybridHit] = [
    {
      doc_id: "c1",
      score: 0.95,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 1,
      vector_rank: 1,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "c1_dup",
      score: 0.93,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 2,
      vector_rank: 2,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "c2_diverse",
      score: 0.85,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 3,
      vector_rank: 3,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "c3_diverse",
      score: 0.80,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 4,
      vector_rank: 4,
      matched_terms: [],
      snippet: "",
    },
  ]
  let vecs : Map[String, Array[Double]] = Map([])
  vecs.set("c1", [1.0, 0.0, 0.0])
  vecs.set("c1_dup", [0.995, 0.099, 0.0])
  vecs.set("c2_diverse", [0.0, 1.0, 0.0])
  vecs.set("c3_diverse", [0.0, 0.0, 1.0])

  // Pure relevance keeps c1_dup at #2
  let pure_rel = @hybrid.rerank_mmr(hits, vecs, lambda=1.0, limit=3)
  assert_eq(pure_rel[0].doc_id, "c1")
  assert_eq(pure_rel[1].doc_id, "c1_dup")

  // MMR with lambda=0.6 promotes c2_diverse & c3_diverse ahead of c1_dup
  let diverse = @hybrid.rerank_mmr(hits, vecs, lambda=0.6, limit=3)
  assert_eq(diverse[0].doc_id, "c1")
  assert_eq(diverse[1].doc_id, "c2_diverse")
  assert_eq(diverse[2].doc_id, "c3_diverse")

  let rel_div = @hybrid.average_pairwise_diversity(
    ["c1", "c1_dup", "c2_diverse"],
    vecs,
  )
  let mmr_div = @hybrid.average_pairwise_diversity(
    ["c1", "c2_diverse", "c3_diverse"],
    vecs,
  )
  assert_true(mmr_div > rel_div + 0.25)
}

///|
test "metadata filter DSL evaluates Eq, Ne, In, Prefix, Tag, Range, And, Or, Not" {
  let docs = [
    make_doc("d1", "MoonSearch Core", "body", ["moonbit", "wasm"], [
      ("lang", "en"),
      ("year", "2026"),
      ("score", "95.5"),
    ]),
    make_doc("d2", "中文检索指南", "body", ["中文", "RAG"], [
      ("lang", "zh"),
      ("year", "2026"),
      ("score", "88.0"),
    ]),
    make_doc("d3", "Legacy Notes", "body", ["legacy"], [
      ("lang", "en"),
      ("year", "2022"),
      ("score", "40.0"),
    ]),
  ]

  let f1 = @hybrid.Filter::And([
    Eq("year", "2026"),
    Range(key="score", min=Some(85.0), max=Some(100.0)),
    Not(ContainsTag("legacy")),
  ])
  assert_eq(@hybrid.filter_documents(docs, f1).length(), 2)

  let f2 = @hybrid.Filter::Or([ContainsTag("RAG"), Prefix("title", "Moon")])
  assert_eq(@hybrid.filter_documents(docs, f2).length(), 2)

  let f3 = @hybrid.Filter::And([In("lang", ["zh", "ja"]), Ne("id", "d3")])
  let matched3 = @hybrid.filter_documents(docs, f3)
  assert_eq(matched3.length(), 1)
  assert_eq(matched3[0].id, "d2")

  // Open-ended numeric range & negative number parsing
  let neg_doc = make_doc("dn", "Temp", "body", [], [("temp", "-12.5")])
  assert_true(
    @hybrid.Filter::Range(key="temp", min=Some(-20.0), max=Some(0.0)).matches(
      neg_doc,
    ),
  )
  assert_false(
    @hybrid.Filter::Range(key="temp", min=Some(0.0), max=None).matches(neg_doc),
  )
}

///|
test "compute_facets aggregates metadata keys and tags sorted by frequency" {
  let docs = [
    make_doc("d1", "A", "b", ["moonbit", "rag"], [
      ("lang", "en"),
      ("tier", "core"),
    ]),
    make_doc("d2", "B", "b", ["moonbit", "wasm"], [
      ("lang", "en"),
      ("tier", "guide"),
    ]),
    make_doc("d3", "C", "b", ["rag"], [("lang", "zh"), ("tier", "core")]),
  ]
  let facets = @hybrid.compute_facets(docs, ["lang", "tier", "tags"])
  match facets.get("lang") {
    Some(bs) => {
      assert_eq(bs.length(), 2)
      assert_eq(bs[0], { value: "en", count: 2, })
      assert_eq(bs[1], { value: "zh", count: 1, })
    }
    None => fail("missing lang facet")
  }
  match facets.get("tags") {
    Some(bs) => {
      assert_eq(bs.length(), 3)
      assert_eq(bs[0], { value: "moonbit", count: 2, })
      assert_eq(bs[1], { value: "rag", count: 2, })
      assert_eq(bs[2], { value: "wasm", count: 1, })
    }
    None => fail("missing tags facet")
  }
}

///|
test "highlighter highlights stemmed English surface forms and merges CJK spans cleanly" {
  let en = "Embedded Searching engines improve Indexing accuracy dramatically."
  let hl_en = @hybrid.highlight_snippet(en, ["search", "index"])
  assert_true(hl_en.contains("<mark>Searching</mark>"))
  assert_true(hl_en.contains("<mark>Indexing</mark>"))

  // CJK overlapping unigrams/bigrams must merge into one clean tag pair (no nested/broken tags)
  let zh = "纯 MoonBit 混合搜索引擎支持离线中文分词与向量召回。"
  let hl_zh = @hybrid.highlight_snippet(zh, ["混合搜索", "中文分词"])
  assert_true(hl_zh.contains("<mark>混合搜索</mark>"))
  assert_true(hl_zh.contains("<mark>中文分词</mark>"))
  assert_false(hl_zh.contains("<mark><mark>"))
  assert_false(hl_zh.contains("</mark></mark>"))
}

///|
test "highlighter extracts centered window with ellipsis and supports custom tags" {
  let long_text = "Introduction paragraph with generic background filler words repeated many times to exceed the snippet budget before reaching the crucial MoonSearch BM25F hybrid vector engine section near the middle, followed by additional concluding remarks that extend well past the maximum window size."
  let hl = @hybrid.highlight_snippet(
    long_text,
    ["MoonSearch", "BM25F"],
    config=@hybrid.HighlightConfig::new(
      max_chars=90,
      open_tag="**",
      close_tag="**",
      ellipsis="...",
    ),
  )
  assert_true(hl.contains("**MoonSearch**"))
  assert_true(hl.contains("**BM25F**"))
  assert_true(hl.has_prefix("..."))
  assert_true(hl.has_suffix("..."))

  // No-match fallback returns clean prefix snippet
  let fallback = @hybrid.highlight_snippet(
    long_text,
    ["nonexistent_xyz"],
    config=@hybrid.HighlightConfig::new(max_chars=50),
  )
  assert_true(fallback.has_suffix("..."))
  assert_false(fallback.contains("<mark>"))
}

///|
test "fusion handles single-channel and empty inputs cleanly" {
  assert_eq(@hybrid.fuse_hits([], []), [])
  let lex : Array[@inverted.SearchHit] = [
    { doc_id: "only_a", score: 4.0, matched_terms: ["a"], },
  ]
  let res_l = @hybrid.fuse_hits(lex, [])
  assert_eq(res_l.length(), 1)
  assert_eq(res_l[0].lexical_rank, 1)
  assert_eq(res_l[0].vector_rank, -1)

  let vec : Array[@vector.VectorHit] = [
    { id: "only_v", score: 0.9, distance: 0.1, },
  ]
  let res_v = @hybrid.fuse_hits(
    [],
    vec,
    strategy=Linear(lexical_weight=0.5, vector_weight=0.5),
  )
  assert_eq(res_v.length(), 1)
  assert_eq(res_v[0].lexical_rank, -1)
  assert_eq(res_v[0].vector_rank, 1)
}

///|
test "mmr handles empty hits, missing vectors, and lambda clamping" {
  assert_eq(@hybrid.rerank_mmr([], Map([])), [])
  let hits : Array[@hybrid.HybridHit] = [
    {
      doc_id: "x",
      score: 1.0,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 1,
      vector_rank: 1,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "y",
      score: 0.8,
      lexical_score: 0.0,
      vector_score: 0.0,
      lexical_rank: 2,
      vector_rank: 2,
      matched_terms: [],
      snippet: "",
    },
  ]
  let res = @hybrid.rerank_mmr(hits, Map([]), lambda=-0.5, limit=2)
  assert_eq(res.length(), 2)
  assert_eq(@hybrid.average_pairwise_diversity(["x"], Map([])), 0.0)
}

///|
test "filter edge cases: All, empty And/Or, missing key, non-numeric Range" {
  let doc = make_doc("d", "Title", "Body", [], [("year", "not_a_number")])
  assert_true(@hybrid.Filter::All.matches(doc))
  assert_true(@hybrid.Filter::And([]).matches(doc))
  assert_false(@hybrid.Filter::Or([]).matches(doc))
  assert_false(@hybrid.Filter::Eq("missing", "x").matches(doc))
  assert_true(@hybrid.Filter::Ne("missing", "x").matches(doc))
  assert_false(
    @hybrid.Filter::Range(key="year", min=Some(2000.0), max=None).matches(doc),
  )
}

///|
test "highlighter handles empty text and short no-match text without ellipsis" {
  assert_eq(@hybrid.highlight_snippet("", ["moonbit"]), "")
  assert_eq(@hybrid.highlight_snippet("Short text", ["missing"]), "Short text")
}
