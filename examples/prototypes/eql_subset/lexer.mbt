/// WI27 原型：手写 lexer（EQL 子集 token 集）。非法字符记录错误并跳过，
/// 不产出 token——错误收集交给 parser 统一上报（INV-L4 面向前置收集）。

///|
/// token 种类：关键字 + 字面量 + 标点/运算符
#derive(Eq, Debug)
pub(all) enum Token {
  TSelect
  TDistinct
  TFrom
  TWhere
  TAnd
  TOr
  TIn
  TIs
  TNull
  TLike
  TNot
  TOrder
  TBy
  TAsc
  TDesc
  TLimit
  TOffset
  TTrue
  TFalse
  TIdent(String)
  TInt(Int64)
  TDec(@vae.Dec)
  TStr(String)
  TComma
  TLParen
  TRParen
  TEq
  TNe
  TLt
  TLe
  TGt
  TGe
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
/// 纯数字串（无小数点）→ Int64
fn int_from_digits(s : String) -> Int64? {
  let mut v : Int64 = 0L
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some(c) if is_digit(c) => v = v * 10L + (c.to_int() - 48).to_int64()
      _ => return None
    }
  }
  Some(v)
}

///|
/// 关键字识别；非关键字回落为标识符
fn keyword_or_ident(word : String) -> Token {
  match word {
    "SELECT" => TSelect
    "DISTINCT" => TDistinct
    "FROM" => TFrom
    "WHERE" => TWhere
    "AND" => TAnd
    "OR" => TOr
    "IN" => TIn
    "IS" => TIs
    "NULL" => TNull
    "LIKE" => TLike
    "NOT" => TNot
    "ORDER" => TOrder
    "BY" => TBy
    "ASC" => TAsc
    "DESC" => TDesc
    "LIMIT" => TLimit
    "OFFSET" => TOffset
    "TRUE" => TTrue
    "FALSE" => TFalse
    _ => TIdent(word)
  }
}

///|
/// 词法分析：产出 token 流；非法字符记入 errs（IllegalToken）后跳过。
/// 字符串字面量用单引号，'' 为引号转义。
pub fn lex(src : String, errs : Array[ParseError]) -> Array[Tok] {
  let toks : Array[Tok] = []
  let len = src.length()
  let mut i = 0
  while i < len {
    let c = match src.get_char(i) {
      Some(ch) => ch
      None => break
    }
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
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
      toks.push(Tok::{ tok: keyword_or_ident(word), pos: i, })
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
      let mut is_dec = false
      if j + 1 < len {
        match (src.get_char(j), src.get_char(j + 1)) {
          (Some('.'), Some(ch)) if is_digit(ch) => {
            is_dec = true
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
      let raw = src[i:j].to_owned()
      if is_dec {
        match @vae.dec_parse(raw) {
          Some(d) => toks.push(Tok::{ tok: TDec(d), pos: i, })
          None =>
            errs.push(ParseError::{
              kind: IllegalToken,
              message: "非法数字字面量: \{raw}",
              pos: i,
            })
        }
      } else {
        match int_from_digits(raw) {
          Some(v) => toks.push(Tok::{ tok: TInt(v), pos: i, })
          None =>
            errs.push(ParseError::{
              kind: IllegalToken,
              message: "非法整数字面量: \{raw}",
              pos: i,
            })
        }
      }
      i = j
      continue
    }
    match c {
      '\'' => {
        let sb = StringBuilder()
        let mut j = i + 1
        let mut closed = false
        while j < len {
          match src.get_char(j) {
            Some('\'') =>
              if j + 1 < len && src.get_char(j + 1) == Some('\'') {
                sb.write_char('\'')
                j = j + 2
              } else {
                closed = true
                j = j + 1
                break
              }
            Some(ch) => {
              sb.write_char(ch)
              j = j + 1
            }
            None => j = j + 1
          }
        }
        if closed == false {
          errs.push(ParseError::{
            kind: IncompleteExpr,
            message: "字符串字面量未闭合",
            pos: i,
          })
        }
        toks.push(Tok::{ tok: TStr(sb.to_string()), pos: i, })
        i = j
      }
      '(' => {
        toks.push(Tok::{ tok: TLParen, pos: i, })
        i = i + 1
      }
      ')' => {
        toks.push(Tok::{ tok: TRParen, pos: i, })
        i = i + 1
      }
      ',' => {
        toks.push(Tok::{ tok: TComma, pos: i, })
        i = i + 1
      }
      '=' => {
        toks.push(Tok::{ tok: TEq, pos: i, })
        i = i + 1
      }
      '<' =>
        if i + 1 < len &&
          (src.get_char(i + 1) == Some('=') || src.get_char(i + 1) == Some('>')) {
          let ne = src.get_char(i + 1) == Some('>')
          toks.push(Tok::{ tok: if ne { TNe } else { TLe }, pos: i, })
          i = i + 2
        } else {
          toks.push(Tok::{ tok: TLt, pos: i, })
          i = i + 1
        }
      '>' =>
        if i + 1 < len && src.get_char(i + 1) == Some('=') {
          toks.push(Tok::{ tok: TGe, pos: i, })
          i = i + 2
        } else {
          toks.push(Tok::{ tok: TGt, pos: i, })
          i = i + 1
        }
      '!' =>
        if i + 1 < len && src.get_char(i + 1) == Some('=') {
          toks.push(Tok::{ tok: TNe, pos: i, })
          i = i + 2
        } else {
          toks.push(Tok::{ tok: TIllegal, pos: i, })
          i = i + 1
        }
      _ => {
        toks.push(Tok::{ tok: TIllegal, pos: i, })
        i = i + 1
      }
    }
  }
  toks.push(Tok::{ tok: TEOF, pos: len, })
  toks
}
