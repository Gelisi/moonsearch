///|
/// Errors returned by binary snapshot or JSON decoding operations.
#derive(Eq, Debug)
pub(all) enum CodecError {
  InvalidMagic
  UnsupportedVersion(Int32)
  TruncatedInput
  ChecksumMismatch(expected~ : UInt32, actual~ : UInt32)
  MalformedVarint
  MalformedUtf8
  MalformedBase64
  MalformedJson(String)
  UnexpectedDeltaFrame
  ExpectedDeltaFrame
}

///|
/// Encode an unsigned 64-bit integer using LEB128 varint encoding.
pub fn encode_varint(buf : Array[Byte], value : UInt64) -> Unit {
  let mut v = value
  while true {
    let low = (v & 0x7FUL).to_int()
    v = v >> 7
    if v == 0UL {
      buf.push(low.to_byte())
      break
    } else {
      buf.push((low | 0x80).to_byte())
    }
  }
}

///|
/// Decode an unsigned LEB128 varint starting at `offset`, returning `(value, next_offset)`.
pub fn decode_varint(
  bytes : Array[Byte],
  offset : Int32,
) -> Result[(UInt64, Int32), CodecError] {
  let n = bytes.length()
  let mut pos = offset
  let mut shift = 0
  let mut result = 0UL
  while true {
    if pos >= n {
      return Err(TruncatedInput)
    }
    let b = bytes[pos].to_int()
    pos += 1
    if shift >= 64 {
      return Err(MalformedVarint)
    }
    result = result | ((b & 0x7F).to_uint64() << shift)
    if (b & 0x80) == 0 {
      return Ok((result, pos))
    }
    shift += 7
  }
  Err(MalformedVarint)
}

///|
/// Delta + LEB128 encode a sorted non-decreasing list of non-negative integers
/// (ideal for inverted posting DocIDs and positional arrays).
pub fn encode_delta_ints(buf : Array[Byte], values : Array[Int32]) -> Unit {
  encode_varint(buf, values.length().to_uint64())
  let mut prev = 0
  for i = 0; i < values.length(); i = i + 1 {
    let cur = values[i]
    let delta = if i == 0 { cur } else { cur - prev }
    encode_varint(buf, (if delta < 0 { 0 } else { delta }).to_uint64())
    prev = cur
  }
}

///|
/// Decode a delta + LEB128 compressed sorted integer list.
pub fn decode_delta_ints(
  bytes : Array[Byte],
  offset : Int32,
) -> Result[(Array[Int32], Int32), CodecError] {
  let (count_u, pos0) = match decode_varint(bytes, offset) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let count = count_u.to_int()
  let out : Array[Int32] = []
  let mut pos = pos0
  let mut prev = 0
  for i = 0; i < count; i = i + 1 {
    let (delta_u, next_pos) = match decode_varint(bytes, pos) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let delta = delta_u.to_int()
    let val = if i == 0 { delta } else { prev + delta }
    out.push(val)
    prev = val
    pos = next_pos
  }
  Ok((out, pos))
}

///|
/// Encode a MoonBit `String` as length-prefixed UTF-8 bytes (supports full Unicode:
/// ASCII, CJK, and 4-byte supplementary plane emoji).
pub fn encode_string(buf : Array[Byte], s : String) -> Unit {
  let utf8 : Array[Byte] = []
  for c in s {
    let cp = c.to_int()
    if cp <= 0x7F {
      utf8.push(cp.to_byte())
    } else if cp <= 0x7FF {
      utf8.push((0xC0 | (cp >> 6)).to_byte())
      utf8.push((0x80 | (cp & 0x3F)).to_byte())
    } else if cp <= 0xFFFF {
      utf8.push((0xE0 | (cp >> 12)).to_byte())
      utf8.push((0x80 | ((cp >> 6) & 0x3F)).to_byte())
      utf8.push((0x80 | (cp & 0x3F)).to_byte())
    } else {
      utf8.push((0xF0 | (cp >> 18)).to_byte())
      utf8.push((0x80 | ((cp >> 12) & 0x3F)).to_byte())
      utf8.push((0x80 | ((cp >> 6) & 0x3F)).to_byte())
      utf8.push((0x80 | (cp & 0x3F)).to_byte())
    }
  }
  encode_varint(buf, utf8.length().to_uint64())
  for b in utf8 {
    buf.push(b)
  }
}

