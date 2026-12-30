/// WI9 convert face — emission bridges: MNode -> lexeme-faithful YAML,
/// YNode -> MNode, MNode -> Nop-form XML root emission.

///|
/// Model-level classifier shared by both directions (D-14).
fn is_collection_key(key : String) -> Bool {
  key == "fields" || key == "patternFields" || key == "mappings"
}

///|
fn is_node_child_key(key : String) -> Bool {
  key == "schema"
}

///|
/// MNode -> YAML text (record-mappings form). Root = attr keys, then the
/// `mappings` collection; mapping/field items follow the frozen bytes:
/// collection key at the item prop indent, item `- ` at the SAME indent
/// (indentless sequence), item props at indent+2, node-child keys at +2.
pub fn record_model_to_yaml(root : MNode) -> String raise ConvertError {
  let sb = StringBuilder()
  for p in root.props {
    sb.write_string(p.0)
    sb.write_string(": ")
    sb.write_string(yaml_scalar(p.1))
    sb.write_char('\n')
  }
  for c in root.children {
    match c {
      MChild::MList(key, items) => {
        sb.write_string(key)
        sb.write_string(":\n")
        for item in items {
          emit_item(sb, item, 0)
        }
      }
      _ => raise ConvertError::CParse("unexpected root child", 0)
    }
  }
  sb.to_string()
}

///|
fn emit_item(
  sb : StringBuilder,
  node : MNode,
  indent : Int32,
) -> Unit raise ConvertError {
  // first prop on the `- ` line, remaining props at indent + 2
  let mut first = true
  for p in node.props {
    let key_indent = if first {
      sb.write_string(spaces(indent))
      sb.write_string("- ")
      indent + 2
    } else {
      sb.write_string(spaces(indent + 2))
      indent + 2
    }
    sb.write_string(p.0)
    sb.write_string(": ")
    sb.write_string(yaml_scalar(p.1))
    sb.write_char('\n')
    let _ = key_indent
    first = false
  }
  for c in node.children {
    match c {
      MChild::MList(key, items) => {
        sb.write_string(spaces(indent + 2))
        sb.write_string(key)
        if items.length() == 0 {
          // Nop dumper empty-flow form: `[\n<key indent + 2>]`
          sb.write_string(": [\n")
          sb.write_string(spaces(indent + 4))
          sb.write_string("]\n")
        } else {
          sb.write_string(":\n")
          for item in items {
            emit_item(sb, item, indent + 2)
          }
        }
      }
      MChild::MNode(key, child) => {
        sb.write_string(spaces(indent + 2))
        sb.write_string(key)
        if child.props.is_empty() && child.children.is_empty() {
          // Nop dumper empty-flow form: `{\n<key indent + 2>}`
          sb.write_string(": {\n")
          sb.write_string(spaces(indent + 4))
          sb.write_string("}\n")
        } else {
          sb.write_string(":\n")
          for p in child.props {
            sb.write_string(spaces(indent + 4))
            sb.write_string(p.0)
            sb.write_string(": ")
            sb.write_string(yaml_scalar(p.1))
            sb.write_char('\n')
          }
        }
      }
      MChild::MXml(key, raw) => {
        sb.write_string(spaces(indent + 2))
        sb.write_string(key)
        sb.write_string(": <_>")
        sb.write_string(raw)
        sb.write_string("</_>\n")
      }
    }
  }
}

///|
fn spaces(n : Int32) -> String {
  let sb = StringBuilder()
  for _ in 0..<n {
    sb.write_char(' ')
  }
  sb.to_string()
}

///|
/// YNode (parsed scoped YAML) -> record-mappings MNode.
pub fn record_model_from_yaml(root : YNode) -> MNode raise ConvertError {
  let entries = match root {
    YNode::YM(entries) => entries
    _ => raise ConvertError::CParse("model root must be a mapping", 0)
  }
  let props : Array[(String, String)] = []
  let children : Array[MChild] = []
  for e in entries {
    let (key, v) = e
    if is_collection_key(key) {
      let items : Array[MNode] = []
      match v {
        YNode::YL(list) =>
          for it in list {
            items.push(model_from_ynode(it))
          }
        _ => raise ConvertError::CParse("collection must be a sequence", 0)
      }
      children.push(MChild::MList(key, items))
    } else if is_node_child_key(key) {
      children.push(MChild::MNode(key, model_from_ynode(v)))
    } else if is_xml_body_key(key) {
      children.push(MChild::MXml(key, xml_body_inner(v)))
    } else {
      match v {
        YNode::YS(s) => props.push((key, s))
        _ => raise ConvertError::CParse("scalar prop expected for '\{key}'", 0)
      }
    }
  }
  MNode::{ props, children, }
}

