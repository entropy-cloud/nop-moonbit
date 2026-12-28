---
status: active
mission: nop-parity-acceptance
work-item: WI2
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-6300-wi2-parity-matrix-report-plan nop-compat runner support-matrix 与报告闭环

> Source: `docs/roadmaps/nop-parity-acceptance-roadmap.md` WI2；Owner: `docs/architecture/nop-compat-suite.md`（runner/matrix 面）、`docs/architecture/nop-compatibility-and-parity-testing.md`（CI 证据链）
> Related: deps WI1 ✓（adapter 执行循环已交付）；runner 已有 `support_matrix.mbt`/`support-matrix.json`/`report.mbt` 雏形——**本 WI 为闭环补齐，评审者须先盘点既有面再定增量**。

## Current Baseline

- moon.work 62 members；runner WI1 ✓（adapter 执行循环/registry/15 测试；状态模型 pass/fail/not-run/error+reason 枚举+聚合已冻结）。
- 既有 runner 面（**WI2 不得重复交付**，逐文件已核）：override 解析+case>surface>default 优先级+dangling-override 守卫（`nop-compat/runner/support_matrix.mbt` parse_support_matrix/matrix_entry_for/check_matrix_registry）；报告模型/四态聚合/status-reason 配对（`runner/report.mbt`）；report schema 在 **`nop-compat/suite/schema/report-1.json`**（非 runner/schema）；report-cli 为独立可执行 `nop-compat/report-cli`（`moon run nop-compat/report-cli`，机读 stdout）；五检链已在 `nop-compat/tools/ci-report.sh`（含 suiteVersion/suiteDigest vs suite.json 交叉检与 --self-test 负例）。
- **WI2 真实增量恰三项**：①仓库根 `tools/ci-report.sh` 薄包装（委托 `nop-compat/tools/ci-report.sh`，不重实现）；②carrier 唯一性守卫（今日 grep 零 carrier 概念）；③矩阵翻转工具（不存在）。

## Goals

- 扩展 `nop-compat/runner/`（WI1 形，不新建 module）——恰三项增量：
  - ①仓库根 `tools/ci-report.sh` 薄包装：委托 `nop-compat/tools/ci-report.sh` 五检链（五检字段面：schema=="nop-compat-report/1"；summary.pass/fail/not-run/error+聚合 summary.status；矩阵↔registry 逐 case 一致/无 dangling overrides；not-run 必带 reason ∈ host-unavailable/unsupported-backend/missing-capability；report↔suite suiteVersion/suiteDigest==suite.json）。
  - ②carrier 唯一性守卫：何种 override 条目须带 carrier（非 host-unavailable 的 fail/error/not-run 覆盖项）、校验点在 parse_support_matrix 与 dangling-override 守卫同层、关系文档化。
  - ③矩阵翻转工具面（override 方向翻转）。
  - `report-cli` 形态裁决：独立可执行 `nop-compat/report-cli` 维持不变，WI2 仅扩展输出列（backend 矩阵/命令证据），不改形态。
- 发布要件：README 更新（矩阵/报告面+降级表）、mbti 再生；全树门禁不回退；Nop 侧零触碰；生成物经 tools/embed-suite.mjs 再生（不手改）。

## Non-Goals

- 具体 surface driver 实现（各能力 roadmap）；外部系统 IO（宿主）；报告渲染 UI（宿主）。

## Task Route

- Type: `implementation`（扩展既有 runner 包：矩阵/报告闭环）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd nop-compat/runner && moon test --target all` |
| `moon-info` | `cd nop-compat/runner && moon info` |
| `ci-report` | `bash tools/ci-report.sh`（校验链五检 exit 0） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-parity-acceptance/2026-12-29-6300-wi2-parity-matrix-report-plan.md` |

## Phase 1 — 矩阵/报告闭环 + 全树验证

Targets: `nop-compat/runner/**`, `tools/ci-report.sh`, owner doc 状态同步, 本计划

