---
status: active
mission: nop-first-batch
work-item: M6-WI18
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, age-docs, plan-check]
---

# 2026-12-27-0215-wi18-example-import-switch-plan 示例/原型切换正式 module import 并移除重复本地实现

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M6-WI18；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 注（示例错误类型与保留口径）、§7（抽取清单与依赖实测表）；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4.3（跨 module import 写法）
> Related: WI4–WI17（10 个发布 module 全部就位，deps 全绿）；WI19（跨模块一致性复核，下一项）；WI20-23（审核环）

## Current Baseline

- `examples/web/graphql_exec/`：本地 `querydoc/validate/registry/exec.mbt` 与 `modules/nop-graphql-exec/src/` 同名文件**逐字节相同**（WI16 审计证实）；`adapter.mbt` 通用函数与 `db.mbt` 连接助手已进 `modules/nop-postgres/src/{adapter,connection}.mbt`（WI17 合并版，语义同型：错误类型改 `PgAdapterError`、配置去演示常量）。示例仍带 7 测试（4 离线 + 3 live）——示例离线 4 测试与 module 的 7 个离线测试覆盖面重复（module 侧为重构后新写版本）。
- `examples/web/pg_crud/`：`db.mbt` 连接助手与 `sqldesc_demo.mbt` 的 `box_value`/`qmarks_to_dollars`/`unbox_to_value` 已被 nop-postgres 收编/取代（WI17）；示例仍带 9 个 live 测试与演示函数 `build_select`/`sqldesc_read_demo`。
- `examples/web/graphql_schema/`：7 个 .mbt 与 `modules/nop-graphql-schema/src/` **逐字节相同**（本轮 cmp 证实），`moon.pkg` 零 import——纯重复快照；`docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md` 等指南按行号引用它作证据。
- `examples/prototypes/`：`eql_subset` 与 `state_machine` 的 `moon.pkg` 仍 import 本地 `value_and_errors`（别名 `@vae`）；其余原型零 nop import；全部为 porting-difficulties 证据快照，`docs/moonbit-guide/07-porting-difficulties/` 与多份指南按文件+行号引用（按文件计数 169 份 docs 含 `examples/` 引用（其中 104 份含 `examples/prototypes`））。
- 根 module `entropy-cloud/nop-moonbit`（不发布）的 `moon.mod` 目前未声明任何 `entropy-cloud/nop-*` import；workspace 内成员依赖按 §4.3 解析（workspace 本地源码，`@version` 被忽略）。
- 全树门禁基线 WI17 后：wasm 510 / js 469 / wasm-gc 463+4 / native 513+2；live 测试 12 个（`NOP_PG_LIVE_TESTS` 门控，project-context 口径）。

## Goals

### 切换与移除（examples/web）

