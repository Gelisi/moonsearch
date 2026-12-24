///|
test "e2e MSCH v3: full snapshot + chained delta frames restore incremental writes and deletes" {
  let a = @moonsearch.SearchEngine::new(vector_dim=8)
  a.add_document(
    "d1",
    "MoonBit Search Engine",
    "Full snapshot baseline document about BM25F and HNSW retrieval.",
    tags=["core"],
  )
  a.add_document(
    "d2",
    "Legacy Deprecated Alpha",
    "This document will be soft-deleted by a delta frame.",
    tags=["legacy"],
  )
  assert_eq(a.snapshot_base_checksum(), None)
  let base = a.to_snapshot_bytes()
  let base_crc = @codec.frame_checksum(base).unwrap()
  assert_eq(a.snapshot_base_checksum(), Some(base_crc))

  let b = match
    @moonsearch.SearchEngine::from_snapshot_bytes(base, vector_dim=8) {
    Ok(engine) => engine
    Err(_) => fail("full snapshot restore failed")
  }
  assert_eq(b.snapshot_base_checksum(), Some(base_crc))
  assert_eq(b.doc_count(), 2)

  // Frame 1: add a document with a custom external vector + soft-delete d2.
  let custom_vec : Array[Double] = [0.9, 0.1, 0.0, 0.2, 0.4, 0.0, 0.1, 0.3]
  a.add_document_with_vector(
    "d3",
    "Transformers.js Semantic Vector",
    "External 384d-style embedding lowered to 8d for the delta test.",
    custom_vec,
    tags=["vector"],
  )
  ignore(a.remove("d2"))
  let d3_doc = match a.get_document("d3") {
    Some(d) => d
    None => fail("d3 missing from engine A")
  }
  let frame1 = a.to_delta_snapshot_bytes([d3_doc], deleted_ids=[
    "d2", "never-existed",
  ])
  assert_eq(a.snapshot_base_checksum(), @codec.frame_checksum(frame1))

  // Frame 2 chains onto frame 1: add d4 and delete nothing.
  a.add_document(
    "d4",
    "Incremental IndexedDB Append Log",
    "Lightweight delta frames suit high-frequency browser persistence.",
    tags=["storage"],
  )
  let d4_doc = match a.get_document("d4") {
    Some(d) => d
    None => fail("d4 missing from engine A")
  }
  let frame2_b64 = a.to_delta_snapshot_base64([d4_doc])
  let frame2_bytes = @codec.decode_base64(frame2_b64).unwrap()
  let frame2_delta = @codec.decode_delta_snapshot(frame2_bytes).unwrap()
  assert_eq(frame2_delta.base_checksum, @codec.frame_checksum(frame1))
  assert_eq(b.snapshot_base_checksum(), Some(base_crc))
  assert_true(@codec.frame_checksum(frame1) != Some(base_crc))

  // Applying frame 2 directly to the base snapshot must fail base fingerprint check.
  match b.apply_delta_snapshot_base64(frame2_b64) {
    Err(@codec.ChecksumMismatch(..)) => ()
    Err(_) => fail("expected base fingerprint ChecksumMismatch")
    Ok(_) =>
      fail("expected base fingerprint ChecksumMismatch, but delta applied")
  }

  // Apply frame 1 then frame 2 in order.
  let report1 = match b.apply_delta_snapshot_bytes(frame1) {
    Ok(r) => r
    Err(_) => fail("frame1 apply failed")
  }
  assert_eq(report1.added, 1)
  assert_eq(report1.deleted, 1)
  assert_eq(report1.missing_deleted, 1)
  assert_eq(b.doc_count(), 2)

  let report2 = match b.apply_delta_snapshot_base64(frame2_b64) {
    Ok(r) => r
    Err(_) => fail("frame2 apply failed")
  }
  assert_eq(report2.added, 1)
  assert_eq(report2.deleted, 0)
  assert_eq(report2.missing_deleted, 0)
  assert_eq(b.doc_count(), 3)

  // Engine B reflects both upserts and deletions lexically and semantically.
  assert_eq(b.get_document("d2"), None)
  assert_true(
    b
    .search("Transformers.js semantic vector", limit=5)
    .any(fn(h) { h.doc_id == "d3" }),
  )
  assert_true(
    b
    .search("IndexedDB delta append log", limit=5)
    .any(fn(h) { h.doc_id == "d4" }),
  )
  let vec_hits = b.search_vector(custom_vec, limit=3)
  assert_true(vec_hits.any(fn(h) { h.id == "d3" }))

  // Separate base restoration can apply the same frames via the chain API.
  let c = match
    @moonsearch.SearchEngine::from_snapshot_bytes(base, vector_dim=8) {
    Ok(engine) => engine
    Err(_) => fail("second restore failed")
  }
  let chain_report = match
    c.apply_delta_snapshots_bytes([
      frame1,
      @codec.decode_base64(frame2_b64).unwrap(),
    ]) {
    Ok(r) => r
    Err(_) => fail("delta chain apply failed")
  }
  assert_eq(chain_report.added, 2)
  assert_eq(chain_report.deleted, 1)
  assert_eq(chain_report.missing_deleted, 1)
  assert_eq(c.doc_count(), 3)
  assert_eq(c.all_doc_ids().length(), b.all_doc_ids().length())

  // Full snapshot export from the restored engine still round-trips as MSCH v3.
  let final_snap = b.to_snapshot_bytes()
  let d = match
    @moonsearch.SearchEngine::from_snapshot_bytes(final_snap, vector_dim=8) {
    Ok(engine) => engine
    Err(_) => fail("final snapshot restore failed")
  }
  assert_eq(d.doc_count(), 3)
  assert_eq(d.get_document("d2"), None)

  // A delta frame is rejected by full snapshot import and vice versa.
  assert_true(
    @moonsearch.SearchEngine::from_snapshot_bytes(frame1, vector_dim=8)
    is Err(@codec.UnexpectedDeltaFrame),
  )
}

///|
test "e2e MSCH v3: delta frame without vectors falls back to deterministic hash embedding" {
  let a = @moonsearch.SearchEngine::new(vector_dim=8)
  a.add_document("base", "Base", "Base document body.")
  let base = a.to_snapshot_bytes()
  let b = match
    @moonsearch.SearchEngine::from_snapshot_bytes(base, vector_dim=8) {
    Ok(engine) => engine
    Err(_) => fail("restore failed")
  }
  a.add_document(
    "d1", "Vectorless Delta", "Delta frame carrying only documents.",
  )
  let doc = a.get_document("d1").unwrap()
  let frame = a.to_delta_snapshot_bytes([doc], include_vectors=false)
  let report = match b.apply_delta_snapshot_bytes(frame) {
    Ok(r) => r
    Err(_) => fail("apply vectorless delta failed")
  }
  assert_eq(report.added, 1)
  assert_eq(b.doc_count(), 2)
  assert_true(b.get_document("d1") is Some(_))
  assert_eq(b.vector_count(), 2)
  let sem = b.search_semantic("Vectorless Delta", limit=2)
  assert_true(sem.any(fn(h) { h.id == "d1" }))
}
