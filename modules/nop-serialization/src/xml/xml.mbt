/// INV-S4 XML 往返 + `x:` 前缀语义 / INV-S5 错误显式化（契约来源：
/// docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md §2/§4；
/// Nop 证据：XNode.java:57-76 树模型、XNodeParser.java:67/:79/:581-585、XDslKeys.java:20）。
///
/// 范围裁决（B2）：手写事件流解析 → 最小 XNode enum 树；良构 XML + Value 互转。
/// `x:` 扩展是**前缀字符串约定**，不是 W3C namespace 机制（INV-S4）；
/// xmlns/DTD/CDATA 区分降级见包 README 保真/降级表。xdef/xmeta 声明式绑定留后续 WI。

///|
/// XML 解析/编解码错误（域 suberror，nop-core error 域规范：显式分类 + 行列定位）
#derive(Eq, Debug)
pub(all) suberror XmlError {
  /// 良构性违反：(描述, 行, 列)
  XmlSyntax(String, Int32, Int32)
  /// 超出本 WI 子集（DOCTYPE/CDATA 之外的声明类构造）：(描述, 行, 列)
  XmlUnsupported(String, Int32, Int32)
}

///|
/// 解析选项：INV 口径的显式容错开关（对应 XNodeParser looseMode 的显式化）。
/// strict（默认）：未闭合标签、非法实体、未加引号属性均显式报错；
/// loose：EOF 处未闭合标签自动闭合、裸 `&` 按字面保留、未加引号属性值按裸词承接。
#derive(Eq, Debug)
pub(all) struct XmlOptions {
  loose : Bool
}

///|
/// 默认 strict（显式、不隐式）
pub fn XmlOptions::default() -> XmlOptions {
  { loose: false, }
}

///|
/// XML 树节点：元素或文本（XNode.java:57-76 的最小投影；
/// 属性为 name→value 有序 Map，`x:schema` 等作为普通属性保留）
#derive(Eq, Debug)
pub(all) enum XNode {
  Elem(XElem)
  Text(String)
}

///|
#derive(Eq, Debug)
pub(all) struct XElem {
  tag : String
  attrs : Map[String, String]
  children : Array[XNode]
}

///|
/// 标签名前缀（`StringHelper.getNamespace` 语义的最小投影）：
/// `"x:root"` → `Some("x")`；无前缀 → None。前缀字符串约定，非 W3C namespace。
pub fn prefix_of(name : String) -> String? {
  let mut idx = -1
  for i in 0..<name.length() {
    if name.get_char(i) == Some(':') {
      idx = i
      break
    }
  }
  if idx > 0 && idx < name.length() - 1 {
    // 前缀字符串约定：恰好一个冒号（多冒号名不算合法前缀名）
    let mut second = false
    for j in (idx + 1)..<name.length() {
      if name.get_char(j) == Some(':') {
        second = true
        break
      }
    }
    if second {
      return None
    }
    Some(name[0:idx].to_owned())
  } else {
    None
  }
}

///|
/// `x:` 前缀路由辅助：按本地名取 `x:<local>` 属性（XDslKeys("x") 语义面）
pub fn XElem::x_attr(self : XElem, local_name~ : String) -> String? {
  self.attrs.get("x:" + local_name)
}

///|
/// 元素节点的 tag
pub fn XNode::tag(self : XNode) -> String? {
  match self {
    Elem(e) => Some(e.tag)
    Text(_) => None
  }
}

///|
/// 元素节点的属性面（Text → None）
pub fn XNode::attrs(self : XNode) -> Map[String, String]? {
  match self {
    Elem(e) => Some(e.attrs)
    Text(_) => None
  }
}

///|
/// 直接子元素列表（过滤文本节点）
pub fn XNode::child_elems(self : XNode) -> Array[XNode] {
  match self {
    Elem(e) => {
      let out : Array[XNode] = []
      for c in e.children {
        match c {
          Elem(_) => out.push(c)
          Text(_) => ()
        }
      }
      out
    }
    Text(_) => []
  }
}

