/// xschema 实例侧校验投影（上游 io.nop.xlang.xmeta.validate.SchemaBasedValidator.java
/// ——探针 HEAD /Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045 钉）。
/// 锚面：isUnionSchema→validateUnion（:51-52）、union subtype 判别 prop 缺失 =
/// ERR_SCHEMA_UNION_SUB_TYPE_PROP_IS_EMPTY / 无子定义 =
/// ERR_SCHEMA_UNION_NO_SUB_SCHEMA_DEFINITION（:99-114）、getUnionSubSchema "*"
/// unknown-item 回落（:213-225）、validateCollection 基数（:141-146）、
/// isMandatory→ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY（:162-164）、字典约束
/// ERR_SCHEMA_PROP_VALUE_NOT_IN_DICT（:88）、类型转换经 std-domain handler
/// （ConverterStdDomainHandler.java:10-30，ITypeConverter/SysConverterRegistry 面
/// 注入化为本包既有 StdDomainRegistry）。错误码全集见上游 SchemaBasedValidator.java:35-40
/// import 面（i18n 文本渲染 = 宿主，本包只钉错误码形态）。

///|
/// 上游 XLangErrors ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY 错误码（:162-164 抛出点）。
pub const ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY : String = "nop.err.schema.mandatory-prop-is-empty"

///|
/// 上游 XLangErrors ERR_SCHEMA_UNION_SUB_TYPE_PROP_IS_EMPTY 错误码（:99-104）。
pub const ERR_SCHEMA_UNION_SUB_TYPE_PROP_IS_EMPTY : String = "nop.err.schema.union-sub-type-prop-is-empty"

///|
/// 上游 XLangErrors ERR_SCHEMA_UNION_NO_SUB_SCHEMA_DEFINITION 错误码（:105-110）。
pub const ERR_SCHEMA_UNION_NO_SUB_SCHEMA_DEFINITION : String = "nop.err.schema.union-no-sub-schema-definition"

///|
/// 上游 XLangErrors ERR_SCHEMA_PROP_VALUE_NOT_IN_DICT 错误码（:88 抛出点）。
pub const ERR_SCHEMA_PROP_VALUE_NOT_IN_DICT : String = "nop.err.schema.prop-value-not-in-dict"

///|
/// 上游 XLangErrors ERR_SCHEMA_PROP_VALUE_NOT_COLLECTION 错误码（list 基数面，
/// :67-72）；本包 XList/XMap 实例值模型上的对应拒绝。
pub const ERR_SCHEMA_PROP_VALUE_NOT_COLLECTION : String = "nop.err.schema.prop-value-not-collection"

///|
/// 上游 XLangErrors ERR_SCHEMA_PROP_VALUE_NOT_MAP 错误码（map 值面，:81-86）。
pub const ERR_SCHEMA_PROP_VALUE_NOT_MAP : String = "nop.err.schema.prop-value-not-map"

///|
/// 简单值类型转换失败（ConverterStdDomainHandler.java:10-30 std-domain 面的
/// 本地投影码；上游 SimpleSchemaValidator 类型错码 = 宿主 i18n 面，本码为
/// 声明投影，README 降级表登记）。
pub const ERR_SCHEMA_PROP_VALUE_TYPE_CONVERT_FAIL : String = "nop.err.schema.prop-value-type-convert-fail"

///|
/// xschema 声明投影（上游 ISchema/IUnionSchema/IObjSchema 族字段的 MoonBit
/// 形态；kind 复用 @model.SchemaKind 五值枚举——上游 isUnionSchema/isObjSchema/
/// isListSchema/getMapValueSchema 判别序投影为 match 序）。union/dict/sub-type
/// 仅经直接构造面赋值（xmeta union schema 与 xdef 节点树在上游即分离面，
/// xschema_from_definition 不虚构派生）。
pub(all) struct XSchema {
  kind : @model.SchemaKind
  /// obj 面：prop 声明序（上游 IObjSchema.getProps）
  props : Array[XSchemaProp]
  /// list 面：item schema（上游 ISchema.getItemSchema）
  item_schema : XSchema?
  /// map 面：value schema（上游 ISchema.getMapValueSchema）
  map_value_schema : XSchema?
  /// 字典名（上游 ISchema.getDict；字典本体 = 注入 DictIndex）
  dict : String?
  /// union 判别 prop（上游 IUnionSchema.getSubTypeProp）
  sub_type_prop : String?
  /// union 子定义集（上游 IUnionSchema.getOneOf）
  one_of : Array[XSchema]
  /// union 子定义 type-value 判别值（"*" = unknown-item 回落声明，:213-225）
  type_value : String?
  /// 简单值 std-domain（ConverterStdDomainHandler.java:10-30 面）
  std_domain : String?
  /// 自定义 validator 注入契约（上游 ISchema.getValidator XPL 表达式 =
  /// 宿主；MoonBit 形 = 注入 trait，返回 (code, message) 对数组）
  validator : &SchemaValidator?
  mandatory : Bool
}

