/// nop-compat report-cli — nop-compat-report/1 emission (owner §7).
///
/// Report shape is identical to the recorder-side report (schema/report-1.json
/// / /tmp baseline semantics): schema, suiteVersion, suiteDigest, results[]
/// ({id, status, reason?, detail?, steps[]}) and the four-state summary.
/// Optional fields (reason/detail) are emitted only when present, mirroring
/// the recorder emitter. WI2 adds two additive evidence columns at the root —
/// `backends` (per-backend matrix summary via
/// @runner.matrix_backend_columns) and `commands` (the command that produced
/// the report) — without changing the nop-compat-report/1 core shape
/// (schema/suiteVersion/suiteDigest/results/summary are untouched).

///|
fn opt_string_json(v : String?) -> Json? {
  match v {
    Some(s) => Some(Json::string(s))
    None => None
  }
}

///|
fn step_json(step : @runner.StepResult) -> Json {
  let obj : Map[String, Json] = Map([])
  obj.set("id", Json::string(step.id))
  obj.set("status", Json::string(@runner.status_to_string(step.status)))
  match
    opt_string_json(
      match step.reason {
        Some(r) => Some(@runner.reason_to_string(r))
        None => None
      },
    ) {
    Some(v) => obj.set("reason", v)
    None => ()
  }
  match opt_string_json(step.detail) {
    Some(v) => obj.set("detail", v)
    None => ()
  }
  Json::object(obj)
}

///|
fn case_json(case : @runner.CaseResult) -> Json {
  let obj : Map[String, Json] = Map([])
  obj.set("id", Json::string(case.id))
  obj.set("status", Json::string(@runner.status_to_string(case.status)))
  match
    opt_string_json(
      match case.reason {
        Some(r) => Some(@runner.reason_to_string(r))
        None => None
      },
    ) {
    Some(v) => obj.set("reason", v)
    None => ()
  }
  match opt_string_json(case.detail) {
    Some(v) => obj.set("detail", v)
    None => ()
  }
  let steps : Array[Json] = []
  for s in case.steps {
    steps.push(step_json(s))
  }
  obj.set("steps", Json::array(steps))
  Json::object(obj)
}

///|
fn report_json(report : @runner.Report, matrix : @runner.SupportMatrix) -> Json {
  let summary = @runner.report_summary(report)
  let results : Array[Json] = []
  for c in report.results {
    results.push(case_json(c))
  }
  let summary_obj : Map[String, Json] = Map([])
  summary_obj.set("pass", Json::number(summary.pass.to_double()))
  summary_obj.set("fail", Json::number(summary.fail.to_double()))
  summary_obj.set("not-run", Json::number(summary.not_run.to_double()))
  summary_obj.set("error", Json::number(summary.error.to_double()))
  summary_obj.set(
    "status",
    Json::string(@runner.status_to_string(summary.status)),
  )
  let obj : Map[String, Json] = Map([])
  obj.set("schema", Json::string("nop-compat-report/1"))
  obj.set("suiteVersion", Json::string(report.suite_version))
  obj.set("suiteDigest", Json::string(report.suite_digest))
  obj.set("results", Json::array(results))
  obj.set("summary", Json::object(summary_obj))
  obj.set("backends", @runner.matrix_backend_columns(matrix))
  let commands : Array[Json] = [Json::string("moon run nop-compat/report-cli")]
  obj.set("commands", Json::array(commands))
  Json::object(obj)
}

///|
fn main {
  let registry = @runner.embed_registry_table()
  match @runner.report_from_registry(registry) {
    Ok(report) =>
      match @runner.parse_support_matrix(registry.matrix_json) {
        Ok(matrix) => println(report_json(report, matrix).stringify(indent=2))
        Err(_) => @env.exit(1)
      }
    Err(_) => @env.exit(1)
  }
}