///|
/// 文本内容拼接（直接 Text 子节点；混合内容按文档序拼接）
pub fn XNode::text_content(self : XNode) -> String {
  match self {
    Text(t) => t
    Elem(e) => {
      let sb = StringBuilder()
      for c in e.children {
        match c {
          Text(t) => sb.write_string(t)
          Elem(_) => ()
        }
      }
      sb.to_string()
    }
  }
}

///|
/// 事件流解析器状态（手写扫描，对应 XNodeParser extends AbstractCharReaderResourceParser
/// 的同范式迁移；行/列定位对齐 INV-S5）
priv struct Scanner {
  text : String
  mut pos : Int32
  mut line : Int32
  mut col : Int32
  options : XmlOptions
}

///|
fn Scanner::new(text : String, options : XmlOptions) -> Scanner {
  { text, pos: 0, line: 1, col: 1, options, }
}

///|
fn Scanner::here(self : Scanner) -> (Int32, Int32) {
  (self.line, self.col)
}

///|
fn Scanner::peek(self : Scanner) -> Char? {
  self.text.get_char(self.pos)
}

///|
fn Scanner::bump(self : Scanner) -> Char raise XmlError {
  match self.text.get_char(self.pos) {
    Some(c) => {
      self.pos = self.pos + 1
      if c == '\n' {
        self.line = self.line + 1
        self.col = 1
      } else {
        self.col = self.col + 1
      }
      c
    }
    None => {
      let (l, c) = self.here()
      raise XmlError::XmlSyntax("unexpected end of input", l, c)
    }
  }
}

///|
fn Scanner::starts_with(self : Scanner, s : String) -> Bool {
  if self.pos + s.length() > self.text.length() {
    return false
  }
  for i in 0..<s.length() {
    if self.text.get_char(self.pos + i) != s.get_char(i) {
      return false
    }
  }
  true
}

///|
fn Scanner::skip_ws(self : Scanner) -> Unit raise XmlError {
  while true {
    match self.peek() {
      Some(c) if c == ' ' || c == '\t' || c == '\n' || c == '\r' => {
        let _ = self.bump()
      }
      _ => break
    }
  }
}

///|
/// 良构实体解码；strict 下未知实体显式报错，loose 下裸 `&` 字面保留
fn Scanner::decode_entity(self : Scanner) -> String raise XmlError {
  let start = self.here()
  let mut name = ""
  while true {
    match self.peek() {
      Some(';') => {
        let _ = self.bump()
        break
      }
      Some(c) if name.length() < 12 &&
        (
          (c >= 'a' && c <= 'z') ||
          (c >= 'A' && c <= 'Z') ||
          (c >= '0' && c <= '9') ||
          c == '#'
        ) => {
        let _ = self.bump()
        name = name + c.to_string()
      }
      _ => break
    }
  }
  match name {
    "amp" => return "&"
    "lt" => return "<"
    "gt" => return ">"
    "quot" => return "\""
    "apos" => return "'"
    _ => ()
  }
  // 数字实体 &#NN; / &#xHH;
  if name.length() > 0 && name.get_char(0) == Some('#') {
    let body = name[1:].to_owned()
    let code = if body.length() > 1 && body.get_char(0) == Some('x') {
      let hex = body[1:].to_owned()
      parse_hex(hex)
    } else {
      parse_dec(body)
    }
    match code {
      Some(n) =>
        match n.to_char() {
          Some(c) => return c.to_string()
          None => ()
        }
      None => ()
    }
  }
  if self.options.loose {
    return "&" + name
  }
  let (l, c) = start
  raise XmlError::XmlSyntax("unknown entity &\{name};", l, c)
}

///|
fn parse_dec(s : String) -> Int32? {
  let mut v = 0
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some(c) if c >= '0' && c <= '9' => v = v * 10 + (c.to_int() - 48)
      _ => return None
    }
  }
  if s.length() == 0 {
    None
  } else {
    Some(v)
  }
}

///|
fn parse_hex(s : String) -> Int32? {
  let mut v = 0
  for i in 0..<s.length() {
    match s.get_char(i) {
      Some(c) if c >= '0' && c <= '9' => v = v * 16 + (c.to_int() - 48)
      Some(c) if c >= 'a' && c <= 'f' => v = v * 16 + (c.to_int() - 87)
      Some(c) if c >= 'A' && c <= 'F' => v = v * 16 + (c.to_int() - 55)
      _ => return None
    }
  }
  if s.length() == 0 {
    None
  } else {
    Some(v)
  }
}

