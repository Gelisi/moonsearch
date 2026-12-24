///|
test "MIPQ snapshot round-trips IVF-PQ8 cells, codebooks, residual codes, and exact ADC search results" {
  let items : Array[(String, Array[Double])] = []
  let mut st = 20261215UL
  for i = 0; i < 120; i = i + 1 {
    let v : Array[Double] = Array::make(16, 0.0)
    for d = 0; d < 16; d = d + 1 {
      st = st ^ (st << 13)
      st = st ^ (st >> 7)
      st = st ^ (st << 17)
      v[d] = (st >> 11).to_double() / 9007199254740992.0 * 2.0 - 1.0
    }
    items.push(("ipq_\{i}", v))
  }
  let orig = @vector.IvfPq8Index::build(
    items,
    config=@vector.IvfPqConfig::new(
      ivf=@vector.IvfConfig::new(
        nlist=8,
        nprobe=2,
        max_iters=12,
        metric=Cosine,
        seed=1234UL,
      ),
      pq=@vector.PqConfig::new(
        m=4,
        ksub=16,
        max_iters=10,
        metric=Cosine,
        seed=77UL,
      ),
    ),
  )
  let bytes = @codec.encode_ivf_pq_snapshot(orig)
  assert_eq(bytes[0], b'\x4D') // 'M'
  assert_eq(bytes[1], b'\x49') // 'I'
  assert_eq(bytes[2], b'\x50') // 'P'
  assert_eq(bytes[3], b'\x51') // 'Q'
  // 120 x 16D f64 raw payload is 15,360 bytes; MIPQ stores only residual codes.
  assert_true(bytes.length() * 2 < 15360)

  let restored = @codec.decode_ivf_pq_snapshot(bytes).unwrap()
  assert_eq(restored.len(), orig.len())
  assert_eq(restored.num_cells(), orig.num_cells())
  assert_eq(restored.config, orig.config)
  assert_eq(restored.quantizer, orig.quantizer)
  assert_eq(restored.centroids, orig.centroids)
  assert_eq(restored.cells, orig.cells)
  assert_eq(restored.ids, orig.ids)
  for qi in [0, 13, 57, 99] {
    let q = items[qi].1
    assert_eq(restored.search(q, k=8, nprobe=2), orig.search(q, k=8, nprobe=2))
  }
}

///|
test "MIPQ decoder rejects bad magic, bad version, truncation, and 1-bit CRC32 corruption" {
  let idx = @vector.IvfPq8Index::build(
    [("a", [1.0, 0.0, 0.0, 0.0]), ("b", [0.0, 1.0, 0.0, 0.0])],
    config=@vector.IvfPqConfig::new(
      ivf=@vector.IvfConfig::new(nlist=2, nprobe=1, metric=L2),
      pq=@vector.PqConfig::new(m=2, ksub=2, metric=L2),
    ),
  )
  let good = @codec.encode_ivf_pq_snapshot(idx)
  assert_true(
    @codec.decode_ivf_pq_snapshot([b'\x4D', b'\x49']) is Err(TruncatedInput),
  )

  let bad_magic = good.copy()
  bad_magic[2] = b'\x58'
  assert_true(@codec.decode_ivf_pq_snapshot(bad_magic) is Err(InvalidMagic))

  let bad_ver = good.copy()
  bad_ver[4] = b'\x07'
  assert_true(
    @codec.decode_ivf_pq_snapshot(bad_ver) is Err(UnsupportedVersion(7)),
  )

  let flipped = good.copy()
  let mid = flipped.length() / 2
  flipped[mid] = (flipped[mid].to_int() ^ 0x04).to_byte()
  assert_true(
    @codec.decode_ivf_pq_snapshot(flipped) is Err(ChecksumMismatch(..)),
  )
  assert_true(
    @codec.decode_ivf_pq_snapshot(good[:good.length() - 1].to_owned())
    is Err(ChecksumMismatch(..) | TruncatedInput | MalformedVarint),
  )
}

///|
test "MIPQ handles empty index and non-divisible dimensions cleanly" {
  let empty = @vector.IvfPq8Index::build([])
  let rest_empty = @codec.decode_ivf_pq_snapshot(
    @codec.encode_ivf_pq_snapshot(empty),
  ).unwrap()
  assert_eq(rest_empty.len(), 0)
  assert_eq(rest_empty.num_cells(), 0)

  let prime = @vector.IvfPq8Index::build(
    [
      ("p1", [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]),
      ("p2", [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0]),
      ("p3", [0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0]),
    ],
    config=@vector.IvfPqConfig::new(
      ivf=@vector.IvfConfig::new(nlist=2, nprobe=2, metric=L2),
      pq=@vector.PqConfig::new(m=3, ksub=2, metric=L2),
    ),
  )
  let rest_prime = @codec.decode_ivf_pq_snapshot(
    @codec.encode_ivf_pq_snapshot(prime),
  ).unwrap()
  assert_eq(rest_prime.quantizer.sub_lens, [3, 2, 2])
  assert_eq(rest_prime.len(), 3)
  let hits = rest_prime.search(
    [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0],
    k=2,
    nprobe=2,
  )
  assert_eq(hits[0].id, "p2")
}
