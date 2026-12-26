///|
/// doc_lexer: hand-written lexer for the declaration-face extractor.
/// Pure functions, zero I/O (INV-D6). Tokens carry 1-based line/col spans.

///|
#derive(Debug)
pub(all) struct Span {
  start_line : Int32
  start_col : Int32
  end_line : Int32
  end_col : Int32
}

///|
/// Single-line-token view of a source file. `LineComment(slashes, ...)` keeps
/// the slash count so `///` (doc) vs `////` (>=4, plain) vs `//` (plain) is
/// decidable downstream (INV-D1). `text` of a line comment excludes the
/// leading slashes. String/char contents are kept verbatim (escapes included,
/// quotes excluded); interpolation `\{...}` is kept inside the string token.

///|
pub(all) enum Token {
  LineComment(Int32, String, Span)
  BlockComment(String, Span)
  StringLit(String, Span)
  CharLit(String, Span)
  Ident(String, Span)
  Punct(String, Span)
  Hash(Span)
  Eof(Span)
}

///|
/// Lexical diagnostics: collected, never aborting the scan (INV-D5).
/// Recovery: an unclosed string/char literal ends at EOF as one token; an
/// unclosed block comment ends at EOF as one token.

///|
pub(all) enum LexDiag {
  UnclosedString(Span)
  UnclosedChar(Span)
  UnclosedBlockComment(Span)
}

///|
pub(all) struct LexResult {
  tokens : Array[Token]
  diags : Array[LexDiag]
}

///|
fn span_of(
  start_line : Int32,
  start_col : Int32,
  end_line : Int32,
  end_col : Int32,
) -> Span {
  { start_line, start_col, end_line, end_col, }
}

