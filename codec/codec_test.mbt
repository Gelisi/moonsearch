///|
test "varint round-trip across 1-byte to 9-byte boundaries" {
  let vals : Array[UInt64] = [
    0UL, 1UL, 127UL, 128UL, 255UL, 16383UL, 16384UL, 2097151UL, 4294967295UL, 9007199254740991UL,
  ]
  let buf : Array[Byte] = []
  for v in vals {
    @codec.encode_varint(buf, v)
  }
  let mut pos = 0
  for expected in vals {
    match @codec.decode_varint(buf, pos) {
      Ok((got, next_p)) => {
        assert_eq(got, expected)
        pos = next_p
      }
      Err(_) => fail("varint decode failed")
    }
  }
  assert_eq(pos, buf.length())
}

///|
test "delta + varint compresses sorted integer lists and round-trips losslessly" {
  let seq : Array[Int32] = []
  for i = 0; i < 200; i = i + 1 {
    seq.push(i * 3 + 1)
  }
  let buf : Array[Byte] = []
  @codec.encode_delta_ints(buf, seq)
  // Uncompressed 200 x 4 bytes = 800 bytes; delta+varint uses ~202 bytes (~4x smaller!)
  assert_true(buf.length() < 220)
  match @codec.decode_delta_ints(buf, 0) {
    Ok((decoded, next_p)) => {
      assert_eq(decoded, seq)
      assert_eq(next_p, buf.length())
    }
    Err(_) => fail("delta decode failed")
  }
}

///|
test "utf-8 string codec round-trips ASCII, CJK, emoji, and empty strings" {
  let samples = [
    "", "hello world", "纯 MoonBit 混合搜索引擎", "日本語テスト 한국어",
    "Rocket 🚀 Moon 🌙 Search 🔍",
  ]
  let buf : Array[Byte] = []
  for s in samples {
    @codec.encode_string(buf, s)
  }
  let mut pos = 0
  for expected in samples {
    match @codec.decode_string(buf, pos) {
      Ok((got, next_p)) => {
        assert_eq(got, expected)
        pos = next_p
      }
      Err(_) => fail("string decode failed")
    }
  }
  assert_eq(pos, buf.length())
}

///|
test "crc32 matches standard IEEE 802.3 check value for '123456789'" {
  let input : Array[Byte] = []
  for c in "123456789" {
    input.push(c.to_int().to_byte())
  }
  assert_eq(@codec.crc32(input), 0xCBF43926U)
}

///|
test "base64 matches RFC 4648 test vectors and rejects malformed inputs" {
  let vectors = [
    ("", ""),
    ("f", "Zg=="),
    ("fo", "Zm8="),
    ("foo", "Zm9v"),
    ("foob", "Zm9vYg=="),
    ("fooba", "Zm9vYmE="),
    ("foobar", "Zm9vYmFy"),
  ]
  for pair in vectors {
    let bytes : Array[Byte] = []
    for c in pair.0 {
      bytes.push(c.to_int().to_byte())
    }
    let enc = @codec.encode_base64(bytes)
    assert_eq(enc, pair.1)
    match @codec.decode_base64(enc) {
      Ok(dec) => assert_eq(dec, bytes)
      Err(_) => fail("base64 decode failed")
    }
  }

  assert_true(@codec.decode_base64("abc") is Err(MalformedBase64))
  assert_true(@codec.decode_base64("a=aa") is Err(MalformedBase64))
  assert_true(@codec.decode_base64("@@@@") is Err(MalformedBase64))
}

///|
test "f64 little-endian round-trip preserves negative, zero, and fractional IEEE-754 values" {
  let nums = [0.0, 1.0, -1.0, 3.141592653589793, -1.0e-12, 1.23456789e15]
  let buf : Array[Byte] = []
  for x in nums {
    @codec.encode_f64_le(buf, x)
  }
  let mut pos = 0
  for expected in nums {
    match @codec.decode_f64_le(buf, pos) {
      Ok((got, next_p)) => {
        assert_eq(got, expected)
        pos = next_p
      }
      Err(_) => fail("f64 decode failed")
    }
  }
}

