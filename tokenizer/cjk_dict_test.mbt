///|
test "cjk_dict segments Chinese technical compounds without bigram boundary noise" {
  let dict = @tokenizer.CjkDict::default_tech()
  assert_true(dict.len() > 80)
  assert_true(dict.max_word_len() >= 6)

  let segs = dict.segment_bidirectional(
    "搜索引擎支持倒排索引与检索增强生成",
  )
  let words : Array[String] = []
  for s in segs {
    words.push(s.0)
  }
  assert_eq(words, [
    "搜索引擎", "支持", "倒排索引", "与", "检索增强生成",
  ])
}

///|
test "cjk_dict bidirectional disambiguates FMM vs BMM via token count, single-char count, and frequency" {
  let d = @tokenizer.CjkDict::new()
  // Classic Chinese segmentation ambiguity: "研究生命"
  // FMM with {"研究生": 10, "研究": 10, "生命": 10}: FMM -> ["研究生", "命"] (1 single-char), BMM -> ["研究", "生命"] (0 single-chars)!
  d.add_word("研究生", freq=10)
  d.add_word("研究", freq=10)
  d.add_word("生命", freq=10)

  let fmm = d.segment_forward("研究生命")
  let bmm = d.segment_backward("研究生命")
  let bidir = d.segment_bidirectional("研究生命")
  assert_eq(fmm[0].0, "研究生")
  assert_eq(bmm[0].0, "研究")
  assert_eq(bmm[1].0, "生命")
  // Bidirectional picks BMM because it has 0 single-char tokens vs FMM's 1
  assert_eq(bidir.length(), 2)
  assert_eq(bidir[0].0, "研究")
  assert_eq(bidir[1].0, "生命")

  // Frequency disambiguation when token count and single-char count tie
  let d2 = @tokenizer.CjkDict::new()
  d2.add_word("AB", freq=50)
  d2.add_word("CD", freq=50)
  d2.add_word("ABC", freq=1)
  d2.add_word("BCD", freq=1)
  // For "ABCD": FMM -> ["ABC", "D"] (1 single), BMM -> ["A", "BCD"] (1 single),
  // wait: let's test an equal-count 2+2 vs 2+2 or 3+2 vs 2+3 frequency tie!
  let d3 = @tokenizer.CjkDict::new()
  d3.add_word("混合检", freq=5)
  d3.add_word("索引", freq=5)
  d3.add_word("混合", freq=30)
  d3.add_word("检索引", freq=30)
  // "混合检索引": FMM -> ["混合检", "索引"] (freq=10), BMM -> ["混合", "检索引"] (freq=60)
  let r3 = d3.segment_bidirectional("混合检索引")
  assert_eq(r3[0].0, "混合")
  assert_eq(r3[1].0, "检索引")
}

///|
test "tokenizer with bilingual_dict emits exact word offsets and removes Chinese stopwords" {
  let tok = @tokenizer.Tokenizer::new(
    config=@tokenizer.TokenizerConfig::bilingual_dict(),
  )
  let text = "MoonBit的搜索引擎支持离线向量检索"
  let toks = tok.tokenize(text)
  let terms : Array[String] = []
  let n = text.to_array().length()
  for t in toks {
    terms.push(t.text)
    assert_true(t.start_offset >= 0 && t.start_offset < t.end_offset)
    assert_true(t.end_offset <= n)
  }
  assert_true(terms.contains("moonbit"))
  assert_true(terms.contains("搜索引擎"))
  assert_true(terms.contains("离线"))
  assert_true(terms.contains("向量检索"))
  // Stopword "的" removed, and cross-boundary bigram noise like "索引支" / "擎支" absent
  assert_false(terms.contains("的"))
  assert_false(terms.contains("擎支"))
}

///|
test "tokenizer bilingual_dict with keep_unigrams=true emits multi-granularity terms at aligned positions" {
  let tok = @tokenizer.Tokenizer::new(
    config=@tokenizer.TokenizerConfig::bilingual_dict(keep_unigrams=true),
  )
  let toks = tok.tokenize("混合检索")
  let terms : Array[String] = []
  for t in toks {
    terms.push(t.text)
  }
  assert_true(terms.contains("混合检索"))
  assert_true(terms.contains("混"))
  assert_true(terms.contains("检"))
  // Word and its unigrams share logical position 0
  assert_eq(toks[0].position, 0)
  assert_eq(toks[1].position, 0)
}

///|
test "cjk_dict handles empty input, custom words, and single characters safely" {
  let d = @tokenizer.CjkDict::new()
  d.add_word("   ")
  assert_eq(d.len(), 0)
  assert_eq(d.segment_bidirectional(""), [])
  assert_eq(d.segment_bidirectional("中").length(), 1)
  d.add_word("月兔语言", freq=5)
  assert_true(d.contains("月兔语言"))
  assert_eq(d.word_freq("月兔语言"), 5)
  assert_eq(d.segment_bidirectional("月兔语言")[0].0, "月兔语言")
}

///|
test "invariant: FMM, BMM, and Bidirectional segmentations losslessly reconstruct original CJK text with contiguous offsets" {
  let d = @tokenizer.CjkDict::default_tech()
  let samples = [
    "纯离线混合搜索引擎支持倒排索引与向量数据库", "大语言模型上下文窗口需要多样性重排与高亮摘要",
    "零依赖二进制快照支持差值编码变长整数与校验和防篡改",
  ]
  for s in samples {
    let total_chars = s.to_array().length()
    for
      segs in [
        d.segment_forward(s),
        d.segment_backward(s),
        d.segment_bidirectional(s),
      ] {
      let sb = StringBuilder()
      let mut expected_off = 0
      for seg in segs {
        assert_eq(seg.1, expected_off)
        assert_true(seg.2 > seg.1)
        sb.write_string(seg.0)
        expected_off = seg.2
      }
      assert_eq(expected_off, total_chars)
      assert_eq(sb.to_string(), s)
    }
  }
}

///|
test "cjk_dict add_word updates frequency and max_word_len dynamically" {
  let d = @tokenizer.CjkDict::new()
  d.add_word("检索", freq=2)
  assert_eq(d.max_word_len(), 2)
  d.add_word("检索", freq=99)
  assert_eq(d.word_freq("检索"), 99)
  d.add_word("零依赖混合检索引擎", freq=10)
  assert_eq(d.max_word_len(), 9)
  assert_eq(d.segment_bidirectional("零依赖混合检索引擎").length(), 1)
}