///|
fn is_ident_start(ch : Char) -> Bool {
  (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || ch == '_'
}

///|
fn is_ident_char(ch : Char) -> Bool {
  is_ident_start(ch) || (ch >= '0' && ch <= '9')
}

///|
/// Lex `src` into tokens plus collected (non-fatal) diagnostics.

///|
pub fn lex(src : String) -> LexResult {
  let chars : Array[Char] = []
  for ch in src {
    chars.push(ch)
  }
  let n = chars.length()
  let tokens : Array[Token] = []
  let diags : Array[LexDiag] = []
  let mut i = 0
  let mut line = 1
  let mut col = 1
  let sb = StringBuilder()
  while i < n {
    let ch = chars[i]
    // whitespace
    if ch == ' ' || ch == '\t' || ch == '\r' {
      i += 1
      col += 1
      continue
    }
    if ch == '\n' {
      i += 1
      line += 1
      col = 1
      continue
    }
    // line comments: count leading slashes
    if ch == '/' && i + 1 < n && chars[i + 1] == '/' {
      let sl = line
      let sc = col
      let mut slashes = 0
      while i < n && chars[i] == '/' {
        slashes += 1
        i += 1
        col += 1
      }
      sb.reset()
      while i < n && chars[i] != '\n' {
        sb.write_char(chars[i])
        i += 1
        col += 1
      }
      tokens.push(
        LineComment(slashes, sb.to_string(), span_of(sl, sc, line, col)),
      )
      continue
    }
    // block comments with nesting
    if ch == '/' && i + 1 < n && chars[i + 1] == '*' {
      let sl = line
      let sc = col
      i += 2
      col += 2
      let mut depth = 1
      sb.reset()
      while i < n && depth > 0 {
        let c = chars[i]
        if c == '/' && i + 1 < n && chars[i + 1] == '*' {
          depth += 1
          sb.write_char('/')
          sb.write_char('*')
          i += 2
          col += 2
          continue
        }
        if c == '*' && i + 1 < n && chars[i + 1] == '/' {
          depth -= 1
          if depth > 0 {
            sb.write_char('*')
            sb.write_char('/')
          }
          i += 2
          col += 2
          continue
        }
        if c == '\n' {
          line += 1
          col = 1
        } else {
          col += 1
        }
        sb.write_char(c)
        i += 1
      }
      let sp = span_of(sl, sc, line, col)
      if depth > 0 {
        diags.push(UnclosedBlockComment(sp))
      }
      tokens.push(BlockComment(sb.to_string(), sp))
      continue
    }
    // string literal with escapes and \{...} interpolation (nested quotes
    // inside interpolation are treated as string syntax)
    if ch == '"' {
      let sl = line
      let sc = col
      i += 1
      col += 1
      sb.reset()
      let mut closed = false
      let interp : Array[Int32] = [] // brace depths of open \{ } scopes
      let mut depth = 0
      while i < n {
        let c = chars[i]
        if c == '\\' && i + 1 < n {
          let nxt = chars[i + 1]
          if nxt == '{' {
            interp.push(depth)
            depth += 1
            sb.write_char('\\')
            sb.write_char('{')
            i += 2
            col += 2
            continue
          }
          sb.write_char(c)
          sb.write_char(nxt)
          i += 2
          col += 2
          continue
        }
        if depth > 0 {
          // inside interpolation: treat quotes as string syntax by pushing
          // a nested string scope marker via negative depth sentinel
          if c == '"' {
            // nested quote inside interpolation: scan a nested literal
            col += 1
            i += 1
            sb.write_char('"')
            while i < n {
              let c2 = chars[i]
              if c2 == '\\' && i + 1 < n {
                sb.write_char(c2)
                sb.write_char(chars[i + 1])
                i += 2
                col += 2
                continue
              }
              if c2 == '"' {
                sb.write_char('"')
                i += 1
                col += 1
                break
              }
              if c2 == '\n' {
                line += 1
                col = 1
              } else {
                col += 1
              }
              sb.write_char(c2)
              i += 1
            }
            continue
          }
          if c == '{' {
            depth += 1
            sb.write_char(c)
            i += 1
            col += 1
            continue
          }
          if c == '}' {
            depth -= 1
            sb.write_char(c)
            i += 1
            col += 1
            if depth == 0 && interp.length() > 0 {
              ignore(interp.pop())
            }
            continue
          }
          if c == '\n' {
            line += 1
            col = 1
          } else {
            col += 1
          }
          sb.write_char(c)
          i += 1
          continue
        }
        if c == '"' {
          closed = true
          i += 1
          col += 1
          break
        }
        if c == '\n' {
          // unterminated string: recover at end of line
          break
        }
        sb.write_char(c)
        i += 1
        col += 1
      }
      let sp = span_of(sl, sc, line, col)
      if !closed {
        diags.push(UnclosedString(sp))
      }
      tokens.push(StringLit(sb.to_string(), sp))
      continue
    }
    // char literal
    if ch == '\'' {
      let sl = line
      let sc = col
      i += 1
      col += 1
      sb.reset()
      let mut closed = false
      while i < n {
        let c = chars[i]
        if c == '\\' && i + 1 < n {
          sb.write_char(c)
          sb.write_char(chars[i + 1])
          i += 2
          col += 2
          continue
        }
        if c == '\'' {
          closed = true
          i += 1
          col += 1
          break
        }
        if c == '\n' {
          break
        }
        sb.write_char(c)
        i += 1
        col += 1
      }
      let sp = span_of(sl, sc, line, col)
      if !closed {
        diags.push(UnclosedChar(sp))
      }
      tokens.push(CharLit(sb.to_string(), sp))
      continue
    }
    // identifier / keyword
    if is_ident_start(ch) {
      let sl = line
      let sc = col
      sb.reset()
      while i < n && is_ident_char(chars[i]) {
        sb.write_char(chars[i])
        i += 1
        col += 1
      }
      tokens.push(Ident(sb.to_string(), span_of(sl, sc, line, col - 1)))
      continue
    }
    // attribute hash
    if ch == '#' {
      let sp = span_of(line, col, line, col)
      tokens.push(Hash(sp))
      i += 1
      col += 1
      continue
    }
    // any other single character as punctuation
    let sp = span_of(line, col, line, col)
    tokens.push(Punct(ch.to_string(), sp))
    i += 1
    col += 1
  }
  tokens.push(Eof(span_of(line, col, line, col)))
  { tokens, diags, }
}
