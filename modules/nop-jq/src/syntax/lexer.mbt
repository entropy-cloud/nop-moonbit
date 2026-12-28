/// nop-jq syntax 包：词法器（INV-Q2）。手写单遍扫描，`#` 注释跳过。
/// jq 1.7.1 规范语义；上游 JqLexer 仅结构参照。

///|
priv enum Tok {
  TDot
  TField(String)
  TLBrack
  TRBrack
  TLBrace
  TRBrace
  TLParen
  TRParen
  TColon
  TSemi
  TComma
  TPipe
  TAlt
  TQuestion
  TLT
  TLe
  TGT
  TGe
  TEq
  TNe
  TPlus
  TMinus
  TStar
  TSlash
  TPercent
  TIdent(String)
  TVar(String)
  TNum(@value.Value)
  TStr(String)
  TEnd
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
fn is_hex(c : Char) -> Bool {
  is_digit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')
}

///|
fn hex_val(c : Char) -> Int32 {
  if is_digit(c) {
    c.to_int() - 48
  } else if c >= 'a' && c <= 'f' {
    c.to_int() - 87
  } else {
    c.to_int() - 55
  }
}

///|
/// 指数数字串 → Int
fn exp_of_digits(s : String) -> Int32 {
  let mut v = 0
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some(c) if is_digit(c) => v = v * 10 + (c.to_int() - 48)
      _ => ()
    }
  }
  v
}

///|
fn parse_fail(text~ : String, pos~ : Int32) -> JqError {
  JqError::EParse(msg=text, pos=pos.to_int())
}

///|
/// 纯数字串（可带负号，无小数点/指数）→ Int64
fn int64_of_digits(s : String) -> Int64? {
  let neg = s.get_char(0) == Some('-')
  let start = if neg { 1 } else { 0 }
  let mut v : Int64 = 0
  for i in start..<s.length() {
    match s.get_char(i) {
      Some(c) if is_digit(c) => v = v * 10 + (c.to_int() - 48).to_int64()
      _ => return None
    }
  }
  Some(if neg { -v } else { v })
}

///|
/// 数字字面量：mantissa（可含小数点）+ 十进制指数 → VInt/VDec（指数展开为定点/整数，不引入 double）
fn number_value(mant~ : String, exp~ : Int32) -> @value.Value {
  let digits = StringBuilder()
  let mut scale = 0
  let mut dot = false
  for i in 0..<mant.length() {
    let c = mant.get_char(i).unwrap()
    if c == '.' {
      dot = true
    } else {
      digits.write_char(c)
      if dot {
        scale = scale + 1
      }
    }
  }
  let mut new_scale = scale - exp
  let u0 = int64_of_digits(digits.to_string()).unwrap()
  let mut u = u0
  while new_scale > 0 && u != 0 && u % 10 == 0 {
    u = u / 10
    new_scale = new_scale - 1
  }
  if new_scale <= 0 {
    let mut v = u
    for _i in 0..<-new_scale {
      v = v * 10
    }
    @value.VInt(v)
  } else {
    @value.VDec(@value.Dec::{ unscaled: u, scale: new_scale, })
  }
}

