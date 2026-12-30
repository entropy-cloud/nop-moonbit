/// nop-compat runner core — adapter execution-loop tests (WI1).
///
/// Inline string fixtures only; zero runtime filesystem reads; runs on all
/// four backends (wasm / wasm-gc / js / native). Framework-only coverage:
/// registration/lookup/execution over the 14 declared driver contracts,
/// pinned v1.0.0 mirror digest, case keying, and the frozen degradation
/// table (unsupported-backend / host-unavailable / fail / error).

///|
/// Join fixture lines (no trailing newline).
fn jq(lines : Array[String]) -> String {
  let mut s = ""
  for l in lines {
    s = s + l
  }
  s
}

///|
/// Parse JSON text preserving number lexemes (test helper; panics on a
/// malformed fixture, which is a test-authoring bug by construction).
fn tj(text : String) -> Json {
  let parsed : Json = @json.parse(text, preserve_number_repr=true) catch {
    _ => panic()
  }
  parsed
}

///|
/// Pinned v1.0.0 mirror suite manifest fixture: 9 surfaces (canonical
/// order), the full 14-contract driver list, one registered-shape case.
fn pinned_suite_json() -> String {
  jq([
    "{\"schema\": \"nop-compat-suite/1\",", "\"suiteVersion\": \"1.1.0\",", "\"caseSchema\": \"nop-compat-case/1\",",
    "\"surfaces\": [\"http\", \"graphql\", \"rpc\", \"dsl\", \"config\", \"storage\", \"format\", \"protocol\", \"cli\"],",
    "\"comparators\": [\"json-normalized\", \"text-exact\", \"bytes-exact\", \"numeric-close\"],",
    "\"drivers\": [", "{\"surface\": \"dsl\", \"feature\": \"xdef\", \"contract\": \"drivers/dsl/xdef.md\"},",
    "{\"surface\": \"dsl\", \"feature\": \"xdsl\", \"contract\": \"drivers/dsl/xdsl.md\"},",
    "{\"surface\": \"dsl\", \"feature\": \"xmeta\", \"contract\": \"drivers/dsl/xmeta.md\"},",
    "{\"surface\": \"dsl\", \"feature\": \"xlang\", \"contract\": \"drivers/dsl/xlang.md\"},",
    "{\"surface\": \"dsl\", \"feature\": \"xpl\", \"contract\": \"drivers/dsl/xpl.md\"},",
    "{\"surface\": \"dsl\", \"feature\": \"orm\", \"contract\": \"drivers/dsl/orm.md\"},",
    "{\"surface\": \"dsl\", \"feature\": \"api-model\", \"contract\": \"drivers/dsl/api-model.md\"},",
    "{\"surface\": \"config\", \"feature\": \"bootstrap\", \"contract\": \"drivers/config/bootstrap.md\"},",
    "{\"surface\": \"graphql\", \"feature\": \"Query\", \"contract\": \"drivers/graphql/Query.md\"},",
    "{\"surface\": \"http\", \"feature\": \"REST\", \"contract\": \"drivers/http/REST.md\"},",
    "{\"surface\": \"rpc\", \"feature\": \"jsonrpc\", \"contract\": \"drivers/rpc/jsonrpc.md\"},",
    "{\"surface\": \"cli\", \"feature\": \"convert\", \"contract\": \"drivers/cli/convert.md\"},",
    "{\"surface\": \"cli\", \"feature\": \"db-migration\", \"contract\": \"drivers/cli/db-migration.md\"},",
    "{\"surface\": \"storage\", \"feature\": \"entity-storage\", \"contract\": \"drivers/storage/entity-storage.md\"}",
    "],", "\"cases\": [", "{\"id\": \"dsl:xdef#adapter-exec\", \"path\": \"cases/dsl/xdef/adapter-exec\"}",
    "],", "\"suiteDigest\": \"65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1\"",
    "}",
  ])
}