///|
/// obj prop 声明（上游 IObjPropMeta 字段子集：name/mandatory/schema + 默认值
/// 补位面——缺失且声明默认值时以默认文本补位后参与校验）。
pub(all) struct XSchemaProp {
  name : String
  mandatory : Bool
  default_value : String?
  schema : XSchema?
}

///|
/// 字典约束注入契约（上游 DictProvider.getDict/DictBean.containsValue 面——
/// 字典装载本体 = 宿主；本包只钉 containsValue 判定形状）。
pub(open) trait DictIndex {
  fn contains_value(self : Self, dict_name~ : String, value~ : String) -> Bool
}

///|
/// 自定义 validator 注入契约（上游 runValidator ISchemaNode.getValidator 调用
/// 面——XPL 表达式 = 宿主；注入实现返回 (code, message) 违规对数组）。
pub(open) trait SchemaValidator {
  fn run(self : Self) -> Array[(String, String)]
}

///|
/// 实例值模型（上游 validate(ISchema, ..., Object value, ...) 的 Object 面
/// 投影：null/简单值/对象实体/集合/Map——BeanTool.getProperty 读取面落在
/// XNode 属性/子文本与 XMap 条目两形态）。
pub(all) enum XInstanceValue {
  XNull
  XText(String)
  XNode(@xml.XElem)
  XList(Array[XInstanceValue])
  XMap(Map[String, XInstanceValue])
}

///|
/// XSchema 缺省构造（kind 必给；union/dict/sub-type/validator 面经字段替换
/// 构造不可变 struct——各便捷构造入口按面赋值）。
pub fn XSchema::empty(
  kind~ : @model.SchemaKind = @model.SchemaKind::SchemaObj,
) -> XSchema {
  {
    kind,
    props: [],
    item_schema: None,
    map_value_schema: None,
    dict: None,
    sub_type_prop: None,
    one_of: [],
    type_value: None,
    std_domain: None,
    validator: None,
    mandatory: false,
  }
}

///|
/// 简单值 schema（上游 SimpleSchemaValidator 面的声明形）。
pub fn XSchema::simple(std_domain~ : String, dict~ : String? = None) -> XSchema {
  let s = XSchema::empty(kind=@model.SchemaKind::SchemaSimple)
  { ..s, std_domain: Some(std_domain), dict, }
}

///|
/// union schema（上游 IUnionSchema 面：subTypeProp + oneOf 子定义集）。
pub fn XSchema::union(
  sub_type_prop~ : String,
  one_of~ : Array[XSchema],
) -> XSchema {
  let s = XSchema::empty(kind=@model.SchemaKind::SchemaUnion)
  { ..s, sub_type_prop: Some(sub_type_prop), one_of, }
}

///|
/// collect-all 落点（本包既有 add_error 面的 collector 直达形——xschema 面
/// 不经 doc 级 check 表，无 Ctx 承载）。
fn add_xerror(
  collector~ : @validate.ValidationCollector,
  path~ : String,
  code~ : String,
  message~ : String,
) -> Unit raise @validate.ValidateError {
  collector.add_error({ code, message, path, })
}

///|
/// getUnionSubSchema 投影（上游 :213-225 逐字面语义）：oneOf 空 → None（无子
/// 定义）；精确 type-value 命中优先返回；否则 "*" type-value 子定义 =
/// unknown-item 回落（上游 unknownSchema 面仍以 `"*".equals` 判别、命中也先
/// 记 unknown，末尾返回——精确命中在环内即时返回优先）。
pub fn get_union_sub_schema(schema : XSchema, type_value : String) -> XSchema? {
  if schema.one_of.length() == 0 {
    return None
  }
  let mut unknown : XSchema? = None
  for sub in schema.one_of {
    if sub.type_value is Some(tv) {
      if tv == "*" {
        unknown = Some(sub)
      }
      if tv == type_value {
        return Some(sub)
      }
    }
  }
  unknown
}

