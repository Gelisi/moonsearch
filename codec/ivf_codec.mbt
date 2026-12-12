///|
/// Binary format version for standalone IVF-Flat snapshots (Magic header: `"MIVF"` + version `1`).
pub let ivf_snapshot_version : Int32 = 1

///|
fn metric_to_byte(m : @vector.Metric) -> Byte {
  match m {
    Cosine => b'\x00'
    Dot => b'\x01'
    L2 => b'\x02'
    L1 => b'\x03'
  }
}

///|
fn byte_to_metric(b : Byte) -> Result[@vector.Metric, CodecError] {
  match b.to_int() {
    0 => Ok(Cosine)
    1 => Ok(Dot)
    2 => Ok(L2)
    3 => Ok(L1)
    v => Err(UnsupportedVersion(v))
  }
}

///|
/// Serialize a pre-clustered `IvfIndex` (config, K-Means++ centroids, Varint+Delta
/// cell posting lists, IDs, and lossless `f64` or SQ8-compressed vectors) into a
/// CRC32-verified `"MIVF"` binary snapshot for zero-reclustering cold-start restore.
pub fn encode_ivf_snapshot(
  ivf : @vector.IvfIndex,
  quantize~ : Bool = false,
) -> Array[Byte] {
  let buf : Array[Byte] = []
  // Magic header: "MIVF"
  buf.push(b'\x4D')
  buf.push(b'\x49')
  buf.push(b'\x56')
  buf.push(b'\x46')
  buf.push(ivf_snapshot_version.to_byte())
  let use_sq8 = quantize && !ivf.vectors.is_empty() && ivf.dim > 0
  buf.push((if use_sq8 { 1 } else { 0 }).to_byte())

  // Config + geometry
  buf.push(metric_to_byte(ivf.config.metric))
  encode_varint(buf, ivf.config.nlist.to_uint64())
  encode_varint(buf, ivf.config.nprobe.to_uint64())
  encode_varint(buf, ivf.config.max_iters.to_uint64())
  encode_varint(buf, ivf.config.seed)
  encode_varint(buf, ivf.dim.to_uint64())
  encode_varint(buf, ivf.centroids.length().to_uint64())
  encode_varint(buf, ivf.ids.length().to_uint64())

  // Centroids (always full f64 precision for exact coarse cell routing)
  for c in ivf.centroids {
    for d = 0; d < ivf.dim; d = d + 1 {
      let val = if d < c.length() { c[d] } else { 0.0 }
      encode_f64_le(buf, val)
    }
  }

  // Coarse cell posting lists (sorted + Varint+Delta compressed)
  for cell in ivf.cells {
    let sorted = cell.copy()
    sorted.sort_by(fn(a, b) { a - b })
    encode_delta_ints(buf, sorted)
  }

  // Vector IDs
  for id in ivf.ids {
    encode_string(buf, id)
  }

  // Vector table (lossless f64 or SQ8 quantized)
  if use_sq8 {
    let quantizer = @vector.Sq8Quantizer::fit(ivf.vectors)
    for d = 0; d < ivf.dim; d = d + 1 {
      encode_f64_le(buf, quantizer.mins[d])
    }
    for d = 0; d < ivf.dim; d = d + 1 {
      encode_f64_le(buf, quantizer.scales[d])
    }
    for v in ivf.vectors {
      let codes = quantizer.encode(v)
      for d = 0; d < ivf.dim; d = d + 1 {
        buf.push(codes[d])
      }
    }
  } else {
    for v in ivf.vectors {
      for d = 0; d < ivf.dim; d = d + 1 {
        let val = if d < v.length() { v[d] } else { 0.0 }
        encode_f64_le(buf, val)
      }
    }
  }

  // 4-byte little-endian IEEE 802.3 CRC32 trailer
  let checksum = crc32(buf)
  encode_u32_le(buf, checksum)
  buf
}

