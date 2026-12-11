///|
test "invariant: delta+varint lossless round-trip across 50 deterministic monotonic sequences" {
  let mut st = 20261211UL
  for trial = 0; trial < 50; trial = trial + 1 {
    let seq : Array[Int32] = []
    let mut cur = trial
    for j = 0; j < 20; j = j + 1 {
      ignore(j)
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      cur += (st % 40UL).to_int()
      seq.push(cur)
    }
    let buf : Array[Byte] = []
    @codec.encode_delta_ints(buf, seq)
    let (decoded, end_pos) = @codec.decode_delta_ints(buf, 0).unwrap()
    assert_eq(decoded, seq)
    assert_eq(end_pos, buf.length())
  }
}

///|
test "invariant: Base64 output length is always multiple of 4 and round-trips all mod-3 lengths" {
  for n = 0; n <= 35; n = n + 1 {
    let raw : Array[Byte] = []
    for i = 0; i < n; i = i + 1 {
      raw.push(((i * 37 + n * 13) & 0xFF).to_byte())
    }
    let b64 = @codec.encode_base64(raw)
    assert_eq(b64.length() % 4, 0)
    let dec = @codec.decode_base64(b64).unwrap()
    assert_eq(dec, raw)
  }
}

///|
test "invariant: UTF-8 codec round-trips 1-byte, 2-byte, 3-byte, and 4-byte Unicode planes" {
  let s = "ASCII + café + Привет + 中文日本語한국어 + 🌙🔍🚀"
  let buf : Array[Byte] = []
  @codec.encode_string(buf, s)
  let (decoded, end_pos) = @codec.decode_string(buf, 0).unwrap()
  assert_eq(decoded, s)
  assert_eq(end_pos, buf.length())
}

///|
test "invariant: MSCH v2 serialization is byte-deterministic regardless of metadata insertion order" {
  let idx1 = @inverted.InvertedIndex::new()
  let m1 : Map[String, String] = Map([])
  m1.set("z_key", "last")
  m1.set("a_key", "first")
  m1.set("m_key", "mid")
  idx1.upsert(
    @inverted.Document::new(
      "doc",
      "Deterministic",
      "Snapshot bytes must be identical.",
      tags=["b", "a"],
      metadata=m1,
    ),
  )

  let idx2 = @inverted.InvertedIndex::new()
  let m2 : Map[String, String] = Map([])
  m2.set("a_key", "first")
  m2.set("m_key", "mid")
  m2.set("z_key", "last")
  idx2.upsert(
    @inverted.Document::new(
      "doc",
      "Deterministic",
      "Snapshot bytes must be identical.",
      tags=["b", "a"],
      metadata=m2,
    ),
  )

  assert_eq(@codec.encode_snapshot(idx1), @codec.encode_snapshot(idx2))
}

///|
test "invariant: flipping any sampled byte inside MSCH v2 payload triggers CRC32 ChecksumMismatch" {
  let idx = @inverted.InvertedIndex::new()
  let vec = @vector.HnswIndex::new()
  let emb = @vector.HashEmbedder::new(dim=16)
  for i = 0; i < 5; i = i + 1 {
    let d = @inverted.Document::new(
      "d\{i}",
      "Doc \{i}",
      "Integrity test payload number \{i} 中文内容.",
    )
    idx.upsert(d)
    vec.upsert(d.id, emb.embed_document(d.title, d.body))
  }
  for qv in [false, true] {
    let bytes = @codec.encode_snapshot(
      idx,
      vectors=Some(vec),
      quantize_vectors=qv,
    )
    // Sample positions across header flags, documents, postings, vectors, and CRC trailer
    let positions = [
      5,
      12,
      bytes.length() / 3,
      bytes.length() / 2,
      bytes.length() - 1,
    ]
    for pos in positions {
      let bad = bytes.copy()
      bad[pos] = (bad[pos].to_int() ^ 0x80).to_byte()
      assert_true(@codec.decode_snapshot(bad) is Err(ChecksumMismatch(..)))
    }
  }
}

///|
test "invariant: JSON export/import round-trips tricky escape characters and empty collections" {
  let m : Map[String, String] = Map([])
  m.set("k\"1", "val\\with\ttab\rand\nnewline")
  let docs = [
    @inverted.Document::new(
      "id/1",
      "\"quoted\"",
      "line1\nline2\\end",
      tags=[],
      metadata=m,
    ),
    @inverted.Document::new("id/2", "", "", tags=["中文", "a\"b"]),
  ]
  let encoded = @codec.export_documents_json(docs)
  let decoded = @codec.import_documents_json(encoded).unwrap()
  assert_eq(decoded, docs)
}
