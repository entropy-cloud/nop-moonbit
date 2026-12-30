/// WI9 convert face — record-mappings model projection (ordered props +
/// classified children) and the schema-default append tables.
///
/// D-14 (owner doc §8.2): the default append order and the
/// always/never-emitted property sets are per-family constant tables
/// reverse-pinned from the frozen expected bytes (Nop equivalent = xdef
/// driven bean assembly, `DslModelHelper.dslNodeToJson` [S]):
///   field        append: virtual, mandatory, optional, ignoreWhenEmpty,
///                        flattenFrom, flattenTo, disableFromPropPath,
///                        disableToPropPath (all default false)
///   patternField append: ignore, virtual, mandatory, optional,
///                        ignoreWhenEmpty, flattenFrom, flattenTo,
///                        disableFromPropPath, disableToPropPath
///   mapping      append: ignoreUnknownFields (false); `fields` is ALWAYS
///                        present (empty list keeps the `[\n ]` flow form),
///                        `patternFields` only when present.
/// Root: `x:schema` / `x:dump` attrs dropped (schemaPath re-injected on
/// save), `x:`-prefixed structural children skipped, collection key =
/// `mappings` [V frozen bytes].

///|
/// Classified child entry of a model node.
pub(all) enum MChild {
  /// Collection child (`fields` / `patternFields` / `mappings`).
  MList(String, Array[MNode])
  /// Node-valued child (`schema`).
  MNode(String, MNode)
  /// XML-body child (`when` / `computeExpr` / `newItemExpr`); carries the
  /// raw inner form (`<![CDATA[...]]>` markers preserved verbatim).
  MXml(String, String)
}

///|
/// Ordered model node: scalar props (ordered) + classified children
/// (ordered). The convert face never reorders source properties; defaults
/// are appended (D-14).
pub(all) struct MNode {
  props : Array[(String, String)]
  children : Array[MChild]
}

///|
let field_append : Array[String] = [
  "virtual", "mandatory", "optional", "ignoreWhenEmpty", "flattenFrom", "flattenTo",
  "disableFromPropPath", "disableToPropPath",
]

///|
let pattern_field_append : Array[String] = [
  "ignore", "virtual", "mandatory", "optional", "ignoreWhenEmpty", "flattenFrom",
  "flattenTo", "disableFromPropPath", "disableToPropPath",
]

///|
fn append_defaults(
  props : Array[(String, String)],
  defaults : Array[String],
) -> Array[(String, String)] {
  let out : Array[(String, String)] = []
  for p in props {
    out.push(p)
  }
  for d in defaults {
    let mut found = false
    for p in props {
      if p.0 == d {
        found = true
        break
      }
    }
    if !found {
      out.push((d, "false"))
    }
  }
  out
}

///|
/// attrText projection: missing attr = "" (record-mapping-gen.xlib [S]).
fn raw_prop(node : MNode, key : String) -> String {
  for p in node.props {
    if p.0 == key {
      return p.1
    }
  }
  ""
}

///|
fn is_xml_body_key(key : String) -> Bool {
  key == "when" || key == "computeExpr" || key == "newItemExpr"
}

///|
/// OElem (parsed model XML) -> MNode for the record-mappings family.
/// Root `x:schema` / `x:dump` dropped, `x:` children skipped, collection
/// key `mappings`; field/patternField defaults appended (D-13/D-14).
pub fn record_model_from_xml(root : OElem) -> MNode raise ConvertError {
  let props : Array[(String, String)] = []
  for a in root.attrs {
    if a.name == "x:schema" || a.name == "x:dump" {
      continue
    }
    props.push((a.name, a.value))
  }
  let children : Array[MChild] = []
  let mappings : Array[MNode] = []
  let forward_raw : Array[MNode] = []
  for c in root.children {
    match c {
      ONode::OElem(e) =>
        if str_starts(e.tag, "x:") {
          // x:post-extends EXECUTES (GenReverseMappings,
          // record-mapping-gen.xlib [S]) — see gen_reverse_mapping below;
          // other x: sections are load machinery and dropped.
          continue
        } else {
          let raw = record_mapping_from_xml(e, apply_defaults=false)
          forward_raw.push(raw)
          mappings.push(record_mapping_from_xml(e, apply_defaults=true))
        }
      ONode::OText(_, _) => continue
    }
  }
  // post-extends face: auto-generate the reverse mappings of every single-
  // direction `_to_` mapping whose reverse name is not explicitly defined
  // (frozen expected carries Type2_to_Type1 / Test_to_Item /
  // Test_to_ItemPass / RevGenTestTarget_to_RevGenTestSource at the end [V]).
  let names : Array[String] = []
  for m in mappings {
    match prop_of(m, "name") {
      Some(nm) => names.push(nm)
      None => ()
    }
  }
  for raw in forward_raw {
    match prop_of(raw, "name") {
      Some(nm) =>
        if str_contains(nm, "_to_") {
          match xlib_reverse_mapping_name(nm) {
            Some(rn) =>
              if !contains_str(names, rn) {
                mappings.push(gen_reverse_mapping(raw, rn))
              }
            None => ()
          }
        }
      None => ()
    }
  }
  children.push(MChild::MList("mappings", mappings))
  MNode::{ props, children, }
}

