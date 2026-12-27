/// nop-compat runner core — comparators (owner doc §5).
///
/// json-normalized: object key order irrelevant, array order significant,
/// null vs missing vs "" vs [] all distinct, no implicit type conversion, and
/// numbers compared as **exact rationals via their source lexemes** — no
/// Double is ever consulted for json-normalized. A JSON number lexeme is
/// normalized into a canonical (sign, digits, decimal exponent) triple so
/// `1`, `1.0` and `1e0` are equal while `1e1000` and `1.1` keep their exact
/// distinction at arbitrary length.
///
/// text-exact / bytes-exact: codepoint / code-unit sequence equality.
///
/// numeric-close: explicitly declared IEEE-754 tolerance (absolute / ULP /
/// relative) — this comparator *is* the designated Double domain.

///|
/// Canonical form of a JSON number lexeme: `<sign><digits>e<exp>` where
/// digits has no leading/trailing zero and exp is the power-of-ten exponent
/// of the last digit. Zero canonicalizes to "0e0". Arbitrary length.
pub fn normalize_number_lexeme(lex : String) -> Result[String, String] {
  let mut i = 0
  let len = lex.length()
  let mut neg = false
  if lex.get_char(0) == Some('-') {
    neg = true
    i = 1
  }
  let int_digits = StringBuilder()
  while i < len {
    match lex.get_char(i) {
      Some(c) if is_digit(c) => {
        int_digits.write_char(c)
        i = i + 1
      }
      _ => break
    }
  }
  let frac_digits = StringBuilder()
  if i < len && lex.get_char(i) == Some('.') {
    i = i + 1
    while i < len {
      match lex.get_char(i) {
        Some(c) if is_digit(c) => {
          frac_digits.write_char(c)
          i = i + 1
        }
        _ => break
      }
    }
  }
  let mut exp = 0
  let mut exp_neg = false
  if i < len && (lex.get_char(i) == Some('e') || lex.get_char(i) == Some('E')) {
    i = i + 1
    if i < len && (lex.get_char(i) == Some('+') || lex.get_char(i) == Some('-')) {
      exp_neg = lex.get_char(i) == Some('-')
      i = i + 1
    }
    let digits = StringBuilder()
    while i < len {
      match lex.get_char(i) {
        Some(c) if is_digit(c) => {
          digits.write_char(c)
          i = i + 1
        }
        _ => break
      }
    }
    let dstr = digits.to_string()
    if dstr.length() == 0 {
      return Err("invalid number lexeme '\{lex}': empty exponent")
    }
    if dstr.length() > 9 {
      return Err("invalid number lexeme '\{lex}': exponent out of range")
    }
    let mut v = 0
    for j in 0..<dstr.length() {
      match dstr.get_char(j) {
        Some(c) => v = v * 10 + (c.to_int() - 48)
        None => ()
      }
    }
    exp = if exp_neg { -v } else { v }
  }
  if i != len {
    return Err("invalid number lexeme '\{lex}'")
  }
  if int_digits.to_string().length() == 0 {
    return Err("invalid number lexeme '\{lex}': missing integer digits")
  }
  // digits = int + frac; point position relative to end of digits = exp
  let digits = int_digits.to_string() + frac_digits.to_string()
  let mut exp10 = exp - frac_digits.to_string().length()
  // strip leading zeros
  let mut start = 0
  while start < digits.length() - 1 && digits.get_char(start) == Some('0') {
    start = start + 1
  }
  let mut body = substring(digits, start, digits.length())
  // zero?
  let mut all_zero = true
  for j in 0..<body.length() {
    match body.get_char(j) {
      Some('0') => ()
      Some(_) => {
        all_zero = false
        break
      }
      None => ()
    }
  }
  if all_zero {
    return Ok("0e0")
  }
  // strip trailing zeros
  let mut end = body.length()
  while end > 0 && body.get_char(end - 1) == Some('0') {
    end = end - 1
    exp10 = exp10 + 1
  }
  body = substring(body, 0, end)
  let sign = if neg { "-" } else { "" }
  Ok("\{sign}\{body}e\{exp10}")
}

///|
/// Source lexeme of a JSON number node (repr preserved by
/// `@json.parse(..., preserve_number_repr=true)`). Falls back to the Double
/// stringification only when no repr was carried (programmatically built
/// nodes).
pub fn json_number_lexeme(j : Json) -> Result[String, String] {
  match j {
    Json::Number(d, repr~) =>
      match repr {
        Some(s) => Ok(s)
        None => Ok(d.to_string())
      }
    other => Err("expected a JSON number, found \{json_type_name(other)}")
  }
}

