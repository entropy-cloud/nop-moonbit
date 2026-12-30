/// nop-compat runner core — adapter execution loop (WI1 execution framework).
///
/// surface/feature/action three-layer dispatch: a parsed case's steps are
/// executed against the `DriverRegistry` (registration layer, see
/// adapter_registry.mbt) through the frozen `Driver` SPI (`adapter_spi.mbt`:
/// lookup layer per `<surface>:<feature>`, action dispatch per step), and
/// step outcomes fold with the frozen report model (`report.mbt`:
/// pass | fail | not-run | error, not-run reason enum, aggregation
/// fail > error > not-run > pass). Comparison semantics are REUSED from
/// `compare.mbt`/`assert.mbt` — this file never reimplements a comparator
/// or assertion. WI1 ships the framework only: no concrete surface driver,
/// no WI2 matrix override/carrier/report-CI surface; external IO stays with
/// the host.
///
/// INV-WI1-E1 (pin): a session refuses a suite manifest whose
/// version/digest drifts from the pinned v1.1.0 mirror
/// (65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1) —
/// drift is a runner error, never a silent pass.
/// INV-WI1-E2 (degradation table, frozen report model):
///   unsupported action / unregistered contract -> not-run(unsupported-backend)
///   missing suite file (input/expected)        -> not-run(host-unavailable)
///   output/expected shape not evaluable        -> error
///   comparator mismatch / failed assertions    -> fail
/// Case aggregation reuses the frozen priority fail > error > not-run > pass.
/// INV-WI1-E3 (reuse): comparison semantics come only from compare.mbt /
/// assert.mbt; this loop dispatches, it never reimplements a comparator.
/// INV-WI1-E4 (WI1/WI2 boundary): no support-matrix override, no carrier
/// uniqueness, no report-cli/CI integration — those are WI2-exclusive.

///|
/// Pinned mirror digest: `nop-compat/suite/` is a read-only v1.1.0 mirror
/// (ISS-0045 path@pin form); an execution session refuses a suite manifest
/// whose digest or version drifts from the pin (mismatch = runner error,
/// never a silent pass).
pub fn suite_digest_pinned() -> String {
  "65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1"
}

///|
/// Pinned mirror suite version (frozen v1.0.0).
pub fn suite_version_pinned() -> String {
  "1.1.0"
}

///|
/// Verify a parsed suite manifest against the pinned v1.1.0 mirror digest.
pub fn check_suite_pin(suite : SuiteManifest) -> Result[Unit, String] {
  if suite.suite_digest != suite_digest_pinned() {
    return Err(
      "suite digest '\{suite.suite_digest}' does not match the pinned v1.1.0 mirror digest '\{suite_digest_pinned()}'",
    )
  }
  if suite.suite_version != suite_version_pinned() {
    return Err(
      "suite version '\{suite.suite_version}' does not match the pinned version '\{suite_version_pinned()}'",
    )
  }
  Ok(())
}

///|
/// Parse JSON text with source number lexemes preserved (the exact parse
/// convention of the comparison core; keeps `json-normalized` on exact
/// rational lexeme comparison, never Double).
fn parse_json_preserve(text : String) -> Result[Json, String] {
  let parsed : Json = @json.parse(text, preserve_number_repr=true) catch {
    _ => return Err("invalid JSON text")
  }
  Ok(parsed)
}

///|
/// Read a file relative to the case directory through the shared FsReader
/// interface (file-mode and embed-mode share one path shape).
fn[T : FsReader] read_case_file(
  reader : T,
  case_dir : String,
  rel : String,
) -> Result[String, String] {
  reader.read_file("\{case_dir}/\{rel}")
}