///|
/// Raw forward parse (no default append; reverse generation reads the
/// source attr surface only — attrText semantics [S]).
fn record_mapping_from_xml(
  e : OElem,
  apply_defaults~ : Bool,
) -> MNode raise ConvertError {
  let props : Array[(String, String)] = attrs_of(e)
  let children : Array[MChild] = []
  for c in e.children {
    match c {
      ONode::OElem(child) =>
        match child.tag {
          "fields" => {
            let items : Array[MNode] = []
            for f in child.children {
              match f {
                ONode::OElem(fe) =>
                  items.push(
                    record_field_from_xml(
                      fe,
                      tag=singular_tag(child.tag),
                      apply_defaults~,
                    ),
                  )
                ONode::OText(_, _) =>
                  raise ConvertError::CParse("text node inside <fields>", 0)
              }
            }
            children.push(MChild::MList("fields", items))
          }
          "patternFields" => {
            let items : Array[MNode] = []
            for f in child.children {
              match f {
                ONode::OElem(fe) =>
                  items.push(
                    record_field_from_xml(
                      fe,
                      tag=singular_tag(child.tag),
                      apply_defaults~,
                    ),
                  )
                ONode::OText(_, _) =>
                  raise ConvertError::CParse(
                    "text node inside <patternFields>", 0,
                  )
              }
            }
            children.push(MChild::MList("patternFields", items))
          }
          _ =>
            raise ConvertError::CParse(
              "unsupported mapping child <\{child.tag}>",
              0,
            )
        }
      ONode::OText(_, _) => continue
    }
  }
  let props = if apply_defaults {
    append_defaults(props, ["ignoreUnknownFields"])
  } else {
    props
  }
  MNode::{ props, children, }
}

///|
/// Raw field parse (no default append).
fn record_field_from_xml(
  e : OElem,
  tag~ : String,
  apply_defaults~ : Bool,
) -> MNode raise ConvertError {
  let props : Array[(String, String)] = attrs_of(e)
  let children : Array[MChild] = []
  for c in e.children {
    match c {
      ONode::OElem(child) =>
        if child.tag == "schema" {
          children.push(
            MChild::MNode("schema", MNode::{
              props: attrs_of(child),
              children: [],
            }),
          )
        } else if is_xml_body_key(child.tag) {
          children.push(MChild::MXml(child.tag, xml_body_raw(child)))
        } else {
          raise ConvertError::CParse(
            "unsupported field child <\{child.tag}>",
            0,
          )
        }
      ONode::OText(_, _) => continue
    }
  }
  let props = if apply_defaults {
    let defaults = if tag == "patternField" {
      pattern_field_append
    } else {
      field_append
    }
    append_defaults(props, defaults)
  } else {
    props
  }
  MNode::{ props, children, }
}

///|
fn attrs_of(e : OElem) -> Array[(String, String)] {
  let out : Array[(String, String)] = []
  for a in e.attrs {
    out.push((a.name, a.value))
  }
  out
}

///|
/// Inner raw form of an XML-body element (`<when><![CDATA[...]]></when>`
/// -> `<![CDATA[...]]>`); only text children are in the scoped subset.
fn xml_body_raw(e : OElem) -> String raise ConvertError {
  let sb = StringBuilder()
  for c in e.children {
    match c {
      ONode::OText(raw, is_cdata) =>
        if is_cdata {
          sb.write_string("<![CDATA[")
          sb.write_string(raw)
          sb.write_string("]]>")
        } else {
          sb.write_string(raw)
        }
      ONode::OElem(_) =>
        raise ConvertError::CParse("element child inside <\{e.tag}> body", 0)
    }
  }
  sb.to_string()
}

///|
fn prop_of(node : MNode, key : String) -> String? {
  for p in node.props {
    if p.0 == key {
      return Some(p.1)
    }
  }
  None
}

///|
fn contains_str(arr : Array[String], s : String) -> Bool {
  for x in arr {
    if x == s {
      return true
    }
  }
  false
}