///|
/// json-normalized comparator. Err only for malformed number lexemes.
pub fn json_normalized(a : Json, b : Json) -> Result[Bool, String] {
  match (a, b) {
    (Json::Null, Json::Null) => Ok(true)
    (Json::Null, _) => Ok(false)
    (_, Json::Null) => Ok(false)
    (Json::True, Json::True) => Ok(true)
    (Json::False, Json::False) => Ok(true)
    (Json::True, Json::False) | (Json::False, Json::True) => Ok(false)
    (Json::True, _) | (Json::False, _) => Ok(false)
    (_, Json::True) | (_, Json::False) => Ok(false)
    (Json::String(x), Json::String(y)) => Ok(x == y)
    (Json::String(_), _) => Ok(false)
    (_, Json::String(_)) => Ok(false)
    (Json::Number(_, ..), Json::Number(_, ..)) => {
      let la = match json_number_lexeme(a) {
        Ok(s) => s
        Err(e) => return Err(e)
      }
      let lb = match json_number_lexeme(b) {
        Ok(s) => s
        Err(e) => return Err(e)
      }
      let ca = match normalize_number_lexeme(la) {
        Ok(s) => s
        Err(e) => return Err(e)
      }
      let cb = match normalize_number_lexeme(lb) {
        Ok(s) => s
        Err(e) => return Err(e)
      }
      Ok(ca == cb)
    }
    (Json::Number(_, ..), _) => Ok(false)
    (_, Json::Number(_, ..)) => Ok(false)
    (Json::Array(xs), Json::Array(ys)) => {
      if xs.length() != ys.length() {
        return Ok(false)
      }
      for i in 0..<xs.length() {
        let ok = match json_normalized(xs[i], ys[i]) {
          Ok(v) => v
          Err(e) => return Err(e)
        }
        if !ok {
          return Ok(false)
        }
      }
      Ok(true)
    }
    (Json::Array(_), _) => Ok(false)
    (_, Json::Array(_)) => Ok(false)
    (Json::Object(ma), Json::Object(mb)) => {
      for k, va in ma {
        match mb.get(k) {
          Some(vb) => {
            let ok = match json_normalized(va, vb) {
              Ok(v) => v
              Err(e) => return Err(e)
            }
            if !ok {
              return Ok(false)
            }
          }
          None => return Ok(false)
        }
      }
      for k, _vb in mb {
        if ma.get(k) is None {
          return Ok(false)
        }
      }
      Ok(true)
    }
  }
}

///|
/// WI9 profile.excludePointers: remove the node addressed by an RFC 6901
/// pointer (object key deleted / array element spliced, re-indexing inherent).
/// A pointer that matches nothing is a no-op; Err only on a malformed
/// pointer. The whole-document pointer "" removes the entire document and
/// resolves to Json::null (WI16 F-3: JS recorder side aligned to the same
/// contract — never JS undefined). Mirrors the recorder's excludeJsonPointer
/// (compare.mjs) — duplication-of-verified-sync, exercised by runner_tests.mbt.
pub fn exclude_json_pointer(j : Json, pointer : String) -> Result[Json, String] {
  let tokens = match resolve_pointer_tokens(pointer) {
    Ok(t) => t
    Err(e) => return Err(e)
  }
  Ok(remove_at_pointer(j, tokens))
}

///|
fn remove_at_pointer(j : Json, tokens : Array[String]) -> Json {
  if tokens.length() == 0 {
    return Json::null()
  }
  let t = tokens[0]
  let rest : Array[String] = []
  for i in 1..<tokens.length() {
    rest.push(tokens[i])
  }
  match j {
    Json::Array(xs) => {
      let idx = match array_index_of(t, xs.length()) {
        Some(i) => i
        None => return j
      }
      let tmp : Array[Json] = []
      for k in 0..<xs.length() {
        if k != idx {
          tmp.push(xs[k])
        } else if rest.length() > 0 {
          tmp.push(remove_at_pointer(xs[k], rest))
        }
      }
      Json::array(Array::from_iter(tmp.iter()))
    }
    Json::Object(m) => {
      if m.get(t) is None {
        return j
      }
      let tmp : Array[(String, Json)] = []
      for k, v in m {
        if k == t {
          if rest.length() > 0 {
            tmp.push((k, remove_at_pointer(v, rest)))
          }
        } else {
          tmp.push((k, v))
        }
      }
      Json::object(Map::from_iter(tmp.iter()))
    }
    _ => j
  }
}