///|
fn lex_string(text~ : String, pos~ : Array[Int32]) -> String raise {
  let sb = StringBuilder()
  let n = text.length()
  // pos[0] 指向开引号后一格
  while pos[0] < n {
    let c = text.get_char(pos[0]).unwrap()
    if c == '"' {
      pos[0] = pos[0] + 1
      return sb.to_string()
    }
    if c == '\\' {
      pos[0] = pos[0] + 1
      if pos[0] >= n {
        raise parse_fail(text="unterminated string escape", pos=pos[0])
      }
      let e = text.get_char(pos[0]).unwrap()
      pos[0] = pos[0] + 1
      match e {
        '"' => sb.write_char('"')
        '\\' => sb.write_char('\\')
        '/' => sb.write_char('/')
        'b' => sb.write_char('\b')
        'f' => sb.write_char((12).unsafe_to_char())
        'n' => sb.write_char('\n')
        'r' => sb.write_char('\r')
        't' => sb.write_char('\t')
        'u' => {
          if pos[0] + 4 > n {
            raise parse_fail(text="bad \\u escape", pos=pos[0])
          }
          let mut cp = 0
          for _i in 0..<4 {
            let h = text.get_char(pos[0]).unwrap()
            if !is_hex(h) {
              raise parse_fail(text="bad \\u escape", pos=pos[0])
            }
            cp = cp * 16 + hex_val(h)
            pos[0] = pos[0] + 1
          }
          // 代理对合成
          if cp >= 0xD800 &&
            cp <= 0xDBFF &&
            pos[0] + 6 <= n &&
            text.get_char(pos[0]).unwrap() == '\\' &&
            text.get_char(pos[0] + 1).unwrap() == 'u' {
            let mut lo = 0
            let mut ok = true
            for j in 0..<4 {
              let h = text.get_char(pos[0] + 2 + j).unwrap()
              if !is_hex(h) {
                ok = false
                break
              }
              lo = lo * 16 + hex_val(h)
            }
            if ok && lo >= 0xDC00 && lo <= 0xDFFF {
              cp = 0x10000 + (cp - 0xD800) * 0x400 + (lo - 0xDC00)
              pos[0] = pos[0] + 6
            }
          }
          sb.write_char(cp.unsafe_to_char())
        }
        '(' =>
          raise parse_fail(
            text="string interpolation degraded (closed grammar)",
            pos=pos[0],
          )
        _ => raise parse_fail(text="bad string escape", pos=pos[0])
      }
    } else {
      sb.write_char(c)
      pos[0] = pos[0] + 1
    }
  }
  raise parse_fail(text="unterminated string", pos=pos[0])
}

