///|
/// 元模型测试：枚举覆盖 + 结构构造 + 派生面（schema_kind/is_only_ref/local_ref）。
fn decl(
  std_domain~ : String,
  mandatory~ : Bool = false,
  deprecated~ : Bool = false,
  internal~ : Bool = false,
  cp~ : Bool = false,
  domain? : String,
  options? : String,
  defaults~ : Array[String] = [],
  value? : @value.Value,
) -> @model.XDefTypeDecl {
  {
    deprecated,
    internal,
    mandatory,
    allow_cp_expr: cp,
    std_domain,
    domain,
    options,
    default_attr_names: defaults,
    default_value: value,
  }
}

///|
/// 以 pub(all) 字段面构造节点（struct 不可变，黑盒测试直接字面量）。
fn node_with(
  tag~ : String,
  body~ : @model.BodyType?,
  has_value~ : Bool,
  has_attr~ : Bool,
) -> @model.XDefNode {
  let n : @model.XDefNode = {
    tag_name: tag,
    attrs: if has_attr {
      Map::from_array([
        (
          "id",
          { name: "id", prop_name: None, typ: Some(decl(std_domain="string")), },
        ),
      ])
    } else {
      Map::from_array([])
    },
    children: Map::from_array([]),
    unknown_attr: None,
    unknown_tag: None,
    body_type: body,
    value_decl: if has_value {
      Some(decl(std_domain="string"))
    } else {
      None
    },
    ref_path: None,
    name: None,
    default_override: None,
    mandatory: false,
    deprecated: false,
    internal: false,
    support_extends: false,
    allow_multiple: false,
    unique_attr: None,
    key_attr: None,
    order_attr: None,
    props: [],
  }
  n
}

///|
test "BodyType 三值全保真（list/union/map，其余 None）" {
  assert_eq(@model.body_type_from_text("list"), Some(@model.BodyType::List))
  assert_eq(@model.body_type_from_text("union"), Some(@model.BodyType::Union))
  assert_eq(@model.body_type_from_text("map"), Some(@model.BodyType::Map))
  // 上游 XDefBodyType 无 element/value/none 值（绑定①：仅三值）
  assert_eq(@model.body_type_from_text("element"), None)
  assert_eq(@model.body_type_from_text("value"), None)
  assert_eq(@model.body_type_from_text("none"), None)
}

///|
test "SchemaKind 独立枚举五值可构造（绑定①独立于 BodyType）" {
  let kinds : Array[@model.SchemaKind] = [
    @model.SchemaKind::SchemaSimple,
    @model.SchemaKind::SchemaList,
    @model.SchemaKind::SchemaMap,
    @model.SchemaKind::SchemaObj,
    @model.SchemaKind::SchemaUnion,
  ]
  assert_eq(kinds.length(), 5)
}

///|
test "Override 全 8 值往返（绑定②不裁剪）" {
  let texts = [
    "remove", "replace", "prepend", "append", "merge", "merge-replace", "bounded-merge",
    "merge-super",
  ]
  assert_eq(texts.length(), 8)
  for t in texts {
    let ov = @model.override_from_text(t)
    assert_false(ov is None)
    assert_eq(ov.unwrap().to_text(), t)
  }
  assert_eq(@model.override_from_text("merge-only"), None)
}

///|
test "XDefTypeDecl::to_text 前缀语法往返（~&!# + domain + options + default）" {
  let d = decl(
    std_domain="string",
    mandatory=true,
    deprecated=true,
    internal=true,
    cp=true,
    domain="zh-CN",
    options="trim",
    defaults=["a", "b"],
    value=@value.VInt(3L),
  )
  assert_eq(d.to_text(), "~&!#string[zh-CN]:trim=@attr:a,b=3")
  let plain = decl(std_domain="int")
  assert_eq(plain.to_text(), "int")
  // 字符串默认值含空白才引号（上游 quoteIfNecessary）
  let quoted = decl(std_domain="string", value=@value.VStr("a b"))
  assert_eq(quoted.to_text(), "string=\"a b\"")
  let bare = decl(std_domain="string", value=@value.VStr("abc"))
  assert_eq(bare.to_text(), "string=abc")
  // isCompatibleWith：stdDomain+options 全等即可（domain/前缀/默认值不参与）
  assert_true(plain.is_compatible_with(decl(std_domain="int", mandatory=true)))
  assert_false(plain.is_compatible_with(quoted))
}

///|
test "XDefAttribute 派生面：unknown-attr 判定 + mandatory 派生自 type" {
  let a : @model.XDefAttribute = {
    name: "id",
    prop_name: None,
    typ: Some(decl(std_domain="string", mandatory=true)),
  }
  assert_false(a.is_unknown_attr())
  assert_true(a.is_mandatory())
  let star : @model.XDefAttribute = { name: "*", prop_name: None, typ: None, }
  assert_true(star.is_unknown_attr())
  assert_false(star.is_mandatory())
}

