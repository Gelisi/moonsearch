///|
test "tokenizer terms matches tokenize projection for EN/ZH dict and exact configs" {
  let configs : Array[@tokenizer.TokenizerConfig] = [
    @tokenizer.TokenizerConfig::default(),
    @tokenizer.TokenizerConfig::exact(),
    @tokenizer.TokenizerConfig::bilingual_dict(),
    @tokenizer.TokenizerConfig::bilingual_dict(keep_unigrams=true),
  ]
  let texts = [
    "MoonBit 引擎 running fastest!", "混合搜索引擎与索引 v2", "我们的搜索和索引 WebAssembly WASM",
    "  punctuation --- only !!! ", "", "CjkDict 双向最大匹配：混合检索 RAG",
  ]
  for cfg in configs {
    let tok = @tokenizer.Tokenizer::new(config=cfg)
    for s in texts {
      let tokens = tok.tokenize(s)
      let terms = tok.terms(s)
      assert_eq(terms.length(), tokens.length())
      for i = 0; i < tokens.length(); i = i + 1 {
        assert_eq(terms[i], tokens[i].text)
      }
    }
  }
}
