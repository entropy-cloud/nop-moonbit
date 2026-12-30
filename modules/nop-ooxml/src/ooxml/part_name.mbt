// PackagePartName — OPC part-name validation/compare face (Closed
// Adjudication (a)). Upstream citation (pin
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD ancestor):
// nop-format/nop-ooxml/nop-ooxml-common/src/main/java/io/nop/ooxml/common/
// model/PackagePartName.java (503 lines). The upstream java.net.URI
// constructor face is carried as a string-path face (upstream part names
// are relative path-only URIs; the getPath() string is the whole face).
// M1.x rule projections: M1.1 empty, M1.3 empty segments, M1.4 leading
// slash, M1.5 no trailing slash, M1.6 pchar-only segments, M1.7 no
// percent-encoded '/' or '\', M1.8 no percent-encoded unreserved chars,
// M1.9 no segment ends with '.', M1.10 every segment has a non-dot char.
// compare L433/L449: case-insensitive natural (digit-run numeric) order.

///|
/// Slice faces over the deprecated-substring core surface: s[a:b] /
/// s[a:] projections (StringView -> String).
fn substr(s : String, a : Int32, b : Int32) -> String {
  s[a:b].to_owned()
}

///|
fn substr_from(s : String, a : Int32) -> String {
  s[a:].to_owned()
}

///|
/// RFC 3986 sub-delims authorized in pChar (upstream
/// RFC3986_PCHAR_SUB_DELIMS).
const RFC3986_PCHAR_SUB_DELIMS : String = "!$&'()*+,;="

///|
/// RFC 3986 unreserved extra chars (upstream
/// RFC3986_PCHAR_UNRESERVED_SUP = "-._~").
const RFC3986_PCHAR_UNRESERVED_SUP : String = "-._~"

///|
/// RFC 3986 authorized pChar extras (upstream
/// RFC3986_PCHAR_AUTHORIZED_SUP = ":@").
const RFC3986_PCHAR_AUTHORIZED_SUP : String = ":@"

///|
/// Char-in-string scan (String lacks a Char-contains face in the
/// supported core surface).
fn string_contains_char(s : String, c : Char) -> Bool {
  for i in 0..<s.length() {
    if s.get_char(i).unwrap() == c {
      return true
    }
  }
  false
}

///|
/// Immutable OPC part name projection: the validated name string plus the
/// cached relationship-part flag (upstream isRelationshipPartURI).
#derive(Eq, Debug)
pub struct PackagePartName {
  name : String
  is_relationship : Bool
}

///|
/// Upstream isDigitOrLetter.
fn is_digit_or_letter(c : Char) -> Bool {
  let v = c.to_int()
  let d = v >= '0'.to_int() && v <= '9'.to_int()
  let u = v >= 'A'.to_int() && v <= 'Z'.to_int()
  let l = v >= 'a'.to_int() && v <= 'z'.to_int()
  d || u || l
}

///|
/// Upstream isHexDigit.
fn is_hex_digit(c : Char) -> Bool {
  let v = c.to_int()
  let d = v >= '0'.to_int() && v <= '9'.to_int()
  let u = v >= 'A'.to_int() && v <= 'F'.to_int()
  let l = v >= 'a'.to_int() && v <= 'f'.to_int()
  d || u || l
}

///|
/// Hex value of an ASCII hex digit (callers pre-validate with
/// is_hex_digit).
fn hex_val(c : Char) -> Int32 {
  let v = c.to_int()
  if v <= '9'.to_int() {
    v - '0'.to_int()
  } else if v <= 'F'.to_int() {
    v - 'A'.to_int() + 10
  } else {
    v - 'a'.to_int() + 10
  }
}

///|
/// Upstream toURI step 5 (PackagingURIHelper.java: convert all back
/// slashes to forward slashes) — the createPartName(String) normalization
/// subset carried here (the remaining toURI steps ride the host/deferred
/// face, see module README degradation table).
fn uri_normalize(value : String) -> String {
  let buf = StringBuilder()
  for i in 0..<value.length() {
    let c = value.get_char(i).unwrap()
    if c == '\\' {
      buf.write_char('/')
    } else {
      buf.write_char(c)
    }
  }
  buf.to_string()
}

