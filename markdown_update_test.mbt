///|
test "shortening Markdown retires obsolete lexical hits, vectors and citations" {
  let engine = @moonsearch.SearchEngine::new()
  let guide = "# Setup\nInstall MoonSearch.\n## Legacy\nRetired quasar feature."
  assert_eq(engine.add_markdown("guide", guide).length(), 2)
  assert_eq(engine.search("quasar")[0].doc_id, "guide#1")
  let chunks = engine.add_markdown("guide", "# Setup\n安装检索引擎。")
  assert_eq(chunks.length(), 1)
  assert_eq(engine.doc_count(), 1)
  assert_eq(engine.vector_count(), 1)
  assert_eq(engine.get_document("guide#1"), None)
  assert_eq(engine.search("quasar"), [])
  assert_eq(engine.suggest("quas"), [])
  assert_eq(engine.search_semantic("quasar")[0].id, "guide#0")
  let context = engine.retrieve_rag_context("检索 quasar")
  assert_eq(context.citations.length(), 1)
  assert_eq(context.citations[0].doc_id, "guide#0")
  assert_false(context.prompt_text.contains("quasar"))
  assert_true(context.prompt_text.contains("检索引擎"))
}

///|
test "unchanged chunks reuse index slots and tag changes take effect" {
  let engine = @moonsearch.SearchEngine::new()
  let guide = "# Intro\nHello.\n# Next\nGoodbye."
  ignore(engine.add_markdown("g", guide, tags=["alpha"]))
  let before = engine.index.docs.length()
  let tombstones = engine.vector_index.tombstone_count()
  ignore(engine.add_markdown("g", guide, tags=["alpha"]))
  assert_eq(engine.index.docs.length(), before)
  assert_eq(engine.vector_index.tombstone_count(), tombstones)
  ignore(engine.add_markdown("g", guide + " Again.", tags=["alpha"]))
  assert_eq(engine.index.docs.length(), before + 1)
  assert_eq(engine.vector_index.tombstone_count(), tombstones + 1)
  ignore(engine.add_markdown("g", guide, tags=["beta"]))
  assert_eq(engine.search("alpha").length(), 0)
  assert_eq(engine.search("beta").length(), 2)
  assert_eq(engine.vector_count(), 2)
}

///|
test "remove_markdown handles holes, nested IDs and unrelated structured documents" {
  let engine = @moonsearch.SearchEngine::new()
  ignore(
    engine.add_markdown("a#b", "# First\nOne\n# Second\nTwo\n# Third\nThree"),
  )
  ignore(engine.add_markdown("a#b#1", "Different source"))
  assert_true(engine.remove("a#b#1"))
  engine.add_document("a#b#0", "Replacement", "Manually indexed")
  engine.add_document(
    "a#b#5",
    "Other",
    "Invalid index",
    metadata=Map([("parent_doc", "a#b"), ("chunk_index", "not-a-number")]),
  )
  engine.add_document(
    "other",
    "Other",
    "Noncanonical ID",
    metadata=Map([("parent_doc", "a#b"), ("chunk_index", "2")]),
  )
  engine.compact()
  assert_eq(engine.remove_markdown("a#b"), 1)
  assert_eq(engine.remove_markdown("a#b"), 0)
  assert_eq(engine.get_document("a#b#2"), None)
  for id in ["a#b#0", "a#b#1#0", "a#b#5", "other"] {
    assert_true(engine.get_document(id) is Some(_))
  }
  assert_eq(engine.doc_count(), 4)
  assert_eq(engine.vector_count(), 4)
}

///|
test "Markdown ownership survives full snapshots, JSON imports and shard merges" {
  let origin = @moonsearch.SearchEngine::new()
  ignore(
    origin.add_markdown("文档", "# 目录\n甲\n# 章节\n乙\n# 结尾\n丙"),
  )
  ignore(origin.remove("文档#1"))
  let json = @moonsearch.SearchEngine::new()
  assert_eq(json.import_json(origin.export_json()).unwrap(), 2)
  let merged = @moonsearch.SearchEngine::new()
  assert_eq(merged.merge(origin), 2)
  let restored = @moonsearch.SearchEngine::from_snapshot_base64(
    origin.to_snapshot_base64(quantize_vectors=true),
  ).unwrap()
  for engine in [json, merged, restored] {
    ignore(engine.add_markdown("文档", "更新"))
    assert_eq(engine.all_doc_ids(), ["文档#0"])
    assert_eq(engine.vector_count(), 1)
    assert_eq(engine.add_markdown("文档", " \n# Empty\n").length(), 0)
    assert_eq(engine.doc_count(), 0)
    assert_eq(engine.vector_count(), 0)
  }
}

///|
test "a delta can add noncontiguous Markdown chunks before a parent deletion" {
  let source = @moonsearch.SearchEngine::new()
  let target = @moonsearch.SearchEngine::from_snapshot_bytes(
    source.to_snapshot_bytes(),
  ).unwrap()
  ignore(source.add_markdown("ref", "# A\nAlpha\n# B\nBeta"))
  let delta = source.to_delta_snapshot_bytes([
    source.get_document("ref#1").unwrap(),
  ])
  assert_eq(target.apply_delta_snapshot_bytes(delta).unwrap().added, 1)
  assert_eq(target.remove_markdown("ref"), 1)
  assert_eq(target.doc_count(), 0)
  assert_eq(target.vector_count(), 0)
}
