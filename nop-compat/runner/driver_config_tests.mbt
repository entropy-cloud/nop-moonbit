/// nop-compat runner — config:bootstrap driver tests（WI1）。
///
/// driver 测试落在 runner（Driver trait / registry / 既有测试所在——计划钉定）；
/// `modules/nop-config/` 只保留纯契约导出，不 import nop-compat。
/// 内联字符串 fixture、零宿主读取，四后端可跑（runner 测试铁律）。
/// 证据链：真 case.json（suite 只读镜像原文）+ 真 input/expected 文件文本 +
/// driver 投影 → run_case 全 pass；外加单下划线负例边界与优先级/一契约一 driver 面。

///|
priv struct TestFsReader {
  files : Map[String, String]
}

///|
fn TestFsReader::new(files : Map[String, String]) -> TestFsReader {
  { files, }
}

///|
impl FsReader for TestFsReader with fn read_file(
  self : TestFsReader,
  path : String,
) -> Result[String, String] {
  match self.files.get(path) {
    Some(content) => Ok(content)
    None => Err("test fs has no file '\{path}'")
  }
}

///|
impl FsReader for TestFsReader with fn exists(
  self : TestFsReader,
  path : String,
) -> Result[Bool, String] {
  Ok(self.files.contains(path))
}

///|
fn empty_json() -> Json {
  let parsed : Json = @json.parse("{}", preserve_number_repr=true) catch {
    _ => Json::empty_object()
  }
  parsed
}

///|
/// suite manifest fixture：仅声明 config:bootstrap 契约（registry_generated.mbt
/// 已含 4 个 config case；此 fixture 取其一作 run_case 入口）。
fn config_suite_text() -> String {
  "{\"schema\":\"nop-compat-suite/1\",\"suiteVersion\":\"0.1.0\",\"caseSchema\":\"nop-compat-case/1\",\"surfaces\":[\"config\"],\"comparators\":[\"json-normalized\"],\"suiteDigest\":\"adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423\",\"drivers\":[{\"surface\":\"config\",\"feature\":\"bootstrap\",\"contract\":\"drivers/config/bootstrap.md\"}],\"cases\":[{\"id\":\"config:bootstrap#sysprop-introspection-disabled\",\"path\":\"cases/config/bootstrap/sysprop-introspection-disabled\"},{\"id\":\"config:bootstrap#env-introspection-disabled\",\"path\":\"cases/config/bootstrap/env-introspection-disabled\"},{\"id\":\"config:bootstrap#error-invalid-boolean-boot-fail\",\"path\":\"cases/config/bootstrap/error-invalid-boolean-boot-fail\"},{\"id\":\"config:bootstrap#error-invalid-integer-runtime\",\"path\":\"cases/config/bootstrap/error-invalid-integer-runtime\"}]}"
}

///|
/// 组装 suite 文件表（真 suite 镜像原文，路径 = case_dir_of 形态）。
fn config_suite_files() -> Map[String, String] {
  let files : Map[String, String] = Map([])
  files["cases/config/bootstrap/sysprop-introspection-disabled/request.json"] = "{\"method\":\"POST\",\"path\":\"/graphql\",\"headers\":{\"Content-Type\":\"application/json\"},\"body\":{\"query\":\"query{__schema{queryType{name}}}\"}}"
  files["cases/config/bootstrap/sysprop-introspection-disabled/expected/response.json"] = "{\"status\":200,\"headers\":{\"content-type\":\"application/json;charset=UTF-8\"},\"body\":{\"data\":null,\"errors\":[{\"message\":\"没有开启GraphQL的introspection支持，不允许访问系统对象\"}],\"extensions\":{\"nop-error-code\":\"nop.err.graphql.introspection-not-enabled\",\"nop-status\":400}}}"
  files["cases/config/bootstrap/env-introspection-disabled/request.json"] = files["cases/config/bootstrap/sysprop-introspection-disabled/request.json"]
  files["cases/config/bootstrap/env-introspection-disabled/expected/response.json"] = files["cases/config/bootstrap/sysprop-introspection-disabled/expected/response.json"]
  files["cases/config/bootstrap/error-invalid-boolean-boot-fail/boot.json"] = "{\"expect\":\"boot-fail\"}"
  files["cases/config/bootstrap/error-invalid-boolean-boot-fail/expected/boot-result.json"] = "{\"boot\":\"boot-fail\",\"ready\":false,\"errorCodes\":[\"nop.err.api.config.var-convert-to-type-fail\"]}"
  files["cases/config/bootstrap/error-invalid-integer-runtime/request.json"] = "{\"method\":\"POST\",\"path\":\"/r/NopAuthUser__findPage\",\"headers\":{\"Content-Type\":\"application/json\"},\"body\":{\"limit\":5}}"
  files["cases/config/bootstrap/error-invalid-integer-runtime/expected/response.json"] = "{\"status\":500,\"headers\":{\"content-type\":\"application/json;charset=UTF-8\"},\"body\":{\"bizFatal\":false,\"code\":\"nop.err.api.config.var-convert-to-type-fail\",\"msg\":\"配置项(nop.graphql.max-page-size)类型转换失败：值=abc,目标类型=Integer\",\"status\":-1}}"
  files["cases/config/bootstrap/sysprop-introspection-disabled/input"] = ""
  files["cases/config/bootstrap/env-introspection-disabled/input"] = ""
  files["cases/config/bootstrap/error-invalid-boolean-boot-fail/input"] = ""
  files["cases/config/bootstrap/error-invalid-integer-runtime/input"] = ""
  files
}