///|
test "binary MSCH snapshot round-trips documents + vectors + postings compression" {
  let idx = @inverted.InvertedIndex::new()
  let vec = @vector.HnswIndex::new()
  let emb = @vector.HashEmbedder::new(dim=32)

  let m1 : Map[String, String] = Map([])
  m1.set("lang", "en")
  m1.set("year", "2026")
  let d1 = @inverted.Document::new(
    "d1",
    "MoonSearch Binary Snapshot",
    "LEB128 varint and delta posting compression with CRC32 integrity verification.",
    tags=["codec", "wasm"],
    metadata=m1,
  )
  let m2 : Map[String, String] = Map([])
  m2.set("lang", "zh")
  let d2 = @inverted.Document::new(
    "d2",
    "纯 MoonBit 离线快照持久化",
    "支持倒排索引与向量表的二进制压缩序列化与瞬时恢复。",
    tags=["中文", "持久化"],
    metadata=m2,
  )

  idx.upsert(d1)
  idx.upsert(d2)
  vec.upsert(d1.id, emb.embed_document(d1.title, d1.body, tags=d1.tags))
  vec.upsert(d2.id, emb.embed_document(d2.title, d2.body, tags=d2.tags))

  let bytes = @codec.encode_snapshot(idx, vectors=Some(vec))
  assert_true(bytes.length() > 20)
  // Check magic header "MSCH"
  assert_eq(bytes[0], b'\x4D')
  assert_eq(bytes[1], b'\x53')
  assert_eq(bytes[2], b'\x43')
  assert_eq(bytes[3], b'\x48')

  // Verify genuine posting compression ratio > 2.0x vs fixed 32-bit postings
  let ratio = @codec.posting_compression_ratio(idx)
  assert_true(ratio > 2.0)

  match @codec.decode_snapshot(bytes) {
    Ok(snap) => {
      assert_eq(snap.documents.length(), 2)
      assert_eq(snap.documents[0], d1)
      assert_eq(snap.documents[1], d2)
      assert_eq(snap.vectors.length(), 2)
      assert_eq(snap.vectors[0].1.length(), 32)
      assert_true(snap.vocab_count > 10)
      assert_true(snap.posting_bytes > 0)
    }
    Err(_) => fail("snapshot decode failed")
  }
}

///|
test "binary snapshot detects bad magic, bad version, truncation, and 1-bit corruption" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("k1", "Title", "Body content here"))
  let good = @codec.encode_snapshot(idx)

  // Truncated
  assert_true(@codec.decode_snapshot([b'\x4D', b'\x53']) is Err(TruncatedInput))

  // Bad magic
  let bad_magic = good.copy()
  bad_magic[0] = b'\x58'
  assert_true(@codec.decode_snapshot(bad_magic) is Err(InvalidMagic))

  // Unsupported version
  let bad_ver = good.copy()
  bad_ver[4] = b'\x63'
  assert_true(@codec.decode_snapshot(bad_ver) is Err(UnsupportedVersion(99)))

  // Single-bit flip anywhere in payload triggers ChecksumMismatch
  let flipped = good.copy()
  flipped[10] = (flipped[10].to_int() ^ 0x01).to_byte()
  assert_true(@codec.decode_snapshot(flipped) is Err(ChecksumMismatch(..)))
}

///|
test "json export/import round-trips bilingual docs with quotes, escapes, tags, and metadata" {
  let m : Map[String, String] = Map([])
  m.set("source", "web \"alpha\"\nline2")
  m.set("lang", "zh")
  let docs = [
    @inverted.Document::new(
      "doc-1",
      "Quote \"Test\" \\ Path",
      "Line1\nLine2\t中文内容 🚀",
      tags=["tag1", "中文标签"],
      metadata=m,
    ),
    @inverted.Document::new("doc-2", "Empty Meta", "Simple body"),
  ]

  let json = @codec.export_documents_json(docs)
  match @codec.import_documents_json(json) {
    Ok(restored) => {
      assert_eq(restored.length(), 2)
      assert_eq(restored[0], docs[0])
      assert_eq(restored[1], docs[1])
    }
    Err(_) => fail("json import failed")
  }

  // Empty array & malformed JSON checks
  assert_eq(@codec.import_documents_json("  [ ]  "), Ok([]))
  assert_true(
    @codec.import_documents_json("{not array}") is Err(MalformedJson(_)),
  )
  assert_true(
    @codec.import_documents_json("[{\"title\":\"missing id\"}]")
    is Err(MalformedJson(_)),
  )
  assert_true(
    @codec.import_documents_json("[{\"id\":\"a\"}] trailing")
    is Err(MalformedJson(_)),
  )
}

///|
test "varint and utf-8 decoders reject truncated and invalid byte sequences" {
  // Unterminated varint continuation bit
  assert_true(
    @codec.decode_varint([b'\x80', b'\x80'], 0) is Err(TruncatedInput),
  )
  // Overlong (>10 bytes) varint
  let overlong : Array[Byte] = [
    b'\x81', b'\x81', b'\x81', b'\x81', b'\x81', b'\x81', b'\x81', b'\x81', b'\x81',
    b'\x81', b'\x01',
  ]
  assert_true(@codec.decode_varint(overlong, 0) is Err(MalformedVarint))

  // Invalid UTF-8 lead byte 0xFF
  assert_true(@codec.decode_string([b'\x01', b'\xFF'], 0) is Err(MalformedUtf8))
  // Truncated 3-byte UTF-8 sequence
  assert_true(
    @codec.decode_string([b'\x02', b'\xE4', b'\xB8'], 0) is Err(MalformedUtf8),
  )
}

///|
test "empty index binary snapshot round-trips cleanly" {
  let empty = @inverted.InvertedIndex::new()
  let bytes = @codec.encode_snapshot(empty)
  match @codec.decode_snapshot(bytes) {
    Ok(snap) => {
      assert_eq(snap.documents.length(), 0)
      assert_eq(snap.vectors.length(), 0)
      assert_eq(snap.vocab_count, 0)
    }
    Err(_) => fail("empty snapshot failed")
  }
}

