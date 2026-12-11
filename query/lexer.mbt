///|
/// Token classification emitted by the Query DSL lexer.
#derive(Eq, Debug)
pub(all) enum LexTokenKind {
  Word(String)
  Phrase(String)
  LParen
  RParen
  And
  Or
  Not
  Plus
  Minus
  Colon
  Star
  Tilde
  Caret
  LBracket
  RBracket
  LBrace
  RBrace
  Gt
  Gte
  Lt
  Lte
  Eof
}

///|
/// Positioned lexical token in a Query DSL input string.
#derive(Eq, Debug)
pub struct LexToken {
  kind : LexTokenKind
  start : Int32
  end : Int32
}

///|
fn is_ws(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\u{3000}'
}

///|
fn is_delim(c : Char) -> Bool {
  is_ws(c) ||
  c == '(' ||
  c == ')' ||
  c == ':' ||
  c == '"' ||
  c == '*' ||
  c == '~' ||
  c == '^' ||
  c == '!' ||
  c == '&' ||
  c == '|' ||
  c == '[' ||
  c == ']' ||
  c == '{' ||
  c == '}' ||
  c == '>' ||
  c == '<'
}

///|
/// Tokenize a Query DSL expression into positioned lexical tokens.
pub fn lex_query(input : String) -> Result[Array[LexToken], ParseError] {
  let chars = input.to_array()
  let n = chars.length()
  let tokens : Array[LexToken] = []
  let mut i = 0

  while i < n {
    let c = chars[i]
    if is_ws(c) {
      i += 1
      continue
    }

    let start = i
    if c == '(' {
      tokens.push({ kind: LParen, start, end: i + 1, })
      i += 1
      continue
    }
    if c == ')' {
      tokens.push({ kind: RParen, start, end: i + 1, })
      i += 1
      continue
    }
    if c == ':' {
      tokens.push({ kind: Colon, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '*' {
      tokens.push({ kind: Star, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '~' {
      tokens.push({ kind: Tilde, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '^' {
      tokens.push({ kind: Caret, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '+' {
      tokens.push({ kind: Plus, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '-' {
      tokens.push({ kind: Minus, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '!' {
      tokens.push({ kind: Not, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '[' {
      tokens.push({ kind: LBracket, start, end: i + 1, })
      i += 1
      continue
    }
    if c == ']' {
      tokens.push({ kind: RBracket, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '{' {
      tokens.push({ kind: LBrace, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '}' {
      tokens.push({ kind: RBrace, start, end: i + 1, })
      i += 1
      continue
    }
    if c == '>' {
      if i + 1 < n && chars[i + 1] == '=' {
        tokens.push({ kind: Gte, start, end: i + 2, })
        i += 2
      } else {
        tokens.push({ kind: Gt, start, end: i + 1, })
        i += 1
      }
      continue
    }
    if c == '<' {
      if i + 1 < n && chars[i + 1] == '=' {
        tokens.push({ kind: Lte, start, end: i + 2, })
        i += 2
      } else {
        tokens.push({ kind: Lt, start, end: i + 1, })
        i += 1
      }
      continue
    }
    if c == '&' {
      if i + 1 < n && chars[i + 1] == '&' {
        tokens.push({ kind: And, start, end: i + 2, })
        i += 2
        continue
      } else {
        return Err(
          ParseError::new("unexpected '&'; did you mean '&&' or 'AND'?", start),
        )
      }
    }
    if c == '|' {
      if i + 1 < n && chars[i + 1] == '|' {
        tokens.push({ kind: Or, start, end: i + 2, })
        i += 2
        continue
      } else {
        return Err(
          ParseError::new("unexpected '|'; did you mean '||' or 'OR'?", start),
        )
      }
    }
    if c == '"' {
      i += 1
      let sb = StringBuilder()
      let mut closed = false
      while i < n {
        let ch = chars[i]
        if ch == '\\' {
          if i + 1 < n {
            sb.write_char(chars[i + 1])
            i += 2
          } else {
            return Err(
              ParseError::new("dangling escape inside quoted phrase", i),
            )
          }
        } else if ch == '"' {
          closed = true
          i += 1
          break
        } else {
          sb.write_char(ch)
          i += 1
        }
      }
      if !closed {
        return Err(ParseError::new("unterminated quoted phrase", start))
      }
      tokens.push({ kind: Phrase(sb.to_string()), start, end: i, })
      continue
    }

    // Bare word (supports ASCII alphanumerics, CJK, underscores, dots, slashes, inner hyphens)
    let sb = StringBuilder()
    while i < n && !is_delim(chars[i]) {
      if chars[i] == '\\' && i + 1 < n {
        sb.write_char(chars[i + 1])
        i += 2
      } else {
        sb.write_char(chars[i])
        i += 1
      }
    }
    let word = sb.to_string()
    let kind : LexTokenKind = if word == "AND" {
      And
    } else if word == "OR" {
      Or
    } else if word == "NOT" {
      Not
    } else {
      Word(word)
    }
    tokens.push({ kind, start, end: i, })
  }

  tokens.push({ kind: Eof, start: n, end: n, })
  Ok(tokens)
}