///|
/// 实例简单值文本投影（XText 直取；XNode 取文本内容聚合——上游 BeanTool
/// getProperty 对标量承载面）；集合值非简单 → None。
fn instance_text(value : XInstanceValue) -> String? {
  match value {
    XText(t) => Some(t)
    XNode(elem) => Some(elem_text(elem))
    _ => None
  }
}

///|
/// 上游 StringHelper.isEmptyObject 面：null 或空文本即空。
fn instance_empty(value : XInstanceValue) -> Bool {
  match value {
    XNull => true
    XText(t) => t == ""
    _ => false
  }
}

///|
/// obj 实例 prop 读取投影（上游 BeanTool.getProperty 面）：XNode → 同名属性
/// 优先、同名子元素文本回落；XMap → 同名条目；其余形态 → XNull。缺失且声明
/// 默认值时以默认文本补位（默认值参与 mandatory 判定——声明默认的必填 prop
/// 不因缺失报空）。
fn get_instance_prop(
  value : XInstanceValue,
  prop : XSchemaProp,
) -> XInstanceValue {
  let raw : XInstanceValue = match value {
    XNode(elem) =>
      match elem.attrs.get(prop.name) {
        Some(text) => XText(text)
        None => {
          let mut text : String? = None
          for child in elem.children {
            match child {
              @xml.Elem(ce) =>
                if ce.tag == prop.name && text is None {
                  text = Some(elem_text(ce))
                }
              @xml.Text(_) => ()
            }
          }
          match text {
            Some(t) => XText(t)
            None => XNull
          }
        }
      }
    XMap(entries) =>
      match entries.get(prop.name) {
        Some(v) => v
        None => XNull
      }
    _ => XNull
  }
  if instance_empty(raw) {
    if prop.default_value is Some(d) {
      return XText(d)
    }
  }
  raw
}

///|
/// xschema 实例校验入口（上游 SchemaBasedValidator.validate 判别序投影）：
/// union → obj → list → map-value → simple（std-domain 类型转换 + 字典约束）。
/// 全部违规经 collect-all ValidationCollector 落点分路径错误。
pub fn validate_xschema(
  schema : XSchema,
  value : XInstanceValue,
  prop_name~ : String,
  path~ : String,
  domains~ : StdDomainRegistry,
  dicts~ : &DictIndex,
  collector~ : @validate.ValidationCollector,
) -> Unit raise @validate.ValidateError {
  match schema.kind {
    @model.SchemaKind::SchemaUnion =>
      validate_union_schema(
        schema,
        value,
        prop_name~,
        path~,
        domains~,
        dicts~,
        collector~,
      )
    @model.SchemaKind::SchemaObj =>
      validate_obj_schema(schema, value, path~, domains~, dicts~, collector~)
    @model.SchemaKind::SchemaList =>
      // 上游 :67-72：非集合值 → ERR_SCHEMA_PROP_VALUE_NOT_COLLECTION；集合值
      // 逐项 validateCollection（:141-146）
      match value {
        XList(items) => {
          for item in items {
            match schema.item_schema {
              Some(item_schema) =>
                validate_xschema(
                  item_schema,
                  item,
                  prop_name~,
                  path~,
                  domains~,
                  dicts~,
                  collector~,
                )
              None => ()
            }
          }
          run_schema_validator(schema, path~, collector~)
        }
        _ =>
          add_xerror(
            collector~,
            path~,
            code=ERR_SCHEMA_PROP_VALUE_NOT_COLLECTION,
            message="prop <" + prop_name + "> value is not a collection",
          )
      }
    @model.SchemaKind::SchemaMap =>
      // 上游 :81-86：非 Map 值 → ERR_SCHEMA_PROP_VALUE_NOT_MAP；条目逐项
      match value {
        XMap(entries) => {
          for key, entry in entries {
            match schema.map_value_schema {
              Some(item_schema) =>
                validate_xschema(
                  item_schema,
                  entry,
                  prop_name=key,
                  path=path + "." + key,
                  domains~,
                  dicts~,
                  collector~,
                )
              None => ()
            }
          }
          run_schema_validator(schema, path~, collector~)
        }
        _ =>
          add_xerror(
            collector~,
            path~,
            code=ERR_SCHEMA_PROP_VALUE_NOT_MAP,
            message="prop <" + prop_name + "> value is not a map",
          )
      }
    @model.SchemaKind::SchemaSimple =>
      validate_simple_schema(
        schema,
        value,
        prop_name~,
        path~,
        domains~,
        dicts~,
        collector~,
      )
  }
}

