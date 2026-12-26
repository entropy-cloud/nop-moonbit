---
status: active
mission: nop-compat-suite
work-item: M1-WI4
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, recorder-selftest, nop-record-verify, age-docs, plan-check]
---

# 2026-12-27-0700-wi4-vertical-slice-plan 首期纵切与孵化期 Nop 参考 record/verify 工具

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M1-WI4；Owner: `docs/architecture/nop-compat-suite.md` §2（recorder 定位）、§4–§6（格式/校验/record-verify 单向 oracle）、§7（状态词汇）
> Related: WI3（runner core + embed 生成器已交付）；WI5（阶段深审，下一项）；WI9/WI10（drivers/cases 扩展复用本 recorder）
> **范围裁决（本 plan 固定，执行者不改）**：首批 2 个 case（dsl:xdef#extends-basic + graphql 外部 case）的 MoonBit 侧 adapter 判定为 `not-run(missing-capability)`——MoonBit 尚无 XDef 加载器与 Nop GraphQL 平台层（分别归后续 nop-kernel-runtime 等 roadmap）；本 WI 价值 = recorder 工具 + Nop 参考基线 verify 通过 + 套件 record/审核/锁定流程可复制。这符合 cross-cutting「无法执行的 case 只能 not-run + reason，不算通过」。

## Current Baseline

- runner core（WI3）+ embed 生成器 + validate-suite（WI2）已交付；suite cases 空。
- Nop 参考环境实测：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（e2e 基础设施 worktree），HEAD `7154bbd9516ac4a4732376c69363006d8057e3b1`（4 脏文件，record 钉死此 commit 写入 case manifest 与流程记录）。`nop-entropy-e2e/scripts/e2e-server.sh` boot `nop-auth/nop-auth-app` @8080：**首选 `nop-ib` dev launcher（`%dev` profile = H2 内存库 `jdbc:h2:mem:test`，init-schema 自动，无外部 DB 依赖）**；fallback fast-jar（需 MySQL 127.0.0.1:3306/dev + schema 在位）——本 WI 固定走 dev/H2 通道。历史 boot 留痕 `_tmp-auth-e2e2..8.log`。Java 26 + Maven 3.9 在 PATH；`nop-kernel/nop-kernel-cli` 有构建产物，源码含 `KernelCliValidateCommand`（`validate <files...> [-v]`，经 ResourceComponentManager 加载）——**离线 DSL validate 通道存在，但 CLI README 未记载 validate**（命令权威=本 plan 与源码）。XDef 继承真实语料：`_tmp/cg-bench/targets/nop-xlang/src/test/resources/_vfs/test/xmeta-ext.xdef`（extends `/nop/schema/xmeta.xdef`）等。
- XDef 继承真实语料：Nop 上游 `_vfs` 内置大量 `x:extends` 的 xdef/xmeta 文件（选取小的、自包含的一个作 input，连同其依赖 base 文件，保留原路径结构）。

## Goals

- **recorder/nop 工具**（`nop-compat/recorder/nop/`，node ESM CLI，沿 tools/ 风格）：
  - `record.mjs`：读 suite 指定 case 的 `input/`，驱动固定 Nop 参考（模式二选一，由 case manifest `driver` 声明：`http`（已 boot 的 8080 端点，fetch request.json 信封）或 `cli`（nop-kernel-cli JVM 调用，工作目录=Nop checkout）），候选 expected 写 `nop-compat/recorder/nop/staging/<case-id>/`（**不直接覆盖 active expected**），输出候选摘要（响应元数据 + Nop commit + 命令行 + 时间戳源）。
  - `verify.mjs`（只读）：同一驱动通道跑 Nop 基线，按 WI3 冻结的 comparator/assertion 合约核对 active expected，输出统一状态报告（pass|fail|not-run|error）——作为迁移前 Nop 参考基线证据。
  - 两模式共享 driver 实现模块；自测（node --test）：mock 驱动下 record 写 staging 不覆盖 active、verify 只读、报告状态聚合正确。
  - README：可复制的 record/审核/锁定操作说明（§6 流程：record → 人工/独立语义审核 → 拷入 expected → 提交摘要 → bump）。
