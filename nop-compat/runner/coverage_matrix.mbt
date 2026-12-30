/// nop-compat runner — parity coverage matrix reconciliation (WI3,
/// parity-acceptance). Three-way join over `<surface>:<feature>`:
/// drivers[] ↔ active cases ↔ capability delivery states. Pure functions over
/// injected arrays; the real face runs over the EMBEDDED registry table (zero
/// host reads, embed doctrine). Same-layer style as the WI2 carrier guard:
/// every shortfall is a typed Err or a registered gap with a unique carrier —
/// never a silent pass.
///
/// Faces:
/// - `coverage_reconcile` / `coverage_reconcile_with`: the three-way matrix +
///   gap registration (zero-case driver contracts must carry a registered
///   carrier; case keys without a driver contract are rejected; per-key counts
///   must equal the pinned expectation; blocked capabilities are excluded from
///   the declared-supported set).
/// - `codechecks_reconcile`: codeChecks full-list dedup vs MoonBit-side
///   same-name symbols, per-name both-sides; misses are returned as gaps for
///   carrier registration.
/// - `baseline_lock_verify` / `baseline_lock_check_embedded`: the WI3 baseline
///   lock — the suite mirror's declared pin/digest against the recorded pin
///   constants (read-only mirror; the moving shared worktree HEAD is not the
///   lock face).

///|
/// One join row of the coverage matrix.
pub(all) struct CoverageRow {
  key : String
  driver_declared : Bool
  active_cases : Int32
  capability : String
  capability_delivered : Bool
  /// declared-supported = driver ∧ active cases ∧ capability delivered.
  declared_supported : Bool
  /// Registered carrier when the contract has zero active cases.
  gap_carrier : String?
}

///|
pub(all) struct CoverageMatrix {
  rows : Array[CoverageRow]
  /// Zero-case rows, in driver order (the registered gap set).
  gaps : Array[CoverageRow]
  case_count : Int32
  declared_supported_count : Int32
}

///|
/// Reconcile with explicit inputs (fixture-injectable for the guard tests).
/// `drivers` are `<surface>:<feature>` keys; `carriers` maps zero-case keys to
/// their unique registered carrier; `capabilities` is the delivery table;
/// `expected` pins the per-key active-case counts.
pub fn coverage_reconcile_with(
  drivers : Array[String],
  carriers : Array[(String, String)],
  capabilities : Array[CoverageCapability],
  expected : Array[(String, Int32)],
  case_ids : Array[String],
) -> Result[CoverageMatrix, String] {
  // Duplicate driver keys are a contract error.
  let driver_set : Map[String, Unit] = Map([])
  for k in drivers {
    if driver_set.contains(k) {
      return Err("coverage matrix: duplicate driver contract key '\{k}'")
    }
    driver_set.set(k, ())
  }
  // Carrier table (unique carrier per key).
  let carrier_map : Map[String, String] = Map([])
  for kv in carriers {
    let (k, c) = kv
    if carrier_map.contains(k) {
      return Err(
        "coverage matrix: zero-case key '\{k}' carries more than one carrier",
      )
    }
    carrier_map.set(k, c)
  }
  // Capability ownership: each driver key owned by exactly one capability.
  let owner_of : Map[String, CoverageCapability] = Map([])
  for cap in capabilities {
    for k in cap.keys {
      if owner_of.contains(k) {
        return Err(
          "coverage matrix: driver key '\{k}' is owned by capabilities '\{owner_of.get(k).unwrap().name}' and '\{cap.name}'",
        )
      }
      owner_of.set(k, cap)
    }
  }
  // Side B: active-case counts by join key; every case key must have a
  // declared driver contract (no orphan cases).
  let counts : Map[String, Int32] = Map([])
  let mut case_count = 0
  for id in case_ids {
    let key = match decompose_case_id(id) {
      Ok((surface, feature, _scenario)) => "\{surface}:\{feature}"
      Err(e) =>
        return Err("coverage matrix: case id '\{id}' is malformed: \{e}")
    }
    if !driver_set.contains(key) {
      return Err(
        "coverage matrix: case '\{id}' has no declared driver contract for key '\{key}'",
      )
    }
    counts.set(key, counts.get(key).unwrap_or(0) + 1)
    case_count += 1
  }
  // Expected-count table must cover exactly the driver keys.
  let expected_map : Map[String, Int32] = Map([])
  for kv in expected {
    let (k, n) = kv
    if !driver_set.contains(k) {
      return Err(
        "coverage matrix: expected count key '\{k}' is not a declared driver contract",
      )
    }
    if expected_map.contains(k) {
      return Err("coverage matrix: duplicate expected count for '\{k}'")
    }
    expected_map.set(k, n)
  }
  if expected_map.length() != driver_set.length() {
    return Err(
      "coverage matrix: expected-count table has \{expected_map.length()} entries for \{driver_set.length()} driver contracts",
    )
  }
  // Join rows in driver order.
  let rows : Array[CoverageRow] = []
  let gaps : Array[CoverageRow] = []
  let mut declared_supported_count = 0
  for k in drivers {
    let active = counts.get(k).unwrap_or(0)
    let cap = match owner_of.get(k) {
      Some(c) => c
      None =>
        return Err(
          "coverage matrix: driver key '\{k}' is owned by no capability row",
        )
    }
    let carrier : String? = if active == 0 {
      match carrier_map.get(k) {
        Some(c) => Some(c)
        None =>
          return Err(
            "coverage matrix: driver contract '\{k}' has zero active cases and no registered gap carrier",
          )
      }
    } else {
      None
    }
    let supported = active > 0 && cap.delivered
    if supported {
      declared_supported_count += 1
    }
    let row = CoverageRow::{
      key: k,
      driver_declared: true,
      active_cases: active,
      capability: cap.name,
      capability_delivered: cap.delivered,
      declared_supported: supported,
      gap_carrier: carrier,
    }
    if active == 0 {
      gaps.push(row)
    }
    rows.push(row)
  }
  // Pinned counts must hold on every key.
  for kv in expected {
    let (k, n) = kv
    let actual = counts.get(k).unwrap_or(0)
    if actual != n {
      return Err(
        "coverage matrix: key '\{k}' has \{actual} active cases, pinned expectation is \{n}",
      )
    }
  }
  Ok(CoverageMatrix::{ rows, gaps, case_count, declared_supported_count, })
}