///|
/// validateUnion（上游 :51-52 + :99-114）：判别 prop 值缺失/空 →
/// ERR_SCHEMA_UNION_SUB_TYPE_PROP_IS_EMPTY；getUnionSubSchema 未命中 →
/// ERR_SCHEMA_UNION_NO_SUB_SCHEMA_DEFINITION；命中 → 递归子定义校验。
fn validate_union_schema(
  schema : XSchema,
  value : XInstanceValue,
  prop_name~ : String,
  path~ : String,
  domains~ : StdDomainRegistry,
  dicts~ : &DictIndex,
  collector~ : @validate.ValidationCollector,
) -> Unit raise @validate.ValidateError {
  let sub_type_prop = schema.sub_type_prop.unwrap_or("")
  let type_value = get_instance_prop(value, {
    name: sub_type_prop,
    mandatory: false,
    default_value: None,
    schema: None,
  })
  if instance_empty(type_value) {
    add_xerror(
      collector~,
      path~,
      code=ERR_SCHEMA_UNION_SUB_TYPE_PROP_IS_EMPTY,
      message="union sub-type prop <" + sub_type_prop + "> is empty",
    )
    return
  }
  let tv = match instance_text(type_value) {
    Some(t) => t
    None => ""
  }
  match get_union_sub_schema(schema, tv) {
    None =>
      add_xerror(
        collector~,
        path~,
        code=ERR_SCHEMA_UNION_NO_SUB_SCHEMA_DEFINITION,
        message="no sub schema definition for <" +
          tv +
          "> (prop " +
          sub_type_prop +
          ")",
      )
    Some(sub) =>
      validate_xschema(
        sub,
        value,
        prop_name~,
        path~,
        domains~,
        dicts~,
        collector~,
      )
  }
}

///|
/// validateObject（上游 :152-180）：prop 声明序走查——mandatory 空 →
/// ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY（:162-164）；null 值跳过（上游 value ==
/// null continue）；有 prop schema → 递归；末尾 runValidator（:182-189 注入
/// 契约化）。
fn validate_obj_schema(
  schema : XSchema,
  value : XInstanceValue,
  path~ : String,
  domains~ : StdDomainRegistry,
  dicts~ : &DictIndex,
  collector~ : @validate.ValidationCollector,
) -> Unit raise @validate.ValidateError {
  for prop in schema.props {
    let prop_value = get_instance_prop(value, prop)
    if prop.mandatory && instance_empty(prop_value) {
      add_xerror(
        collector~,
        path=path + "." + prop.name,
        code=ERR_SCHEMA_MANDATORY_PROP_IS_EMPTY,
        message="mandatory prop <" + prop.name + "> is empty",
      )
    }
    if instance_empty(prop_value) {
      // 上游 value == null → continue（默认补位后仍空的 mandatory 已报，
      // 非 mandatory 空值不递归）
      continue
    }
    match prop.schema {
      Some(prop_schema) =>
        validate_xschema(
          prop_schema,
          prop_value,
          prop_name=prop.name,
          path=path + "." + prop.name,
          domains~,
          dicts~,
          collector~,
        )
      None => ()
    }
  }
  run_schema_validator(schema, path~, collector~)
}

///|
/// 简单值面（上游 SimpleSchemaValidator + :88 字典约束投影）：std-domain
/// handler 命中 → 类型转换判定（ConverterStdDomainHandler.java:10-30 面；
/// 未注册 handler → 上游 getStdDataType 缺省 ANY 放行）；字典名命中 →
/// containsValue 判定（未命中 → ERR_SCHEMA_PROP_VALUE_NOT_IN_DICT）。
fn validate_simple_schema(
  schema : XSchema,
  value : XInstanceValue,
  prop_name~ : String,
  path~ : String,
  domains~ : StdDomainRegistry,
  dicts~ : &DictIndex,
  collector~ : @validate.ValidationCollector,
) -> Unit raise @validate.ValidateError {
  if schema.std_domain is Some(domain) {
    match instance_text(value) {
      Some(text) =>
        match domains.get_handler(domain) {
          Some(handler) =>
            if !StdDomainHandler::check(handler, value=text, options="") {
              add_xerror(
                collector~,
                path~,
                code=ERR_SCHEMA_PROP_VALUE_TYPE_CONVERT_FAIL,
                message="value <" +
                  text +
                  "> fails std-domain <" +
                  domain +
                  "> of prop <" +
                  prop_name +
                  ">",
              )
            }
          None => ()
        }
      None => ()
    }
  }
  if schema.dict is Some(dict_name) {
    match instance_text(value) {
      Some(text) =>
        if !DictIndex::contains_value(dicts, dict_name~, value=text) {
          add_xerror(
            collector~,
            path~,
            code=ERR_SCHEMA_PROP_VALUE_NOT_IN_DICT,
            message="value <" +
              text +
              "> not in dict <" +
              dict_name +
              "> of prop <" +
              prop_name +
              ">",
          )
        }
      None => ()
    }
  }
}

