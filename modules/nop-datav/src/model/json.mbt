/// Hand-written minimal JSON parser + value face. Upstream ScreenLayoutParser
/// parses snapshotContent via JsonTool (nop-core); this package declares
/// nop-core but consumes nothing (WI11 declared-unconsumed registration), so
/// the parse face is projected here natively. Scope: the layout/content JSON
/// actually carried by the datav config faces (objects/arrays/strings with
/// escapes incl \uXXXX / numbers / booleans / null). Non-object roots are
/// representable but layout parsing fails loud on them (upstream parity).

///|
pub(all) enum Json {
  JNull
  JBool(Bool)
  JNum(Double)
  JStr(String)
  JArr(Array[Json])
  JObj(Array[(String, Json)])
}

///|
priv struct JsonParser {
  chars : Array[Char]
  mut pos : Int32
}

///|
fn jerr(reason : String) -> DataError {
  EInvalidScreenLayout("JSON parse failed: \{reason}")
}

///|
fn parse_json(text : String) -> Json raise DataError {
  if text.is_empty() {
    raise jerr("snapshotContent is empty")
  }
  let chars : Array[Char] = []
  for ch in text {
    chars.push(ch)
  }
  let p = { chars, pos: 0, }
  skip_ws(p)
  let v = parse_value(p)
  skip_ws(p)
  if p.pos < p.chars.length() {
    raise jerr("trailing characters after JSON value")
  }
  v
}

///|
fn skip_ws(p : JsonParser) -> Unit {
  while p.pos < p.chars.length() {
    let c = p.chars[p.pos]
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      p.pos += 1
    } else {
      break
    }
  }
}

///|
fn peek(p : JsonParser) -> Char raise DataError {
  if p.pos >= p.chars.length() {
    raise jerr("unexpected end of input")
  }
  p.chars[p.pos]
}

///|
fn expect(p : JsonParser, c : Char) -> Unit raise DataError {
  if peek(p) != c {
    raise jerr("expected '\{c}' at offset \{p.pos}")
  }
  p.pos += 1
}

///|
fn parse_value(p : JsonParser) -> Json raise DataError {
  let c = peek(p)
  if c == '{' {
    return parse_object(p)
  }
  if c == '[' {
    return parse_array(p)
  }
  if c == '"' {
    return JStr(parse_string(p))
  }
  if c == 't' {
    parse_lit(p, "true")
    return JBool(true)
  }
  if c == 'f' {
    parse_lit(p, "false")
    return JBool(false)
  }
  if c == 'n' {
    parse_lit(p, "null")
    return JNull
  }
  if c == '-' || (c.to_int() >= 0x30 && c.to_int() <= 0x39) {
    return JNum(parse_number(p))
  }
  raise jerr("unexpected character '\{c}' at offset \{p.pos}")
}

///|
fn parse_lit(p : JsonParser, lit : String) -> Unit raise DataError {
  for ch in lit {
    if p.pos >= p.chars.length() || p.chars[p.pos] != ch {
      raise jerr("invalid literal at offset \{p.pos}")
    }
    p.pos += 1
  }
}

///|
fn parse_object(p : JsonParser) -> Json raise DataError {
  expect(p, '{')
  let entries : Array[(String, Json)] = []
  skip_ws(p)
  if peek(p) == '}' {
    p.pos += 1
    return JObj(entries)
  }
  while true {
    skip_ws(p)
    let key = parse_string(p)
    skip_ws(p)
    expect(p, ':')
    skip_ws(p)
    let value = parse_value(p)
    entries.push((key, value))
    skip_ws(p)
    let c = peek(p)
    if c == ',' {
      p.pos += 1
      continue
    }
    if c == '}' {
      p.pos += 1
      return JObj(entries)
    }
    raise jerr("expected ',' or '}' at offset \{p.pos}")
  } nobreak {
    JObj(entries)
  }
}

