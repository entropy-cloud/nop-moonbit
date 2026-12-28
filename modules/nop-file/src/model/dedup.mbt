// Dedup key face — PendingDedupCleanup pure decisions (Closed Adjudication
// (b)): upstream DaoResourceFileStore W-01 two-phase delayed cleanup
// L282-380. Scheduling (executor), refcount query (ormTemplate session) and
// physical delete (resourceStore) = host; this face carries only the pure
// decision semantics. fileHash is NOT involved: upstream has no
// hash->fileId index — dedup key = originFileId reference sharing.

///|
/// Upstream DEDUP_CLEANUP_GRACE_MILLIS = 600_000 (10min): physical delete is
/// postponed past this interval so concurrent copy commits (shared
/// originFileId/filePath) are seen by the re-verify.
pub const DEDUP_CLEANUP_GRACE_MILLIS : Int64 = 600000L

///|
/// Upstream DEDUP_CLEANUP_MAX_ATTEMPTS = 3: physical-delete failure retries
/// step by the same grace interval; exhaustion emits the structured give-up
/// log upstream (host logging face).
pub const DEDUP_CLEANUP_MAX_ATTEMPTS : Int32 = 3

///|
/// Upstream PendingDedupCleanup projection (filePath + originFileId +
/// attempts counter; registered_at_ms carries the host scheduler's
/// registration instant — upstream is the executor schedule delay).
pub(all) struct PendingDedupCleanup {
  file_path : String
  origin_file_id : String
  mut attempts : Int32
  registered_at_ms : Int64
}

///|
pub fn PendingDedupCleanup::default(
  file_path : String,
  origin_file_id : String,
  registered_at_ms : Int64,
) -> PendingDedupCleanup {
  { file_path, origin_file_id, attempts: 0, registered_at_ms, }
}

///|
/// Pure decision outcomes of one re-verify pass (upstream runDedupCleanup +
/// retryOrGiveUpDedupCleanup branch shapes):
///   Cancelled — refcount > 0: a concurrent copy committed (or the delete
///     transaction rolled back), physical delete is cancelled;
///   Deleted   — refcount == 0 and the physical delete succeeded;
///   Retry     — refcount == 0, delete failed/inconclusive, attempts not yet
///     exhausted: reschedule after one grace interval;
///   GiveUp    — refcount == 0, delete failed, attempts exhausted (upstream
///     structured give-up WARN; entry removed).
#derive(Eq, Debug)
pub(all) enum DedupDecision {
  Cancelled
  Deleted
  Retry
  GiveUp
}

///|
/// Pure decision: one re-verify pass at now_ms. Mutates the entry's attempts
/// counter exactly like upstream retryOrGiveUpDedupCleanup (attempts++ then
/// >= MAX check). deleted_ok = the host physical delete attempt outcome
/// (true = resource gone); ref_count = the host-originFileId countByQuery
/// result re-verified in a fresh session (concurrent copy commits are
/// visible — the whole point of the grace interval).
pub fn refcount_reverify(
  entry : PendingDedupCleanup,
  ref_count : Int64,
  deleted_ok : Bool,
  now_ms : Int64,
) -> DedupDecision {
  // called before the grace interval elapsed = the scheduler face rescheduling
  // (upstream would not run the re-verify early; same Retry reschedule shape)
  if !grace_expired(entry, now_ms) {
    return Retry
  }
  if ref_count > 0L {
    return Cancelled
  }
  if deleted_ok {
    return Deleted
  }
  entry.attempts = entry.attempts + 1
  if entry.attempts >= DEDUP_CLEANUP_MAX_ATTEMPTS {
    GiveUp
  } else {
    Retry
  }
}

///|
/// Grace predicate: is now_ms at/after the registration + one grace
/// interval (upstream scheduler fires runDedupCleanup at registered_at +
/// DEDUP_CLEANUP_GRACE_MILLIS). Re-registration on the same filePath is
/// idempotent upstream (putIfAbsent — first registration wins, host map
/// face).
pub fn grace_expired(entry : PendingDedupCleanup, now_ms : Int64) -> Bool {
  now_ms >= entry.registered_at_ms + DEDUP_CLEANUP_GRACE_MILLIS
}