///|
/// Build the structured driver request for one step. Input files declared
/// by `input.root`/`input.entry` are read relative to the case directory
/// (paths already validated as case-local by the case parser); a missing
/// input file is a host environment gap, surfaced as `Err` so the caller
/// maps it to `not-run(host-unavailable)`.
fn[T : FsReader] build_request(
  step : Step,
  surface : String,
  feature : String,
  case_dir : String,
  reader : T,
) -> Result[DriverRequest, String] {
  let files : Map[String, String] = Map([])
  let mut params : Json? = None
  match step.input {
    Some(input) => {
      for rel in [input.root, input.entry] {
        match rel {
          Some(path) =>
            match read_case_file(reader, case_dir, path) {
              Ok(content) => files[path] = content
              Err(e) => return Err(e)
            }
          None => ()
        }
      }
      params = input.params
      // WI7：`params.files` 声明的全部 case 输入文件随 request 携带
      // （xpl.render 契约面；加法扩展——未声明 files 的 step 行为不变）。
      // 缺文件 = 宿主环境缺口 → Err → not-run(host-unavailable)。
      match params {
        Some(p) =>
          match resolve_pointer(p, "/files") {
            Ok(Found(Json::Array(items))) =>
              for item in items {
                match item {
                  Json::String(path) =>
                    match read_case_file(reader, case_dir, path) {
                      Ok(content) => files[path] = content
                      Err(e) => return Err(e)
                    }
                  _ =>
                    return Err("input.params.files must be an array of strings")
                }
              }
            _ => ()
          }
        None => ()
      }
    }
    None => ()
  }
  let request_params : Json = match params {
    Some(p) => p
    None =>
      // Canonical empty params object ("{}" is a constant; the parse cannot
      // fail, and the Err branch is kept total for the no-panic doctrine).
      match parse_json_preserve("{}") {
        Ok(j) => j
        Err(e) => return Err("empty step params: \{e}")
      }
  }
  Ok(DriverRequest::{
    surface,
    feature,
    action: step.action,
    params: request_params,
    files,
  })
}

///|
fn envelope_number(j : Json, key : String) -> Double? {
  match resolve_pointer(j, "/\{key}") {
    Ok(Found(Json::Number(d, ..))) => Some(d)
    _ => None
  }
}

///|
/// Parse an integer tolerance lexeme (ULP) without touching Double.
fn envelope_int(j : Json, key : String) -> Int32? {
  let lex = match resolve_pointer(j, "/\{key}") {
    Ok(Found(v)) =>
      match json_number_lexeme(v) {
        Ok(s) => s
        Err(_) => return None
      }
    Ok(Missing) => return None
    Err(_) => return None
  }
  let neg = lex.length() > 0 && lex.get_char(0) == Some('-')
  let mut acc : Int32 = 0
  for i in 0..<lex.length() {
    if neg && i == 0 {
      continue
    }
    let code = match lex.get_char(i) {
      Some(c) => c.to_int()
      None => return None
    }
    if code < 48 || code > 57 {
      return None
    }
    acc = acc * 10 + (code - 48)
  }
  if neg {
    Some(-acc)
  } else {
    Some(acc)
  }
}

///|
/// Apply the frozen comparator vocabulary to a driver output against the
/// declared expected file. Comparison semantics are the existing runner
/// core (`json_normalized_excluding` / `text_exact` / `bytes_exact` /
/// `numeric_close` from compare.mbt) — dispatch only. `Ok(true)` = equal,
/// `Ok(false)` = mismatch (caller → fail), `Err` = output/expected shape
/// not evaluable (caller → error).
fn compare_output(
  output : DriverOutput,
  expected : ExpectedSpec,
  exclude_pointers : Array[String],
  expected_text : String,
) -> Result[Bool, String] {
  match expected.comparator {
    "json-normalized" => {
      let expected_json = match parse_json_preserve(expected_text) {
        Ok(j) => j
        Err(e) => return Err("expected file is not valid JSON: \{e}")
      }
      json_normalized_excluding(output.body, expected_json, exclude_pointers)
    }
    "text-exact" => {
      let raw = match output.raw {
        Some(r) => r
        None =>
          return Err(
            "comparator 'text-exact' requires driver raw text output (DriverOutput.raw)",
          )
      }
      Ok(text_exact(raw, expected_text))
    }
    "bytes-exact" => {
      let raw = match output.raw {
        Some(r) => r
        None =>
          return Err(
            "comparator 'bytes-exact' requires driver raw text output (DriverOutput.raw)",
          )
      }
      Ok(bytes_exact(raw, expected_text))
    }
    "numeric-close" => {
      // Expected file carries the declared tolerance envelope (same key
      // shape as the numeric-close assertion): {"value": N, "absolute"?:
      // n, "ulp"?: n, "relative"?: n}. Comparison itself is the existing
      // compare.mbt numeric_close — the only declared Double-domain
      // comparator; tolerances travel through the frozen optional params.
      let envelope = match parse_json_preserve(expected_text) {
        Ok(j) => j
        Err(e) => return Err("expected file is not valid JSON: \{e}")
      }
      match envelope {
        Json::Object(_) => ()
        _ =>
          return Err(
            "numeric-close expected file must be a tolerance envelope object",
          )
      }
      let value = match resolve_pointer(envelope, "/value") {
        Ok(Found(v)) => v
        Ok(Missing) =>
          return Err("numeric-close expected envelope must carry '/value'")
        Err(e) => return Err(e)
      }
      let actual_lexeme = match json_number_lexeme(output.body) {
        Ok(s) => s
        Err(_) =>
          return Err(
            "numeric-close comparator requires a JSON number driver output, found \{json_type_name(output.body)}",
          )
      }
      let expected_lexeme = match json_number_lexeme(value) {
        Ok(s) => s
        Err(e) => return Err(e)
      }
      numeric_close(
        actual_lexeme,
        expected_lexeme,
        envelope_number(envelope, "absolute"),
        envelope_int(envelope, "ulp"),
        envelope_number(envelope, "relative"),
      )
    }
    other =>
      Err(
        "comparator '\{other}' is outside the frozen four-comparator directory",
      )
  }
}

