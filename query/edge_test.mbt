///|
test "query edge: triple negation reduces identically to single negation" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("a", "Alpha", "alpha term"))
  idx.upsert(@inverted.Document::new("b", "Beta", "beta term"))
  let n1 = @query.execute_query(idx, "NOT alpha").unwrap()
  let n3 = @query.execute_query(idx, "NOT NOT NOT alpha").unwrap()
  assert_eq(n1.length(), 1)
  assert_eq(n3.length(), 1)
  assert_eq(n1[0].doc_id, n3[0].doc_id)
}

///|
test "query edge: range queries work on built-in id and title fields and quoted bounds" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("doc_01", "Alpha Guide", "body"))
  idx.upsert(@inverted.Document::new("doc_02", "Beta Guide", "body"))
  idx.upsert(@inverted.Document::new("doc_03", "Gamma Guide", "body"))

  let id_hits = @query.execute_query(idx, "id:[doc_01 TO doc_02]").unwrap()
  assert_eq(id_hits.length(), 2)

  let title_hits = @query.execute_query(
    idx,
    "title:[\"Alpha Guide\" TO \"Beta Guide\"]",
  ).unwrap()
  assert_eq(title_hits.length(), 2)
}

///|
test "query edge: boosted field group scales scores cleanly" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("d1", "MoonBit Wasm", "body"))
  let base = @query.execute_query(idx, "title:(moonbit OR wasm)").unwrap()[0].score
  let boosted = @query.execute_query(idx, "title:(moonbit OR wasm)^2.5").unwrap()[0].score
  assert_true((boosted - base * 2.5).abs() < 1.0e-9)
}

///|
test "query edge: fuzzy edit distance clamps values > 3 and default tilde uses ParseOptions" {
  match @query.parse_query("moonbit~9") {
    Ok(Fuzzy(max_edits=3, ..)) => ()
    _ => fail("expected max_edits clamped to 3")
  }
  let opts = @query.ParseOptions::new(default_fuzzy_edits=2)
  match @query.parse_query("moonbit~", options=opts) {
    Ok(Fuzzy(max_edits=2, ..)) => ()
    _ => fail("expected default_fuzzy_edits=2")
  }
}

///|
test "query edge: phrase tilde without explicit number defaults slop to 1" {
  match @query.parse_query("\"hybrid search\"~") {
    Ok(Phrase(slop=1, ..)) => ()
    _ => fail("expected default phrase slop=1")
  }
}

///|
test "query edge: MatchAll wildcard combined with exclusion filters corpus" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("a", "Keep", "fresh"))
  idx.upsert(@inverted.Document::new("b", "Drop", "legacy"))
  let hits = @query.execute_query(idx, "* AND -legacy").unwrap()
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].doc_id, "a")
}

///|
test "query edge: full-width CJK ideographic space acts as query delimiter" {
  match @query.lex_query("中文\u{3000}AND\u{3000}检索") {
    Ok(toks) => {
      assert_eq(toks[0].kind, Word("中文"))
      assert_eq(toks[1].kind, And)
      assert_eq(toks[2].kind, Word("检索"))
    }
    Err(_) => fail("expected full-width space to act as whitespace")
  }
}

///|
test "query edge: escaped quotes and backslashes inside phrases round-trip through to_dsl" {
  let ast = @query.parse_query("\"say \\\"hi\\\" \\\\ ok\"").unwrap()
  let dsl = ast.to_dsl()
  let ast2 = @query.parse_query(dsl).unwrap()
  assert_eq(ast, ast2)
}
