///|
/// Binary format version for incremental `"MSCH"` delta frames.
pub let delta_snapshot_version : Int32 = 3

///|
/// Compute the unique CRC32 fingerprint of an `"MSCH"` snapshot or delta frame
/// payload (excluding the 4-byte CRC32 trailer). Returns `None` for payloads
/// shorter than the 4-byte trailer. This is the value stored in delta frame
/// `base_checksum` fields to bind a frame to its preceding snapshot/frame.
pub fn frame_checksum(bytes : Array[Byte]) -> UInt32? {
  let n = bytes.length()
  if n < 4 {
    None
  } else {
    Some(crc32(bytes, start=0, end=n - 4))
  }
}

///|
/// Decoded incremental delta frame carrying documents to upsert, document IDs to
/// soft-delete, optional dense vectors for the upserted documents, and the
/// optional CRC32 fingerprint of the preceding snapshot/frame it builds on.
#derive(Eq, Debug)
pub(all) struct DeltaSnapshot {
  base_checksum : UInt32?
  documents : Array[@inverted.Document]
  deleted_ids : Array[String]
  vectors : Array[(String, Array[Double])]
}

///|
fn encode_delta_document(buf : Array[Byte], doc : @inverted.Document) -> Unit {
  encode_string(buf, doc.id)
  encode_string(buf, doc.title)
  encode_string(buf, doc.body)
  encode_varint(buf, doc.tags.length().to_uint64())
  for tag in doc.tags {
    encode_string(buf, tag)
  }
  let mkeys : Array[String] = []
  for k, _ in doc.metadata {
    mkeys.push(k)
  }
  mkeys.sort_by(fn(a, b) { a.compare(b) })
  encode_varint(buf, mkeys.length().to_uint64())
  for k in mkeys {
    encode_string(buf, k)
    encode_string(buf, doc.metadata.get(k).unwrap_or(""))
  }
}

///|
fn decode_delta_document(
  bytes : Array[Byte],
  start : Int32,
  limit : Int32,
) -> Result[(@inverted.Document, Int32), CodecError] {
  let (id, p1) = match decode_string(bytes, start) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if p1 > limit {
    return Err(TruncatedInput)
  }
  let (title, p2) = match decode_string(bytes, p1) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if p2 > limit {
    return Err(TruncatedInput)
  }
  let (body, p3) = match decode_string(bytes, p2) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if p3 > limit {
    return Err(TruncatedInput)
  }
  let (tag_n_u, p4) = match decode_varint(bytes, p3) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if tag_n_u > limit.to_uint64() || p4 > limit {
    return Err(TruncatedInput)
  }
  let mut cur = p4
  let tags : Array[String] = []
  for ti = 0; ti < tag_n_u.to_int(); ti = ti + 1 {
    ignore(ti)
    let (tag, next_p) = match decode_string(bytes, cur) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if next_p > limit {
      return Err(TruncatedInput)
    }
    tags.push(tag)
    cur = next_p
  }
  let (meta_n_u, p5) = match decode_varint(bytes, cur) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if meta_n_u > limit.to_uint64() || p5 > limit {
    return Err(TruncatedInput)
  }
  cur = p5
  let metadata : Map[String, String] = Map([])
  for mi = 0; mi < meta_n_u.to_int(); mi = mi + 1 {
    ignore(mi)
    let (mk, mp1) = match decode_string(bytes, cur) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if mp1 > limit {
      return Err(TruncatedInput)
    }
    let (mv, mp2) = match decode_string(bytes, mp1) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if mp2 > limit {
      return Err(TruncatedInput)
    }
    metadata.set(mk, mv)
    cur = mp2
  }
  Ok((@inverted.Document::new(id, title, body, tags~, metadata~), cur))
}

///|
/// Encode an incremental `"MSCH"` v3 delta frame (documents to upsert, soft-delete
/// ID set, optional lossless f64 vectors for the upserted documents, and an optional
/// base `base_checksum` fingerprint) with an IEEE 802.3 CRC32 trailer.
///
/// Delta frames are dramatically smaller than full snapshots and are designed to be
/// appended to IndexedDB / Edge KV logs on top of a periodic full snapshot.
pub fn encode_delta_snapshot(
  documents : Array[@inverted.Document],
  deleted_ids~ : Array[String] = [],
  vectors~ : @vector.HnswIndex? = None,
  base_checksum~ : UInt32? = None,
) -> Array[Byte] {
  let buf : Array[Byte] = []
  // Magic header: "MSCH"
  buf.push(b'\x4D')
  buf.push(b'\x53')
  buf.push(b'\x43')
  buf.push(b'\x48')
  // Version
  buf.push(delta_snapshot_version.to_byte())

  // Look up just the changed IDs, in frame order. A one-document patch
  // should not copy or scan the live vector table.
  let vec_entries : Array[(String, Array[Double])] = []
  if vectors is Some(vidx) {
    let seen : Map[String, Bool] = Map([])
    for doc in documents {
      if seen.contains(doc.id) {
        continue
      }
      seen.set(doc.id, true)
      if vidx.get_vector(doc.id) is Some(v) && !v.is_empty() {
        vec_entries.push((doc.id, v))
      }
    }
  }
  // Flags: bit 0 = has_vectors, bit 3 = delta_frame, bit 4 = has_base_checksum
  let has_vecs = !vec_entries.is_empty()
  let has_base = base_checksum is Some(_)
  let flags = 8 |
    (if has_vecs { 1 } else { 0 }) |
    (if has_base { 16 } else { 0 })
  buf.push(flags.to_byte())
  match base_checksum {
    Some(c) => encode_u32_le(buf, c)
    None => ()
  }

  // Section 1: Upsert documents (same record layout as full MSCH snapshots)
  encode_varint(buf, documents.length().to_uint64())
  for doc in documents {
    encode_delta_document(buf, doc)
  }

  // Section 2: Soft-deleted document IDs
  encode_varint(buf, deleted_ids.length().to_uint64())
  for id in deleted_ids {
    encode_string(buf, id)
  }

  // Section 3: Optional lossless f64 vectors for the upserted documents
  if has_vecs {
    let dim = vec_entries[0].1.length()
    encode_varint(buf, vec_entries.length().to_uint64())
    encode_varint(buf, dim.to_uint64())
    for pair in vec_entries {
      encode_string(buf, pair.0)
      let v = pair.1
      for d = 0; d < dim; d = d + 1 {
        let val = if d < v.length() { v[d] } else { 0.0 }
        encode_f64_le(buf, val)
      }
    }
  }

  // Trailer: 4-byte little-endian CRC32
  let checksum = crc32(buf)
  encode_u32_le(buf, checksum)
  buf
}

