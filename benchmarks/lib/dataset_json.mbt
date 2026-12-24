///|
fn write_json_string(sb : StringBuilder, s : String) -> Unit {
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
    } else {
      sb.write_char(c)
    }
  }
  sb.write_char('"')
}

///|
/// Serialize the deterministic Chinese technical benchmark dataset to JSON so
/// external competitor runners (Node.js / MiniSearch / Orama / FlexSearch / Lunr)
/// can evaluate the exact same documents and graded queries.
pub fn dataset_json() -> String {
  let sb = StringBuilder()
  sb.write_string("{\"docs\":[")
  let ds = docs()
  for i = 0; i < ds.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    let d = ds[i]
    sb.write_string("{\"id\":")
    write_json_string(sb, d.id)
    sb.write_string(",\"title\":")
    write_json_string(sb, d.title)
    sb.write_string(",\"body\":")
    write_json_string(sb, d.body)
    sb.write_string(",\"tags\":[")
    for ti = 0; ti < d.tags.length(); ti = ti + 1 {
      if ti > 0 {
        sb.write_char(',')
      }
      write_json_string(sb, d.tags[ti])
    }
    sb.write_string("]}")
  }
  sb.write_string("],\"queries\":[")
  let qs = queries()
  for i = 0; i < qs.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    let q = qs[i]
    sb.write_string("{\"id\":")
    write_json_string(sb, q.id)
    sb.write_string(",\"query\":")
    write_json_string(sb, q.query)
    sb.write_string(",\"relevance\":{")
    let keys : Array[String] = []
    for k, _ in q.relevance {
      keys.push(k)
    }
    keys.sort_by(fn(a, b) { a.compare(b) })
    for ki = 0; ki < keys.length(); ki = ki + 1 {
      if ki > 0 {
        sb.write_char(',')
      }
      let key = keys[ki]
      write_json_string(sb, key)
      sb.write_char(':')
      sb.write_string(q.relevance.get(key).unwrap_or(0.0).to_string())
    }
    sb.write_string("}}")
  }
  sb.write_string("]}")
  sb.to_string()
}