- [x] Add: ①tools/ci-report.sh 薄包装 + ②carrier 唯一性守卫 + ③矩阵翻转工具面 + report-cli 输出列扩展 + 测试 + README 更新（既有面零重复交付）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`ci-report` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 矩阵/报告闭环就位、校验链绿、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照 owner doc 证据链要求逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-npar2-1-1 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass moon-check-all exec-npar2-1-2 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass moon-fmt exec-npar2-1-3 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass moon-test-all exec-npar2-1-4 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass moon-test-member exec-npar2-1-5 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass moon-info exec-npar2-1-6 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass age-docs exec-npar2-1-7 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass plan-check exec-npar2-1-8 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass ci-report exec-npar2-1-9 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437
- pass ci-report-self-test exec-npar2-1-10 exit=0 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437

- payload 187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437 base=558a31d33b408286ecae536a863cf7f46c2751d4 paths=["docs/logs/2026/12-29.md","docs/plans/nop-parity-acceptance/2026-12-29-6300-wi2-parity-matrix-report-plan.md","nop-compat/report-cli/main.mbt","nop-compat/runner/README.md","nop-compat/runner/matrix_flip_tests.mbt","nop-compat/runner/support_matrix.mbt","tools/ci-report.sh"]

## Independence Record

- Plan author: lead · Plan review: npar2-plan-reviewer · Executor: npar2-executor · 复审: npar2-reverifier · Closure audit: npar2-closure-auditor（互异、冷启动；与 WI1 五方及 npar1-* 全部互异）

## Draft Review Record

- dispatch review #review-20261229-6300-wi2-parity-matrix-report-plan-1-7c4e91ab to npar2-plan-reviewer
- 2026-12-29：iteration 1，共识 needs-revision #review-20261229-6300-wi2-parity-matrix-report-plan-1-7c4e91ab
  （冷启动独立评审，对照 roadmap WI2 行 + `nop-compat/suite/` 只读镜像 + `nop-compat/runner/`、`nop-compat/tools/`、`nop-compat/report-cli/` 已交付面逐项盘点。REQUIRED 修正项：①既有面盘点失实——Current Baseline/Goals 把矩阵 override、report schema、四态计数、矩阵↔registry 一致、not-run 词汇、suiteDigest 一致、report-cli、ci-report 链全部列为 WI2 增量，但这些已由 nop-compat-suite WI13 交付：override 解析与 case>surface>default 优先级在 `runner/support_matrix.mbt`（`parse_support_matrix`/`matrix_entry_for`），dangling override 守卫 `check_matrix_registry`；report 模型/聚合/状态-理由配对在 `runner/report.mbt`；report schema 在 `nop-compat/suite/schema/report-1.json`（非 runner/schema，路径须改）；`moon run nop-compat/report-cli` 入口已存在；五检链已在 `nop-compat/tools/ci-report.sh`（含 suiteVersion/suiteDigest 对 `suite/suite.json` 的交叉校验与 --self-test 负例）。真实 WI2 增量仅为三点，计划必须按此重锚，禁止重复交付：(i) 仓根 `tools/ci-report.sh`（当前不存在）——裁决为委托 `nop-compat/tools/ci-report.sh` 的薄 wrapper（复用教义），不重实现校验逻辑；(ii) carrier 唯一性守卫（全树无 carrier 概念：`support_matrix.mbt`/`check-support-matrix.mjs` grep 零命中，`support-matrix.json` 无 carrier 字段）；(iii) 矩阵翻转工具（全树无 flip 工具）。②五检必须逐步可验证枚举（字段名）：(1) report schema 常量 `schema=="nop-compat-report/1"`；(2) 四态计数 `summary.pass/fail/not-run/error` 与聚合 `summary.status` 一致；(3) 矩阵↔registry 一致（逐 case 状态=矩阵派生；无 dangling override）；(4) not-run 词汇（每条 not-run result 必带 `reason` ∈ `host-unavailable/unsupported-backend/missing-capability`）；(5) report↔suite 的 `suiteVersion`/`suiteDigest` 与 `suite/suite.json` 相等。③report-cli 入口不得留「单可执行面或函数入口按评审」开放——已裁决并交付为独立可执行面 `nop-compat/report-cli`（`moon run nop-compat/report-cli`，机器可读 nop-compat-report/1 stdout，禁解析 moon test stdout）；WI2 至多按需扩展其输出（suiteVersion/digest/后端矩阵/命令证据），不迁移形态。④矩阵 override 语义与 carrier 守卫形状须钉定：优先级 case>surface>default 已实现须复用；carrier 唯一性守卫形状（何种条目须带 carrier、唯一性在 parse 侧与/或 check-support-matrix --matrix 侧的校验点、与 dangling-override 守卫的关系）必须写明，不得留白。⑤WI1/WI3+ 边界补一句：WI2 只交付报告闭环与守卫机制，不实现任何 surface driver（各能力 roadmap）、不做 WI3 覆盖矩阵/缺口登记本体（carrier 登记消费属 WI3），不触 suite/expected（只读镜像）。确认项：independence 五方 `npar2-*` 互异且与 `npar1-*` 全互异；Non-Goals/exclusions 合规；`## Verification` 占位说明保留；verify keys/Infrastructure 表合规。修正后按同人复审通道 iteration 2 重报。）

