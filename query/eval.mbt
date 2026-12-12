///|
fn scale_scores(
  scores : Map[Int32, (Double, Array[String])],
  factor : Double,
) -> Map[Int32, (Double, Array[String])] {
  if factor == 1.0 {
    return scores
  }
  let out : Map[Int32, (Double, Array[String])] = Map([])
  for slot, pair in scores {
    out.set(slot, (pair.0 * factor, pair.1))
  }
  out
}

///|
fn merge_terms(a : Array[String], b : Array[String]) -> Array[String] {
  let out = a.copy()
  for t in b {
    if !out.contains(t) {
      out.push(t)
    }
  }
  out
}

///|
fn intersect_scores(
  left : Map[Int32, (Double, Array[String])],
  right : Map[Int32, (Double, Array[String])],
) -> Map[Int32, (Double, Array[String])] {
  let out : Map[Int32, (Double, Array[String])] = Map([])
  for slot, lp in left {
    match right.get(slot) {
      Some(rp) => out.set(slot, (lp.0 + rp.0, merge_terms(lp.1, rp.1)))
      None => ()
    }
  }
  out
}

///|
fn subtract_scores(
  positive : Map[Int32, (Double, Array[String])],
  excluded : Map[Int32, (Double, Array[String])],
) -> Map[Int32, (Double, Array[String])] {
  let out : Map[Int32, (Double, Array[String])] = Map([])
  for slot, pair in positive {
    if excluded.get(slot) is None {
      out.set(slot, pair)
    }
  }
  out
}

///|
fn union_scores(
  left : Map[Int32, (Double, Array[String])],
  right : Map[Int32, (Double, Array[String])],
) -> Map[Int32, (Double, Array[String])] {
  let out : Map[Int32, (Double, Array[String])] = Map([])
  for slot, lp in left {
    out.set(slot, (lp.0, lp.1.copy()))
  }
  for slot, rp in right {
    match out.get(slot) {
      Some(ep) => out.set(slot, (ep.0 + rp.0, merge_terms(ep.1, rp.1)))
      None => out.set(slot, (rp.0, rp.1.copy()))
    }
  }
  out
}

