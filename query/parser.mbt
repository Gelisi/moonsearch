///|
priv struct Parser {
  tokens : Array[LexToken]
  mut pos : Int32
  options : ParseOptions
  mut field_scope : String?
}

///|
fn Parser::peek(self : Parser) -> LexToken {
  if self.pos < self.tokens.length() {
    self.tokens[self.pos]
  } else {
    self.tokens[self.tokens.length() - 1]
  }
}

///|
fn Parser::peek_at(self : Parser, offset : Int32) -> LexToken {
  let idx = self.pos + offset
  if idx >= 0 && idx < self.tokens.length() {
    self.tokens[idx]
  } else {
    self.tokens[self.tokens.length() - 1]
  }
}

///|
fn Parser::advance(self : Parser) -> LexToken {
  let tok = self.peek()
  if self.pos + 1 < self.tokens.length() {
    self.pos += 1
  }
  tok
}

///|
fn parse_nonneg_int(s : String) -> Int32? {
  let chars = s.to_array()
  if chars.is_empty() {
    return None
  }
  let mut val = 0
  for c in chars {
    if !c.is_ascii_digit() {
      return None
    }
    val = val * 10 + (c.to_int() - '0'.to_int())
  }
  Some(val)
}

///|
fn parse_pos_double(s : String) -> Double? {
  let chars = s.to_array()
  if chars.is_empty() {
    return None
  }
  let mut int_part = 0.0
  let mut frac_part = 0.0
  let mut frac_scale = 0.1
  let mut seen_dot = false
  let mut digits = 0
  for c in chars {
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
  }
  if digits == 0 {
    return None
  }
  let v = int_part + frac_part
  if v <= 0.0 {
    None
  } else {
    Some(v)
  }
}

///|
fn starts_clause(kind : LexTokenKind) -> Bool {
  match kind {
    Word(_)
    | Phrase(_)
    | LParen
    | Not
    | Plus
    | Minus
    | Star
    | LBracket
    | LBrace
    | Gt
    | Gte
    | Lt
    | Lte => true
    _ => false
  }
}

///|
fn Parser::parse_optional_boost(self : Parser) -> Result[Double, ParseError] {
  match self.peek().kind {
    Caret => {
      let caret_tok = self.advance()
      match self.peek().kind {
        Word(num_str) => {
          let num_tok = self.advance()
          match parse_pos_double(num_str) {
            Some(v) => Ok(v)
            None =>
              Err(
                ParseError::new(
                  "invalid positive boost value '\{num_str}'",
                  num_tok.start,
                ),
              )
          }
        }
        _ =>
          Err(
            ParseError::new(
              "expected positive numeric boost after '^'",
              caret_tok.end,
            ),
          )
      }
    }
    _ => Ok(1.0)
  }
}

///|
fn Parser::parse_or(self : Parser) -> Result[QueryNode, ParseError] {
  let mut left = match self.parse_and() {
    Ok(n) => n
    Err(e) => return Err(e)
  }
  while true {
    match self.peek().kind {
      Or => {
        let _ = self.advance()
        let right = match self.parse_and() {
          Ok(n) => n
          Err(e) => return Err(e)
        }
        left = Or(left, right)
      }
      _ =>
        // Implicit OR when default_op == Or (excluding `-term` / `+term` which bind as AND in parse_and)
        if self.options.default_op == Or &&
          starts_clause(self.peek().kind) &&
          self.peek().kind != Minus &&
          self.peek().kind != Plus {
          let right = match self.parse_and() {
            Ok(n) => n
            Err(e) => return Err(e)
          }
          left = Or(left, right)
        } else {
          break
        }
    }
  }
  Ok(left)
}

///|
fn Parser::parse_and(self : Parser) -> Result[QueryNode, ParseError] {
  let mut left = match self.parse_unary() {
    Ok(n) => n
    Err(e) => return Err(e)
  }
  while true {
    match self.peek().kind {
      And => {
        let _ = self.advance()
        let right = match self.parse_unary() {
          Ok(n) => n
          Err(e) => return Err(e)
        }
        left = And(left, right)
      }
      // `+clause` (MUST) and `-clause` (MUST NOT) always conjoin with AND
      Plus | Minus => {
        let right = match self.parse_unary() {
          Ok(n) => n
          Err(e) => return Err(e)
        }
        left = And(left, right)
      }
      _ =>
        if self.options.default_op == And && starts_clause(self.peek().kind) {
          let right = match self.parse_unary() {
            Ok(n) => n
            Err(e) => return Err(e)
          }
          left = And(left, right)
        } else {
          break
        }
    }
  }
  Ok(left)
}

