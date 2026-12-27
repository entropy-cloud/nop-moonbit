/// XNode⇄Value 双向转换（B2 裁决的 Value 出口面；契约来源同 contract.mbt）。
///
/// Value 形态约定：
/// - Element → `VMap { "tag": VStr, "attrs": VMap[文本]（非空才有）, "children": VList（非空才有） }`
/// - 子文本节点 → `VStr`（原文，未再转义）；子元素 → 递归 Element 形态

///|
/// XNode → Value（children 顺序保持；attrs/children 为空则省键，形态规范化）
pub fn xnode_to_value(node : XNode) -> @value.Value {
  match node {
    Text(t) => @value.VStr(t)
    Elem(e) => {
      let m : Map[String, @value.Value] = Map([])
      m["tag"] = @value.VStr(e.tag)
      if e.attrs.length() > 0 {
        let attrs : Map[String, @value.Value] = Map([])
        for k, v in e.attrs {
          attrs[k] = @value.VStr(v)
        }
        m["attrs"] = @value.VMap(attrs)
      }
      if e.children.length() > 0 {
        let kids : Array[@value.Value] = []
        for c in e.children {
          kids.push(xnode_to_value(c))
        }
        m["children"] = @value.VList(kids)
      }
      @value.VMap(m)
    }
  }
}

///|
/// Value → XNode（非法形态显式报错：非 Map 元素、子节点含非 Value 形态值）
pub fn value_to_xnode(v : @value.Value) -> XNode raise XmlError {
  match v {
    @value.VStr(t) => Text(t)
    @value.VMap(m) => {
      let tag = match m.get("tag") {
        Some(@value.VStr(t)) => t
        Some(_) =>
          raise XmlError::XmlSyntax("element tag must be a string", 0, 0)
        None => raise XmlError::XmlSyntax("element missing tag", 0, 0)
      }
      let attrs : Map[String, String] = Map([])
      match m.get("attrs") {
        Some(@value.VMap(am)) =>
          for k, val in am {
            match val {
              @value.VStr(s) => attrs[k] = s
              _ =>
                raise XmlError::XmlSyntax(
                  "attribute value must be a string: \{k}",
                  0,
                  0,
                )
            }
          }
        Some(_) => raise XmlError::XmlSyntax("attrs must be a map", 0, 0)
        None => ()
      }
      let children : Array[XNode] = []
      match m.get("children") {
        Some(@value.VList(xs)) =>
          for x in xs {
            children.push(value_to_xnode(x))
          }
        Some(_) => raise XmlError::XmlSyntax("children must be a list", 0, 0)
        None => ()
      }
      Elem({ tag, attrs, children, })
    }
    _ => raise XmlError::XmlSyntax("element must be a map or string", 0, 0)
  }
}

///|

///|
test "xnode_to_value / value_to_xnode 与解析器互通（往返恒等）" {
  let text = "<app ver=\"2\"><name>nop</name></app>"
  let node = xnode_from_text(text~)
  assert_eq(value_to_xnode(xnode_to_value(node)), node)
}
