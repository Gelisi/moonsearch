///|
test "cli: is_indexable accepts markdown/text extensions case-insensitively and rejects others" {
  assert_true(@lib.is_indexable("guide.md"))
  assert_true(@lib.is_indexable("docs/README.MD"))
  assert_true(@lib.is_indexable("notes.markdown"))
  assert_true(@lib.is_indexable("page.mdx"))
  assert_true(@lib.is_indexable("plain.txt"))
  assert_true(@lib.is_indexable("spec.rst"))
  assert_false(@lib.is_indexable("image.png"))
  assert_false(@lib.is_indexable("archive.zip"))
  assert_false(@lib.is_indexable("source.mbt"))
  assert_false(@lib.is_indexable("no_extension"))
}

///|
test "cli: parse_int_or parses integers and falls back on invalid input" {
  assert_eq(@lib.parse_int_or("42", 10), 42)
  assert_eq(@lib.parse_int_or("-3", 10), -3)
  assert_eq(@lib.parse_int_or("not-a-number", 25), 25)
  assert_eq(@lib.parse_int_or("", 1600), 1600)
}

///|
test "cli: parse_index_options parses --sq8 and --tags csv flags" {
  let args : Array[String] = ["--sq8", "--tags=docs, cli ,,中文"]
  let (sq8, tags) = @lib.parse_index_options(args[:], 0)
  assert_true(sq8)
  assert_eq(tags, ["docs", "cli", "中文"])
  let args2 : Array[String] = ["index", "dir", "snap.b64", "--tags=a,b"]
  let (sq8_plain, tags_plain) = @lib.parse_index_options(args2[:], 3)
  assert_false(sq8_plain)
  assert_eq(tags_plain, ["a", "b"])
  let args3 : Array[String] = ["--unknown"]
  let (sq8_empty, tags_empty) = @lib.parse_index_options(args3[:], 0)
  assert_false(sq8_empty)
  assert_eq(tags_empty, [])
}

///|
test "cli: index_text chunks supported files, skips unsupported/empty, and round-trips snapshot" {
  let engine = @moonsearch.SearchEngine::new(vector_dim=8)
  let stats : Array[Int32] = [0, 0]
  let tags = ["docs", "cli"]
  @lib.index_text(
    engine, "guide.md", "# MoonSearch CLI\n\n## Delta Snapshots\nMSCH v3 delta frames persist incremental writes with CRC32.",
    tags, stats,
  )
  @lib.index_text(
    engine,
    "notes.txt",
    "Plain text notes about hybrid retrieval and HNSW vectors.",
    [],
    stats,
  )
  @lib.index_text(
    engine, "image.png", "ignored binary placeholder", tags, stats,
  )
  @lib.index_text(engine, "empty.md", "", tags, stats)
  assert_eq(stats[0], 2)
  assert_true(stats[1] >= 2)
  assert_eq(engine.doc_count(), stats[1])
  assert_eq(engine.get_document("guide.md#0").unwrap().tags, tags)
  assert_eq(engine.get_document("notes.txt#0").unwrap().tags, [])
  let hits = engine.search("Delta Snapshots CRC32", limit=3)
  assert_true(hits.any(fn(h) { h.doc_id.has_prefix("guide.md#") }))

  // CLI-style MSCH v3 SQ8 snapshot round-trip
  let b64 = engine.to_snapshot_base64(quantize_vectors=true)
  let restored = @moonsearch.SearchEngine::from_snapshot_base64(b64).unwrap()
  assert_eq(restored.doc_count(), engine.doc_count())
  assert_eq(restored.vector_count(), engine.vector_count())
  match
    restored.search_hybrid_dsl("title:Snapshots", limit=5, strict_dsl=true) {
    Ok(rag_hits) =>
      assert_true(rag_hits.any(fn(h) { h.doc_id == "guide.md#0" }))
    Err(_) => fail("restored engine DSL search failed")
  }
}
