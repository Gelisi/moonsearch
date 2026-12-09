///|
fn write_json_escaped(sb : StringBuilder, s : String) -> Unit {
  sb.write_char('"')
  for c in s {
    if c == '"' {
      sb.write_string("\\\"")
    } else if c == '\\' {
      sb.write_string("\\\\")
    } else if c == '\n' {
      sb.write_string("\\n")
    } else if c == '\r' {
      sb.write_string("\\r")
    } else if c == '\t' {
      sb.write_string("\\t")
    } else if c.to_int() < 0x20 {
      // Control character escape
      sb.write_string("\\u00")
      let code = c.to_int()
      let hex = "0123456789abcdef".to_array()
      sb.write_char(hex[(code >> 4) & 0xF])
      sb.write_char(hex[code & 0xF])
    } else {
      sb.write_char(c)
    }
  }
  sb.write_char('"')
}

///|
/// Serialize a list of `Document`s to RFC 8259 JSON for human inspection,
/// corpus interchange, or browser LocalStorage/IndexedDB persistence.
pub fn export_documents_json(docs : Array[@inverted.Document]) -> String {
  let sb = StringBuilder()
  sb.write_char('[')
  for i = 0; i < docs.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    let doc = docs[i]
    sb.write_string("{\"id\":")
    write_json_escaped(sb, doc.id)
    sb.write_string(",\"title\":")
    write_json_escaped(sb, doc.title)
    sb.write_string(",\"body\":")
    write_json_escaped(sb, doc.body)
    sb.write_string(",\"tags\":[")
    for ti = 0; ti < doc.tags.length(); ti = ti + 1 {
      if ti > 0 {
        sb.write_char(',')
      }
      write_json_escaped(sb, doc.tags[ti])
    }
    sb.write_string("],\"metadata\":{")
    let mkeys : Array[String] = []
    for k, _ in doc.metadata {
      mkeys.push(k)
    }
    mkeys.sort_by(fn(a, b) { a.compare(b) })
    for mi = 0; mi < mkeys.length(); mi = mi + 1 {
      if mi > 0 {
        sb.write_char(',')
      }
      let mk = mkeys[mi]
      write_json_escaped(sb, mk)
      sb.write_char(':')
      write_json_escaped(sb, doc.metadata.get(mk).unwrap_or(""))
    }
    sb.write_string("}}")
  }
  sb.write_char(']')
  sb.to_string()
}

///|
priv struct JsonReader {
  chars : Array[Char]
  mut pos : Int32
}

///|
fn JsonReader::skip_ws(self : JsonReader) -> Unit {
  while self.pos < self.chars.length() {
    let c = self.chars[self.pos]
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      self.pos += 1
    } else {
      break
    }
  }
}

///|
fn JsonReader::peek(self : JsonReader) -> Char? {
  self.skip_ws()
  if self.pos < self.chars.length() {
    Some(self.chars[self.pos])
  } else {
    None
  }
}

///|
fn JsonReader::expect_char(
  self : JsonReader,
  expected : Char,
) -> Result[Unit, CodecError] {
  self.skip_ws()
  if self.pos >= self.chars.length() {
    return Err(MalformedJson("unexpected EOF, expected '\{expected}'"))
  }
  if self.chars[self.pos] != expected {
    return Err(
      MalformedJson(
        "expected '\{expected}' at offset \{self.pos}, got '\{self.chars[self.pos]}'",
      ),
    )
  }
  self.pos += 1
  Ok(())
}

///|
fn hex_digit(c : Char) -> Int32 {
  let code = c.to_int()
  if code >= '0'.to_int() && code <= '9'.to_int() {
    code - '0'.to_int()
  } else if code >= 'a'.to_int() && code <= 'f'.to_int() {
    code - 'a'.to_int() + 10
  } else if code >= 'A'.to_int() && code <= 'F'.to_int() {
    code - 'A'.to_int() + 10
  } else {
    -1
  }
}