///|
fn array_index_of(t : String, len : Int32) -> Int32? {
  if t.length() == 0 || (t.length() > 1 && t.get_char(0) == Some('0')) {
    return None
  }
  let mut v = 0
  for i in 0..<t.length() {
    match t.get_char(i) {
      Some(c) if c >= '0' && c <= '9' => v = v * 10 + (c.to_int() - 48)
      _ => return None
    }
  }
  if v >= len {
    None
  } else {
    Some(v)
  }
}

///|
/// json-normalized comparison after removing the declared exclusion pointers
/// from BOTH sides (missing-after-exclusion compares equal — owner §5
/// "契约声明可忽略路径"): the corpus-level entry point for cases declaring
/// profile.excludePointers.
pub fn json_normalized_excluding(
  a : Json,
  b : Json,
  pointers : Array[String],
) -> Result[Bool, String] {
  let mut ca = a
  let mut cb = b
  for p in pointers {
    ca = match exclude_json_pointer(ca, p) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    cb = match exclude_json_pointer(cb, p) {
      Ok(v) => v
      Err(e) => return Err(e)
    }
  }
  json_normalized(ca, cb)
}

///|
/// text-exact: Unicode codepoint sequence equality.
pub fn text_exact(a : String, b : String) -> Bool {
  a == b
}

///|
/// bytes-exact: byte-sequence equality. The embed/file layer carries content
/// as strings, so this compares the code-unit sequences; binary content must
/// be decoded by the adapter before comparison.
pub fn bytes_exact(a : String, b : String) -> Bool {
  a == b
}

///|
/// Parse a number lexeme into an IEEE-754 Double (numeric-close domain
/// only; never used by json-normalized). Precision mechanism: the decimal
/// mantissa is accumulated as an integer (exact while <= 2^53) and scaled by
/// a single division/multiplication by an exactly representable power of ten
/// (10^0..10^22 are exact in IEEE-754), giving one final rounding step.
/// Beyond 10^22 or beyond 2^53 mantissa digits the result may drift by a few
/// ULPs — such cases must declare absolute/relative tolerance instead.
pub fn double_from_lexeme(lex : String) -> Result[Double, String] {
  let len = lex.length()
  let mut i = 0
  let mut neg = false
  if lex.get_char(0) == Some('-') {
    neg = true
    i = 1
  }
  let mut mant : Double = 0.0
  let mut seen_digit = false
  while i < len {
    match lex.get_char(i) {
      Some(c) if is_digit(c) => {
        // accumulate unconditionally (IEEE rounding keeps the nearest value);
        // precision is exact while mant <= 2^53
        mant = mant * 10.0 + (c.to_int() - 48).to_double()
        seen_digit = true
        i = i + 1
      }
      _ => break
    }
  }
  let mut frac_digits = 0
  if i < len && lex.get_char(i) == Some('.') {
    i = i + 1
    while i < len {
      match lex.get_char(i) {
        Some(c) if is_digit(c) => {
          mant = mant * 10.0 + (c.to_int() - 48).to_double()
          frac_digits = frac_digits + 1
          seen_digit = true
          i = i + 1
        }
        _ => break
      }
    }
  }
  let mut exp = 0
  if i < len && (lex.get_char(i) == Some('e') || lex.get_char(i) == Some('E')) {
    i = i + 1
    let mut exp_neg = false
    if i < len && (lex.get_char(i) == Some('+') || lex.get_char(i) == Some('-')) {
      exp_neg = lex.get_char(i) == Some('-')
      i = i + 1
    }
    let digits = StringBuilder()
    while i < len {
      match lex.get_char(i) {
        Some(c) if is_digit(c) => {
          digits.write_char(c)
          i = i + 1
        }
        _ => break
      }
    }
    let dstr = digits.to_string()
    if dstr.length() == 0 || dstr.length() > 9 {
      return Err("invalid number lexeme '\{lex}'")
    }
    let mut v = 0
    for j in 0..<dstr.length() {
      match dstr.get_char(j) {
        Some(c) => v = v * 10 + (c.to_int() - 48)
        None => ()
      }
    }
    exp = if exp_neg { -v } else { v }
  }
  if i != len || !seen_digit {
    return Err("invalid number lexeme '\{lex}'")
  }
  let scale = frac_digits - exp
  let mut v = mant
  if scale > 0 {
    v = v / pow10_exact(scale)
  } else if scale < 0 {
    v = v * pow10_exact(-scale)
  }
  Ok(if neg { -v } else { v })
}

