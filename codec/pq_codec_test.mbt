///|
test "MPQ8 snapshot round-trips codebooks, compact codes, and exact ADC search results with zero retraining" {
  let items : Array[(String, Array[Double])] = []
  let mut st = 20261214UL
  for i = 0; i < 120; i = i + 1 {
    let v : Array[Double] = Array::make(32, 0.0)
    for d = 0; d < 32; d = d + 1 {
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      v[d] = (st >> 11).to_double() / 9007199254740992.0 * 2.0 - 1.0
    }
    items.push(("item_\{i}", v))
  }
  let orig = @vector.PqIndex::build(
    items,
    config=@vector.PqConfig::new(m=8, ksub=16, metric=Cosine, seed=77UL),
  )

  let bytes = @codec.encode_pq_snapshot(orig)
  assert_eq(bytes[0], b'\x4D') // 'M'
  assert_eq(bytes[1], b'\x50') // 'P'
  assert_eq(bytes[2], b'\x51') // 'Q'
  assert_eq(bytes[3], b'\x38') // '8'

  // Raw 120 x 32D f64 = 30,720 bytes; full MPQ8 snapshot (incl. codebooks + IDs + CRC32) must be >4x smaller!
  assert_true(bytes.length() * 4 < 30720)

  let restored = @codec.decode_pq_snapshot(bytes).unwrap()
  assert_eq(restored.len(), orig.len())
  assert_eq(restored.config, orig.config)
  assert_eq(restored.quantizer, orig.quantizer)
  assert_eq(restored.search(items[9].1, k=10), orig.search(items[9].1, k=10))
}

///|
test "MPQ8 decoder rejects bad magic, bad version, truncation, and 1-bit CRC32 corruption" {
  let pq = @vector.PqIndex::build(
    [("a", [1.0, 0.0, 0.0, 0.0]), ("b", [0.0, 1.0, 0.0, 0.0])],
    config=@vector.PqConfig::new(m=2, ksub=2),
  )
  let good = @codec.encode_pq_snapshot(pq)
  assert_true(
    @codec.decode_pq_snapshot([b'\x4D', b'\x50']) is Err(TruncatedInput),
  )

  let bad_magic = good.copy()
  bad_magic[3] = b'\x39'
  assert_true(@codec.decode_pq_snapshot(bad_magic) is Err(InvalidMagic))

  let bad_ver = good.copy()
  bad_ver[4] = b'\x07'
  assert_true(@codec.decode_pq_snapshot(bad_ver) is Err(UnsupportedVersion(7)))

  let flipped = good.copy()
  flipped[10] = (flipped[10].to_int() ^ 0x04).to_byte()
  assert_true(@codec.decode_pq_snapshot(flipped) is Err(ChecksumMismatch(..)))
}

///|
test "MPQ8 handles empty index and non-divisible dimensions cleanly" {
  let empty = @vector.PqIndex::build([])
  let rest_empty = @codec.decode_pq_snapshot(@codec.encode_pq_snapshot(empty)).unwrap()
  assert_eq(rest_empty.len(), 0)

  let prime = @vector.PqIndex::build(
    [
      ("p1", [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]),
      ("p2", [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0]),
    ],
    config=@vector.PqConfig::new(m=3, ksub=2, metric=L2),
  )
  let rest_prime = @codec.decode_pq_snapshot(@codec.encode_pq_snapshot(prime)).unwrap()
  assert_eq(rest_prime.quantizer.sub_lens, [3, 2, 2])
  assert_eq(
    rest_prime.search([0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0], k=1)[0].id,
    "p2",
  )
}