- **2 个 active case 落地**：
  - `cases/dsl/xdef/extends-basic/`：input 取 Nop 上游真实的小型 `x:extends` xdef + 其 base（保留原相对路径），record 产出 load 结果 expected（经 CLI 通道）+ 声明式断言（如 `/accepted=true`、错误码面）；case manifest 记 Nop commit/命令/时钟（固定）。
  - `cases/graphql/<feature>/<scenario>/`：经已 boot 的 nop-auth 8080 `/graphql` record 一个只读查询（选择无副作用 query、固定账号 fixture 或匿名可访问端点；响应信封照 §4）；expected 经人工语义审核后落位（审核记录入日志）。
  - `drivers/dsl/xdef.md` 与 `drivers/graphql/<feature>.md` 按 WI2 冻结的 §a–§d 格式落首两份契约。
  - 每个新 case 落位后：validate-suite corpus（双向清单）+ suite.json cases 清单/摘要在案（bump 语义：新增 active case 按 owner §8.2 需 bump 套件版本→`suiteVersion` 0.1.0→0.1.1 并在日志记差异）。
- **MoonBit adapter 侧**：WI3 runner 的 embed/驱动面执行 suite → 两 case 输出 `not-run(missing-capability)` 的显式报告（测试固化该行为：adapter 报告状态与 reason 断言）。实现形态：runner 单测内构造 report（不经真 HTTP），断言 not-run 语义——不引真能力实现。
- 全量验证复跑；Nop 侧只读（不改 nop-entropy 任何文件；boot 产生的运行时副产物留在 Nop 仓 gitignore 面，不 commit）。

## Non-Goals

- MoonBit XDef/Nop-GraphQL 能力实现（后续 roadmap）；更多 case 语料（WI9-WI14）；CI 接入（WI13）；对 Nop 仓的任何写入。

## Task Route