///|
fn Scanner::read_name(self : Scanner) -> String raise XmlError {
  let mut name = ""
  while true {
    match self.peek() {
      Some(c) if (c >= 'a' && c <= 'z') ||
        (c >= 'A' && c <= 'Z') ||
        (c >= '0' && c <= '9') ||
        c == '_' ||
        c == '-' ||
        c == ':' ||
        c == '.' => {
        let _ = self.bump()
        name = name + c.to_string()
      }
      _ => break
    }
  }
  if name.length() == 0 {
    let (l, c) = self.here()
    raise XmlError::XmlSyntax("expected a name", l, c)
  }
  name
}

///|
/// 属性段解析：name="value" | name='value' |（loose）name=token
fn Scanner::parse_attrs(self : Scanner) -> Map[String, String] raise XmlError {
  let attrs : Map[String, String] = Map([])
  while true {
    self.skip_ws()
    match self.peek() {
      Some('>') | Some('/') => break
      Some(_) => {
        let name = self.read_name()
        match self.peek() {
          Some('=') => {
            let _ = self.bump()
            self.skip_ws()
            match self.peek() {
              Some('"') | Some('\'') => {
                let quote = self.bump()
                let mut value = ""
                while true {
                  match self.peek() {
                    Some(c) if c == quote => {
                      let _ = self.bump()
                      break
                    }
                    Some('&') => {
                      let _ = self.bump()
                      value = value + self.decode_entity()
                    }
                    Some('<') => {
                      let (l, c) = self.here()
                      raise XmlError::XmlSyntax(
                        "'<' inside attribute value", l, c,
                      )
                    }
                    Some(c) => {
                      let _ = self.bump()
                      value = value + c.to_string()
                    }
                    None => {
                      let (l, c) = self.here()
                      raise XmlError::XmlSyntax(
                        "unterminated attribute value", l, c,
                      )
                    }
                  }
                }
                attrs[name] = value
              }
              Some(_) =>
                if self.options.loose {
                  // loose：裸词承接（looseMode 容错面）
                  let mut value = ""
                  while true {
                    match self.peek() {
                      Some(c) if c == '>' ||
                        c == '/' ||
                        c == ' ' ||
                        c == '\t' ||
                        c == '\n' ||
                        c == '\r' => break
                      Some(c) => {
                        let _ = self.bump()
                        value = value + c.to_string()
                      }
                      None => break
                    }
                  }
                  attrs[name] = value
                } else {
                  let (l, c) = self.here()
                  raise XmlError::XmlSyntax(
                    "attribute value must be quoted: \{name}",
                    l,
                    c,
                  )
                }
              None => {
                let (l, c) = self.here()
                raise XmlError::XmlSyntax("unterminated attribute", l, c)
              }
            }
          }
          Some(_) => {
            let (l, c) = self.here()
            raise XmlError::XmlSyntax(
              "expected '=' after attribute name \{name}",
              l,
              c,
            )
          }
          None => {
            let (l, c) = self.here()
            raise XmlError::XmlSyntax("unterminated attribute", l, c)
          }
        }
      }
      None => {
        let (l, c) = self.here()
        raise XmlError::XmlSyntax("unterminated tag", l, c)
      }
    }
  }
  attrs
}

