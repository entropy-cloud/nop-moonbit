/// nop-kernel-example/smokes — 冒烟面（WI25 竖切片的 serialization / xdefs 两路）。
///
/// 组装叙事定位：smokes 不驱动任何生命周期——它只提供「文本进、值域出」的最小面，
/// 由 kernel 包在启动序列前消费（JSON 冒烟产出 AppConfig 的 config_vars）或独立
/// 断言（xdefs schema 校验冒烟）。全部引用既有 module 的钉值面，零新探针。
///
/// serialization 冒烟（nop-serialization/json）：JSON 文本 → @value.Value 值域 →
/// 逐字段抽取 → nop-config ConfigValue（喂给 AppConfig.config_vars）。
///
/// xdefs 冒烟（nop-xdefs parse+check）：最小业务 schema（parse_definition）→
/// compile（注入 RefSchemaRegistry stub——外部 schema 注册面）→ validate_instance
/// （注入 StdDomainRegistry（string/int/bool 三域）、RefIndex stub、condition_eval）。
/// 合法实例 0 违例、非法实例 1 违例，collect-all 面直证。

///|
/// serialization 冒烟：JSON 文本 → Value → 逐键 ConfigValue 映射。
/// 非 object 顶层 → JsonDecodeFailed（fail-loud）。
pub fn json_config_values(
  text : String,
) -> Map[String, @source.ConfigValue] raise @json.JsonCodecError {
  let parsed = @json.value_from_json_text(text~)
  let out : Map[String, @source.ConfigValue] = Map([])
  match parsed {
    @value.VMap(entries) =>
      for key, val in entries {
        out.set(key, @source.ConfigValue::of(val))
      }
    _ => raise @json.JsonCodecError::JsonDecodeFailed("top-level-not-object")
  }
  out
}

///|
/// xdefs 冒烟 schema：最小业务定义（id=必填 string、amount=int、flag=bool）。
fn order_xdef() -> @model.XDefinition raise @parse.XDefError {
  let root = @xml.xnode_from_text(
    text="<order xmlns:xd=\"/nop/schema/xdef.xdef\" id=\"!string\"" +
      " amount=\"int\" flag=\"bool\"/>",
  ) catch {
    _ => abort("smoke fixture xml invalid")
  }
  @parse.parse_definition(root, schema_url="/nop/schema/xdef.xdef")
}

///|
/// 注入 stub：外部 schema 注册面（本冒烟无外部引用——命中即显式 PRef）。
struct SmokeSchemaRegistry {}

///|
pub impl @check.RefSchemaRegistry for SmokeSchemaRegistry with fn load_schema(
  self,
  path~,
) -> @model.XDefinition raise @parse.XDefError {
  let _ = self
  raise @parse.XDefError::PRef("unknown schema <" + path + ">")
}

///|
/// 注入 stub：引用索引（check-ref 白名单面；本冒烟无 check-ref）。
struct SmokeRefIndex {}

///|
pub impl @check.RefIndex for SmokeRefIndex with fn lookup(
  self,
  target_select~,
  target_prop~,
  key~,
) -> Bool {
  let _ = self
  let _ = target_select
  let _ = target_prop
  let _ = key
  false
}

///|
/// check setup faces：std-domain 三域注册表（string/int/bool 最小子集）。
fn smoke_domains() -> @check.StdDomainRegistry {
  @check.StdDomainRegistry::new(handlers=[
    @check.StringDomain::new(),
    @check.IntDomain::new(),
    @check.BoolDomain::new(),
  ])
}

///|
/// xdefs 冒烟：schema parse + compile + 实例校验，返回（合法实例违例数,
/// 非法实例违例数, 首违例点分路径）。
pub fn xdef_smoke() -> (Int32, Int32, String) raise {
  let compiled = @check.compile(order_xdef(), registry=SmokeSchemaRegistry::{ })
  // 合法实例：0 违例
  let ok_collector = @validate.ValidationCollector::new()
  @check.validate_instance(
    @xml.xnode_from_text(text="<order id=\"a1\" amount=\"5\" flag=\"true\"/>"),
    compiled,
    collector=ok_collector,
    domains=smoke_domains(),
    refs=SmokeRefIndex::{ },
    condition_eval=fn(_) { true },
  )
  // 非法实例：amount 非 int → 1 违例
  let bad_collector = @validate.ValidationCollector::new()
  @check.validate_instance(
    @xml.xnode_from_text(
      text="<order id=\"a1\" amount=\"oops\" flag=\"true\"/>",
    ),
    compiled,
    collector=bad_collector,
    domains=smoke_domains(),
    refs=SmokeRefIndex::{ },
    condition_eval=fn(_) { true },
  )
  let first_path = if bad_collector.error_count() > 0 {
    bad_collector.all_errors()[0].path
  } else {
    ""
  }
  (ok_collector.error_count(), bad_collector.error_count(), first_path)
}