///|
fn parse_array(p : JsonParser) -> Json raise DataError {
  expect(p, '[')
  let items : Array[Json] = []
  skip_ws(p)
  if peek(p) == ']' {
    p.pos += 1
    return JArr(items)
  }
  while true {
    skip_ws(p)
    items.push(parse_value(p))
    skip_ws(p)
    let c = peek(p)
    if c == ',' {
      p.pos += 1
      continue
    }
    if c == ']' {
      p.pos += 1
      return JArr(items)
    }
    raise jerr("expected ',' or ']' at offset \{p.pos}")
  } nobreak {
    JArr(items)
  }
}

///|
fn parse_string(p : JsonParser) -> String raise DataError {
  expect(p, '"')
  let buf = StringBuilder()
  while true {
    if p.pos >= p.chars.length() {
      raise jerr("unterminated string")
    }
    let c = p.chars[p.pos]
    p.pos += 1
    if c == '"' {
      return buf.to_string()
    }
    if c == '\\' {
      if p.pos >= p.chars.length() {
        raise jerr("unterminated escape")
      }
      let e = p.chars[p.pos]
      p.pos += 1
      match e {
        '"' => buf.write_char('"')
        '\\' => buf.write_char('\\')
        '/' => buf.write_char('/')
        'b' => buf.write_char('\u{0008}')
        'f' => buf.write_char('\u{000C}')
        'n' => buf.write_char('\n')
        'r' => buf.write_char('\r')
        't' => buf.write_char('\t')
        'u' => {
          let mut code = 0
          for _i in 0..<4 {
            if p.pos >= p.chars.length() {
              raise jerr("bad \\u escape")
            }
            let h = hex_val(p.chars[p.pos])
            p.pos += 1
            code = code * 16 + h
          }
          buf.write_char(Int32::unsafe_to_char(code))
        }
        _ => raise jerr("bad escape \\\'\{e}'")
      }
    } else {
      buf.write_char(c)
    }
  }
  ""
}

///|
fn hex_val(c : Char) -> Int32 raise DataError {
  let code = c.to_int()
  if code >= 0x30 && code <= 0x39 {
    return code - 0x30
  }
  if code >= 0x61 && code <= 0x66 {
    return code - 0x61 + 10
  }
  if code >= 0x41 && code <= 0x46 {
    return code - 0x41 + 10
  }
  raise jerr("bad hex digit '\{c}'")
}

///|
fn parse_number(p : JsonParser) -> Double raise DataError {
  let start = p.pos
  if peek(p) == '-' {
    p.pos += 1
  }
  let mut digits = 0
  while p.pos < p.chars.length() &&
        p.chars[p.pos].to_int() >= 0x30 &&
        p.chars[p.pos].to_int() <= 0x39 {
    p.pos += 1
    digits += 1
  }
  if digits == 0 {
    raise jerr("bad number at offset \{start}")
  }
  if p.pos < p.chars.length() && p.chars[p.pos] == '.' {
    p.pos += 1
    let mut frac = 0
    while p.pos < p.chars.length() &&
          p.chars[p.pos].to_int() >= 0x30 &&
          p.chars[p.pos].to_int() <= 0x39 {
      p.pos += 1
      frac += 1
    }
    if frac == 0 {
      raise jerr("bad fraction at offset \{start}")
    }
  }
  if p.pos < p.chars.length() &&
    (p.chars[p.pos] == 'e' || p.chars[p.pos] == 'E') {
    p.pos += 1
    if p.pos < p.chars.length() &&
      (p.chars[p.pos] == '+' || p.chars[p.pos] == '-') {
      p.pos += 1
    }
    let mut exp = 0
    while p.pos < p.chars.length() &&
          p.chars[p.pos].to_int() >= 0x30 &&
          p.chars[p.pos].to_int() <= 0x39 {
      p.pos += 1
      exp += 1
    }
    if exp == 0 {
      raise jerr("bad exponent at offset \{start}")
    }
  }
  let tok = StringBuilder()
  for i in start..<p.pos {
    tok.write_char(p.chars[i])
  }
  num_from_token(tok.to_string())
}

