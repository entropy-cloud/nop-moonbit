/// nop-compat runner core — dialect capability matrix (WI1, db-schema-compat).
///
/// Parse + validate the pinned 21-entry dialect adjudication carried by
/// `dialect_matrix_text()` (dialect_matrix_data.mbt). The record shape is the
/// plan-pinned `{ name, kind, carrier, status, notRun?, extends, capabilityBits,
/// declaredBits, deadFlags, sourceFile }`; every field is derived verbatim from
/// the pinned Nop commit's `.dialect.xml` files (18 production + 3 test mixins),
/// so the matrix is the runner-side reconciliation face against both the pinned
/// file sets and the frozen `dialectRegistry` inventory snapshot — the suite
/// mirror itself is never hand-edited. Parse invariants mirror the
/// support-matrix discipline: frozen vocabularies, carrier uniqueness,
/// deterministic order, no dangling `x:extends` references.

///|
/// Adjudication status per dialect entry: `support` (evidence-carried, no
/// not-run reason allowed) vs `not-run` (mandatory reason from the frozen
/// enum). This is a declaration vocabulary, distinct from the case-report
/// `Status` in report.mbt.
#derive(Eq, Debug)
pub(all) enum DialectStatus {
  DialectSupport
  DialectNotRun
}

///|
pub fn dialect_status_to_string(s : DialectStatus) -> String {
  match s {
    DialectSupport => "support"
    DialectNotRun => "not-run"
  }
}

///|
pub(all) struct DialectMatrixEntry {
  /// File stem — unique key, 1:1 with the pinned `.dialect.xml` file set.
  name : String
  /// Frozen inventory kind: real-db | default-base | special-store |
  /// reverse-helper | capability-mixin.
  kind : String
  /// Unique carrier id (the one future registration that will move the row,
  /// e.g. `wi2-ddl-face:<name>`; es is pinned `out-of-ddl-scope:es`).
  carrier : String
  status : DialectStatus
  /// Mandatory for not-run (host-unavailable | unsupported-backend |
  /// missing-capability); forbidden for support.
  not_run : String?
  /// Resolved `x:extends` parent stems, in declaration order (the mixin
  /// column: geo-support / window-expr-support / test-* mixins appear here).
  extends : Array[String]
  /// Effective capability bits after linear `x:extends` merge (file's own
  /// `<features>` attributes override parents).
  capability_bits : Map[String, String]
  /// Bits declared directly in this file (the "declared by file" column that
  /// makes inherited-vs-own composition traceable).
  declared_bits : Map[String, String]
  /// Functions explicitly removed in this file via `x:override="remove"`.
  dead_flags : Array[String]
  /// Repo-relative `.dialect.xml` path at the pinned commit.
  source_file : String
}

///|
pub(all) struct DialectMatrix {
  pinned_commit : String
  production_dir : String
  test_dir : String
  selector_dir : String
  entries : Array[DialectMatrixEntry]
}

///|
let dialect_kind_error : String = "must be one of real-db | default-base | special-store | reverse-helper | capability-mixin"