///|
fn Parser::parse_unary(self : Parser) -> Result[QueryNode, ParseError] {
  match self.peek().kind {
    Not | Minus => {
      let _ = self.advance()
      let inner = match self.parse_unary() {
        Ok(n) => n
        Err(e) => return Err(e)
      }
      Ok(Not(inner))
    }
    Plus => {
      let _ = self.advance()
      self.parse_unary()
    }
    _ => self.parse_primary()
  }
}

///|
fn Parser::parse_range_endpoint(
  self : Parser,
  allow_star~ : Bool = true,
) -> Result[String?, ParseError] {
  let tok = self.peek()
  match tok.kind {
    Star =>
      if allow_star {
        let _ = self.advance()
        Ok(None)
      } else {
        Err(
          ParseError::new(
            "wildcard '*' is not valid as a comparison bound",
            tok.start,
          ),
        )
      }
    Word(v) => {
      let _ = self.advance()
      Ok(Some(v))
    }
    Phrase(v) => {
      let _ = self.advance()
      Ok(Some(v))
    }
    Minus => {
      let minus_tok = self.advance()
      let next = self.peek()
      match next.kind {
        Word(v) =>
          if next.start == minus_tok.end {
            let _ = self.advance()
            Ok(Some("-\{v}"))
          } else {
            Err(
              ParseError::new(
                "expected value immediately after '-' in range bound",
                next.start,
              ),
            )
          }
        _ =>
          Err(
            ParseError::new(
              "expected numeric value after '-' in range bound",
              next.start,
            ),
          )
      }
    }
    Plus => {
      let plus_tok = self.advance()
      let next = self.peek()
      match next.kind {
        Word(v) =>
          if next.start == plus_tok.end {
            let _ = self.advance()
            Ok(Some(v))
          } else {
            Err(
              ParseError::new(
                "expected value immediately after '+' in range bound",
                next.start,
              ),
            )
          }
        _ =>
          Err(
            ParseError::new(
              "expected value after '+' in range bound",
              next.start,
            ),
          )
      }
    }
    _ =>
      Err(
        ParseError::new(
          "expected range bound value or '*' at offset \{tok.start}",
          tok.start,
        ),
      )
  }
}

///|
fn Parser::parse_bracket_range(
  self : Parser,
  field : String,
) -> Result[QueryNode, ParseError] {
  let open_tok = self.advance()
  let include_lower = open_tok.kind == LBracket
  let lower = match self.parse_range_endpoint(allow_star=true) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  match self.peek().kind {
    Word(kw) =>
      if kw == "TO" {
        let _ = self.advance()
      } else {
        return Err(
          ParseError::new(
            "expected 'TO' inside range expression, found '\{kw}'",
            self.peek().start,
          ),
        )
      }
    _ =>
      return Err(
        ParseError::new(
          "expected 'TO' inside range expression",
          self.peek().start,
        ),
      )
  }
  let upper = match self.parse_range_endpoint(allow_star=true) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let close_tok = self.peek()
  let include_upper = match close_tok.kind {
    RBracket => {
      let _ = self.advance()
      true
    }
    RBrace => {
      let _ = self.advance()
      false
    }
    _ =>
      return Err(
        ParseError::new(
          "missing closing ']' or '}' for range opened at offset \{open_tok.start}",
          close_tok.start,
        ),
      )
  }
  let boost = match self.parse_optional_boost() {
    Ok(b) => b
    Err(e) => return Err(e)
  }
  Ok(Range(field~, lower~, upper~, include_lower~, include_upper~, boost~))
}

///|
fn Parser::parse_comparison_range(
  self : Parser,
  field : String,
) -> Result[QueryNode, ParseError] {
  let op_tok = self.advance()
  let bound = match self.parse_range_endpoint(allow_star=false) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let boost = match self.parse_optional_boost() {
    Ok(b) => b
    Err(e) => return Err(e)
  }
  match op_tok.kind {
    Gte =>
      Ok(
        Range(
          field~,
          lower=bound,
          upper=None,
          include_lower=true,
          include_upper=true,
          boost~,
        ),
      )
    Gt =>
      Ok(
        Range(
          field~,
          lower=bound,
          upper=None,
          include_lower=false,
          include_upper=true,
          boost~,
        ),
      )
    Lte =>
      Ok(
        Range(
          field~,
          lower=None,
          upper=bound,
          include_lower=true,
          include_upper=true,
          boost~,
        ),
      )
    Lt =>
      Ok(
        Range(
          field~,
          lower=None,
          upper=bound,
          include_lower=true,
          include_upper=false,
          boost~,
        ),
      )
    _ => Err(ParseError::new("unexpected comparison operator", op_tok.start))
  }
}

