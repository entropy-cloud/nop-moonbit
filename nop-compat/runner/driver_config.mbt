/// nop-compat runner — config:bootstrap adapter driver (WI1 增量⑤).
///
/// 契约 owner: `nop-compat/suite/drivers/config/bootstrap.md`（suite manifest 已声明
/// `config:bootstrap`，registry_generated.mbt 四 case）。Driver 形态 = runner
/// `pub trait Driver`（adapter_spi.mbt:33-40：supports/execute），经
/// DriverRegistry::register 闭包槽注册（INV-WI1-R1 仅限已声明契约 / INV-WI1-R2
/// 一契约一 driver）。
///
/// 语义投影面（全部经 `entropy-cloud/nop-config` 纯契约导出承载，本包不重实现）：
/// - 优先级 env > sysprops > bootstrap.yaml（ConfigStarter.java:108-114，先命中者胜）；
/// - env 键映射走 `@source.env_to_config_var`（StringHelper.java:3695-3719）——
///   **单下划线形式映射 ≠ 目标键故永不命中**（bootstrap.md:10/:62 实测冻结，
///   本 driver 以「映射后精确匹配」如实承载该负例边界，不补齐缺口）；
/// - sysprops 键经 `@source.normalize_config_var`（SysPropertyConfigSourceLoader 实态）；
/// - 拒绝契约走 `@source.boot_rejections` / `@source.runtime_rejection`
///   （bootstrap.md:57-65：BootEager 非法 → config.boot 步输出 boot-fail 签名；
///   RuntimeLazy 惰性读取 → config.probe 步运行时拒绝信封）。
///
/// 外部 IO = 宿主：env / -D / bootstrap.yaml 键值面全部构造期注入（计划 Non-Goal）。
/// config.probe / config.boot 输出为纯确定性投影（无真实 server boot）——
/// 与 suite 快照（expected/*.json）逐字段对照。

///|
/// suite 快照钉定的生效值键（bootstrap.md §b 四例）：
/// schema-introspection 开关（boot-eager Boolean）。
const KEY_INTROSPECTION : String = "nop.graphql.schema-introspection.enabled"

///|
/// max-page-size（惰性 Integer——boot 成功、探针运行时拒绝）。
const KEY_MAX_PAGE_SIZE : String = "nop.graphql.max-page-size"

///|
/// graphql 探针拒约面错误码（suite expected 快照同源）。

///|
fn json_escape(s : String) -> String {
  let mut sb = "\""
  for ch in s {
    if ch == '"' {
      sb = sb + "\\\""
    } else if ch == '\\' {
      sb = sb + "\\\\"
    } else if ch == '\n' {
      sb = sb + "\\n"
    } else {
      sb = sb + ch.to_string()
    }
  }
  sb + "\""
}

///|
fn parse_json_or_empty(text : String) -> Json {
  let parsed : Json = @json.parse(text, preserve_number_repr=true) catch {
    _ => Json::null()
  }
  parsed
}

///|
/// config:bootstrap driver：注入 env / -D / bootstrap 键值面 + 类型化变量契约
/// （契约默认集 = bootstrap.md §b 四例钉定的两键：introspection Boolean eager、
/// max-page-size Integer lazy）。
pub struct ConfigBootstrapDriver {
  env : Map[String, String]
  sys_props : Map[String, String]
  bootstrap_props : Map[String, String]
  specs : Array[@source.TypedConfigVar]
}

///|
pub fn ConfigBootstrapDriver::new(
  env : Map[String, String],
  sys_props : Map[String, String],
  bootstrap_props : Map[String, String],
) -> ConfigBootstrapDriver {
  {
    env,
    sys_props,
    bootstrap_props,
    specs: [
      @source.TypedConfigVar::new(
        KEY_INTROSPECTION,
        "Boolean",
        @source.BootEager,
      ),
      @source.TypedConfigVar::new(
        KEY_MAX_PAGE_SIZE,
        "Integer",
        @source.RuntimeLazy,
      ),
    ],
  }
}

///|
/// 生效值解析（ConfigStarter.java:108-114 优先级投影）：env 键映射后精确匹配 →
/// sysprops 键归一后精确匹配 → bootstrap 直查；先命中者胜。
/// 单下划线 env 形式映射 ≠ 目标键 → 永不命中（bootstrap.md:10/:62 冻结边界）。
fn ConfigBootstrapDriver::resolve(
  self : ConfigBootstrapDriver,
  key : String,
) -> String? {
  for k, v in self.env {
    if @source.env_to_config_var(k) == key {
      return Some(v)
    }
  }
  for k, v in self.sys_props {
    if @source.normalize_config_var(k) == key {
      return Some(v)
    }
  }
  self.bootstrap_props.get(key)
}

///|
/// introspection 生效值非法（非 Boolean）→ boot-fail 状态（boot-eager 契约，
/// bootstrap.md:57-65 error-invalid-boolean-boot-fail）。
fn ConfigBootstrapDriver::introspection_disabled(
  self : ConfigBootstrapDriver,
) -> Bool {
  match self.resolve(KEY_INTROSPECTION) {
    Some(v) => v == "false"
    None => false
  }
}

