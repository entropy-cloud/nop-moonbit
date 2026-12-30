/// WI9 convert face — ordered XML tree + lexeme-order-preserving parser.
///
/// Deviation D-13 (owner doc §8.2): this parser intentionally provides a
/// scoped well-formedness scanner because the delivered shared chain
/// (`nop-serialization/xml` `xnode_from_text`) stores attributes in a
/// `Map` (iteration order unspecified) — attribute ORDER is the primary
/// lexeme carried by the convert channel's byte-pinned outputs, so an
/// ordered tree is mandatory. Dropped lexemes (prolog, comments, `x:dump`
/// marker attr, `x:post-extends` structural child) match the Nop model
/// load face (frozen expected bytes carry none of them). [S anchors:
/// KernelCliConvertCommand / AbstractDslResourcePersister chain; V: frozen
/// `record-mapping-yaml-to-xml` expected.]

///|
/// One ordered XML attribute (insertion order preserved).
pub(all) struct OAttr {
  name : String
  value : String
}

///|
/// Ordered XML element (attrs and children keep source order).
pub(all) struct OElem {
  tag : String
  attrs : Array[OAttr]
  children : Array[ONode]
}

///|
/// Ordered XML node. Text keeps its raw form: CDATA content is carried
/// with `is_cdata = true` so `<_>`-wrapped model values round-trip the
/// CDATA markers byte-exactly (frozen case `record-mapping-xml-to-yaml`).
pub(all) enum ONode {
  OElem(OElem)
  OText(String, Bool)
}

///|
/// Convert-face error domain (D-17: the ONLY externally pinned message is
/// the unsupported-transformation FQCN line; parse failures are
/// deterministic MoonBit-side rejects, never invented Java semantics).
pub(all) suberror ConvertError {
  /// No registered loader/saver combination (pinned reject face).
  CUnsupportedTransformation(String, String)
  /// Malformed / outside the scoped lexeme subset (D-18).
  CParse(String, Int32)
}

///|
/// Character scanner for the ordered XML parser (strict well-formed
/// subset; anything outside the frozen-case lexeme shapes fails loud
/// with `CParse`, never silent degrade — D-18).
priv struct XmlScanner {
  chars : String
  mut pos : Int32
  mut line : Int32
}

///|
fn XmlScanner::peek(self : XmlScanner) -> Char? {
  if self.pos < self.chars.length() {
    self.chars.get_char(self.pos)
  } else {
    None
  }
}

///|
fn XmlScanner::peek_at(self : XmlScanner, off : Int32) -> Char? {
  if self.pos + off < self.chars.length() {
    self.chars.get_char(self.pos + off)
  } else {
    None
  }
}

///|
fn XmlScanner::bump(self : XmlScanner) -> Char? {
  let c = self.peek()
  match c {
    Some(ch) => {
      if ch == '\n' {
        self.line = self.line + 1
      }
      self.pos = self.pos + 1
      c
    }
    None => None
  }
}

///|
fn XmlScanner::starts_with(self : XmlScanner, s : String) -> Bool {
  for i in 0..<s.length() {
    match self.peek_at(i) {
      Some(c) =>
        match s.get_char(i) {
          Some(sc) => if c != sc { return false }
          None => return false
        }
      None => return false
    }
  }
  true
}

///|
fn XmlScanner::skip_ws(self : XmlScanner) -> Unit {
  while self.peek() is Some(c) {
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      let _ = self.bump()
    } else {
      break
    }
  }
}

///|
fn XmlScanner::fail(self : XmlScanner, desc : String) -> ConvertError {
  ConvertError::CParse(desc, self.line)
}

///|
fn XmlScanner::skip_prolog(self : XmlScanner) -> Unit raise ConvertError {
  while true {
    self.skip_ws()
    if self.starts_with("<?") {
      self.skip_until("?>", "PI")
    } else if self.starts_with("<!--") {
      self.skip_until("-->", "comment")
    } else if self.starts_with("<!DOCTYPE") || self.starts_with("<!doctype") {
      raise self.fail("doctype/declaration construct outside scoped subset")
    } else {
      break
    }
  }
}

