/// nop-compat runner core — port support matrix + registry table (owner §7).
///
/// The support matrix is a PORT capability declaration (not suite corpus): it
/// declares, per backend (moonbit / recorder-nop), per surface and optionally
/// per case override, whether the case can run and, when it cannot, the §7
/// `not-run` reason plus a short capability note naming the executor that
/// would be needed. The runner derives every case's report status from the
/// matrix — the not-run posture is never hand-maintained in test code.
///
/// `RegistryTable` is the generated binding of the embedded registry
/// (suite.json case IDs + suiteVersion + suiteDigest) and the raw
/// support-matrix JSON text, emitted by `nop-compat/tools/embed-suite.mjs
/// --matrix` into `registry_generated.mbt` (regenerate, never hand-edit).

///|
pub(all) struct RegistryTable {
  suite_version : String
  suite_digest : String
  case_ids : Array[String]
  matrix_json : String
}

///|
/// One resolved matrix cell: the declared status with its §7 reason (only
/// for not-run), a human-readable note (capability note or evidence note)
/// and — WI2 — the optional `carrier`: the unique identifier of the one gap
/// registration / fix delivery that will move the declared non-pass direction
/// (WI3 owns the carrier registry; this file only enforces declaration shape
/// and uniqueness).
pub(all) struct MatrixEntry {
  status : Status
  reason : Reason?
  note : String?
  carrier : String?
}

///|
pub(all) struct SupportMatrix {
  suite_version : String
  /// Backend name → default entry (applies when no surface/case entry covers
  /// the case).
  defaults : Map[String, MatrixEntry]
  /// Backend name → surface name → entry.
  surfaces : Map[String, Map[String, MatrixEntry]]
  /// Backend name → case id → entry (explicit overrides).
  case_overrides : Map[String, Map[String, MatrixEntry]]
  /// Case ids explicitly overridden somewhere (for the registry cross-check).
  overridden_ids : Array[String]
  /// Surface names explicitly given an entry somewhere.
  declared_surfaces : Array[String]
}

///|
fn empty_obj() -> Map[String, Json] {
  let empty : Map[String, Json] = Map([])
  empty
}

///|
fn as_obj(where_ : String, v : Json) -> Result[Map[String, Json], String] {
  match v {
    Json::Object(m) => Ok(m)
    _ => Err("\{where_}: must be a JSON object")
  }
}

///|
fn opt_obj(
  where_ : String,
  parent : Map[String, Json],
  key : String,
) -> Result[Map[String, Json], String] {
  match parent.get(key) {
    Some(v) => as_obj("\{where_}.\{key}", v)
    None => Ok(empty_obj())
  }
}

///|
/// Parse one matrix cell object ({status, reason?, note?, carrier?}). Statuses are the
/// frozen report vocabulary; a support declaration may only claim
/// pass | not-run (fail/error are execution outcomes, not declarations).
/// not-run carries a mandatory reason from the frozen enum; pass forbids it.
fn parse_matrix_entry(where_ : String, v : Json) -> Result[MatrixEntry, String] {
  let obj = match as_obj(where_, v) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let status_text = match obj.get("status") {
    Some(Json::String(s)) => s
    _ => return Err("\{where_}: 'status' must be a string")
  }
  let status = match parse_status(status_text) {
    Ok(s) => s
    Err(e) => return Err("\{where_}: \{e}")
  }
  match status {
    Pass | NotRun => ()
    _ =>
      return Err(
        "\{where_}: support matrix may only declare 'pass' or 'not-run', found '\{status_text}'",
      )
  }
  let reason : Reason? = match obj.get("reason") {
    Some(Json::String(r)) =>
      match parse_reason(r) {
        Ok(reason) => Some(reason)
        Err(e) => return Err("\{where_}: \{e}")
      }
    Some(_) => return Err("\{where_}: 'reason' must be a string")
    None => None
  }
  match validate_status_reason_pair(status, reason) {
    Ok(_) => ()
    Err(e) => return Err("\{where_}: \{e}")
  }
  let note : String? = match obj.get("note") {
    Some(Json::String(n)) => Some(n)
    Some(_) => return Err("\{where_}: 'note' must be a string")
    None => None
  }
  let carrier : String? = match obj.get("carrier") {
    Some(Json::String(c)) => Some(c)
    Some(_) => return Err("\{where_}: 'carrier' must be a string")
    None => None
  }
  for key in obj.keys() {
    if key != "status" && key != "reason" && key != "note" && key != "carrier" {
      return Err(
        "\{where_}: unknown key '\{key}' (allowed: status, reason, note, carrier)",
      )
    }
  }
  Ok(MatrixEntry::{ status, reason, note, carrier, })
}

