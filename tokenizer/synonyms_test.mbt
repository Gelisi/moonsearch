///|
test "synonym map supports bidirectional groups and directional rules" {
  let sm = @tokenizer.SynonymMap::new()
  sm.add_group(["wasm", "WebAssembly"])
  sm.add_rule("k8s", ["kubernetes"])

  assert_eq(sm.expand_term("WASM"), ["webassembly"])
  assert_eq(sm.expand_term("webassembly"), ["wasm"])
  assert_eq(sm.expand_term("k8s"), ["kubernetes"])
  assert_eq(sm.expand_term("kubernetes"), [])
  assert_eq(sm.len(), 3)
}

///|
test "synonym expand_query preserves 1.0 weight for direct terms and decays synonyms" {
  let sm = @tokenizer.SynonymMap::default_tech()
  let expanded = sm.expand_query("wasm 大模型", synonym_weight=0.6)
  let map : Map[String, Double] = Map([])
  for pair in expanded {
    map.set(pair.0, pair.1)
  }
  assert_eq(map.get("wasm"), Some(1.0))
  assert_eq(map.get(@tokenizer.stem_english("webassembly")), Some(0.6))
  assert_eq(map.get("llm"), Some(0.6))
}

///|
test "synonym expand_query clamps weights and matches unspaced CJK triggers" {
  let sm = @tokenizer.SynonymMap::default_tech()
  // Unspaced Chinese phrase containing "大模型" and "向量"
  let expanded = sm.expand_query(
    "本地大模型向量搜索",
    synonym_weight=0.01,
  )
  let map : Map[String, Double] = Map([])
  for pair in expanded {
    map.set(pair.0, pair.1)
  }
  // Weight below 0.05 is clamped to 0.05
  assert_eq(map.get("llm"), Some(0.05))
  assert_eq(map.get("vector"), Some(0.05))
  // Direct terms appearing both directly and via synonym keep 1.0
  let both = sm.expand_query("wasm webassembly", synonym_weight=0.5)
  let m2 : Map[String, Double] = Map([])
  for p in both {
    m2.set(p.0, p.1)
  }
  assert_eq(m2.get("wasm"), Some(1.0))
  assert_eq(m2.get(@tokenizer.stem_english("webassembly")), Some(1.0))
}

///|
test "synonym map ignores blank rules and deduplicates repeated entries" {
  let sm = @tokenizer.SynonymMap::new()
  sm.add_rule("   ", ["ignored"])
  sm.add_rule("rag", ["rag", "retrieval", "retrieval", "  "])
  assert_eq(sm.len(), 1)
  assert_eq(sm.expand_term("RAG"), ["retrieval"])
}
