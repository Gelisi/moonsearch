///|
test "MSCH v3 delta frames round-trip upserts, deletes, vectors, and base checksum" {
  let m : Map[String, String] = Map([])
  m.set("z_key", "last")
  m.set("a_key", "first")
  let docs = [
    @inverted.Document::new(
      "d1",
      "Delta Snapshot Upsert",
      "Incremental frame updates one document and keeps postings consistent.",
      tags=["codec", "delta"],
      metadata=m,
    ),
    @inverted.Document::new(
      "d2",
      "纯 MoonBit 增量快照",
      "支持新增文档、软删 ID 集合、可选向量与 CRC32 校验 🚀",
      tags=["中文"],
    ),
  ]
  let vec = @vector.HnswIndex::new()
  vec.upsert("d1", [1.0, 2.0, 3.0, 4.0])
  vec.upsert("d2", [5.0, 6.0, 7.0, 8.0])
  vec.upsert("not-in-delta", [9.0, 9.0, 9.0, 9.0])

  let base_crc = 0x1234ABCDU
  let frame = @codec.encode_delta_snapshot(
    docs,
    deleted_ids=["old-1", "old-2"],
    vectors=Some(vec),
    base_checksum=Some(base_crc),
  )
  match @codec.decode_delta_snapshot(frame) {
    Ok(delta) => {
      assert_eq(delta.base_checksum, Some(base_crc))
      assert_eq(delta.documents, docs)
      assert_eq(delta.deleted_ids, ["old-1", "old-2"])
      assert_eq(delta.vectors.length(), 2)
      assert_eq(delta.vectors[0].0, "d1")
      assert_eq(delta.vectors[0].1, vec.get_vector("d1").unwrap())
      assert_eq(delta.vectors[1].0, "d2")
      assert_eq(delta.vectors[1].1, vec.get_vector("d2").unwrap())
    }
    Err(_) => fail("delta snapshot decode failed")
  }

  // Byte-deterministic regardless of metadata insertion order
  let m2 : Map[String, String] = Map([])
  m2.set("a_key", "first")
  m2.set("z_key", "last")
  let docs2 = [
    @inverted.Document::new(
      "d1",
      "Delta Snapshot Upsert",
      "Incremental frame updates one document and keeps postings consistent.",
      tags=["codec", "delta"],
      metadata=m2,
    ),
    @inverted.Document::new(
      "d2",
      "纯 MoonBit 增量快照",
      "支持新增文档、软删 ID 集合、可选向量与 CRC32 校验 🚀",
      tags=["中文"],
    ),
  ]
  assert_eq(
    @codec.encode_delta_snapshot(
      docs,
      deleted_ids=["old-1", "old-2"],
      vectors=Some(vec),
      base_checksum=Some(base_crc),
    ),
    @codec.encode_delta_snapshot(
      docs2,
      deleted_ids=["old-1", "old-2"],
      vectors=Some(vec),
      base_checksum=Some(base_crc),
    ),
  )

  // Empty delta round-trips cleanly
  let empty = @codec.encode_delta_snapshot([])
  match @codec.decode_delta_snapshot(empty) {
    Ok(delta) => {
      assert_eq(delta.base_checksum, None)
      assert_eq(delta.documents.length(), 0)
      assert_eq(delta.deleted_ids.length(), 0)
      assert_eq(delta.vectors.length(), 0)
    }
    Err(_) => fail("empty delta snapshot decode failed")
  }
}

///|
test "MSCH v3 delta frames reject corruption, truncation, bad versions, and wrong frame kind" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new("base", "Base Snapshot", "Full snapshot body"),
  )
  let full = @codec.encode_snapshot(idx)

  let docs = [
    @inverted.Document::new("inc", "Incremental", "Delta body content."),
  ]
  let delta = @codec.encode_delta_snapshot(docs, deleted_ids=["gone"])

  // Wrong frame kind in both directions
  assert_true(@codec.decode_delta_snapshot(full) is Err(ExpectedDeltaFrame))
  assert_true(@codec.decode_snapshot(delta) is Err(UnexpectedDeltaFrame))

  // Bad magic, unsupported version, truncation
  let bad_magic = delta.copy()
  bad_magic[0] = b'\x58'
  assert_true(@codec.decode_delta_snapshot(bad_magic) is Err(InvalidMagic))

  let bad_ver = delta.copy()
  bad_ver[4] = b'\x63'
  assert_true(
    @codec.decode_delta_snapshot(bad_ver) is Err(UnsupportedVersion(99)),
  )

  let trunc : Array[Byte] = []
  for i = 0; i < 5; i = i + 1 {
    trunc.push(delta[i])
  }
  assert_true(@codec.decode_delta_snapshot(trunc) is Err(TruncatedInput))

  // Single-bit payload corruption triggers CRC32 mismatch
  let flipped = delta.copy()
  flipped[6] = (flipped[6].to_int() ^ 0x01).to_byte()
  assert_true(
    @codec.decode_delta_snapshot(flipped) is Err(ChecksumMismatch(..)),
  )

  // Huge declared count is rejected before allocation/looping
  let hostile : Array[Byte] = [
    b'\x4D', b'\x53', b'\x43', b'\x48', b'\x03', b'\x08',
  ]
  @codec.encode_varint(hostile, 0xFFFFFFFFUL)
  let crc = @codec.crc32(hostile)
  @codec.encode_u32_le(hostile, crc)
  assert_true(@codec.decode_delta_snapshot(hostile) is Err(TruncatedInput))
}

///|
test "MSCH decoder remains backward-compatible with v2 full snapshots" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("v2doc", "Legacy V2", "V2 payload."))
  let raw = @codec.encode_snapshot(idx)
  let v2 : Array[Byte] = []
  for i = 0; i < raw.length() - 4; i = i + 1 {
    v2.push(raw[i])
  }
  v2[4] = b'\x02'
  let crc = @codec.crc32(v2)
  @codec.encode_u32_le(v2, crc)
  match @codec.decode_snapshot(v2) {
    Ok(snap) => {
      assert_eq(snap.version, 2)
      assert_false(snap.vectors_quantized)
      assert_eq(snap.documents.length(), 1)
      assert_eq(snap.documents[0].id, "v2doc")
    }
    Err(_) => fail("expected v2 backward-compatible decode")
  }
  assert_eq(@codec.snapshot_version, 3)
}
