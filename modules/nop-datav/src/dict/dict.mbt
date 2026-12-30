/// WI9 dict convert face — `dict.yaml -> dict.xml` (nop-datav dictionary
/// model), the frozen `cli:convert#dict-yaml-to-xml` family.
///
/// Anchors [S]: `dict.register-model.xml` (dict.xml/dict.yaml xdsl loaders
/// over `/nop/schema/orm/dict.xdef`) and the shared saver chain
/// (`AbstractDslResourcePersister` -> `DslXmlResourceLoader.saveObjectToResource`
/// -> `XNode.saveToResource` -> `CollectXmlHandler`: prolog, 4-space
/// indent, level-1 blank separator, null-value attribute skip). [V] =
/// frozen expected bytes. D-16: the reverse `dict.xml -> dict.yaml` edge
/// has no frozen oracle — NOT implemented, NOT claimed.
/// D-15 (dict placement): injected root attrs are APPENDED after the
/// model attrs (`x:schema`, `xmlns:x` last), unlike record-mappings.

///|
pub(all) suberror DictError {
  /// Unregistered loader/saver combination (same pinned FQCN form as the
  /// record family — D-17 envelope parity).
  DUnsupportedTransformation(String, String)
  DParse(String, Int32)
}

///|
/// fileType projection (two-segment dot suffix rule of the basename:
/// segment after the second-to-last dot when an in-range earlier dot
/// exists, else the segment after the last dot — same
/// `StringHelper.fileType` semantics as the record family; WI13 erratum:
/// the former "first-dot" wording was a false declaration, the body has
/// always been the two-segment algorithm).
pub fn dict_file_type(path : String) -> String {
  let mut pos = -1
  for i in 0..<path.length() {
    if path.get_char(i) == Some('/') {
      pos = i
    }
  }
  let mut pos2 = -1
  for i in 0..<path.length() {
    if path.get_char(i) == Some('.') {
      pos2 = i
    }
  }
  if pos2 < pos || pos2 < 0 {
    return ""
  }
  let mut pos3 = -1
  for i in 0..<pos2 {
    if path.get_char(i) == Some('.') {
      pos3 = i
    }
  }
  if pos3 < pos || pos3 < 0 {
    path[pos2 + 1:path.length()].to_owned()
  } else {
    path[pos3 + 1:path.length()].to_owned()
  }
}

///|
/// Ordered dict model: root scalar props + `options` entries (each an
/// ordered prop list). Empty scalars are kept — the XML emitter skips
/// them (null-value attribute skip, CollectXmlHandler [S]).
pub(all) struct DictModel {
  props : Array[(String, String)]
  options : Array[Array[(String, String)]]
}

///|
priv struct DLine {
  indent : Int32
  text : String
  line_no : Int32
}

///|
/// Parse the dict.yaml block subset (comments/blank lines skipped — the
/// real upstream `export-status.dict.yaml` carries a header comment and
/// blank separators between option blocks). Plain + empty scalars only;
/// anchors/flow/block scalars fail loud.
pub fn dict_model_from_yaml(text : String) -> DictModel raise DictError {
  let lines : Array[DLine] = []
  let mut start = 0
  let n = text.length()
  let mut line_no : Int32 = 1
  for i in 0..<=n {
    if i == n || text.get_char(i) == Some('\n') {
      let seg = if i > start { text[start:i].to_owned() } else { "" }
      let seg = if seg.length() > 0 &&
        seg.get_char(seg.length() - 1) == Some('\r') {
        seg[0:seg.length() - 1].to_owned()
      } else {
        seg
      }
      let mut indent = 0
      while indent < seg.length() && seg.get_char(indent) == Some(' ') {
        indent += 1
      }
      let body = seg[indent:seg.length()].to_owned()
      if body.length() > 0 && body.get_char(0) != Some('#') {
        lines.push(DLine::{ indent, text: body, line_no, })
      }
      line_no += 1
      start = i + 1
    }
  }
  // lines collected directly above (indent measured on the raw segment)
  if lines.is_empty() {
    raise DictError::DParse("empty dict yaml", 1)
  }
  let props : Array[(String, String)] = []
  let options : Array[Array[(String, String)]] = []
  let mut i = 0
  while i < lines.length() {
    let l = lines[i]
    if str_starts_dl(l.text, "- ") {
      // option entry: inline first key, continuation keys at indent + 2
      let entry : Array[(String, String)] = []
      let rest = l.text[2:l.text.length()].to_owned()
      push_entry_prop(entry, rest, l.line_no)
      let mut j = i + 1
      while j < lines.length() &&
            lines[j].indent >= l.indent + 2 &&
            !str_starts_dl(lines[j].text, "- ") {
        push_entry_prop(entry, lines[j].text, lines[j].line_no)
        j += 1
      }
      options.push(entry)
      i = j
    } else {
      let colon = dkey_colon(l.text, l.line_no)
      let key = l.text[0:colon].to_owned()
      let rest = dtrim(l.text[colon + 1:l.text.length()].to_owned())
      if rest.is_empty() {
        props.push((key, ""))
      } else {
        props.push((key, dunquote(rest)))
      }
      i += 1
    }
  }
  DictModel::{ props, options, }
}

