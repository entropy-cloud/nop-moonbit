/// StdDataType.convert projection — the conversion matrix subset exercised by
/// the text deserializer (ModelBasedTextRecordDeserializer.java:120-124
/// convertByStdDataType: null / STRING / ANY pass the string through; other
/// declared types convert). Upstream delegates to
/// ConvertHelper/SysConverterRegistry (nop-core); the matrix is hand-ported
/// here per the WI11 declared-unconsumed adjudication (d).

///|
/// Convert a value toward the declared StdDataType. Strings parse into the
/// target scalar; numeric values widen Int -> Long -> Float -> Double; the
/// passthrough set (String/Any or a None declaration) returns the value
/// unchanged. Failure = EConvertFailed(field, offending text).
pub fn std_convert(
  field_name : String,
  value : @m.Value,
  data_type : @m.StdDataType?,
) -> @m.Value raise MappingError {
  match data_type {
    None => value
    Some(@m.DTString) | Some(@m.DTAny) => value
    Some(@m.DTBoolean) =>
      match value {
        @m.VBool(b) => @m.VBool(b)
        @m.VString(s) =>
          match parse_bool(s) {
            Some(b) => @m.VBool(b)
            None => raise MappingError::EConvertFailed(field_name, s)
          }
        other => scalar_to_string(other) |> @m.VString
      }
    Some(@m.DTInt) =>
      match value {
        @m.VInt(n) => @m.VInt(n)
        @m.VFloat(f) => @m.VInt(f.to_int64())
        @m.VString(s) =>
          match parse_i64(s) {
            Some(n) => @m.VInt(n)
            None => raise MappingError::EConvertFailed(field_name, s)
          }
        other => scalar_to_string(other) |> @m.VString
      }
    Some(@m.DTLong) =>
      match value {
        @m.VInt(n) => @m.VInt(n)
        @m.VFloat(f) => @m.VInt(f.to_int64())
        @m.VString(s) =>
          match parse_i64(s) {
            Some(n) => @m.VInt(n)
            None => raise MappingError::EConvertFailed(field_name, s)
          }
        other => scalar_to_string(other) |> @m.VString
      }
    Some(@m.DTFloat) | Some(@m.DTDouble) =>
      match value {
        @m.VInt(n) => @m.VFloat(n.to_double())
        @m.VFloat(f) => @m.VFloat(f)
        @m.VString(s) =>
          match parse_f64(s) {
            Some(f) => @m.VFloat(f)
            None => raise MappingError::EConvertFailed(field_name, s)
          }
        other => scalar_to_string(other) |> @m.VString
      }
  }
}

///|
fn scalar_to_string(v : @m.Value) -> String {
  match v {
    @m.VNull => "null"
    @m.VBool(true) => "true"
    @m.VBool(false) => "false"
    @m.VInt(n) => n.to_string()
    @m.VFloat(f) => f.to_string()
    @m.VString(s) => s
    @m.VList(_) | @m.VMap(_) => ""
  }
}

///|
fn parse_bool(s : String) -> Bool? {
  match s {
    "true" | "TRUE" | "True" | "1" => Some(true)
    "false" | "FALSE" | "False" | "0" => Some(false)
    _ => None
  }
}

///|
fn parse_i64(s : String) -> Int64? {
  if s == "" {
    return None
  }
  let mut acc : Int64 = 0L
  let mut i = 0
  let chars = if s[0].to_int() == 45 { 45 } else { 43 }
  let start = if chars == 45 { 1 } else { 0 }
  if start == 1 && s.length() == 1 {
    return None
  }
  let mut digits = 0
  i = start
  while i < s.length() {
    let code = s[i].to_int()
    if code >= 48 && code <= 57 {
      acc = acc * 10L + (code - 48).to_int64()
      digits = digits + 1
      if digits > 19 {
        return None
      }
    } else {
      return None
    }
    i = i + 1
  }
  if digits == 0 {
    return None
  }
  Some(if chars == 45 { -acc } else { acc })
}

