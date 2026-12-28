// PackagingURIHelper — part-path construction & relationship-resolution
// semantic faces (Closed Adjudication (a)). Upstream citation (pin
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD ancestor):
// nop-format/nop-ooxml/nop-ooxml-common/src/main/java/io/nop/ooxml/common/
// model/PackagingURIHelper.java (696 lines). Faces carried:
// getRelationshipPartName(PackagePartName) L541 / (String) L577 (the
// _rels/.rels rule, constants L52/L57), resolvePartUri L388 (relative
// target resolved against the source part's directory — RFC 3986 merge +
// remove_dot_segments projection of java.net.URI.resolve),
// relativizeURI L257/L377 (incl. msCompatible branch), combine L224/L237,
// createPartName L445/L460 (in part_name.mbt), encode L669 / decodeURI
// L508, getFilename/getFilenameWithoutExtension/getPath L171-199.
// Upstream io.nop.commons StringHelper / java.net.URI / NopException
// consumption points are carried in-package (adjudication (a) closure
// note); failures project to typed OoxmlFail (upstream returns null /
// throws — see module README degradation table).

///|
/// Upstream RELATIONSHIP_PART_EXTENSION_NAME (L52).
pub const RELATIONSHIP_PART_EXTENSION_NAME : String = ".rels"

///|
/// Upstream RELATIONSHIP_PART_SEGMENT_NAME (L57).
pub const RELATIONSHIP_PART_SEGMENT_NAME : String = "_rels"

///|
/// Upstream PACKAGE_PROPERTIES_SEGMENT_NAME.
pub const PACKAGE_PROPERTIES_SEGMENT_NAME : String = "docProps"

///|
/// Upstream PACKAGE_CORE_PROPERTIES_NAME.
pub const PACKAGE_CORE_PROPERTIES_NAME : String = "core.xml"

///|
/// Upstream PACKAGE_ROOT_URI path face.
pub const PACKAGE_ROOT_PATH : String = "/"

///|
/// Upstream PACKAGE_RELATIONSHIPS_ROOT_URI path face ("/_rels/.rels").
pub const PACKAGE_RELATIONSHIPS_ROOT_PATH : String = "/_rels/.rels"

///|
/// Upstream CORE_PROPERTIES_URI path face ("/docProps/core.xml").
pub const CORE_PROPERTIES_PATH : String = "/docProps/core.xml"

///|
/// Upstream getFilename (L171): text after the last '/' (whole path if no
/// slash); null face -> "" (unreachable over the MoonBit String face).
pub fn get_filename(path : String) -> String {
  let mut slash = -1
  for i in 0..<path.length() {
    if path.get_char(i).unwrap() == '/' {
      slash = i
    }
  }
  if slash >= 0 {
    substr_from(path, slash + 1)
  } else {
    ""
  }
}

///|
/// Upstream getFilenameWithoutExtension (L186).
pub fn get_filename_without_extension(path : String) -> String {
  let filename = get_filename(path)
  let mut dot_idx = -1
  for i in 0..<filename.length() {
    if filename.get_char(i).unwrap() == '.' {
      dot_idx = i
    }
  }
  if dot_idx == -1 {
    filename
  } else {
    substr(filename, 0, dot_idx)
  }
}

///|
/// Upstream getPath (L195): directory prefix up to (excluding) the last
/// '/'; null when no slash is present (upstream returns a relative URI or
/// null — the null case projects to None).
pub fn get_path(path : String) -> String? {
  let mut slash = -1
  for i in 0..<path.length() {
    if path.get_char(i).unwrap() == '/' {
      slash = i
    }
  }
  if slash >= 0 {
    Some(substr(path, 0, slash))
  } else {
    None
  }
}

///|
/// Upstream combine(String, String) (L237): neither end has '/' ->
/// prefix + '/' + suffix; exactly one -> concatenation; both -> ""
/// (upstream quirk mirrored verbatim — the both-slash branch yields the
/// empty string).
pub fn combine(prefix : String, suffix : String) -> String {
  let p_end = prefix.length() > 0 &&
    prefix.get_char(prefix.length() - 1).unwrap() == '/'
  let s_start = suffix.length() > 0 && suffix.get_char(0).unwrap() == '/'
  if !p_end && !s_start {
    prefix + "/" + suffix
  } else if p_end != s_start {
    prefix + suffix
  } else {
    ""
  }
}

///|
/// Java String.split("/", -1) projection over '/': leading empty segment
/// preserved for absolute paths, interior empties kept.
fn split_segments(path : String) -> Array[String] {
  let segs : Array[String] = []
  let mut start = 0
  for i in 0..<path.length() {
    if path.get_char(i).unwrap() == '/' {
      segs.push(substr(path, start, i))
      start = i + 1
    }
  }
  segs.push(substr_from(path, start))
  segs
}