///|
fn Parser::parse_atom_with_field(
  self : Parser,
  field : String?,
) -> Result[QueryNode, ParseError] {
  let tok = self.peek()
  match tok.kind {
    LBracket | LBrace =>
      match field {
        Some(f) => self.parse_bracket_range(f)
        None =>
          match self.field_scope {
            Some(f) => self.parse_bracket_range(f)
            None =>
              Err(
                ParseError::new(
                  "range query requires a field selector (e.g. year:[2024 TO 2026])",
                  tok.start,
                ),
              )
          }
      }
    Gt | Gte | Lt | Lte =>
      match field {
        Some(f) => self.parse_comparison_range(f)
        None =>
          match self.field_scope {
            Some(f) => self.parse_comparison_range(f)
            None =>
              Err(
                ParseError::new(
                  "comparison range requires a field selector (e.g. year:>=2025)",
                  tok.start,
                ),
              )
          }
      }
    Phrase(text) => {
      let _ = self.advance()
      let mut slop = 0
      if self.peek().kind == Tilde {
        let tilde_tok = self.advance()
        match self.peek().kind {
          Word(num_str) =>
            match parse_nonneg_int(num_str) {
              Some(v) => {
                let _ = self.advance()
                slop = v
              }
              None =>
                return Err(
                  ParseError::new(
                    "invalid phrase slop '\{num_str}' after '~'",
                    tilde_tok.end,
                  ),
                )
            }
          _ => slop = 1
        }
      }
      let boost = match self.parse_optional_boost() {
        Ok(b) => b
        Err(e) => return Err(e)
      }
      Ok(Phrase(field~, text~, slop~, boost~))
    }
    Word(text) => {
      let _ = self.advance()
      match self.peek().kind {
        Star => {
          let _ = self.advance()
          let boost = match self.parse_optional_boost() {
            Ok(b) => b
            Err(e) => return Err(e)
          }
          Ok(Prefix(field~, prefix=text, boost~))
        }
        Tilde => {
          let tilde_tok = self.advance()
          let mut edits = self.options.default_fuzzy_edits
          // Only consume a following Word if it is immediately adjacent and numeric
          if self.peek().start == tilde_tok.end {
            match self.peek().kind {
              Word(num_str) =>
                match parse_nonneg_int(num_str) {
                  Some(v) => {
                    let _ = self.advance()
                    edits = if v > 3 { 3 } else { v }
                  }
                  None =>
                    return Err(
                      ParseError::new(
                        "invalid fuzzy edit distance '\{num_str}' after '~'",
                        tilde_tok.end,
                      ),
                    )
                }
              _ => ()
            }
          }
          let boost = match self.parse_optional_boost() {
            Ok(b) => b
            Err(e) => return Err(e)
          }
          Ok(Fuzzy(field~, text~, max_edits=edits, boost~))
        }
        _ => {
          let boost = match self.parse_optional_boost() {
            Ok(b) => b
            Err(e) => return Err(e)
          }
          Ok(Term(field~, text~, boost~))
        }
      }
    }
    _ =>
      Err(
        ParseError::new(
          "expected term or quoted phrase after field selector",
          tok.start,
        ),
      )
  }
}

