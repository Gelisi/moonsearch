///|
test "gzip size helper compresses repetitive payloads and round-trips via core gzip" {
  let raw : Array[Byte] = []
  for i = 0; i < 4000; i = i + 1 {
    raw.push((i % 16 + 65).to_byte())
  }
  let gz = @lib.gzip_compress(raw)
  assert_true(@lib.gzip_size(raw) == gz.length())
  assert_true(gz.length() < raw.length())
  let restored = @lib.gzip_decompress(gz)
  assert_eq(restored, raw)
  // Empty payload still returns a valid gzip member size
  assert_true(@lib.gzip_size([]) > 0)
}