///|
fn XmlScanner::skip_until(
  self : XmlScanner,
  end : String,
  what : String,
) -> Unit raise ConvertError {
  while self.pos < self.chars.length() {
    if self.starts_with(end) {
      for _ in 0..<end.length() {
        let _ = self.bump()
      }
      return
    }
    let _ = self.bump()
  }
  raise self.fail("unterminated \{what}")
}

///|
fn XmlScanner::parse_name(self : XmlScanner) -> String raise ConvertError {
  let sb = StringBuilder()
  while self.peek() is Some(c) {
    let d = c.to_int()
    let alpha = (d >= 48 && d <= 57) ||
      (d >= 65 && d <= 90) ||
      (d >= 97 && d <= 122)
    if alpha || c == '_' || c == '-' || c == '.' || c == ':' {
      sb.write_char(c)
      let _ = self.bump()
    } else {
      break
    }
  }
  let name = sb.to_string()
  if name.is_empty() {
    raise self.fail("expected name")
  }
  name
}

///|
fn XmlScanner::parse_element(self : XmlScanner) -> OElem raise ConvertError {
  if !(self.peek() is Some('<')) {
    raise self.fail("expected '<'")
  }
  let _ = self.bump()
  let tag = self.parse_name()
  let attrs : Array[OAttr] = []
  while true {
    self.skip_ws()
    match self.peek() {
      Some('/') => {
        let _ = self.bump()
        if !(self.peek() is Some('>')) {
          raise self.fail("expected '>' after '/'")
        }
        let _ = self.bump()
        return OElem::{ tag, attrs, children: [], }
      }
      Some('>') => {
        let _ = self.bump()
        break
      }
      Some(_) => {
        let name = self.parse_name()
        self.skip_ws()
        if !(self.peek() is Some('=')) {
          raise self.fail("expected '=' after attribute name '\{name}'")
        }
        let _ = self.bump()
        self.skip_ws()
        let value = self.parse_attr_value()
        attrs.push(OAttr::{ name, value, })
      }
      None => raise self.fail("unexpected EOF in tag '\{tag}'")
    }
  }
  let children : Array[ONode] = []
  while true {
    match self.peek() {
      None => raise self.fail("unexpected EOF inside '\{tag}'")
      Some('<') =>
        if self.starts_with("</") {
          let _ = self.bump()
          let _ = self.bump()
          let close = self.parse_name()
          if close != tag {
            raise self.fail("mismatched close tag '\{close}' for '\{tag}'")
          }
          self.skip_ws()
          if !(self.peek() is Some('>')) {
            raise self.fail("expected '>' closing '\{tag}'")
          }
          let _ = self.bump()
          return OElem::{ tag, attrs, children, }
        } else if self.starts_with("<!--") {
          self.skip_until("-->", "comment")
        } else if self.starts_with("<?") {
          self.skip_until("?>", "PI")
        } else if self.starts_with("<![CDATA[") {
          for _ in 0..<9 {
            let _ = self.bump()
          }
          let sb = StringBuilder()
          while !self.starts_with("]]>") {
            match self.bump() {
              Some(c) => sb.write_char(c)
              None => raise self.fail("unterminated CDATA")
            }
          }
          for _ in 0..<3 {
            let _ = self.bump()
          }
          children.push(ONode::OText(sb.to_string(), true))
        } else {
          children.push(ONode::OElem(self.parse_element()))
        }
      Some(_) => {
        let sb = StringBuilder()
        while self.peek() is Some(c) {
          if c == '<' {
            break
          }
          let _ = self.bump()
          if c == '&' {
            sb.write_string(self.parse_entity())
          } else {
            sb.write_char(c)
          }
        }
        let t = sb.to_string()
        // pretty-print 容差：纯空白文本节点丢弃（对齐 XNodeParser 空白语义）
        if !is_all_whitespace(t) {
          children.push(ONode::OText(t, false))
        }
      }
    }
  }
  OElem::{ tag, attrs, children, }
}