///|
test "XDefNode 派生面：schema_kind 分类（上游 isSimple 族投影）" {
  // value-only → Simple
  let v = node_with(tag="v", body=None, has_value=true, has_attr=false)
  assert_eq(v.schema_kind(), @model.SchemaKind::SchemaSimple)
  // body union → Union；list → List；map → Map
  let u = node_with(
    tag="u",
    body=Some(@model.BodyType::Union),
    has_value=true,
    has_attr=false,
  )
  assert_eq(u.schema_kind(), @model.SchemaKind::SchemaUnion)
  let l = node_with(
    tag="l",
    body=Some(@model.BodyType::List),
    has_value=false,
    has_attr=false,
  )
  assert_eq(l.schema_kind(), @model.SchemaKind::SchemaList)
  let m = node_with(
    tag="m",
    body=Some(@model.BodyType::Map),
    has_value=false,
    has_attr=false,
  )
  assert_eq(m.schema_kind(), @model.SchemaKind::SchemaMap)
  // 有属性声明 → Obj（即使有 body-type；上游 isObjSchema）
  let o = node_with(
    tag="o",
    body=Some(@model.BodyType::Map),
    has_value=false,
    has_attr=true,
  )
  assert_eq(o.schema_kind(), @model.SchemaKind::SchemaObj)
  assert_true(o.has_attr())
  assert_false(v.has_attr())
}

///|
test "allow_unknown 族 / is_unknown_tag / empty 缺省（上游 IXDefNode 派生）" {
  let n = @model.XDefNode::empty("n")
  assert_false(n.allow_unknown_tag())
  assert_false(n.allow_unknown_attr())
  assert_false(n.is_unknown_tag())
  assert_false(n.has_attr())
  assert_false(n.has_child())
  assert_false(n.is_only_ref())
  let star = @model.XDefNode::empty("*")
  assert_true(star.is_unknown_tag())
}

///|
test "local_ref：@ 本体 / # 段 / 外部路径 None / 裸名本体（上游 XDefHelper）" {
  assert_eq(@model.local_ref("@:x"), Some("@:x"))
  assert_eq(@model.local_ref("/a/b.xdef#Name"), Some("Name"))
  assert_eq(@model.local_ref("/a/b.xdef"), None)
  assert_eq(@model.local_ref("XDefNode"), Some("XDefNode"))
}

///|
test "XDefinition 字段面（绑定③）：get_define/is_ref_to + doc 级约束表可构造" {
  let def1 : @model.XDefNode = {
    tag_name: "d1",
    attrs: Map::from_array([]),
    children: Map::from_array([]),
    unknown_attr: None,
    unknown_tag: None,
    body_type: None,
    value_decl: None,
    ref_path: None,
    name: Some("XDefNode"),
    default_override: None,
    mandatory: false,
    deprecated: false,
    internal: false,
    support_extends: false,
    allow_multiple: false,
    unique_attr: None,
    key_attr: None,
    order_attr: None,
    props: [],
  }
  let xdef : @model.XDefinition = {
    xdsl_schema: Some("/nop/schema/xdef.xdef"),
    xdsl_transform: None,
    xdef_version: Some("1.0"),
    root_node: @model.XDefNode::empty("root"),
    xdef_defines: [def1],
    all_ref_schemas: ["/nop/schema/xdef.xdef"],
    check_ns: ["biz"],
    prop_ns: [],
    default_extends: None,
    check_uniques: [
      {
        id: "u1",
        select: "item",
        error_code: None,
        message: None,
        scope: @model.CheckScope::ScopeDocument,
        prop: Some("name"),
      },
    ],
    check_refs: [],
    check_mutexs: [],
    check_requires: [],
    def_types: [],
  }
  assert_eq(xdef.get_define("XDefNode").unwrap().name.unwrap(), "XDefNode")
  assert_false(xdef.get_define("missing") is Some(_))
  assert_true(xdef.is_ref_to("/nop/schema/xdef.xdef"))
  assert_false(xdef.is_ref_to("/other.xdef"))
  assert_eq(xdef.check_uniques.length(), 1)
  // 绑定③：无 targetXdslType/schemaKind 字段——schema_kind 仅 rootNode 派生面
  assert_eq(xdef.root_node.schema_kind(), @model.SchemaKind::SchemaObj)
}

///|
test "get_child 未命中回落 unknown_tag（上游 IXDefNode.getChild 语义）" {
  let unknown = @model.XDefNode::empty("*")
  let parent : @model.XDefNode = {
    tag_name: "p",
    attrs: Map::from_array([]),
    children: Map::from_array([("known", @model.XDefNode::empty("known"))]),
    unknown_attr: None,
    unknown_tag: Some(unknown),
    body_type: None,
    value_decl: None,
    ref_path: None,
    name: None,
    default_override: None,
    mandatory: false,
    deprecated: false,
    internal: false,
    support_extends: false,
    allow_multiple: false,
    unique_attr: None,
    key_attr: None,
    order_attr: None,
    props: [],
  }
  assert_eq(parent.get_child("known").unwrap().tag_name, "known")
  assert_true(parent.get_child("other") is Some(u) && u.tag_name == "*")
}
