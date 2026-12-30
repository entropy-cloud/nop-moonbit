/// WI9 convert face — scoped lexeme-faithful YAML subset (D-18) and the
/// model <-> XML/YAML emission bridges.
///
/// NOT the nop-serialization/yaml chain (Y1 adjudication rejects flow
/// collections and its `Value` exit loses key order — both are required
/// here). Supported subset = the frozen case lexeme shapes: block mapping
/// / block sequence (indentless `- `), plain scalars, single-quoted
/// scalars ('' escape), EMPTY flow collections in the Nop dumper form
/// `{\n<indent+2>}` / `[\n<indent+2>]`, `<_>...</_>` raw XML values.
/// Everything else fails loud (`CParse`). [V] pinned by the frozen
/// record-mapping case pair bytes.

///|
/// Generic ordered YAML value tree.
pub(all) enum YNode {
  YS(String)
  YM(Array[(String, YNode)])
  YL(Array[YNode])
}

///|
/// One physical line (content after indent stripped).
priv struct YLine {
  indent : Int32
  text : String
  line_no : Int32
}

///|
fn split_yaml_lines(text : String) -> Array[YLine] {
  let lines : Array[YLine] = []
  let mut line_no : Int32 = 1
  let mut start = 0
  let n = text.length()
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
      if body.length() > 0 && body.get_char(0) == Some('#') {
        // comment line — not part of the model surface
      } else if body.length() == 0 {
        // blank line — the record-mappings model form carries none; kept
        // out of the tree (dict family parser handles its own blanks)
      } else {
        lines.push(YLine::{ indent, text: body, line_no, })
      }
      line_no += 1
      start = i + 1
    }
  }
  lines
}

///|
fn parse_yaml_block(
  lines : Array[YLine],
  start : Int32,
  indent : Int32,
) -> (YNode, Int32) raise ConvertError {
  if start >= lines.length() {
    raise ConvertError::CParse(
      "unexpected EOF in YAML block",
      lines[lines.length() - 1].line_no,
    )
  }
  let first = lines[start]
  if first.indent < indent {
    raise ConvertError::CParse("bad YAML indent", first.line_no)
  }
  if str_starts(first.text, "- ") || first.text == "-" {
    // sequence at this indent
    let items : Array[YNode] = []
    let mut i = start
    while i < lines.length() {
      let l = lines[i]
      if l.indent < first.indent {
        break
      }
      if l.indent > first.indent {
        raise ConvertError::CParse("bad sequence entry", l.line_no)
      }
      if !(str_starts(l.text, "- ") || l.text == "-") {
        // sibling key of the enclosing mapping at the same indent —
        // sequence ends (indentless sequences share the parent indent)
        break
      }
      let rest = if l.text == "-" {
        ""
      } else {
        l.text[2:l.text.length()].to_owned()
      }
      if rest.is_empty() {
        let (node, next) = parse_yaml_block(lines, i + 1, first.indent + 1)
        items.push(node)
        i = next
      } else {
        // inline first key of a mapping item (`- name: x`); remaining keys
        // are the following lines at indent + 2
        let synthetic = YLine::{
          indent: first.indent + 2,
          text: rest,
          line_no: l.line_no,
        }
        let merged : Array[YLine] = [synthetic]
        let mut j = i + 1
        while j < lines.length() && lines[j].indent >= first.indent + 2 {
          merged.push(lines[j])
          j += 1
        }
        let (node, _) = parse_yaml_block(merged, 0, first.indent + 2)
        items.push(node)
        i = j
      }
    }
    (YNode::YL(items), i)
  } else {
    // mapping at this indent
    let entries : Array[(String, YNode)] = []
    let mut i = start
    while i < lines.length() {
      let l = lines[i]
      if l.indent < first.indent {
        break
      }
      if l.indent > first.indent {
        raise ConvertError::CParse("unexpected indent", l.line_no)
      }
      let colon = find_key_colon(l.text, l.line_no)
      let key = unquote_scalar(l.text[0:colon].to_owned())
      let rest_raw = l.text[colon + 1:l.text.length()].to_owned()
      let rest = trim_spaces(rest_raw)
      if rest == "{" || rest == "[" {
        // Nop dumper empty-flow form: next physical line is only spaces
        // + the closing brace at indent + 2
        if i + 1 >= lines.length() {
          raise ConvertError::CParse("unterminated flow collection", l.line_no)
        }
        let next = lines[i + 1]
        let close = if rest == "{" { "}" } else { "]" }
        if next.indent != first.indent + 2 || next.text != close {
          raise ConvertError::CParse(
            "non-empty flow collections are outside the scoped subset (D-18)",
            l.line_no,
          )
        }
        entries.push(
          (key, if rest == "{" { YNode::YM([]) } else { YNode::YL([]) }),
        )
        i += 2
      } else if rest.is_empty() {
        if i + 1 < lines.length() && lines[i + 1].indent >= first.indent {
          let (node, next) = parse_yaml_block(lines, i + 1, lines[i + 1].indent)
          entries.push((key, node))
          i = next
        } else {
          entries.push((key, YNode::YS("")))
          i += 1
        }
      } else {
        entries.push((key, YNode::YS(unquote_scalar(rest))))
        i += 1
      }
    }
    (YNode::YM(entries), i)
  }
}