///|
/// Exact IEEE-754 powers of ten for exponents 0..22.
fn pow10_exact(n : Int32) -> Double {
  let mut v : Double = 1.0
  let cap = if n > 22 { 22 } else { n }
  for _k in 0..<cap {
    v = v * 10.0
  }
  v
}

///|
fn pow2i(n : Int32) -> Double {
  let mut v : Double = 1.0
  if n >= 0 {
    for _k in 0..<n {
      v = v * 2.0
    }
  } else {
    for _k in 0..<-n {
      v = v / 2.0
    }
  }
  v
}

///|
/// Binary exponent e with 2^e <= |d| < 2^(e+1); d must be finite nonzero.
fn binary_exponent(d : Double) -> Int32 {
  let mut v = if d < 0.0 { -d } else { d }
  let mut e = 0
  while v < 1.0 {
    v = v * 2.0
    e = e - 1
  }
  while v >= 2.0 {
    v = v / 2.0
    e = e + 1
  }
  e
}

///|
/// ULP spacing of a finite Double at its binade: 2^(e-52). For zero this is
/// the smallest positive subnormal.
fn ulp_of(d : Double) -> Double {
  if d == 0.0 {
    return pow2i(-1074)
  }
  pow2i(binary_exponent(d) - 52)
}

///|
/// Neighbor of `x` one ULP toward `target` (finite IEEE-754 walk; exact away
/// from subnormal edges, guarded at the underflow edge).
fn next_toward(x : Double, target : Double) -> Double {
  if x == target {
    return x
  }
  let step = ulp_of(x)
  if step <= 0.0 || step.is_nan() {
    return target
  }
  if x == 0.0 {
    return if target > 0.0 { step } else { -step }
  }
  if target > x {
    let nx = x + step
    if nx == x {
      return target
    }
    nx
  } else {
    let nx = x - step
    if nx == x {
      return target
    }
    nx
  }
}

///|
fn is_signed_negative(d : Double) -> Bool {
  d != 0.0 && 1.0 / d < 0.0
}

///|
/// numeric-close comparator over two number lexemes with explicitly declared
/// IEEE-754 tolerances (owner §5): finite values accept absolute / ULP /
/// relative tolerances (at least one declared); NaN equals nothing unless
/// `nan_equals_nan` is true; infinities compare equal only to the same-sign
/// infinity; `-0.0` equals `0` unless `signed_zero` is true. ULP distance is
/// walked exactly via neighbor steps (capped at 65536 steps — beyond the cap
/// the case must use an absolute/relative tolerance instead).
pub fn numeric_close(
  a : String,
  b : String,
  absolute : Double?,
  ulp : Int32?,
  relative : Double?,
  nan_equals_nan~ : Bool = false,
  signed_zero~ : Bool = false,
) -> Result[Bool, String] {
  let da = match double_from_lexeme(a) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let db = match double_from_lexeme(b) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if da.is_nan() || db.is_nan() {
    return Ok(nan_equals_nan && da.is_nan() && db.is_nan())
  }
  if da == 0.0 && db == 0.0 {
    if signed_zero {
      return Ok(is_signed_negative(da) == is_signed_negative(db))
    }
    return Ok(true)
  }
  let inf_a = da.is_inf()
  let inf_b = db.is_inf()
  if inf_a || inf_b {
    if inf_a && inf_b {
      return Ok(da == db)
    }
    return Ok(false)
  }
  if absolute is Some(abs) {
    let diff = da - db
    return Ok((if diff < 0.0 { -diff } else { diff }) <= abs)
  }
  if relative is Some(rel) {
    let diff = da - db
    let mag = if diff < 0.0 { -diff } else { diff }
    let scale_a = if da < 0.0 { -da } else { da }
    let scale_b = if db < 0.0 { -db } else { db }
    let scale = if scale_a > scale_b { scale_a } else { scale_b }
    return Ok(mag <= rel * scale)
  }
  if ulp is Some(n) {
    let cap = if n > 65536 { 65536 } else { n }
    let mut cur = if da < db { da } else { db }
    let hi = if da < db { db } else { da }
    let mut steps = 0
    while cur != hi && steps < cap {
      cur = next_toward(cur, hi)
      steps = steps + 1
    }
    return Ok(cur == hi && steps <= n)
  }
  Err("numeric-close requires at least one declared tolerance")
}