- Type: `implementation + cross-repo read-only record`（recorder 工具 + 2 case + 流程文档）
- Owner Docs: `docs/architecture/nop-compat-suite.md` §2/§4–§6；跨仓纪律 `nop-git`（只读 + 独立 worktree 原则）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `nop-record-verify` | `node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --report /tmp/nop-baseline-report.json`（对 2 case 在 Nop 参考通道全 pass；需先 boot server，命令与 commit 记录在案） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-0700-wi4-vertical-slice-plan.md` |

## Phase 1 — recorder 工具 + 自测

Targets: `nop-compat/recorder/nop/{record.mjs, verify.mjs, driver-*.mjs, recorder.test.mjs, README.md}`, 本计划

- [x] Add: record/verify 两模式 + 共享 driver 模块 + staging 隔离 + 自测（mock 驱动）。
- [x] Proof: `recorder-selftest` exit 0；staging 不覆盖 active 断言在自测中固化。

Exit Criteria:

- [x] 自测全绿；操作说明（README）可复制执行。

## Phase 2 — 2 个 case record/审核/落位 + Nop 基线 verify

Targets: `nop-compat/suite/cases/{dsl,graphql}/...`, `nop-compat/suite/drivers/{dsl,graphql}/...`, `nop-compat/suite/suite.json`（cases 清单 + version bump）, 本计划, `docs/logs/2026/12-27.md`

- [x] 选料（Nop 上游真实文件/端点）→ record → 语义审核 → expected 落位 + 断言 + drivers 契约两份 + suite.json 清单/摘要/version bump 0.1.1。
- [x] 显式 boot 步：以 dev/ib-run-dev 模式（H2 内存库）boot auth server @8080，记录命令/commit/port；dry-run 探活 `/graphql` 可达。
- [x] `nop-record-verify`：Nop 基线 verify 2 case 全 pass（报告落 /tmp + 结论记日志；cli 通道命令 `java -jar nop-kernel/nop-kernel-cli/target/nop-kernel-cli-*.jar validate <files> [-v]`，jar 版本以实际 target 为准）。
- [x] Proof: validate-suite corpus exit 0（新清单/摘要自洽）；MoonBit adapter not-run 行为测试固化（moon-test-all 内）。

Exit Criteria:

- [x] 2 case active 且 Nop verify 全 pass；MoonBit 侧 not-run(missing-capability) 固化；validate-suite 全绿。

## Phase 3 — 文档同步与回执

Targets: `nop-compat/README.md`, `nop-compat/runner/README.md`, `docs/roadmaps/nop-compat-suite-roadmap.md`（Baseline）, 本计划

- [x] Fix: 各 README/roadmap Baseline 刷新（首期纵切落地、MoonBit not-run 口径）。
- [x] Proof: 全部 verify 命令 exit 0；计划回执。

Exit Criteria:

- [x] `plan-check` exit 0；全树门禁不回退。

## Verification

- pass moon-check exec-wi4cs-1-1 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- pass moon-check-all exec-wi4cs-1-2 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- pass moon-fmt exec-wi4cs-1-3 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- pass moon-test-all exec-wi4cs-1-4 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- pass recorder-selftest exec-wi4cs-1-5 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- pass nop-record-verify exec-wi4cs-1-6 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- pass validate-suite exec-wi4cs-1-7 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- pass age-docs exec-wi4cs-1-8 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- pass plan-check exec-wi4cs-1-9 exit=0 payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17
- payload 1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17 base=e23d5699571f8dcc24862964ce3272c212f3d748 paths=[".gitignore","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-0700-wi4-vertical-slice-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/compare.mjs","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/recorder/nop/driver-http.mjs","nop-compat/recorder/nop/fs-util.mjs","nop-compat/recorder/nop/record.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/recorder/nop/verify.mjs","nop-compat/runner/README.md","nop-compat/runner/runner_tests.mbt","nop-compat/suite/cases/dsl/xdef/extends-basic/case.json","nop-compat/suite/cases/dsl/xdef/extends-basic/checks/README.md","nop-compat/suite/cases/dsl/xdef/extends-basic/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/extends-basic/input/_vfs/test/xmeta-ext.xdef","nop-compat/suite/cases/graphql/Query/introspection-auth-gate/case.json","nop-compat/suite/cases/graphql/Query/introspection-auth-gate/expected/response.json","nop-compat/suite/cases/graphql/Query/introspection-auth-gate/input/request.json","nop-compat/suite/drivers/dsl/xdef.md","nop-compat/suite/drivers/graphql/Query.md","nop-compat/suite/suite.json","nop-compat/tools/embed-suite.test.mjs"]

## Independence Record

- Plan author: lead · Plan review: wi4cs-plan-reviewer · Executor: wi4cs-executor · Closure audit: wi4cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0700-wi4-vertical-slice-plan-1-51c9e77a to wi4cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0700-wi4-vertical-slice-plan-1-51c9e77a
  （3 项必需修正后通过：①boot 模式/DB 前提钉死——dev/ib-run-dev（%dev=H2 内存库，无外部 DB）为本 WI 固定通道，fast-jar fallback 需 MySQL 的前提显式化；②cli 通道命令点名（nop-kernel-cli `validate <files>`，源码存在而 README 未记载——命令权威=本 plan+源码）；③server boot 提升为显式 Phase 2 清单项（命令/commit/port 记录 + 探活）。评审者只读探针证实：Nop HEAD 7154bbd951、e2e-server.sh boot 链、H2 %dev 配置、KernelCliValidateCommand、真实 x:extends 语料、历史 boot 留痕。not-run(missing-capability) 裁决与 owner §1/§7 + cross-cutting 吻合；suiteVersion bump 与 §7/§8.2 一致；跨仓纪律（只读 + 副产物落 gitignore 面）合规。）

## Execution

- Executor: wi4cs-executor
- Executed: 2026-12-27（冷启动独立执行）

- **Phase 1 recorder**：新增 `nop-compat/recorder/nop/{record.mjs, verify.mjs, core.mjs, compare.mjs, driver-http.mjs, driver-cli.mjs, fs-util.mjs, recorder.test.mjs, README.md}`（node ESM，无第三方依赖）。record 按注册 case 驱动固定 Nop 参考，候选 expected + `record-meta.json`（nopCommit=`git -C <nop-dir> rev-parse HEAD`、命令行、endpoint、`timestampSource: fixed`）只写 `staging/<safe-case-id>/`（`staging/` 新增进 `.gitignore`），绝不触碰 active expected；verify 只读 suite，按 surface 固定路由 driver（dsl→cli、graphql→http），复刻 WI3 runner comparator/assertion 语义（`compare.mjs` duplicate-of-verified-sync，`recorder.test.mjs` 与 `runner_tests.mbt` 同题正负例对齐；两个容差型断言与 bytes-exact 在本工具判 not-evaluable 不静默放宽），输出 `nop-compat-report/1` 报告（聚合 fail>error>not-run>pass，not-run 晋升 step reason；exit 0 仅当 summary pass；suiteDigest 与 validate-suite 同算法复刻并校验失配即 exit 1）。cli driver：输入逐字节复制进 Nop 仓 gitignored 工作区 `_tmp/nop-compat-record/<safe-case-id>/`（运行后清理），cwd=Nop checkout 执行 `java -jar nop-kernel/nop-kernel-cli/target/nop-kernel-cli-2.0.0-SNAPSHOT.jar validate <work-rel> [-v]`，结构化输出只取确定性面 `{exitCode, files:[{file,status}], summary}`（`[OK]/[FAIL]/[ERROR]` 标记行 + `Validation completed:` 行，日志时间戳不入快照，file 剥工作区前缀）；`/nop/schema/*.xdef` 经 jar 内置 classpath VFS 解析（实测 `xmeta-ext.xdef` 的 `x:extends` 解析即走 classpath），case 不携带 base 副本（input 保留 `_vfs/` 相对路径形态）。http driver：§4 通用信封（`input.root` 下 entry），响应信封只保留 `content-type` 头、body 按 content-type JSON 解析；`params.bearer`（可经 declarative bindings 绑定登录 token）注入 `Authorization: Bearer`，无文件模板。自测 14 例（record 只写 staging / verify 全程只读 digest 前后一致 / 聚合 / 信封形态 / comparator-assertion sync / cli 输出解析）全绿。
- **Phase 2 case 1（dsl:xdef#extends-basic）**：input = Nop HEAD 7154bbd9516ac4a4732376c69363006d8057e3b1 的真实语料 `_tmp/cg-bench/targets/nop-xlang/src/test/resources/_vfs/test/xmeta-ext.xdef` 逐字节复制（保留 `_vfs/test/` 相对路径）；record（cli 通道）→ 语义审核（候选与手工裸跑 CLI 输出逐项一致：exit 0、`[OK] _vfs/test/xmeta-ext.xdef`、`All 1 file(s) passed.`，无时间戳/环境路径泄漏，4 条断言钉 exitCode/files 形态/OK/规范路径——审核通过记入日志）→ expected 落位 + `checks/README.md` 语义说明 + `drivers/dsl/xdef.md` §a–§d 契约。
- **Phase 2 case 2（graphql:Query#introspection-auth-gate）**：boot 步 = `cd nop-entropy-e2e && ./scripts/e2e-server.sh auth start`（nop-ib dev launcher，`--framework quarkus --profile dev --port 8080`，H2 内存库，无外部 DB；log `_tmp/nop-ib/dev/nop-auth/nop-auth-app/app.log`；Nop commit 同上，port 8080）。探活：匿名 `POST /graphql` 可达（HTTP 401 + Nop 错误信封）；默认登录凭据实测 `nop/123`（`POST /r/LoginApi__login`，e2e `tests/e2e/flux/_shared.ts` 文档源），`Authorization: Bearer <accessToken>` 放行（`nop-token`/`X-Nop-Token` 头无效——实测）。**裁决**：accessToken 为含 exp/jti 的 JWT，无法进入冻结快照；登录响应体含逐次变化的 token 使全量快照不可复现，而 bindings 只能绑 `input.params` 不能绑 header 模板（owner §4 无表达式）——故本 case 固定为**匿名 introspection auth-gate**（plan 允许的"匿名可访问端点"路线）：`query{__schema{queryType{name}}}` → HTTP 401 + `{data:null, extensions:{nop-error-code:"nop.err.auth.not-authorized", nop-msg, nop-status:401}}`，确定性、可离线复跑；driver 契约 §b 已声明 bearer 绑定语义供后续 authorized case 复用。record（http 通道 @8080）→ 语义审核（候选与手工 curl 探活响应逐字段一致，nop-msg 文本本 build 确定且被 `exists` 断言而非值断言钉住——审核通过记入日志）→ expected 落位 + 5 条断言（http-status 401、data=null、error-code、nop-status=401、nop-msg exists）+ `drivers/graphql/Query.md` §a–§d 契约。
- **套件注册**：`suite.json` v0.1.0→**0.1.1**（新增 2 drivers 条目 `dsl/xdef`、`graphql/Query` + 2 cases 注册清单），`suiteDigest` 重算 = `628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff`（validate-suite corpus exit 0，双向清单一致）。`nop-record-verify`：两 case 全 pass（报告 `/tmp/nop-baseline-report.json`，suiteVersion 0.1.1 + digest ok）。
- **MoonBit not-run 固化**：`runner_tests.mbt` 新增 1 例（57/57）：以两个注册 case ID 构造 `not-run(missing-capability)` step/case/report，断言 summary not-run=2、聚合状态 not-run、reason 规则与词汇串回环——WI4 裁决（MoonBit 无 XDef 加载器/Nop GraphQL 平台层）固化，不引真能力。
- **Phase 3 文档**：`nop-compat/README.md`（当前状态/目录树刷新：v0.1.1、2 case、recorder 落地）、`nop-compat/runner/README.md`（57 例 + WI4 not-run 口径）、roadmap Current Baseline 首条 bullet 刷新、`docs/logs/2026/12-27.md` WI4 节（含 Nop commit/boot 命令/record-verify 结论/审核记录/版本 bump 差异）。
- **偏差注记**：①graphql case 走匿名 auth-gate 而非登录后查询（原因如上，JWT 不可冻结；plan 范围裁决允许匿名端点路线）；②xdef case 不携带 base `xmeta.xdef` 副本（base 经 jar classpath VFS 解析为 cli driver 固定语义，`checks/README.md` 与 driver 契约已声明）；③无硬阻塞，全部子路径达成。

## Closure

- dispatch audit #audit-20261227-2026-12-27-0700-wi4-vertical-slice-plan-1-f5453f81 to wi4cs-closure-auditor
- accepted #audit-20261227-2026-12-27-0700-wi4-vertical-slice-plan-1-f5453f81: 2026-12-27 closure audit PASS by wi4cs-closure-auditor（冷启动独立，异于 wi4cs-executor/wi4cs-plan-reviewer；HEAD e23d569，27 路径）。0 P0 / 0 P1 / 2 P3 不阻塞（record/verify exit-code 约定注释差异；本 Closure 粘贴前状态）。独立复核：recorder staging 隔离/verify 只读自测 14/14；compare.mjs 与 runner 语义 verified-sync 抽查一致；dsl input 与 Nop 语料逐字节一致（cmp）；graphql 401 信封 5 断言；suite v0.1.1 digest 628cd7132193dd7f4117bacfb802e843da722663fb0a84d2d8b88f1bdaf981ff 复算一致；Nop 仓只读（HEAD 7154bbd951 不变，4 既有脏文件，无新增/无 commit）；payload 27 路径与 git status -uall 全等。门禁复跑 exit 0：moon check ×2 / fmt / moon test --target all（wasm 543、js 506、wasm-gc 500+4、native 546+2）、recorder-selftest 14/14、validate-suite --digest、age-docs trio、check-plan-receipt-format、plan-status --check；live verify 复跑跳过（未 boot server，以 /tmp/nop-baseline-report.json summary pass=2 + 只读自测替代，审计者注记）。payload=1a3353f398786688686022e2589bd5bc3d1bcfb124fe1670e993547b8d106a17 base=e23d5699571f8dcc24862964ce3272c212f3d748 paths=[".gitignore","docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-0700-wi4-vertical-slice-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/README.md","nop-compat/recorder/nop/README.md","nop-compat/recorder/nop/compare.mjs","nop-compat/recorder/nop/core.mjs","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/recorder/nop/driver-http.mjs","nop-compat/recorder/nop/fs-util.mjs","nop-compat/recorder/nop/record.mjs","nop-compat/recorder/nop/recorder.test.mjs","nop-compat/recorder/nop/verify.mjs","nop-compat/runner/README.md","nop-compat/runner/runner_tests.mbt","nop-compat/suite/cases/dsl/xdef/extends-basic/case.json","nop-compat/suite/cases/dsl/xdef/extends-basic/checks/README.md","nop-compat/suite/cases/dsl/xdef/extends-basic/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/extends-basic/input/_vfs/test/xmeta-ext.xdef","nop-compat/suite/cases/graphql/Query/introspection-auth-gate/case.json","nop-compat/suite/cases/graphql/Query/introspection-auth-gate/expected/response.json","nop-compat/suite/cases/graphql/Query/introspection-auth-gate/input/request.json","nop-compat/suite/drivers/dsl/xdef.md","nop-compat/suite/drivers/graphql/Query.md","nop-compat/suite/suite.json","nop-compat/tools/embed-suite.test.mjs"] ownership=whole-files

（审计 provenance：auditor wi4cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi4cs-executor、wi4cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（MoonBit XDef/Nop-GraphQL 能力 → 后续 roadmap；MoonBit 侧首期 case = not-run(missing-capability) 固定裁决；更多语料 → WI9-WI14；CI 接入 → WI13）