///|
fn find_key_colon(text : String, line_no : Int32) -> Int32 raise ConvertError {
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
  raise ConvertError::CParse("yaml mapping line without ':'", line_no)
}

///|
fn trim_spaces(s : String) -> String {
  let mut start = 0
  let mut end = s.length()
  while start < end && s.get_char(start) == Some(' ') {
    start += 1
  }
  while end > start && s.get_char(end - 1) == Some(' ') {
    end -= 1
  }
  if start == 0 && end == s.length() {
    s
  } else {
    s[start:end].to_owned()
  }
}

///|
fn str_replace(s : String, old~ : String, new~ : String) -> String {
  if old.is_empty() {
    return s
  }
  let sb = StringBuilder()
  let mut i = 0
  while i < s.length() {
    if i + old.length() <= s.length() && s[i:i + old.length()].to_owned() == old {
      sb.write_string(new)
      i += old.length()
    } else {
      match s.get_char(i) {
        Some(c) => sb.write_char(c)
        None => ()
      }
      i += 1
    }
  }
  sb.to_string()
}

///|
fn unquote_scalar(s : String) -> String {
  if s.length() >= 2 &&
    s.get_char(0) == Some('\'') &&
    s.get_char(s.length() - 1) == Some('\'') {
    return s[1:s.length() - 1].to_owned().replace(old="''", new="'")
  }
  s
}

///|
/// Parse the scoped YAML subset into an ordered value tree.
pub fn yaml_model_from_text(text : String) -> YNode raise ConvertError {
  let lines = split_yaml_lines(text)
  if lines.is_empty() {
    raise ConvertError::CParse("empty YAML input", 1)
  }
  let (node, next) = parse_yaml_block(lines, 0, lines[0].indent)
  if next < lines.length() {
    raise ConvertError::CParse("trailing YAML content", lines[next].line_no)
  }
  node
}

///|
/// YAML scalar emission: single-quote only when the plain form would be
/// misread (empty, leading special char, numeric/bool/null literal,
/// comment or trailing space) — frozen-case anchored quoting rule.
fn yaml_scalar(s : String) -> String {
  let mut needs = false
  if s.is_empty() {
    needs = true
  }
  if !needs {
    match s.get_char(0) {
      Some(c) => {
        let ch = c.to_int()
        if ch == 42 || // *
          ch == 38 || // &
          ch == 33 || // !
          ch == 124 || // |
          ch == 62 || // >
          ch == 37 || // %
          ch == 64 || // @
          ch == 96 || // `
          ch == 39 || // '
          ch == 34 || // "
          ch == 123 || // {
          ch == 91 || // [
          ch == 45 || // -
          ch == 63 || // ?
          ch == 58 || // :
          ch == 44 { // ,
          needs = true
        }
      }
      None => needs = true
    }
  }
  if !needs {
    if looks_numeric(s) || str_contains(s, " #") {
      needs = true
    }
  }
  if !needs && s.length() > 0 {
    let last = s.get_char(s.length() - 1)
    if last == Some(' ') {
      needs = true
    }
  }
  if needs {
    "'" + s.replace(old="'", new="''") + "'"
  } else {
    s
  }
}

///|
fn looks_numeric(s : String) -> Bool {
  let mut digits = true
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some(c) => {
        let d = c.to_int()
        if d < 48 || d > 57 {
          digits = false
          break
        }
      }
      None => ()
    }
  }
  digits && s.length() > 0
}
