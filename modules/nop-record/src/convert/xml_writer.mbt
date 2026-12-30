/// WI9 convert face — Nop-form XML writer (`CollectXmlHandler` projection).
///
/// Byte-form anchors [S]: `nop-core/src/main/java/io/nop/core/lang/xml/
/// handler/CollectXmlHandler.java` (indent 4 per level, prolog
/// `<?xml version="1.0" encoding="UTF-8" ?>`, attribute wrap when
/// `nChar + n > LINE_MAX` with `LINE_MAX = nop.core.xml.format.
/// max-chars-per-line` default 120, continuation = indent + tag.length+1
/// then the joining space, blank separator line before every indent-level-1
/// child, null/empty-value attribute skip is NOT applied here — the caller
/// omits empty attrs per the dict/model saver semantics) and
/// `XNode.saveToWriter` prolog form. [V] pinned by the frozen
/// `record-mapping-yaml-to-xml` / `dict-yaml-to-xml` expected bytes.

///|
/// Escape set projection: `StringHelper.XML_ATTR_ESCAPE_CHARS`
/// (`< > & nbsp "`) and `XML_VALUE_ESCAPE_CHARS` (`< > & nbsp`).
fn escape_attr(s : String) -> String {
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
fn escape_value(s : String) -> String {
  let sb = StringBuilder()
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some('<') => sb.write_string("&lt;")
      Some('>') => sb.write_string("&gt;")
      Some('&') => sb.write_string("&amp;")
      Some(c) if c.to_int() == 160 => sb.write_string("&#160;")
      Some(c) => sb.write_char(c)
      None => ()
    }
  }
  sb.to_string()
}

///|
/// `prevType` projection of CollectXmlHandler (NODE / VALUE / none).
priv enum PrevKind {
  PNone
  PNode
  PValue
}

///|
/// Streaming writer state (one root emission).
priv struct XmlWriter {
  sb : StringBuilder
  mut level : Int32
  mut prev : PrevKind
}

///|
const LINE_MAX : Int32 = 120

///|
fn XmlWriter::append_indent(self : XmlWriter, level : Int32) -> Unit {
  for _ in 0..<level {
    self.sb.write_string("    ")
  }
}

///|
/// `_beginNode` projection: indent (with the level-1 blank separator),
/// tag, ordered attrs with the LINE_MAX wrap rule.
fn XmlWriter::begin_node(self : XmlWriter, e : OElem) -> Unit {
  if self.level == 1 && self.prev is PNode {
    // 根结点的子节点多输出一个分隔行（CollectXmlHandler indentRoot）
    self.sb.write_char('\n')
  }
  // doIndent: newline when level > 0 or prev is NODE
  if self.level > 0 || self.prev is PNode {
    self.sb.write_char('\n')
  }
  self.append_indent(self.level)
  self.prev = PNode
  let mut n_char = e.tag.length() + 1 + self.level * 4
  self.sb.write_char('<')
  self.sb.write_string(e.tag)
  for a in e.attrs {
    let value = escape_attr(a.value)
    let n = a.name.length() + 4 + value.length()
    if n_char + n > LINE_MAX {
      self.sb.write_char('\n')
      self.append_indent(self.level)
      for _ in 0..<(e.tag.length() + 1) {
        self.sb.write_char(' ')
      }
      n_char = self.level * 4 + e.tag.length() + 1
    }
    n_char += n
    self.sb.write_char(' ')
    self.sb.write_string(a.name)
    self.sb.write_string("=\"")
    self.sb.write_string(value)
    self.sb.write_char('"')
  }
}

///|
fn XmlWriter::simple_node(self : XmlWriter, e : OElem) -> Unit {
  self.begin_node(e)
  self.sb.write_string("/>")
}

///|
fn XmlWriter::end_node(self : XmlWriter, tag : String) -> Unit {
  self.level = self.level - 1
  if !(self.prev is PValue) {
    self.sb.write_char('\n')
    self.append_indent(self.level)
  }
  self.sb.write_string("</")
  self.sb.write_string(tag)
  self.sb.write_char('>')
  self.prev = PNode
}

///|
fn XmlWriter::write_children(self : XmlWriter, e : OElem) -> Unit {
  self.sb.write_char('>')
  self.level = self.level + 1
  for c in e.children {
    match c {
      ONode::OElem(child) =>
        if child.children.length() == 0 {
          self.simple_node(child)
        } else {
          self.begin_node(child)
          self.write_children(child)
          self.end_node(child.tag)
        }
      ONode::OText(raw, is_cdata) => {
        // value(): CDATA keeps markers (with the `]]>` split rule),
        // plain text escapes via XML_VALUE_ESCAPE_CHARS.
        if is_cdata {
          self.sb.write_string("<![CDATA[")
          self.sb.write_string(
            str_replace(raw, old="]]>", new="]]]]><![CDATA[>"),
          )
          self.sb.write_string("]]>")
        } else {
          self.sb.write_string(escape_value(raw))
        }
        self.prev = PValue
      }
    }
  }
}

///|
/// Serialize a root element in Nop save form (prolog + handler walk).
pub fn oelem_to_text(root : OElem) -> String {
  let w : XmlWriter = XmlWriter::{ sb: StringBuilder(), level: 0, prev: PNone, }
  w.sb.write_string("<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n")
  if root.children.length() == 0 {
    w.simple_node(root)
  } else {
    w.begin_node(root)
    w.write_children(root)
    w.end_node(root.tag)
  }
  w.sb.to_string()
}
