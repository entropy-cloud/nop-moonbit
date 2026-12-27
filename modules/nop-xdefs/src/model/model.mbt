/// xdef 元模型 structs（上游探针：io.nop.xlang.xdef 包族——探针时点 worktree
/// nop-entropy-master HEAD = /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045 钉）。
/// 绑定①：BodyType 仅上游 XDefBodyType 实态三值 list/union/map；SchemaKind
/// （simple/list/map/obj/union）为独立枚举（上游 SchemaKind.java），两者不合并。
/// 绑定②：Override 全 8 值不裁剪（上游 XDefOverride.java）。
/// 绑定③：XDefinition 字段 = 上游实态（xdslSchema/xdslTransform/refSchemas/
/// xdefVersion/rootNode/xdefDefines/checkNs/propNs/defaultExtends + doc 级约束表），
/// 无 targetXdslType/schemaKind 字段（schema_kind 为 IXDefNode.isSimple 族派生面）。

///|
/// INV-X1 BodyType 三值不裁剪：上游 XDefBodyType.java 实态仅 list/union/map
/// （节点可无 body-type，以 Option 缺省承载——上游 getXdefBodyType() 可空实态）。
#derive(Eq, @debug.Debug)
pub(all) enum BodyType {
  List
  Union
  Map
}

///|
/// 上游 XDefBodyType.fromText（textMap 精确匹配，无大小写折算）。
pub fn body_type_from_text(text : String) -> BodyType? {
  match text {
    "list" => Some(BodyType::List)
    "union" => Some(BodyType::Union)
    "map" => Some(BodyType::Map)
    _ => None
  }
}

///|
/// INV-X2 SchemaKind 独立枚举（上游 SchemaKind.java 五值，全保真）。
#derive(Eq, @debug.Debug)
pub(all) enum SchemaKind {
  SchemaSimple
  SchemaList
  SchemaMap
  SchemaObj
  SchemaUnion
}

///|
/// INV-X3 Override 全 8 值（上游 XDefOverride.java REMOVE/REPLACE/PREPEND/
/// APPEND/MERGE/MERGE_REPLACE/BOUNDED_MERGE/MERGE_SUPER，text 形态随迁）。
#derive(Eq, @debug.Debug)
pub(all) enum XDefOverride {
  OverrideRemove
  OverrideReplace
  OverridePrepend
  OverrideAppend
  OverrideMerge
  OverrideMergeReplace
  OverrideBoundedMerge
  OverrideMergeSuper
}

///|
/// 上游 XDefOverride.fromText（getText 精确匹配）。
pub fn override_from_text(text : String) -> XDefOverride? {
  match text {
    "remove" => Some(XDefOverride::OverrideRemove)
    "replace" => Some(XDefOverride::OverrideReplace)
    "prepend" => Some(XDefOverride::OverridePrepend)
    "append" => Some(XDefOverride::OverrideAppend)
    "merge" => Some(XDefOverride::OverrideMerge)
    "merge-replace" => Some(XDefOverride::OverrideMergeReplace)
    "bounded-merge" => Some(XDefOverride::OverrideBoundedMerge)
    "merge-super" => Some(XDefOverride::OverrideMergeSuper)
    _ => None
  }
}

///|
/// Override text 面（上游 XDefOverride.getText/toString）。
pub fn XDefOverride::to_text(self : XDefOverride) -> String {
  match self {
    XDefOverride::OverrideRemove => "remove"
    XDefOverride::OverrideReplace => "replace"
    XDefOverride::OverridePrepend => "prepend"
    XDefOverride::OverrideAppend => "append"
    XDefOverride::OverrideMerge => "merge"
    XDefOverride::OverrideMergeReplace => "merge-replace"
    XDefOverride::OverrideBoundedMerge => "bounded-merge"
    XDefOverride::OverrideMergeSuper => "merge-super"
  }
}

///|
/// 属性类型声明（上游 XDefTypeDecl.java 全字段）：前缀布尔四值 + stdDomain +
/// [domain] + :options + =default + @attr: 默认属性名族。default_value 承载上游
/// Object defaultValue（简单 JSON 值面，nop-core Value 承载）。
pub(all) struct XDefTypeDecl {
  deprecated : Bool
  internal : Bool
  mandatory : Bool
  allow_cp_expr : Bool
  std_domain : String
  domain : String?
  options : String?
  default_attr_names : Array[String]
  default_value : @value.Value?
}