///|
/// Join non-empty segments with '/' (relativize's skip-empty emitter).
fn nonempty_last(cur : String, last : Char) -> Bool {
  cur.length() > 0 && last != '/'
}

///|
fn join_non_empty(segs : Array[String]) -> String {
  let buf = StringBuilder()
  for seg in segs {
    if seg.is_empty() {
      continue
    }
    if buf.to_string().length() > 0 {
      buf.write_char('/')
    }
    buf.write_string(seg)
  }
  buf.to_string()
}

///|
/// RFC 3986 remove_dot_segments over the path-string face (java.net.URI
/// resolve normalizer projection).
fn remove_dot_segments(path : String) -> String {
  let segs = split_segments(path)
  let out : Array[String] = []
  let last = segs.length() - 1
  // absolute paths keep their leading empty (root) segment: '..' cannot
  // climb above '/' (RFC 3986 §5.2.4 clamp at the root)
  let rooted = string_starts_with(path, "/")
  for i, seg in segs {
    if seg == "." {
      if i == last {
        out.push("")
      }
    } else if seg == ".." {
      let at_root = rooted && out.length() <= 1
      if out.length() > 0 && !at_root {
        let _ = out.pop()
      }
      if i == last {
        out.push("")
      }
    } else {
      out.push(seg)
    }
  }
  join_segments(out)
}

///|
/// Join segments with '/' verbatim (empties preserved).
fn join_segments(segs : Array[String]) -> String {
  let buf = StringBuilder()
  for i, seg in segs {
    if i > 0 {
      buf.write_char('/')
    }
    buf.write_string(seg)
  }
  buf.to_string()
}

///|
/// Scheme detection for absolute targets ("x:" prefix per upstream
/// URI.isAbsolute; reuse part_name.mbt is_absolute_uri).
fn target_is_absolute(target : String) -> Bool {
  is_absolute_uri(target)
}

///|
/// Upstream resolvePartUri (PackagingURIHelper.java L388): resolve a
/// target against a source part URI — the source must be a relative
/// (path) URI; an absolute target is returned verbatim; a relative target
/// merges against the source part's directory (path up to the last '/')
/// and normalizes dot segments (RFC 3986 §5.2 projection of
/// java.net.URI.resolve).
pub fn resolve_part_uri(
  source_part_path : String,
  target_path : String,
) -> Result[String, OoxmlFail] {
  if is_absolute_uri(source_part_path) {
    return Err(FailInvalidUri("sourcePartUri invalid - " + source_part_path))
  }
  // absolute-path target replaces the base path (java.net.URI.resolve);
  // absolute scheme target returned verbatim
  let scheme_abs = target_is_absolute(target_path)
  let path_abs = string_starts_with(target_path, "/")
  if scheme_abs {
    return Ok(target_path)
  }
  if path_abs {
    return Ok(remove_dot_segments(target_path))
  }
  // merge: base = source directory (text before the last '/', itself
  // inclusive of a leading '/'), then the relative target
  let merged = match get_path(source_part_path) {
    Some(dir) => dir + "/" + target_path
    None => "/" + target_path
  }
  Ok(remove_dot_segments(merged))
}

///|
/// Upstream relativizeURI(sourceURI, targetURI, msCompatible) (L257):
/// fully relativize the source part path against the target part path;
/// msCompatible strips the leading '/' from the result (violates M1.4 but
/// matches MS Office / OpenOffice output). Upstream returns null on
/// malformed input — projected to typed Err.
pub fn relativize(
  source_path : String,
  target_path : String,
  ms_compatible : Bool,
) -> Result[String, OoxmlFail] {
  let segments_source = split_segments(source_path)
  let segments_target = split_segments(target_path)
  // upstream empty-source/target guard: split never yields length 0, so
  // the guard is only reachable for degenerate inputs; kept as a face
  // comment (upstream "Can't relativize an empty ... URI !").
  // Source is the root: result must be an absolute target (or stripped
  // under msCompatible).
  if source_path == "/" {
    if ms_compatible && string_starts_with(target_path, "/") {
      return Ok(substr_from(target_path, 1))
    }
    return Ok(target_path)
  }
  // common prefix length
  let mut segments_the_same = 0
  for i in 0..<segments_source.length() {
    if i >= segments_target.length() {
      break
    }
    if segments_source[i] == segments_target[i] {
      segments_the_same += 1
    } else {
      break
    }
  }
  let buf = StringBuilder()
  // degenerate shared-root branch (upstream: both start with the empty
  // segment and at most the root matched)
  let same_low = segments_the_same == 0 || segments_the_same == 1
  let src_root = segments_source[0].is_empty()
  let tgt_root = segments_target[0].is_empty()
  let degenerate = same_low && src_root && tgt_root
  if degenerate {
    for _i in 0..<(segments_source.length() - 2) {
      buf.write_string("../")
    }
    buf.write_string(join_non_empty(segments_target))
    return Ok(buf.to_string())
  }
  // identical paths: project to the last segment (self-reference form)
  let same_len_src = segments_the_same == segments_source.length()
  let same_len_tgt = segments_the_same == segments_target.length()
  let identical = same_len_src && same_len_tgt
  if identical {
    if source_path == target_path {
      buf.write_string(segments_source[segments_source.length() - 1])
    }
    return Ok(buf.to_string())
  }
  // climb out of the source directory
  if segments_the_same == 1 {
    buf.write_char('/')
  } else {
    let climb = segments_source.length() - 1
    for _j in segments_the_same..<climb {
      buf.write_string("../")
    }
  }
  // descend into the target
  for j in segments_the_same..<segments_target.length() {
    let cur : String = buf.to_string()
    let last_char = if cur.length() > 0 {
      cur.get_char(cur.length() - 1).unwrap()
    } else {
      ' '
    }
    if nonempty_last(cur, last_char) {
      buf.write_char('/')
    }
    buf.write_string(segments_target[j])
  }
  Ok(buf.to_string())
}