///|
fn model_from_ynode(v : YNode) -> MNode raise ConvertError {
  match v {
    YNode::YM(entries) => {
      let props : Array[(String, String)] = []
      let children : Array[MChild] = []
      for e in entries {
        let (key, val) = e
        if is_collection_key(key) {
          let items : Array[MNode] = []
          match val {
            YNode::YL(list) =>
              for it in list {
                items.push(model_from_ynode(it))
              }
            _ => raise ConvertError::CParse("collection must be a sequence", 0)
          }
          children.push(MChild::MList(key, items))
        } else if is_node_child_key(key) {
          children.push(MChild::MNode(key, model_from_ynode(val)))
        } else if is_xml_body_key(key) {
          children.push(MChild::MXml(key, xml_body_inner(val)))
        } else {
          match val {
            YNode::YS(s) => props.push((key, s))
            _ =>
              raise ConvertError::CParse("scalar prop expected for '\{key}'", 0)
          }
        }
      }
      MNode::{ props, children, }
    }
    _ => raise ConvertError::CParse("model node must be a mapping", 0)
  }
}

///|
fn xml_body_inner(v : YNode) -> String raise ConvertError {
  match v {
    YNode::YS(s) =>
      // `<_>raw</_>` wrapper strip; inner kept verbatim (CDATA markers
      // round-trip byte-exactly)
      if str_starts(s, "<_>") && str_ends(s, "</_>") {
        s[3:s.length() - 4].to_owned()
      } else {
        s
      }
    _ => raise ConvertError::CParse("xml-body value must be a scalar", 0)
  }
}

///|
/// MNode -> XML root OElem (yaml -> xml direction). Root attrs = injected
/// `x:schema` first (schemaPath, D-15 record-mappings placement), then the
/// model props in order; `mappings` collection -> child elements; empty
/// collections omitted; node children (schema) simple/complex elements;
/// xml-body children carry the raw inner form.
pub fn record_model_to_xml(
  root : MNode,
  schema_path : String,
) -> OElem raise ConvertError {
  let attrs : Array[OAttr] = [OAttr::{ name: "x:schema", value: schema_path, }]
  for p in root.props {
    attrs.push(OAttr::{ name: p.0, value: p.1, })
  }
  let children : Array[ONode] = []
  for c in root.children {
    match c {
      MChild::MList(key, items) =>
        if items.length() > 0 {
          if key == "mappings" {
            // root collection unwraps directly under the root element
            // (the `mappings` key is the xdef collection name, not an
            // element — frozen expected form)
            for item in items {
              children.push(ONode::OElem(model_to_elem(item, "mapping")))
            }
          } else {
            let tag = singular_tag(key)
            let wrapper_children : Array[ONode] = []
            for item in items {
              wrapper_children.push(ONode::OElem(model_to_elem(item, tag)))
            }
            children.push(
              ONode::OElem(OElem::{
                tag: key,
                attrs: [],
                children: wrapper_children,
              }),
            )
          }
        } else {
          // empty collection omitted on the XML side (frozen
          // EmptyItemMapping face)
          continue
        }
      MChild::MNode(key, child) =>
        children.push(ONode::OElem(model_to_elem(child, key)))
      MChild::MXml(key, raw) =>
        children.push(ONode::OElem(xml_body_elem(key, raw)))
    }
  }
  OElem::{ tag: "definitions", attrs, children, }
}

///|
fn singular_tag(key : String) -> String raise ConvertError {
  match key {
    "fields" => "field"
    "patternFields" => "patternField"
    "mappings" => "mapping"
    _ => raise ConvertError::CParse("unknown collection key '\{key}'", 0)
  }
}

///|
fn model_to_elem(node : MNode, tag : String) -> OElem raise ConvertError {
  let attrs : Array[OAttr] = []
  for p in node.props {
    if is_default_false(p.0, p.1) {
      continue
    }
    attrs.push(OAttr::{ name: p.0, value: p.1, })
  }
  let children : Array[ONode] = []
  for c in node.children {
    match c {
      MChild::MList(key, items) =>
        if items.length() > 0 {
          let tag_inner = singular_tag(key)
          let inner : Array[ONode] = []
          for item in items {
            inner.push(ONode::OElem(model_to_elem(item, tag_inner)))
          }
          children.push(
            ONode::OElem(OElem::{ tag: key, attrs: [], children: inner, }),
          )
        } else {
          continue
        }
      MChild::MNode(key, child) =>
        children.push(ONode::OElem(model_to_elem(child, key)))
      MChild::MXml(key, raw) =>
        children.push(ONode::OElem(xml_body_elem(key, raw)))
    }
  }
  OElem::{ tag, attrs, children, }
}

///|
/// XML-body child element: a CDATA-marked raw form keeps its CDATA node
/// kind; plain raw text escapes via the value escape set.
fn xml_body_elem(key : String, raw : String) -> OElem {
  let child = if str_starts(raw, "<![CDATA[") && str_ends(raw, "]]>") {
    ONode::OText(raw[9:raw.length() - 3].to_owned(), true)
  } else {
    ONode::OText(raw, false)
  }
  OElem::{ tag: key, attrs: [], children: [child], }
}