///|
/// Upstream isRelationshipPartURI (PackagePartName.java): path matches
/// ^.*/_rels/.*\.rels$ — hand-written projection (contains the "/_rels/"
/// segment split and ends with ".rels").
pub fn is_relationship_part_uri(path : String) -> Bool {
  if !string_ends_with(path, ".rels") {
    return false
  }
  // ".rels" alone does not satisfy `.*\.rels` with a preceding "/" split —
  // upstream requires the "/_rels/" segment; find "/_rels/" anywhere.
  string_index_of(path, "/_rels/") >= 0
}

///|
/// Simple substring search (String lacks indexOf in the supported core
/// face; char-scan projection used across prior WIs).
fn string_index_of(s : String, needle : String) -> Int32 {
  let n = needle.length()
  if n == 0 {
    return 0
  }
  if s.length() < n {
    return -1
  }
  for i in 0..<=(s.length() - n) {
    let mut ok = true
    for j in 0..<n {
      if s.get_char(i + j).unwrap() != needle.get_char(j).unwrap() {
        ok = false
        break
      }
    }
    if ok {
      return i
    }
  }
  -1
}

///|
/// endsWith projection.
fn string_ends_with(s : String, suffix : String) -> Bool {
  let n = suffix.length()
  if s.length() < n {
    return false
  }
  let off = s.length() - n
  for j in 0..<n {
    if s.get_char(off + j).unwrap() != suffix.get_char(j).unwrap() {
      return false
    }
  }
  true
}

///|
/// startsWith projection.
fn string_starts_with(s : String, prefix : String) -> Bool {
  let n = prefix.length()
  if s.length() < n {
    return false
  }
  for j in 0..<n {
    if s.get_char(j).unwrap() != prefix.get_char(j).unwrap() {
      return false
    }
  }
  true
}

///|
/// Absolute-URI detection (upstream URI.isAbsolute on the parsed part
/// name): a scheme `alpha (alpha | digit | + | - | .)* ':'` prefix forbids
/// the name ("Absolute URI forbidden").
fn is_absolute_uri(s : String) -> Bool {
  if s.is_empty() {
    return false
  }
  let first = s.get_char(0).unwrap()
  if !is_digit_or_letter(first) {
    return false
  }
  let mut i = 1
  while i < s.length() {
    let c = s.get_char(i).unwrap()
    if c == ':' {
      return true
    }
    let plus = c == '+'
    let minus = c == '-'
    let dot = c == '.'
    let scheme_ok = is_digit_or_letter(c) || plus || minus || dot
    if !scheme_ok {
      return false
    }
    i += 1
  }
  false
}

///|
/// Upstream checkPCharCompliance: M1.6 (pchar-only), M1.7 (no
/// percent-encoded '/' or '\'), M1.8 (no percent-encoded unreserved
/// chars) — returns the first failure reason as Ok(()) or Err(reason).
fn check_pchar_compliance(segment : String) -> Result[Unit, String] {
  let length = segment.length()
  for i in 0..<length {
    let c = segment.get_char(i).unwrap()
    let unreserved = string_contains_char(RFC3986_PCHAR_UNRESERVED_SUP, c)
    let authorized = string_contains_char(RFC3986_PCHAR_AUTHORIZED_SUP, c)
    let sub_delims = string_contains_char(RFC3986_PCHAR_SUB_DELIMS, c)
    if is_digit_or_letter(c) || unreserved || authorized || sub_delims {
      continue
    }
    if c != '%' {
      return Err(
        "A segment shall not hold any characters other than pchar characters. [M1.6]",
      )
    }
    // '%' HEXDIGIT HEXDIGIT
    let hex1 = i + 1 < length && is_hex_digit(segment.get_char(i + 1).unwrap())
    let hex2 = i + 2 < length && is_hex_digit(segment.get_char(i + 2).unwrap())
    if length - i < 3 || !hex1 || !hex2 {
      return Err(
        "The segment " + segment + " contain invalid encoded character !",
      )
    }
    let hi = hex_val(segment.get_char(i + 1).unwrap())
    let lo = hex_val(segment.get_char(i + 2).unwrap())
    let decoded = hi * 16 + lo
    // M1.7
    if decoded == '/'.to_int() || decoded == '\\'.to_int() {
      return Err(
        "A segment shall not contain percent-encoded forward slash ('/'), or backward slash ('\\') characters. [M1.7]",
      )
    }
    // M1.8
    let decoded_char = Int32::unsafe_to_char(decoded)
    let decoded_unreserved = string_contains_char(
      RFC3986_PCHAR_UNRESERVED_SUP,
      decoded_char,
    )
    if is_digit_or_letter(decoded_char) || decoded_unreserved {
      return Err(
        "A segment shall not contain percent-encoded unreserved characters. [M1.8]",
      )
    }
  }
  Ok(())
}