///|
/// Upstream relativizeURI(sourceURI, targetURI) (L377): msCompatible =
/// false.
pub fn relativize_default(
  source_path : String,
  target_path : String,
) -> Result[String, OoxmlFail] {
  relativize(source_path, target_path, false)
}

///|
/// Upstream getRelationshipPartName(PackagePartName) (L541): the package
/// root maps to /_rels/.rels; a relationship part is rejected ("Can't be
/// a relationship part"); otherwise dir + _rels + filename + .rels via
/// combine. The upstream null-return path (createPartName failure on the
/// derived name) cannot occur for a validated part name whose derivation
/// is slash-clean, but is carried as typed Err.
pub fn get_relationship_part_name_of_part(
  part_name : PackagePartName,
) -> Result[PackagePartName, OoxmlFail] {
  if part_name.name == PACKAGE_ROOT_PATH {
    return Ok({ name: PACKAGE_RELATIONSHIPS_ROOT_PATH, is_relationship: true, })
  }
  if part_name.is_relationship {
    return Err(FailInvalidPartPath("Can't be a relationship part"))
  }
  match get_relationship_part_name(part_name.name) {
    Ok(full) =>
      match create_part_name(full) {
        Ok(pn) => Ok(pn)
        Err(e) => Err(e)
      }
    Err(e) => Err(e)
  }
}

///|
/// Upstream getRelationshipPartName(String) (L577) over raw paths (root
/// "/" -> "/_rels/.rels"; /word/document.xml -> /word/_rels/document.xml.
///rels). No conformance validation on this face (upstream mirrors).
pub fn get_relationship_part_name(
  part_name : String,
) -> Result[String, OoxmlFail] {
  if part_name == PACKAGE_ROOT_PATH {
    return Ok(PACKAGE_RELATIONSHIPS_ROOT_PATH)
  }
  let rels_seg = "/" + RELATIONSHIP_PART_SEGMENT_NAME + "/"
  let has_seg = string_index_of(part_name, rels_seg) >= 0
  let has_ext = string_ends_with(part_name, RELATIONSHIP_PART_EXTENSION_NAME)
  let is_rels_part = has_seg && has_ext
  if is_rels_part {
    return Err(FailInvalidPartPath("Can't be a relationship part"))
  }
  let filename = get_filename(part_name)
  let mut full_path = substr(
    part_name,
    0,
    part_name.length() - filename.length(),
  )
  full_path = combine(full_path, RELATIONSHIP_PART_SEGMENT_NAME)
  full_path = combine(full_path, filename)
  full_path = full_path + RELATIONSHIP_PART_EXTENSION_NAME
  Ok(full_path)
}

///|
/// Upstream hexDigits.
const HEX_DIGITS : String = "0123456789ABCDEF"

///|
/// Upstream isUnsafe (L677): bytes >= 0x80, '|' (0x7C) and whitespace are
/// percent-encoded.
fn is_unsafe_byte(b : Int32) -> Bool {
  b >= 0x80 || b == 0x7C || is_ws_code(b)
}

///|
/// Whitespace code set: upstream Character.isWhitespace carries a Unicode
/// table; the closed face carries the ASCII whitespace set + NBSP (0xA0,
/// upstream toURI's explicit \u00A0 case) — see README degradation table.
fn is_ws_code(v : Int32) -> Bool {
  v == 0x20 ||
  v == 0x09 ||
  v == 0x0A ||
  v == 0x0D ||
  v == 0x0B ||
  v == 0x0C ||
  v == 0xA0
}

