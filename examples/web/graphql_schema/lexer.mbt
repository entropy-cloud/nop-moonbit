/// W9：手写 lexer（schema 子集 token 集）。
/// INV-L0：非法字符/未终止字符串记录错误并产出 TIllegal 同步 token，
/// 不中断整段词法——错误收集交给 parser 统一上报（承袭 eql_subset INV-L4 面）。
/// 白名单面外：块字符串 `"""`（description 用）不入文法面，记 IllegalToken。

///|
/// token 种类：名称/字面量 + 标点
#derive(Eq, Debug)
pub(all) enum Token {
  TIdent(String)
  TInt(Int32)
  TFloat(Double)
  TString(String)
  TBang
  TLParen
  TRParen
  TLCurly
  TRCurly
  TColon
  TEq
  TLBracket
  TRBracket
  TComma
  TIllegal
  TEOF
}

///|
/// 带源码位置的 token
#derive(Eq, Debug)
pub(all) struct Tok {
  tok : Token
  pos : Int32
}

///|
fn is_ident_start(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
}

///|
fn is_ident_char(c : Char) -> Bool {
  is_ident_start(c) || (c >= '0' && c <= '9')
}

///|
fn is_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
fn digits_to_int(src : String, start : Int32, end : Int32) -> Int32 {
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
fn digits_to_float(src : String, start : Int32, end : Int32) -> Double {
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
/// 词法分析：产出 token 流；非法字符记入 errs（IllegalToken）后产出 TIllegal 继续。
/// 字符串字面量用双引号，支持 \" \\ \n \t 转义；未终止记 UnterminatedString。
pub fn lex(src : String, errs : Array[ParseError]) -> Array[Tok] {
  let toks : Array[Tok] = []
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
    if is_ident_start(c) {
      let mut j = i + 1
      while j < len {
        match src.get_char(j) {
          Some(ch) if is_ident_char(ch) => j = j + 1
          _ => break
        }
      }
      let word = src[i:j].to_owned()
      toks.push(Tok::{ tok: TIdent(word), pos: i, })
      i = j
      continue
    }
    if is_digit(c) {
      let mut j = i
      while j < len {
        match src.get_char(j) {
          Some(ch) if is_digit(ch) => j = j + 1
          _ => break
        }
      }
      let mut is_float = false
      if j + 1 < len {
        match (src.get_char(j), src.get_char(j + 1)) {
          (Some('.'), Some(ch)) if is_digit(ch) => {
            is_float = true
            j = j + 1
            while j < len {
              match src.get_char(j) {
                Some(ch) if is_digit(ch) => j = j + 1
                _ => break
              }
            }
          }
          _ => ()
        }
      }
      if is_float {
        toks.push(Tok::{ tok: TFloat(digits_to_float(src, i, j)), pos: i, })
      } else {
        toks.push(Tok::{ tok: TInt(digits_to_int(src, i, j)), pos: i, })
      }
      i = j
      continue
    }
    if c == '"' {
      // 块字符串白名单外：先于普通字符串检测
      if src.get_char(i + 1) == Some('"') && src.get_char(i + 2) == Some('"') {
        errs.push(ParseError::{
          kind: IllegalToken,
          message: "块字符串/description 不在文法面",
          pos: i,
        })
        toks.push(Tok::{ tok: TIllegal, pos: i, })
        i = i + 3
        continue
      }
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
      if closed == false {
        errs.push(ParseError::{
          kind: UnterminatedString,
          message: "未终止的字符串",
          pos: i,
        })
        toks.push(Tok::{ tok: TIllegal, pos: i, })
        i = j
        continue
      }
      toks.push(Tok::{ tok: TString(sb.to_string()), pos: i, })
      i = j
      continue
    }
    let (tok, width) : (Token, Int32) = match c {
      '!' => (TBang, 1)
      '(' => (TLParen, 1)
      ')' => (TRParen, 1)
      '{' => (TLCurly, 1)
      '}' => (TRCurly, 1)
      ':' => (TColon, 1)
      '=' => (TEq, 1)
      '[' => (TLBracket, 1)
      ']' => (TRBracket, 1)
      _ => {
        errs.push(ParseError::{
          kind: IllegalToken,
          message: "非法字符: \{c}",
          pos: i,
        })
        (TIllegal, 1)
      }
    }
    toks.push(Tok::{ tok, pos: i, })
    i = i + width
  }
  toks.push(Tok::{ tok: TEOF, pos: len, })
  toks
}