///|
/// xlib inline JS `reverseMappingName` (record-mapping-gen.xlib:31-39
/// [S]): `split('_to_')` with `parts.length == 2` -> `parts[1] + '_to_' +
/// parts[0]`, else null (empty name is the JS falsy guard). JS split
/// counts empty sides, so degenerate inputs `_to_a` -> `a_to_`,
/// `a_to_` -> `_to_a`, `_to_` -> `_to_` DO generate (WI13 ruling 14
/// erratum: "both sides non-empty" was the WI12 report's imprecise
/// wording). This is a DIFFERENT oracle anchor from the same-named
/// `mapping/mapping_config.mbt` `reverse_mapping_name`, which mirrors
/// `StringHelper.reverseMappingName` package-prefix semantics.
fn xlib_reverse_mapping_name(name : String) -> String? {
  if name.length() == 0 {
    return None
  }
  let sep = "_to_"
  let mut idx = -1
  let mut i = 0
  while i + sep.length() <= name.length() {
    if name[i:i + sep.length()].to_owned() == sep {
      idx = i
      break
    }
    i += 1
  }
  if idx < 0 {
    return None
  }
  // parts.length == 2 ⇔ exactly one separator occurrence: a second one
  // after the first (e.g. a_to_b_to_c) must reject, byte-aligned with the
  // xlib split semantics.
  let mut j = idx + sep.length()
  while j + sep.length() <= name.length() {
    if name[j:j + sep.length()].to_owned() == sep {
      return None
    }
    j += 1
  }
  Some(
    name[idx + sep.length():name.length()].to_owned() +
    "_to_" +
    name[0:idx].to_owned(),
  )
}

///|
/// GenReverseMappings field face: construction order verbatim from
/// record-mapping-gen.xlib (`name=from` first, `from=name`, flattenFrom/
/// flattenTo swapped, mapping/itemMapping reversed, schema/newItemExpr
/// children copied, empty attrText values dropped by the model loader).
fn gen_reverse_field(f : MNode) -> MNode {
  let order : Array[(String, String)] = [
    ("name", raw_prop(f, "from")),
    ("type", raw_prop(f, "type")),
    ("mandatory", raw_prop(f, "mandatory")),
    ("from", raw_prop(f, "name")),
    ("displayName", raw_prop(f, "displayName")),
    (
      "mapping",
      match xlib_reverse_mapping_name(raw_prop(f, "mapping")) {
        Some(r) => r
        None => ""
      },
    ),
    ("optional", raw_prop(f, "optional")),
    ("md:format", raw_prop(f, "md:format")),
    (
      "itemMapping",
      match xlib_reverse_mapping_name(raw_prop(f, "itemMapping")) {
        Some(r) => r
        None => ""
      },
    ),
    ("defaultValue", raw_prop(f, "defaultValue")),
    ("varName", raw_prop(f, "varName")),
    ("virtual", raw_prop(f, "virtual")),
    ("keyProp", raw_prop(f, "keyProp")),
    ("ignoreWhenEmpty", raw_prop(f, "ignoreWhenEmpty")),
    ("disableFromPropPath", raw_prop(f, "disableFromPropPath")),
    ("disableToPropPath", raw_prop(f, "disableToPropPath")),
    ("flattenFrom", raw_prop(f, "flattenTo")),
    ("flattenTo", raw_prop(f, "flattenFrom")),
  ]
  let props : Array[(String, String)] = []
  for p in order {
    if p.1 != "" {
      props.push(p)
    }
  }
  let children : Array[MChild] = []
  for c in f.children {
    match c {
      MChild::MNode("schema", node) =>
        children.push(MChild::MNode("schema", node))
      MChild::MXml("newItemExpr", raw) =>
        children.push(MChild::MXml("newItemExpr", raw))
      _ => ()
    }
  }
  MNode::{ props, children, }
}

///|
/// D-14 default append for a generated field (always the plain `field`
/// family — GenReverseMappings emits no patternFields).
fn field_with_defaults(raw : MNode, tag : String) -> MNode {
  let defaults = if tag == "patternField" {
    pattern_field_append
  } else {
    field_append
  }
  MNode::{
    props: append_defaults(raw.props, defaults),
    children: raw.children,
  }
}

///|
fn gen_reverse_mapping(forward : MNode, reverse_name : String) -> MNode {
  let fields : Array[MNode] = []
  for c in forward.children {
    match c {
      MChild::MList("fields", items) =>
        for f in items {
          fields.push(field_with_defaults(gen_reverse_field(f), "field"))
        }
      _ => ()
    }
  }
  let props : Array[(String, String)] = [("name", reverse_name)]
  let props : Array[(String, String)] = append_defaults(props, [
    "ignoreUnknownFields",
  ])
  MNode::{ props, children: [MChild::MList("fields", fields)], }
}

///|
/// xdef default-value projection (D-14 complement, yaml -> xml direction):
/// the record-mapping.xdef declares these booleans `!boolean=false`
/// (record-mapping.xdef lines 11/33/71-74 [S]); the saver omits attributes
/// whose value equals the declared default — frozen expected form (only
/// non-default values survive the YAML -> XML emit) [V].
let default_false_props : Array[String] = [
  "ignoreUnknownFields", "ignore", "virtual", "mandatory", "optional", "ignoreWhenEmpty",
  "flattenFrom", "flattenTo", "disableFromPropPath", "disableToPropPath",
]

///|
fn is_default_false(key : String, value : String) -> Bool {
  if value != "false" {
    return false
  }
  for k in default_false_props {
    if k == key {
      return true
    }
  }
  false
}
