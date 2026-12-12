///|
test "MIVF lossless snapshot round-trips centroids, cell assignments, and exact search results with zero re-clustering" {
  let items : Array[(String, Array[Double])] = []
  let mut st = 20261212UL
  for i = 0; i < 80; i = i + 1 {
    let v : Array[Double] = Array::make(16, 0.0)
    for d = 0; d < 16; d = d + 1 {
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      v[d] = (st >> 11).to_double() / 9007199254740992.0 * 2.0 - 1.0
    }
    items.push(("ivf_\{i}", v))
  }
  let orig = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(
      nlist=8,
      nprobe=3,
      max_iters=15,
      metric=Cosine,
      seed=1234UL,
    ),
  )

  let bytes = @codec.encode_ivf_snapshot(orig, quantize=false)
  assert_eq(bytes[0], b'\x4D') // 'M'
  assert_eq(bytes[1], b'\x49') // 'I'
  assert_eq(bytes[2], b'\x56') // 'V'
  assert_eq(bytes[3], b'\x46') // 'F'

  let restored = @codec.decode_ivf_snapshot(bytes).unwrap()
  assert_eq(restored.len(), orig.len())
  assert_eq(restored.num_cells(), orig.num_cells())
  assert_eq(restored.centroids, orig.centroids)
  assert_eq(restored.config, orig.config)
  assert_eq(restored.search(items[7].1, k=8), orig.search(items[7].1, k=8))
}

///|
test "MIVF SQ8 quantized snapshot shrinks payload significantly while preserving high Recall@10" {
  let items : Array[(String, Array[Double])] = []
  let mut st = 99999UL
  for i = 0; i < 100; i = i + 1 {
    let v : Array[Double] = Array::make(32, 0.0)
    for d = 0; d < 32; d = d + 1 {
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      v[d] = (st >> 11).to_double() / 9007199254740992.0 * 2.0 - 1.0
    }
    items.push(("q_\{i}", v))
  }
  let orig = @vector.IvfIndex::build(
    items,
    config=@vector.IvfConfig::new(nlist=8, nprobe=4, metric=Cosine),
  )

  let full = @codec.encode_ivf_snapshot(orig, quantize=false)
  let compact = @codec.encode_ivf_snapshot(orig, quantize=true)
  // 100 x 32D f64 = 25.6 KB vs SQ8 ~4 KB -> total MIVF snapshot >3x smaller!
  assert_true(compact.length() * 3 < full.length())

  let restored = @codec.decode_ivf_snapshot(compact).unwrap()
  assert_eq(restored.len(), 100)
  let rec = @vector.recall_at_k(
    restored.search(items[12].1, k=10, nprobe=4),
    orig.search(items[12].1, k=10, nprobe=4),
  )
  assert_true(rec >= 0.9)
}

///|
test "MIVF decoder rejects bad magic, bad version, truncation, and 1-bit CRC32 corruption" {
  let ivf = @vector.IvfIndex::build([("a", [1.0, 0.0]), ("b", [0.0, 1.0])])
  let good = @codec.encode_ivf_snapshot(ivf)

  assert_true(
    @codec.decode_ivf_snapshot([b'\x4D', b'\x49']) is Err(TruncatedInput),
  )

  let bad_magic = good.copy()
  bad_magic[1] = b'\x58'
  assert_true(@codec.decode_ivf_snapshot(bad_magic) is Err(InvalidMagic))

  let bad_ver = good.copy()
  bad_ver[4] = b'\x09'
  assert_true(@codec.decode_ivf_snapshot(bad_ver) is Err(UnsupportedVersion(9)))

  let flipped = good.copy()
  flipped[12] = (flipped[12].to_int() ^ 0x01).to_byte()
  assert_true(@codec.decode_ivf_snapshot(flipped) is Err(ChecksumMismatch(..)))
}

///|
test "MIVF snapshot handles empty IVF index and all 4 distance metrics" {
  let empty = @vector.IvfIndex::build([])
  let dec_empty = @codec.decode_ivf_snapshot(@codec.encode_ivf_snapshot(empty)).unwrap()
  assert_eq(dec_empty.len(), 0)

  for
    metric in [
      @vector.Metric::Cosine,
      @vector.Metric::Dot,
      @vector.Metric::L2,
      @vector.Metric::L1,
    ] {
    let idx = @vector.IvfIndex::build(
      [("x", [1.0, 2.0, 3.0]), ("y", [3.0, 1.0, 0.0])],
      config=@vector.IvfConfig::new(nlist=2, nprobe=2, metric~),
    )
    let dec = @codec.decode_ivf_snapshot(@codec.encode_ivf_snapshot(idx)).unwrap()
    assert_eq(dec.config.metric, metric)
    assert_eq(dec.search([1.0, 2.0, 3.0], k=1)[0].id, "x")
  }
}