- dispatch review #review-20261229-6300-wi2-parity-matrix-report-plan-2-b93d06e4 to npar2-plan-reviewer
- 2026-12-29：iteration 2，共识 pass #review-20261229-6300-wi2-parity-matrix-report-plan-2-b93d06e4
  （冷启动复评，对 iteration 1 四项 REQUIRED 逐一核对已落盘：①既有面盘点已重锚——Current Baseline 逐文件钉 WI13 已交付面为「不得重复交付」（support_matrix.mbt 三函数、report.mbt、schema 正确路径 `nop-compat/suite/schema/report-1.json`、独立 `nop-compat/report-cli`、`nop-compat/tools/ci-report.sh` 五检链含 --self-test），真实增量恰三项（①仓根 `tools/ci-report.sh` 薄包装委托不重实现；②carrier 唯一性守卫，grep 零今日属实；③矩阵翻转工具面）；②五检字段面已在 Goals① 内逐步枚举且与本评审逐字一致（schema=="nop-compat-report/1"、summary.pass/fail/not-run/error+聚合 summary.status、矩阵↔registry 逐 case/无 dangling、not-run reason 三枚举、report↔suite suiteVersion/suiteDigest==suite.json）；③report-cli 形态已裁决为独立可执行面维持不变、仅扩展输出列（backend 矩阵/命令证据），Phase-1 Add 框同步零重复交付；④carrier 守卫形状已钉定（须带 carrier 的条目范围=非 host-unavailable 的 fail/error/not-run 覆盖项、校验点与 dangling-override 守卫同层于 parse_support_matrix、关系文档化）且 Deferred But Adjudicated 补入 WI1/WI3+ 边界句（零 driver、零 WI3 覆盖矩阵/缺口登记实体、suite/expected 零触碰）。独立五方与 npar1-* 互异不变；`## Verification` 占位说明保留。PASS——可交 npar2-executor 独立执行。）

## Execution

- Executor: npar2-executor