///|
/// 真 case.json 原文（suite 只读镜像，WI11 四例）。
fn case_json_sysprop() -> String {
  "{\"schema\":\"nop-compat-case/1\",\"id\":\"config:bootstrap#sysprop-introspection-disabled\",\"title\":\"system-property override disables introspection\",\"surface\":\"config\",\"feature\":\"bootstrap\",\"scenario\":\"sysprop-introspection-disabled\",\"steps\":[{\"id\":\"probe\",\"action\":\"config.probe\",\"input\":{\"root\":\"input\",\"entry\":\"request.json\",\"params\":{}},\"expected\":{\"file\":\"expected/response.json\",\"comparator\":\"json-normalized\"},\"assertions\":[{\"type\":\"http-status\",\"value\":200},{\"type\":\"json-pointer-equals\",\"pointer\":\"/body/extensions/nop-error-code\",\"value\":\"nop.err.graphql.introspection-not-enabled\"},{\"type\":\"json-pointer-equals\",\"pointer\":\"/body/extensions/nop-status\",\"value\":400}],\"codeChecks\":[]}],\"profile\":{\"login\":{},\"config\":{\"group\":\"sysprop-introspection-off\",\"sysProps\":{\"nop.graphql.schema-introspection.enabled\":\"false\"},\"bootOutcome\":\"ready\"}}}"
}

///|
fn case_json_env() -> String {
  "{\"schema\":\"nop-compat-case/1\",\"id\":\"config:bootstrap#env-introspection-disabled\",\"title\":\"env override disables introspection\",\"surface\":\"config\",\"feature\":\"bootstrap\",\"scenario\":\"env-introspection-disabled\",\"steps\":[{\"id\":\"probe\",\"action\":\"config.probe\",\"input\":{\"root\":\"input\",\"entry\":\"request.json\",\"params\":{}},\"expected\":{\"file\":\"expected/response.json\",\"comparator\":\"json-normalized\"},\"assertions\":[{\"type\":\"http-status\",\"value\":200},{\"type\":\"json-pointer-equals\",\"pointer\":\"/body/extensions/nop-error-code\",\"value\":\"nop.err.graphql.introspection-not-enabled\"},{\"type\":\"json-pointer-equals\",\"pointer\":\"/body/extensions/nop-status\",\"value\":400}],\"codeChecks\":[]}],\"profile\":{\"login\":{},\"config\":{\"group\":\"env-introspection-off\",\"env\":{\"NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED\":\"false\"},\"bootOutcome\":\"ready\"}}}"
}

///|
fn case_json_boot_fail() -> String {
  "{\"schema\":\"nop-compat-case/1\",\"id\":\"config:bootstrap#error-invalid-boolean-boot-fail\",\"title\":\"non-boolean introspection value fails the boot\",\"surface\":\"config\",\"feature\":\"bootstrap\",\"scenario\":\"error-invalid-boolean-boot-fail\",\"steps\":[{\"id\":\"boot\",\"action\":\"config.boot\",\"input\":{\"root\":\"input\",\"entry\":\"boot.json\",\"params\":{}},\"expected\":{\"file\":\"expected/boot-result.json\",\"comparator\":\"json-normalized\"},\"assertions\":[{\"type\":\"json-pointer-equals\",\"pointer\":\"/ready\",\"value\":false},{\"type\":\"json-pointer-equals\",\"pointer\":\"/errorCodes/0\",\"value\":\"nop.err.api.config.var-convert-to-type-fail\"},{\"type\":\"array-length\",\"pointer\":\"/errorCodes\",\"value\":1}],\"codeChecks\":[]}],\"profile\":{\"config\":{\"group\":\"invalid-boolean\",\"sysProps\":{\"nop.graphql.schema-introspection.enabled\":\"notabool\"},\"bootOutcome\":\"boot-fail\"}}}"
}