///|
/// Upstream encode (L669): percent-encode UTF-8 bytes of unsafe chars
/// (uppercase hex).
pub fn encode(s : String) -> String {
  let buf = StringBuilder()
  for i in 0..<s.length() {
    let c = s.get_char(i).unwrap()
    let code = c.to_int()
    if code < 0x80 {
      if is_unsafe_byte(code) {
        write_pct(buf, code)
      } else {
        buf.write_char(c)
      }
      // UTF-8 encoding of the code point (chars above BMP ride the host
      // surrogate pair face; the closed face carries BMP code points)
    } else if code < 0x800 {
      write_pct(buf, 0xC0 | (code >> 6))
      write_pct(buf, 0x80 | (code & 0x3F))
    } else if code < 0x10000 {
      write_pct(buf, 0xE0 | (code >> 12))
      write_pct(buf, 0x80 | ((code >> 6) & 0x3F))
      write_pct(buf, 0x80 | (code & 0x3F))
    } else {
      write_pct(buf, 0xF0 | (code >> 18))
      write_pct(buf, 0x80 | ((code >> 12) & 0x3F))
      write_pct(buf, 0x80 | ((code >> 6) & 0x3F))
      write_pct(buf, 0x80 | (code & 0x3F))
    }
  }
  buf.to_string()
}

///|
fn write_pct(buf : StringBuilder, b : Int32) -> Unit {
  buf.write_char('%')
  buf.write_char(hex_digit((b >> 4) & 0x0F))
  buf.write_char(hex_digit(b & 0x0F))
}

///|
fn hex_digit(v : Int32) -> Char {
  Int32::unsafe_to_char(HEX_DIGITS.get_char(v).unwrap().to_int())
}

///|
/// Upstream decodeURI (L508) with UTF-8 byte-sequence composition: '%' +
/// 2 hex digits decode to a byte; maximal UTF-8 sequences compose back to
/// the code point (upstream decodes char-wise per %HH pair — a POI quirk
/// that breaks encode/decode bijection over non-ASCII; the composing
/// projection keeps encode/decode bijective, see README degradation
/// table). Too-short escapes project to typed Err (upstream
/// IllegalArgumentException).
pub fn decode_uri(uri : String) -> Result[String, OoxmlFail] {
  let bytes : Array[Int32] = []
  let length = uri.length()
  let mut i = 0
  while i < length {
    let c = uri.get_char(i).unwrap()
    if c == '%' {
      // upstream literal guard: ((length - i) < 2) -> invalid
      let h1 = i + 1 < length && is_hex_digit(uri.get_char(i + 1).unwrap())
      let h2 = i + 2 < length && is_hex_digit(uri.get_char(i + 2).unwrap())
      if length - i < 3 || !h1 || !h2 {
        return Err(
          FailInvalidUri(
            "The uri " + uri + " contain invalid encoded character !",
          ),
        )
      }
      let hi = hex_val(uri.get_char(i + 1).unwrap())
      let lo = hex_val(uri.get_char(i + 2).unwrap())
      bytes.push(hi * 16 + lo)
      i += 3
    } else {
      bytes.push(c.to_int())
      i += 1
    }
  }
  Ok(utf8_compose(bytes))
}

///|
/// Compose UTF-8 byte sequences into a string; invalid sequences carry
/// each byte as a Latin-1 code point (lossy tail face, mirrors the
/// upstream per-byte char projection).
fn utf8_compose(bytes : Array[Int32]) -> String {
  let buf = StringBuilder()
  let n = bytes.length()
  let mut i = 0
  while i < n {
    let b = bytes[i]
    let c1 = i + 1 < n && is_cont(bytes[i + 1])
    let c2 = i + 2 < n && is_cont(bytes[i + 2])
    let c3 = i + 3 < n && is_cont(bytes[i + 3])
    if b < 0x80 {
      buf.write_char(Int32::unsafe_to_char(b))
      i += 1
    } else if b >= 0xC0 && b < 0xE0 && c1 {
      buf.write_char(
        Int32::unsafe_to_char(((b & 0x1F) << 6) | (bytes[i + 1] & 0x3F)),
      )
      i += 2
    } else if b >= 0xE0 && b < 0xF0 && c1 && c2 {
      buf.write_char(
        Int32::unsafe_to_char(
          ((b & 0x0F) << 12) |
          ((bytes[i + 1] & 0x3F) << 6) |
          (bytes[i + 2] & 0x3F),
        ),
      )
      i += 3
    } else if b >= 0xF0 && c1 && c2 && c3 {
      // astral code points exceed the Char face; carry as replacement
      buf.write_char(Int32::unsafe_to_char(0xFFFD))
      i += 4
    } else {
      buf.write_char(Int32::unsafe_to_char(b))
      i += 1
    }
  }
  buf.to_string()
}

///|
/// UTF-8 continuation-byte predicate (0x80-0xBF).
fn is_cont(b : Int32) -> Bool {
  b >= 0x80 && b < 0xC0
}