///|
/// Upstream throwExceptionIfInvalidPartUri over the string path face:
/// M1.1 empty, absolute-URI ban, M1.4/M1.5 slashes, M1.3/M1.9/M1.10
/// segments, M1.6-M1.8 pchar compliance. Ok(()) = valid.
pub fn validate_part_name_path(part_name : String) -> Result[Unit, OoxmlFail] {
  // toURI step 5 carried by createPartName(String)
  let name = uri_normalize(part_name)
  // M1.1: shall not be empty ("" or "/")
  if name.length() == 0 ||
    (name.length() == 1 && name.get_char(0).unwrap() == '/') {
    return Err(
      FailInvalidPartPath("A part name shall not be empty [M1.1]: " + name),
    )
  }
  if is_absolute_uri(name) {
    return Err(FailInvalidPartPath("Absolute URI forbidden: " + name))
  }
  // M1.4
  if name.get_char(0).unwrap() != '/' {
    return Err(
      FailInvalidPartPath(
        "A part name shall start with a forward slash ('/') character [M1.4]: " +
        name,
      ),
    )
  }
  // M1.5
  if name.get_char(name.length() - 1).unwrap() == '/' {
    return Err(
      FailInvalidPartPath(
        "A part name shall not have a forward slash as the last character [M1.5]: " +
        name,
      ),
    )
  }
  // Segments: strip the leading '/', split on '/' (Java split semantics
  // without -1 limit drop trailing empties; leading strip + M1.3 checks
  // cover the same surface)
  let mut seg_start = 1
  let mut seg_end = 1
  while seg_end <= name.length() {
    if seg_end == name.length() || name.get_char(seg_end).unwrap() == '/' {
      let seg = substr(name, seg_start, seg_end)
      if seg.is_empty() {
        return Err(
          FailInvalidPartPath(
            "A part name shall not have empty segments [M1.3]: " + name,
          ),
        )
      }
      if string_ends_with(seg, ".") {
        return Err(
          FailInvalidPartPath(
            "A segment shall not end with a dot ('.') character [M1.9]: " + name,
          ),
        )
      }
      // M1.10: segment must include at least one non-dot character
      let mut has_non_dot = false
      for k in 0..<seg.length() {
        if seg.get_char(k).unwrap() != '.' {
          has_non_dot = true
          break
        }
      }
      if !has_non_dot {
        return Err(
          FailInvalidPartPath(
            "A segment shall include at least one non-dot character. [M1.10]: " +
            name,
          ),
        )
      }
      match check_pchar_compliance(seg) {
        Err(reason) => return Err(FailInvalidPartPath(reason))
        Ok(_) => ()
      }
      seg_start = seg_end + 1
    }
    seg_end += 1
  }
  Ok(())
}

///|
/// Upstream PackagingURIHelper.createPartName (L445/L460) + PackagePartName
/// constructor conformance check: validate and wrap; the cached
/// relationship flag mirrors the upstream constructor's
/// isRelationshipPartURI computation.
pub fn create_part_name(
  part_name : String,
) -> Result[PackagePartName, OoxmlFail] {
  let name = uri_normalize(part_name)
  match validate_part_name_path(name) {
    Err(e) => Err(e)
    Ok(_) => Ok({ name, is_relationship: is_relationship_part_uri(name), })
  }
}

