///|
/// Binary format version for joint IVF-PQ8 snapshots (Magic header: `"MIPQ"` + version `1`).
pub let ivf_pq_snapshot_version : Int32 = 1

///|
/// Serialize an `IvfPq8Index` (IVF config, PQ8 config, coarse centroids,
/// Varint+Delta cell posting lists, trained residual codebooks, IDs, and
/// compact `m`-byte residual codes) into a CRC32-verified `"MIPQ"` snapshot
/// for zero-retraining cold-start restore.
pub fn encode_ivf_pq_snapshot(ivf_pq : @vector.IvfPq8Index) -> Array[Byte] {
  let buf : Array[Byte] = []
  // Magic header: "MIPQ"
  buf.push(b'\x4D')
  buf.push(b'\x49')
  buf.push(b'\x50')
  buf.push(b'\x51')
  buf.push(ivf_pq_snapshot_version.to_byte())
  buf.push(b'\x00') // reserved flags

  // IVF coarse index config
  buf.push(metric_to_byte(ivf_pq.config.ivf.metric))
  encode_varint(buf, ivf_pq.config.ivf.nlist.to_uint64())
  encode_varint(buf, ivf_pq.config.ivf.nprobe.to_uint64())
  encode_varint(buf, ivf_pq.config.ivf.max_iters.to_uint64())
  encode_varint(buf, ivf_pq.config.ivf.seed)

  // Residual PQ8 config
  buf.push(metric_to_byte(ivf_pq.config.pq.metric))
  encode_varint(buf, ivf_pq.config.pq.m.to_uint64())
  encode_varint(buf, ivf_pq.config.pq.ksub.to_uint64())
  encode_varint(buf, ivf_pq.config.pq.max_iters.to_uint64())
  encode_varint(buf, ivf_pq.config.pq.seed)

  // Geometry
  encode_varint(buf, ivf_pq.dim.to_uint64())
  encode_varint(buf, ivf_pq.centroids.length().to_uint64())
  encode_varint(buf, ivf_pq.quantizer.m.to_uint64())
  encode_varint(buf, ivf_pq.ids.length().to_uint64())

  // Coarse centroids (full f64 precision for exact cell routing)
  for centroid in ivf_pq.centroids {
    let mut d = 0
    while d < ivf_pq.dim {
      let val = if d < centroid.length() { centroid[d] } else { 0.0 }
      encode_f64_le(buf, val)
      d += 1
    }
  }

  // Coarse cell posting lists (sorted + Varint+Delta compressed)
  for cell in ivf_pq.cells {
    let sorted = cell.copy()
    sorted.sort_by(fn(a, b) { a - b })
    encode_delta_ints(buf, sorted)
  }

  // Residual subspace codebooks
  let mut s = 0
  while s < ivf_pq.quantizer.m {
    let cb = ivf_pq.quantizer.codebooks[s]
    let slen = ivf_pq.quantizer.sub_lens[s]
    encode_varint(buf, cb.length().to_uint64())
    for cent in cb {
      let mut d = 0
      while d < slen {
        let val = if d < cent.length() { cent[d] } else { 0.0 }
        encode_f64_le(buf, val)
        d += 1
      }
    }
    s += 1
  }

  // IDs + compact m-byte residual PQ8 codes
  let mut vi = 0
  while vi < ivf_pq.ids.length() {
    encode_string(buf, ivf_pq.ids[vi])
    let code = ivf_pq.codes[vi]
    let mut s = 0
    while s < ivf_pq.quantizer.m {
      buf.push(if s < code.length() { code[s] } else { b'\x00' })
      s += 1
    }
    vi += 1
  }

  let checksum = crc32(buf)
  encode_u32_le(buf, checksum)
  buf
}

///|
fn ivf_pq_decode_varint(
  bytes : Array[Byte],
  pos : Int32,
) -> Result[(UInt64, Int32), CodecError] {
  decode_varint(bytes, pos)
}

