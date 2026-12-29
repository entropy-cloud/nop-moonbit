/// W10-graphql-exec（api WI2）：请求文档 lexer——`@gql.lex`（SDL 子集）的
/// 超集，仅本包使用。差异面：`$var`（DVar）、`@`（DAt，指令名跟 ident）、
/// `...`（DSpread，fragment spread / inline fragment 判定面）、`!`（DBang，
/// 变量定义非空类型面）。其余 token/字面量/转义语义承袭 schema lexer
/// （字符串 `\"` `\\` `\n` `\t`；非法字符记 err + DIllegal 同步继续；逗号按
/// GraphQL 语义跳过）。`-`（负数无 token）与块字符串仍入 DIllegal 拒绝面。

///|
#derive(Eq, Debug)
pub(all) enum DTok {
  DIdent(String)
  DInt(Int32)
  DFloat(Double)
  DString(String)
  DVar(String)
  DAt
  DSpread
  DBang
  DLParen
  DRParen
  DLCurly
  DRCurly
  DColon
  DEq
  DLBracket
  DRBracket
  DIllegal
  DEOF
}

///|
#derive(Eq, Debug)
pub(all) struct DTokPos {
  tok : DTok
  pos : Int32
}

///|
fn is_doc_ident_start(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
}

///|
fn is_doc_ident_char(c : Char) -> Bool {
  is_doc_ident_start(c) || (c >= '0' && c <= '9')
}

///|
fn is_doc_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
fn doc_digits_int(src : String, start : Int32, end : Int32) -> Int32 {
  let mut v = 0
  for i in start..<end {
    match src.get_char(i) {
      Some(c) => v = v * 10 + (c.to_int() - 48)
      None => ()
    }
  }
  v
}

///|
fn doc_digits_float(src : String, start : Int32, end : Int32) -> Double {
  let mut v = 0.0
  let mut dot_seen = false
  let mut scale = 1.0
  for i in start..<end {
    match src.get_char(i) {
      Some('.') => dot_seen = true
      Some(c) =>
        if dot_seen {
          scale = scale / 10.0
          v = v + (c.to_int() - 48).to_double() * scale
        } else {
          v = v * 10.0 + (c.to_int() - 48).to_double()
        }
      None => ()
    }
  }
  v
}

///|
/// 请求文档词法分析。非法字符/未终止字符串记 `(message, pos)` 错误并产出
/// DIllegal 同步 token 继续扫描（错误收集交给 parser 统一上报，承袭 INV-L0）。
pub fn lex_doc(src : String, errs : Array[(String, Int32)]) -> Array[DTokPos] {
  let toks : Array[DTokPos] = []
  let len = src.length()
  let mut i = 0
  while i < len {
    let c = match src.get_char(i) {
      Some(ch) => ch
      None => break
    }
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == ',' {
      i = i + 1
      continue
    }
    if is_doc_ident_start(c) {
      let mut j = i + 1
      while j < len {
        match src.get_char(j) {
          Some(ch) if is_doc_ident_char(ch) => j = j + 1
          _ => break
        }
      }
      toks.push(DTokPos::{ tok: DIdent(src[i:j].to_owned()), pos: i, })
      i = j
      continue
    }
    if is_doc_digit(c) {
      let mut j = i
      while j < len {
        match src.get_char(j) {
          Some(ch) if is_doc_digit(ch) => j = j + 1
          _ => break
        }
      }
      let mut is_float = false
      if j + 1 < len {
        match (src.get_char(j), src.get_char(j + 1)) {
          (Some('.'), Some(ch)) if is_doc_digit(ch) => {
            is_float = true
            j = j + 1
            while j < len {
              match src.get_char(j) {
                Some(ch) if is_doc_digit(ch) => j = j + 1
                _ => break
              }
            }
          }
          _ => ()
        }
      }
      if is_float {
        toks.push(DTokPos::{ tok: DFloat(doc_digits_float(src, i, j)), pos: i, })
      } else {
        toks.push(DTokPos::{ tok: DInt(doc_digits_int(src, i, j)), pos: i, })
      }
      i = j
      continue
    }
    if c == '"' {
      let sb = StringBuilder()
      let mut j = i + 1
      let mut closed = false
      while j < len {
        match src.get_char(j) {
          Some('\\') =>
            if j + 1 < len {
              match src.get_char(j + 1) {
                Some('"') => {
                  sb.write_char('"')
                  j = j + 2
                }
                Some('\\') => {
                  sb.write_char('\\')
                  j = j + 2
                }
                Some('n') => {
                  sb.write_char('\n')
                  j = j + 2
                }
                Some('t') => {
                  sb.write_char('\t')
                  j = j + 2
                }
                Some(ch) => {
                  sb.write_char(ch)
                  j = j + 2
                }
                None => break
              }
            } else {
              break
            }
          Some('"') => {
            closed = true
            j = j + 1
            break
          }
          Some(ch) => {
            sb.write_char(ch)
            j = j + 1
          }
          None => break
        }
      }
      if !closed {
        errs.push(("unterminated string literal", i))
        toks.push(DTokPos::{ tok: DIllegal, pos: i, })
        i = j
        continue
      }
      toks.push(DTokPos::{ tok: DString(sb.to_string()), pos: i, })
      i = j
      continue
    }
    if c == '$' {
      let mut j = i + 1
      while j < len {
        match src.get_char(j) {
          Some(ch) if is_doc_ident_char(ch) => j = j + 1
          _ => break
        }
      }
      if j == i + 1 {
        errs.push(("bare `$` without variable name", i))
        toks.push(DTokPos::{ tok: DIllegal, pos: i, })
      } else {
        toks.push(DTokPos::{ tok: DVar(src[i + 1:j].to_owned()), pos: i, })
      }
      i = j
      continue
    }
    if c == '.' {
      if src.get_char(i + 1) == Some('.') && src.get_char(i + 2) == Some('.') {
        toks.push(DTokPos::{ tok: DSpread, pos: i, })
        i = i + 3
      } else {
        errs.push(("illegal character: .", i))
        toks.push(DTokPos::{ tok: DIllegal, pos: i, })
        i = i + 1
      }
      continue
    }
    let (tok, width) : (DTok, Int32) = match c {
      '@' => (DAt, 1)
      '!' => (DBang, 1)
      '(' => (DLParen, 1)
      ')' => (DRParen, 1)
      '{' => (DLCurly, 1)
      '}' => (DRCurly, 1)
      ':' => (DColon, 1)
      '=' => (DEq, 1)
      '[' => (DLBracket, 1)
      ']' => (DRBracket, 1)
      _ => {
        errs.push(("illegal character: \{c}", i))
        (DIllegal, 1)
      }
    }
    toks.push(DTokPos::{ tok, pos: i, })
    i = i + width
  }
  toks.push(DTokPos::{ tok: DEOF, pos: len, })
  toks
}
