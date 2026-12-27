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
/// for not-run) and a human-readable note (capability note or evidence note).
pub(all) struct MatrixEntry {
  status : Status
  reason : Reason?
  note : String?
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
/// Parse one matrix cell object ({status, reason?, note?}). Statuses are the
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
  for key in obj.keys() {
    if key != "status" && key != "reason" && key != "note" {
      return Err(
        "\{where_}: unknown key '\{key}' (allowed: status, reason, note)",
      )
    }
  }
  Ok(MatrixEntry::{ status, reason, note, })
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