///|
/// Verify CRC32 checksum, magic header, version, and payload bounds, then
/// restore an `IvfPq8Index` directly from an `"MIPQ"` snapshot with zero
/// K-Means++ retraining or coarse re-clustering.
pub fn decode_ivf_pq_snapshot(
  bytes : Array[Byte],
) -> Result[@vector.IvfPq8Index, CodecError] {
  if bytes.length() < 12 {
    return Err(TruncatedInput)
  }
  if bytes[0] != b'\x4D' ||
    bytes[1] != b'\x49' ||
    bytes[2] != b'\x50' ||
    bytes[3] != b'\x51' {
    return Err(InvalidMagic)
  }
  let ver = bytes[4].to_int()
  if ver != ivf_pq_snapshot_version {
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

  let mut pos = 6
  let ivf_metric = match byte_to_metric(bytes[pos]) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  pos += 1
  let (nlist_u, p1) = match ivf_pq_decode_varint(bytes, pos) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (nprobe_u, p2) = match ivf_pq_decode_varint(bytes, p1) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (ivf_iters_u, p3) = match ivf_pq_decode_varint(bytes, p2) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (ivf_seed, p4) = match ivf_pq_decode_varint(bytes, p3) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  pos = p4
  if pos >= payload_end {
    return Err(TruncatedInput)
  }
  let pq_metric = match byte_to_metric(bytes[pos]) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  pos += 1
  let (pq_m_u, q1) = match ivf_pq_decode_varint(bytes, pos) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (pq_ksub_u, q2) = match ivf_pq_decode_varint(bytes, q1) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (pq_iters_u, q3) = match ivf_pq_decode_varint(bytes, q2) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (pq_seed, q4) = match ivf_pq_decode_varint(bytes, q3) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (dim_u, g1) = match ivf_pq_decode_varint(bytes, q4) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (num_cells_u, g2) = match ivf_pq_decode_varint(bytes, g1) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (pq_eff_m_u, g3) = match ivf_pq_decode_varint(bytes, g2) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (num_vecs_u, g4) = match ivf_pq_decode_varint(bytes, g3) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  pos = g4

  let dim = dim_u.to_int()
  let num_cells = num_cells_u.to_int()
  let pq_eff_m = pq_eff_m_u.to_int()
  let num_vecs = num_vecs_u.to_int()
  if dim < 0 ||
    dim > 65536 ||
    num_cells < 0 ||
    num_cells > 1000000 ||
    pq_eff_m < 0 ||
    pq_eff_m > 256 ||
    num_vecs < 0 ||
    num_vecs > 10000000 {
    return Err(TruncatedInput)
  }

  let centroids : Array[Array[Double]] = []
  let mut c = 0
  while c < num_cells {
    let centroid : Array[Double] = Array::make(dim, 0.0)
    let mut d = 0
    while d < dim {
      let (f, next_p) = match decode_f64_le(bytes, pos) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      if next_p > payload_end {
        return Err(TruncatedInput)
      }
      centroid[d] = f
      pos = next_p
      d += 1
    }
    centroids.push(centroid)
    c += 1
  }

  let cells : Array[Array[Int32]] = []
  let mut c = 0
  while c < num_cells {
    let (slots, next_p) = match decode_delta_ints(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if next_p > payload_end {
      return Err(TruncatedInput)
    }
    cells.push(slots)
    pos = next_p
    c += 1
  }

  let base = if pq_eff_m > 0 { dim / pq_eff_m } else { 0 }
  let rem = if pq_eff_m > 0 { dim % pq_eff_m } else { 0 }
  let codebooks : Array[Array[Array[Double]]] = []
  let mut s = 0
  while s < pq_eff_m {
    let slen = if s < rem { base + 1 } else { base }
    let (k_u, kp) = match ivf_pq_decode_varint(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if kp > payload_end {
      return Err(TruncatedInput)
    }
    pos = kp
    let k = k_u.to_int()
    if k < 0 || k > 256 {
      return Err(TruncatedInput)
    }
    let cb : Array[Array[Double]] = []
    let mut ci = 0
    while ci < k {
      let cent : Array[Double] = Array::make(slen, 0.0)
      let mut d = 0
      while d < slen {
        let (f, next_p) = match decode_f64_le(bytes, pos) {
          Ok(v) => v
          Err(e) => return Err(e)
        }
        if next_p > payload_end {
          return Err(TruncatedInput)
        }
        cent[d] = f
        pos = next_p
        d += 1
      }
      cb.push(cent)
      ci += 1
    }
    codebooks.push(cb)
    s += 1
  }

  let ids : Array[String] = []
  let codes : Array[Array[Byte]] = []
  let mut vi = 0
  while vi < num_vecs {
    let (id, next_p) = match decode_string(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if next_p > payload_end || next_p + pq_eff_m > payload_end {
      return Err(TruncatedInput)
    }
    let code : Array[Byte] = Array::make(pq_eff_m, b'\x00')
    let mut s = 0
    while s < pq_eff_m {
      code[s] = bytes[next_p + s]
      s += 1
    }
    ids.push(id)
    codes.push(code)
    pos = next_p + pq_eff_m
    vi += 1
  }
  if pos != payload_end {
    return Err(TruncatedInput)
  }

  let ivf_cfg = @vector.IvfConfig::new(
    nlist=nlist_u.to_int(),
    nprobe=nprobe_u.to_int(),
    max_iters=ivf_iters_u.to_int(),
    metric=ivf_metric,
    seed=ivf_seed,
  )
  let pq_cfg = @vector.PqConfig::new(
    m=pq_m_u.to_int(),
    ksub=pq_ksub_u.to_int(),
    max_iters=pq_iters_u.to_int(),
    metric=pq_metric,
    seed=pq_seed,
  )
  let config = @vector.IvfPqConfig::new(ivf=ivf_cfg, pq=pq_cfg)
  let quantizer = @vector.PqQuantizer::from_parts(dim, codebooks)
  Ok(
    @vector.IvfPq8Index::from_parts(
      config, dim, quantizer, centroids, cells, ids, codes,
    ),
  )
}
