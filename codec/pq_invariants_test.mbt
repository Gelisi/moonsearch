///|
test "mpq8 invariant: deterministic byte-exact re-encoding across decode/encode cycles" {
  let items : Array[(String, Array[Double])] = []
  for i = 0; i < 16; i = i + 1 {
    let v = Array::make(12, 0.0)
    v[i % 12] = 1.0
    v[(i + 2) % 12] = 0.5
    items.push(("doc_\{i}", v))
  }
  let pq = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=4, ksub=8, metric=Cosine, seed=123UL),
  )
  let bytes1 = @codec.encode_pq_snapshot(pq)
  let bytes2 = @codec.encode_pq_snapshot(pq)
  assert_eq(bytes1, bytes2)

  let restored = @codec.decode_pq_snapshot(bytes1).unwrap()
  let reencoded = @codec.encode_pq_snapshot(restored)
  assert_eq(reencoded, bytes1)
}

///|
test "mpq8 invariant: preserves all four Metric variants and CJK/UTF-8 IDs" {
  let items = [
    ("中文文档_甲", [1.0, 0.0, 0.0, 0.0]),
    ("中文文档_乙", [0.0, 1.0, 0.0, 0.0]),
    ("emoji_🚀", [0.0, 0.0, 1.0, 0.0]),
  ]
  for
    metric in [
      @vector.Metric::Cosine,
      @vector.Metric::Dot,
      @vector.Metric::L2,
      @vector.Metric::L1,
    ] {
    let pq = @vector.PqIndex::build(
      items,
      config=@vector.PqConfig::new(m=2, ksub=3, metric~),
    )
    let bytes = @codec.encode_pq_snapshot(pq)
    let rest = @codec.decode_pq_snapshot(bytes).unwrap()
    assert_eq(rest.config.metric, metric)
    assert_eq(rest.ids, pq.ids)
    assert_eq(
      rest.search([0.0, 0.0, 1.0, 0.0], k=3),
      pq.search([0.0, 0.0, 1.0, 0.0], k=3),
    )
  }
}

///|
test "mpq8 invariant: truncated snapshots at any prefix boundary are cleanly rejected" {
  let pq = @vector.PqIndex::build(
    [("x", [1.0, 2.0, 3.0, 4.0]), ("y", [4.0, 3.0, 2.0, 1.0])],
    config=@vector.PqConfig::new(m=2, ksub=2, metric=L2),
  )
  let full = @codec.encode_pq_snapshot(pq)
  let cuts = [0, 3, 5, 12, full.length() / 2, full.length() - 1]
  for cut in cuts {
    let prefix : Array[Byte] = []
    for i = 0; i < cut; i = i + 1 {
      prefix.push(full[i])
    }
    assert_true(@codec.decode_pq_snapshot(prefix) is Err(_))
  }
}

///|
test "codec invariant: MSCH, MIVF, and MPQ8 binary formats have mutually disjoint magic headers" {
  let pq = @vector.PqIndex::build(
    [("a", [1.0, 0.0, 0.0, 0.0]), ("b", [0.0, 1.0, 0.0, 0.0])],
    config=@vector.PqConfig::new(m=2, ksub=2),
  )
  let ivf = @vector.IvfIndex::build(
    [("a", [1.0, 0.0, 0.0, 0.0]), ("b", [0.0, 1.0, 0.0, 0.0])],
    config=@vector.IvfConfig::new(nlist=2, nprobe=2),
  )
  let idx = @inverted.InvertedIndex::new()
  idx.upsert(@inverted.Document::new("a", "Title", "Body"))

  let b_pq = @codec.encode_pq_snapshot(pq)
  let b_ivf = @codec.encode_ivf_snapshot(ivf)
  let b_msch = @codec.encode_snapshot(idx)

  // Cross-decoding across formats must fail with InvalidMagic
  assert_true(@codec.decode_snapshot(b_pq) is Err(InvalidMagic))
  assert_true(@codec.decode_ivf_snapshot(b_pq) is Err(InvalidMagic))
  assert_true(@codec.decode_pq_snapshot(b_ivf) is Err(InvalidMagic))
  assert_true(@codec.decode_pq_snapshot(b_msch) is Err(InvalidMagic))
}
