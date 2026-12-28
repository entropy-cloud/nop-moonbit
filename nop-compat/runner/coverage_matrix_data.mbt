/// nop-compat runner — parity coverage matrix data (WI3, parity-acceptance).
///
/// Derived face (WI1 dialect-matrix precedent): this file is the single
/// carrier of the WI3 three-way reconciliation inputs, pinned to the frozen
/// suite mirror v1.0.0 (digest `bbd87ae8…3f999`) at the recorded Nop pin
/// `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`:
/// - Side A: the 14 driver contracts declared by `suite.json` `drivers`
///   (`<surface>:<feature>` keys, suite.json order, cold-start re-counted).
/// - Side B: active case ids come from the EMBEDDED registry table at runtime
///   (`embed_registry_table().case_ids`, 220 ids) — never re-listed here.
/// - Side C: capability-roadmap delivery states reduced to driver keys
///   (today: dsl / db-schema / engine / model / orm / service-runtime
///   delivered + parity WI1/WI2 delivered; nop-api-compat WI1 blocked → its
///   keys are excluded from the declared-supported set).
/// The suite corpus is a read-only mirror; nothing here edits it. The guard
/// tests in coverage_matrix_tests.mbt re-verify every invariant.
///
/// ORM note (no double registration): the orm capability is today
/// inventory-backed only (162 `_vfs` orm.xml files via
/// `suite/inventories/nop-builtin-models.json`) with zero active `dsl:orm`
/// cases — that shortfall merges into the single `dsl:orm` gap row; it is
/// recorded as evidence on that row, never as a second gap.

///|
/// Side A: the 14 declared driver-contract keys, suite.json order.
pub fn coverage_driver_keys() -> Array[String] {
  [
    "dsl:xdef", "dsl:xdsl", "dsl:xmeta", "dsl:xlang", "dsl:xpl", "dsl:orm", "dsl:api-model",
    "config:bootstrap", "graphql:Query", "http:REST", "rpc:jsonrpc", "cli:convert",
    "cli:db-migration", "storage:entity-storage",
  ]
}

///|
/// Side C: capability delivery rows reduced to driver keys. `delivered`
/// mirrors each capability roadmap's accepted state at execution time
/// (2026-12-29); a blocked capability (api) keeps its keys but is excluded
/// from the declared-supported set. `keys` lists exactly the driver-contract
/// keys the capability owns; facilities rows (parity WI1/WI2) own no keys.
pub(all) struct CoverageCapability {
  name : String
  delivered : Bool
  keys : Array[String]
}

///|
pub fn coverage_capability_rows() -> Array[CoverageCapability] {
  [
    // dsl runtime capability delivered; the xlang evaluation demand list is
    // carried by parity WI4 (zero active cases → gap row, not a block here).
    CoverageCapability::{
      name: "dsl",
      delivered: true,
      keys: ["dsl:xdef", "dsl:xdsl", "dsl:xmeta", "dsl:xlang", "dsl:xpl"],
    },
    CoverageCapability::{
      name: "db-schema",
      delivered: true,
      keys: ["cli:db-migration"],
    },
    // engine faces (rules/workflow/task/schedule/stream) have no driver
    // contract keys today; their contracts land Nop-side via parity WI6.
    CoverageCapability::{ name: "engine", delivered: true, keys: [], },
    // model faces have no driver contract keys today; parity WI4 carries the
    // model-face demand list (dsl:orm / dsl:api-model / dsl:xbiz).
    CoverageCapability::{ name: "model", delivered: true, keys: [], },
    CoverageCapability::{
      name: "orm",
      delivered: true,
      keys: ["dsl:orm", "storage:entity-storage"],
    },
    CoverageCapability::{
      name: "service-runtime",
      delivered: true,
      keys: [
        "http:REST", "graphql:Query", "rpc:jsonrpc", "config:bootstrap", "cli:convert",
      ],
    },
    // nop-api-compat WI1 blocked: keys stay owned but never declared-supported.
    CoverageCapability::{
      name: "api",
      delivered: false,
      keys: ["dsl:api-model"],
    },
    // parity facilities themselves (runner-side, no case keys).
    CoverageCapability::{ name: "parity-wi1", delivered: true, keys: [], },
    CoverageCapability::{ name: "parity-wi2", delivered: true, keys: [], },
  ]
}

///|
/// Gap registration: every driver contract with zero active cases must appear
/// here with its UNIQUE carrier. Cold-start enumeration (executor, pinned
/// mirror): exactly `dsl:orm`, `dsl:api-model`, `dsl:xlang` — all carried by
/// parity WI4 (roadmap M2 WI4 line). An unlisted zero-case contract is a
/// reconciliation Err, never a silent pass.
pub fn coverage_zero_case_carriers() -> Array[(String, String)] {
  [
    ("dsl:api-model", "parity-wi4"),
    ("dsl:orm", "parity-wi4"),
    ("dsl:xlang", "parity-wi4"),
  ]
}

///|
/// The `/px/` face is blocked on the nop-api-compat WI9 host and is recorded
/// via parity WI5 — a deferred face, never a pass and never a key of the
/// three-way join.
pub fn coverage_px_face_carrier() -> String {
  "parity-wi5/nop-api-compat-wi9"
}

///|
/// codeChecks full-list face: the deduplicated codeCheck ids enumerated over
/// all 220 active cases. Cold-start enumeration (executor, 2026-12-29): every
/// `codeChecks` array in `cases/**/case.json` is empty, so the deduplicated
/// list is empty and the both-sides per-name check is vacuously complete
/// (zero misses). The MoonBit-side same-name symbol list mirrors it; a future
/// non-empty corpus must grow BOTH lists in lockstep through
/// `codechecks_reconcile`.
pub fn codechecks_declared_ids() -> Array[String] {
  []
}

///|
/// MoonBit-side same-name implementation symbols for the declared codeCheck
/// ids (mirror of `codechecks_declared_ids`; empty today for the same reason).
pub fn codechecks_implemented_ids() -> Array[String] {
  []
}

///|
/// Baseline lock (WI3): the recorded pin + digest constants of the frozen
/// suite mirror. The lock face compares the mirror's OWN declared values
/// (embedded registry digest, dialect-matrix pinnedCommit) against these
/// recorded constants — the read-only mirror is never rewritten, and the
/// moving shared Nop worktree HEAD is not the lock face.
pub(all) struct BaselineLock {
  pinned_commit : String
  suite_digest : String
}

///|
pub fn baseline_lock_record() -> BaselineLock {
  BaselineLock::{
    pinned_commit: "5b0e96ca2489a6df411fd9bd87d782e1d67149e2",
    suite_digest: "bbd87ae8b111e5fc68de34d1dc7ef9eabc623e5d213f003d21172211e373f999",
  }
}