///|
/// Upstream PackagingURIHelper.isValidPartName: createPartName under a
/// boolean witness.
pub fn is_valid_part_name(part_name : String) -> Bool {
  match create_part_name(part_name) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
/// Upstream PackagePartName.getExtension: text after the last '.' in the
/// path, else "".
pub fn PackagePartName::get_extension(self : PackagePartName) -> String {
  extension_of(self.name)
}

///|
/// Extension face over a raw path (mirrors getExtension; used by tests and
/// the helper faces).
fn extension_of(path : String) -> String {
  let mut dot_idx = -1
  for i in 0..<path.length() {
    if path.get_char(i).unwrap() == '.' {
      dot_idx = i
    }
  }
  if dot_idx > -1 {
    substr_from(path, dot_idx + 1)
  } else {
    ""
  }
}

///|
/// Upstream compare(String, String) (PackagePartName.java L449): case
/// equivalence -> 0; case-insensitive natural order — digit runs compare
/// numerically (upstream BigInteger; projected to Int64 — names with
/// digit runs beyond Int64 range fall outside the closed face), else
/// char-code difference; length difference tail. Null face projected to
/// the empty-string identity (upstream null == null, null < non-null is
/// unreachable in the MoonBit face).
pub fn compare_part_names(str1 : String, str2 : String) -> Int32 {
  if ascii_equals_ignore_case(str1, str2) {
    return 0
  }
  let name1 = ascii_lower(str1)
  let name2 = ascii_lower(str2)
  let len1 = name1.length()
  let len2 = name2.length()
  let mut idx1 = 0
  let mut idx2 = 0
  while idx1 < len1 && idx2 < len2 {
    let c1 = name1.get_char(idx1).unwrap()
    let c2 = name2.get_char(idx2).unwrap()
    idx1 += 1
    idx2 += 1
    let d1 = is_digit(c1)
    let d2 = is_digit(c2)
    if d1 && d2 {
      let beg1 = idx1 - 1
      while idx1 < len1 && is_digit(name1.get_char(idx1).unwrap()) {
        idx1 += 1
      }
      let beg2 = idx2 - 1
      while idx2 < len2 && is_digit(name2.get_char(idx2).unwrap()) {
        idx2 += 1
      }
      let cmp = compare_numeric_runs(name1, beg1, idx1, name2, beg2, idx2)
      if cmp != 0 {
        return cmp
      }
    } else if c1 != c2 {
      return c1.to_int() - c2.to_int()
    }
  }
  len1 - len2
}

///|
/// Digit-run numeric comparison: leading-zero trimming + length compare +
/// per-digit difference (BigInteger-exact for the non-negative digit runs
/// reachable in this closed face).
fn compare_numeric_runs(
  s1 : String,
  beg1 : Int32,
  end1 : Int32,
  s2 : String,
  beg2 : Int32,
  end2 : Int32,
) -> Int32 {
  // trim leading zeros
  let mut b1 = beg1
  let e1 = end1
  let mut b2 = beg2
  let e2 = end2
  while b1 < e1 - 1 && s1.get_char(b1).unwrap() == '0' {
    b1 += 1
  }
  while b2 < e2 - 1 && s2.get_char(b2).unwrap() == '0' {
    b2 += 1
  }
  let l1 = e1 - b1
  let l2 = e2 - b2
  if l1 != l2 {
    return l1 - l2
  }
  for k in 0..<l1 {
    let d = s1.get_char(b1 + k).unwrap().to_int() -
      s2.get_char(b2 + k).unwrap().to_int()
    if d != 0 {
      return d
    }
  }
  0
}

///|
fn is_digit(c : Char) -> Bool {
  let v = c.to_int()
  v >= '0'.to_int() && v <= '9'.to_int()
}

///|
fn ascii_equals_ignore_case(a : String, b : String) -> Bool {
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

///|
/// Upstream PackagePartName.compare(PackagePartName, PackagePartName)
/// (L433) over the name strings.
pub fn PackagePartName::compare(
  obj1 : PackagePartName,
  obj2 : PackagePartName,
) -> Int32 {
  compare_part_names(obj1.name, obj2.name)
}

///|
/// Upstream equals: part-name equivalence is case-insensitive ASCII
/// equality [M1.12].
pub fn PackagePartName::name_equals(
  self : PackagePartName,
  other : PackagePartName,
) -> Bool {
  ascii_equals_ignore_case(self.name, other.name)
}
