// MoonBit module manifest for nop-dao.
name = "entropy-cloud/nop-dao"

version = "0.1.0"

readme = "README.mbt.md"

repository = ""

license = "MIT"

keywords = [ "nop" ]

description = "Persistence boundary for the nop platform port: minimal Driver trait (execute + transaction triple), MockDriver, with_tx scope and explicit dirty-tracking Session (INV-S2 projection). WI3: version optimistic-lock conflict projection, pure-logic cascade save/delete dispatch order + orphan handling, and dirty-check minimal update set (UPDATE only changed columns). WI4: transaction-boundary semantics projection in src/txn (TxTemplate propagation REQUIRED/REQUIRES_NEW suspend-resume/group join, transaction listeners afterCommit/afterRollback ordering, @Tx + mutation default-transaction interceptor faces, @SingleSession session reuse, read-only routing fail-safe with replica cooldown) over injected closures with event-order assertions. WI5: multi-tenant semantics projection in src/tenant (context fill + auto-filter injection + temporary switch/bypass + cross-tenant fail-closed protection + per-tenant cache/VFS isolation), logical-delete projection in src/logical_delete (onSave flag/version init, delete->UPDATE conversion with newDeleteVersion, query flag filter, orm_disableLogicalDelete bypass + compileSql disable face), and shard runtime projection in src/shard (MissingShardPolicy FAIL fail-fast ERR_ORM_SHARD_CONDITION_MISSING, Fanout/ForcedShardSelector wiring the WI2 nop-orm-model shard-table fallback face)."

preferred_target = "wasm"

source = "src"

import {
  "entropy-cloud/nop-core@0.1.0",
  "entropy-cloud/nop-cache@0.1.0",
  "entropy-cloud/nop-eql@0.1.0",
  "entropy-cloud/nop-orm-model@0.1.0",
}
