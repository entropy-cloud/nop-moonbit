# storage:entity-storage#user-crud-ordered

- Ordered steps WITHIN this case, executed sequentially on a single boot: save -> get -> update -> get-after-update -> delete -> get-after-delete. No cross-case write ordering exists; each verify run boots a fresh dev/H2 server (in-memory H2 re-seeds per boot), so the case's created row never leaks between runs.
- `profile.excludePointers`: `id`/`userId`/`openId` are server-generated per run (save returns a fresh hex id; openId regenerates); `createTime`/`updateTime` carry the boot clock; `/body/msg` on the final step embeds the generated entity id inside the unknown-entity message. All excluded on BOTH sides at capture/compare; the business semantics stay pinned by assertions (userName, nickName progression, version 0->1, delete true, final `nop.err.dao.unknown-entity`).
- Cleanup is part of the sequence (delete step), so a case run leaves no rows behind on its boot.
- The fixed credentials are the %dev seed (nop/123) via the runtime-only `profile.login` binding; no token ever enters corpus files.
