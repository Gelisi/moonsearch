///|
/// Snapshot binary format version (Magic header: `"MSCH"` + version byte `3`).
/// Backward-compatible decoder supports v1 (lossless f64), v2 (lossless f64 or
/// SQ8 vectors), and v3 (full snapshots plus lightweight delta frames via
/// `encode_delta_snapshot` / `decode_delta_snapshot`).
pub let snapshot_version : Int32 = 3

///|
/// Decoded positional posting entry restored from the compressed posting section.
#derive(Eq, Debug)
pub(all) struct DecodedPosting {
  doc_index : Int32
  title_tf : Int32
  body_tf : Int32
  positions : Array[Int32]
}

///|
/// Decoded inverted list for a single vocabulary term.
#derive(Eq, Debug)
pub(all) struct DecodedTermPostings {
  term : String
  postings : Array[DecodedPosting]
}

///|
/// Decoded snapshot payload containing lossless documents, optional dense vectors,
/// verified decoded postings, and format diagnostics.
#derive(Eq, Debug)
pub struct SnapshotData {
  version : Int32
  vectors_quantized : Bool
  documents : Array[@inverted.Document]
  vectors : Array[(String, Array[Double])]
  postings : Array[DecodedTermPostings]
  vocab_count : Int32
  posting_bytes : Int32
}

///|
fn encode_compressed_postings(
  index : @inverted.InvertedIndex,
) -> (Array[Byte], Int32) {
  let pbuf : Array[Byte] = []
  let terms = index.all_terms()
  // Map raw internal slots to dense compact doc indices [0..live_docs-1]
  let live_slots = index.all_live_slots()
  let slot_remap : Map[Int32, Int32] = Map([])
  for i = 0; i < live_slots.length(); i = i + 1 {
    slot_remap.set(live_slots[i], i)
  }

  let live_terms : Array[(String, Array[@inverted.Posting])] = []
  for t in terms {
    let ps = index.postings_for(t)
    if !ps.is_empty() {
      live_terms.push((t, ps))
    }
  }

  encode_varint(pbuf, live_terms.length().to_uint64())
  for entry in live_terms {
    let (term, ps) = entry
    encode_string(pbuf, term)
    // Remap and sort postings by dense doc index for optimal delta compression
    let sorted = ps.copy()
    sorted.sort_by(fn(a, b) {
      let da = slot_remap.get(a.doc_slot).unwrap_or(a.doc_slot)
      let db = slot_remap.get(b.doc_slot).unwrap_or(b.doc_slot)
      da - db
    })
    let doc_ids : Array[Int32] = []
    for p in sorted {
      doc_ids.push(slot_remap.get(p.doc_slot).unwrap_or(p.doc_slot))
    }
    encode_delta_ints(pbuf, doc_ids)
    for p in sorted {
      encode_varint(pbuf, p.title_tf.to_uint64())
      encode_varint(pbuf, p.body_tf.to_uint64())
      let pos_sorted = p.positions.copy()
      pos_sorted.sort_by(fn(a, b) { a - b })
      encode_delta_ints(pbuf, pos_sorted)
    }
  }
  (pbuf, live_terms.length())
}