- `graphql_exec`：删除本地 `querydoc.mbt`/`validate.mbt`/`registry.mbt`/`exec.mbt`（与 module 逐字节同）与 `adapter.mbt` 通用部分、`db.mbt` 连接助手通用部分；`moon.pkg` import 改 `entropy-cloud/nop-graphql-exec`、`entropy-cloud/nop-postgres`、`entropy-cloud/nop-graphql-schema`、`entropy-cloud/nop-core/value`（别名 `@vae`）、`entropy-cloud/nop-eql`（别名 `@eql`，users.mbt 构造 `@eql.Select` 面）+ 既有 postgres/async 外部依赖；`users.mbt`/live 测试保留，调用点改发布函数与 `PgAdapterError`（示例自有 `GqlExecError` 按 §2 注仅保留示例面所需，调用处转为 `PgAdapterError` 的地方如实改）；4 个离线测试**从示例移除**（module 侧已新写同面离线覆盖 7 个：4 个同名测试改同步 test+内联 fixture、另新写 3 个负例；示例侧不再需要），3 个 live 测试保留并改为调用发布面。
- `pg_crud`：`db.mbt` 连接助手与 `sqldesc_demo.mbt` 通用函数删除，改 import `entropy-cloud/nop-postgres`（`parse_pg_url`/`pool_config`/`client_config`/`with_pool`/`with_client`/`box_value`/`rewrite_placeholders` 等）+ `entropy-cloud/nop-core/value`（别名 `@vae`）与 `entropy-cloud/nop-eql`（别名 `@eql`，`build_select` 返回 `@eql.Select`、live 测试用 `@vae.Dec`）；示例自有 `PgCrudError` 与演示常量（`DEFAULT_PG_URL`、`PG_CRUD_URL` env）按 §2 注保留在示例面（示例不是发布 API）；9 个 live 测试保留改调用发布面；`build_select`/`sqldesc_read_demo` 演示函数保留。**适配细则**：`qmarks_to_dollars` 调用点 → 发布 `rewrite_placeholders`；`unbox_to_value(row, col, expect)` 单列形态 → 发布 `unbox_row(row, [expect])` 长度 1 shape 形态（签名不同，`sqldesc_read_demo` 需真实改写而非机械替换）；演示本地 `DecText`/`NumericDec`/`numeric_binary_to_dec` 随「通用部分」一并删除（均已进 nop-postgres）。
- `graphql_schema`：**整包删除**（7 文件与 module 逐字节同、零独立内容、module 已携带同源 20 测试）；指南中对该路径的证据引用按「已提升，见 `modules/nop-graphql-schema`」口径就地更新（仅改路径指向，不重写内容）。

### 原型 import 切换（examples/prototypes，不删除）

- `eql_subset`/`state_machine` 的 `moon.pkg` import 由本地 `value_and_errors` 改 `entropy-cloud/nop-core/value`（别名沿用 `@vae`，机械改写，零行为 diff）；其余原型零 nop import 无需切换。
- **原型包全部保留不删**：它们是 porting-difficulties roadmap 的证据快照，百余份 docs 按文件+行号引用（docs/ 下 169 份含 `examples/` 引用）；删除属档案决定，归人类（AGENTS 规则 10 同精神）。残留重复（原型快照 vs 发布 module）以 `docs/issues/` 记录在案，等待人类裁决是否归档。
- 根 `moon.mod` 按实际新 import 增补 `entropy-cloud/nop-*@0.1.0` 声明（§4.3；workspace 本地解析）。

### 文档同步

- project-context 无需变（live 测试数不变：graphql_exec 3 + pg_crud 9 = 12）；module map §7 依赖实测表与基线表按切换后口径注记；`docs/logs/2026/12-27.md` 一节。

## Non-Goals

- 不删除 `examples/prototypes/` 任何包（证据快照，人类决定归档）；不动 10 个发布 module（已交付）；不做发布动作（受保护区）；不改 live 测试语义或 env 门控。

## Task Route

