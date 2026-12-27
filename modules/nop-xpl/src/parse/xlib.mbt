/// INV-P4 xlib 标签库声明解析（声明面 only——IXplTagLib / IXplTagAttribute /
/// IXplTagSlot / IXplTagVariable 的最小投影；标签**实现本体** = 注入注册，
/// 本期仅承接内置 c: 族，自定义标签实现族降级声明见 module README）。

///|
/// xlib 属性声明（IXplTagAttribute 面：name + 必备性 + 缺省值文本）。
#derive(Eq, Debug)
pub(all) struct AttrDecl {
  name : String
  mandatory : Bool
  default_value : String?
}

///|
/// xlib slot 声明（IXplTagSlot 面：name + 必备性 + slotScope 变量名）。
#derive(Eq, Debug)
pub(all) struct SlotDeclEntry {
  name : String
  mandatory : Bool
  scope_vars : Array[String]
}

///|
/// xlib 标签声明（IXplTag 面：tag name + attrs + slots；实现本体不落——
/// 注入面）。
#derive(Eq, Debug)
pub(all) struct TagDecl {
  name : String
  attrs : Array[AttrDecl]
  slots : Array[SlotDeclEntry]
}

///|
/// xlib 标签库（IXplTagLib 面：tags 按名索引）。
#derive(Eq, Debug)
pub(all) struct TagLib {
  tags : Map[String, TagDecl]
}

///|
/// xlib XML 文本 → TagLib（`.xlib` = XNode 树，`<lib>` 根 + `<tag>` 子节点，
/// 属性面 `<attr>` / 槽位面 `<slot>`）。
pub fn parse_xlib_text(text~ : String) -> TagLib raise XplError {
  let root = @xml.xnode_from_text(text~) catch {
    e => raise XplError::PSyntax(xml_err_text(e))
  }
  parse_xlib(root)
}

///|
/// XNode → TagLib。
pub fn parse_xlib(root : @xml.XNode) -> TagLib raise XplError {
  let elem = match root {
    @xml.Elem(e) => e
    @xml.Text(_) => raise XplError::PSyntax("xlib root must be an element")
  }
  let tags : Map[String, TagDecl] = Map::from_array([])
  for c in elem.children {
    let ce = match c {
      @xml.Elem(ce) => ce
      @xml.Text(_) => continue
    }
    if ce.tag == "tag" {
      let name = match ce.attrs.get("name") {
        Some(n) => n
        None => raise XplError::PSyntax("<tag> requires name attribute")
      }
      let attrs : Array[AttrDecl] = []
      let slots : Array[SlotDeclEntry] = []
      for sc in ce.children {
        match sc {
          @xml.Elem(se) =>
            match se.tag {
              "attr" =>
                attrs.push({
                  name: require_xlib_attr(se, "name"),
                  mandatory: attr_bool(se, "mandatory"),
                  default_value: se.attrs.get("default"),
                })
              "slot" =>
                slots.push({
                  name: require_xlib_attr(se, "name"),
                  mandatory: attr_bool(se, "mandatory"),
                  scope_vars: split_scope_vars(se.attrs.get("slotScope")),
                })
              _ =>
                raise XplError::PSyntax(
                  "unknown xlib declaration element <" + se.tag + ">",
                )
            }
          @xml.Text(_) => continue
        }
      }
      tags.set(name, { name, attrs, slots, })
    } else {
      raise XplError::PSyntax(
        "unknown xlib element <" + ce.tag + "> (expected <tag>)",
      )
    }
  }
  { tags, }
}

///|
fn require_xlib_attr(e : @xml.XElem, name : String) -> String raise XplError {
  match e.attrs.get(name) {
    Some(v) => v
    None => raise XplError::PSyntax("missing required attribute <" + name + ">")
  }
}

///|
fn attr_bool(e : @xml.XElem, name : String) -> Bool {
  match e.attrs.get(name) {
    Some("true") => true
    _ => false
  }
}

///|
fn split_scope_vars(v : String?) -> Array[String] {
  match v {
    None => []
    Some(s) => {
      let names : Array[String] = []
      for part in s.split(",") {
        let t = trim_str(part.to_owned())
        if t.length() > 0 {
          names.push(t)
        }
      }
      names
    }
  }
}
