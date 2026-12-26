---
status: active
mission: nop-first-batch
work-item: M1-WI3
verify: [moon-check, moon-test-all, age-docs, plan-check, ci-yaml-parse]
---

# 2026-12-26-2110-wi3-ci-and-publish-gates-plan workspace CI 与逐 module 发布门禁（publish workflow）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M1-WI3；Owner: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.5（发布流程/CI 认证）、§5.4 step 6；既有基线 `.github/workflows/check.yml`
> Related: WI2（workspace 就绪）；WI19（发布就绪复核，跑 dry-run 汇总）；无 remote——workflow 先落盘，remote 建立后即生效（repository="" 回填 carrier 仍为 WI3 本期收尾注记，回填动作等 remote）

## Current Baseline

- `.github/workflows/check.yml` 已有：push main/PR 触发、moonbit 双 OS 矩阵（setup-moonbit@04293a8a，版本 0.1.20261207）、`moon check --deny-warn`、fmt diff（`moon fmt && git diff --exit-code`）、`moon test --target all`、age-docs 三检查——garbled 门**已带 `--blocking`**（`check-docs-garbled.mjs --blocking`，评审时实测读文件确认），与 owner §4.5 硬门口径一致；§4.5 中「当前 check.yml 未运行该脚本」及「只有 push/PR、无 tag 触发」两句为**过期现状描述**，本期 Phase 3 修正的是 owner 文档文本，不是 check.yml 的 garbled 步骤。
- owner §4.5 明文缺口：**无 tag 触发、无 publish job**；`moon publish`/`--dry-run` 都要求登录（凭据 JSON secret `MOON_CREDENTIALS` 写 `~/.moon/credentials.json` chmod 600；PR 门禁不跑 publish）；发布 tag 约定 `<module-short>-v<version>`（`modules/<dir>` 目录名 ↔ tag）；新增发布 workflow 必须：解析不到成员的 tag 显式失败 + tag 版本与成员 `moon.mod` version 一致校验。
- workspace members 7 个（根 + 6 个 modules/nop-*，全部 MIT、0.1.0）；全树基线 wasm 431/431、js 411/411、wasm-gc 405+4、native 434+2（`NOP_PG_LIVE_TESTS` 未设）。
- 仓库无 git remote、无 mooncakes 凭据——CI 的 publish/dry-run 路径本机不可真跑，验证口径为：workflow YAML 可解析 + 步骤命令本机逐条实跑（publish/dry-run 除外，标注「需凭据」）。

## Goals

- 核对 `check.yml` garbled 门 `--blocking` 已在位（评审实测确认，无需改动该步骤）；test 步骤登记 unsupported 计数口径（保持 `moon test --target all` 一条命令即可，不加矩阵展开）。
- 新增 `.github/workflows/publish.yml`：仅 tag（`nop-*-v*`）触发——解析 module 目录（`modules/<module-short>`，无则 fail）→ 校验 tag 版本 == `moon.mod` version → 写 `MOON_CREDENTIALS` 到 `~/.moon/credentials.json`（chmod 600）→ `moon -C modules/<dir> publish --dry-run` → `moon -C modules/<dir> publish`（dry-run 与 publish 同 job 顺序执行；无凭据时 job 因缺 secret 显式失败）。
- 新增逐 module 发布就绪门禁（并入 check.yml 或独立 job）：workspace `moon check --deny-warn` + `moon fmt --check` + `moon test --target all` + `moon package --list` 输出留存供人工审阅（artifact 或日志）；不含 publish（§4.5：PR 门禁不跑 publish）。
- owner §4.5 的「当前 check.yml 未运行 garbled --blocking」现状句按本次修正同步（current-tense）。

## Non-Goals

- 不真发布、不建 remote、不回填 `repository = ""`（回填等 remote 落地，随首个 release 执行）；不跑 WI19 汇总复核。
- 不改 `check.yml` 的 OS 矩阵结构（双 OS 保留）。

## Task Route