///|
/// A case with two steps: pass-through exec + assertion-checked exec.
fn adapter_case_json() -> String {
  jq([
    "{\"schema\": \"nop-compat-case/1\",", "\"id\": \"dsl:xdef#adapter-exec\",",
    "\"title\": \"adapter execution loop fixture\",", "\"surface\": \"dsl\",", "\"feature\": \"xdef\",",
    "\"scenario\": \"adapter-exec\",", "\"steps\": [", "{\"id\": \"run-step\", \"action\": \"xdef.parse\",",
    "\"input\": {\"root\": \"inputs/root.xdef\", \"params\": {\"mode\": \"check\"}},",
    "\"expected\": {\"file\": \"expected/response.json\", \"comparator\": \"json-normalized\"}},",
    "{\"id\": \"check-step\", \"action\": \"xdef.meta\",", "\"expected\": {\"file\": \"expected/meta.json\", \"comparator\": \"json-normalized\"},",
    "\"assertions\": [{\"type\": \"exists\", \"pointer\": \"/entity\"}]}", "]}",
  ])
}

///|
let ok_output_json : String = "{\"result\": \"parsed\", \"entity\": \"Book\"}"

///|
let other_output_json : String = "{\"result\": \"different\"}"

///|
/// Stub driver over the frozen SPI: records executed actions, returns a
/// canned body, or refuses with a typed Err (unsupported action shape).
priv struct ExecStubDriver {
  log : Array[String]
  supported : Bool
  mut body : Json
  mut fail_on : String?
}

///|
impl Driver for ExecStubDriver with fn supports(
  self,
  _surface : String,
  _feature : String,
  _action : String,
) -> Bool {
  self.supported
}

///|
impl Driver for ExecStubDriver with fn execute(self, request : DriverRequest) -> Result[
  DriverOutput,
  String,
] {
  self.log.push(request.action)
  match self.fail_on {
    Some(a) =>
      if a == request.action {
        return Err(
          "no driver for action '\{request.action}' on \{request.surface}/\{request.feature}",
        )
      }
    None => ()
  }
  Ok(DriverOutput::{ status: Some(200), body: self.body, raw: None, })
}

///|
/// In-memory FsReader fixture (file-mode shape, zero runtime FS).
priv struct ExecMapReader {
  files : Map[String, String]
}

///|
impl FsReader for ExecMapReader with fn read_file(self, path : String) -> Result[
  String,
  String,
] {
  match self.files.get(path) {
    Some(content) => Ok(content)
    None => Err("fixture has no file '\{path}'")
  }
}

///|
impl FsReader for ExecMapReader with fn exists(self, path : String) -> Result[
  Bool,
  String,
] {
  Ok(self.files.contains(path))
}

///|
fn exec_stub_driver() -> ExecStubDriver {
  ExecStubDriver::{
    log: [],
    supported: true,
    body: tj(ok_output_json),
    fail_on: None,
  }
}

///|
/// Registry with the contracts declared from the pinned fixture.
fn pinned_registry() -> DriverRegistry {
  let registry = DriverRegistry::new()
  let suite = match parse_suite(pinned_suite_json()) {
    Ok(s) => s
    Err(_) => panic()
  }
  match registry.declare_contracts(suite) {
    Ok(_) => ()
    Err(_) => panic()
  }
  registry
}

///|
fn adapter_case() -> CaseManifest {
  match parse_case(adapter_case_json()) {
    Ok(c) => c
    Err(_) => panic()
  }
}

///|
/// Case-directory fixture reader seeded with the happy-path expected files.
fn happy_reader() -> ExecMapReader {
  let reader = ExecMapReader::{ files: Map([]), }
  reader.files["cases/dsl/xdef/adapter-exec/inputs/root.xdef"] = "<XDef/>"
  reader.files["cases/dsl/xdef/adapter-exec/expected/response.json"] = ok_output_json
  reader.files["cases/dsl/xdef/adapter-exec/expected/meta.json"] = ok_output_json
  reader
}

///|
test "registry: pinned fixture declares the 14 driver contracts" {
  let registry = pinned_registry()
  assert_eq(registry.declared_contracts(), 14)
  assert_eq(registry.registered_count(), 0)
  assert_eq(registry.is_fully_registered(), false)
}

