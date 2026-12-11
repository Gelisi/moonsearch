///|
fn build_law_index() -> @inverted.InvertedIndex {
  let idx = @inverted.InvertedIndex::new()
  let docs : Array[(String, String, String, String)] = [
    ("d1", "alpha", "alpha beta", "2023"),
    ("d2", "beta", "beta gamma", "2024"),
    ("d3", "gamma", "alpha gamma", "2025"),
    ("d4", "delta", "delta epsilon", "2026"),
    ("d5", "alpha gamma", "alpha beta gamma", "2026"),
  ]
  for d in docs {
    let m : Map[String, String] = Map([])
    m.set("year", d.3)
    idx.upsert(@inverted.Document::new(d.0, d.1, d.2, metadata=m))
  }
  idx
}

///|
fn sorted_ids(hits : Array[@inverted.SearchHit]) -> Array[String] {
  let ids : Array[String] = []
  for h in hits {
    ids.push(h.doc_id)
  }
  ids.sort_by(fn(a, b) { a.compare(b) })
  ids
}

///|
test "invariant: Query DSL obeys De Morgan's Law and double negation" {
  let idx = build_law_index()
  let lhs = sorted_ids(
    @query.execute_query(idx, "NOT (alpha OR beta)").unwrap(),
  )
  let rhs = sorted_ids(
    @query.execute_query(idx, "(NOT alpha) AND (NOT beta)").unwrap(),
  )
  assert_eq(lhs, rhs)
  assert_eq(lhs, ["d4"])

  let dn = sorted_ids(@query.execute_query(idx, "NOT (NOT alpha)").unwrap())
  let plain = sorted_ids(@query.execute_query(idx, "alpha").unwrap())
  assert_eq(dn, plain)
}

///|
test "invariant: Query DSL obeys Boolean distributivity a AND (b OR c) == (a AND b) OR (a AND c)" {
  let idx = build_law_index()
  let lhs = sorted_ids(
    @query.execute_query(idx, "alpha AND (beta OR gamma)").unwrap(),
  )
  let rhs = sorted_ids(
    @query.execute_query(idx, "(alpha AND beta) OR (alpha AND gamma)").unwrap(),
  )
  assert_eq(lhs, rhs)
  assert_eq(lhs, ["d1", "d3", "d5"])
}

///|
test "invariant: range complementarity (<2025 union >=2025 covers all numeric docs disjointly)" {
  let idx = build_law_index()
  let lt = sorted_ids(@query.execute_query(idx, "year:<2025").unwrap())
  let gte = sorted_ids(@query.execute_query(idx, "year:>=2025").unwrap())
  assert_eq(lt, ["d1", "d2"])
  assert_eq(gte, ["d3", "d4", "d5"])
  // Disjointness
  for id in lt {
    assert_false(gte.contains(id))
  }
  assert_eq(lt.length() + gte.length(), 5)
}

///|
test "invariant: DefaultOperator::And results are always a subset of DefaultOperator::Or" {
  let idx = build_law_index()
  let and_ids = sorted_ids(
    @query.execute_query(
      idx,
      "alpha gamma",
      options=@query.ParseOptions::new(default_op=And),
    ).unwrap(),
  )
  let or_ids = sorted_ids(
    @query.execute_query(
      idx,
      "alpha gamma",
      options=@query.ParseOptions::new(default_op=Or),
    ).unwrap(),
  )
  for id in and_ids {
    assert_true(or_ids.contains(id))
  }
  assert_true(and_ids.length() < or_ids.length())
}

///|
test "invariant: complex nested QueryNode AST round-trips identically via to_dsl()" {
  let queries = [
    "title:moonbit^2.5 AND NOT legacy", "(body:\"exact phrase\"~2 OR tok*^1.5) AND year:[2024 TO 2026}",
    "score:{0.25 TO *] AND fuzzy~2", "NOT (a OR b) AND c",
  ]
  for q in queries {
    let ast1 = @query.parse_query(q).unwrap()
    let dsl = ast1.to_dsl()
    let ast2 = @query.parse_query(dsl).unwrap()
    assert_eq(ast1, ast2)
  }
}

///|
test "invariant: parse_query_lenient is total on adversarial malformed inputs" {
  let adversarial = [
    "", "   ", "((((((((", "))))))))", "\"\"\"unclosed quote AND OR NOT", "field:[2024 2026",
    "a & b | c ^ ~ :", "中文（未闭合引号 \"测试", ">= <= [TO]",
  ]
  let idx = build_law_index()
  for bad in adversarial {
    let node = @query.parse_query_lenient(bad)
    let _ = @query.execute_node(idx, node)
  }
}