///|
fn case_json_runtime() -> String {
  "{\"schema\":\"nop-compat-case/1\",\"id\":\"config:bootstrap#error-invalid-integer-runtime\",\"title\":\"non-integer max-page-size rejects lazily at runtime\",\"surface\":\"config\",\"feature\":\"bootstrap\",\"scenario\":\"error-invalid-integer-runtime\",\"steps\":[{\"id\":\"probe\",\"action\":\"config.probe\",\"input\":{\"root\":\"input\",\"entry\":\"request.json\",\"params\":{}},\"expected\":{\"file\":\"expected/response.json\",\"comparator\":\"json-normalized\"},\"assertions\":[{\"type\":\"http-status\",\"value\":500},{\"type\":\"json-pointer-equals\",\"pointer\":\"/body/code\",\"value\":\"nop.err.api.config.var-convert-to-type-fail\"},{\"type\":\"json-pointer-equals\",\"pointer\":\"/body/status\",\"value\":-1}],\"codeChecks\":[]}],\"profile\":{\"login\":{},\"config\":{\"group\":\"invalid-integer\",\"sysProps\":{\"nop.graphql.max-page-size\":\"abc\"},\"bootOutcome\":\"ready\"}}}"
}

///|
/// 注册面：config:bootstrap 契约 + ConfigBootstrapDriver（INV-WI1-R1/R2 形态）。
fn registered_config_registry(
  driver : ConfigBootstrapDriver,
) -> Result[DriverRegistry, String] {
  let suite = match parse_suite(config_suite_text()) {
    Ok(s) => s
    Err(e) => return Err(e)
  }
  let registry = DriverRegistry::new()
  match registry.declare_contracts(suite) {
    Err(e) => return Err(e)
    _ => ()
  }
  match registry.register("config", "bootstrap", driver) {
    Ok(_) => Ok(registry)
    Err(e) => Err(e)
  }
}

///|
fn must_pass(case_text : String, registry : DriverRegistry) -> Unit raise {
  let parsed = parse_case(case_text)
  assert_eq(parsed is Err(_), false)
  let case = match parsed {
    Ok(c) => c
    Err(_) => panic()
  }
  let reader = TestFsReader::new(config_suite_files())
  let ran = run_case(case, registry, reader)
  assert_eq(ran is Err(_), false)
  let result = match ran {
    Ok(r) => r
    Err(_) => panic()
  }

  assert_eq(status_to_string(result.status), "pass")
  for step in result.steps {
    assert_eq(status_to_string(step.status), "pass")
  }
}

///|
test "config:bootstrap driver: sysprop 覆盖组全 pass（真 case.json + 快照对照）" {
  let env : Map[String, String] = Map([])
  let props : Map[String, String] = Map([])
  props["nop.graphql.schema-introspection.enabled"] = "false"
  let boot : Map[String, String] = Map([])
  boot["nop.graphql.schema-introspection.enabled"] = "true"
  let driver = ConfigBootstrapDriver::new(env, props, boot)
  let reg = registered_config_registry(driver)
  assert_eq(reg is Err(_), false)
  let registry = match reg {
    Ok(r) => r
    Err(_) => panic()
  }
  must_pass(case_json_sysprop(), registry)
}

///|
test "config:bootstrap driver: env 双下划线覆盖组全 pass（env 映射生效证明）" {
  let env : Map[String, String] = Map([])
  env["NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED"] = "false"
  let props : Map[String, String] = Map([])
  let boot : Map[String, String] = Map([])
  boot["nop.graphql.schema-introspection.enabled"] = "true"
  let driver = ConfigBootstrapDriver::new(env, props, boot)
  let reg = registered_config_registry(driver)
  assert_eq(reg is Err(_), false)
  let registry = match reg {
    Ok(r) => r
    Err(_) => panic()
  }
  must_pass(case_json_env(), registry)
}

///|
test "config:bootstrap driver: boot-fail 组全 pass（BootEager 拒绝签名）" {
  let env : Map[String, String] = Map([])
  let props : Map[String, String] = Map([])
  props["nop.graphql.schema-introspection.enabled"] = "notabool"
  let boot : Map[String, String] = Map([])
  let driver = ConfigBootstrapDriver::new(env, props, boot)
  let reg = registered_config_registry(driver)
  assert_eq(reg is Err(_), false)
  let registry = match reg {
    Ok(r) => r
    Err(_) => panic()
  }
  must_pass(case_json_boot_fail(), registry)
}

///|
test "config:bootstrap driver: 惰性 Integer 拒绝组全 pass（RuntimeLazy 运行时面）" {
  let env : Map[String, String] = Map([])
  let props : Map[String, String] = Map([])
  props["nop.graphql.max-page-size"] = "abc"
  let boot : Map[String, String] = Map([])
  boot["nop.graphql.schema-introspection.enabled"] = "true"
  let driver = ConfigBootstrapDriver::new(env, props, boot)
  let reg = registered_config_registry(driver)
  assert_eq(reg is Err(_), false)
  let registry = match reg {
    Ok(r) => r
    Err(_) => panic()
  }
  must_pass(case_json_runtime(), registry)
}

