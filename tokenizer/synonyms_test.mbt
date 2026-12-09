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