- Type: `implementation-only change`（示例/原型 import 切换 + 重复实现移除 + owner 文档同步）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 注、§7
- Skill Selection Basis: WI16/WI17 模式；删除动作限定在本 plan 显式清单内
- Protected-Area Evidence: `moon.mod`/`moon.pkg` import 块变更按 `docs/context/ai-autonomy-policy.md` 属 plan-first（证据：本 plan + `moon test --target all`；`docs/architecture/system-baseline.md` 为基线参照）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-27-0215-wi18-example-import-switch-plan.md` |

## Phase 1 — examples/web 切换与重复实现移除

Targets: `examples/web/graphql_exec/*`, `examples/web/pg_crud/*`, `examples/web/graphql_schema/`（删除）, `moon.mod`（根 import 增补）, 上述路径引用的指南文件

- [x] graphql_exec：删 4 个逐字节重复文件与 adapter/db 通用部分；moon.pkg 改正式 import；users/live 测试调用点切发布函数 + `PgAdapterError`；离线 4 测试移除（module 拥有同源覆盖）。
- [x] pg_crud：删 db/sqldesc_demo 通用部分；moon.pkg 改正式 import；live 测试与演示函数调用点切发布函数；示例错误/演示常量保留。
- [x] graphql_schema 整包删除；指南证据引用路径就地改指 module；其中 `docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md` L109 为可运行命令（`cd examples/web/graphql_schema && moon test …`），须改写为对 `modules/nop-graphql-schema` 的等义验证命令，不得机械替换路径留下坏命令。
- [x] 根 `moon.mod` 增补实际使用的 `entropy-cloud/nop-*` import 声明；`moon work sync`。
- [x] Proof: `moon check --deny-warn --target all` + `moon test --target all` 全绿；live 测试计数不变（12，`NOP_PG_LIVE_TESTS` 未设时 gate-off 面）。

Exit Criteria:

- [x] `examples/web` 下零逐字节重复发布面的本地实现残留（grep/`git grep` 证实）；全树门禁不回退（wasm/js/wasm-gc/native 计数较 WI17 基线只减不增，减量=移除的示例离线测试数，如实记录）。

## Phase 2 — 原型 import 切换、issue 记录与回执

Targets: `examples/prototypes/{eql_subset,state_machine}/moon.pkg`, `docs/issues/`（残留重复记录）, module map §7 注记, 本计划, `docs/logs/2026/12-27.md`

- [x] `eql_subset`/`state_machine` import 切 `entropy-cloud/nop-core/value`（别名 `@vae` 不变）；四后端零行为 diff 验证。
- [x] Add: `docs/issues/` 记录「原型/示例证据快照与发布 module 的残留重复，归档待人类裁决」（含 graphql_schema 已删除的处置对照）。
- [x] Fix: module map §7 表按切换后口径注记（graphql_exec/pg_crud/graphql_schema 行）；日志一节；计划回执。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；全树门禁不回退。

## Verification

- pass moon-check exec-wi18-1-1 exit=0 payload=577f7fd0b310de7ec0934eabb5afef6dca49ab3a0c7479e5738d07bea40340b5
- pass moon-check-all exec-wi18-1-2 exit=0 payload=577f7fd0b310de7ec0934eabb5afef6dca49ab3a0c7479e5738d07bea40340b5
- pass moon-fmt exec-wi18-1-3 exit=0 payload=577f7fd0b310de7ec0934eabb5afef6dca49ab3a0c7479e5738d07bea40340b5
- pass moon-test-all exec-wi18-1-4 exit=0 payload=577f7fd0b310de7ec0934eabb5afef6dca49ab3a0c7479e5738d07bea40340b5
- pass age-docs exec-wi18-1-5 exit=0 payload=577f7fd0b310de7ec0934eabb5afef6dca49ab3a0c7479e5738d07bea40340b5
- pass plan-check exec-wi18-1-6 exit=0 payload=577f7fd0b310de7ec0934eabb5afef6dca49ab3a0c7479e5738d07bea40340b5
- payload 577f7fd0b310de7ec0934eabb5afef6dca49ab3a0c7479e5738d07bea40340b5 base=8b6bf0f5684bd95463aa5e573eabc53c10e3d974 paths=["docs/architecture/module-boundaries.md","docs/architecture/nop-moonbit-module-map.md","docs/issues/ISS-0043-prototype-snapshot-vs-published-duplication.md","docs/logs/2026/12-27.md","docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md","docs/moonbit-guide/08-web-frameworks/11-closeout.md","docs/plans/nop-first-batch/2026-12-27-0215-wi18-example-import-switch-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md","docs/roadmaps/nop-first-batch-roadmap.md","examples/prototypes/eql_subset/moon.pkg","examples/prototypes/state_machine/moon.pkg","examples/web/graphql_exec/adapter.mbt","examples/web/graphql_exec/db.mbt","examples/web/graphql_exec/exec.mbt","examples/web/graphql_exec/gql_exec_wbtest.mbt","examples/web/graphql_exec/moon.pkg","examples/web/graphql_exec/querydoc.mbt","examples/web/graphql_exec/registry.mbt","examples/web/graphql_exec/users.mbt","examples/web/graphql_exec/validate.mbt","examples/web/graphql_schema/ast.mbt","examples/web/graphql_schema/contract.mbt","examples/web/graphql_schema/errors.mbt","examples/web/graphql_schema/lexer.mbt","examples/web/graphql_schema/moon.pkg","examples/web/graphql_schema/parser.mbt","examples/web/graphql_schema/printer.mbt","examples/web/graphql_schema/roundtrip.mbt","examples/web/pg_crud/db.mbt","examples/web/pg_crud/main.mbt","examples/web/pg_crud/moon.pkg","examples/web/pg_crud/pg_crud_wbtest.mbt","examples/web/pg_crud/sqldesc_demo.mbt","examples/web/pg_crud/users.mbt","modules/nop-graphql-schema/README.mbt.md","modules/nop-postgres/src/codec.mbt","moon.mod"]

## Independence Record

- Plan author: lead · Plan review: wi18-plan-reviewer · Executor: wi18-executor · Closure audit: wi18-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0215-wi18-example-import-switch-plan-1-5ab93e10 to wi18-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0215-wi18-example-import-switch-plan-1-5ab93e10
- 评审过程：conditional pass → 修正后共识 pass（同一 #id）。修正落实：①graphql_exec/pg_crud import 清单补 `nop-core/value`（@vae）与 `nop-eql`（@eql）及根 moon.mod 对应增补（阻塞项）；②sqldesc_demo 适配细则补齐（qmarks_to_dollars→rewrite_placeholders、unbox_to_value→unbox_row 长度 1 shape 真实改写、演示本地 codec 三函数随通用部分删除）（阻塞项）；③「同源重复」措辞改为「module 侧新写同面离线覆盖 7 个」；④docs 引用计数改为 169/104 口径；⑤Protected-Area Evidence 行补 ai-autonomy-policy plan-first 依据；⑥guide 09 L109 可运行命令改写要求显式化。复核证实：字节同一性、pg_crud 发布面可替换性（mbti 全导出在案）、根 moon.mod 零 entropy-cloud import 现状、deps 全 tick、check-doc-references 对 .mbt 引用不做门禁校验（删 graphql_schema 不触 gate，须人工更新指南）、原型保留裁决与 §2 行「来源原型保留不动」一致。

## Execution

- Executor: wi18-executor
- 执行注记：2026-12-27，冷启动，实跑全部 gate key。测试计数与 delta（`moon test --target all` exit 0，`NOP_PG_LIVE_TESTS` 未设）：wasm 486（WI17 基线 510，−24）、js 449（469，−20）、wasm-gc 443+4 unsupported（463+4，−20）、native 489+2 unsupported（513+2，−24）。减量构成：graphql_schema 示例包 20（js/wasm-gc 也计入）+ graphql_exec 示例离线 4（native/wasm 才编译）——各后端减量与移除面一致，零回退；live 测试 gate-off 面计数不变（graphql_exec 3 + pg_crud 9 = 12）。
- 删除：`examples/web/graphql_exec/{querydoc,validate,registry,exec,adapter}.mbt`（前四者与 module 逐字节同，cmp 证实）；`examples/web/graphql_schema/` 整包（7 文件逐字节同）；pg_crud/sqldesc_demo 演示本地 `DecText`/`NumericDec`/`numeric_binary_to_dec`/`qmarks_to_dollars`/`box_value`/`unbox_to_value`。改写：两示例 `db.mbt` 只留演示 URL 常量 + env 键 + live 门；graphql_exec users/wbtest 调用点切 `@gqlx`/`@pgx`；pg_crud `sqldesc_read_demo` 真实改写为发布 `@pgx.query_sqldesc`（长 4 shape），wbtest `qmarks_to_dollars`→`@pgx.rewrite_placeholders`、`box_value`→`@pgx.box_value`；原型 `eql_subset`/`state_machine` import 切 `entropy-cloud/nop-core/value`（`@vae` 不变，零行为 diff）。根 `moon.mod` 增 5 项 `entropy-cloud/nop-*@0.1.0` import，`moon work sync` 同步。
- **GqlExecError/PgCrudError 处置**：`PgCrudError` 按计划保留（示例自有面）；`GqlExecError` 保留——编译实测 `PgAdapterError` 是只读 suberror，module 外不可 raise（`Cannot create values of the read-only type: Invalid`），落 §2 注「仅保留示例面所需」分支，调用处未转 `PgAdapterError`。演示常量 `DEFAULT_PG_URL`/`PG_EXEC_URL`/`PG_CRUD_URL` 全部保留在示例面。
- **计划外最小修正**：`modules/nop-postgres/src/codec.mbt` 7 个 trait impl 加 `pub`（`ToSql for DecText`×4、`FromSql for NumericDec`×3）——非 pub impl 包外不可见，示例按计划改用 `@pgx.DecText` 装箱时编译失败（`no impl is defined`）。不改变 `pkg.generated.mbti`（`moon info` 复核零 diff）。
- 指南/owner 文档编辑清单：`docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md`（一手事实口径、目录块路径、§6 L109 可运行命令改写为 `cd modules/nop-graphql-schema && moon test --target all`）、`docs/moonbit-guide/08-web-frameworks/11-closeout.md`（W9 行路径）、`docs/architecture/module-boundaries.md`（示例允许 import 面行）、`docs/roadmaps/moonbit-web-framework-roadmap.md`（W9 Owner 指针）、`docs/architecture/nop-moonbit-module-map.md`（§2 行 8/9/10、§7 依赖实测表 graphql_exec/pg_crud/graphql_schema/eql_subset/state_machine 行 + 可复跑命令、§7 基线表 graphql_schema 20 已删/graphql_exec 3+4 拆分/pg_crud 9 不变注记）；`docs/issues/ISS-0043-prototype-snapshot-vs-published-duplication.md` 新立（原型证据快照残留重复，归档待人类裁决）；`docs/logs/2026/12-27.md` WI18 一节。

## Closure

- dispatch audit #audit-20261227-2026-12-27-0215-wi18-example-import-switch-plan-1-3c88b7d4 to wi18-closure-auditor
- accepted #audit-20261227-2026-12-27-0215-wi18-example-import-switch-plan-1-3c88b7d4: Closure audit passed（wi18-closure-auditor, cold start, independent of author/reviewer/executor; base=8b6bf0f）。All verify keys re-run exit 0: moon check --deny-warn、moon check --deny-warn --target all、moon fmt --check、moon test --target all（wasm 486 / js 449 / wasm-gc 443+4 unsupported / native 489+2 unsupported；deltas −24/−20/−20/−24 vs WI17, no regression）、age-docs trio、plan-status --check。Payload verified: paths list matches git status exactly（37 paths, whole-file ownership incl. roadmap ticks and deletions）。Plan-external deviation adjudicated: codec.mbt 7 trait impls gained `pub`——minimal additive enabling fix, SemVer 0.1.0 acceptable, documented in plan+log, no extra carrier required（建议 WI19 于 naming doc 落一行 pub-impl 可见性惯例注记）。GqlExecError retention adjudicated valid（PgAdapterError 为只读 suberror、module 外不可 raise；§2 注示例面分支覆盖）。两条 P3 注记归 WI19 复核记录承接：①naming doc pub-impl 惯例注记；②module-map §2 注「示例调用处转为 PgAdapterError」措辞与只读 suberror 现实的口径校正。payload=577f7fd0b310de7ec0934eabb5afef6dca49ab3a0c7479e5738d07bea40340b5 base=8b6bf0f ownership=whole-files

（审计 provenance：auditor wi18-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 exec-wi18-1、wi18-plan-reviewer 互异。）

## Deferred But Adjudicated

（`examples/prototypes/` 全部保留为证据快照，归档与否=人类决定，已立 issue 载体；示例 `GqlExecError`/`PgCrudError`/演示常量按 §2 注保留在示例面；发布动作不在本 roadmap）
