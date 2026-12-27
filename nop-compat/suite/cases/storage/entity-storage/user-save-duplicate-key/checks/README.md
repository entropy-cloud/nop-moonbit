# storage:entity-storage#user-save-duplicate-key

- Authenticated 3-step ordered case (save → save-same → cleanup-delete) on the real NopAuthUser endpoints (dev/H2 boot, nop/123 login; commit + jar sha pinned in record-meta).
- Step 2 re-saves the same key and pins the exact duplicate-key error `nop.err.biz.entity-with-same-key-already-exists`; step 3 deletes the row created by step 1 so the case leaves no residue in the shared boot.
- userId/id/createTime/updateTime are per-boot unstable: excluded via profile.excludePointers on both sides (WI9-regression precedent); the created row's id is threaded through steps via step bindings (in-memory, never written into the corpus).
