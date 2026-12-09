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