///|
/// WI2 carrier guard — which entries must name a carrier. A declaration whose
/// direction is fail/error/not-run with a reason other than host-unavailable
/// states a port-side capability gap: it must be claimed by exactly one
/// carrier (the WI3 gap registry consumes it). `host-unavailable` not-run is
/// exempt (the blocker is the host, not a port fix), and pass never requires
/// one. The frozen declaration vocabulary only admits pass|not-run today, so
/// the effective trigger is not-run(unsupported-backend | missing-capability);
/// fail/error stay covered by the same rule should the vocabulary widen.
fn carrier_required(status : Status, reason : Reason?) -> Bool {
  match status {
    Pass => false
    NotRun => reason != Some(HostUnavailable)
    Fail | Error => true
  }
}

///|
/// WI2 carrier uniqueness — adjudicated invariant (roadmap WI2 "carrier 唯一性"):
/// the guard scope is OVERRIDE entries = `caseOverrides` entries only (surface
/// entries and backend defaults declare blanket port posture, not individual
/// gap registrations; the shipped support-matrix.json therefore stays valid).
/// Within one backend, a carrier id must not be claimed by multiple override
/// entries that could co-activate for the same case; because the caseOverrides
/// map is keyed by case id, the only co-activation candidates within a backend
/// are distinct case ids claiming one carrier — the minimal test-pinned rule
/// enforced here is: within one backend, every carrier id is claimed by at
/// most one caseOverride entry. Cross-backend reuse is allowed (independent
/// ports). Validation lives at parse_support_matrix (same layer, same typed-Err
/// diagnostic style) because, unlike the dangling-override guard in
/// check_matrix_registry, it needs no registry — it is a registry-independent
/// matrix self-consistency rule; both guards together keep every effective
/// override declaration attributable (dangling check) and accountable
/// (carrier check).
fn check_carrier_uniqueness(matrix : SupportMatrix) -> Result[Unit, String] {
  for backend, _default in matrix.defaults {
    let claimed : Map[String, String] = Map([])
    match matrix.case_overrides.get(backend) {
      Some(cm) =>
        for id, e in cm {
          if carrier_required(e.status, e.reason) {
            match e.carrier {
              Some(_) => ()
              None =>
                return Err(
                  "support matrix: backends.\{backend}.caseOverrides.\{id}: override entry with status '\{status_to_string(e.status)}' and a non-host-unavailable reason requires a 'carrier' field",
                )
            }
          }
          match e.carrier {
            Some(c) =>
              match claimed.get(c) {
                Some(prev) =>
                  return Err(
                    "support matrix: backends.\{backend}: carrier '\{c}' is claimed by both \{prev} and caseOverrides.\{id} (carrier uniqueness)",
                  )
                None => claimed.set(c, "caseOverrides.\{id}")
              }
            None => ()
          }
        }
      None => ()
    }
  }
  Ok(())
}