///|
/// Verify CRC32 checksum, magic header, and format version, then restore an
/// `IvfIndex` directly from an `"MIVF"` binary snapshot with zero re-clustering.
pub fn decode_ivf_snapshot(
  bytes : Array[Byte],
) -> Result[@vector.IvfIndex, CodecError] {
  if bytes.length() < 11 {
    return Err(TruncatedInput)
  }
  if bytes[0] != b'\x4D' ||
    bytes[1] != b'\x49' ||
    bytes[2] != b'\x56' ||
    bytes[3] != b'\x46' {
    return Err(InvalidMagic)
  }
  let ver = bytes[4].to_int()
  if ver != ivf_snapshot_version {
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

  let use_sq8 = (bytes[5].to_int() & 1) != 0
  let metric = match byte_to_metric(bytes[6]) {
    Ok(m) => m
    Err(e) => return Err(e)
  }

  let (nlist_u, p1) = match decode_varint(bytes, 7) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (nprobe_u, p2) = match decode_varint(bytes, p1) {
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
  let (num_cells_u, p6) = match decode_varint(bytes, p5) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let (num_vecs_u, p7) = match decode_varint(bytes, p6) {
    Ok(v) => v
    Err(e) => return Err(e)
  }

  let dim = dim_u.to_int()
  let num_cells = num_cells_u.to_int()
  let num_vecs = num_vecs_u.to_int()
  let mut pos = p7

  let centroids : Array[Array[Double]] = []
  for ci = 0; ci < num_cells; ci = ci + 1 {
    ignore(ci)
    let c : Array[Double] = Array::make(dim, 0.0)
    for d = 0; d < dim; d = d + 1 {
      let (f, next_p) = match decode_f64_le(bytes, pos) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      c[d] = f
      pos = next_p
    }
    centroids.push(c)
  }

  let cells : Array[Array[Int32]] = []
  for ci = 0; ci < num_cells; ci = ci + 1 {
    ignore(ci)
    let (slots, next_p) = match decode_delta_ints(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    cells.push(slots)
    pos = next_p
  }

  let ids : Array[String] = []
  for vi = 0; vi < num_vecs; vi = vi + 1 {
    ignore(vi)
    let (id, next_p) = match decode_string(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    ids.push(id)
    pos = next_p
  }

  let vectors : Array[Array[Double]] = []
  if use_sq8 && num_vecs > 0 && dim > 0 {
    let mins : Array[Double] = Array::make(dim, 0.0)
    let scales : Array[Double] = Array::make(dim, 0.0)
    for d = 0; d < dim; d = d + 1 {
      let (m, mp) = match decode_f64_le(bytes, pos) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      mins[d] = m
      pos = mp
    }
    for d = 0; d < dim; d = d + 1 {
      let (sc, sp) = match decode_f64_le(bytes, pos) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      scales[d] = sc
      pos = sp
    }
    for vi = 0; vi < num_vecs; vi = vi + 1 {
      ignore(vi)
      if pos + dim > payload_end {
        return Err(TruncatedInput)
      }
      let v : Array[Double] = Array::make(dim, 0.0)
      for d = 0; d < dim; d = d + 1 {
        v[d] = mins[d] + bytes[pos + d].to_int().to_double() * scales[d]
      }
      vectors.push(v)
      pos += dim
    }
  } else {
    for vi = 0; vi < num_vecs; vi = vi + 1 {
      ignore(vi)
      let v : Array[Double] = Array::make(dim, 0.0)
      for d = 0; d < dim; d = d + 1 {
        let (f, next_p) = match decode_f64_le(bytes, pos) {
          Ok(v) => v
          Err(e) => return Err(e)
        }
        v[d] = f
        pos = next_p
      }
      vectors.push(v)
    }
  }

  let config = @vector.IvfConfig::new(
    nlist=nlist_u.to_int(),
    nprobe=nprobe_u.to_int(),
    max_iters=max_iters_u.to_int(),
    metric~,
    seed~,
  )
  Ok(@vector.IvfIndex::from_parts(config, dim, centroids, cells, ids, vectors))
}
