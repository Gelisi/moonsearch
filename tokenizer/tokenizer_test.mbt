///|
test "english tokenization with stemming and stopwords" {
  let tok = @tokenizer.Tokenizer::new()
  let terms = tok.terms(
    "The engines are running faster and indexing documents!",
  )
  assert_true(terms.contains("engin"))
  assert_true(terms.contains("run"))
  assert_true(terms.contains("faster"))
  assert_true(terms.contains("index"))
  assert_true(terms.contains("document"))
  assert_false(terms.contains("the"))
  assert_false(terms.contains("are"))
  assert_false(terms.contains("and"))
}

///|
test "cjk unigram and bigram tokenization" {
  let tok = @tokenizer.Tokenizer::new()
  let terms = tok.terms("混合搜索引擎")
  assert_true(terms.contains("混"))
  assert_true(terms.contains("合"))
  assert_true(terms.contains("混合"))
  assert_true(terms.contains("合搜"))
  assert_true(terms.contains("搜索"))
  assert_true(terms.contains("索引"))
  assert_true(terms.contains("引擎"))
}

///|
test "mixed bilingual english and chinese offsets" {
  let tok = @tokenizer.Tokenizer::new(
    config=@tokenizer.TokenizerConfig::exact(),
  )
  let tokens = tok.tokenize("MoonBit 引擎 v1")
  assert_eq(tokens[0].text, "moonbit")
  assert_eq(tokens[0].start_offset, 0)
  assert_eq(tokens[0].end_offset, 7)
  assert_false(tokens[0].is_cjk)
  // CJK run starts at char offset 8
  assert_eq(tokens[1].text, "引")
  assert_eq(tokens[1].start_offset, 8)
  assert_eq(tokens[1].end_offset, 9)
  assert_true(tokens[1].is_cjk)
  assert_eq(tokens[2].text, "引擎")
  assert_eq(tokens[2].start_offset, 8)
  assert_eq(tokens[2].end_offset, 10)
}

///|
test "chinese stopword filtering" {
  let tok = @tokenizer.Tokenizer::new()
  let terms = tok.terms("我们的搜索和索引")
  assert_false(terms.contains("我们"))
  assert_false(terms.contains("的"))
  assert_false(terms.contains("和"))
  assert_true(terms.contains("搜索"))
  assert_true(terms.contains("索引"))
}

///|
test "porter stemmer rules" {
  assert_eq(@tokenizer.stem_english("caresses"), "caress")
  assert_eq(@tokenizer.stem_english("ponies"), "poni")
  assert_eq(@tokenizer.stem_english("running"), "run")
  assert_eq(@tokenizer.stem_english("connected"), "connect")
  assert_eq(@tokenizer.stem_english("happiness"), "happi")
  assert_eq(@tokenizer.stem_english("automation"), "automat")
  assert_eq(@tokenizer.stem_english("automated"), "automat")
  assert_eq(@tokenizer.stem_english("automating"), "automat")
}

///|
test "empty and punctuation-only input returns no tokens" {
  let tok = @tokenizer.Tokenizer::new()
  assert_eq(tok.tokenize("").length(), 0)
  assert_eq(tok.tokenize("   !!! --- ...  ").length(), 0)
}

///|
test "custom stopwords are respected" {
  let cfg : @tokenizer.TokenizerConfig = {
    ..@tokenizer.TokenizerConfig::default(),
    custom_stopwords: ["secret", "保密"],
  }
  let tok = @tokenizer.Tokenizer::new(config=cfg)
  let terms = tok.terms("secret engine 保密检索")
  assert_false(terms.contains("secret"))
  assert_false(terms.contains("保密"))
  assert_true(terms.contains("engin"))
  assert_true(terms.contains("检索"))
}

///|
test "term frequency counting" {
  let tok = @tokenizer.Tokenizer::new()
  let tf = tok.term_frequencies("search Search searching engine")
  assert_eq(tf.get("search"), Some(3))
  assert_eq(tf.get("engin"), Some(1))
}
