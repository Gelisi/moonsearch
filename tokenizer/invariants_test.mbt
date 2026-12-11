///|
test "invariant: tokenizer case-folding idempotency across mixed EN/ZH inputs" {
  let tok = @tokenizer.Tokenizer::new()
  let samples = [
    "MoonBit WebAssembly Hybrid Search", "BM25F AND HNSW 混合检索", "SQLite_FTS5 vs MoonSearch v0.3",
    "THE Quick BROWN Foxes Jumping Quickly",
  ]
  for s in samples {
    assert_eq(tok.terms(s), tok.terms(s.to_lower()))
  }
}

///|
test "invariant: token character offsets stay within source codepoint bounds and order" {
  let tok = @tokenizer.Tokenizer::new()
  let samples = [
    "Hello, MoonBit! 中文分词🚀测试 123.", "   leading   and   trailing   spaces   ",
    "混合检索：BM25F+向量(HNSW)!",
  ]
  for s in samples {
    let n = s.to_array().length()
    let toks = tok.tokenize(s)
    let mut prev_pos = -1
    for t in toks {
      assert_true(t.start_offset >= 0)
      assert_true(t.start_offset < t.end_offset)
      assert_true(t.end_offset <= n)
      assert_true(t.position >= prev_pos)
      prev_pos = t.position
    }
  }
}

///|
test "invariant: exact tokenizer preserves stopwords and avoids English stemming" {
  let exact = @tokenizer.Tokenizer::new(
    config=@tokenizer.TokenizerConfig::exact(),
  )
  let terms = exact.terms("The running engines are searching")
  assert_true(terms.contains("the"))
  assert_true(terms.contains("running"))
  assert_true(terms.contains("engines"))
  assert_true(terms.contains("searching"))
}

///|
test "invariant: custom stopwords are stripped while preserving other domain terms" {
  let base = @tokenizer.TokenizerConfig::default()
  let cfg : @tokenizer.TokenizerConfig = {
    ..base,
    custom_stopwords: ["internal", "draft"],
  }
  let tok = @tokenizer.Tokenizer::new(config=cfg)
  let terms = tok.terms("internal draft MoonSearch architecture")
  assert_false(terms.contains("internal"))
  assert_false(terms.contains("draft"))
  assert_true(terms.contains("moonsearch"))
}

///|
test "invariant: CJK unigram-only vs bigram-only token counts match sequence length formulas" {
  let base = @tokenizer.TokenizerConfig::default()
  let uni_tok = @tokenizer.Tokenizer::new(config={
    ..base,
    cjk_unigrams: true,
    cjk_bigrams: false,
    remove_stopwords: false,
  })
  let bi_tok = @tokenizer.Tokenizer::new(config={
    ..base,
    cjk_unigrams: false,
    cjk_bigrams: true,
    remove_stopwords: false,
  })
  let text = "搜索引擎核心算法" // 8 CJK chars -> 8 unigrams, 7 bigrams
  assert_eq(uni_tok.terms(text).length(), 8)
  assert_eq(bi_tok.terms(text).length(), 7)
}

///|
test "invariant: Porter stemmer handles empty, short, and repeated stemming safely" {
  assert_eq(@tokenizer.stem_english(""), "")
  assert_eq(@tokenizer.stem_english("a"), "a")
  assert_eq(@tokenizer.stem_english("is"), "is")
  let words = [
    "searching", "searched", "engines", "quantization", "retrievals", "running",
  ]
  for w in words {
    let s1 = @tokenizer.stem_english(w)
    assert_true(s1.length() > 0)
    assert_true(s1.length() <= w.length())
  }
}

///|
test "invariant: SynonymMap group symmetry and directional asymmetry" {
  let sm = @tokenizer.SynonymMap::new()
  sm.add_group(["alpha", "beta", "gamma"])
  for a in ["alpha", "beta", "gamma"] {
    let exp = sm.expand_term(a)
    assert_eq(exp.length(), 2)
    assert_false(exp.contains(a))
  }
  sm.add_rule("oneway_src", ["oneway_dst"])
  assert_eq(sm.expand_term("oneway_src"), ["oneway_dst"])
  assert_eq(sm.expand_term("oneway_dst"), [])
}

///|
test "invariant: tokenizer min_token_len filters short ASCII tokens" {
  let base = @tokenizer.TokenizerConfig::default()
  let tok = @tokenizer.Tokenizer::new(config={
    ..base,
    min_token_len: 4,
    remove_stopwords: false,
  })
  let terms = tok.terms("a bb ccc moonbit search")
  assert_false(terms.contains("a"))
  assert_false(terms.contains("bb"))
  assert_false(terms.contains("ccc"))
  assert_true(terms.contains("moonbit"))
}