///|
fn push_entry_prop(
  entry : Array[(String, String)],
  text : String,
  line_no : Int32,
) -> Unit raise DictError {
  let colon = dkey_colon(text, line_no)
  let key = text[0:colon].to_owned()
  let rest = dtrim(text[colon + 1:text.length()].to_owned())
  if rest.is_empty() {
    entry.push((key, ""))
  } else {
    entry.push((key, dunquote(rest)))
  }
}

///|
fn dkey_colon(text : String, line_no : Int32) -> Int32 raise DictError {
  for i in 0..<text.length() {
    match text.get_char(i) {
      Some(':') =>
        if i + 1 == text.length() || text.get_char(i + 1) == Some(' ') {
          return i
        }
      Some(_) => ()
      None => ()
    }
  }
  raise DictError::DParse("dict yaml line without ':'", line_no)
}

///|
fn dtrim(s : String) -> String {
  let mut a = 0
  let mut b = s.length()
  while a < b && s.get_char(a) == Some(' ') {
    a += 1
  }
  while b > a && s.get_char(b - 1) == Some(' ') {
    b -= 1
  }
  if a == 0 && b == s.length() {
    s
  } else {
    s[a:b].to_owned()
  }
}

///|
fn dunquote(s : String) -> String {
  if s.length() >= 2 &&
    s.get_char(0) == Some('\'') &&
    s.get_char(s.length() - 1) == Some('\'') {
    return s[1:s.length() - 1].to_owned()
  }
  s
}

///|
fn str_starts_dl(s : String, prefix : String) -> Bool {
  s.length() >= prefix.length() && s[0:prefix.length()].to_owned() == prefix
}

///|
/// Attribute escape projection (StringHelper.XML_ATTR_ESCAPE_CHARS [S]).
fn d_escape_attr(s : String) -> String {
  let sb = StringBuilder()
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some('<') => sb.write_string("&lt;")
      Some('>') => sb.write_string("&gt;")
      Some('&') => sb.write_string("&amp;")
      Some('"') => sb.write_string("&quot;")
      Some(c) if c.to_int() == 160 => sb.write_string("&#160;")
      Some(c) => sb.write_char(c)
      None => ()
    }
  }
  sb.to_string()
}

///|
/// Emit `dict.xml` in the Nop save form: prolog, root attrs = non-empty
/// model props in order, then injected `x:schema` + `xmlns:x` (D-15 dict
/// placement), level-1 blank separator before every `<option>` (empty
/// option props skipped), end tag without trailing newline.
pub fn dict_model_to_xml(model : DictModel) -> String {
  let sb = StringBuilder()
  sb.write_string("<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n")
  sb.write_string("<dict")
  for p in model.props {
    if p.1.is_empty() {
      // null/empty-value attribute skip (CollectXmlHandler [S]; the
      // frozen face drops the empty `description` attr)
      continue
    }
    sb.write_char(' ')
    sb.write_string(p.0)
    sb.write_string("=\"")
    sb.write_string(d_escape_attr(p.1))
    sb.write_char('"')
  }
  sb.write_string(" x:schema=\"/nop/schema/orm/dict.xdef\"")
  sb.write_string(" xmlns:x=\"/nop/schema/xdsl.xdef\"")
  sb.write_string(">")
  for opt in model.options {
    // level-1 blank separator line (CollectXmlHandler indentRoot [S])
    sb.write_char('\n')
    sb.write_char('\n')
    sb.write_string("    <option")
    for p in opt {
      if p.1.is_empty() {
        continue
      }
      sb.write_char(' ')
      sb.write_string(p.0)
      sb.write_string("=\"")
      sb.write_string(d_escape_attr(p.1))
      sb.write_char('"')
    }
    sb.write_string("/>")
  }
  sb.write_char('\n')
  sb.write_string("</dict>")
  sb.to_string()
}

///|
/// Registered loader/saver face of the dict family: `dict.yaml ->
/// dict.xml` only (D-16). Returns the output bytes for a delivered edge.
pub fn dict_convert_entry(
  entry : String,
  input : String,
  to : String,
) -> String raise DictError {
  let from_type = dict_file_type(entry)
  let to_type = dict_file_type(to)
  if from_type != "dict.yaml" || to_type != "dict.xml" {
    raise DictError::DUnsupportedTransformation(from_type, to_type)
  }
  dict_model_to_xml(dict_model_from_yaml(input))
}