- 2026-12-29（npar2-executor，冷启动独立执行，恰三项增量 + report-cli 列扩展，既有面零重复交付）：
  - ① 仓库根 `tools/ci-report.sh`（新）：8 行委托薄包装——`exec bash "$ROOT/nop-compat/tools/ci-report.sh" "$@"`，参数直通、exit code 经 exec 原样传播；零校验逻辑重实现。实测：`bash tools/ci-report.sh` exit 0（五检链全绿，pass=0 fail=0 not-run=220 error=0 aggregate=not-run）；`--self-test` exit 0（8 负例全拒）；未知参数 exit 2 原样传播。
  - ② carrier 唯一性守卫（`nop-compat/runner/support_matrix.mbt`）：`MatrixEntry` 增可选 `carrier : String?` 字段（parse 接受字符串形态、非字符串 typed Err）；守卫裁决——**须带 carrier 的条目 = caseOverrides 中非 host-unavailable 的 fail/error/not-run 覆盖项**（`carrier_required`：pass 免、not-run(host-unavailable) 豁免——宿主侧阻塞非端口缺口、fail/error 按同规则覆盖以备词表扩宽；surface/default 条目是整端口姿态声明而非逐缺口登记，不在守卫范围，故现有 `support-matrix.json` 零改动即合法）；**唯一性不变式**（roadmap WI2「carrier 唯一性」最小裁决，测试钉定）：同一 backend 内一个 carrier id 不得被多个可对同一 case 共激活的 override 条目认领——caseOverrides 按 case id 键控后共激活候选即同 backend 内不同 case id 认领同一 carrier，故钉定为「每 backend 每 carrier 至多一条 caseOverride 认领」；跨 backend 复用允许（独立端口）。校验点在 `parse_support_matrix` 内（`check_carrier_uniqueness`，typed Err 带路径诊断），与 `check_matrix_registry` 的 dangling-override 守卫关系已文档化：两者同为矩阵自洽守卫——dangling 检查相对 registry 故在 check 层，carrier 检查与 registry 无关故在 parse 层。JS 侧 `check-support-matrix.mjs` 尚不识 carrier 键（属 WI3 缺口登记载体，未越界改动）。
  - ③ 矩阵翻转工具面（同文件）：`serialize_support_matrix`（canonical 序稳定写出，键序 schema/suiteVersion/backends→default/surfaces/caseOverrides→status/reason/note/carrier）+ `flip_override(matrix, backend, id, not_run_carrier)`——按 case>surface>default 解析既有方向后经 caseOverride 写回：not-run→pass（reason 与 carrier 一并撤销，pass 不再认领缺口）、pass→not-run(missing-capability)（既有 carrier 保留，否则须 `not_run_carrier` 供给，缺失即 Err——翻转结果重过 parse 时受②守卫约束）；fail/error 为执行结果非声明，翻转即 Err；输入矩阵不原地变更，落地必须走 serialize→parse 同一路径。测试夹具全部经 flip 工具生成，support-matrix.json 零手改。
  - ④ report-cli 输出列扩展（`nop-compat/report-cli/main.mbt`，独立可执行形态不变）：新增两个**加法性**根级证据列 `backends`（逐 backend 矩阵摘要 default 状态/surfaces 状态表/caseOverrides 计数，经新 runner 面 `matrix_backend_columns`）与 `commands`（产出命令证据 `["moon run nop-compat/report-cli"]`）；nop-compat-report/1 核心面（schema/suiteVersion/suiteDigest/results/summary）逐字节不变，`validate-suite --report` 与 `check-support-matrix --report` 实测通过（二者对根级附加键宽容、对 results/summary 严封，schema `nop-compat/suite/schema/report-1.json` 零触碰）。
  - 测试：新增 `nop-compat/runner/matrix_flip_tests.mbt` 5 例（carrier 缺失 typed Err / carrier 合法+host-unavailable 豁免+pass 免+非字符串拒 / 同 backend 重复 carrier Err+跨 backend 允许 / flip 双向 round-trip 字节恒等+不动原矩阵+错误路径 / matrix_backend_columns 形态），白盒内联夹具同 runner 惯例。
  - README 更新：`nop-compat/runner/README.md` 模块表 `support_matrix.mbt` 行增补 WI2 面（carrier 字段/守卫/唯一性、翻转工具、matrix_backend_columns 证据列）。
  - 门禁（RAW，全实跑）：`moon check --deny-warn` exit 0；`--target all` exit 0；`moon fmt --check` exit 0；`moon test --target all` exit 0——wasm 1852 passed / wasm-gc 1813=1809 passed+4 unsupported / js 1815 passed / native 1857=1855 passed+2 unsupported（基线 1846/1807=1803+4/1809/1851=1849+2，均匀 +6，零回退）；runner 成员级 `moon test --target all` 同值；`moon info`（runner）再生 mbti 无意外 diff（*.mbti gitignored）；age-docs 三检 exit 0；`bash tools/ci-report.sh` exit 0、`--self-test` exit 0；`check-plan-receipt-format`（目录）exit 0；`plan-status --check` exit 0（pending-reverify 预期态）；`check-log-order` exit 0。
  - 偏差披露：① `nop-compat/reports/latest.json` 由 ci-report 第 6 步机械刷新（committed 汇总，运行时间戳变、四态计数不变）——属 mandated gate 实跑产物，未纳入 payload paths；② owner doc（`docs/architecture/nop-compat-suite.md`）状态同步未在本轮触碰（本执行者 touch surface 由派单钉定为 runner+wrapper+plan+log，文档同步留复审/收口轮）；③ README 更新以 `nop-compat/runner/README.md` 增补 WI2 面落实；④ `moon fmt --check` 全树在本轮 gate 实跑时 exit 0，但收口时全树重跑转红——red 全部落在 `modules/nop-config/src/source/`（并行 nop-dsl-compat 执行者的未跟踪在途文件，04:42 落盘，非本 WI 面）；HEAD 纯净 worktree 复跑 exit 0 证明本 delta 零 fmt 漂移；本 WI 面 Scoped `moon fmt --check nop-compat/runner nop-compat/report-cli` exit 0。