///|
fn parse_f64(s : String) -> Double? {
  if s == "" {
    return None
  }
  // shape check: digits, optional sign, optional '.', optional exponent
  let mut seen_digit = false
  let mut seen_dot = false
  let mut seen_exp = false
  let mut i = 0
  let n = s.length()
  let mut body_start = 0
  if n > 0 && (s[0].to_int() == 43 || s[0].to_int() == 45) {
    body_start = 1
  }
  i = body_start
  while i < n {
    let code = s[i].to_int()
    if code >= 48 && code <= 57 {
      seen_digit = true
    } else if code == 46 && !seen_dot && !seen_exp {
      seen_dot = true
    } else if (code == 101 || code == 69) && seen_digit && !seen_exp {
      seen_exp = true
      seen_digit = false
    } else if (code == 43 || code == 45) &&
      i > body_start &&
      (s[i - 1].to_int() == 101 || s[i - 1].to_int() == 69) {
      // exponent sign
    } else {
      return None
    }
    i = i + 1
  }
  if !seen_digit {
    return None
  }
  Some(parse_double_value(s))
}

///|
/// Manual double parse (shape already validated by parse_f64): sign, digits,
/// optional fraction, optional exponent.
fn parse_double_value(s : String) -> Double {
  let mut sign = 1.0
  let mut i = 0
  if s[i].to_int() == 43 {
    i = i + 1
  } else if s[i].to_int() == 45 {
    sign = -1.0
    i = i + 1
  }
  let mut mant = 0.0
  let mut frac_scale = 0.0
  let mut exp = 0
  let n = s.length()
  let mut seen_dot = false
  while i < n {
    let code = s[i].to_int()
    if code >= 48 && code <= 57 {
      mant = mant * 10.0 + (code - 48).to_double()
      if seen_dot {
        frac_scale = frac_scale + 1.0
      }
    } else if code == 46 {
      seen_dot = true
    } else if code == 101 || code == 69 {
      i = i + 1
      let mut esign = 1
      if i < n && s[i].to_int() == 43 {
        i = i + 1
      } else if i < n && s[i].to_int() == 45 {
        esign = -1
        i = i + 1
      }
      let mut ev = 0
      while i < n {
        ev = ev * 10 + (s[i].to_int() - 48)
        i = i + 1
      }
      exp = esign * ev
      break
    }
    i = i + 1
  }
  sign * mant / pow10d(frac_scale) * pow10i(exp)
}

///|
fn pow10d(n : Double) -> Double {
  let mut r = 1.0
  let mut k = 0
  while k < n.to_int() {
    r = r * 10.0
    k = k + 1
  }
  r
}

///|
fn pow10i(n : Int32) -> Double {
  let mut r = 1.0
  let mut k = 0
  let mut m = n
  while m < 0 {
    r = r / 10.0
    m = m + 1
  }
  while k < m {
    r = r * 10.0
    k = k + 1
  }
  r
}

///|
/// Prop-path get (upstream getPropByName over BeanTool/IVariableScope complex
/// property paths): "a.b.c" descends nested @m.VMap levels; a missing hop
/// resolves to None.
pub fn get_prop_path(
  source : Map[String, @m.Value],
  path : String,
) -> @m.Value? {
  let segs : Array[String] = []
  let buf = StringBuilder()
  for i in 0..<path.length() {
    let code = path[i].to_int()
    if code == 46 {
      segs.push(buf.to_string())
      buf.reset()
    } else {
      buf.write_char(Int32::unsafe_to_char(code))
    }
  }
  segs.push(buf.to_string())
  let mut cur : @m.Value? = Some(@m.VMap(source))
  for seg in segs {
    match cur {
      Some(@m.VMap(m)) => cur = m.get(seg)
      _ => return None
    }
  }
  cur
}