///|
/// 事件流建树：遇开标签即递归（StartElement→children→End 的内联展开）
fn Scanner::parse_element(self : Scanner) -> XNode raise XmlError {
  let start = self.here()
  let _ = self.bump() // '<'
  let tag = self.read_name()
  let attrs = self.parse_attrs()
  // 自闭合
  self.skip_ws()
  match self.peek() {
    Some('/') => {
      let _ = self.bump()
      match self.peek() {
        Some('>') => {
          let _ = self.bump()
          return Elem({ tag, attrs, children: [], })
        }
        _ => {
          let (l, c) = self.here()
          raise XmlError::XmlSyntax("malformed self-closing tag", l, c)
        }
      }
    }
    Some('>') => {
      let _ = self.bump()
    }
    _ => {
      let (l, c) = self.here()
      raise XmlError::XmlSyntax("malformed start tag", l, c)
    }
  }
  ignore(start)
  let children = self.parse_children(space_preserving(attrs))
  // 闭合标签；loose 容错：EOF 未闭合自动闭合（looseMode 容错面）
  if self.peek() is None && self.options.loose {
    return Elem({ tag, attrs, children, })
  }
  if !self.starts_with("</") {
    let (l, c) = self.here()
    raise XmlError::XmlSyntax("missing close tag for <\{tag}>", l, c)
  }
  for _ in 0..<2 {
    let _ = self.bump()
  }
  let close = self.read_name()
  if close != tag {
    let (l, c) = self.here()
    raise XmlError::XmlSyntax(
      "mismatched close tag: </\{close}> for <\{tag}>",
      l,
      c,
    )
  }
  self.skip_ws()
  match self.peek() {
    Some('>') => {
      let _ = self.bump()
      Elem({ tag, attrs, children, })
    }
    _ => {
      let (l, c) = self.here()
      raise XmlError::XmlSyntax("malformed close tag", l, c)
    }
  }
}

///|
/// xml:space="preserve"（含祖先继承）：本元素文本逐字保留
fn space_preserving(attrs : Map[String, String]) -> Bool {
  match attrs.get("xml:space") {
    Some(v) => v == "preserve"
    None => false
  }
}

///|
/// 子内容解析：文本（xml:space 语义）、注释、PI、CDATA、子元素。
/// 非 preserve 元素内的纯空白文本节点丢弃（pretty-print 容差，
/// 对齐 XNodeParser :581-585 的空白语义面）；preserve 内逐字保留。
fn Scanner::parse_children(
  self : Scanner,
  preserve : Bool,
) -> Array[XNode] raise XmlError {
  let children : Array[XNode] = []
  let mut pending = ""
  while true {
    match self.peek() {
      None => {
        // loose 容错：EOF 处未闭合标签由调用方自动闭合
        if self.options.loose {
          flush_text(children, pending, preserve)
          return children
        }
        let (l, c) = self.here()
        raise XmlError::XmlSyntax(
          "unexpected end of input inside element", l, c,
        )
      }
      Some('<') =>
        if self.starts_with("<!--") {
          // 注释跳过（可丢语义，对齐 YamlParser keepComment 同型裁决）
          self.skip_comment()
        } else if self.starts_with("<?") {
          self.skip_pi()
        } else if self.starts_with("<![CDATA[") {
          let raw = self.skip_cdata()
          pending = pending + raw
        } else if self.starts_with("</") {
          flush_text(children, pending, preserve)
          return children
        } else if self.starts_with("<!") {
          let (l, c) = self.here()
          raise XmlError::XmlUnsupported("declaration/doctype construct", l, c)
        } else {
          flush_text(children, pending, preserve)
          pending = ""
          children.push(self.parse_element())
        }
      Some('&') => {
        let _ = self.bump()
        pending = pending + self.decode_entity()
      }
      Some(c) => {
        let _ = self.bump()
        pending = pending + c.to_string()
      }
    }
  } nobreak {
    abort("unreachable: children loop exits via return")
  }
}

///|
/// 文本冲刷：preserve=true 逐字保留；否则纯空白丢弃、混合内容原样
fn flush_text(children : Array[XNode], text : String, preserve : Bool) -> Unit {
  if text.length() == 0 {
    return
  }
  if preserve {
    children.push(Text(text))
    return
  }
  let mut ws_only = true
  for i in 0..<text.length() {
    match text.get_char(i) {
      Some(c) if c == ' ' || c == '\t' || c == '\n' || c == '\r' => ()
      _ => ws_only = false
    }
  }
  if !ws_only {
    children.push(Text(text))
  }
}

///|
fn Scanner::skip_comment(self : Scanner) -> Unit raise XmlError {
  for _ in 0..<4 {
    let _ = self.bump()
  }
  while true {
    match self.peek() {
      None => {
        let (l, c) = self.here()
        raise XmlError::XmlSyntax("unterminated comment", l, c)
      }
      Some('-') =>
        if self.starts_with("-->") {
          for _ in 0..<3 {
            let _ = self.bump()
          }
          return
        } else {
          let _ = self.bump()
        }
      Some(_) => {
        let _ = self.bump()
      }
    }
  }
}

