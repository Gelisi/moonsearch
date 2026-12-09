///|
/// Composable structured metadata & tag filter predicate for hybrid retrieval.
#derive(Eq, Debug)
pub(all) enum Filter {
  All
  Eq(String, String)
  Ne(String, String)
  In(String, Array[String])
  Prefix(String, String)
  ContainsTag(String)
  Range(key~ : String, min~ : Double?, max~ : Double?)
  And(Array[Filter])
  Or(Array[Filter])
  Not(Filter)
}

///|
/// Aggregated facet count bucket (`value -> document count`).
#derive(Eq, Debug)
pub(all) struct FacetBucket {
  value : String
  count : Int32
}

///|
fn parse_signed_double(s : String) -> Double? {
  let trimmed = s.trim().to_owned()
  let chars = trimmed.to_array()
  if chars.is_empty() {
    return None
  }
  let mut idx = 0
  let mut sign = 1.0
  if chars[0] == '-' {
    sign = -1.0
    idx = 1
  } else if chars[0] == '+' {
    idx = 1
  }
  let mut int_part = 0.0
  let mut frac_part = 0.0
  let mut frac_scale = 0.1
  let mut seen_dot = false
  let mut digits = 0
  while idx < chars.length() {
    let c = chars[idx]
    if c == '.' {
      if seen_dot {
        return None
      }
      seen_dot = true
    } else if c.is_ascii_digit() {
      digits += 1
      let d = (c.to_int() - '0'.to_int()).to_double()
      if !seen_dot {
        int_part = int_part * 10.0 + d
      } else {
        frac_part += d * frac_scale
        frac_scale *= 0.1
      }
    } else {
      return None
    }
    idx += 1
  }
  if digits == 0 {
    None
  } else {
    Some(sign * (int_part + frac_part))
  }
}

///|
fn lookup_field(doc : @inverted.Document, key : String) -> String? {
  if key == "id" {
    Some(doc.id)
  } else if key == "title" {
    Some(doc.title)
  } else {
    doc.metadata.get(key)
  }
}

///|
/// Evaluate whether a `Document` satisfies this `Filter` predicate.
pub fn Filter::matches(self : Filter, doc : @inverted.Document) -> Bool {
  match self {
    All => true
    Eq(key, expected) =>
      match lookup_field(doc, key) {
        Some(v) => v == expected
        None => false
      }
    Ne(key, forbidden) =>
      match lookup_field(doc, key) {
        Some(v) => v != forbidden
        None => true
      }
    In(key, allowed) =>
      match lookup_field(doc, key) {
        Some(v) => allowed.contains(v)
        None => false
      }
    Prefix(key, pref) =>
      match lookup_field(doc, key) {
        Some(v) => v.has_prefix(pref)
        None => false
      }
    ContainsTag(tag) => {
      let target = tag.to_lower()
      for t in doc.tags {
        if t.to_lower() == target {
          return true
        }
      }
      false
    }
    Range(key~, min~, max~) =>
      match lookup_field(doc, key) {
        None => false
        Some(raw) =>
          match parse_signed_double(raw) {
            None => false
            Some(v) => {
              let ok_min = match min {
                Some(lo) => v >= lo
                None => true
              }
              let ok_max = match max {
                Some(hi) => v <= hi
                None => true
              }
              ok_min && ok_max
            }
          }
      }
    And(children) => {
      for child in children {
        if !child.matches(doc) {
          return false
        }
      }
      true
    }
    Or(children) => {
      if children.is_empty() {
        return false
      }
      for child in children {
        if child.matches(doc) {
          return true
        }
      }
      false
    }
    Not(inner) => !inner.matches(doc)
  }
}

///|
/// Filter an array of documents using a `Filter` predicate.
pub fn filter_documents(
  docs : Array[@inverted.Document],
  filter : Filter,
) -> Array[@inverted.Document] {
  let out : Array[@inverted.Document] = []
  for d in docs {
    if filter.matches(d) {
      out.push(d)
    }
  }
  out
}

///|
fn lex_compare(a : String, b : String) -> Int32 {
  let ca = a.to_array()
  let cb = b.to_array()
  let n = if ca.length() < cb.length() { ca.length() } else { cb.length() }
  for i = 0; i < n; i = i + 1 {
    let da = ca[i].to_int()
    let db = cb[i].to_int()
    if da != db {
      return da - db
    }
  }
  ca.length() - cb.length()
}

///|
/// Compute faceted value-frequency counts across `docs` for each requested key.
/// Use `"tags"` as a key to aggregate document tags; all other keys read `doc.metadata`.
pub fn compute_facets(
  docs : Array[@inverted.Document],
  keys : Array[String],
) -> Map[String, Array[FacetBucket]] {
  let result : Map[String, Array[FacetBucket]] = Map([])
  for key in keys {
    let counts : Map[String, Int32] = Map([])
    if key == "tags" {
      for doc in docs {
        let seen_doc_tag : Map[String, Bool] = Map([])
        for tag in doc.tags {
          if seen_doc_tag.get(tag) is None {
            seen_doc_tag.set(tag, true)
            counts.set(tag, counts.get(tag).unwrap_or(0) + 1)
          }
        }
      }
    } else {
      for doc in docs {
        match doc.metadata.get(key) {
          Some(v) => counts.set(v, counts.get(v).unwrap_or(0) + 1)
          None => ()
        }
      }
    }
    let buckets : Array[FacetBucket] = []
    for val, cnt in counts {
      buckets.push({ value: val, count: cnt, })
    }
    buckets.sort_by(fn(a, b) {
      if b.count != a.count {
        b.count - a.count
      } else {
        lex_compare(a.value, b.value)
      }
    })
    result.set(key, buckets)
  }
  result
}