///|
/// Execute one case step: three-layer dispatch (registry lookup by
/// `<surface>:<feature>`, `Driver` trait dispatch by action, comparison by
/// the declared comparator) folded into the frozen report model.
pub fn[T : FsReader] run_step(
  step : Step,
  surface : String,
  feature : String,
  case_dir : String,
  exclude_pointers : Array[String],
  registry : DriverRegistry,
  reader : T,
) -> Result[StepResult, String] {
  let slot = match registry.lookup(surface, feature) {
    Some(slot) => slot
    None =>
      return step_result(
        step.id,
        NotRun,
        Some(UnsupportedBackend),
        Some("no driver registered for \{surface}/\{feature}"),
      )
  }
  let request = match build_request(step, surface, feature, case_dir, reader) {
    Ok(r) => r
    Err(e) =>
      return step_result(step.id, NotRun, Some(HostUnavailable), Some(e))
  }
  let output = match (slot.execute)(request) {
    Ok(o) => o
    Err(e) =>
      // The frozen SPI maps an unsupported action (or any typed driver
      // refusal) to not-run(unsupported-backend) — never to a fail.
      return step_result(step.id, NotRun, Some(UnsupportedBackend), Some(e))
  }
  let expected_text = match
    read_case_file(reader, case_dir, step.expected.file) {
    Ok(t) => t
    Err(e) =>
      return step_result(step.id, NotRun, Some(HostUnavailable), Some(e))
  }
  let equal = match
    compare_output(output, step.expected, exclude_pointers, expected_text) {
    Ok(b) => b
    Err(e) => return step_result(step.id, Error, None, Some(e))
  }
  if !equal {
    return step_result(
      step.id,
      Fail,
      None,
      Some(
        "expected file '\{step.expected.file}' does not match driver output (\{step.expected.comparator})",
      ),
    )
  }
  let assertions = match eval_assertions(step.assertions, output.body) {
    Ok(outcome) => outcome
    Err(e) => return step_result(step.id, Error, None, Some(e))
  }
  match assertions {
    Passed => step_result(step.id, Pass, None, None)
    Failed =>
      step_result(
        step.id,
        Fail,
        None,
        Some("declared assertions failed against driver output"),
      )
    NotEvaluable =>
      step_result(
        step.id,
        Fail,
        None,
        Some("declared assertions were not evaluable against driver output"),
      )
  }
}

///|
/// Execute a whole case: per-step dispatch through `run_step`, folded with
/// the frozen aggregation (fail > error > not-run > pass) via the existing
/// `report.mbt` constructors (which enforce the reason pairing rule and
/// the step-agreement invariant). Returns Err only on runner-model
/// violations; per-step degradation is always a typed StepResult.
pub fn[T : FsReader] run_case(
  case : CaseManifest,
  registry : DriverRegistry,
  reader : T,
) -> Result[CaseResult, String] {
  let case_dir = match case_dir_of(case.id) {
    Ok(d) => d
    Err(e) => return Err(e)
  }
  let steps : Array[StepResult] = []
  for step in case.steps {
    let r = match
      run_step(
        step,
        case.surface,
        case.feature,
        case_dir,
        case.exclude_pointers,
        registry,
        reader,
      ) {
      Ok(r) => r
      Err(e) => return Err(e)
    }
    steps.push(r)
  }
  let status = case_status_of_steps(steps)
  // not-run cases carry the first not-run step's reason; every other
  // aggregate status forbids a reason (frozen pairing rule).
  let mut reason : Reason? = None
  for s in steps {
    if s.status is NotRun {
      reason = s.reason
      break
    }
  }
  case_result(case.id, status, reason, None, steps)
}