///|
fn parse_range_number(s : String) -> Double? {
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
fn lookup_range_field(doc : @inverted.Document, field : String) -> String? {
  if field == "id" {
    Some(doc.id)
  } else if field == "title" {
    Some(doc.title)
  } else {
    doc.metadata.get(field)
  }
}

///|
fn lex_compare_str(a : String, b : String) -> Int32 {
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
fn compare_bound(val_str : String, bound_str : String) -> Int32? {
  match (parse_range_number(val_str), parse_range_number(bound_str)) {
    (Some(v), Some(b)) =>
      if v < b {
        Some(-1)
      } else if v > b {
        Some(1)
      } else {
        Some(0)
      }
    // Numeric range query must not accidentally match non-numeric text lexicographically
    (None, Some(_)) => None
    _ => {
      let c = lex_compare_str(val_str, bound_str)
      if c < 0 {
        Some(-1)
      } else if c > 0 {
        Some(1)
      } else {
        Some(0)
      }
    }
  }
}

///|
fn eval_range_scores(
  index : @inverted.InvertedIndex,
  field : String,
  lower : String?,
  upper : String?,
  include_lower : Bool,
  include_upper : Bool,
  boost : Double,
) -> Map[Int32, (Double, Array[String])] {
  let out : Map[Int32, (Double, Array[String])] = Map([])
  for slot in index.all_live_slots() {
    match index.slot_document(slot) {
      None => ()
      Some(doc) =>
        match lookup_range_field(doc, field) {
          None => ()
          Some(raw_val) => {
            let ok_lo = match lower {
              None => true
              Some(lo) =>
                match compare_bound(raw_val, lo) {
                  None => false
                  Some(cmp) => if include_lower { cmp >= 0 } else { cmp > 0 }
                }
            }
            if !ok_lo {
              continue
            }
            let ok_hi = match upper {
              None => true
              Some(hi) =>
                match compare_bound(raw_val, hi) {
                  None => false
                  Some(cmp) => if include_upper { cmp <= 0 } else { cmp < 0 }
                }
            }
            if ok_hi {
              out.set(slot, (1.0 * boost, []))
            }
          }
        }
    }
  }
  out
}

///|
fn eval_node_scores(
  index : @inverted.InvertedIndex,
  node : QueryNode,
  model : @inverted.ScoringModel,
) -> Map[Int32, (Double, Array[String])] {
  match node {
    Empty => Map([])
    MatchAll => {
      let out : Map[Int32, (Double, Array[String])] = Map([])
      for slot in index.all_live_slots() {
        out.set(slot, (1.0, []))
      }
      out
    }
    Term(field~, text~, boost~) =>
      scale_scores(index.term_slot_scores(text, field~, model~), boost)
    Phrase(field~, text~, slop~, boost~) =>
      scale_scores(index.phrase_slot_scores(text, field~, slop~), boost)
    Prefix(field~, prefix~, boost~) =>
      scale_scores(index.prefix_slot_scores(prefix, field~, model~), boost)
    Fuzzy(field~, text~, max_edits~, boost~) =>
      scale_scores(index.fuzzy_slot_scores(text, field~, max_edits~), boost)
    Range(field~, lower~, upper~, include_lower~, include_upper~, boost~) =>
      eval_range_scores(
        index, field, lower, upper, include_lower, include_upper, boost,
      )
    Boost(inner, factor) =>
      scale_scores(eval_node_scores(index, inner, model), factor)
    Not(inner) => {
      let excluded = eval_node_scores(index, inner, model)
      let out : Map[Int32, (Double, Array[String])] = Map([])
      for slot in index.all_live_slots() {
        if excluded.get(slot) is None {
          out.set(slot, (1.0, []))
        }
      }
      out
    }
    And(lhs, rhs) =>
      // Preserve exact positive BM25 scores when filtering out negated subtrees
      match (lhs, rhs) {
        (pos, Not(neg)) => {
          let p_scores = eval_node_scores(index, pos, model)
          if p_scores.is_empty() {
            p_scores
          } else {
            let n_scores = eval_node_scores(index, neg, model)
            subtract_scores(p_scores, n_scores)
          }
        }
        (Not(neg), pos) => {
          let p_scores = eval_node_scores(index, pos, model)
          if p_scores.is_empty() {
            p_scores
          } else {
            let n_scores = eval_node_scores(index, neg, model)
            subtract_scores(p_scores, n_scores)
          }
        }
        _ => {
          let ls = eval_node_scores(index, lhs, model)
          if ls.is_empty() {
            ls
          } else {
            let rs = eval_node_scores(index, rhs, model)
            intersect_scores(ls, rs)
          }
        }
      }
    Or(lhs, rhs) => {
      let ls = eval_node_scores(index, lhs, model)
      let rs = eval_node_scores(index, rhs, model)
      union_scores(ls, rs)
    }
  }
}

///|
/// Evaluate a pre-parsed `QueryNode` AST against an `InvertedIndex`.
pub fn execute_node(
  index : @inverted.InvertedIndex,
  node : QueryNode,
  limit~ : Int32 = 10,
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Array[@inverted.SearchHit] {
  if index.doc_count() == 0 {
    return []
  }
  let scores = eval_node_scores(index, node, model)
  index.hits_from_slot_scores(scores, limit~)
}

///|
/// Parse and strictly execute a Query DSL string against an `InvertedIndex`.
pub fn execute_query(
  index : @inverted.InvertedIndex,
  dsl : String,
  limit~ : Int32 = 10,
  options~ : ParseOptions = ParseOptions::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Result[Array[@inverted.SearchHit], ParseError] {
  match parse_query(dsl, options~) {
    Ok(node) => Ok(execute_node(index, node, limit~, model~))
    Err(e) => Err(e)
  }
}

///|
/// Parse leniently and execute a Query DSL string (never fails on syntax errors).
pub fn execute_query_lenient(
  index : @inverted.InvertedIndex,
  dsl : String,
  limit~ : Int32 = 10,
  options~ : ParseOptions = ParseOptions::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Array[@inverted.SearchHit] {
  let node = parse_query_lenient(dsl, options~)
  execute_node(index, node, limit~, model~)
}