///|
/// Decode a length-prefixed UTF-8 string starting at `offset`.
pub fn decode_string(
  bytes : Array[Byte],
  offset : Int32,
) -> Result[(String, Int32), CodecError] {
  let (len_u, start) = match decode_varint(bytes, offset) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let byte_len = len_u.to_int()
  let end = start + byte_len
  if byte_len < 0 || end > bytes.length() {
    return Err(TruncatedInput)
  }
  let sb = StringBuilder()
  let mut i = start
  while i < end {
    let b0 = bytes[i].to_int()
    if b0 < 0x80 {
      match b0.to_char() {
        Some(ch) => sb.write_char(ch)
        None => return Err(MalformedUtf8)
      }
      i += 1
    } else if (b0 & 0xE0) == 0xC0 {
      if i + 1 >= end {
        return Err(MalformedUtf8)
      }
      let b1 = bytes[i + 1].to_int()
      if (b1 & 0xC0) != 0x80 {
        return Err(MalformedUtf8)
      }
      let cp = ((b0 & 0x1F) << 6) | (b1 & 0x3F)
      match cp.to_char() {
        Some(ch) => sb.write_char(ch)
        None => return Err(MalformedUtf8)
      }
      i += 2
    } else if (b0 & 0xF0) == 0xE0 {
      if i + 2 >= end {
        return Err(MalformedUtf8)
      }
      let b1 = bytes[i + 1].to_int()
      let b2 = bytes[i + 2].to_int()
      if (b1 & 0xC0) != 0x80 || (b2 & 0xC0) != 0x80 {
        return Err(MalformedUtf8)
      }
      let cp = ((b0 & 0x0F) << 12) | ((b1 & 0x3F) << 6) | (b2 & 0x3F)
      match cp.to_char() {
        Some(ch) => sb.write_char(ch)
        None => return Err(MalformedUtf8)
      }
      i += 3
    } else if (b0 & 0xF8) == 0xF0 {
      if i + 3 >= end {
        return Err(MalformedUtf8)
      }
      let b1 = bytes[i + 1].to_int()
      let b2 = bytes[i + 2].to_int()
      let b3 = bytes[i + 3].to_int()
      if (b1 & 0xC0) != 0x80 || (b2 & 0xC0) != 0x80 || (b3 & 0xC0) != 0x80 {
        return Err(MalformedUtf8)
      }
      let cp = ((b0 & 0x07) << 18) |
        ((b1 & 0x3F) << 12) |
        ((b2 & 0x3F) << 6) |
        (b3 & 0x3F)
      match cp.to_char() {
        Some(ch) => sb.write_char(ch)
        None => return Err(MalformedUtf8)
      }
      i += 4
    } else {
      return Err(MalformedUtf8)
    }
  }
  Ok((sb.to_string(), end))
}

///|
/// Encode a 64-bit IEEE-754 `Double` in little-endian byte order.
pub fn encode_f64_le(buf : Array[Byte], value : Double) -> Unit {
  let bits = value.reinterpret_as_uint64()
  for i = 0; i < 8; i = i + 1 {
    buf.push(((bits >> (i * 8)) & 0xFFUL).to_int().to_byte())
  }
}

///|
/// Decode a 64-bit IEEE-754 `Double` from little-endian bytes at `offset`.
pub fn decode_f64_le(
  bytes : Array[Byte],
  offset : Int32,
) -> Result[(Double, Int32), CodecError] {
  if offset + 8 > bytes.length() {
    return Err(TruncatedInput)
  }
  let mut bits = 0UL
  for i = 0; i < 8; i = i + 1 {
    bits = bits | (bytes[offset + i].to_int().to_uint64() << (i * 8))
  }
  Ok((bits.reinterpret_as_double(), offset + 8))
}

///|
/// Encode an unsigned 32-bit integer in little-endian byte order.
pub fn encode_u32_le(buf : Array[Byte], value : UInt32) -> Unit {
  buf.push((value & 0xFFU).reinterpret_as_int().to_byte())
  buf.push(((value >> 8) & 0xFFU).reinterpret_as_int().to_byte())
  buf.push(((value >> 16) & 0xFFU).reinterpret_as_int().to_byte())
  buf.push(((value >> 24) & 0xFFU).reinterpret_as_int().to_byte())
}

///|
/// Decode an unsigned 32-bit integer in little-endian byte order at `offset`.
pub fn decode_u32_le(
  bytes : Array[Byte],
  offset : Int32,
) -> Result[(UInt32, Int32), CodecError] {
  if offset + 4 > bytes.length() {
    return Err(TruncatedInput)
  }
  let b0 = bytes[offset].to_int().reinterpret_as_uint()
  let b1 = bytes[offset + 1].to_int().reinterpret_as_uint()
  let b2 = bytes[offset + 2].to_int().reinterpret_as_uint()
  let b3 = bytes[offset + 3].to_int().reinterpret_as_uint()
  Ok((b0 | (b1 << 8) | (b2 << 16) | (b3 << 24), offset + 4))
}