///|
/// Decode and validate a Varint + Delta compressed posting section framed within `[start, end)`.
pub fn decode_compressed_postings(
  bytes : Array[Byte],
  start~ : Int32 = 0,
  end~ : Int32 = -1,
) -> Result[Array[DecodedTermPostings], CodecError] {
  let limit = if end < 0 || end > bytes.length() { bytes.length() } else { end }
  if start < 0 || start > limit {
    return Err(TruncatedInput)
  }
  let (term_count_u, pos0) = match decode_varint(bytes, start) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if pos0 > limit {
    return Err(TruncatedInput)
  }
  let term_count = term_count_u.to_int()
  let mut pos = pos0
  let out : Array[DecodedTermPostings] = []

  for ti = 0; ti < term_count; ti = ti + 1 {
    ignore(ti)
    let (term, p1) = match decode_string(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if p1 > limit {
      return Err(TruncatedInput)
    }
    let (doc_ids, p2) = match decode_delta_ints(bytes, p1) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if p2 > limit {
      return Err(TruncatedInput)
    }
    pos = p2
    let postings : Array[DecodedPosting] = []
    for doc_index in doc_ids {
      let (t_tf_u, tp1) = match decode_varint(bytes, pos) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      if tp1 > limit {
        return Err(TruncatedInput)
      }
      let (b_tf_u, tp2) = match decode_varint(bytes, tp1) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      if tp2 > limit {
        return Err(TruncatedInput)
      }
      let (positions, tp3) = match decode_delta_ints(bytes, tp2) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      if tp3 > limit {
        return Err(TruncatedInput)
      }
      pos = tp3
      postings.push({
        doc_index,
        title_tf: t_tf_u.to_int(),
        body_tf: b_tf_u.to_int(),
        positions,
      })
    }
    out.push({ term, postings, })
  }

  if pos != limit {
    return Err(TruncatedInput)
  }
  Ok(out)
}

///|
/// Serialize an `InvertedIndex` (and optional `HnswIndex` vector table) into the
/// versioned `"MSCH"` binary snapshot format with Varint/Delta compressed postings
/// and an IEEE 802.3 CRC32 integrity trailer.
///
/// Set `quantize_vectors=true` to compress the dense vector section with SQ8
/// scalar quantization (8-bit per dimension + min/scale header), reducing total
/// snapshot size by ~4x–7x on vector-heavy corpora.
pub fn encode_snapshot(
  index : @inverted.InvertedIndex,
  vectors~ : @vector.HnswIndex? = None,
  quantize_vectors~ : Bool = false,
) -> Array[Byte] {
  let buf : Array[Byte] = []
  // Magic header: "MSCH"
  buf.push(b'\x4D')
  buf.push(b'\x53')
  buf.push(b'\x43')
  buf.push(b'\x48')
  // Version
  buf.push(snapshot_version.to_byte())
  // Flags: bit 0 = has_vectors, bit 1 = has_postings, bit 2 = sq8_quantized_vectors
  let vec_entries : Array[(String, Array[Double])] = match vectors {
    Some(vidx) => vidx.live_entries()
    None => []
  }
  let has_vecs = !vec_entries.is_empty()
  let use_sq8 = has_vecs && quantize_vectors
  let flags = (if has_vecs { 1 } else { 0 }) | 2 | (if use_sq8 { 4 } else { 0 })
  buf.push(flags.to_byte())

  // Section 1: Live documents
  let docs = index.live_documents()
  encode_varint(buf, docs.length().to_uint64())
  for doc in docs {
    encode_string(buf, doc.id)
    encode_string(buf, doc.title)
    encode_string(buf, doc.body)
    encode_varint(buf, doc.tags.length().to_uint64())
    for tag in doc.tags {
      encode_string(buf, tag)
    }
    // Deterministically sort metadata keys for byte-reproducible snapshots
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

  // Section 2: Delta + LEB128 compressed inverted posting section (length-framed)
  let (pbuf, vocab_n) = encode_compressed_postings(index)
  encode_varint(buf, vocab_n.to_uint64())
  encode_varint(buf, pbuf.length().to_uint64())
  for b in pbuf {
    buf.push(b)
  }

  // Section 3: Optional dense vector table (lossless f64 or SQ8 quantized)
  if has_vecs {
    let dim = vec_entries[0].1.length()
    encode_varint(buf, vec_entries.length().to_uint64())
    encode_varint(buf, dim.to_uint64())
    if use_sq8 {
      let raw_vecs : Array[Array[Double]] = []
      for pair in vec_entries {
        let padded : Array[Double] = Array::make(dim, 0.0)
        let v = pair.1
        for d = 0; d < dim; d = d + 1 {
          if d < v.length() {
            padded[d] = v[d]
          }
        }
        raw_vecs.push(padded)
      }
      let quantizer = @vector.Sq8Quantizer::fit(raw_vecs)
      for d = 0; d < dim; d = d + 1 {
        encode_f64_le(buf, quantizer.mins[d])
      }
      for d = 0; d < dim; d = d + 1 {
        encode_f64_le(buf, quantizer.scales[d])
      }
      for i = 0; i < vec_entries.length(); i = i + 1 {
        encode_string(buf, vec_entries[i].0)
        let codes = quantizer.encode(raw_vecs[i])
        for d = 0; d < dim; d = d + 1 {
          buf.push(codes[d])
        }
      }
    } else {
      for pair in vec_entries {
        encode_string(buf, pair.0)
        let v = pair.1
        for d = 0; d < dim; d = d + 1 {
          let val = if d < v.length() { v[d] } else { 0.0 }
          encode_f64_le(buf, val)
        }
      }
    }
  }

  // Trailer: 4-byte little-endian CRC32
  let checksum = crc32(buf)
  encode_u32_le(buf, checksum)
  buf
}

///|
/// Verify CRC32 checksum, magic header, and format version, then decode a
/// `"MSCH"` binary snapshot back into structured `SnapshotData`.
pub fn decode_snapshot(bytes : Array[Byte]) -> Result[SnapshotData, CodecError] {
  // Minimum header (6 bytes) + CRC32 trailer (4 bytes)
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
  if ver != 1 && ver != 2 && ver != snapshot_version {
    return Err(UnsupportedVersion(ver))
  }

  // Verify CRC32 over payload [0..len-4)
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
  if (flags & 8) != 0 {
    return Err(UnexpectedDeltaFrame)
  }
  let has_vecs = (flags & 1) != 0
  let has_postings = (flags & 2) != 0
  let vectors_quantized = ver >= 2 && (flags & 4) != 0
  let mut pos = 6

  // Decode Section 1: Documents
  let (doc_count_u, pos1) = match decode_varint(bytes, pos) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  pos = pos1
  let doc_count = doc_count_u.to_int()
  let documents : Array[@inverted.Document] = []
  for di = 0; di < doc_count; di = di + 1 {
    ignore(di)
    let (id, p1) = match decode_string(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let (title, p2) = match decode_string(bytes, p1) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let (body, p3) = match decode_string(bytes, p2) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let (tag_n_u, p4) = match decode_varint(bytes, p3) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let mut cur = p4
    let tags : Array[String] = []
    for ti = 0; ti < tag_n_u.to_int(); ti = ti + 1 {
      ignore(ti)
      let (tag, next_p) = match decode_string(bytes, cur) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      tags.push(tag)
      cur = next_p
    }
    let (meta_n_u, p5) = match decode_varint(bytes, cur) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    cur = p5
    let metadata : Map[String, String] = Map([])
    for mi = 0; mi < meta_n_u.to_int(); mi = mi + 1 {
      ignore(mi)
      let (mk, mp1) = match decode_string(bytes, cur) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      let (mv, mp2) = match decode_string(bytes, mp1) {
        Ok(v) => v
        Err(e) => return Err(e)
      }
      metadata.set(mk, mv)
      cur = mp2
    }
    documents.push(@inverted.Document::new(id, title, body, tags~, metadata~))
    pos = cur
  }

  // Decode Section 2: Posting header & full Varint+Delta verification
  let mut vocab_count = 0
  let mut posting_bytes = 0
  let mut postings : Array[DecodedTermPostings] = []
  if has_postings {
    let (vc_u, pv1) = match decode_varint(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let (pb_u, pv2) = match decode_varint(bytes, pv1) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    vocab_count = vc_u.to_int()
    posting_bytes = pb_u.to_int()
    if pv2 + posting_bytes > payload_end {
      return Err(TruncatedInput)
    }
    postings = match
      decode_compressed_postings(bytes, start=pv2, end=pv2 + posting_bytes) {
      Ok(ps) => ps
      Err(e) => return Err(e)
    }
    pos = pv2 + posting_bytes
  }

  // Decode Section 3: Optional dense vector table (lossless f64 or SQ8 quantized)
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
    pos = vp2
    let vec_n = vec_n_u.to_int()
    let dim = dim_u.to_int()
    if vectors_quantized {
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
      for vi = 0; vi < vec_n; vi = vi + 1 {
        ignore(vi)
        let (vid, next_p) = match decode_string(bytes, pos) {
          Ok(v) => v
          Err(e) => return Err(e)
        }
        if next_p + dim > payload_end {
          return Err(TruncatedInput)
        }
        let vals : Array[Double] = Array::make(dim, 0.0)
        for d = 0; d < dim; d = d + 1 {
          let code = bytes[next_p + d].to_int().to_double()
          vals[d] = mins[d] + code * scales[d]
        }
        vectors.push((vid, vals))
        pos = next_p + dim
      }
    } else {
      for vi = 0; vi < vec_n; vi = vi + 1 {
        ignore(vi)
        let (vid, next_p) = match decode_string(bytes, pos) {
          Ok(v) => v
          Err(e) => return Err(e)
        }
        let mut cur = next_p
        let vals : Array[Double] = Array::make(dim, 0.0)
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
  }

  Ok({
    version: ver,
    vectors_quantized,
    documents,
    vectors,
    postings,
    vocab_count,
    posting_bytes,
  })
}

///|
/// Measure compression ratio of the Varint+Delta encoded posting table compared
/// against a naive uncompressed fixed-width 32-bit integer posting representation.
pub fn posting_compression_ratio(index : @inverted.InvertedIndex) -> Double {
  let (compressed, _) = encode_compressed_postings(index)
  if compressed.is_empty() {
    return 1.0
  }
  let mut raw_bytes = 4 // vocab count u32
  for term in index.all_terms() {
    let ps = index.postings_for(term)
    if ps.is_empty() {
      continue
    }
    // 4-byte length + utf8 chars + 4-byte posting count
    raw_bytes += 8 + term.length()
    for p in ps {
      // doc_slot (4) + title_tf (4) + body_tf (4) + pos_len (4) + positions (4 each)
      raw_bytes += 16 + p.positions.length() * 4
    }
  }
  raw_bytes.to_double() / compressed.length().to_double()
}