- 2026-12-29：复审 pass #reverify-npar2-reverifier-1-90a61222（npar2-reverifier 冷启动独立，五方互异，零编辑）：三增量范围守恒（git diff HEAD 逐行核——report.mbt 零改动/matrix_entry_for 优先级/dangling 守卫/四态聚合零语义触碰，support_matrix 删除行仅 carrier 加法性）；①wrapper 13 行纯委托（exec 传参，未知参数 exit=2 原样传播实测）；②carrier 守卫逐项核（pass 免/not-run 非 host-unavailable 必带/fail:error 覆盖、host-unavailable 豁免、caseOverrides 范围、parse_support_matrix 层 typed Err 与 check 层 dangling 守卫关系文档化、每 backend 每 carrier 至多一 caseOverride 不变式与计划钉定一致）；③翻转面（双向语义/拒翻 fail:error/深拷贝不原地/serialize canonical 键序）+report-cli 加法列（core nop-compat-report/1 五字段逐字节不变）；偏差①-③合理；实质抽查 pass（round-trip 字节恒等/缺 carrier/重复 carrier typed Err 实读）；门禁全实跑——scoped fmt exit 0 且 HEAD 纯净 worktree 全树 fmt exit 0（红全归并行 nop-config 在途文件，本 delta 零漂移）、隔离 worktree moon test 1852/1813=1809+4/1815/1857=1855+2 与计划逐字一致（主树 +12 为并行未跟踪测试非回退）、ci-report+--self-test exit 0、age-docs/receipt-format/plan-status(pending-reverify 预期)/log-order exit 0；snapshot 零漂移 payload=90a61222a4f27ca608f857e798816ff4451834c39ceca89cfb901e3b56ee1079 base=558a31d33b408286ecae536a863cf7f46c2751d4
## Closure
- dispatch audit #audit-npar2-closure-auditor-1-187258c4 to npar2-closure-auditor
- accepted #audit-npar2-closure-auditor-1-187258c4: 2026-12-29 WI2 runner support-matrix/报告闭环 冷启动独立收口审计 pass（npar2-closure-auditor 零编辑，HEAD 558a31d3）：snapshot 7 声明路径逐位复现 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437 base=558a31d3（复审回执后 coordinator 勾 Phase-2 框+回执散文 lesson-10 renewal，90a61222 为执行/复审时点历史值）；实质抽检全 pass（tools/ci-report.sh 15 行纯委托零重实现；carrier 字段/guard L122-130/carrier_required L146/pass+host-unavailable 豁免/check_carrier_uniqueness 于 parse L328 与 registry 相对 dangling 守卫分层面；flip 五测试字节恒等 round-trip+拒翻 fail/error+fixtures 全经 flip 零手改；report-cli 根级加法 backends/commands 列、core 五字段逐字节不变）；回执面 pass（10 pass 行语法/落位、复审回执 #reverify-npar2-reverifier-1-90a61222、Draft Review 2 iteration canonical（7c4e91ab needs-revision/b93d06e4 pass）、Executor/Independence 五方 npar2-* 且异于 npar1-*、log WI2 节、plan-status exit 0、receipt-format exit 0）；复跑——主树 moon check 2 errors 悉数在并行 nop-dsl-compat WI1 在途文件（非本交付），隔离 HEAD+7 文件 worktree：check/scoped fmt/ci-report/--self-test 全 exit 0、js 1815/1815（+6=5 flip+1 测试面，与计划 uniform +6 一致）、age-docs 三检 exit 0。roadmap WI2 勾选 post-commit（payload 外）。 payload=187258c410ed9cfebcce0c0414e758771593539577c9f35db8ba38c44da11437 ownership=whole-files



## Deferred But Adjudicated

（surface driver 实现 → 各能力 roadmap；外部 IO → 宿主；渲染 UI → 宿主；**边界**：WI2 只交付报告链+守卫机制——零 surface driver、零 WI3 覆盖矩阵/缺口登记实体、suite/expected 零触碰）
