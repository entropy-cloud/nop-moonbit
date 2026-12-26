---
status: active
mission: nop-first-batch
work-item: M5-WI16
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-27-0130-wi16-nop-graphql-exec-promotion-plan nop-graphql-exec 正式 module 提升（querydoc/validate/registry/exec）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M5-WI16；Owner: `docs/architecture/nop-moonbit-module-map.md` §2 表行 9 + §2 注（「不收 users.mbt」）+ §7 抽取清单与测试基线表；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§5
> Related: WI4（`nop-core` 已提升）；WI9（`nop-graphql-schema` 已提升）；WI13 已收口；WI17（`nop-postgres`：`adapter.mbt`+`db.mbt` 归它，不在本期）；WI18（示例 import 切换与 live 测试留示例，不在本期）

## Current Baseline

- 来源示例 `examples/web/graphql_exec/`：8 个 .mbt 文件 2008 行（adapter 286 / db 113 / exec 250 / gql_exec_wbtest 401 / querydoc 242 / registry 56 / users 357 / validate 303），7 个 test 块（querydoc/validator/registry/check_root_resolvers 离线 4 + live 3：L195/L313/L379 真库）；`moon.pkg` `supported_targets = "native+wasm"`，import `moonbit-community/postgres/{client,pgpool,protocol}`、`moonbitlang/async`、`core/env`、`core/utf8`、`@vae`（value_and_errors）、`@eql`（eql_subset）、`@gql`（graphql_schema）。
- §2 注裁决：`nop-graphql-exec` **不收 `users.mbt`**（应用级演示），**不需要依赖 `nop-eql`**（只有 users resolver 用 EQL/SqlDesc）；`adapter.mbt`+`db.mbt` 归 `nop-postgres`（WI17）。目标 module 取 `querydoc/validate/registry/exec` 四文件（用 `@vae`/`@gql`/`@pgpool`）。
- §7 测试基线表：仅 2 个测试可原样迁（`querydoc parser` L38、`registry` L138 离线自包含）；`validator`（L80）与 `check_root_resolvers`（L155）依赖 `users.mbt` 的 `users_schema_text` → 改自带 schema 文本 fixture 后可作离线单测；3 个 live 测试依赖 `make_users_registry`/`ensure_users_schema`/`with_pool`，属示例级**不随模块迁**。**提升后须新写校验器/注册表等的离线单测，不能声称原 7 个测试通过即覆盖新 module。**
- resolver 契约：`pub type ResolverFn = async (&@pgpool.GenericClient, Map[String, @gql.GValue]) -> Result[...]`（registry.mbt L12）——会话面为 pgpool `GenericClient` 对象类型，离线无法构造实例；executor 的会话路径覆盖属示例级 live 面（project-context `NOP_PG_LIVE_TESTS` 门控口径）。
- 依赖版本：`moonbit-community/postgres@0.1.4`、`moonbitlang/async@0.22.5`（示例 moon.pkg 现用；module map §3 版本复核规则——提升时按 `moon.mod` 手写声明复核现用版本）。
- workspace `moon.work` members 现 9 项（含 `"."` 与 8 个 modules/*）；全树门禁基线为 WI15 后 `moon test --target all` 计数 wasm 489 / js 469 / wasm-gc 463+4 / native 492+2（执行者实跑后按实际计数记录）。

## Goals

- 新建 `modules/nop-graphql-exec/`（`moon.mod` §4.4 全量 + `source = "src"` + `license = "MIT"` + `repository = ""` 沿现状；手写 import：`entropy-cloud/nop-core@0.1.0`、`entropy-cloud/nop-graphql-schema@0.1.0`、`moonbit-community/postgres@0.1.4`（`moon add` 复核后落版本）；无 `homepage`）+ `README.mbt.md`（current-tense，含后端矩阵口径）+ 根包 `src/`（单包）。
- 四文件搬运：`querydoc.mbt`/`validate.mbt`/`registry.mbt`/`exec.mbt` 沿原文件边界；import 改写 `@vae` → `entropy-cloud/nop-core/value`、`@gql` → `entropy-cloud/nop-graphql-schema`（别名可沿用 `@vae`/`@gql`，机械改写，选择在 Execution 注记）；`src/moon.pkg` 声明 import（`postgres/pgpool` 按 resolver 契约实际面取子包，`core/env`/`core/utf8`/`async` 按四文件实际使用保留）+ `supported_targets = "native+wasm"`（wasm-gc/js 不编译 live-I/O 链，沿示例 W7 口径）。
- 测试落地（`src/*_wbtest.mbt` 或黑盒测试文件，包内白盒沿示例习惯）：
  - 迁移 4 个离线测试：`querydoc parser`、`registry` 原样迁；`validator`、`check_root_resolvers` 改**自带 schema fixture**（不 import users.mbt）。
  - 新写离线单测补强：校验器（路径错误面）、registry（duplicate-reject）、querydoc（拒绝面）至少各 1 个新用例；executor 的会话路径不做离线假绿——受 `GenericClient` 无法离线构造限制，执行器离线覆盖仅限纯函数/错误路径面（能离线构造多少写多少，写不了的显式记为 live 面，README 与日志注记，不算失败）。
  - 3 个 live 测试不迁，留示例（WI18 归口）。
- `pkg.generated.mbti` 用 `moon info` 重生成（gitignored，不入 payload）；`moon work sync` 后 pin 一致；四目标（native+wasm）绿 + workspace 全树门禁不回退。

## Non-Goals

- 不迁 `adapter.mbt`/`db.mbt`（WI17 `nop-postgres`）与 `users.mbt` 及 3 个 live 测试（示例，WI18）；不做示例 import 切换（WI18）；不做 CI（WI3 已交付）；不实现新的执行器功能或 schema 特性。

## Task Route

- Type: `implementation-only change`（module 提升 + 测试重建 + owner 文档同步）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §2 表行 9、§2 注、§7
- Skill Selection Basis: 同 WI5/WI15 提升模式；后端矩阵按 §2 行 9 native + classic wasm

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-graphql-exec && moon test --target all`（含逐目标 `-p` 包级计数注记） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-27-0130-wi16-nop-graphql-exec-promotion-plan.md` |

## Phase 1 — module 脚手架 + 四文件搬运与测试重建

Targets: `modules/nop-graphql-exec/{moon.mod, README.mbt.md, src/*.mbt, src/moon.pkg}`, `moon.work`

- [x] Add: `moon.mod`（§4.4 全量；手写 import `nop-core@0.1.0` + `nop-graphql-schema@0.1.0` + `moonbit-community/postgres@0.1.4`）+ `README.mbt.md`（职责/包布局/resolver 契约/后端矩阵/测试入口，current-tense）。
- [x] Add: `src/` 四文件搬运 + import 改写（`@vae`→nop-core/value、`@gql`→nop-graphql-schema）；`src/moon.pkg` 按 §4.3 声明 import 与 `supported_targets = "native+wasm"`；契约注释沿用。
- [x] Add: 离线测试重建——4 个迁移测试（2 原样 + 2 改自带 fixture）+ 新写校验器/registry/querydoc 离线用例；executor 离线可覆盖面如实落，不可覆盖面显式注记为 live 面。
- [x] Proof: `moon.work` 增成员后 `moon work sync`；成员级 `moon test --target all` 全绿（逐目标包级计数注记）；`moon fmt` 归一后 `moon fmt --check` 过。

Exit Criteria:

- [x] native + classic wasm 绿；wasm-gc/js 不编译本 module（`check --target all` 不报缺失目标）；行为 diff 仅 import 限定与 fixture 化测试。

## Phase 2 — owner 文档同步与回执

Targets: `docs/architecture/nop-moonbit-module-map.md` §2 表行 9、本计划、`docs/logs/2026/12-27.md`

- [x] Fix: 表行 9 来源列同步「已提升」口径（示例切换/live 测试仍归 WI18；`adapter/db`→WI17）。
- [x] Add: `docs/logs/2026/12-27.md` 一节 + 计划回执（Executor/Verification pass 行；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0；全树门禁不回退。

## Verification

- pass moon-check exec-wi16-1-1 exit=0 payload=9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3
- pass moon-check-all exec-wi16-1-2 exit=0 payload=9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3
- pass moon-fmt exec-wi16-1-3 exit=0 payload=9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3
- pass moon-test-all exec-wi16-1-4 exit=0 payload=9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3
- pass moon-test-member exec-wi16-1-5 exit=0 payload=9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3
- pass age-docs exec-wi16-1-6 exit=0 payload=9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3
- pass plan-check exec-wi16-1-7 exit=0 payload=9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3
- payload 9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3 base=43c12758353567f965db67aab472390c2d9a1048 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-27.md","docs/plans/nop-first-batch/2026-12-27-0130-wi16-nop-graphql-exec-promotion-plan.md","docs/roadmaps/nop-first-batch-roadmap.md","modules/nop-graphql-exec/README.mbt.md","modules/nop-graphql-exec/moon.mod","modules/nop-graphql-exec/src/exec.mbt","modules/nop-graphql-exec/src/gql_exec_wbtest.mbt","modules/nop-graphql-exec/src/moon.pkg","modules/nop-graphql-exec/src/querydoc.mbt","modules/nop-graphql-exec/src/registry.mbt","modules/nop-graphql-exec/src/validate.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: wi16-plan-reviewer · Executor: wi16-executor · Closure audit: wi16-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0130-wi16-nop-graphql-exec-promotion-plan-1-c4d20b91 to wi16-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0130-wi16-nop-graphql-exec-promotion-plan-1-c4d20b91
  （2 处 Baseline 事实修正后通过：测试行号 L124/L141→L138/L155 并将 §7 基线表行号漂移纳入 Phase 2 owner 同步；文件计数改「8 个 .mbt 文件 2008 行」。复核证实：@eql 零引用于四目标文件、ResolverFn 契约、check_root_resolvers 纯函数、7 测试 2+2+3 拆分、deps WI4/WI9/WI13 均 [x]、verify keys 与 project-context 一致、`supported_targets="native+wasm"` 下全树 `check --target all` exit 0（评审者实测）、Non-Goals 正确排除 WI17/WI18。非阻塞备注：age-docs 三检查为既定仓库门禁而非 project-context 表面枚举，沿先例。）

## Execution

- Executor: wi16-executor
- 2026-12-27：Phase 1–2 按计划落地。四文件（querydoc 242 / validate 303 / registry 56 / exec 250）沿原边界搬运至 `modules/nop-graphql-exec/src/` 单包；import 别名沿用 `@vae`/`@gql`（`@vae`→`entropy-cloud/nop-core/value`、`@gql`→`entropy-cloud/nop-graphql-schema`，机械改写，四文件正文零 diff）、`@pgpool`→`moonbit-community/postgres/pgpool`；`core/env`/`core/utf8`/`moonbitlang/async` 经 grep 证实四文件零引用，不声明。`moon.mod` postgres 版本按根 `moon.mod` 复核 = 0.1.4（与计划一致）。测试重建：4 迁移（`querydoc parser`/`registry` 原样；`validator`/`check_root_resolvers` 自带 `users_schema_text_fixture`，逐字拷贝 users.mbt 文案不 import）+ 3 新增离线用例（querydoc 拒绝面、validator 逐字点分路径/叶子选择集/根类型缺失、registry duplicate-reject 带键名冲突）。偏差 ①：迁移测试块由 `async test` 裁为同步 `test`——测试体无 async 调用，可避免为测试面引入 `moonbitlang/async` module 依赖（计划 Baseline 对 async 仅「按四文件实际使用保留」口径一致）；`fail` 助手改 `raise Failure`（示例 `GqlExecError::Invalid` 定义于 db.mbt，不进发布 module）。偏差 ②：Phase 2 §7 行号修正除计划点名的 registry L124→L138、check_root_resolvers L141→L155、live L177/L269/L320→L195/L313/L379 外，同表 querydoc L38→L42、validator L72→L80 一并按示例实际行号修正（同列漂移，不修正将与「基线表行号对齐」目标矛盾）。executor 离线覆盖边界：`pgpool.GenericClient` 对象类型离线不可构造，`execute_query`/`execute_mutation_tx` 会话路径不做离线假绿，属示例级 live 面（README「覆盖边界」节注记；3 live 测试留示例归 WI18）——文档化边界，非失败。全树门禁相对 WI15 后基线：wasm 489→496、native 492+2→499+2（各 +7 = 本 module 新增 7 test），js 469、wasm-gc 463+4 不变（不编译本 module），无回退。
## Closure

- dispatch audit #audit-20261227-2026-12-27-0130-wi16-nop-graphql-exec-promotion-plan-1-9e5f3a27 to wi16-closure-auditor
- accepted #audit-20261227-2026-12-27-0130-wi16-nop-graphql-exec-promotion-plan-1-9e5f3a27: 2026-12-27：closure audit pass（wi16-closure-auditor，冷启动，独立于 wi16-executor / wi16-plan-reviewer）。实审工作树 diff（base 43c1275）：module 结构/manifest/imports 与计划一致，四文件逐字节等同示例源，7 个离线测试（4 迁移 + 3 新增）无 users/adapter/db 内容与 live 测试；7 门禁独立复跑全 exit 0（wasm 496 / js 469 / wasm-gc 463+4 / native 499+2；成员包级 native 7/7、wasm 7/7）；共享面 4 文件 whole-file ownership 确认仅含本计划内容。payload=9aaefcf780bbe0828342a7ef10b413082ac3c69668a170b3723e635637185ee3 base=43c12758353567f965db67aab472390c2d9a1048 ownership=whole-files

（审计 provenance：auditor wi16-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 exec-wi16-1、wi16-plan-reviewer 互异。）

## Deferred But Adjudicated

（`adapter.mbt`/`db.mbt` 抽取 → WI17 `nop-postgres`；示例 import 切换与 3 个 live 测试处置 → WI18；executor 会话路径离线不可构造为固定边界，非本 plan 缺陷）
