///|
test "bilingual sentence splitting" {
  let sents = @chunker.split_sentences(
    "MoonBit is fast. WebAssembly is compact! 中文检索也很流畅。真的吗？",
  )
  assert_eq(sents.length(), 4)
  assert_eq(sents[0].0, "MoonBit is fast.")
  assert_eq(sents[2].0, "中文检索也很流畅。")
}

///|
test "plain text chunking with overlap" {
  let text = "First sentence is concise. Second sentence adds detail. Third sentence explains BM25. Fourth sentence finishes the paragraph."
  let cfg = @chunker.ChunkerConfig::new(max_chars=65, overlap_chars=32)
  let chunks = @chunker.chunk_text("doc1", text, config=cfg)
  assert_true(chunks.length() >= 2)
  assert_eq(chunks[0].doc_id, "doc1")
  assert_eq(chunks[0].chunk_index, 0)
  // Second chunk should overlap with previous sentence
  assert_true(chunks[1].text.contains("Second sentence"))
}

///|
test "oversized single sentence hard-splits with sliding step" {
  let long_sent = "alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu nu xi omicron pi rho sigma"
  let cfg = @chunker.ChunkerConfig::new(max_chars=30, overlap_chars=8)
  let chunks = @chunker.chunk_text("long", long_sent, config=cfg)
  assert_true(chunks.length() >= 3)
  for c in chunks {
    assert_true(c.text.length() <= 30)
  }
}

///|
test "empty text produces zero chunks" {
  assert_eq(@chunker.chunk_text("empty", "   ").length(), 0)
  assert_eq(@chunker.chunk_markdown("empty", "   ").length(), 0)
}

///|
test "markdown heading hierarchy and code fence preservation" {
  let md =
    #|# MoonSearch Guide
    #|
    #|Intro paragraph about hybrid retrieval.
    #|
    #|## Architecture
    #|
    #|### Tokenizer
    #|
    #|Supports CJK and English.
    #|
    #|```moonbit
    #|# not a heading inside code
    #|let x = 1 + 2
    #|```
    #|
    #|## Benchmarks
    #|
    #|Runs in microseconds on WASM.
  let chunks = @chunker.chunk_markdown("guide", md)
  assert_eq(chunks.length(), 3)
  assert_eq(chunks[0].headings, ["MoonSearch Guide"])
  assert_eq(chunks[1].headings, [
    "MoonSearch Guide", "Architecture", "Tokenizer",
  ])
  assert_true(chunks[1].text.contains("# not a heading inside code"))
  assert_eq(chunks[2].headings, ["MoonSearch Guide", "Benchmarks"])
}

///|
test "markdown chunker handles nested heading resets and tilde code fences" {
  let md =
    #|# Root
    #|
    #|## Section A
    #|
    #|### Deep Sub
    #|Deep body content.
    #|
    #|~~~python
    #|# comment inside tilde fence
    #|print("ok")
    #|~~~
    #|
    #|## Section B
    #|Fresh section body after resetting H3.
  let chunks = @chunker.chunk_markdown("nested", md)
  assert_eq(chunks.length(), 2)
  assert_eq(chunks[0].headings, ["Root", "Section A", "Deep Sub"])
  assert_true(chunks[0].text.contains("# comment inside tilde fence"))
  assert_eq(chunks[1].headings, ["Root", "Section B"])
}

///|
test "chunker handles CJK punctuation boundaries and preserves sequential chunk indices" {
  let zh = "第一句介绍倒排索引。第二句说明混合排序！第三句解释向量检索？第四句总结二进制快照。"
  let cfg = @chunker.ChunkerConfig::new(max_chars=24, overlap_chars=10)
  let chunks = @chunker.chunk_text("zh_doc", zh, config=cfg)
  assert_true(chunks.length() >= 2)
  for i = 0; i < chunks.length(); i = i + 1 {
    assert_eq(chunks[i].chunk_index, i)
    assert_eq(chunks[i].doc_id, "zh_doc")
  }
}