- Type: `implementation-only change`（CI 配置 + owner 文档现状句）
- Owner Docs: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.5（现状句）
- Skill Selection Basis: 同前序 WI 模式

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `ci-yaml-parse` | `python3 -c "import yaml,sys;[yaml.safe_load(open(f)) for f in sys.argv[1:]]" .github/workflows/check.yml .github/workflows/publish.yml`（评审时实测：本机 PyYAML 可用、对现有 check.yml 解析 exit 0；覆盖全部 workflow 文件，新增 workflow 落盘后一并纳入） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-26-2110-wi3-ci-and-publish-gates-plan.md` |

## Phase 1 — check.yml 修正 + package --list 审阅步骤

Targets: `.github/workflows/check.yml`

- [x] Verify: garbled 步骤 `--blocking` 在位（age-docs job 内；评审实测已在位，不改动则记录「已符合」即可）。
- [x] Add: `moon package --list` 审阅步骤（moonbit job 末尾，输出留存日志；人工审阅属发布流程，CI 只产出清单）。
- [x] Proof: `ci-yaml-parse` 过；`moon package --list` 本机实跑 exit 0（清单含 workspace 成员）。

Exit Criteria:

- [x] check.yml 语义与 owner §4.5 门禁清单一致。

## Phase 2 — publish.yml（tag 触发发布门）

Targets: `.github/workflows/publish.yml`

- [x] Add: workflow（`on: push: tags: ['nop-*-v*']`；单 job）：checkout → setup-moonbit（同版本）→ 解析 tag → module 目录存在性校验（无则显式 fail）→ tag 版本 vs `moon.mod` version 一致校验（不一致 fail）→ 凭据落盘（`MOON_CREDENTIALS` secret → `~/.moon/credentials.json`，`chmod 600`；secret 缺失即失败并输出指引）→ `moon -C modules/<dir> publish --dry-run` → `moon -C modules/<dir> publish`。
- [x] Proof: `ci-yaml-parse` 过；解析/校验步骤的 shell 逻辑本机以假 tag 名（如 `nop-core-v0.1.0` 与 `nop-nope-v9.9.9`）做 dry-run 式纯脚本预演（不真跑 publish），记录断言结果。

Exit Criteria:

- [x] publish.yml 覆盖 §4.5 第 2/3 条全部强制项（tag 约定、一致性校验、显式失败、凭据形态、仅 tag 触发）。
  - 注：`nop-*-v*` glob 也会匹配根 module 名 `nop-moonbit-v…`，但根 module 无 `modules/nop-moonbit` 目录，解析步骤会显式 fail——符合 §4.5「根不进发布 tag 空间」的守门意图，无需额外排除。

## Phase 3 — owner 文档现状句与回执

Targets: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.5、本计划、`docs/logs/2026/12-26.md`

- [x] Fix: §4.5 两处过期现状句（「check.yml 未运行 garbled 脚本」「只有 push/PR、没有 tag 触发或 publish job」）改为已建立的 current-tense 口径（garbled --blocking 已在 check.yml、publish.yml 已建，dry-run/publish 仅 tag + 凭据 job）。
- [x] Add: 日志一节 + 计划回执（Executor 单行合法；Closure 留独立审计）。
- [x] Proof: 全部 verify 命令 exit 0。

Exit Criteria:

- [x] `plan-check` exit 0（delivery-ready）。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code>` 行；publish/dry-run 不可本机执行的事实与替代证据（YAML 解析 + 脚本预演）在 Verification 注记，不虚报 pass）

- pass moon-check exec-wi3-1-1 exit=0
- pass moon-fmt exec-wi3-1-2 exit=0
- pass moon-test-all exec-wi3-1-3 exit=0
- pass age-docs exec-wi3-1-4 exit=0
- pass plan-check exec-wi3-1-5 exit=0
- pass ci-yaml-parse exec-wi3-1-6 exit=0
- pass moon-package-list exec-wi3-1-7 exit=0
- NOTE（moon-test-all 口径）：`NOP_PG_LIVE_TESTS` 未设；wasm 431/431、js 411/411、wasm-gc 405+4 unsupported、native 434+2 unsupported，与基线一致；age-docs 为 references + timeliness + garbled `--blocking` 三连跑。
- NOTE（moon-package-list 口径）：清单含全部 workspace 成员（modules/nop-core … nop-graphql-schema）；本机实测清单输出走 stderr（stdout 仅最终 `Package to …` 行），exit 0。
- NOTE（替代证据，非真跑 publish）：tag 解析/校验 shell 逻辑本机预演（2026-12-26，exec-wi3-1-8）：`nop-core-v0.1.0` 断言 OK（解析 module=nop-core version=0.1.0，目录存在、`moon.mod` version 一致）；`nop-nope-v9.9.9` 断言 OK（显式 fail：无 modules/nop-nope 目录）；另验 `nop-moonbit-v0.1.0` 断言 OK（显式 fail：根 module 无 modules/ 目录，符合 Phase 2 Exit Criteria 注记）。publish/--dry-run 未本机真跑（无 remote/凭据，预期 exit 255「Registry login is required」），真实 CI 运行验证 deferred（见 Deferred But Adjudicated）。

## Independence Record