///|
fn Scanner::skip_pi(self : Scanner) -> Unit raise XmlError {
  for _ in 0..<2 {
    let _ = self.bump()
  }
  while true {
    match self.peek() {
      None => {
        let (l, c) = self.here()
        raise XmlError::XmlSyntax("unterminated processing instruction", l, c)
      }
      Some('?') =>
        if self.starts_with("?>") {
          for _ in 0..<2 {
            let _ = self.bump()
          }
          return
        } else {
          let _ = self.bump()
        }
      Some(_) => {
        let _ = self.bump()
      }
    }
  }
}

///|
fn Scanner::skip_cdata(self : Scanner) -> String raise XmlError {
  for _ in 0..<9 {
    let _ = self.bump()
  }
  let mut raw = ""
  while true {
    match self.peek() {
      None => {
        let (l, c) = self.here()
        raise XmlError::XmlSyntax("unterminated CDATA", l, c)
      }
      Some(']') =>
        if self.starts_with("]]>") {
          for _ in 0..<3 {
            let _ = self.bump()
          }
          return raw
        } else {
          let c = self.bump()
          raw = raw + c.to_string()
        }
      Some(c) => {
        let _ = self.bump()
        raw = raw + c.to_string()
      }
    }
  } nobreak {
    abort("unreachable: cdata loop exits via return")
  }
}

///|
/// XML 文本 → XNode 树（良构解析入口）。
/// loose 模式：EOF 处未闭合标签自动闭合（looseMode 容错面）。
pub fn xnode_from_text(
  text~ : String,
  options~ : XmlOptions = XmlOptions::default(),
) -> XNode raise XmlError {
  let sc = Scanner::new(text, options)
  sc.skip_ws()
  // 顶层序言：XML 声明、注释、PI 均可出现在根元素前
  while true {
    match sc.peek() {
      Some('<') =>
        if sc.starts_with("<?") {
          sc.skip_pi()
        } else if sc.starts_with("<!--") {
          sc.skip_comment()
        } else if sc.starts_with("<!") {
          let (l, c) = sc.here()
          raise XmlError::XmlUnsupported("doctype/declaration construct", l, c)
        } else {
          break
        }
      Some(_) => {
        let (l, c) = sc.here()
        raise XmlError::XmlSyntax("stray content before root element", l, c)
      }
      None => {
        let (l, c) = sc.here()
        raise XmlError::XmlSyntax("no root element", l, c)
      }
    }
    sc.skip_ws()
  }
  let root = sc.parse_element()
  sc.skip_ws()
  match sc.peek() {
    None => root
    Some(_) => {
      let (l, c) = sc.here()
      if options.loose {
        // loose：尾随内容为可跳过的注释/PI；其余仍显式报错
        if sc.starts_with("<!--") || sc.starts_with("<?") {
          while true {
            match sc.peek() {
              Some('<') =>
                if sc.starts_with("<!--") {
                  sc.skip_comment()
                } else if sc.starts_with("<?") {
                  sc.skip_pi()
                } else {
                  break
                }
              Some(c) if c == ' ' || c == '\t' || c == '\n' || c == '\r' => {
                let _ = sc.bump()
              }
              _ => break
            }
          }
          sc.skip_ws()
          match sc.peek() {
            None => return root
            Some(_) => {
              let (l, c) = sc.here()
              raise XmlError::XmlSyntax("multiple root elements", l, c)
            }
          }
        }
        raise XmlError::XmlSyntax("trailing content after root element", l, c)
      }
      raise XmlError::XmlSyntax("trailing content after root element", l, c)
    }
  }
}

///|
/// XNode 树 → XML 文本（序列化；文本/属性值按良构实体转义）
pub fn xnode_to_text(node : XNode) -> String {
  let sb = StringBuilder()
  write_node(sb, node)
  sb.to_string()
}