///|
/// Verify CRC32 checksum, magic header, delta-frame flag, and payload bounds,
/// then decode an `"MSCH"` v3 delta frame into `DeltaSnapshot`.
pub fn decode_delta_snapshot(
  bytes : Array[Byte],
) -> Result[DeltaSnapshot, CodecError] {
  if bytes.length() < 10 {
    return Err(TruncatedInput)
  }
  if bytes[0] != b'\x4D' ||
    bytes[1] != b'\x53' ||
    bytes[2] != b'\x43' ||
    bytes[3] != b'\x48' {
    return Err(InvalidMagic)
  }
  let ver = bytes[4].to_int()
  if ver != delta_snapshot_version {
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
  let flags = bytes[5].to_int()
  if (flags & 8) == 0 {
    return Err(ExpectedDeltaFrame)
  }
  let has_vecs = (flags & 1) != 0
  let has_base = (flags & 16) != 0

  let mut pos = 6
  let base_checksum : UInt32? = if has_base {
    let (c, next_p) = match decode_u32_le(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if next_p > payload_end {
      return Err(TruncatedInput)
    }
    pos = next_p
    Some(c)
  } else {
    None
  }

  // Section 1: Upsert documents
  let (doc_n_u, dpos) = match decode_varint(bytes, pos) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if doc_n_u > payload_end.to_uint64() || dpos > payload_end {
    return Err(TruncatedInput)
  }
  pos = dpos
  let documents : Array[@inverted.Document] = []
  for di = 0; di < doc_n_u.to_int(); di = di + 1 {
    ignore(di)
    match decode_delta_document(bytes, pos, payload_end) {
      Ok((doc, next_p)) => {
        documents.push(doc)
        pos = next_p
      }
      Err(e) => return Err(e)
    }
  }

  // Section 2: Soft-deleted document IDs
  let (del_n_u, lpos) = match decode_varint(bytes, pos) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if del_n_u > payload_end.to_uint64() || lpos > payload_end {
    return Err(TruncatedInput)
  }
  pos = lpos
  let deleted_ids : Array[String] = []
  for li = 0; li < del_n_u.to_int(); li = li + 1 {
    ignore(li)
    let (id, next_p) = match decode_string(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if next_p > payload_end {
      return Err(TruncatedInput)
    }
    deleted_ids.push(id)
    pos = next_p
  }

  // Section 3: Optional lossless f64 vectors
  let vectors : Array[(String, Array[Double])] = []
  if has_vecs {
    let (vec_n_u, vp1) = match decode_varint(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let (dim_u, vp2) = match decode_varint(bytes, vp1) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if vec_n_u > payload_end.to_uint64() ||
      dim_u > payload_end.to_uint64() ||
      vp2 > payload_end {
      return Err(TruncatedInput)
    }
    pos = vp2
    let vec_n = vec_n_u.to_int()
    let dim = dim_u.to_int()
    for vi = 0; vi < vec_n; vi = vi + 1 {
      ignore(vi)
      let (vid, next_p) = match decode_string(bytes, pos) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      if next_p > payload_end {
        return Err(TruncatedInput)
      }
      if dim > (payload_end - next_p) / 8 {
        return Err(TruncatedInput)
      }
      let vals : Array[Double] = Array::make(dim, 0.0)
      let mut cur = next_p
      for d = 0; d < dim; d = d + 1 {
        let (f, fp) = match decode_f64_le(bytes, cur) {
          Ok(v) => v
          Err(e) => return Err(e)
        }
        vals[d] = f
        cur = fp
      }
      vectors.push((vid, vals))
      pos = cur
    }
  }

  if pos != payload_end {
    return Err(TruncatedInput)
  }
  Ok({ base_checksum, documents, deleted_ids, vectors, })
}
