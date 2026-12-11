///|
test "invariant: chunk_text strictly obeys max_chars bound across EN and ZH corpora" {
  let text = "MoonSearch embeds full-text and dense vector search into compact WebAssembly. 中文检索引擎支持离线运行、智能分块与混合重排！Every chunk must obey the configured character cap cleanly."
  for cap in [25, 40, 64] {
    let cfg = @chunker.ChunkerConfig::new(max_chars=cap, overlap_chars=cap / 4)
    let chunks = @chunker.chunk_text("cap_doc", text, config=cfg)
    assert_true(chunks.length() >= 2)
    for c in chunks {
      assert_true(c.text.to_array().length() <= cap)
      assert_true(c.text.length() > 0)
    }
  }
}

///|
test "invariant: chunk_text preserves every non-empty sentence without silent drops" {
  let sents = [
    "Alpha defines tokenization.", "Beta handles BM25F scoring.", "Gamma builds HNSW graphs.",
    "Delta verifies CRC32 snapshots.",
  ]
  let joined = "\{sents[0]} \{sents[1]} \{sents[2]} \{sents[3]}"
  let cfg = @chunker.ChunkerConfig::new(max_chars=60, overlap_chars=15)
  let chunks = @chunker.chunk_text("all_sents", joined, config=cfg)
  for s in sents {
    let mut covered = false
    for c in chunks {
      if c.text.contains(s) {
        covered = true
        break
      }
    }
    assert_true(covered)
  }
}

///|
test "invariant: overlap_chars >= max_chars terminates safely without infinite loop" {
  let text = "One two three four five six seven eight nine ten eleven twelve thirteen fourteen."
  let cfg = @chunker.ChunkerConfig::new(max_chars=20, overlap_chars=50)
  let chunks = @chunker.chunk_text("ov_safe", text, config=cfg)
  assert_true(chunks.length() >= 2)
  assert_true(chunks.length() < 40)
}

///|
test "invariant: markdown heading breadcrumb resets properly across H1-H4 transitions" {
  let md =
    #|# H1
    #|## H2A
    #|### H3A
    #|#### H4A
    #|Leaf A body.
    #|## H2B
    #|Leaf B body.
    #|# H1B
    #|Leaf C body.
  let chunks = @chunker.chunk_markdown("hierarchy", md)
  assert_eq(chunks.length(), 3)
  assert_eq(chunks[0].headings, ["H1", "H2A", "H3A", "H4A"])
  assert_eq(chunks[1].headings, ["H1", "H2B"])
  assert_eq(chunks[2].headings, ["H1B"])
}

///|
test "invariant: unclosed fenced code block does not crash or split fake headings" {
  let md =
    #|# Guide
    #|
    #|```bash
    #|# fake heading inside unclosed fence
    #|echo "still code"
  let chunks = @chunker.chunk_markdown("unclosed", md)
  assert_eq(chunks.length(), 1)
  assert_eq(chunks[0].headings, ["Guide"])
  assert_true(chunks[0].text.contains("# fake heading inside unclosed fence"))
}

///|
test "invariant: split_sentences handles single word and punctuation-only inputs" {
  assert_eq(@chunker.split_sentences("MoonBit").length(), 1)
  assert_eq(@chunker.split_sentences("   \n\t  ").length(), 0)
  assert_eq(@chunker.split_sentences("A. B! C?").length(), 3)
}