///|
fn JsonReader::parse_string(self : JsonReader) -> Result[String, CodecError] {
  match self.expect_char('"') {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let sb = StringBuilder()
  while self.pos < self.chars.length() {
    let c = self.chars[self.pos]
    self.pos += 1
    if c == '"' {
      return Ok(sb.to_string())
    }
    if c == '\\' {
      if self.pos >= self.chars.length() {
        return Err(MalformedJson("unterminated escape sequence"))
      }
      let esc = self.chars[self.pos]
      self.pos += 1
      if esc == '"' {
        sb.write_char('"')
      } else if esc == '\\' {
        sb.write_char('\\')
      } else if esc == '/' {
        sb.write_char('/')
      } else if esc == 'n' {
        sb.write_char('\n')
      } else if esc == 'r' {
        sb.write_char('\r')
      } else if esc == 't' {
        sb.write_char('\t')
      } else if esc == 'b' {
        sb.write_char('\u{08}')
      } else if esc == 'f' {
        sb.write_char('\u{0C}')
      } else if esc == 'u' {
        if self.pos + 4 > self.chars.length() {
          return Err(MalformedJson("incomplete \\uXXXX escape"))
        }
        let mut val = 0
        for k = 0; k < 4; k = k + 1 {
          let d = hex_digit(self.chars[self.pos + k])
          if d < 0 {
            return Err(MalformedJson("invalid hex digit in \\u escape"))
          }
          val = (val << 4) | d
        }
        self.pos += 4
        match val.to_char() {
          Some(ch) => sb.write_char(ch)
          None => return Err(MalformedJson("invalid Unicode scalar in \\u"))
        }
      } else {
        return Err(MalformedJson("invalid JSON escape '\\\{esc}'"))
      }
    } else {
      sb.write_char(c)
    }
  }
  Err(MalformedJson("unterminated JSON string"))
}

///|
fn JsonReader::parse_string_array(
  self : JsonReader,
) -> Result[Array[String], CodecError] {
  match self.expect_char('[') {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let out : Array[String] = []
  if self.peek() == Some(']') {
    self.pos += 1
    return Ok(out)
  }
  while true {
    match self.parse_string() {
      Ok(s) => out.push(s)
      Err(e) => return Err(e)
    }
    match self.peek() {
      Some(',') => self.pos += 1
      Some(']') => {
        self.pos += 1
        return Ok(out)
      }
      _ => return Err(MalformedJson("expected ',' or ']' in string array"))
    }
  }
  Ok(out)
}

///|
fn JsonReader::parse_string_map(
  self : JsonReader,
) -> Result[Map[String, String], CodecError] {
  match self.expect_char('{') {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let out : Map[String, String] = Map([])
  if self.peek() == Some('}') {
    self.pos += 1
    return Ok(out)
  }
  while true {
    let k = match self.parse_string() {
      Ok(s) => s
      Err(e) => return Err(e)
    }
    match self.expect_char(':') {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
    let v = match self.parse_string() {
      Ok(s) => s
      Err(e) => return Err(e)
    }
    out.set(k, v)
    match self.peek() {
      Some(',') => self.pos += 1
      Some('}') => {
        self.pos += 1
        return Ok(out)
      }
      _ => return Err(MalformedJson("expected ',' or '}' in metadata object"))
    }
  }
  Ok(out)
}

///|
fn JsonReader::parse_document(
  self : JsonReader,
) -> Result[@inverted.Document, CodecError] {
  match self.expect_char('{') {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let mut id = ""
  let mut title = ""
  let mut body = ""
  let mut tags : Array[String] = []
  let mut metadata : Map[String, String] = Map([])
  let mut seen_id = false

  if self.peek() == Some('}') {
    return Err(MalformedJson("document object missing required field 'id'"))
  }

  while true {
    let key = match self.parse_string() {
      Ok(s) => s
      Err(e) => return Err(e)
    }
    match self.expect_char(':') {
      Err(e) => return Err(e)
      Ok(_) => ()
    }
    if key == "id" {
      match self.parse_string() {
        Ok(v) => {
          id = v
          seen_id = true
        }
        Err(e) => return Err(e)
      }
    } else if key == "title" {
      match self.parse_string() {
        Ok(v) => title = v
        Err(e) => return Err(e)
      }
    } else if key == "body" {
      match self.parse_string() {
        Ok(v) => body = v
        Err(e) => return Err(e)
      }
    } else if key == "tags" {
      match self.parse_string_array() {
        Ok(v) => tags = v
        Err(e) => return Err(e)
      }
    } else if key == "metadata" {
      match self.parse_string_map() {
        Ok(v) => metadata = v
        Err(e) => return Err(e)
      }
    } else {
      return Err(MalformedJson("unknown document field '\{key}'"))
    }
    match self.peek() {
      Some(',') => self.pos += 1
      Some('}') => {
        self.pos += 1
        break
      }
      _ => return Err(MalformedJson("expected ',' or '}' in document object"))
    }
  }

  if !seen_id {
    return Err(MalformedJson("document missing required field 'id'"))
  }
  Ok(@inverted.Document::new(id, title, body, tags~, metadata~))
}

///|
/// Parse a JSON array of documents produced by `export_documents_json` (or external tools).
pub fn import_documents_json(
  json : String,
) -> Result[Array[@inverted.Document], CodecError] {
  let reader : JsonReader = { chars: json.to_array(), pos: 0, }
  match reader.expect_char('[') {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  let docs : Array[@inverted.Document] = []
  if reader.peek() == Some(']') {
    reader.pos += 1
    if reader.peek() is Some(_) {
      return Err(MalformedJson("unexpected trailing characters after ']'"))
    }
    return Ok(docs)
  }
  while true {
    match reader.parse_document() {
      Ok(d) => docs.push(d)
      Err(e) => return Err(e)
    }
    match reader.peek() {
      Some(',') => reader.pos += 1
      Some(']') => {
        reader.pos += 1
        break
      }
      _ => return Err(MalformedJson("expected ',' or ']' in document array"))
    }
  }
  if reader.peek() is Some(_) {
    return Err(MalformedJson("unexpected trailing content after JSON array"))
  }
  Ok(docs)
}
