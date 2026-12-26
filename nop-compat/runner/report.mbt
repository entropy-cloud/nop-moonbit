/// nop-compat runner core — report model (nop-compat-report/1, owner §7).
///
/// Status vocabulary is closed: pass | fail | not-run | error. `not-run`
/// carries a mandatory reason ∈ host-unavailable | unsupported-backend |
/// missing-capability (plus optional detail). Aggregation priority is frozen:
/// fail > error > not-run > pass.

///|
// Eq/Debug drive aggregation checks and test assertions.
#derive(Eq)
#derive(Debug)
pub(all) enum Status {
  Pass
  Fail
  NotRun
  Error
}

///|
#derive(Eq)
#derive(Debug)
pub(all) enum Reason {
  HostUnavailable
  UnsupportedBackend
  MissingCapability
}

///|
pub fn status_to_string(s : Status) -> String {
  match s {
    Pass => "pass"
    Fail => "fail"
    NotRun => "not-run"
    Error => "error"
  }
}

///|
/// Strict parse of the frozen status vocabulary (rejects anything else).
pub fn parse_status(s : String) -> Result[Status, String] {
  match s {
    "pass" => Ok(Pass)
    "fail" => Ok(Fail)
    "not-run" => Ok(NotRun)
    "error" => Ok(Error)
    _ =>
      Err(
        "status '\{s}' is outside the frozen vocabulary pass|fail|not-run|error",
      )
  }
}

///|
pub fn reason_to_string(r : Reason) -> String {
  match r {
    HostUnavailable => "host-unavailable"
    UnsupportedBackend => "unsupported-backend"
    MissingCapability => "missing-capability"
  }
}

///|
/// Strict parse of the frozen reason enum.
pub fn parse_reason(s : String) -> Result[Reason, String] {
  match s {
    "host-unavailable" => Ok(HostUnavailable)
    "unsupported-backend" => Ok(UnsupportedBackend)
    "missing-capability" => Ok(MissingCapability)
    _ =>
      Err(
        "reason '\{s}' is outside the frozen enum host-unavailable|unsupported-backend|missing-capability",
      )
  }
}

///|
/// Aggregation priority: fail(3) > error(2) > not-run(1) > pass(0).
fn priority(s : Status) -> Int32 {
  match s {
    Fail => 3
    Error => 2
    NotRun => 1
    Pass => 0
  }
}

///|
/// Frozen aggregation: any fail → fail; else any error → error; else any
/// not-run → not-run; otherwise pass (an empty set is a pass).
pub fn aggregate(statuses : Array[Status]) -> Status {
  let mut best = Pass
  for s in statuses {
    if priority(s) > priority(best) {
      best = s
    }
  }
  best
}

///|
/// Case-level aggregation over its step results.
pub fn case_status_of_steps(steps : Array[StepResult]) -> Status {
  let statuses : Array[Status] = []
  for s in steps {
    statuses.push(s.status)
  }
  aggregate(statuses)
}

///|
/// not-run must carry a reason; every other status must not.
pub fn validate_status_reason_pair(
  status : Status,
  reason : Reason?,
) -> Result[Unit, String] {
  match status {
    NotRun =>
      match reason {
        Some(_) => Ok(())
        None =>
          Err(
            "status 'not-run' requires a reason (host-unavailable | unsupported-backend | missing-capability)",
          )
      }
    _ =>
      match reason {
        Some(_) => Err("reason is only allowed when status is 'not-run'")
        None => Ok(())
      }
  }
}

///|
pub(all) struct StepResult {
  id : String
  status : Status
  reason : Reason?
  detail : String?
}

///|
pub(all) struct CaseResult {
  id : String
  status : Status
  reason : Reason?
  detail : String?
  steps : Array[StepResult]
}

///|
/// Construct a step result, enforcing the status/reason pairing rule.
pub fn step_result(
  id : String,
  status : Status,
  reason : Reason?,
  detail : String?,
) -> Result[StepResult, String] {
  match validate_status_reason_pair(status, reason) {
    Ok(_) => Ok(StepResult::{ id, status, reason, detail, })
    Err(e) => Err("step '\{id}': \{e}")
  }
}

///|
/// Construct a case result; the declared status must equal the aggregation
/// of its steps (when steps are present) and the reason rule is enforced.
pub fn case_result(
  id : String,
  status : Status,
  reason : Reason?,
  detail : String?,
  steps : Array[StepResult],
) -> Result[CaseResult, String] {
  if steps.length() > 0 && case_status_of_steps(steps) != status {
    return Err(
      "case '\{id}': status '\{status_to_string(status)}' does not match the aggregated step status '\{status_to_string(case_status_of_steps(steps))}' (priority fail > error > not-run > pass)",
    )
  }
  match validate_status_reason_pair(status, reason) {
    Ok(_) => Ok(CaseResult::{ id, status, reason, detail, steps, })
    Err(e) => Err("case '\{id}': \{e}")
  }
}

///|
pub(all) struct Summary {
  pass : Int32
  fail : Int32
  not_run : Int32
  error : Int32
  status : Status
}

///|
pub(all) struct Report {
  suite_version : String
  suite_digest : String
  results : Array[CaseResult]
}

///|
/// Summary of a report: per-status counts plus the frozen aggregate.
pub fn report_summary(r : Report) -> Summary {
  let mut pass = 0
  let mut fail = 0
  let mut not_run = 0
  let mut error = 0
  let statuses : Array[Status] = []
  for c in r.results {
    statuses.push(c.status)
    match c.status {
      Pass => pass = pass + 1
      Fail => fail = fail + 1
      NotRun => not_run = not_run + 1
      Error => error = error + 1
    }
  }
  Summary::{ pass, fail, not_run, error, status: aggregate(statuses), }
}