- Plan author: lead · Plan review: wi3-plan-reviewer · Executor: exec-wi3-1 · Closure audit: wi3-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261226-2026-12-26-2110-wi3-ci-and-publish-gates-plan-1-a3f19c02 to wi3-plan-reviewer
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-2110-wi3-ci-and-publish-gates-plan-1-a3f19c02
  （独立冷启动复核通过：范围恰为 WI3——check.yml 门禁核对 + package 清单步骤 + publish.yml + owner §4.5 现状句同步；WI19 dry-run 汇总复核、remote 创建、`repository=""` 回填均显式 Non-Goal/Deferred，与 roadmap WI3 行（Deliverable `.github/workflows/`，Owner §4.5/§5.4，deps WI2）及 §5.4 step 6 一致；§4.5 ¶1-3 与 CI 认证段强制项逐条对照 publish.yml 步骤——tag 约定 `<module-short>-v<version>`、无成员 tag 显式 fail、tag 版本 == `moon.mod` version、凭据 secret→`~/.moon/credentials.json` chmod 600、`--dry-run`→`publish` 同 job、仅 tag 触发、PR 门禁不跑 publish——全部覆盖；评审修正 draft 三处事实/可执行性瑕疵：① baseline 与 Phase 1 原称「garbled 未带 --blocking，本期修正」，实测 `.github/workflows/check.yml` garbled 步骤已带 `--blocking`，改为核对项并把修正对象改指 owner §4.5 过期现状句；② `ci-yaml-parse` 原为「执行者选定解析器」的松绑定且示例命令（`require('/dev/null')`、`yaml.safe_all`）不可运行，违反验证真实性规则，已钉死为本机实测可用的 PyYAML 一行命令（对现有 check.yml 解析 exit 0）；③ 补 `nop-moonbit-v*` glob 会匹配根 module 但被解析 fail 步骤守住的注记；诚实验证口径符合 AGENTS 规则 8——publish/dry-run 因无 remote/凭据不可本机真跑，替代证据（YAML 解析 exit 0 + 假 tag 脚本预演）被显式声明且不虚报 pass，`moon fmt --check`、`moon package --list` 均为 project-context/owner 实命令且本机可跑。）

## Execution

- Executor: exec-wi3-1
- 2026-12-26（exec-wi3-1）：Phase 1 核对 garbled `--blocking` 已在位（未改动该步骤，符合评审修正口径），moonbit job 末尾加 `moon package --list`；Phase 2 落 `.github/workflows/publish.yml`（tag-only，六步：解析 / 目录校验 / 版本校验 / 凭据落盘 chmod 600 / dry-run / publish，setup-moonbit 与 check.yml 同版本）；Phase 3 修 owner §4.5 两处过期现状句 + 本回执 + 日志。全部 verify 命令实跑 exit 0。
- 偏差：无范围偏差。注记两点：① `moon package --list` 的清单输出本机实测走 stderr（stdout 仅最终 `Package to …` 行），workflow 步骤 `run: moon package --list` 的输出仍完整留存 GitHub Actions log，无需改写；② publish/dry-run 不可本机真跑的事实按计划以 YAML 解析 + 假 tag 脚本预演作替代证据（见 Verification NOTE），未虚报 pass。

## Closure

- dispatch audit #audit-20261226-2026-12-26-2110-wi3-ci-and-publish-gates-plan-1-c47a90e2 to wi3-closure-auditor
- accepted #audit-20261226-2026-12-26-2110-wi3-ci-and-publish-gates-plan-1-c47a90e2: pass — cold closure audit by wi3-closure-auditor (actor audit-wi3-1, distinct from exec-wi3-1 / wi3-plan-reviewer), 2026-12-26, repo main @ f8de4c9, delivery uncommitted: 实跑全部 verify keys exit=0 —— ci-yaml-parse（PyYAML 解析两 workflow）、moon check --deny-warn、moon fmt --check、moon test --target all（NOP_PG_LIVE_TESTS 未设：wasm 431/431、js 411/411、wasm-gc 405+4 unsupported、native 434+2 unsupported，与 NOTE 口径一致）、moon package --list、age-docs 三连（references/timeliness/garbled --blocking）、plan-status --check（receipt integrity PASS；delivery-ready 待本 closure 收据后生效）。实质复核 §4.5：check.yml 仅新增 package-list 步骤、garbled 门 `--blocking` 在位、双 OS 矩阵未动；publish.yml tag-only（`nop-*-v*`）、module 目录缺失显式 fail（含根 tag `nop-moonbit-v*` 拒绝）、tag 版本==`moon.mod` version、`MOON_CREDENTIALS`→`~/.moon/credentials.json` chmod 600 + 空 secret 显式 fail 指引、dry-run→publish 同 job、setup-moonbit pin 与 check.yml 一致（04293a8a / 0.1.20261207）。独立重做假 tag 预演：`nop-core-v0.1.0` OK（nop-core / 0.1.0，版本一致）、`nop-nope-v9.9.9` fail（无 modules/nop-nope）、`nop-moonbit-v0.1.0` fail（根 module 无 modules/ 目录）、另验 `nop-core-v9.9.9` fail（版本不一致）。owner §4.5 两句现状口径 current-tense 且与实际 workflow 一致；日志一节在 `docs/logs/2026/12-26.md`；无 commit。
- pairing-gap note: Closure 无本审计的 dispatch 行（`dispatch audit #audit-…-1-…`）；以上为合法结论收据，dispatch 行由 coordinator 补录，收据 ID 中 nonce `c47a90e2` 为审计自生成。旁注（不阻塞）：Independence Record 的 Executor 名记为 `wi3-executor`，Execution 段为 `exec-wi3-1`，同一执行者两种拼写，建议 coordinator 统一。
## Deferred But Adjudicated

（`repository = ""` 回填 → remote 落地后首个 release；`moon publish --dry-run` 全 module 汇总复核 → WI19；真实 CI 运行验证 → remote/PR 存在后）