///|
/// 拒绝信封（suite expected/response.json 快照同形：200 + data=null +
/// extensions.nop-error-code / nop-status=400）。
fn introspection_rejected_envelope() -> Json {
  parse_json_or_empty(
    "{\"status\":200,\"headers\":{\"content-type\":\"application/json;charset=UTF-8\"},\"body\":{\"data\":null,\"errors\":[{\"message\":\"没有开启GraphQL的introspection支持，不允许访问系统对象\"}],\"extensions\":{\"nop-error-code\":\"nop.err.graphql.introspection-not-enabled\",\"nop-status\":400}}}",
  )
}

///|
/// 放行投影（无 suite 快照钉定的确定性最小面：__schema 查询类型可内省）。
fn introspection_enabled_envelope() -> Json {
  parse_json_or_empty(
    "{\"status\":200,\"headers\":{\"content-type\":\"application/json;charset=UTF-8\"},\"body\":{\"data\":{\"queryType\":{\"name\":\"Query\"}}}}",
  )
}

///|
/// 运行时拒绝信封（bootstrap.md:57-65 error-invalid-integer-runtime 快照同形：
/// 500 + bizFatal=false + code/status=-1 + 类型转换失败消息）。
fn runtime_rejected_envelope(code : String, msg : String) -> Json {
  parse_json_or_empty(
    "{\"status\":500,\"headers\":{\"content-type\":\"application/json;charset=UTF-8\"},\"body\":{\"bizFatal\":false,\"code\":\{json_escape(code)},\"msg\":\{json_escape(msg)},\"status\":-1}}",
  )
}

///|
/// boot-fail 结构化结果（bootstrap.md §b config.boot 步契约：
/// {boot, ready, errorCodes[]}，errorCodes 首现顺序去重）。
fn boot_fail_envelope(codes : Array[String]) -> Json {
  let codes_json = join_json_strings(codes)
  parse_json_or_empty(
    "{\"boot\":\"boot-fail\",\"ready\":false,\"errorCodes\":[\{codes_json}]}",
  )
}

///|
fn boot_ok_envelope() -> Json {
  parse_json_or_empty("{\"boot\":\"boot-ok\",\"ready\":true,\"errorCodes\":[]}")
}

///|
fn join_json_strings(items : Array[String]) -> String {
  let parts : Array[String] = []
  for item in items {
    parts.push(json_escape(item))
  }
  join_strings(parts, ",")
}

///|
fn join_strings(items : Array[String], sep : String) -> String {
  let mut sb = ""
  let mut i = 0
  for item in items {
    if i > 0 {
      sb = sb + sep
    }
    sb = sb + item
    i += 1
  }
  sb
}

///|
impl Driver for ConfigBootstrapDriver with fn supports(
  _self : ConfigBootstrapDriver,
  surface : String,
  feature : String,
  action : String,
) -> Bool {
  surface == "config" &&
  feature == "bootstrap" &&
  (action == "config.probe" || action == "config.boot")
}

///|
impl Driver for ConfigBootstrapDriver with fn execute(
  self : ConfigBootstrapDriver,
  request : DriverRequest,
) -> Result[DriverOutput, String] {
  match request.action {
    "config.boot" => {
      // boot 装配期检查：仅 BootEager 契约（RuntimeLazy 惰性读取，boot 期不读）
      let rejections = @source.boot_rejections(self.specs, fn(key) {
        self.resolve(key)
      })
      let codes : Array[String] = []
      for rej in rejections {
        codes.push(rej.code())
      }
      let body = if codes.is_empty() {
        boot_ok_envelope()
      } else {
        boot_fail_envelope(codes)
      }
      Ok(DriverOutput::{ status: None, body, raw: None, })
    }
    "config.probe" => {
      // boot-eager 契约非法值 = 不可能到达探针（boot 已失败）→ 类型化拒绝
      let eager = @source.boot_rejections(self.specs, fn(key) {
        self.resolve(key)
      })
      if !eager.is_empty() {
        return Err(
          "config: boot-fail state — probe requires a booted server (bootstrap.md:57-65)",
        )
      }
      // 惰性读取契约：RuntimeLazy 变量探针运行时才解析检查（bootstrap.md:57-65）
      for spec in self.specs {
        if !(spec.phase() is @source.RuntimeLazy) {
          continue
        }
        match self.resolve(spec.key()) {
          Some(raw) =>
            match @source.runtime_rejection(spec, raw) {
              Some(rej) => {
                let body = runtime_rejected_envelope(rej.code(), rej.message())
                return Ok(DriverOutput::{ status: Some(500), body, raw: None, })
              }
              None => ()
            }
          None => ()
        }
      }
      // introspection 门（boot-eager 已通过类型检查，此处只判开/关）
      let body = if self.introspection_disabled() {
        introspection_rejected_envelope()
      } else {
        introspection_enabled_envelope()
      }
      Ok(DriverOutput::{ status: Some(200), body, raw: None, })
    }
    other =>
      Err(
        "config:bootstrap driver has no action '\{other}' (declared: config.probe, config.boot)",
      )
  }
}