///|
/// 全文扫描 → token 流（含 TEnd 哨兵）
fn lex(text : String) -> Array[Tok] raise {
  let toks : Array[Tok] = []
  let pos : Array[Int32] = [0]
  let n = text.length()
  while pos[0] < n {
    let c = text.get_char(pos[0]).unwrap()
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      pos[0] = pos[0] + 1
      continue
    }
    if c == '#' {
      while pos[0] < n {
        let cc = text.get_char(pos[0]).unwrap()
        pos[0] = pos[0] + 1
        if cc == '\n' {
          break
        }
      }
      continue
    }
    if c == '"' {
      pos[0] = pos[0] + 1
      let s = lex_string(text~, pos~)
      toks.push(TStr(s))
      continue
    }
    if c == '$' {
      pos[0] = pos[0] + 1
      let start = pos[0]
      while pos[0] < n && is_ident_char(text.get_char(pos[0]).unwrap()) {
        pos[0] = pos[0] + 1
      }
      if pos[0] == start {
        raise parse_fail(text="bad variable name", pos=pos[0])
      }
      let sb = StringBuilder()
      for i in start..<pos[0] {
        sb.write_char(text.get_char(i).unwrap())
      }
      toks.push(TVar(sb.to_string()))
      continue
    }
    if c == '@' {
      raise parse_fail(
        text="@format family degraded (closed grammar)",
        pos=pos[0],
      )
    }
    if is_digit(c) ||
      (
        c == '.' &&
        pos[0] + 1 < n &&
        is_digit(text.get_char(pos[0] + 1).unwrap())
      ) {
      let start = pos[0]
      let mut exp = 0
      while pos[0] < n &&
            (
              is_digit(text.get_char(pos[0]).unwrap()) ||
              text.get_char(pos[0]).unwrap() == '.'
            ) {
        pos[0] = pos[0] + 1
      }
      let mant_end = pos[0]
      if pos[0] < n &&
        (
          text.get_char(pos[0]).unwrap() == 'e' ||
          text.get_char(pos[0]).unwrap() == 'E'
        ) {
        let save = pos[0]
        pos[0] = pos[0] + 1
        let mut eneg = false
        if pos[0] < n &&
          (
            text.get_char(pos[0]).unwrap() == '+' ||
            text.get_char(pos[0]).unwrap() == '-'
          ) {
          eneg = text.get_char(pos[0]).unwrap() == '-'
          pos[0] = pos[0] + 1
        }
        let estart = pos[0]
        while pos[0] < n && is_digit(text.get_char(pos[0]).unwrap()) {
          pos[0] = pos[0] + 1
        }
        if pos[0] == estart {
          pos[0] = save
        } else {
          let sb = StringBuilder()
          for i in estart..<pos[0] {
            sb.write_char(text.get_char(i).unwrap())
          }
          exp = exp_of_digits(sb.to_string())
          if eneg {
            exp = -exp
          }
        }
      }
      let sb = StringBuilder()
      for i in start..<mant_end {
        sb.write_char(text.get_char(i).unwrap())
      }
      toks.push(TNum(number_value(mant=sb.to_string(), exp~)))
      continue
    }
    if c == '.' {
      if pos[0] + 1 < n && text.get_char(pos[0] + 1).unwrap() == '.' {
        raise parse_fail(
          text="recursive descent .. degraded (closed grammar)",
          pos=pos[0],
        )
      }
      if pos[0] + 1 < n && is_ident_start(text.get_char(pos[0] + 1).unwrap()) {
        pos[0] = pos[0] + 1
        let start = pos[0]
        while pos[0] < n && is_ident_char(text.get_char(pos[0]).unwrap()) {
          pos[0] = pos[0] + 1
        }
        let sb = StringBuilder()
        for i in start..<pos[0] {
          sb.write_char(text.get_char(i).unwrap())
        }
        toks.push(TField(sb.to_string()))
        continue
      }
      if pos[0] + 1 < n && text.get_char(pos[0] + 1).unwrap() == '"' {
        pos[0] = pos[0] + 2
        let s = lex_string(text~, pos~)
        toks.push(TField(s))
        continue
      }
      pos[0] = pos[0] + 1
      toks.push(TDot)
      continue
    }
    if is_ident_start(c) {
      let start = pos[0]
      while pos[0] < n && is_ident_char(text.get_char(pos[0]).unwrap()) {
        pos[0] = pos[0] + 1
      }
      let sb = StringBuilder()
      for i in start..<pos[0] {
        sb.write_char(text.get_char(i).unwrap())
      }
      toks.push(TIdent(sb.to_string()))
      continue
    }
    pos[0] = pos[0] + 1
    match c {
      '[' => toks.push(TLBrack)
      ']' => toks.push(TRBrack)
      '{' => toks.push(TLBrace)
      '}' => toks.push(TRBrace)
      '(' => toks.push(TLParen)
      ')' => toks.push(TRParen)
      ':' => toks.push(TColon)
      ';' => toks.push(TSemi)
      ',' => toks.push(TComma)
      '|' => toks.push(TPipe)
      '?' => toks.push(TQuestion)
      '+' => toks.push(TPlus)
      '-' => toks.push(TMinus)
      '*' => toks.push(TStar)
      '%' => toks.push(TPercent)
      '<' =>
        if pos[0] < n && text.get_char(pos[0]).unwrap() == '=' {
          pos[0] = pos[0] + 1
          toks.push(TLe)
        } else {
          toks.push(TLT)
        }
      '>' =>
        if pos[0] < n && text.get_char(pos[0]).unwrap() == '=' {
          pos[0] = pos[0] + 1
          toks.push(TGe)
        } else {
          toks.push(TGT)
        }
      '=' =>
        if pos[0] < n && text.get_char(pos[0]).unwrap() == '=' {
          pos[0] = pos[0] + 1
          toks.push(TEq)
        } else {
          raise parse_fail(
            text="assignment / update-assign degraded (closed grammar)",
            pos=pos[0],
          )
        }
      '!' =>
        if pos[0] < n && text.get_char(pos[0]).unwrap() == '=' {
          pos[0] = pos[0] + 1
          toks.push(TNe)
        } else {
          raise parse_fail(text="unexpected '!' (use not)", pos=pos[0])
        }
      '/' =>
        if pos[0] < n && text.get_char(pos[0]).unwrap() == '/' {
          pos[0] = pos[0] + 1
          toks.push(TAlt)
        } else {
          toks.push(TSlash)
        }
      _ => raise parse_fail(text="unexpected character", pos=pos[0] - 1)
    }
  }
  toks.push(TEnd)
  toks
}
