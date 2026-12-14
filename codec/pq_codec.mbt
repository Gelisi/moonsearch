///|
/// Binary format version for standalone Product-Quantized snapshots (Magic header: `"MPQ8"` + version `1`).
pub let pq_snapshot_version : Int32 = 1

///|
/// Serialize a trained `PqIndex` (config, subspace codebooks, IDs, and compact
/// `m`-byte PQ8 codes per vector) into a CRC32-verified `"MPQ8"` binary snapshot
/// for zero-retraining cold-start restore.
pub fn encode_pq_snapshot(pq : @vector.PqIndex) -> Array[Byte] {
  let buf : Array[Byte] = []
  // Magic header: "MPQ8"
  buf.push(b'\x4D')
  buf.push(b'\x50')
  buf.push(b'\x51')
  buf.push(b'\x38')
  buf.push(pq_snapshot_version.to_byte())
  buf.push(b'\x00') // reserved flags

  // Config & geometry
  buf.push(metric_to_byte(pq.config.metric))
  encode_varint(buf, pq.config.m.to_uint64())
  encode_varint(buf, pq.config.ksub.to_uint64())
  encode_varint(buf, pq.config.max_iters.to_uint64())
  encode_varint(buf, pq.config.seed)
  encode_varint(buf, pq.quantizer.dim.to_uint64())
  encode_varint(buf, pq.quantizer.m.to_uint64())
  encode_varint(buf, pq.ids.length().to_uint64())

  // Subspace codebooks
  for s = 0; s < pq.quantizer.m; s = s + 1 {
    let cb = pq.quantizer.codebooks[s]
    let slen = pq.quantizer.sub_lens[s]
    encode_varint(buf, cb.length().to_uint64())
    for cent in cb {
      for d = 0; d < slen; d = d + 1 {
        let val = if d < cent.length() { cent[d] } else { 0.0 }
        encode_f64_le(buf, val)
      }
    }
  }

  // Vector IDs + compact m-byte PQ8 codes
  for i = 0; i < pq.ids.length(); i = i + 1 {
    encode_string(buf, pq.ids[i])
    let code = pq.codes[i]
    for s = 0; s < pq.quantizer.m; s = s + 1 {
      buf.push(if s < code.length() { code[s] } else { b'\x00' })
    }
  }

  let checksum = crc32(buf)
  encode_u32_le(buf, checksum)
  buf
}

///|
/// Verify CRC32 checksum, magic header, and format version, then restore a
/// `PqIndex` directly from an `"MPQ8"` binary snapshot with zero retraining.
pub fn decode_pq_snapshot(
  bytes : Array[Byte],
) -> Result[@vector.PqIndex, CodecError] {
  if bytes.length() < 11 {
    return Err(TruncatedInput)
  }
  if bytes[0] != b'\x4D' ||
    bytes[1] != b'\x50' ||
    bytes[2] != b'\x51' ||
    bytes[3] != b'\x38' {
    return Err(InvalidMagic)
  }
  let ver = bytes[4].to_int()
  if ver != pq_snapshot_version {
    return Err(UnsupportedVersion(ver))
  }

  let payload_end = bytes.length() - 4
  let expected_crc = match decode_u32_le(bytes, payload_end) {
    Ok((c, _)) => c
    Err(e) => return Err(e)
  }
  let actual_crc = crc32(bytes, start=0, end=payload_end)
  if expected_crc != actual_crc {
    return Err(ChecksumMismatch(expected=expected_crc, actual=actual_crc))
  }

  let metric = match byte_to_metric(bytes[6]) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let (cfg_m_u, p1) = match decode_varint(bytes, 7) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (ksub_u, p2) = match decode_varint(bytes, p1) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (max_iters_u, p3) = match decode_varint(bytes, p2) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (seed, p4) = match decode_varint(bytes, p3) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (dim_u, p5) = match decode_varint(bytes, p4) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (eff_m_u, p6) = match decode_varint(bytes, p5) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (num_vecs_u, p7) = match decode_varint(bytes, p6) {
    Ok(v) => v
    Err(e) => return Err(e)
  }

  let dim = dim_u.to_int()
  let eff_m = eff_m_u.to_int()
  let num_vecs = num_vecs_u.to_int()
  let mut pos = p7

  let base = if eff_m > 0 { dim / eff_m } else { 0 }
  let rem = if eff_m > 0 { dim % eff_m } else { 0 }

  let codebooks : Array[Array[Array[Double]]] = []
  for s = 0; s < eff_m; s = s + 1 {
    let slen = if s < rem { base + 1 } else { base }
    let (k_u, next_p) = match decode_varint(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    pos = next_p
    let k = k_u.to_int()
    let cb : Array[Array[Double]] = []
    for ci = 0; ci < k; ci = ci + 1 {
      ignore(ci)
      let cent : Array[Double] = Array::make(slen, 0.0)
      for d = 0; d < slen; d = d + 1 {
        let (f, fp) = match decode_f64_le(bytes, pos) {
          Ok(v) => v
          Err(e) => return Err(e)
        }
        cent[d] = f
        pos = fp
      }
      cb.push(cent)
    }
    codebooks.push(cb)
  }

  let ids : Array[String] = []
  let codes : Array[Array[Byte]] = []
  for vi = 0; vi < num_vecs; vi = vi + 1 {
    ignore(vi)
    let (id, next_p) = match decode_string(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if next_p + eff_m > payload_end {
      return Err(TruncatedInput)
    }
    let code : Array[Byte] = Array::make(eff_m, b'\x00')
    for s = 0; s < eff_m; s = s + 1 {
      code[s] = bytes[next_p + s]
    }
    ids.push(id)
    codes.push(code)
    pos = next_p + eff_m
  }

  let config = @vector.PqConfig::new(
    m=cfg_m_u.to_int(),
    ksub=ksub_u.to_int(),
    max_iters=max_iters_u.to_int(),
    metric~,
    seed~,
  )
  let quantizer = @vector.PqQuantizer::from_parts(dim, codebooks)
  Ok(@vector.PqIndex::from_parts(config, quantizer, ids, codes))
}