///|
test "registry: register/lookup/duplicate/undeclared" {
  let registry = pinned_registry()
  assert_eq(registry.register("dsl", "xdef", exec_stub_driver()) is Ok(_), true)
  assert_eq(registry.registered_count(), 1)
  // double registration rejected — one driver per contract
  assert_eq(
    registry.register("dsl", "xdef", exec_stub_driver()) is Err(_),
    true,
  )
  // undeclared contract rejected — drivers may not invent surfaces
  assert_eq(
    registry.register("http", "Nope", exec_stub_driver()) is Err(_),
    true,
  )
  // lookup by <surface>:<feature>
  assert_eq(registry.lookup("dsl", "xdef") is Some(_), true)
  assert_eq(registry.lookup("dsl", "xdsl") is None, true)
  assert_eq(registry.missing_contracts().length(), 13)
}

///|
test "registry: full registration over the pinned fixture contracts" {
  let registry = pinned_registry()
  let suite = match parse_suite(pinned_suite_json()) {
    Ok(s) => s
    Err(_) => panic()
  }
  for d in suite.drivers {
    match registry.register(d.surface, d.feature, exec_stub_driver()) {
      Ok(_) => ()
      Err(_) => panic()
    }
  }
  assert_eq(registry.is_fully_registered(), true)
  assert_eq(registry.missing_contracts().length(), 0)
}

///|
test "pin: digest and version mirror the v1.1.0 read-only image" {
  assert_eq(
    suite_digest_pinned(),
    "65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1",
  )
  assert_eq(suite_version_pinned(), "1.1.0")
  let suite = match parse_suite(pinned_suite_json()) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_eq(check_suite_pin(suite) is Ok(_), true)
  assert_eq(suite.surfaces.length(), 9)
}

///|
test "pin: digest drift is refused" {
  let drifted = pinned_suite_json().replace(
    old="65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1",
    new="adca8d57f8c30ee1417b6c7135e473a8eb1e940ff867e3dab7c926bcc4387423",
  )
  let suite = match parse_suite(drifted) {
    Ok(s) => s
    Err(_) => panic()
  }
  assert_eq(check_suite_pin(suite) is Err(_), true)
}

