// ContentType — RFC 2616 media-type parse core (Closed Adjudication (a)).
// Upstream citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD
// ancestor): nop-format/nop-ooxml/nop-ooxml-common/src/main/java/io/nop/
// ooxml/common/model/internal/ContentType.java (252 lines; type/subtype/
// parameters over token = 1*<CHAR except CTLs or separators>, rules
// M1.13/M1.14/M1.15 core). The upstream regex pipeline
// (patternTypeSubType / patternTypeSubTypeParams / patternParams) is
// projected to a hand-written scanner; java.util.Map parameter storage is
// projected to an insertion-ordered pair list (upstream HashMap order is
// unspecified — the ordered projection makes toString deterministic).

///|
/// Immutable MIME content type: type "/" subtype *( ";" parameter ).
#derive(Eq, Debug)
pub struct ContentType {
  typ : String
  sub_type : String
  params : Array[(String, String)]
}

///|
/// token = 1*<any CHAR except CTLs or separators> — separators
/// "(" | ")" | "<" | ">" | "@" | "," | ";" | ":" | "\" | <"> | "/" |
/// "[" | "]" | "?" | "=" | "{" | "}" | SP | HT; CHAR range 0x21-0x7E.
fn is_token_char(c : Char) -> Bool {
  let v = c.to_int()
  if v < 0x21 || v > 0x7E {
    return false
  }
  let seps = "()<>@,;:\\\"[]/?={}"
  !string_contains_char(seps, c)
}

///|
/// Read a maximal token run starting at i; returns the token and the next
/// index.
fn read_token(s : String, i : Int32) -> (String, Int32) {
  let buf = StringBuilder()
  let mut j = i
  while j < s.length() && is_token_char(s.get_char(j).unwrap()) {
    buf.write_char(s.get_char(j).unwrap())
    j += 1
  }
  (buf.to_string(), j)
}

///|
/// Upstream ContentType(String) constructor: parse the RFC 2616 media
/// type; malformed input -> Err(FailInvalidFormat) (upstream
/// InvalidFormatException "not compliant with RFC 2616").
pub fn parse_content_type(
  content_type : String,
) -> Result[ContentType, OoxmlFail] {
  let fail : Result[ContentType, OoxmlFail] = Err(
    FailInvalidFormat(
      "The specified content type '\{content_type}' is not compliant with RFC 2616: malformed content type.",
    ),
  )
  // type "/" subtype
  let (typ, i) = read_token(content_type, 0)
  let slash = i < content_type.length() &&
    content_type.get_char(i).unwrap() == '/'
  if typ.is_empty() || !slash {
    return fail
  }
  let (sub_type, j) = read_token(content_type, i + 1)
  if sub_type.is_empty() {
    return fail
  }
  let params : Array[(String, String)] = []
  // *( ";" parameter ) with parameter = token "=" ( token | quoted-token )
  let mut k = j
  while k < content_type.length() {
    if content_type.get_char(k).unwrap() != ';' {
      return fail
    }
    k += 1
    let (attr, k2) = read_token(content_type, k)
    let eq = k2 < content_type.length() &&
      content_type.get_char(k2).unwrap() == '='
    if attr.is_empty() || !eq {
      return fail
    }
    let mut m = k2 + 1
    let quoted = m < content_type.length() &&
      content_type.get_char(m).unwrap() == '"'
    if quoted {
      m += 1
    }
    let (value, k3) = read_token(content_type, m)
    if value.is_empty() {
      return fail
    }
    let mut k4 = k3
    if quoted {
      let close_ok = k4 < content_type.length()
      if !close_ok || content_type.get_char(k4).unwrap() != '"' {
        return fail
      }
      k4 += 1
    }
    params.push((attr, value))
    k = k4
  }
  Ok({ typ, sub_type, params, })
}

///|
/// Upstream toString(boolean) — type/subtype, optionally ";attr=value"
/// pairs in insertion order (deterministic projection of the upstream
/// HashMap iteration order).
pub fn ContentType::to_string_with(
  self : ContentType,
  with_params : Bool,
) -> String {
  let buf = StringBuilder()
  buf.write_string(self.typ)
  buf.write_char('/')
  buf.write_string(self.sub_type)
  if with_params {
    for pair in self.params {
      let (k, v) = pair
      buf.write_char(';')
      buf.write_string(k)
      buf.write_char('=')
      buf.write_string(v)
    }
  }
  buf.to_string()
}

///|
/// Upstream toString(): includes parameters.
pub fn ContentType::to_display_string(self : ContentType) -> String {
  self.to_string_with(true)
}

///|
/// Upstream equals: full string form equals-ignore-case.
pub fn ContentType::content_type_equals(
  self : ContentType,
  other : ContentType,
) -> Bool {
  ignore_case_eq(self.to_display_string(), other.to_display_string())
}

///|
/// Upstream hasParameters.
pub fn ContentType::has_parameters(self : ContentType) -> Bool {
  self.params.length() > 0
}

///|
/// Upstream getParameter(key).
pub fn ContentType::get_parameter(self : ContentType, key : String) -> String? {
  for pair in self.params {
    let (k, v) = pair
    if k == key {
      return Some(v)
    }
  }
  None
}

///|
/// Upstream getParameterKeys (order = insertion projection).
pub fn ContentType::get_parameter_keys(self : ContentType) -> Array[String] {
  let keys : Array[String] = []
  for pair in self.params {
    keys.push(pair.0)
  }
  keys
}

///|
/// Upstream getType.
pub fn ContentType::get_type(self : ContentType) -> String {
  self.typ
}

///|
/// Upstream getSubType.
pub fn ContentType::get_sub_type(self : ContentType) -> String {
  self.sub_type
}

///|
fn ignore_case_eq(a : String, b : String) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for i in 0..<a.length() {
    let va = a.get_char(i).unwrap().to_int()
    let vb = b.get_char(i).unwrap().to_int()
    let la = if va >= 'A'.to_int() && va <= 'Z'.to_int() { va + 32 } else { va }
    let lb = if vb >= 'A'.to_int() && vb <= 'Z'.to_int() { vb + 32 } else { vb }
    if la != lb {
      return false
    }
  }
  true
}