///|
/// runValidator（上游 :182-189）：注入 validator 违规对逐条经 collector 落盘。
fn run_schema_validator(
  schema : XSchema,
  path~ : String,
  collector~ : @validate.ValidationCollector,
) -> Unit raise @validate.ValidateError {
  match schema.validator {
    Some(v) =>
      for pair in SchemaValidator::run(v) {
        let (code, message) = pair
        add_xerror(collector~, path~, code~, message~)
      }
    None => ()
  }
}

///|
/// XDefinition → XSchema 投影（x:schema 元模型解析结果进入 xschema 校验面的
/// 桥接面）：schema_kind 派生定 kind；attr 声明 → prop（mandatory/type-domain/
/// 默认值文本面）；子声明 → prop 递归（list body-type → item schema、map →
/// map-value schema、简单叶子 → simple）。union/dict/sub-type 不虚构派生
/// （上游 xmeta union schema 与 xdef 节点树分离面——README 降级表登记）。
pub fn xschema_from_definition(def : @model.XDefinition) -> XSchema {
  xschema_from_node(def.root_node)
}

///|
/// xschema kind 映射（xmeta ISchema 面）：body_type 显式声明优先（list/map/
/// union body = xschema 集合/联合语义——与 schema_kind 的 isSimple 分类面
/// 不同：带属性声明的 list 节点在 xschema 侧仍是 list schema），无 body_type
/// → schema_kind 派生回落。
fn xschema_kind_of(node : @model.XDefNode) -> @model.SchemaKind {
  match node.body_type {
    Some(@model.BodyType::List) => @model.SchemaKind::SchemaList
    Some(@model.BodyType::Map) => @model.SchemaKind::SchemaMap
    Some(@model.BodyType::Union) => @model.SchemaKind::SchemaUnion
    None => node.schema_kind()
  }
}

///|
fn xschema_from_node(node : @model.XDefNode) -> XSchema {
  let kind = xschema_kind_of(node)
  let mut schema = XSchema::empty(kind~)
  schema = { ..schema, mandatory: node.mandatory, }
  match kind {
    @model.SchemaKind::SchemaSimple =>
      if node.value_decl is Some(decl) {
        schema = { ..schema, std_domain: Some(decl.std_domain), }
      }
    @model.SchemaKind::SchemaList =>
      // list：唯一子声明为 item schema（无子声明则 item 不设限）
      for _, child in node.children {
        schema = { ..schema, item_schema: Some(xschema_from_node(child)), }
        break
      }
    @model.SchemaKind::SchemaMap =>
      for _, child in node.children {
        schema = { ..schema, map_value_schema: Some(xschema_from_node(child)), }
        break
      }
    _ => {
      let props : Array[XSchemaProp] = []
      for name, attr in node.attrs {
        let mut default_value : String? = None
        if attr.typ is Some(decl) {
          if decl.default_value is Some(@value.VStr(s)) {
            default_value = Some(s)
          }
        }
        // 有类型声明的叶子 attr → 嵌入 simple schema（std-domain 类型转换/
        // 字典面经实例校验可达）
        let mut leaf_schema : XSchema? = None
        if attr.typ is Some(decl) {
          if decl.std_domain != "def-type" {
            leaf_schema = Some(XSchema::simple(std_domain=decl.std_domain))
          }
        }
        props.push({
          name,
          mandatory: attr.is_mandatory(),
          default_value,
          schema: leaf_schema,
        })
      }
      for tag, child in node.children {
        let child_schema = xschema_from_node(child)
        props.push({
          name: tag,
          mandatory: child.mandatory,
          default_value: None,
          schema: Some(child_schema),
        })
      }
      schema = { ..schema, props, }
    }
  }
  schema
}