///|
test "config:bootstrap driver: 单下划线 env 形式永不生效（bootstrap.md:10/:62 冻结负例边界）" {
  let env : Map[String, String] = Map([])
  // 单下划线形式：映射 nop.graphql.schema.introspection.enabled ≠ 目标键 → 不命中
  env["NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED"] = "false"
  let props : Map[String, String] = Map([])
  let boot : Map[String, String] = Map([])
  boot["nop.graphql.schema-introspection.enabled"] = "true"
  let driver = ConfigBootstrapDriver::new(env, props, boot)
  match
    dispatch(driver, DriverRequest::{
      surface: "config",
      feature: "bootstrap",
      action: "config.probe",
      params: empty_json(),
      files: Map([]),
    }) {
    Ok(output) => {
      // 放行投影（introspection 保持启用）——与放行信封逐字段一致即覆盖未生效
      let equal = match
        json_normalized(output.body, introspection_enabled_envelope()) {
        Ok(b) => b
        Err(_) => false
      }
      assert_eq(equal, true)
    }
    Err(_) => panic()
  }
  // 映射面负例直接证明：映射结果 ≠ 目标键
  let mapped = @source.env_to_config_var(
    "NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED",
  )
  assert_eq(mapped == "nop.graphql.schema-introspection.enabled", false)
}

///|
test "config:bootstrap driver: 优先级 env > sysprops > bootstrap（ConfigStarter.java:108-114）" {
  // env 与 sysprops 同键冲突 → env 胜
  let env : Map[String, String] = Map([])
  env["NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED"] = "false"
  let props : Map[String, String] = Map([])
  props["nop.graphql.schema-introspection.enabled"] = "true"
  let boot : Map[String, String] = Map([])
  boot["nop.graphql.schema-introspection.enabled"] = "true"
  let driver = ConfigBootstrapDriver::new(env, props, boot)
  assert_eq(driver.introspection_disabled(), true)
  // env 缺席 → sysprops 胜（sysprops=false → disabled）
  let env2 : Map[String, String] = Map([])
  let props2 : Map[String, String] = Map([])
  props2["nop.graphql.schema-introspection.enabled"] = "false"
  let driver2 = ConfigBootstrapDriver::new(env2, props2, boot)
  assert_eq(driver2.introspection_disabled(), true)
  // sysprops 缺席 → bootstrap 兜底（此处 bootstrap=false → disabled）
  let props3 : Map[String, String] = Map([])
  let boot3 : Map[String, String] = Map([])
  boot3["nop.graphql.schema-introspection.enabled"] = "false"
  let driver3 = ConfigBootstrapDriver::new(Map([]), props3, boot3)
  assert_eq(driver3.introspection_disabled(), true)
}

///|
test "config:bootstrap driver: supports 词汇面 + 未知 action 类型化 Err（SPI 契约）" {
  let driver = ConfigBootstrapDriver::new(Map([]), Map([]), Map([]))
  assert_eq(
    Driver::supports(driver, "config", "bootstrap", "config.probe"),
    true,
  )
  assert_eq(
    Driver::supports(driver, "config", "bootstrap", "config.boot"),
    true,
  )
  assert_eq(Driver::supports(driver, "config", "bootstrap", "other"), false)
  assert_eq(Driver::supports(driver, "graphql", "Query", "config.probe"), false)
  match
    dispatch(driver, DriverRequest::{
      surface: "config",
      feature: "bootstrap",
      action: "config.nope",
      params: empty_json(),
      files: Map([]),
    }) {
    Ok(_) => assert_eq(false, true)
    Err(msg) =>
      assert_eq(msg.contains("no driver for action 'config.nope'"), true)
  }
}

///|
test "config:bootstrap driver: 一契约一 driver（INV-WI1-R2 双注册拒绝）" {
  let parsed_suite = parse_suite(config_suite_text())
  assert_eq(parsed_suite is Err(_), false)
  let suite = match parsed_suite {
    Ok(s) => s
    Err(_) => panic()
  }
  let registry = DriverRegistry::new()
  assert_eq(registry.declare_contracts(suite) is Err(_), false)
  assert_eq(
    registry.register(
      "config",
      "bootstrap",
      ConfigBootstrapDriver::new(Map([]), Map([]), Map([])),
    )
    is Err(_),
    false,
  )
  assert_eq(
    registry.register(
      "config",
      "bootstrap",
      ConfigBootstrapDriver::new(Map([]), Map([]), Map([])),
    )
    is Err(_),
    true,
  )
  // 未声明契约拒绝（INV-WI1-R1）
  assert_eq(
    registry.register(
      "graphql",
      "Query",
      ConfigBootstrapDriver::new(Map([]), Map([]), Map([])),
    )
    is Err(_),
    true,
  )
}
