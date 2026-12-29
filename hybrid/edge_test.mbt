///|
test "hybrid edge: Filter All, Ne, In, empty Or, and open-ended numeric Range" {
  let m : Map[String, String] = Map([])
  m.set("lang", "en")
  m.set("score", "88.5")
  m.set("note", "non_numeric")
  let doc = @inverted.Document::new("d1", "T", "B", metadata=m)

  assert_true(@hybrid.Filter::All.matches(doc))
  assert_true(@hybrid.Filter::Ne("lang", "zh").matches(doc))
  assert_true(@hybrid.Filter::Ne("missing_key", "x").matches(doc))
  assert_true(@hybrid.Filter::In("lang", ["zh", "en"]).matches(doc))
  assert_false(@hybrid.Filter::Or([]).matches(doc))
  assert_true(
    @hybrid.Filter::Range(key="score", min=Some(80.0), max=None).matches(doc),
  )
  assert_true(
    @hybrid.Filter::Range(key="score", min=None, max=Some(90.0)).matches(doc),
  )
  assert_false(
    @hybrid.Filter::Range(key="note", min=Some(0.0), max=Some(100.0)).matches(
      doc,
    ),
  )
}

///|
test "hybrid edge: Linear and ZScore fusion stay finite on constant-score and single-hit pools" {
  let lex : Array[@inverted.SearchHit] = [
    { doc_id: "a", score: 2.0, matched_terms: ["x"], },
    { doc_id: "b", score: 2.0, matched_terms: ["x"], },
  ]
  let vec : Array[@vector.VectorHit] = [{ id: "a", score: 0.8, distance: 0.2, }]
  let lin = @hybrid.fuse_hits(
    lex,
    vec,
    strategy=Linear(lexical_weight=0.5, vector_weight=0.5),
  )
  let zs = @hybrid.fuse_hits(
    lex,
    vec,
    strategy=ZScore(lexical_weight=0.5, vector_weight=0.5),
  )
  assert_eq(lin.length(), 2)
  assert_eq(zs.length(), 2)
  assert_eq(lin[0].doc_id, "a")
  assert_eq(zs[0].doc_id, "a")
}

///|
test "hybrid edge: highlight_snippet supports custom HTML tags, empty body, and no-match fallback" {
  let cfg = @hybrid.HighlightConfig::new(
    max_chars=50,
    open_tag="<b>",
    close_tag="</b>",
    ellipsis="..",
  )
  assert_eq(@hybrid.highlight_snippet("", ["moonbit"], config=cfg), "")
  let no_match = @hybrid.highlight_snippet(
    "A plain sentence without query keywords.",
    ["zzz"],
    config=cfg,
  )
  assert_false(no_match.contains("<b>"))
  let matched = @hybrid.highlight_snippet(
    "MoonBit compiles to compact WebAssembly.",
    ["moonbit"],
    config=cfg,
  )
  assert_true(matched.contains("<b>MoonBit</b>"))
}

///|
test "hybrid edge: build_rag_context with group_by_parent=false preserves raw retrieval order" {
  let docs : Map[String, @inverted.Document] = Map([])
  let m1 : Map[String, String] = Map([])
  m1.set("parent_doc", "doc")
  m1.set("chunk_index", "2")
  docs.set(
    "doc#2",
    @inverted.Document::new("doc#2", "C2", "Second chunk.", metadata=m1),
  )
  let m0 : Map[String, String] = Map([])
  m0.set("parent_doc", "doc")
  m0.set("chunk_index", "0")
  docs.set(
    "doc#0",
    @inverted.Document::new("doc#0", "C0", "Zero chunk.", metadata=m0),
  )

  let hits : Array[@hybrid.HybridHit] = [
    {
      doc_id: "doc#2",
      score: 0.9,
      lexical_score: 0.9,
      vector_score: 0.0,
      lexical_rank: 1,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "doc#0",
      score: 0.5,
      lexical_score: 0.5,
      vector_score: 0.0,
      lexical_rank: 2,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    },
  ]
  let ctx = @hybrid.build_rag_context(
    hits,
    docs,
    config=@hybrid.RagContextConfig::new(group_by_parent=false),
  )
  assert_eq(ctx.citations[0].doc_id, "doc#2")
  assert_eq(ctx.citations[1].doc_id, "doc#0")
}

///|
test "hybrid edge: average_pairwise_diversity handles 0, 1, identical, and orthogonal vectors" {
  let vecs : Map[String, Array[Double]] = Map([])
  vecs.set("a", [1.0, 0.0])
  vecs.set("a_dup", [1.0, 0.0])
  vecs.set("b", [0.0, 1.0])
  assert_eq(@hybrid.average_pairwise_diversity([], vecs), 0.0)
  assert_eq(@hybrid.average_pairwise_diversity(["a"], vecs), 0.0)
  assert_true(
    @hybrid.average_pairwise_diversity(["a", "a_dup"], vecs).abs() < 1.0e-12,
  )
  assert_true(
    (@hybrid.average_pairwise_diversity(["a", "b"], vecs) - 1.0).abs() < 1.0e-12,
  )
}

///|
test "hybrid edge: fuse_ranked_lists handles non-positive k fallback cleanly" {
  let fused = @hybrid.fuse_ranked_lists([(["x", "y"], 1.0)], k=-5.0, limit=2)
  assert_eq(fused.length(), 2)
  assert_eq(fused[0].doc_id, "x")
  assert_true(fused[0].score > fused[1].score)
}

///|
test "hybrid edge: compute_facets deduplicates duplicate tags within a single document" {
  let docs = [
    @inverted.Document::new("d1", "T", "B", tags=["rag", "rag", "rag"]),
    @inverted.Document::new("d2", "T", "B", tags=["rag"]),
  ]
  let facets = @hybrid.compute_facets(docs, ["tags"])
  let buckets = facets.get("tags").unwrap()
  assert_eq(buckets.length(), 1)
  assert_eq(buckets[0].count, 2)
}