///|
/// ISS-0045 形 pin：40 位小写十六进制 git commit SHA（非 64 位 digest）。
fn valid_commit_pin(s : String) -> Bool {
  if s.length() != 40 {
    return false
  }
  for i in 0..<s.length() {
    let ok = match s.get_char(i) {
      Some(c) => (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f')
      None => false
    }
    if !ok {
      return false
    }
  }
  true
}

///|
fn parse_dialect_kind(where_ : String, s : String) -> Result[String, String] {
  match s {
    "real-db"
    | "default-base"
    | "special-store"
    | "reverse-helper"
    | "capability-mixin" => Ok(s)
    _ => Err("\{where_}: 'kind' \{dialect_kind_error}, found '\{s}'")
  }
}

///|
fn parse_dialect_not_run_reason(
  where_ : String,
  s : String,
) -> Result[String, String] {
  match s {
    "host-unavailable" | "unsupported-backend" | "missing-capability" => Ok(s)
    _ =>
      Err(
        "\{where_}: 'notRun' must be one of host-unavailable | unsupported-backend | missing-capability, found '\{s}'",
      )
  }
}

///|
fn parse_dialect_string_map(
  where_ : String,
  v : Json,
) -> Result[Map[String, String], String] {
  let obj = match as_obj(where_, v) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let out : Map[String, String] = Map([])
  for k, item in obj {
    match item {
      Json::String(s) => out.set(k, s)
      _ => return Err("\{where_}.\{k}: must be a string")
    }
  }
  Ok(out)
}

///|
fn parse_dialect_string_array(
  where_ : String,
  v : Json,
) -> Result[Array[String], String] {
  match v {
    Json::Array(items) => {
      let out : Array[String] = []
      for item in items {
        match item {
          Json::String(s) => out.push(s)
          _ => return Err("\{where_}: must contain only strings")
        }
      }
      Ok(out)
    }
    _ => Err("\{where_}: must be an array")
  }
}

///|
fn parse_dialect_entry(
  where_ : String,
  v : Json,
) -> Result[DialectMatrixEntry, String] {
  let obj = match as_obj(where_, v) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let name = match obj.get("name") {
    Some(Json::String(s)) => s
    _ => return Err("\{where_}: missing 'name' string")
  }
  let kind = match obj.get("kind") {
    Some(Json::String(s)) =>
      match parse_dialect_kind("\{where_}.\{name}", s) {
        Ok(k) => k
        Err(e) => return Err(e)
      }
    _ => return Err("\{where_}.\{name}: missing 'kind' string")
  }
  let carrier = match obj.get("carrier") {
    Some(Json::String(s)) => s
    _ => return Err("\{where_}.\{name}: missing 'carrier' string")
  }
  let status_text = match obj.get("status") {
    Some(Json::String(s)) => s
    _ => return Err("\{where_}.\{name}: missing 'status' string")
  }
  let status = match status_text {
    "support" => DialectSupport
    "not-run" => DialectNotRun
    _ =>
      return Err(
        "\{where_}.\{name}: 'status' must be support | not-run, found '\{status_text}'",
      )
  }
  let not_run : String? = match obj.get("notRun") {
    Some(Json::String(s)) =>
      match parse_dialect_not_run_reason("\{where_}.\{name}", s) {
        Ok(r) => Some(r)
        Err(e) => return Err(e)
      }
    Some(_) => return Err("\{where_}.\{name}: 'notRun' must be a string")
    None => None
  }
  // support must not carry a reason; not-run must carry one (same discipline
  // as the support-matrix entry vocabulary).
  match (status, not_run) {
    (DialectSupport, Some(_)) =>
      return Err("\{where_}.\{name}: 'support' must not carry 'notRun'")
    (DialectNotRun, None) =>
      return Err("\{where_}.\{name}: 'not-run' requires 'notRun'")
    _ => ()
  }
  let extends = match obj.get("extends") {
    Some(v) =>
      match parse_dialect_string_array("\{where_}.\{name}.extends", v) {
        Ok(a) => a
        Err(e) => return Err(e)
      }
    None => return Err("\{where_}.\{name}: missing 'extends' array")
  }
  let capability_bits = match obj.get("capabilityBits") {
    Some(v) =>
      match parse_dialect_string_map("\{where_}.\{name}.capabilityBits", v) {
        Ok(m) => m
        Err(e) => return Err(e)
      }
    None => return Err("\{where_}.\{name}: missing 'capabilityBits' object")
  }
  let declared_bits = match obj.get("declaredBits") {
    Some(v) =>
      match parse_dialect_string_map("\{where_}.\{name}.declaredBits", v) {
        Ok(m) => m
        Err(e) => return Err(e)
      }
    None => return Err("\{where_}.\{name}: missing 'declaredBits' object")
  }
  let dead_flags = match obj.get("deadFlags") {
    Some(v) =>
      match parse_dialect_string_array("\{where_}.\{name}.deadFlags", v) {
        Ok(a) => a
        Err(e) => return Err(e)
      }
    None => return Err("\{where_}.\{name}: missing 'deadFlags' array")
  }
  let source_file = match obj.get("sourceFile") {
    Some(Json::String(s)) => s
    _ => return Err("\{where_}.\{name}: missing 'sourceFile' string")
  }
  Ok(DialectMatrixEntry::{
    name,
    kind,
    carrier,
    status,
    not_run,
    extends,
    capability_bits,
    declared_bits,
    dead_flags,
    source_file,
  })
}

///|
/// Parse and validate the dialect matrix text. Any violation is a typed Err —
/// callers turn it into a runner error, never a silent pass.
pub fn parse_dialect_matrix(text : String) -> Result[DialectMatrix, String] {
  let root : Json = @json.parse(text, preserve_number_repr=true) catch {
    e => return Err("dialect matrix: invalid JSON (\{e})")
  }
  let obj = match as_obj("dialect matrix", root) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  match obj.get("schema") {
    Some(Json::String("nop-compat-dialect-matrix/1")) => ()
    Some(Json::String(other)) =>
      return Err(
        "dialect matrix: schema must be \"nop-compat-dialect-matrix/1\", found '\{other}'",
      )
    _ => return Err("dialect matrix: missing 'schema' string")
  }
  let pinned_commit = match obj.get("pinnedCommit") {
    Some(Json::String(s)) => s
    _ => return Err("dialect matrix: missing 'pinnedCommit' string")
  }
  if !valid_commit_pin(pinned_commit) {
    return Err("dialect matrix: 'pinnedCommit' must be 40 lowercase hex chars")
  }
  let production_dir = match obj.get("productionDir") {
    Some(Json::String(s)) => s
    _ => return Err("dialect matrix: missing 'productionDir' string")
  }
  let test_dir = match obj.get("testDir") {
    Some(Json::String(s)) => s
    _ => return Err("dialect matrix: missing 'testDir' string")
  }
  let selector_dir = match obj.get("selectorDir") {
    Some(Json::String(s)) => s
    _ => return Err("dialect matrix: missing 'selectorDir' string")
  }
  let items = match obj.get("entries") {
    Some(Json::Array(items)) => items
    _ => return Err("dialect matrix: missing 'entries' array")
  }
  if items.length() == 0 {
    return Err("dialect matrix: 'entries' must not be empty")
  }
  let entries : Array[DialectMatrixEntry] = []
  for i, item in items {
    match parse_dialect_entry("dialect matrix.entries[\{i}]", item) {
      Ok(e) => entries.push(e)
      Err(e) => return Err(e)
    }
  }
  // Deterministic generator order: names strictly ascending (codepoint-lex).
  for i in 1..<entries.length() {
    if !lex_less(entries[i - 1].name, entries[i].name) {
      return Err(
        "dialect matrix: entries must be in lexicographic name order ('\{entries[i - 1].name}' >= '\{entries[i].name}')",
      )
    }
  }
  let names : Map[String, Unit] = Map([])
  let carriers : Map[String, Unit] = Map([])
  for e in entries {
    if names.contains(e.name) {
      return Err("dialect matrix: duplicate entry name '\{e.name}'")
    }
    names.set(e.name, ())
    if carriers.contains(e.carrier) {
      return Err(
        "dialect matrix: duplicate carrier '\{e.carrier}' (entry '\{e.name}')",
      )
    }
    carriers.set(e.carrier, ())
  }
  // Real-db rows are pinned not-run(host-unavailable) until a live-host WI
  // flips them; every other kind is an evidence/support row without a reason.
  for e in entries {
    match (e.kind, e.status) {
      ("real-db", DialectNotRun) =>
        match e.not_run {
          Some("host-unavailable") => ()
          Some(other) =>
            return Err(
              "dialect matrix.\{e.name}: real-db not-run reason must be host-unavailable, found '\{other}'",
            )
          None => return Err("dialect matrix.\{e.name}: missing notRun")
        }
      ("real-db", DialectSupport) =>
        return Err(
          "dialect matrix.\{e.name}: real-db rows are not-run(host-unavailable) in WI1",
        )
      (_, DialectNotRun) =>
        return Err(
          "dialect matrix.\{e.name}: kind '\{e.kind}' must declare support",
        )
      (_, DialectSupport) => ()
    }
  }
  // No dangling x:extends references: every parent stem must be a matrix
  // entry itself (the mixin column reconciles with the file set).
  for e in entries {
    for p in e.extends {
      if !names.contains(p) {
        return Err(
          "dialect matrix.\{e.name}: extends target '\{p}' is not a matrix entry",
        )
      }
    }
  }
  Ok(DialectMatrix::{
    pinned_commit,
    production_dir,
    test_dir,
    selector_dir,
    entries,
  })
}
