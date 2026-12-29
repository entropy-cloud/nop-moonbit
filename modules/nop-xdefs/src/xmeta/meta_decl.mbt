/// graphql:* 元数据属性与字典引用的模型侧声明投影面（WI5 增量③——上游
/// 实名锚：obj-schema.xdef 声明面（`nop-kernel/nop-xdefs/src/main/resources/
/// _vfs/nop/schema/schema/obj-schema.xdef` L61–71 注释族 + L97–100 属性族：
/// `graphql:mapper`/`graphql:datePattern`/`graphql:type`/
/// `graphql:jsonComponentProp`/`graphql:dictName`/`graphql:dictValueProp` 等）
/// + 字典引用声明面 `schema/schema.xdef:30`（属性 `dict="string"`）——探针
/// HEAD /Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045 钉）。
/// 投影-only：parse-and-carry 声明面与实例属性携带，实体映射/GraphQL
/// schema 生成 = 后续 WI 零触碰。声明面前缀判别用字面 `graphql:`
/// （delta 包 `x:` 字面先例同族；README 登记）。

///|
/// graphql:* 属性前缀（obj-schema.xdef L97-100 属性族共用前缀字面）。
pub const GRAPHQL_ATTR_PREFIX : String = "graphql:"

///|
/// 字典引用属性名（schema.xdef:30 面 `dict="string"`）。
pub const DICT_ATTR : String = "dict"

///|
/// 声明面携带项（obj-schema.xdef prop 节点上的单个 graphql:* attr 声明：
/// 全名 + 类型声明 std-domain 文本）。
pub(all) struct GraphqlDeclAttr {
  name : String
  decl : String
}

///|
/// 声明面投影（parse-and-carry）：元模型定义树逐节点收集 `graphql:` 前缀
/// attr 声明（obj-schema.xdef 中仅 prop 节点声明该族；递归收集对树形不设
/// 假设）。声明顺序 = 节点 attr 表序。
pub fn graphql_decl_face(def : @model.XDefinition) -> Array[GraphqlDeclAttr] {
  let out : Array[GraphqlDeclAttr] = []
  collect_graphql_attrs(def.root_node, out)
  out
}

///|
fn collect_graphql_attrs(
  node : @model.XDefNode,
  out : Array[GraphqlDeclAttr],
) -> Unit {
  for name, attr in node.attrs {
    if name.has_prefix(GRAPHQL_ATTR_PREFIX) {
      let decl = match attr.typ {
        Some(t) => t.std_domain
        None => ""
      }
      out.push({ name, decl, })
    }
  }
  for _, child in node.children {
    collect_graphql_attrs(child, out)
  }
}

///|
/// 字典引用声明面投影（schema.xdef:30 面）：根 `<schema>` 节点上的 `dict`
/// attr 声明 → 类型声明 std-domain 文本；未声明 → None。
pub fn dict_decl_face(def : @model.XDefinition) -> String? {
  match def.root_node.get_attr(DICT_ATTR) {
    Some(attr) =>
      match attr.typ {
        Some(t) => Some(t.std_domain)
        None => Some("")
      }
    None => None
  }
}

///|
/// 实例 prop 的 graphql:* 元数据携带（上游 ObjPropMeta graphql 扩展属性族
/// 的模型侧声明携带面——投影-only，不进实体映射）。
pub(all) struct GraphqlPropMeta {
  /// graphql:mapper（GraphQL 映射器）
  mapper : String?
  /// graphql:datePattern（日期格式）
  date_pattern : String?
  /// graphql:type（显式 GraphQL 类型覆盖）
  gtype : String?
  /// graphql:jsonComponentProp（JSON 组件属性）
  json_component_prop : String?
  /// graphql:dictName（字典名称，与 dictValueProp 配对）
  dict_name : String?
  /// graphql:dictValueProp（字典值属性）
  dict_value_prop : String?
}

///|
/// 空携带（全 None）。
pub fn GraphqlPropMeta::empty() -> GraphqlPropMeta {
  {
    mapper: None,
    date_pattern: None,
    gtype: None,
    json_component_prop: None,
    dict_name: None,
    dict_value_prop: None,
  }
}

///|
/// 实例 prop 元素 → graphql:* 携带（attr 全名直取——实例/声明面同用
/// `graphql:` 字面前缀）。
pub fn carry_graphql_props(elem : @xml.XElem) -> GraphqlPropMeta {
  {
    mapper: elem.attrs.get("graphql:mapper"),
    date_pattern: elem.attrs.get("graphql:datePattern"),
    gtype: elem.attrs.get("graphql:type"),
    json_component_prop: elem.attrs.get("graphql:jsonComponentProp"),
    dict_name: elem.attrs.get("graphql:dictName"),
    dict_value_prop: elem.attrs.get("graphql:dictValueProp"),
  }
}

///|
/// 实例 prop 的字典引用携带（子 `<schema dict="...">` 引用——schema.xdef:30
/// 声明面的实例侧；首个命中直取）。未声明 → None。
pub fn carry_dict_ref(elem : @xml.XElem) -> String? {
  for child in elem.children {
    match child {
      @xml.Elem(ce) =>
        if ce.tag == "schema" {
          match ce.attrs.get(DICT_ATTR) {
            Some(dict) => return Some(dict)
            None => ()
          }
        }
      @xml.Text(_) => ()
    }
  }
  None
}