///|
test "json decoder supports \\uXXXX unicode escapes and control escapes" {
  let raw = "[{\"id\":\"u1\",\"title\":\"\\u4e2d\\u6587\",\"body\":\"a\\nb\\tc\\r\\u0021\"}]"
  match @codec.import_documents_json(raw) {
    Ok(docs) => {
      assert_eq(docs.length(), 1)
      assert_eq(docs[0].title, "中文")
      assert_eq(docs[0].body, "a\nb\tc\r!")
    }
    Err(_) => fail("unicode json import failed")
  }
}

///|
test "MSCH v2 snapshot decodes and verifies full Varint+Delta posting lists" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "p1", "MoonBit Search", "MoonBit search supports phrase search and delta postings.",
    ),
  )
  idx.upsert(
    @inverted.Document::new(
      "p2", "Vector Index", "MoonBit HNSW vector index search.",
    ),
  )
  let bytes = @codec.encode_snapshot(idx)
  match @codec.decode_snapshot(bytes) {
    Ok(snap) => {
      assert_eq(snap.version, 2)
      assert_false(snap.vectors_quantized)
      assert_eq(snap.postings.length(), snap.vocab_count)
      let mut saw_moonbit = false
      for entry in snap.postings {
        if entry.term == "moonbit" {
          saw_moonbit = true
          assert_eq(entry.postings.length(), 2)
          assert_eq(entry.postings[0].doc_index, 0)
          assert_eq(entry.postings[1].doc_index, 1)
          assert_true(entry.postings[0].title_tf >= 1)
          assert_true(entry.postings[0].positions.length() >= 1)
        }
      }
      assert_true(saw_moonbit)
    }
    Err(_) => fail("expected MSCH v2 posting decode to succeed")
  }
}

///|
test "MSCH v2 SQ8 quantized vector snapshot dramatically shrinks payload while preserving nearest neighbors" {
  let idx = @inverted.InvertedIndex::new()
  let vec = @vector.HnswIndex::new()
  let emb = @vector.HashEmbedder::new(dim=128)
  for i = 0; i < 30; i = i + 1 {
    let title = "Document Topic \{i % 5} Entry \{i}"
    let body = "MoonSearch embedded hybrid retrieval and vector quantization benchmark item \{i}."
    let doc = @inverted.Document::new("doc_\{i}", title, body)
    idx.upsert(doc)
    vec.upsert(doc.id, emb.embed_document(title, body))
  }

  let lossless = @codec.encode_snapshot(
    idx,
    vectors=Some(vec),
    quantize_vectors=false,
  )
  let compact = @codec.encode_snapshot(
    idx,
    vectors=Some(vec),
    quantize_vectors=true,
  )

  // 30 x 128D f64 = 30.7 KB vs SQ8 ~5.9 KB -> total snapshot must be >2.5x smaller
  assert_true(compact.length() * 2 < lossless.length())

  match @codec.decode_snapshot(compact) {
    Ok(snap) => {
      assert_eq(snap.version, 2)
      assert_true(snap.vectors_quantized)
      assert_eq(snap.documents.length(), 30)
      assert_eq(snap.vectors.length(), 30)
      assert_eq(snap.vectors[0].1.length(), 128)
      // Verify dequantized vector maintains very high cosine similarity (> 0.99) with original
      let orig = vec.get_vector(snap.vectors[0].0).unwrap_or([])
      let sim = @vector.cosine_similarity(orig, snap.vectors[0].1)
      assert_true(sim > 0.99)
    }
    Err(_) => fail("expected SQ8 v2 snapshot decode to succeed")
  }
}

///|
test "MSCH decoder remains backward-compatible with v1 snapshots and rejects truncated postings" {
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(
    @inverted.Document::new(
      "v1doc", "Legacy V1", "Backward compatible payload.",
    ),
  )
  // Craft a valid v1 header by patching version byte to 1 and recomputing CRC32
  let raw = @codec.encode_snapshot(idx)
  let v1 : Array[Byte] = []
  for i = 0; i < raw.length() - 4; i = i + 1 {
    v1.push(raw[i])
  }
  v1[4] = b'\x01'
  let crc = @codec.crc32(v1)
  @codec.encode_u32_le(v1, crc)

  match @codec.decode_snapshot(v1) {
    Ok(snap) => {
      assert_eq(snap.version, 1)
      assert_false(snap.vectors_quantized)
      assert_eq(snap.documents.length(), 1)
      assert_eq(snap.documents[0].id, "v1doc")
    }
    Err(_) => fail("expected v1 backward-compatible decode")
  }

  // Corrupted/truncated posting buffer fails decode_compressed_postings cleanly
  assert_true(
    @codec.decode_compressed_postings([b'\x02', b'\x03', b'\x61'])
    is Err(TruncatedInput),
  )
}