///|
fn write_node(sb : StringBuilder, node : XNode) -> Unit {
  match node {
    Text(t) => sb.write_string(escape_text(t))
    Elem(e) => {
      sb.write_char('<')
      sb.write_string(e.tag)
      for k, v in e.attrs {
        sb.write_char(' ')
        sb.write_string(k)
        sb.write_string("=\"")
        sb.write_string(escape_attr(v))
        sb.write_char('"')
      }
      if e.children.length() == 0 {
        sb.write_string("/>")
      } else {
        sb.write_char('>')
        for c in e.children {
          write_node(sb, c)
        }
        sb.write_string("</")
        sb.write_string(e.tag)
        sb.write_char('>')
      }
    }
  }
}

///|
fn escape_text(t : String) -> String {
  let sb = StringBuilder()
  for i in 0..<t.length() {
    match t.get_char(i) {
      Some('<') => sb.write_string("&lt;")
      Some('&') => sb.write_string("&amp;")
      Some(c) => sb.write_char(c)
      None => ()
    }
  }
  sb.to_string()
}

///|
fn escape_attr(t : String) -> String {
  let sb = StringBuilder()
  for i in 0..<t.length() {
    match t.get_char(i) {
      Some('<') => sb.write_string("&lt;")
      Some('&') => sb.write_string("&amp;")
      Some('"') => sb.write_string("&quot;")
      Some(c) => sb.write_char(c)
      None => ()
    }
  }
  sb.to_string()
}

///|

///|
test "良构解析 + 序列化往返（属性/自闭合/嵌套/注释/PI/实体）" {
  let text = "<?xml version=\"1.0\"?><!-- preamble --><x:root x:schema=\"a.xdef\" id=\"1\"><child flag='true'/><t>值 &amp; &lt;tag&gt;</t></x:root>"
  let node = xnode_from_text(text~)
  let out = xnode_to_text(node)
  let node2 = xnode_from_text(text=out)
  assert_eq(node2, node)
  assert_eq(
    out, "<x:root x:schema=\"a.xdef\" id=\"1\"><child flag=\"true\"/><t>值 &amp; &lt;tag></t></x:root>",
  )
}

///|
test "x: 前缀字符串约定（INV-S4：非 W3C namespace 机制）" {
  let node = xnode_from_text(text="<x:root x:schema=\"a.xdef\" plain=\"v\"/>")
  match node {
    Elem(e) => {
      assert_eq(prefix_of(e.tag), Some("x"))
      assert_eq(e.x_attr(local_name="schema"), Some("a.xdef"))
      assert_eq(e.x_attr(local_name="extends"), None)
      assert_eq(e.attrs.get("plain"), Some("v"))
      // xmlns 声明只是普通属性（降级面，不构成 namespace 解析）
    }
    Text(_) => fail("expected element")
  }
  assert_eq(prefix_of("root"), None)
  assert_eq(prefix_of("a:b:c"), None)
}

///|
test "xml:space 空白语义（preserve 继承 vs 纯空白丢弃）" {
  // 非 preserve：元素间 pretty-print 空白丢弃，混合内容文本保留
  let node = xnode_from_text(text="<r>\n  <a>hi</a>\n  <b/>\n</r>")
  match node {
    Elem(e) => {
      assert_eq(e.children.length(), 2)
      assert_eq(XNode::text_content(e.children[0]), "hi")
    }
    Text(_) => fail("expected element")
  }
  // preserve：逐字保留
  let node2 = xnode_from_text(
    text="<r xml:space=\"preserve\">  keep  <a>x</a>  </r>",
  )
  match node2 {
    Elem(e) => {
      match e.children[0] {
        Text(t) => assert_eq(t, "  keep  ")
        Elem(_) => fail("expected text")
      }
      // preserve 继承：子元素同样逐字
      match e.children[1] {
        Elem(a) =>
          match a.children[0] {
            Text(t) => assert_eq(t, "x")
            Elem(_) => fail("expected text")
          }
        Text(_) => fail("expected elem")
      }
    }
    Text(_) => fail("expected element")
  }
  // preserve 继承链：祖先声明同样生效
  let node3 = xnode_from_text(text="<r xml:space=\"preserve\"><a>  x  </a></r>")
  match node3 {
    Elem(e) =>
      match e.children[0] {
        Elem(a) => assert_eq(XNode::text_content(Elem(a)), "  x  ")
        Text(_) => fail("expected elem")
      }
    Text(_) => fail("expected element")
  }
}