///|
fn XmlScanner::parse_attr_value(self : XmlScanner) -> String raise ConvertError {
  let quote = match self.peek() {
    Some('"') => '"'
    Some('\'') => '\''
    _ => raise self.fail("attribute value must be quoted")
  }
  let _ = self.bump()
  let sb = StringBuilder()
  while true {
    match self.bump() {
      None => raise self.fail("unterminated attribute value")
      Some(c) =>
        if c == quote {
          break
        } else if c == '&' {
          sb.write_string(self.parse_entity())
        } else {
          sb.write_char(c)
        }
    }
  }
  sb.to_string()
}

///|
fn XmlScanner::parse_entity(self : XmlScanner) -> String raise ConvertError {
  // '&' already consumed
  let sb = StringBuilder()
  while self.peek() is Some(c) {
    if c == ';' {
      let _ = self.bump()
      let name = sb.to_string()
      match name {
        "amp" => return "&"
        "lt" => return "<"
        "gt" => return ">"
        "quot" => return "\""
        "apos" => return "'"
        _ => {
          if name.length() > 1 && name.get_char(0) == Some('#') {
            return self.numeric_entity(name)
          }
          raise self.fail("unsupported entity '\{name}'")
        }
      }
    }
    let _ = self.bump()
    sb.write_char(c)
    if sb.to_string().length() > 12 {
      raise self.fail("malformed entity")
    }
  }
  raise self.fail("unterminated entity")
}

///|
fn XmlScanner::numeric_entity(
  self : XmlScanner,
  name : String,
) -> String raise ConvertError {
  let body = name[1:name.length()].to_owned()
  let mut code = 0
  if body.length() > 1 &&
    (body.get_char(0) == Some('x') || body.get_char(0) == Some('X')) {
    let hex = body[1:body.length()].to_owned()
    for i in 0..<hex.length() {
      let c = match hex.get_char(i) {
        Some(c) => c
        None => raise self.fail("malformed numeric entity")
      }
      let d = c.to_int()
      let v = if d >= 48 && d <= 57 {
        d - 48
      } else if d >= 97 && d <= 102 {
        d - 87
      } else if d >= 65 && d <= 70 {
        d - 55
      } else {
        raise self.fail("malformed numeric entity")
      }
      code = code * 16 + v
    }
  } else {
    for i in 0..<body.length() {
      let d = match body.get_char(i) {
        Some(c) => c.to_int()
        None => raise self.fail("malformed numeric entity")
      }
      if d < 48 || d > 57 {
        raise self.fail("malformed numeric entity")
      }
      code = code * 10 + (d - 48)
    }
  }
  let sb = StringBuilder()
  let c = code.unsafe_to_char()
  sb.write_char(c)
  sb.to_string()
}

///|
/// Parse ordered XML text (well-formed subset: prolog/comment/PI skipped,
/// DOCTYPE rejected, entities decoded, CDATA marked). Fail-loud.
pub fn oelem_from_text(text : String) -> OElem raise ConvertError {
  let p : XmlScanner = XmlScanner::{ chars: text, pos: 0, line: 1, }
  p.skip_prolog()
  let root = p.parse_element()
  p.skip_ws()
  if p.peek() is Some(_) {
    raise ConvertError::CParse("trailing content after root element", p.line)
  }
  root
}

///|
/// Small prefix/suffix/contains helpers (core-baseline-agnostic; the
/// frozen corpus never needs multi-byte index arithmetic beyond these).
fn str_starts(s : String, prefix : String) -> Bool {
  s.length() >= prefix.length() && s[0:prefix.length()].to_owned() == prefix
}

///|
fn str_ends(s : String, suffix : String) -> Bool {
  s.length() >= suffix.length() &&
  s[s.length() - suffix.length():s.length()].to_owned() == suffix
}

///|
fn str_contains(s : String, needle : String) -> Bool {
  if needle.is_empty() {
    return true
  }
  if s.length() < needle.length() {
    return false
  }
  let mut i = 0
  while i + needle.length() <= s.length() {
    if s[i:i + needle.length()].to_owned() == needle {
      return true
    }
    i += 1
  }
  false
}

///|
fn is_all_whitespace(s : String) -> Bool {
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some(' ') | Some('\t') | Some('\n') | Some('\r') => ()
      _ => return false
    }
  }
  true
}
