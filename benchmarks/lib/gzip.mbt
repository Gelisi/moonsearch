///|
fn as_bytes_view(bytes : Array[Byte]) -> BytesView {
  Bytes::from_array(bytes[:]).clamped_view()
}

///|
/// Return the gzip-compressed byte size of `bytes` using MoonBit core's pure
/// MoonBit RFC 1952 gzip encoder. Used by benchmarks to report raw + gzip sizes.
pub fn gzip_size(bytes : Array[Byte]) -> Int32 {
  let compressed = @gzip.compress(as_bytes_view(bytes))
  compressed.length()
}

///|
/// Compress `bytes` with gzip and return the compressed bytes (for round-trip tests).
pub fn gzip_compress(bytes : Array[Byte]) -> Array[Byte] {
  let compressed = @gzip.compress(as_bytes_view(bytes))
  compressed.to_array()
}

///|
/// Decompress gzip bytes produced by `gzip_compress` (for round-trip tests).
pub fn gzip_decompress(bytes : Array[Byte]) -> Array[Byte] raise {
  @gzip.decompress(as_bytes_view(bytes)).to_array()
}