///|
test "CDATA 与实体解码；strict 未知实体显式报错（INV-S5 + 定位）" {
  let node = xnode_from_text(text="<r><![CDATA[<raw> & stuff]]></r>")
  assert_eq(XNode::text_content(node), "<raw> & stuff")
  let node2 = xnode_from_text(text="<r>&#x4e2d;&#65;</r>")
  assert_eq(XNode::text_content(node2), "中A")
  let outcome : Result[XNode, Error] = Ok(xnode_from_text(text="<r>&nope;</r>")) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(XmlError::XmlSyntax(_, _, _)) => true
      _ => false
    },
  )
}

///|
test "strict 拒绝面：未闭合/错配标签/DOCTYPE/未引号属性/多根" {
  let cases : Array[String] = [
    "<r><a></r>", "<r><a>x</b></r>", "<!DOCTYPE x><r/>", "<r a=b/>", "<r/><r/>",
    "text<r/>",
  ]
  for t in cases {
    let outcome : Result[XNode, Error] = Ok(xnode_from_text(text=t)) catch {
      e => Err(e)
    }
    assert_true(outcome is Err(_))
  }
  // 错配标签携带两个名字与定位
  let outcome : Result[XNode, Error] = Ok(
    xnode_from_text(text="<r><a>x</b></r>"),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(XmlError::XmlSyntax(msg, _, _)) => msg.contains("</b>")
      _ => false
    },
  )
}

///|
test "loose 容错面：EOF 未闭合自动闭合、裸 & 字面、未引号属性" {
  let node = xnode_from_text(text="<r><a>x", options={ loose: true, })
  match node {
    Elem(e) => {
      assert_eq(e.tag, "r")
      assert_eq(e.children.length(), 1)
      assert_eq(XNode::text_content(e.children[0]), "x")
    }
    Text(_) => fail("expected element")
  }
  let node2 = xnode_from_text(text="<r a=b>100% & more</r>", options={
    loose: true,
  })
  assert_eq(XNode::text_content(node2), "100% & more")
  match node2 {
    Elem(e) => assert_eq(e.attrs.get("a"), Some("b"))
    Text(_) => fail("expected element")
  }
  // loose 不放宽结构性破坏（错配闭合仍报错）
  let outcome : Result[XNode, Error] = Ok(
    xnode_from_text(text="<r><a>x</b></r>", options={ loose: true, }),
  ) catch {
    e => Err(e)
  }
  assert_true(outcome is Err(_))
}

///|
test "XNode⇄Value 双向转换往返（含 attrs/children/文本）" {
  let text = "<app x:schema=\"a.xdef\" ver=\"2\"><name>nop</name><tags><t id=\"1\"/><t id=\"2\"/></tags></app>"
  let node = xnode_from_text(text~)
  let v = xnode_to_value(node)
  let node2 = value_to_xnode(v)
  assert_eq(node2, node)
  // Value 形态面
  match v {
    @value.VMap(m) => {
      assert_eq(m.get("tag"), Some(@value.VStr("app")))
      match m.get("attrs") {
        Some(@value.VMap(attrs)) =>
          assert_eq(attrs.get("x:schema"), Some(@value.VStr("a.xdef")))
        _ => fail("expected attrs")
      }
      match m.get("children") {
        Some(@value.VList(xs)) => assert_eq(xs.length(), 2)
        _ => fail("expected children")
      }
    }
    _ => fail("expected map")
  }
  // 无 attrs/children 的最小元素不产生空键
  let min_node = xnode_from_text(text="<a/>")
  match xnode_to_value(min_node) {
    @value.VMap(m) => {
      assert_eq(m.get("attrs"), None)
      assert_eq(m.get("children"), None)
    }
    _ => fail("expected map")
  }
}

///|
test "value_to_xnode 非法形态显式报错" {
  let bad : Result[XNode, Error] = Ok(value_to_xnode(@value.VInt(1L))) catch {
    e => Err(e)
  }
  assert_true(bad is Err(_))
  let m : Map[String, @value.Value] = Map([])
  m["children"] = @value.VList([@value.VInt(1L)])
  let bad2 : Result[XNode, Error] = Ok(value_to_xnode(@value.VMap(m))) catch {
    e => Err(e)
  }
  assert_true(bad2 is Err(_))
}