///|
/// 上游 XDefTypeDecl.toString 镜像：前缀序 ~&!#（deprecated/internal/mandatory/
/// cp_expr）+ stdDomain[domain]:options= default；默认值字符串上游 quoteIfNecessary
/// 投影为按需引号（含空白才引），非字符串值 JSON 形态。
pub fn XDefTypeDecl::to_text(self : XDefTypeDecl) -> String {
  let mut sb = ""
  if self.deprecated {
    sb = sb + "~"
  }
  if self.internal {
    sb = sb + "&"
  }
  if self.mandatory {
    sb = sb + "!"
  }
  if self.allow_cp_expr {
    sb = sb + "#"
  }
  sb = sb + self.std_domain
  if self.domain is Some(d) {
    sb = sb + "[" + d + "]"
  }
  if self.options is Some(o) {
    sb = sb + ":" + o
  }
  if self.default_attr_names.length() > 0 {
    sb = sb + "=@attr:" + join_strings(self.default_attr_names)
  }
  if self.default_value is Some(v) {
    sb = sb + "=" + quote_default(v)
  }
  sb
}

///|
/// 上游 JsonTool.stringify + quoteIfNecessary 投影：字符串含空白才加引号，
/// 其余按 JSON 形态（bool/number 字面，null → "null"）。
fn quote_default(v : @value.Value) -> String {
  match v {
    @value.VStr(s) =>
      if s == "" || contains_blank(s) {
        "\"" + s + "\""
      } else {
        s
      }
    @value.VBool(b) => if b { "true" } else { "false" }
    @value.VNull => "null"
    @value.VInt(i) => i.to_string()
    @value.VDec(d) => @value.dec_to_string(d)
    // 复合默认值（VList/VMap）上游经 JSON stringify；本移植类型声明解析面
    // 仅产生简单值（null/bool/数字/字符串），复合面不可达 → 空串降级
    _ => ""
  }
}

///|
fn contains_blank(s : String) -> Bool {
  for ch in s {
    if ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r' {
      return true
    }
  }
  false
}

///|
/// 上游 XDefTypeDecl.isCompatibleWith：stdDomain 与 options 全等即可兼容
/// （domain/前缀/默认值不参与）。
pub fn XDefTypeDecl::is_compatible_with(
  self : XDefTypeDecl,
  other : XDefTypeDecl,
) -> Bool {
  self.std_domain == other.std_domain && self.options == other.options
}

///|
/// 属性声明（上游 IXDefAttribute：name/propName/type；name="*" 即 unknown-attr
/// 声明本体，is_mandatory 派生自 type.mandatory——上游 IXDefAttribute.isMandatory）。
pub(all) struct XDefAttribute {
  name : String
  prop_name : String?
  typ : XDefTypeDecl?
}

///|
pub fn XDefAttribute::is_unknown_attr(self : XDefAttribute) -> Bool {
  self.name == "*"
}

///|
pub fn XDefAttribute::is_mandatory(self : XDefAttribute) -> Bool {
  match self.typ {
    Some(t) => t.mandatory
    None => false
  }
}

///|
/// 自定义 prop 声明（上游 IXDefProp：仅 name 面，其余宿主反射面）。
pub(all) struct XDefProp {
  name : String
}

///|
/// 文档级约束作用域（上游 XDefCheckScope.java 三值全保真）。
#derive(Eq, @debug.Debug)
pub(all) enum CheckScope {
  ScopeDocument
  ScopeSiblings
  ScopeGlobal
}

///|
/// check-unique 文档级唯一性规则（上游 _XDefCheckUnique 字段族：基面 id/select/
/// errorCode/message + scope + prop）。
pub(all) struct XDefCheckUnique {
  id : String
  select : String
  error_code : String?
  message : String?
  scope : CheckScope
  prop : String?
}