///|
fn Parser::parse_primary(self : Parser) -> Result[QueryNode, ParseError] {
  let tok = self.peek()
  match tok.kind {
    LParen => {
      let open_tok = self.advance()
      let inner = match self.parse_or() {
        Ok(n) => n
        Err(e) => return Err(e)
      }
      if self.peek().kind != RParen {
        return Err(
          ParseError::new(
            "missing closing ')' for group opened at offset \{open_tok.start}",
            self.peek().start,
          ),
        )
      }
      let _ = self.advance()
      let boost = match self.parse_optional_boost() {
        Ok(b) => b
        Err(e) => return Err(e)
      }
      if boost == 1.0 {
        Ok(inner)
      } else {
        Ok(Boost(inner, boost))
      }
    }
    Star => {
      let _ = self.advance()
      Ok(MatchAll)
    }
    Word(field_name) =>
      if self.peek_at(1).kind == Colon {
        let _ = self.advance() // consume field name
        let _ = self.advance() // consume ':'
        // Support grouped field expression like `title:(moonbit OR wasm)` or `year:([2024 TO 2025] OR >=2026)`
        if self.peek().kind == LParen {
          let _ = self.advance()
          let prev_scope = self.field_scope
          self.field_scope = Some(field_name)
          let inner_res = self.parse_or()
          self.field_scope = prev_scope
          let inner = match inner_res {
            Ok(n) => n
            Err(e) => return Err(e)
          }
          if self.peek().kind != RParen {
            return Err(
              ParseError::new(
                "missing closing ')' after field group",
                self.peek().start,
              ),
            )
          }
          let _ = self.advance()
          let boost = match self.parse_optional_boost() {
            Ok(b) => b
            Err(e) => return Err(e)
          }
          let scoped = apply_default_field(inner, field_name)
          if boost == 1.0 {
            Ok(scoped)
          } else {
            Ok(Boost(scoped, boost))
          }
        } else {
          self.parse_atom_with_field(Some(field_name))
        }
      } else {
        self.parse_atom_with_field(None)
      }
    Phrase(_) | LBracket | LBrace | Gt | Gte | Lt | Lte =>
      self.parse_atom_with_field(None)
    _ =>
      Err(ParseError::new("unexpected token at offset \{tok.start}", tok.start))
  }
}

///|
fn apply_default_field(node : QueryNode, field_name : String) -> QueryNode {
  match node {
    Empty => Empty
    MatchAll => MatchAll
    Term(field~, text~, boost~) =>
      Term(
        field=match field {
          Some(f) => Some(f)
          None => Some(field_name)
        },
        text~,
        boost~,
      )
    Phrase(field~, text~, slop~, boost~) =>
      Phrase(
        field=match field {
          Some(f) => Some(f)
          None => Some(field_name)
        },
        text~,
        slop~,
        boost~,
      )
    Prefix(field~, prefix~, boost~) =>
      Prefix(
        field=match field {
          Some(f) => Some(f)
          None => Some(field_name)
        },
        prefix~,
        boost~,
      )
    Fuzzy(field~, text~, max_edits~, boost~) =>
      Fuzzy(
        field=match field {
          Some(f) => Some(f)
          None => Some(field_name)
        },
        text~,
        max_edits~,
        boost~,
      )
    Range(..) => node
    Boost(inner, b) => Boost(apply_default_field(inner, field_name), b)
    Not(inner) => Not(apply_default_field(inner, field_name))
    And(a, b) =>
      And(
        apply_default_field(a, field_name),
        apply_default_field(b, field_name),
      )
    Or(a, b) =>
      Or(apply_default_field(a, field_name), apply_default_field(b, field_name))
  }
}

///|
/// Parse a Query DSL string strictly into a `QueryNode` AST.
/// Returns `Ok(Empty)` for empty or whitespace-only inputs, or `Err(ParseError)`
/// with a precise character offset on invalid syntax.
pub fn parse_query(
  input : String,
  options~ : ParseOptions = ParseOptions::default(),
) -> Result[QueryNode, ParseError] {
  let tokens = match lex_query(input) {
    Ok(t) => t
    Err(e) => return Err(e)
  }
  if tokens.length() <= 1 {
    return Ok(Empty)
  }
  let parser : Parser = { tokens, pos: 0, options, field_scope: None, }
  let ast = match parser.parse_or() {
    Ok(n) => n
    Err(e) => return Err(e)
  }
  if parser.peek().kind != Eof {
    return Err(
      ParseError::new(
        "unexpected trailing token at offset \{parser.peek().start}",
        parser.peek().start,
      ),
    )
  }
  Ok(ast)
}

///|
/// Lenient parser for interactive search boxes: tries strict parsing first, and
/// gracefully falls back to a tokenized term bag-of-words AST if the user typed
/// incomplete quotes, stray parentheses, or malformed operators.
pub fn parse_query_lenient(
  input : String,
  options~ : ParseOptions = ParseOptions::default(),
) -> QueryNode {
  match parse_query(input, options~) {
    Ok(ast) => ast
    Err(_) => {
      let tok = @tokenizer.Tokenizer::new()
      let terms = tok.terms(input)
      if terms.is_empty() {
        return Empty
      }
      let mut acc : QueryNode = Term(field=None, text=terms[0], boost=1.0)
      for i = 1; i < terms.length(); i = i + 1 {
        let next : QueryNode = Term(field=None, text=terms[i], boost=1.0)
        acc = match options.default_op {
          And => And(acc, next)
          Or => Or(acc, next)
        }
      }
      acc
    }
  }
}
