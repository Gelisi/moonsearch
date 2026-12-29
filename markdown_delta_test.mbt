///|
test "Markdown delta reports inserts, reuses, replacements and deletes by position" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=16)
  let intro = "# A\nFirst\n# B\n中文指南\n# C\nLegacy"
  let first = engine.update_markdown("guide", intro, tags=["docs"])
  assert_eq(first, { added: 3, updated: 0, unchanged: 0, removed: 0, })
  let base = engine.to_snapshot_bytes()
  let replica = @moonsearch.SearchEngine::from_snapshot_bytes(base).unwrap()
  let (report, bytes) = engine.update_markdown_delta_bytes(
    "guide",
    "# A\nFirst\n# B\n新版教程",
    tags=["docs"],
  )
  assert_eq(report, { added: 0, updated: 1, unchanged: 1, removed: 1, })
  let frame = @codec.decode_delta_snapshot(bytes).unwrap()
  assert_eq(frame.base_checksum, @codec.frame_checksum(base))
  assert_eq(frame.documents.length(), 1)
  assert_eq(frame.documents[0].id, "guide#1")
  assert_eq(frame.deleted_ids, ["guide#2"])
  assert_eq(frame.vectors.length(), 1)
  assert_eq(frame.vectors[0].0, "guide#1")
  assert_true(bytes.length() < base.length())
  assert_eq(replica.apply_delta_snapshot_bytes(bytes).unwrap(), {
    added: 1,
    deleted: 1,
    missing_deleted: 0,
  })
  assert_eq(replica.export_json(), engine.export_json())
  assert_eq(replica.search("legacy"), [])
  assert_eq(replica.search("教程")[0].doc_id, "guide#1")
  assert_eq(replica.vector_count(), 2)
  assert_eq(replica.search_semantic("新版教程")[0].id, "guide#1")
  assert_true(
    replica.apply_delta_snapshot_bytes(bytes)
    is Err(@codec.ChecksumMismatch(..)),
  )
}

///|
test "SQ8 checkpoint followed by no-op, vectorless edit and full removal" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=16)
  ignore(engine.add_markdown("a", "stable"))
  ignore(engine.add_markdown("b", "unrelated"))
  let replica = @moonsearch.SearchEngine::from_snapshot_base64(
    engine.to_snapshot_base64(quantize_vectors=true),
  ).unwrap()
  let (noop, encoded) = engine.update_markdown_delta_base64("a", "stable")
  assert_eq(noop, { added: 0, updated: 0, unchanged: 1, removed: 0, })
  let empty = @codec.decode_delta_snapshot(
    @codec.decode_base64(encoded).unwrap(),
  ).unwrap()
  assert_eq(
    empty.documents.length() +
    empty.deleted_ids.length() +
    empty.vectors.length(),
    0,
  )
  let (report, edit) = engine.update_markdown_delta_bytes(
    "a",
    "stable\n# More\nNew",
    tags=["extra"],
    include_vectors=false,
  )
  assert_eq(report, { added: 1, updated: 1, unchanged: 0, removed: 0, })
  assert_eq(@codec.decode_delta_snapshot(edit).unwrap().vectors.length(), 0)
  assert_true(
    replica.apply_delta_snapshot_bytes(edit) is Err(@codec.ChecksumMismatch(..)),
  )
  ignore(replica.apply_delta_snapshot_base64(encoded).unwrap())
  ignore(replica.apply_delta_snapshot_bytes(edit).unwrap())
  assert_eq(replica.search("extra").length(), 2)
  assert_eq(
    replica.vector_index.get_vector("a#1"),
    engine.vector_index.get_vector("a#1"),
  )
  let (clear, remove) = engine.update_markdown_delta_base64("a", "")
  assert_eq(clear.removed, 2)
  assert_eq(replica.apply_delta_snapshot_base64(remove).unwrap().deleted, 2)
  assert_eq(replica.all_doc_ids(), ["b#0"])
  assert_eq(replica.snapshot_base_checksum(), engine.snapshot_base_checksum())
}

///|
test "delta chain rejects a bad suffix without committing a valid prefix" {
  let engine = @moonsearch.SearchEngine::new()
  ignore(engine.add_markdown("guide", "Original"))
  let base = engine.to_snapshot_bytes()
  let replica = @moonsearch.SearchEngine::from_snapshot_bytes(base).unwrap()
  let (_, first) = engine.update_markdown_delta_bytes("guide", "Edited")
  let (_, second) = engine.update_markdown_delta_bytes("guide", "")
  let corrupted = second.copy()
  corrupted[6] = corrupted[6] ^ b'\x01'
  let before = replica.snapshot_base_checksum()
  for invalid in [corrupted, first, [], base] {
    assert_true(replica.apply_delta_snapshots_bytes([first, invalid]) is Err(_))
    assert_eq(replica.snapshot_base_checksum(), before)
    assert_eq(replica.search("original").length(), 1)
    assert_eq(replica.search("edited"), [])
    assert_eq(replica.vector_index.tombstone_count(), 0)
  }
  assert_eq(replica.apply_delta_snapshots_bytes([first, second]).unwrap(), {
    added: 1,
    deleted: 1,
    missing_deleted: 0,
  })
  assert_eq(replica.doc_count(), 0)
  assert_eq(replica.vector_count(), 0)
}

///|
test "delta vector selection preserves first occurrence order, omits missing and duplicate IDs" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=8)
  engine.add_document("a", "A", "Alpha")
  engine.add_document("b", "B", "Beta")
  let a = engine.get_document("a").unwrap()
  let b = engine.get_document("b").unwrap()
  let missing = @inverted.Document::new("x", "", "")
  let frame = @codec.decode_delta_snapshot(
    engine.to_delta_snapshot_bytes([b, missing, b, a]),
  ).unwrap()
  assert_eq(frame.documents.length(), 4)
  assert_eq(frame.vectors.map(fn(v) { v.0 }), ["b", "a"])
}