/// Manual numeric projection (no core string->double builtin dependence in
/// this package's zero-import surface): [-]int[.frac][eE[+-]exp].

///|
fn num_from_token(tok : String) -> Double {
  let mut sign = 1.0
  let mut i = 0
  let chars : Array[Char] = []
  for ch in tok {
    chars.push(ch)
  }
  if chars[i] == '-' {
    sign = -1.0
    i += 1
  }
  let mut mant : Double = 0.0
  while i < chars.length() &&
        chars[i].to_int() >= 0x30 &&
        chars[i].to_int() <= 0x39 {
    mant = mant * 10.0 + (chars[i].to_int() - 0x30).to_double()
    i += 1
  }
  if i < chars.length() && chars[i] == '.' {
    i += 1
    let mut scale = 0.1
    while i < chars.length() &&
          chars[i].to_int() >= 0x30 &&
          chars[i].to_int() <= 0x39 {
      mant = mant + (chars[i].to_int() - 0x30).to_double() * scale
      scale = scale / 10.0
      i += 1
    }
  }
  let mut exponent = 0
  if i < chars.length() && (chars[i] == 'e' || chars[i] == 'E') {
    i += 1
    let mut esign = 1
    if chars[i] == '+' {
      i += 1
    } else if chars[i] == '-' {
      esign = -1
      i += 1
    }
    while i < chars.length() &&
          chars[i].to_int() >= 0x30 &&
          chars[i].to_int() <= 0x39 {
      i += 1
      // WI36 (WI35 F-1): saturate the accumulated magnitude at 400. Beyond
      // this bound the IEEE f64 result is already ±Inf / ±0.0 for any
      // mantissa, so clamping loses nothing and removes both wrap faces:
      // the Int32 wraparound to Int32::MIN ("1e2147483648" previously came
      // back as a silent 1.0) and the WI34 esign negation second wrap
      // ("1e-2147483648", same silent 1.0). The clamp also bounds the
      // near-hang digit loop ("1e99999999999").
      if exponent < 400 {
        exponent = exponent * 10 + (chars[i - 1].to_int() - 0x30)
        if exponent > 400 {
          exponent = 400
        }
      }
    }
    // WI34 (WI33 F-1): apply the exponent sign after digits are read
    // (safe since WI36: |exponent| <= 400, negation cannot overflow).
    if esign < 0 {
      exponent = -exponent
    }
  }

  // WI36 (WI35 F-1): apply the exponent per-step (multiply up / divide
  // down) so IEEE f64 saturation is natural: huge positive exponents
  // overflow to ±Inf, huge negative ones pass through the subnormal range
  // and underflow to ±0.0 — no precomputed 10^exp overflow face, and no
  // 0 * Inf NaN face for "0e<huge>" (zero mantissa stays zero).
  let mut result = sign * mant
  if exponent < 0 {
    for _k in 0..<-exponent {
      result = result / 10.0
    }
  } else {
    for _k in 0..<exponent {
      result = result * 10.0
    }
  }
  result
}

///|
pub fn json_get(v : Json, key : String) -> Json? {
  match v {
    JObj(entries) => {
      for pair in entries {
        if pair.0 == key {
          return Some(pair.1)
        }
      }
      None
    }
    _ => None
  }
}

///|
pub fn json_num(v : Json) -> Double? {
  match v {
    JNum(d) => Some(d)
    _ => None
  }
}

/// Integral-number projection for Int32 fields (canvas/widget coords): only
/// integral doubles within Int32 range convert (upstream Number.intValue()
/// semantic + explicit-fail on non-numeric).

///|
pub fn json_int(v : Json) -> Int32? {
  match v {
    JNum(d) => {
      let floored = d.floor()
      if d == floored && d >= -2147483648.0 && d <= 2147483647.0 {
        Some(floored.to_int())
      } else {
        None
      }
    }
    _ => None
  }
}

///|
pub fn json_str(v : Json) -> String? {
  match v {
    JStr(s) => Some(s)
    _ => None
  }
}