///|
test "exec: happy path two-step case aggregates pass" {
  let registry = pinned_registry()
  assert_eq(registry.register("dsl", "xdef", exec_stub_driver()) is Ok(_), true)
  let result = match run_case(adapter_case(), registry, happy_reader()) {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(result.id, "dsl:xdef#adapter-exec")
  assert_eq(result.status, Pass)
  assert_eq(result.reason, None)
  assert_eq(result.steps.length(), 2)
  for s in result.steps {
    assert_eq(s.status, Pass)
  }
}

///|
test "exec: driver action dispatch order follows step order" {
  let registry = pinned_registry()
  let driver = exec_stub_driver()
  assert_eq(registry.register("dsl", "xdef", driver) is Ok(_), true)
  match run_case(adapter_case(), registry, happy_reader()) {
    Ok(_) => ()
    Err(_) => panic()
  }
  assert_eq(driver.log, ["xdef.parse", "xdef.meta"])
}

///|
test "exec: mismatching driver output is fail (no reason)" {
  let registry = pinned_registry()
  let driver = exec_stub_driver()
  driver.body = tj(other_output_json)
  assert_eq(registry.register("dsl", "xdef", driver) is Ok(_), true)
  let result = match run_case(adapter_case(), registry, happy_reader()) {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(result.status, Fail)
  assert_eq(result.reason, None)
  assert_eq(result.steps[0].status, Fail)
}

///|
test "exec: unsupported action is not-run(unsupported-backend)" {
  let registry = pinned_registry()
  let driver = exec_stub_driver()
  driver.fail_on = Some("xdef.meta")
  assert_eq(registry.register("dsl", "xdef", driver) is Ok(_), true)
  let result = match run_case(adapter_case(), registry, happy_reader()) {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(result.status, NotRun)
  assert_eq(result.reason, Some(UnsupportedBackend))
  assert_eq(result.steps[0].status, Pass)
  assert_eq(result.steps[1].status, NotRun)
  assert_eq(result.steps[1].reason, Some(UnsupportedBackend))
}

///|
test "exec: unregistered contract is not-run(unsupported-backend)" {
  let registry = pinned_registry()
  // dsl/xdsl declared but never registered: dispatch its surface/feature
  let case_json = adapter_case_json()
    .replace(old="\"feature\": \"xdef\"", new="\"feature\": \"xdsl\"")
    .replace(
      old="\"id\": \"dsl:xdef#adapter-exec\"",
      new="\"id\": \"dsl:xdsl#adapter-exec\"",
    )
  let case = match parse_case(case_json) {
    Ok(c) => c
    Err(_) => panic()
  }
  let result = match run_case(case, registry, happy_reader()) {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(result.status, NotRun)
  assert_eq(result.reason, Some(UnsupportedBackend))
}

///|
test "exec: missing input file is not-run(host-unavailable)" {
  let registry = pinned_registry()
  assert_eq(registry.register("dsl", "xdef", exec_stub_driver()) is Ok(_), true)
  let reader = happy_reader()
  reader.files.remove("cases/dsl/xdef/adapter-exec/inputs/root.xdef")
  let result = match run_case(adapter_case(), registry, reader) {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(result.status, NotRun)
  assert_eq(result.reason, Some(HostUnavailable))
}

///|
test "exec: malformed expected file is error" {
  let registry = pinned_registry()
  assert_eq(registry.register("dsl", "xdef", exec_stub_driver()) is Ok(_), true)
  let reader = happy_reader()
  reader.files["cases/dsl/xdef/adapter-exec/expected/response.json"] = "{\"result\":"
  let result = match run_case(adapter_case(), registry, reader) {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(result.status, Error)
  assert_eq(result.reason, None)
}

///|
test "exec: failed assertion is fail" {
  let registry = pinned_registry()
  let driver = exec_stub_driver()
  driver.body = tj(other_output_json)
  assert_eq(registry.register("dsl", "xdef", driver) is Ok(_), true)
  let reader = happy_reader()
  reader.files["cases/dsl/xdef/adapter-exec/expected/response.json"] = other_output_json
  reader.files["cases/dsl/xdef/adapter-exec/expected/meta.json"] = other_output_json
  let result = match run_case(adapter_case(), registry, reader) {
    Ok(r) => r
    Err(_) => panic()
  }
  // step 2: comparison equal, but /entity absent → assertion fail
  assert_eq(result.steps[1].status, Fail)
  assert_eq(result.status, Fail)
}

///|
test "exec: text-exact comparator without raw output is error" {
  let registry = pinned_registry()
  assert_eq(registry.register("dsl", "xpl", exec_stub_driver()) is Ok(_), true)
  let case_json = jq([
    "{\"schema\": \"nop-compat-case/1\",", "\"id\": \"dsl:xpl#adapter-exec\",", "\"title\": \"text-exact fixture\",",
    "\"surface\": \"dsl\",", "\"feature\": \"xpl\",", "\"scenario\": \"adapter-exec\",",
    "\"steps\": [", "{\"id\": \"render\", \"action\": \"xpl.render\",", "\"expected\": {\"file\": \"expected/out.txt\", \"comparator\": \"text-exact\"}}",
    "]}",
  ])
  let case = match parse_case(case_json) {
    Ok(c) => c
    Err(_) => panic()
  }
  let reader = ExecMapReader::{ files: Map([]), }
  reader.files["cases/dsl/xpl/adapter-exec/expected/out.txt"] = "hello"
  // text-exact needs raw output; the stub returns raw: None → error
  let result = match run_case(case, registry, reader) {
    Ok(r) => r
    Err(_) => panic()
  }
  assert_eq(result.status, Error)
}

///|
test "exec: raw slot execute dispatches the action" {
  let registry = pinned_registry()
  let driver = exec_stub_driver()
  assert_eq(registry.register("dsl", "xdef", driver) is Ok(_), true)
  let slot = match registry.lookup("dsl", "xdef") {
    Some(slot) => slot
    None => panic()
  }
  let output = (slot.execute)(DriverRequest::{
    surface: "dsl",
    feature: "xdef",
    action: "xdef.parse",
    params: tj("{}"),
    files: Map([]),
  })
  assert_eq(output is Ok(_), true)
  assert_eq(driver.log, ["xdef.parse"])
}