///|
/// Parse the per-backend cell map (default / surfaces / caseOverrides) into
/// the shared maps; also records declared surfaces and overridden ids for the
/// registry cross-check.
fn parse_backend_entries(
  backend : String,
  v : Json,
  defaults : Map[String, MatrixEntry],
  surfaces : Map[String, Map[String, MatrixEntry]],
  case_overrides : Map[String, Map[String, MatrixEntry]],
  overridden_ids : Array[String],
  declared_surfaces : Array[String],
) -> Result[Unit, String] {
  let where_ = "backends.\{backend}"
  let obj = match as_obj(where_, v) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let default_v = match obj.get("default") {
    Some(d) => d
    None => return Err("\{where_}: missing 'default' entry")
  }
  match parse_matrix_entry("\{where_}.default", default_v) {
    Ok(e) => defaults.set(backend, e)
    Err(e) => return Err(e)
  }
  let surfaces_obj = match opt_obj(where_, obj, "surfaces") {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  for key, surface_v in surfaces_obj {
    match parse_matrix_entry("\{where_}.surfaces.\{key}", surface_v) {
      Ok(e) => {
        let m = match surfaces.get(backend) {
          Some(m) => m
          None => {
            let m : Map[String, MatrixEntry] = Map([])
            surfaces.set(backend, m)
            m
          }
        }
        m.set(key, e)
        if !contains_string(declared_surfaces, key) {
          declared_surfaces.push(key)
        }
      }
      Err(e) => return Err(e)
    }
  }
  let overrides_obj = match opt_obj(where_, obj, "caseOverrides") {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  for key, case_v in overrides_obj {
    match parse_matrix_entry("\{where_}.caseOverrides.\{key}", case_v) {
      Ok(e) => {
        let m = match case_overrides.get(backend) {
          Some(m) => m
          None => {
            let m : Map[String, MatrixEntry] = Map([])
            case_overrides.set(backend, m)
            m
          }
        }
        m.set(key, e)
        if !contains_string(overridden_ids, key) {
          overridden_ids.push(key)
        }
      }
      Err(e) => return Err(e)
    }
  }
  Ok(())
}

///|
/// Parse the support matrix from its JSON text. Diagnostics carry the JSON
/// path context; nothing panics.
pub fn parse_support_matrix(text : String) -> Result[SupportMatrix, String] {
  let root : Json = @json.parse(text, preserve_number_repr=true) catch {
    e => return Err("support matrix: invalid JSON (\{e})")
  }
  let obj = match as_obj("support matrix", root) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  match obj.get("schema") {
    Some(Json::String("nop-compat-support-matrix/1")) => ()
    Some(Json::String(other)) =>
      return Err(
        "support matrix: schema must be \"nop-compat-support-matrix/1\", found '\{other}'",
      )
    _ => return Err("support matrix: missing 'schema' string")
  }
  let suite_version = match obj.get("suiteVersion") {
    Some(Json::String(s)) => s
    _ => return Err("support matrix: missing 'suiteVersion' string")
  }
  let backends_obj = match obj.get("backends") {
    Some(v) =>
      match as_obj("support matrix.backends", v) {
        Ok(m) => m
        Err(e) => return Err(e)
      }
    None => return Err("support matrix: missing 'backends' object")
  }
  let defaults : Map[String, MatrixEntry] = Map([])
  let surfaces : Map[String, Map[String, MatrixEntry]] = Map([])
  let case_overrides : Map[String, Map[String, MatrixEntry]] = Map([])
  let overridden_ids : Array[String] = []
  let declared_surfaces : Array[String] = []
  for backend, v in backends_obj {
    match
      parse_backend_entries(
        backend, v, defaults, surfaces, case_overrides, overridden_ids, declared_surfaces,
      ) {
      Ok(_) => ()
      Err(e) => return Err(e)
    }
  }
  if defaults.length() == 0 {
    return Err("support matrix: 'backends' must declare at least one backend")
  }
  match
    check_carrier_uniqueness(SupportMatrix::{
      suite_version,
      defaults,
      surfaces,
      case_overrides,
      overridden_ids,
      declared_surfaces,
    }) {
    Ok(_) => ()
    Err(e) => return Err(e)
  }
  Ok(SupportMatrix::{
    suite_version,
    defaults,
    surfaces,
    case_overrides,
    overridden_ids,
    declared_surfaces,
  })
}

///|
/// WI2 flip tool face — serialize a parsed matrix back to canonical
/// nop-compat-support-matrix/1 JSON text (stable key order: schema,
/// suiteVersion, backends in declaration order; per backend default, surfaces,
/// caseOverrides; per entry status, reason, note, carrier). The flip tool and
/// every matrix fixture round-trip through this writer — support-matrix.json
/// is never hand-edited in tests.
pub fn serialize_support_matrix(matrix : SupportMatrix) -> String {
  let root : Map[String, Json] = Map([])
  root.set("schema", Json::string("nop-compat-support-matrix/1"))
  root.set("suiteVersion", Json::string(matrix.suite_version))
  let backends : Map[String, Json] = Map([])
  for backend, default in matrix.defaults {
    let obj : Map[String, Json] = Map([])
    obj.set("default", matrix_entry_json(default))
    let surfaces : Map[String, Json] = Map([])
    match matrix.surfaces.get(backend) {
      Some(sm) =>
        for name, e in sm {
          surfaces.set(name, matrix_entry_json(e))
        }
      None => ()
    }
    obj.set("surfaces", Json::object(surfaces))
    let overrides : Map[String, Json] = Map([])
    match matrix.case_overrides.get(backend) {
      Some(cm) =>
        for id, e in cm {
          overrides.set(id, matrix_entry_json(e))
        }
      None => ()
    }
    obj.set("caseOverrides", Json::object(overrides))
    backends.set(backend, Json::object(obj))
  }
  root.set("backends", Json::object(backends))
  Json::object(root).stringify(indent=2)
}

///|
fn matrix_entry_json(e : MatrixEntry) -> Json {
  let obj : Map[String, Json] = Map([])
  obj.set("status", Json::string(status_to_string(e.status)))
  match e.reason {
    Some(r) => obj.set("reason", Json::string(reason_to_string(r)))
    None => ()
  }
  match e.note {
    Some(n) => obj.set("note", Json::string(n))
    None => ()
  }
  match e.carrier {
    Some(c) => obj.set("carrier", Json::string(c))
    None => ()
  }
  Json::object(obj)
}

///|
/// WI2 flip tool face — flip the declared direction of the effective
/// backend×surface×case entry (case > surface > default resolution) by
/// writing a case override through the same parse/serialize path: not-run →
/// pass (reason and carrier dropped — a pass declaration no longer claims a
/// gap) and pass → not-run with
/// reason missing-capability (existing carrier preserved, otherwise
/// `not_run_carrier` must supply one — the WI2 carrier guard applies to the
/// flipped text on re-parse). fail/error are execution outcomes, not
/// declarations: flipping them is Err. The input matrix is not mutated; the
/// flip result must be serialized (serialize_support_matrix) and re-parsed to
/// land — never hand-edited into support-matrix.json.
pub fn flip_override(
  matrix : SupportMatrix,
  backend : String,
  id : String,
  not_run_carrier : String?,
) -> Result[SupportMatrix, String] {
  let current = match matrix_entry_for(matrix, backend, id) {
    Ok(e) => e
    Err(e) => return Err("flip: \{e}")
  }
  let flipped : MatrixEntry = match current.status {
    NotRun => { status: Pass, reason: None, note: current.note, carrier: None, }
    Pass => {
      let carrier = match current.carrier {
        Some(c) => Some(c)
        None => not_run_carrier
      }
      match carrier {
        Some(_) => ()
        None =>
          return Err(
            "flip: flipping '\{id}' to 'not-run' on backend '\{backend}' requires a carrier (existing entry carries none and not_run_carrier is empty)",
          )
      }
      {
        status: NotRun,
        reason: Some(MissingCapability),
        note: current.note,
        carrier,
      }
    }
    Fail | Error =>
      return Err(
        "flip: '\{id}' on backend '\{backend}' declares '\{status_to_string(current.status)}', which is an execution outcome, not a declaration — nothing to flip",
      )
  }
  let defaults : Map[String, MatrixEntry] = Map([])
  for backend_, e in matrix.defaults {
    defaults.set(backend_, e)
  }
  let surfaces : Map[String, Map[String, MatrixEntry]] = Map([])
  for backend_, sm in matrix.surfaces {
    let copy : Map[String, MatrixEntry] = Map([])
    for name, e in sm {
      copy.set(name, e)
    }
    surfaces.set(backend_, copy)
  }
  let case_overrides : Map[String, Map[String, MatrixEntry]] = Map([])
  for backend_, cm in matrix.case_overrides {
    let copy : Map[String, MatrixEntry] = Map([])
    for case_id, e in cm {
      copy.set(case_id, e)
    }
    case_overrides.set(backend_, copy)
  }
  let overridden_ids : Array[String] = []
  for case_id in matrix.overridden_ids {
    overridden_ids.push(case_id)
  }
  let declared_surfaces : Array[String] = []
  for s in matrix.declared_surfaces {
    declared_surfaces.push(s)
  }
  let cm = match case_overrides.get(backend) {
    Some(cm) => cm
    None => {
      let cm : Map[String, MatrixEntry] = Map([])
      case_overrides.set(backend, cm)
      cm
    }
  }
  cm.set(id, flipped)
  if !contains_string(overridden_ids, id) {
    overridden_ids.push(id)
  }
  Ok(SupportMatrix::{
    suite_version: matrix.suite_version,
    defaults,
    surfaces,
    case_overrides,
    overridden_ids,
    declared_surfaces,
  })
}

///|
/// WI2 report-cli evidence columns — per-backend matrix summary (default
/// status, per-surface statuses, case-override count). Additive output only:
/// the nop-compat-report/1 core (schema/suiteVersion/suiteDigest/results/
/// summary) is unchanged.
pub fn matrix_backend_columns(matrix : SupportMatrix) -> Json {
  let backends : Map[String, Json] = Map([])
  for backend, default in matrix.defaults {
    let obj : Map[String, Json] = Map([])
    obj.set("default", Json::string(status_to_string(default.status)))
    let surfaces : Map[String, Json] = Map([])
    match matrix.surfaces.get(backend) {
      Some(sm) =>
        for name, e in sm {
          surfaces.set(name, Json::string(status_to_string(e.status)))
        }
      None => ()
    }
    obj.set("surfaces", Json::object(surfaces))
    let override_count = match matrix.case_overrides.get(backend) {
      Some(cm) => cm.length()
      None => 0
    }
    obj.set("caseOverrides", Json::number(override_count.to_double()))
    backends.set(backend, Json::object(obj))
  }
  Json::object(backends)
}

///|
/// Resolve the matrix cell for one case id on one backend: case override >
/// surface entry > backend default. The surface is the case id prefix before
/// ':'; an unknown backend or an id without a '<surface>:' prefix is Err.
pub fn matrix_entry_for(
  matrix : SupportMatrix,
  backend : String,
  id : String,
) -> Result[MatrixEntry, String] {
  let surface = match decompose_case_id(id) {
    Ok((surface, _feature, _scenario)) => surface
    Err(_) =>
      return Err("support matrix: case id '\{id}' has no '<surface>:' prefix")
  }
  let default = match matrix.defaults.get(backend) {
    Some(d) => d
    None => return Err("support matrix: no backend '\{backend}'")
  }
  match matrix.case_overrides.get(backend) {
    Some(m) =>
      match m.get(id) {
        Some(e) => return Ok(e)
        None => ()
      }
    None => ()
  }
  match matrix.surfaces.get(backend) {
    Some(m) =>
      match m.get(surface) {
        Some(e) => return Ok(e)
        None => ()
      }
    None => ()
  }
  Ok(default)
}

///|
/// Cross-check a parsed support matrix against the embedded registry:
/// - every declared surface must be inside the frozen surface enum;
/// - every overridden case id must exist in the registry (no dangling
///   entries);
/// - every registry case id must be resolvable through the moonbit backend
///   (coverage).
/// Any violation is Err.
pub fn check_matrix_registry(
  matrix : SupportMatrix,
  registry : RegistryTable,
) -> Result[Unit, String] {
  for s in matrix.declared_surfaces {
    let mut known = false
    for surface in suite_surfaces {
      if s == surface {
        known = true
        break
      }
    }
    if !known {
      return Err(
        "support matrix: declared surface '\{s}' is outside the frozen surface enum",
      )
    }
  }
  let registry_ids : Array[String] = []
  for id in registry.case_ids {
    match decompose_case_id(id) {
      Ok(_) => registry_ids.push(id)
      Err(e) => return Err("registry table case id: \{e}")
    }
  }
  for id in matrix.overridden_ids {
    if !contains_string(registry_ids, id) {
      return Err(
        "support matrix: case override '\{id}' has no matching registry entry (dangling matrix entry)",
      )
    }
  }
  for id in registry_ids {
    match matrix_entry_for(matrix, "moonbit", id) {
      Ok(_) => ()
      Err(e) => return Err(e)
    }
  }
  Ok(())
}

///|
/// Validate a generated registry table: frozen digest shape, case id shapes
/// and uniqueness, a parseable support matrix whose suiteVersion matches the
/// table's, and full matrix↔registry consistency.
pub fn validate_registry_table(
  registry : RegistryTable,
) -> Result[SupportMatrix, String] {
  if !valid_hex64(registry.suite_digest) {
    return Err(
      "registry table suiteDigest '\{registry.suite_digest}' must be 64 lowercase hex characters",
    )
  }
  let seen : Array[String] = []
  for id in registry.case_ids {
    if contains_string(seen, id) {
      return Err("registry table declares duplicate case id '\{id}'")
    }
    match decompose_case_id(id) {
      Ok(_) => seen.push(id)
      Err(e) => return Err("registry table case id: \{e}")
    }
  }
  let matrix = match parse_support_matrix(registry.matrix_json) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  if matrix.suite_version != registry.suite_version {
    return Err(
      "registry table suiteVersion '\{registry.suite_version}' does not match the support matrix suiteVersion '\{matrix.suite_version}'",
    )
  }
  match check_matrix_registry(matrix, registry) {
    Ok(_) => ()
    Err(e) => return Err(e)
  }
  Ok(matrix)
}

///|
/// Matrix-driven report generation: build the MoonBit backend's
/// nop-compat-report/1 report from the registry table, deriving every case's
/// status/reason/note from the support matrix (registry order preserved; one
/// 'run' step per case mirroring the case-level outcome). The table is
/// validated first — a violation is Err, never a silent pass.
pub fn report_from_registry(registry : RegistryTable) -> Result[Report, String] {
  let matrix = match validate_registry_table(registry) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let results : Array[CaseResult] = []
  for id in registry.case_ids {
    let entry = match matrix_entry_for(matrix, "moonbit", id) {
      Ok(e) => e
      Err(e) => return Err(e)
    }
    let step = match
      step_result("run", entry.status, entry.reason, entry.note) {
      Ok(s) => s
      Err(e) => return Err("case '\{id}' step: \{e}")
    }
    let case = match case_result(id, entry.status, entry.reason, None, [step]) {
      Ok(c) => c
      Err(e) => return Err(e)
    }
    results.push(case)
  }
  Ok(Report::{
    suite_version: registry.suite_version,
    suite_digest: registry.suite_digest,
    results,
  })
}