///|
/// The real WI3 face: reconcile the declared contracts and the pinned
/// per-key expectations against the EMBEDDED registry's active case ids.
pub fn coverage_reconcile() -> Result[CoverageMatrix, String] {
  coverage_reconcile_with(
    coverage_driver_keys(),
    coverage_zero_case_carriers(),
    coverage_capability_rows(),
    coverage_expected_counts(),
    embed_registry_table().case_ids,
  )
}

///|
/// Pinned per-key active-case counts (cold-start enumeration over the frozen
/// v1.1.0 mirror; guard-tested against the embedded registry).
pub fn coverage_expected_counts() -> Array[(String, Int32)] {
  [
    ("cli:db-migration", 173),
    ("cli:convert", 4),
    ("config:bootstrap", 4),
    ("dsl:api-model", 1),
    ("dsl:orm", 1),
    ("dsl:xdef", 5),
    ("dsl:xdsl", 5),
    ("dsl:xlang", 2),
    ("dsl:xmeta", 2),
    ("dsl:xpl", 4),
    ("dsl:xt", 4),
    ("graphql:Query", 8),
    ("http:REST", 9),
    ("rpc:jsonrpc", 5),
    ("storage:entity-storage", 5),
  ]
}

///|
/// codeChecks both-sides reconciliation: each declared id must have a
/// MoonBit-side same-name symbol and vice versa (symmetric, per-name).
/// Returns the miss list as (name, direction) with direction
/// `declared-unimplemented` / `implemented-undeclared`; callers register each
/// miss as a gap with its carrier. Duplicate names on either side are a
/// contract error, never a silent pass.
pub fn codechecks_reconcile(
  declared : Array[String],
  implemented : Array[String],
) -> Result[Array[(String, String)], String] {
  let declared_set : Map[String, Unit] = Map([])
  for n in declared {
    if declared_set.contains(n) {
      return Err("codechecks: duplicate declared id '\{n}'")
    }
    declared_set.set(n, ())
  }
  let impl_set : Map[String, Unit] = Map([])
  for n in implemented {
    if impl_set.contains(n) {
      return Err("codechecks: duplicate implemented id '\{n}'")
    }
    impl_set.set(n, ())
  }
  let misses : Array[(String, String)] = []
  for n in declared {
    if !impl_set.contains(n) {
      misses.push((n, "declared-unimplemented"))
    }
  }
  for n in implemented {
    if !declared_set.contains(n) {
      misses.push((n, "implemented-undeclared"))
    }
  }
  Ok(misses)
}

///|
/// Baseline lock: the mirror's declared pin/digest must equal the recorded
/// constants (exact string equality; the embedded declaration sources are
/// shape-guarded at their own parse layers).
pub fn baseline_lock_verify(
  declared_pin : String,
  declared_digest : String,
) -> Result[Unit, String] {
  let lock = baseline_lock_record()
  if declared_pin != lock.pinned_commit {
    return Err(
      "baseline lock: declared pin '\{declared_pin}' != recorded pin '\{lock.pinned_commit}'",
    )
  }
  if declared_digest != lock.suite_digest {
    return Err(
      "baseline lock: declared suite digest '\{declared_digest}' != recorded digest '\{lock.suite_digest}'",
    )
  }
  Ok(())
}

///|
/// The real lock face: the suite mirror's OWN declared values — the embedded
/// registry's `suite_digest` and the dialect matrix's `pinnedCommit` — against
/// the recorded pin constants. The read-only mirror is never rewritten; the
/// moving shared Nop worktree HEAD is not the lock face.
pub fn baseline_lock_check_embedded() -> Result[Unit, String] {
  let lock = baseline_lock_record()
  let digest = embed_registry_table().suite_digest
  if digest != lock.suite_digest {
    return Err(
      "baseline lock: embedded registry digest '\{digest}' != recorded digest",
    )
  }
  let matrix = match parse_dialect_matrix(dialect_matrix_text()) {
    Ok(m) => m
    Err(e) => return Err("baseline lock: dialect matrix parse failed: \{e}")
  }
  if matrix.pinned_commit != lock.pinned_commit {
    return Err(
      "baseline lock: dialect matrix pinnedCommit '\{matrix.pinned_commit}' != recorded pin '\{lock.pinned_commit}'",
    )
  }
  Ok(())
}
