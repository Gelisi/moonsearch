///|
/// Default boolean operator used when adjacent query clauses have no explicit
/// `AND` / `OR` conjunction between them.
#derive(Eq, Debug)
pub(all) enum DefaultOperator {
  And
  Or
}

///|
/// Parser configuration options for the Query DSL.
#derive(Eq, Debug)
pub(all) struct ParseOptions {
  default_op : DefaultOperator
  default_fuzzy_edits : Int32
}

///|
pub fn ParseOptions::default() -> ParseOptions {
  { default_op: Or, default_fuzzy_edits: 1, }
}

///|
pub fn ParseOptions::new(
  default_op~ : DefaultOperator = Or,
  default_fuzzy_edits~ : Int32 = 1,
) -> ParseOptions {
  { default_op, default_fuzzy_edits, }
}

///|
/// Structured syntax error emitted by the Query DSL lexer or parser,
/// carrying a zero-based character offset in the input query string.
#derive(Eq, Debug)
pub struct ParseError {
  message : String
  position : Int32
}

///|
pub fn ParseError::new(message : String, position : Int32) -> ParseError {
  { message, position, }
}

///|
/// Abstract Syntax Tree (AST) for MoonSearch Query DSL expressions.
#derive(Eq, Debug)
pub(all) enum QueryNode {
  Empty
  MatchAll
  Term(field~ : String?, text~ : String, boost~ : Double)
  Phrase(field~ : String?, text~ : String, slop~ : Int32, boost~ : Double)
  Prefix(field~ : String?, prefix~ : String, boost~ : Double)
  Fuzzy(field~ : String?, text~ : String, max_edits~ : Int32, boost~ : Double)
  Range(
    field~ : String,
    lower~ : String?,
    upper~ : String?,
    include_lower~ : Bool,
    include_upper~ : Bool,
    boost~ : Double,
  )
  Boost(QueryNode, Double)
  Not(QueryNode)
  And(QueryNode, QueryNode)
  Or(QueryNode, QueryNode)
}

///|
fn escape_phrase_text(s : String) -> String {
  let sb = StringBuilder()
  for c in s {
    if c == '"' || c == '\\' {
      sb.write_char('\\')
    }
    sb.write_char(c)
  }
  sb.to_string()
}

///|
fn format_field_prefix(field : String?) -> String {
  match field {
    Some(f) => "\{f}:"
    None => ""
  }
}

///|
fn format_boost_suffix(boost : Double) -> String {
  if boost == 1.0 {
    ""
  } else {
    "^\{boost}"
  }
}

///|
fn format_range_bound(bound : String?) -> String {
  match bound {
    None => "*"
    Some(v) => {
      let mut needs_quote = v.length() == 0 || v == "*" || v == "TO"
      for c in v {
        if c == ' ' ||
          c == '\t' ||
          c == '[' ||
          c == ']' ||
          c == '{' ||
          c == '}' ||
          c == '"' ||
          c == ':' ||
          c == '<' ||
          c == '>' ||
          c == '(' ||
          c == ')' {
          needs_quote = true
          break
        }
      }
      if needs_quote {
        "\"\{escape_phrase_text(v)}\""
      } else {
        v
      }
    }
  }
}

///|
/// Render a `QueryNode` AST back into canonical Query DSL text.
pub fn QueryNode::to_dsl(self : QueryNode) -> String {
  match self {
    Empty => ""
    MatchAll => "*"
    Term(field~, text~, boost~) =>
      "\{format_field_prefix(field)}\{text}\{format_boost_suffix(boost)}"
    Phrase(field~, text~, slop~, boost~) => {
      let fp = format_field_prefix(field)
      let esc = escape_phrase_text(text)
      let sl = if slop > 0 { "~\{slop}" } else { "" }
      let bs = format_boost_suffix(boost)
      "\{fp}\"\{esc}\"\{sl}\{bs}"
    }
    Prefix(field~, prefix~, boost~) =>
      "\{format_field_prefix(field)}\{prefix}*\{format_boost_suffix(boost)}"
    Fuzzy(field~, text~, max_edits~, boost~) =>
      "\{format_field_prefix(field)}\{text}~\{max_edits}\{format_boost_suffix(boost)}"
    Range(field~, lower~, upper~, include_lower~, include_upper~, boost~) => {
      let lb = if include_lower { "[" } else { "{" }
      let rb = if include_upper { "]" } else { "}" }
      let lo = format_range_bound(lower)
      let hi = format_range_bound(upper)
      "\{field}:\{lb}\{lo} TO \{hi}\{rb}\{format_boost_suffix(boost)}"
    }
    Boost(inner, factor) => "(\{inner.to_dsl()})^\{factor}"
    Not(inner) =>
      match inner {
        And(_, _) | Or(_, _) => "NOT (\{inner.to_dsl()})"
        _ => "NOT \{inner.to_dsl()}"
      }
    And(lhs, rhs) => {
      let ls = match lhs {
        Or(_, _) => "(\{lhs.to_dsl()})"
        _ => lhs.to_dsl()
      }
      let rs = match rhs {
        Or(_, _) => "(\{rhs.to_dsl()})"
        _ => rhs.to_dsl()
      }
      "\{ls} AND \{rs}"
    }
    Or(lhs, rhs) => "(\{lhs.to_dsl()} OR \{rhs.to_dsl()})"
  }
}

///|
fn collect_positive_terms(
  node : QueryNode,
  out : Array[String],
  negated : Bool,
) -> Unit {
  match node {
    Empty | MatchAll => ()
    Not(inner) => collect_positive_terms(inner, out, !negated)
    Boost(inner, _) => collect_positive_terms(inner, out, negated)
    And(a, b) | Or(a, b) => {
      collect_positive_terms(a, out, negated)
      collect_positive_terms(b, out, negated)
    }
    Term(text~, ..) => if !negated && !out.contains(text) { out.push(text) }
    Phrase(text~, ..) => if !negated && !out.contains(text) { out.push(text) }
    Prefix(prefix~, ..) =>
      if !negated && !out.contains(prefix) {
        out.push(prefix)
      }
    Fuzzy(text~, ..) => if !negated && !out.contains(text) { out.push(text) }
    Range(..) => ()
  }
}

///|
/// Extract all non-negated query terms and phrases from an AST
/// (useful for snippet generation and match highlighting).
pub fn QueryNode::extract_terms(self : QueryNode) -> Array[String] {
  let out : Array[String] = []
  collect_positive_terms(self, out, false)
  out
}
