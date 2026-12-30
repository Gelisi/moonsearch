///|
test "invariant: RRF fusion score is symmetric when swapping channels and weights" {
  let lex : Array[@inverted.SearchHit] = [
    { doc_id: "d1", score: 5.0, matched_terms: ["a"], },
    { doc_id: "d2", score: 3.0, matched_terms: ["b"], },
  ]
  let vec : Array[@vector.VectorHit] = [
    { id: "d2", score: 0.9, distance: 0.1, },
    { id: "d1", score: 0.5, distance: 0.5, },
  ]
  let f1 = @hybrid.fuse_hits(
    lex,
    vec,
    strategy=Rrf(k=60.0, lexical_weight=2.0, vector_weight=1.0),
  )
  let lex2 : Array[@inverted.SearchHit] = [
    { doc_id: "d2", score: 5.0, matched_terms: [], },
    { doc_id: "d1", score: 3.0, matched_terms: [], },
  ]
  let vec2 : Array[@vector.VectorHit] = [
    { id: "d1", score: 0.9, distance: 0.1, },
    { id: "d2", score: 0.5, distance: 0.5, },
  ]
  let f2 = @hybrid.fuse_hits(
    lex2,
    vec2,
    strategy=Rrf(k=60.0, lexical_weight=1.0, vector_weight=2.0),
  )
  assert_eq(f1[0].doc_id, f2[0].doc_id)
  assert_true((f1[0].score - f2[0].score).abs() < 1.0e-12)
}

///|
test "invariant: Filter Boolean laws (double negation, contradiction, tautology)" {
  let m : Map[String, String] = Map([])
  m.set("lang", "zh")
  m.set("year", "2026")
  let doc = @inverted.Document::new(
    "d1",
    "T",
    "B",
    tags=["rag", "wasm"],
    metadata=m,
  )
  let filters : Array[@hybrid.Filter] = [
    Eq("lang", "zh"),
    ContainsTag("rag"),
    Range(key="year", min=Some(2025.0), max=Some(2026.0)),
    Prefix("lang", "z"),
  ]
  for f in filters {
    assert_eq(@hybrid.Filter::Not(Not(f)).matches(doc), f.matches(doc))
    assert_false(@hybrid.Filter::And([f, Not(f)]).matches(doc))
    assert_true(@hybrid.Filter::Or([f, Not(f)]).matches(doc))
  }
}

///|
test "invariant: compute_facets single-valued key counts sum to total live doc count" {
  let docs : Array[@inverted.Document] = []
  let langs = ["en", "zh", "en", "ja", "zh", "en"]
  for i = 0; i < langs.length(); i = i + 1 {
    let m : Map[String, String] = Map([])
    m.set("lang", langs[i])
    docs.push(@inverted.Document::new("d\{i}", "T", "B", metadata=m))
  }
  let facets = @hybrid.compute_facets(docs, ["lang"])
  let buckets = facets.get("lang").unwrap_or([])
  let mut sum = 0
  for b in buckets {
    sum += b.count
  }
  assert_eq(sum, docs.length())
}

///|
test "invariant: highlight_snippet emits balanced non-nested <mark> tags across EN and CJK overlaps" {
  let samples : Array[(String, Array[String])] = [
    (
      "MoonSearch pure MoonBit hybrid search engine for WebAssembly.",
      ["moonbit", "search", "hybrid"],
    ),
    (
      "纯零依赖中英双语混合搜索引擎支持离线中文分词与高亮摘要。",
      ["中文", "分词", "文分", "混合", "搜索", "合搜"],
    ),
  ]
  for pair in samples {
    let snip = @hybrid.highlight_snippet(pair.0, pair.1)
    let mut open_cnt = 0
    let mut close_cnt = 0
    let mut depth = 0
    let chars = snip.to_array()
    for i = 0; i < chars.length(); i = i + 1 {
      if i + 6 <= chars.length() {
        let mut is_open = true
        let target = "<mark>".to_array()
        for j = 0; j < 6; j = j + 1 {
          if chars[i + j] != target[j] {
            is_open = false
            break
          }
        }
        if is_open {
          open_cnt += 1
          depth += 1
          assert_true(depth == 1) // never nested!
        }
      }
      if i + 7 <= chars.length() {
        let mut is_close = true
        let target = "</mark>".to_array()
        for j = 0; j < 7; j = j + 1 {
          if chars[i + j] != target[j] {
            is_close = false
            break
          }
        }
        if is_close {
          close_cnt += 1
          depth -= 1
          assert_true(depth == 0)
        }
      }
    }
    assert_eq(open_cnt, close_cnt)
    assert_true(open_cnt >= 1)
  }
}