///|
/// Compute standard IEEE 802.3 CRC32 checksum (polynomial `0xEDB88320`)
/// over `bytes[start..end]` (when `end < 0`, scans to `bytes.length()`).
pub fn crc32(
  bytes : Array[Byte],
  start~ : Int32 = 0,
  end~ : Int32 = -1,
) -> UInt32 {
  let hi = if end < 0 || end > bytes.length() { bytes.length() } else { end }
  let lo = if start < 0 { 0 } else { start }
  let mut crc : UInt32 = 0xFFFFFFFFU
  for i = lo; i < hi; i = i + 1 {
    let b = bytes[i].to_int().reinterpret_as_uint()
    crc = crc ^ b
    for bit = 0; bit < 8; bit = bit + 1 {
      ignore(bit)
      if (crc & 1U) != 0U {
        crc = (crc >> 1) ^ 0xEDB88320U
      } else {
        crc = crc >> 1
      }
    }
  }
  crc ^ 0xFFFFFFFFU
}

///|
let b64_alphabet : Array[Char] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".to_array()

///|
/// Encode arbitrary binary bytes into standard RFC 4648 Base64 string.
pub fn encode_base64(bytes : Array[Byte]) -> String {
  let n = bytes.length()
  if n == 0 {
    return ""
  }
  let sb = StringBuilder()
  let mut i = 0
  while i < n {
    let b0 = bytes[i].to_int()
    let has1 = i + 1 < n
    let has2 = i + 2 < n
    let b1 = if has1 { bytes[i + 1].to_int() } else { 0 }
    let b2 = if has2 { bytes[i + 2].to_int() } else { 0 }
    let triple = (b0 << 16) | (b1 << 8) | b2
    sb.write_char(b64_alphabet[(triple >> 18) & 0x3F])
    sb.write_char(b64_alphabet[(triple >> 12) & 0x3F])
    if has1 {
      sb.write_char(b64_alphabet[(triple >> 6) & 0x3F])
    } else {
      sb.write_char('=')
    }
    if has2 {
      sb.write_char(b64_alphabet[triple & 0x3F])
    } else {
      sb.write_char('=')
    }
    i += 3
  }
  sb.to_string()
}

///|
fn b64_val(c : Char) -> Int32 {
  let code = c.to_int()
  if code >= 'A'.to_int() && code <= 'Z'.to_int() {
    code - 'A'.to_int()
  } else if code >= 'a'.to_int() && code <= 'z'.to_int() {
    code - 'a'.to_int() + 26
  } else if code >= '0'.to_int() && code <= '9'.to_int() {
    code - '0'.to_int() + 52
  } else if c == '+' {
    62
  } else if c == '/' {
    63
  } else {
    -1
  }
}

///|
/// Decode a standard RFC 4648 Base64 string back into raw bytes.
pub fn decode_base64(input : String) -> Result[Array[Byte], CodecError] {
  let clean : Array[Char] = []
  for c in input {
    if c == ' ' || c == '\n' || c == '\r' || c == '\t' {
      continue
    }
    clean.push(c)
  }
  if clean.is_empty() {
    return Ok([])
  }
  if clean.length() % 4 != 0 {
    return Err(MalformedBase64)
  }
  let out : Array[Byte] = []
  let mut i = 0
  while i < clean.length() {
    let c0 = clean[i]
    let c1 = clean[i + 1]
    let c2 = clean[i + 2]
    let c3 = clean[i + 3]
    let v0 = b64_val(c0)
    let v1 = b64_val(c1)
    if v0 < 0 || v1 < 0 {
      return Err(MalformedBase64)
    }
    let pad2 = c2 == '='
    let pad3 = c3 == '='
    if pad2 && !pad3 {
      return Err(MalformedBase64)
    }
    let v2 = if pad2 { 0 } else { b64_val(c2) }
    let v3 = if pad3 { 0 } else { b64_val(c3) }
    if (!pad2 && v2 < 0) || (!pad3 && v3 < 0) {
      return Err(MalformedBase64)
    }
    let triple = (v0 << 18) | (v1 << 12) | (v2 << 6) | v3
    out.push(((triple >> 16) & 0xFF).to_byte())
    if !pad2 {
      out.push(((triple >> 8) & 0xFF).to_byte())
    }
    if !pad3 {
      out.push((triple & 0xFF).to_byte())
    }
    i += 4
  }
  Ok(out)
}