///|
/// check-ref 引用完整性规则（上游 _XDefCheckRef：+targetSelect/targetProp/
/// keyProp/disallowSelf；实例校验经注入 RefIndex 解析——XDefRefResolver 注入面）。
pub(all) struct XDefCheckRef {
  id : String
  select : String
  error_code : String?
  message : String?
  scope : CheckScope
  prop : String?
  target_select : String?
  target_prop : String?
  key_prop : String?
  disallow_self : Bool
}

///|
/// check-mutex 互斥规则（上游 _XDefCheckMutex：props csv + atLeastOne）。
pub(all) struct XDefCheckMutex {
  id : String
  select : String
  error_code : String?
  message : String?
  props : Array[String]
  at_least_one : Bool
}

///|
/// check-require 条件必填/禁止规则（上游 _XDefCheckRequire：condition 表达式
/// 本体 = 注入求值器契约，requiredProps/forbiddenProps csv）。
pub(all) struct XDefCheckRequire {
  id : String
  select : String
  error_code : String?
  message : String?
  condition : String?
  required_props : Array[String]
  forbidden_props : Array[String]
}

///|
/// 自定义 def-type 类型约束（上游 _XDefTypeModel：name/ref + min/max + minItems/
/// maxItems + minLength/maxLength + pattern/dict + props 族）。
pub(all) struct XDefTypeModel {
  name : String
  ref_path : String?
  min : Double?
  max : Double?
  min_items : Int32?
  max_items : Int32?
  min_length : Int32?
  max_length : Int32?
  pattern : String?
  dict : String?
  required_props : Array[String]
  forbidden_props : Array[String]
}

///|
/// 节点定义（上游 IXDefNode/_XDefNode 面；布尔三态 Boolean 投影为 Bool 缺省
/// false——上游 Boolean.TRUE.equals 实效语义）。children 保插入序（上游
/// LinkedHashMap）。
pub(all) struct XDefNode {
  tag_name : String
  attrs : Map[String, XDefAttribute]
  children : Map[String, XDefNode]
  unknown_attr : XDefTypeDecl?
  unknown_tag : XDefNode?
  body_type : BodyType?
  value_decl : XDefTypeDecl?
  ref_path : String?
  name : String?
  default_override : XDefOverride?
  mandatory : Bool
  deprecated : Bool
  internal : Bool
  support_extends : Bool
  allow_multiple : Bool
  unique_attr : String?
  key_attr : String?
  order_attr : String?
  props : Array[XDefProp]
}

