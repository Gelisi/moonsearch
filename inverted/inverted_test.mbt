///|
test "bm25f ranks title matches above body-only matches" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "d1",
      "WebAssembly Notes",
      "A general overview mentioning moonbit once.",
    ),
  )
  idx.upsert(
    @inverted.Document::new(
      "d2",
      "MoonBit Search Engine",
      "Embedded fulltext retrieval written in MoonBit.",
    ),
  )
  let hits = idx.search("moonbit")
  assert_eq(hits.length(), 2)
  assert_eq(hits[0].doc_id, "d2")
  assert_true(hits[0].score > hits[1].score)
}

///|
test "bilingual chinese retrieval and ranking" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "zh1",
      "纯 MoonBit 混合搜索引擎",
      "支持中文分词、BM25 全文检索与浏览器离线 WASM 运行。",
      tags=["RAG", "搜索引擎"],
    ),
  )
  idx.upsert(
    @inverted.Document::new(
      "zh2",
      "传统关系数据库简介",
      "讨论事务隔离级别与 B+ 树索引结构。",
    ),
  )
  let hits = idx.search("混合搜索")
  assert_true(hits.length() >= 1)
  assert_eq(hits[0].doc_id, "zh1")
}

///|
test "exact phrase and proximity search" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "p1",
      "Doc A",
      "embedded hybrid search engine for edge wasm",
    ),
  )
  idx.upsert(
    @inverted.Document::new(
      "p2",
      "Doc B",
      "embedded runtime for fast cloud search and hybrid storage",
    ),
  )
  let exact = idx.search_phrase("hybrid search", slop=0)
  assert_eq(exact.length(), 1)
  assert_eq(exact[0].doc_id, "p1")

  let near = idx.search_phrase("embedded engine", slop=2)
  assert_eq(near.length(), 1)
  assert_eq(near[0].doc_id, "p1")
}

///|
test "damerau-levenshtein and fuzzy typo tolerance" {
  assert_eq(@inverted.damerau_levenshtein("search", "saerch"), 1)
  assert_eq(@inverted.damerau_levenshtein("moonbit", "moonbt"), 1)
  assert_eq(@inverted.damerau_levenshtein("vector", "vctor"), 1)

  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "f1",
      "Hybrid Vector Retrieval",
      "Approximate nearest neighbor search in MoonBit.",
    ),
  )
  let hits = idx.search_fuzzy("retrival moonbt", max_edits=1)
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].doc_id, "f1")
}

///|
test "prefix autocomplete and live delete compaction" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("a", "Token Stream", "tokenizing token stream"))
  idx.upsert(@inverted.Document::new("b", "Token Cache", "token reuse"))
  idx.upsert(@inverted.Document::new("c", "Temporary", "temporary entry"))

  let sugs = idx.suggest("tok")
  assert_true(sugs.length() >= 2)
  assert_true(sugs[0].has_prefix("tok"))

  assert_true(idx.remove("c"))
  assert_false(idx.remove("c"))
  assert_eq(idx.doc_count(), 2)
  assert_eq(idx.search("temporary").length(), 0)

  idx.compact()
  assert_eq(idx.doc_count(), 2)
  assert_eq(idx.search("token").length(), 2)
}

///|
test "upsert updates existing document and removes stale terms" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("u1", "Draft", "legacy deprecated term"))
  assert_eq(idx.search("deprecated").length(), 1)
  idx.upsert(@inverted.Document::new("u1", "Published", "modern wasm search"))
  assert_eq(idx.doc_count(), 1)
  assert_eq(idx.search("deprecated").length(), 0)
  assert_eq(idx.search("wasm").length(), 1)
}

///|
test "phrase search rejects reversed term order" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("r1", "Order", "engine search hybrid"))
  assert_eq(idx.search_phrase("hybrid search", slop=0).length(), 0)
}

///|
test "tf-idf scoring model ranks rare discriminative terms higher" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("t1", "Common", "wasm runtime engine"))
  idx.upsert(@inverted.Document::new("t2", "Rare", "wasm runtime vp_tree"))
  idx.upsert(@inverted.Document::new("t3", "Common 2", "wasm runtime"))
  let hits = idx.search("wasm vp_tree", model=@inverted.ScoringModel::TfIdf)
  assert_eq(hits.length(), 3)
  assert_eq(hits[0].doc_id, "t2")
  assert_true(hits[0].score > hits[1].score)
}
