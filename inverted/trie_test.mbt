///|
test "prefix trie inserts, looks up, ranks by weight, and removes ASCII and CJK terms" {
  let trie = @inverted.PrefixTrie::new()
  assert_true(trie.is_empty())
  trie.insert("moonbit", weight=5)
  trie.insert("moonsearch", weight=9)
  trie.insert("mooncakes", weight=3)
  trie.insert("vector", weight=4)
  trie.insert("混合检索", weight=7)
  trie.insert("混合排序", weight=2)

  assert_eq(trie.len(), 6)
  assert_true(trie.contains("moonsearch"))
  assert_false(trie.contains("moon"))

  assert_eq(
    trie.search_prefix("moon"),
    ["moonsearch", "moonbit", "mooncakes"],
  )
  assert_eq(trie.search_prefix("moon", limit=2), ["moonsearch", "moonbit"])
  assert_eq(trie.search_prefix("混合"), ["混合检索", "混合排序"])
  assert_eq(trie.search_prefix("zzz"), [])

  assert_true(trie.remove("moonsearch"))
  assert_false(trie.remove("moonsearch"))
  assert_eq(trie.len(), 5)
  assert_eq(trie.search_prefix("moon"), ["moonbit", "mooncakes"])
}

///|
test "prefix trie longest_common_prefix and pruning stats" {
  let trie = @inverted.PrefixTrie::new()
  assert_eq(trie.longest_common_prefix(), "")
  trie.insert("moonbit")
  trie.insert("moonsearch")
  trie.insert("mooncakes")
  assert_eq(trie.longest_common_prefix(), "moon")

  trie.insert("zebra")
  assert_eq(trie.longest_common_prefix(), "")
  assert_true(trie.remove("zebra"))
  assert_eq(trie.longest_common_prefix(), "moon")

  // Add unrelated branches and verify prefix query only visits the matching subtree
  for i = 0; i < 60; i = i + 1 {
    trie.insert("alpha_\{i}")
    trie.insert("beta_\{i}")
    trie.insert("gamma_\{i}")
  }
  let (matches, visited) = trie.collect_prefix_with_stats("moon")
  assert_eq(matches.length(), 3)
  assert_true(visited < 30)
}

///|
test "inverted index trie-accelerated suggest matches exact DF ranking and survives compaction" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("d1", "MoonBit", "moonsearch mooncakes"))
  idx.upsert(@inverted.Document::new("d2", "MoonSearch", "moonsearch vector"))
  idx.upsert(@inverted.Document::new("d3", "Deleted", "moonshadow obsolete"))
  let _ = idx.remove("d3")

  let (sugs, visited) = idx.suggest_with_stats("moon", limit=5)
  assert_eq(sugs[0], "moonsearch") // df=2 ranks first
  assert_false(sugs.contains("moonshadow")) // soft-deleted excluded
  assert_true(visited > 0)

  idx.compact()
  assert_eq(idx.suggest("moon", limit=5), sugs)
}

///|
test "inverted index merge combines shards with overwrite=true and overwrite=false" {
  let a = @inverted.InvertedIndex::new()
  a.upsert(@inverted.Document::new("shared", "Old Title", "legacy body"))
  a.upsert(@inverted.Document::new("only_a", "Alpha Shard", "alpha content"))

  let b = @inverted.InvertedIndex::new()
  b.upsert(@inverted.Document::new("shared", "New Title", "fresh body"))
  b.upsert(@inverted.Document::new("only_b", "Beta Shard", "beta content"))

  // overwrite=false keeps "shared" from shard A
  let a_keep = @inverted.InvertedIndex::new()
  let _ = a_keep.merge(a)
  let added_keep = a_keep.merge(b, overwrite=false)
  assert_eq(added_keep, 1)
  assert_eq(a_keep.doc_count(), 3)
  assert_eq(a_keep.get_document("shared").unwrap().title, "Old Title")
  assert_eq(a_keep.search("beta").length(), 1)

  // overwrite=true replaces "shared" with shard B's newer version
  let added_ov = a.merge(b, overwrite=true)
  assert_eq(added_ov, 2)
  assert_eq(a.doc_count(), 3)
  assert_eq(a.get_document("shared").unwrap().title, "New Title")
  assert_eq(a.search("fresh").length(), 1)
  assert_eq(a.search("legacy").length(), 0)
}