///|
/// INV-X4 节点缺省构造面：tag_name 必给，其余上游可空实态缺省。
pub fn XDefNode::empty(tag_name : String) -> XDefNode {
  {
    tag_name,
    attrs: Map([]),
    children: Map([]),
    unknown_attr: None,
    unknown_tag: None,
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
}

///|
/// 上游 IXDefNode.isUnknownTag（tagName == "*"）。
pub fn XDefNode::is_unknown_tag(self : XDefNode) -> Bool {
  self.tag_name == "*"
}

///|
/// 上游 IXDefNode.isAllowUnknownTag / isAllowUnknownAttr（声明本体存在即可）。
pub fn XDefNode::allow_unknown_tag(self : XDefNode) -> Bool {
  self.unknown_tag is Some(_)
}

///|
pub fn XDefNode::allow_unknown_attr(self : XDefNode) -> Bool {
  self.unknown_attr is Some(_)
}

///|
/// 上游 IXDefNode.hasAttr / hasChild（unknown 声明计入）。
pub fn XDefNode::has_attr(self : XDefNode) -> Bool {
  self.attrs.length() > 0 || self.unknown_attr is Some(_)
}

///|
pub fn XDefNode::has_child(self : XDefNode) -> Bool {
  self.children.length() > 0 || self.unknown_tag is Some(_)
}

///|
/// 上游 IXDefNode.getAttribute（缺失 None，由调用面回落 unknown-attr）。
pub fn XDefNode::get_attr(
  self : XDefNode,
  attr_name : String,
) -> XDefAttribute? {
  self.attrs.get(attr_name)
}

///|
/// 上游 IXDefNode.getChild：未命中回落 unknown-tag 声明（仍可 None）。
pub fn XDefNode::get_child(self : XDefNode, child_name : String) -> XDefNode? {
  match self.children.get(child_name) {
    Some(c) => Some(c)
    None => self.unknown_tag
  }
}

///|
/// 上游 IXDefNode.isOnlyRef：有 ref 且无属性/子节点/value 声明。
pub fn XDefNode::is_only_ref(self : XDefNode) -> Bool {
  self.ref_path is Some(_) &&
  !self.has_attr() &&
  !self.has_child() &&
  self.value_decl is None
}

///|
/// 上游 IXDefNode.isSimple：无属性声明且（有 body-type 或 value 声明）且无
/// bean-prop 面（bean-* 面本移植未落，恒不满足阻断项）。isObjSchema 即其非。
pub fn XDefNode::is_simple(self : XDefNode) -> Bool {
  !self.has_attr() && (self.body_type is Some(_) || self.value_decl is Some(_))
}

///|
/// SchemaKind 派生（上游 isSimpleValue/isSimpleUnion/isSimpleList/isSimpleMap
/// 分类投影到 SchemaKind 枚举；其余 → Obj）。
pub fn XDefNode::schema_kind(self : XDefNode) -> SchemaKind {
  if self.is_simple() {
    match self.body_type {
      Some(BodyType::Union) => SchemaKind::SchemaUnion
      Some(BodyType::List) => SchemaKind::SchemaList
      Some(BodyType::Map) => SchemaKind::SchemaMap
      None => SchemaKind::SchemaSimple
    }
  } else {
    SchemaKind::SchemaObj
  }
}

///|
/// xdef 元模型定义（上游 IXDefinition 实态字段面，绑定③）：无 targetXdslType/
/// schemaKind 字段；schema_kind 经 rootNode 派生面暴露（IXDefNode.isSimple 族）。
pub(all) struct XDefinition {
  xdsl_schema : String?
  xdsl_transform : String?
  xdef_version : String?
  root_node : XDefNode
  xdef_defines : Array[XDefNode]
  all_ref_schemas : Array[String]
  check_ns : Array[String]
  prop_ns : Array[String]
  default_extends : String?
  check_uniques : Array[XDefCheckUnique]
  check_refs : Array[XDefCheckRef]
  check_mutexs : Array[XDefCheckMutex]
  check_requires : Array[XDefCheckRequire]
  def_types : Array[XDefTypeModel]
}

///|
/// 上游 IXDefinition.getXdefDefine（按 xdef:name 线性查找——defines 保文档序）。
pub fn XDefinition::get_define(self : XDefinition, name : String) -> XDefNode? {
  for d in self.xdef_defines {
    if d.name is Some(n) && n == name {
      return Some(d)
    }
  }
  None
}

///|
/// 上游 IXDefinition.isRefTo（allRefSchemas 包含判定）。
pub fn XDefinition::is_ref_to(self : XDefinition, schema_path : String) -> Bool {
  for p in self.all_ref_schemas {
    if p == schema_path {
      return true
    }
  }
  false
}

///|
/// 上游 XDefHelper.getLocalRef：@ 前缀即本体引用；'#' 分隔取段；含 '.' 为外部
/// 路径非本地；否则本体。
pub fn local_ref(ref_path : String) -> String? {
  if ref_path.has_prefix("@") {
    return Some(ref_path)
  }
  let pos = find_char(ref_path, '#')
  if pos > 0 {
    return Some(substring_from(ref_path, pos + 1))
  }
  if find_char(ref_path, '.') >= 0 {
    return None
  }
  Some(ref_path)
}

///|
fn find_char(s : String, target : Char) -> Int32 {
  for i, ch in s {
    if ch == target {
      return i
    }
  }
  -1
}

///|
fn substring_from(s : String, start : Int32) -> String {
  let mut sb = ""
  for i, ch in s {
    if i >= start {
      sb = sb + ch.to_string()
    }
  }
  sb
}

///|
/// 字符串 join（上游 StringHelper.join 面；本工具链 String 无 concat 方法）。
fn join_strings(items : Array[String]) -> String {
  let mut sb = ""
  for i, s in items {
    if i > 0 {
      sb = sb + ","
    }
    sb = sb + s
  }
  sb
}