///|
test "invariant: perfect ranking scores 1.0 on NDCG@K, MRR@K, Precision@K, Recall@K, and AP" {
  let hits : Array[@hybrid.HybridHit] = [
    {
      doc_id: "r1",
      score: 3.0,
      lexical_score: 3.0,
      vector_score: 0.0,
      lexical_rank: 1,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "r2",
      score: 2.0,
      lexical_score: 2.0,
      vector_score: 0.0,
      lexical_rank: 2,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "r3",
      score: 1.0,
      lexical_score: 1.0,
      vector_score: 0.0,
      lexical_rank: 3,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    },
  ]
  let rel : Map[String, Double] = Map([])
  rel.set("r1", 3.0)
  rel.set("r2", 2.0)
  rel.set("r3", 1.0)
  assert_true((@hybrid.ndcg_at_k(hits, rel, k=3) - 1.0).abs() < 1.0e-12)
  assert_true((@hybrid.mrr_at_k(hits, rel, k=3) - 1.0).abs() < 1.0e-12)
  assert_true((@hybrid.precision_at_k(hits, rel, k=3) - 1.0).abs() < 1.0e-12)
  assert_true((@hybrid.recall_at_k(hits, rel, k=3) - 1.0).abs() < 1.0e-12)
  assert_true((@hybrid.average_precision(hits, rel) - 1.0).abs() < 1.0e-12)
}

///|
test "invariant: MMR with lambda=1.0 strictly preserves relevance ranking" {
  let hits : Array[@hybrid.HybridHit] = [
    {
      doc_id: "a",
      score: 0.9,
      lexical_score: 0.9,
      vector_score: 0.0,
      lexical_rank: 1,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "b",
      score: 0.85,
      lexical_score: 0.85,
      vector_score: 0.0,
      lexical_rank: 2,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    },
    {
      doc_id: "c",
      score: 0.7,
      lexical_score: 0.7,
      vector_score: 0.0,
      lexical_rank: 3,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    },
  ]
  let vecs : Map[String, Array[Double]] = Map([])
  vecs.set("a", [1.0, 0.0])
  vecs.set("b", [0.99, 0.01]) // near-duplicate of a
  vecs.set("c", [0.0, 1.0]) // orthogonal
  let pure_rel = @hybrid.rerank_mmr(hits, vecs, lambda=1.0, limit=3)
  assert_eq(pure_rel[0].doc_id, "a")
  assert_eq(pure_rel[1].doc_id, "b")
  assert_eq(pure_rel[2].doc_id, "c")

  let diverse = @hybrid.rerank_mmr(hits, vecs, lambda=0.5, limit=2)
  assert_eq(diverse[0].doc_id, "a")
  assert_eq(diverse[1].doc_id, "c")
}

///|
test "invariant: build_rag_context never exceeds max_chars across tight and spacious budgets" {
  let docs : Map[String, @inverted.Document] = Map([])
  for i = 0; i < 6; i = i + 1 {
    docs.set(
      "doc_\{i}",
      @inverted.Document::new(
        "doc_\{i}",
        "Heading \{i}",
        "This is chunk body number \{i} explaining MoonSearch 中文混合检索与上下文构建.",
      ),
    )
  }
  let hits : Array[@hybrid.HybridHit] = []
  for i = 0; i < 6; i = i + 1 {
    hits.push({
      doc_id: "doc_\{i}",
      score: (6 - i).to_double(),
      lexical_score: (6 - i).to_double(),
      vector_score: 0.0,
      lexical_rank: i + 1,
      vector_rank: -1,
      matched_terms: [],
      snippet: "",
    })
  }
  for budget in [40, 120, 300, 1000] {
    let ctx = @hybrid.build_rag_context(
      hits,
      docs,
      config=@hybrid.RagContextConfig::new(max_chars=budget, max_chunks=6),
    )
    assert_true(ctx.total_chars <= budget)
    assert_true(ctx.citations.length() >= 1)
  }
}

///|
test "MMR keeps the maximum similarity to all previous choices, including across missing vectors" {
  let hits = [
    make_hit("seed", 1.0),
    make_hit("twin", 0.98),
    make_hit("east", 0.93),
    make_hit("unknown", 0.90),
    make_hit("north", 0.75),
  ]
  let vecs = Map([
    ("seed", [1.0, 0.0, 0.0]),
    ("twin", [1.0, 0.0, 0.0]),
    ("east", [0.0, 1.0, 0.0]),
    ("north", [0.0, 0.0, 1.0]),
  ])
  let ranked = @hybrid.rerank_mmr(hits, vecs, lambda=0.5, limit=5)
  assert_eq(ranked.map(h => h.doc_id), [
    "seed", "east", "unknown", "north", "twin",
  ])
}
