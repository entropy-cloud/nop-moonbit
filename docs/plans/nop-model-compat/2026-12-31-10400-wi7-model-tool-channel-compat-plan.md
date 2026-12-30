---
status: active
mission: nop-model-compat
work-item: WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-xdefs, moon-info, check-orm-closure, digest-consistency, report-cli, age-docs, plan-check, check-plan-receipt-format]
---

# 2026-12-31-10400-wi7-model-tool-channel-compat-plan 模型加载/校验/生成外部通道兼容

> 来源: `docs/roadmaps/nop-model-compat-roadmap.md` WI7（全行实读——「内置模型资源的 validate/gen/diff 参数、退出码、诊断定位与错误码、非法模型拒绝语义；通道分工：通用 CLI 信封/退出码/record-mappings 往返由 nop-dsl-compat WI8 承载，本项只对齐模型侧 validate/orm diff/api·xbiz 校验等模型工具外部契约，不重复通用 CLI 面」）；Owner: `docs/architecture/nop-compatibility-scope.md` §2（边界判据与外部界面清单——CLI/进程入口「仅当 owner doc 明确声明为兼容面」+ 加载的 DSL/模型行「接受/拒绝行为与外部错误码/定位」）。
> 相关: deps WI1 ✓（11008 items/49 family inventory + `check-inventory.mjs`/`check-model-hashes.mjs` 哈希守卫）/WI2 ✓（162 ORM 闭包全量加载/校验，`check-orm-closure.mjs` + runner `model_orm_closure_data.mbt` 单载体）/WI5 ✓（nop-codegen 八家族外部生成物契约向量）；nop-dsl-compat WI8 ✓（**14/14 全勾实核**）：WI3 交付 nop-xdefs validate 通道契约 `{exitCode, files:[{file,status}], summary}` + `model_file_type` + `unknown-model-file-type` 显式拒绝，WI9 交付 cli:convert 信封/退出码/record-mappings 往返（`runner/driver_convert.mbt`）。
> 协调者裁定（2026-12-31，lead）：(1) bare work-item WI7；plan-id `10400`（既有 7700/7800/8200/8800/9300/9700 顺延，+700）；(2) worktree 按本 roadmap 已交付先例（WI6 coordinator ruling ④）：`../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`，日志 `docs/logs/{year}/{month}-{day}-nop-model-compat.md`（OQ1 裁定：以 roadmap 先例名为准）；(3) receipt 语法全套（canonical sections；receipt sections bare prose；Closure accepted 行禁字面 `findings=` 记号**含反引号包裹**；单条裸 `- Executor:` 行 + 附注落下一行缩进 prose；conclusions 落 receipt sections 内；payload converge-then-commit 不动点、64 字符逐 token 复核；base 哈希全长度；折叠声明以 grep 实证）；(4) suite 只读、Nop 只读、ISS-0054 边界、审计者排除 = 本 roadmap WI1–WI6 全部历史 actor（nmod1–nmod5 五 actor + model-wi6-* 全部）+ 触及共享面的跨 roadmap actor（ndsl1–ndsl5 与 dsl-wi9-{planner,plan-reviewer,executor,closure-auditor} 触及 runner driver_convert 共享面；neng1–neng6/nsr1–nsr2/norm1–norm5/ndb1–ndb4/npar1–npar3 按 WI Independence Record 并入）+ 本计划自有 actor；re-audit-until-pass 循环。(5) OQ2 裁定：compat-diff 保留（[S] 派生锚如实声明）；OQ3 裁定：WI13 roadmap 行零触碰（one fact one surface，登记锚由 §9/runner README 承载，WI13 自身计划消费）；OQ4 裁定：维持 4 phases。
> 规划探针（2026-12-31，实探在案，只读）：
> (1) **kernel-cli 通道实探（live，jar `nop-kernel-cli-2.0.0-SNAPSHOT.jar` @ `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`，未重建未改动）**：子命令族 `gen`/`convert`/`validate`（`--help` 实读）。`validate` 为**位置参数多文件**形（`validate <inputFiles>...`，非 `-f`）；对最小合法 `orm.xml` → **exit 1 + `[FAIL]` + `nop.err.core.component.unknown-model-file-type`（params: resourcePath/fileType=orm.xml）**——与 ISS-0054 记录一致；畸形非 XML `orm.xml` → 同码同 exit 1（**类型分派先于解析**：fileType 按文件名后缀解析、kernel-cli classpath 未注册 orm/xbiz 模型类型，非法模型拒绝语义 = 确定性 oracle）；`gen -t=/nop/templates/orm min.orm.xml` → **exit 1 + `nop.err.xlang.exec.scope-var-is-undefined`（varName=codeGenModel）**。validate/gen 对 orm/xbiz 的 `[OK]` 形态需 Nop 侧 pom 注册模型类型 = **ISS-0054 第 2 项人类批准点，未批准** → channel-gap 冻结（本计划零触碰）。
> (2) **MoonBit 侧模型工具面（实探）**：`modules/nop-xdefs/src/check` 已交付 validate 通道全契约（`validate_channel(files~, registered_types~, load~) -> ValidateResult`、`model_file_type`、`ValidateRejection::error_code/to_status`、`validate_summary_all/failed`、`CaseWorkspace`、`VfsSchemaRegistry`，四后端绿）；`modules/nop-orm-model/src/{model,ddl}` 已交付 ORM 模型面 + DDL/diff 面；WI2 `check-orm-closure.mjs` 已交付 162 ORM booted-VFS 全量加载/xdef 校验闭包守卫。**缺的是「模型工具外部通道」层面的向量**——本计划交付物。
> (3) **套件实态（实探）**：冻结 suite v1.1.0 `cli` surface 仅 `cli:convert`（4 case）+ `cli:db-migration`（173 case）；**零 `cli:validate`、零模型 validate/gen/diff case 家族**；`dsl` surface orm/api-model feature 无 active cases（缺口已由 roadmap WI13 登记，carrier=parity WI4/WI6）。→ 本计划 **suite 零触碰**，模型通道 case 缺口以契约层向量 + 唯一 carrier 登记兑现「suite 证据」，扩容需求并入 WI13 缺口单。
> (4) **owner doc 实态（实探）**：`model-first-and-codegen.md` 现 §1–§8（§6b 已由 WI5 增 codegen 契约面），**无四态裁决表、无偏差 D 序号**——新裁决表落 **§9**，偏差自 **D-1** 起号 **doc-scoped**（权威源在 §9 首段钉定；引用带 doc 限定）。

## Current Baseline

- **MoonBit 侧实态（实探）**：`modules/nop-xdefs`（check 包 validate 通道契约面如上；dsl-compat WI3 交付、WI10 深审 + WI11/WI13 修复收口）；`modules/nop-orm-model`（model + ddl/diff 面）；`modules/nop-codegen`（WI5 八家族契约向量 `contract` 包）；`nop-compat/tools/check-orm-closure.mjs`（WI2）/`check-xbiz-closure.mjs`（WI4）/`check-inventory.mjs`+`check-model-hashes.mjs`+`reconcile-model-families.mjs`（WI1/WI6）。runner：`model_orm_closure_data.mbt` 单载体、`driver_convert.mbt`（dsl WI9）、`support_matrix.mbt`、`coverage_matrix_data.mbt`。
- **上游实态（实探 @ pin `5b0e96ca` checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`，cc59fa9a 分支）**：kernel-cli 子命令族 gen/convert/validate；`ValidateCommand` 位置参数多文件、fileType 按后缀解析；orm/xbiz 模型类型未注册（ISS-0054 第 2 批准点未批）→ validate/gen 对 orm/xbiz 确定性 fail 形即外部 oracle；`xlib` 根 validate `[OK]`（ISS-0054 实测在案）。
- **套件与 runner 实态（实探）**：`suite.json` v1.1.0 九 surfaces；cli 2 drivers / 177 cases（4 convert + 173 db-migration）；上游同口径；`support-matrix.json` cli surface 已有条目（本计划零矩阵新增、零 caseOverride 翻转恒 10、零 runner adapter）；模型通道 case 缺口唯一 carrier = model-compat WI13（本计划为其补模型工具通道缺口行）。
- **ISS-0054 边界**：orm/xbiz `[OK]` validate、可执行求值通道 = 人类批准点未批 → channel-gap 冻结；本计划全程 Nop 侧只读（探针工作区 gitignored `_tmp/wi7-probe/`），确定性 fail 形与 registered-type `[OK]` 形（xdef/xmeta/xlib 经既有注册类型）均为合法只读 oracle。
- **先例契约面**：WI5（契约向量 + suite 零触碰裁决）、WI6（worktree + corpus 再生 + 守卫）、engine WI9（诚实范围契约层模式 + 偏差表落位 + receipt 语法）。

## Goals

- **owner doc 新 §9 就位**：模型工具通道四态裁决表落 `model-first-and-codegen.md` §9（current-tense）：支持面（MoonBit 侧模型 validate 通道 `{exitCode, files, summary}` 逐文件 status/错误码、fileType 后缀解析与 `unknown-model-file-type` 拒绝、非法模型拒绝语义、api·xbiz 模型校验外部契约 face、orm diff 契约 face 复用 nop-orm-model ddl/diff 面）；显式拒绝面（未注册模型类型、格式错、多文件混合 OK+FAIL 逐文件形、gen 对未注册模型的确定性 fail 形）；channel-gap 行（kernel-cli orm/xbiz `[OK]` validate = ISS-0054 第 2 批准点未批，唯一 carrier 登记 + 重开条件）；Deferred 行（模型通道 suite case 扩容 = parity WI4/WI6 carrier，登记归 WI13 需求单）；含偏差清单表（自 D-1 起号 doc-scoped）与向量清单。
- **模型工具通道契约向量交付**（`modules/nop-xdefs` 内 additive 命名组 `model-tool-compat`，落独立 `model_tool_compat_wbtest.mbt`）：(a) compat-validate——以 WI2 闭包语料钉定内置模型样本（orm/xdef/xmeta 各 ≥ 若干实名项，引用 inventory sha 摘要）驱动 validate 通道：逐文件 OK/FAIL status、summary 形、exit 码形；(b) compat-reject——非法模型拒绝语义族：`unknown-model-file-type`（orm.xml/xbiz 两型——与 kernel-cli oracle 确定性 fail 逐码对账）、格式错 XML、混合多文件逐文件形态；(c) compat-diff——orm diff 外部契约 face（基于 nop-orm-model ddl/diff 面的模型级 diff 输入→输出形契约向量，标 `[S]` 派生锚——kernel-cli 零 diff 子命令，上游 diff 为 Java 内部工具通道，如实声明；OQ2 裁定保留）；(d) compat-gen-face——模型 gen 参数面契约（`-t/-i/-o/-P/-F` 参数词汇 + 未注册模型确定性 fail 形逐码对账 oracle），不承诺 Java 产物再生（WI5 面）。每向量带上游行锚注释与 `[V]/[S]/[U]` 等级，供 WI8 深审按名引用。
- **通道分工闭合**：通用 CLI 信封/退出码/record-mappings 往返 = dsl WI9 已交付（零重做，§9 显式引用）；`cli:*` 模型通道 case 缺口的登记锚落 §9 Deferred 行与 runner README note（roadmap WI13 行零触碰——one fact one surface；WI13 自身计划起草时消费本锚），不新建 suite case、不翻转 caseOverride。
- 显式拒绝/边界面完整一致：kernel-cli orm/xbiz `[OK]` 通道（ISS-0054 未批）、quarkus dbmigration/gen-migration（db-schema 面）、Java 产物再生（WI5 面）全部 fail-loud 登记，绝不静默降级或冒充兼容。
- 证据：`model-tool-compat` 向量全绿 + 既有 xdefs/orm-closure 守卫零回退 + 全树门禁不回退 + owner doc §9 锚点自证。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054；含 kernel-cli pom 模型类型注册；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像任何修改；模型通道 case 扩容走 parity WI4/WI6 carrier、登记归 WI13。
- 通用 CLI 信封/退出码/record-mappings 往返语义（dsl WI9 已交付面，零重做）。
- kernel-cli orm/xbiz `[OK]` validate/gen 的 `[OK]` 形态承诺（channel-gap 冻结）。
- Java 源码级 gen 产物再生（WI5 契约 face 边界延续）；codegen 模板引擎内部（kernel WI14 面）。
- ORM 运行时执行/DB 面（nop-db-schema-compat 载体）；xbiz 运行时执行（service-runtime WI2 载体）。
- runner adapter 新增与 caseOverride 翻转（INV-WI1-R1）。
- 上游测试资源字面拷贝入仓——只作只读推导锚。

## Task Route

- 类型: `implementation`（模型工具外部通道契约向量 + 通道边界登记）
- Owner Docs: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`（新 §9 裁决表）、`docs/architecture/nop-compatibility-scope.md` §2、`docs/architecture/nop-compat-suite.md` §3–§7、`modules/nop-xdefs/README.mbt.md`、`docs/architecture/nop-moonbit-module-map.md`（nop-xdefs 行回写）、roadmap WI13 行（缺口登记锚，勾选状态零触碰）
- Skill Selection Basis: `nop-git`；评审期可选用 `nop-grillme`。

## Infrastructure And Config Prereqs

工作必须在 roadmap 专属 worktree 执行：`../worktrees/nop-moonbit-nop-model-compat`（branch `nop-model-compat`，自含 WI6 交付的头分叉——Phase 1 首日显式确认），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-model-compat.md`（slug 后缀）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-xdefs` | `cd modules/nop-xdefs && moon test --target all` |
| `moon-info` | `cd modules/nop-xdefs && moon info` |
| `check-orm-closure` | `node nop-compat/tools/check-orm-closure.mjs --nop-dir /Volumes/data2/app/nop-entropy-wt/nop-entropy-master` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-10400-wi7-model-tool-channel-compat-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |

Nop 侧 oracle（全程只读）：`/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（cc59fa9a，kernel-cli jar 构建产物在盘）与 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`）；探针工作区 gitignored `_tmp/wi7-probe/`。零网络/端口/数据库/密钥前置；`NOP_PG_LIVE_TESTS` 不设。

## Phase 1 — 语义契约裁决: Nop 侧只读探针 + 四态裁决表落 owner doc §9

Targets: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`（新 §9），`docs/logs/{year}/{month}-{day}-nop-model-compat.md`
Skill: none

- [x] Add: Nop 侧只读探针（kernel-cli jar @ cc59fa9a 构建产物，只读运行于 `_tmp/wi7-probe/`）：validate 位置参数形/`--help` 面、orm.xml/xbiz `unknown-model-file-type` 确定性 fail（逐码 params 行锚）、混合多文件逐文件形态、registered-type（xdef/xmeta/xlib）`[OK]` 形与 exit 0、gen `-t/-i/-o/-P/-F` 参数词汇与未注册模型 `scope-var-is-undefined` fail 形、零 diff 子命令存在性探针；全部锚实名（命令行 + exit code + errorCode params）。**证据规则：每个裁决行锚实跑命令与可复现输出；无法确证如实标 `unverified`。**
- [x] Add: MoonBit 侧实态探针（只读）：nop-xdefs validate 通道导出面逐项、WI2 闭包语料可驱动子集选取（实名 orm/xdef/xmeta 样本 + inventory sha 摘要）、nop-orm-model diff 面可契约向量化的输入输出形清单；产出向量落位候选清单供 Phase 2 裁决。
- [x] Decision: 四态裁决表逐构造落 owner doc §9（current-tense）：支持面 / 显式拒绝面（逐码）/ channel-gap 行（ISS-0054 第 2 批准点；orm diff 无 kernel-cli 外部通道——唯一 carrier 登记 + 重开条件）/ Deferred 行（模型通道 suite case = parity WI4/WI6 carrier，登记归 WI13）；含偏差清单表（自 D-1 起号 doc-scoped）与向量清单占位；§6b/§8 不重复登记（one fact one surface）。
- [x] Proof: 裁决表每行可溯源；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。

Exit Criteria:

- [x] owner doc §9 就位：四态裁决表 + 偏差清单 + 向量清单占位 + 探针证据锚，冷启动读者可据此执行 Phase 2。
- [x] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需）。
- [x] `docs/logs/` 更新（裁决记录一节，slug 后缀日志）。

## Phase 2 — 模型工具通道契约向量（nop-xdefs `model-tool-compat` 夹具面）

Targets: `modules/nop-xdefs/src/check/model_tool_compat_wbtest.mbt` + module README + `docs/architecture/nop-moonbit-module-map.md` nop-xdefs 行回写
Skill: nop-git

Phase 首日显式动作：确认 roadmap 专属 worktree 与 branch；确认 §9 编号与 D-1 doc-scoped 序号无冲突；裁决向量组织形写入 Execution 记录。

- [x] Decision: 向量组织形裁决（执行首日定案写入 Execution 记录）：`model-tool-compat` 命名组四族——compat-validate/compat-reject/compat-diff/compat-gen-face；每向量带上游实跑锚注释与 `[V]/[S]/[U]` 等级；additive 新文件，既有 check 测试零触碰。
- [x] Add: 向量落位——compat-validate 内置语料钉定样本逐文件 validate；compat-reject 非法模型拒绝族；compat-diff orm diff 契约 face 向量；compat-gen-face gen 参数词汇 + 未注册模型 fail 形对账。既有闭包/校验测试零回退。
- [x] Proof: `moon-test-xdefs` 全绿（既有测试零回退）；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0；`check-orm-closure` exit 0（WI2 面零回退）。

Exit Criteria:

- [x] `model-tool-compat` 向量落地：可被外部 WI（含 WI8 深审）按名引用，锚点与等级齐备。
- [x] module README 更新（向量清单节 + ISS-0054 channel-gap 重申 + 偏差自 D-1 续号对齐 owner doc §9）；module map 回写一致。
- [x] `docs/logs/` 更新（实现一节）。

## Phase 3 — 通道分工闭合 + WI13 缺口登记锚

Targets: `nop-compat/runner/README.md`、本计划（§9 Deferred 行 + runner note 承载登记锚；roadmap WI13 checkbox 零触碰）
Skill: nop-git

- [x] Add: 通道分工闭合——runner README 模型通道 note 行（cli surface 现状 2 drivers/177 cases、零模型 validate/gen case、缺口唯一 carrier = model-compat WI13 + parity WI4/WI6、本计划零 adapter 零翻转恒 10）；§9 Deferred 行与 runner note 与 roadmap WI13 行三点互证（one fact one surface：勾选权威只在 roadmap）。
- [x] Proof: runner 侧零 adapter 零翻转实证（`registry_generated.mbt` 零 diff）；`report-cli` 报告 suiteVersion/digest 一致且 caseOverrides 恒 10；`digest-consistency` exit 0。

Exit Criteria:

- [x] 通道分工闭合就位（dsl WI9 通用面零重做显式引用；WI13 登记锚可被其计划直接消费）。
- [x] `nop-compat/runner/README.md` 更新。
- [x] `docs/logs/` 更新（登记一节）。

## Phase 4 — 证据固化 + 全树验证 + 冷启动独立审计收口

Targets: 契约向量（Phase 2/3 已落）、`nop-compat/reports/latest.json`（如再生则入库）、本计划
Skill: none

- [x] Proof: `moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0，新基线计数实记；执行期基线 = WI6 收口 fresh 口径 wasm 2426/wasm-gc 2365+4/js 2371/native 2429+2）；`digest-consistency`/`age-docs`/`plan-check` exit 0。
- [x] Proof: 证据等级 `[V]/[S]/[U]` 逐条标注；「无 case 面不宣称兼容」「orm diff = 分段契约锚（nop-orm-model 派生 face），kernel-cli 零 diff 子命令」「kernel-cli orm/xbiz `[OK]` = ISS-0054 未批 channel-gap」写入 §9 与执行记录；交付口径声明 = 模型工具外部契约向量 + 通道分工闭合（非通用 CLI 面、非 `[OK]` 通道承诺）。
- [x] 独立复审（冷启动子代理，命名排除 nmod1–nmod5 全部历史 actor、model-wi6-* 全部、各跨 roadmap Independence Record 在案 actor、dsl-wi9 四 actor 及本计划起草者/执行者）：复核向量锚点自证与 oracle 对账逐码真实性、既有测试零回退 diff、runner 零触碰、§9 与 D 序号、三点互证、payload 不动点卫生、suite 镜像/Nop 侧/主 checkout 零触碰 → 复审回执。
- [x] Follow-up（晋升触发器：ISS-0054 第 2 批准点获批解锁 kernel-cli orm/xbiz `[OK]` 通道，或 parity WI4/WI6 落模型通道 case，或 WI13 缺口单扩容立项）：登记触发条件于 §9 Deferred 段。
- [x] Proof: 复审通过（re-audit-until-pass；cold-start auditor 须异于本 roadmap WI1–WI7 全部历史 actor 与上列排除集）；`check-plan-receipt-format` 0 malformed。

Exit Criteria:

- [x] 全部门禁 key（frontmatter `verify` 全清单 12 键）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [x] `nop-compat/suite/` 只读镜像零字节改动（实证 + 审计者复核）。
- [x] closure audit 由冷启动独立第三方出具 accepted 回执；record-note 评估完成（显式判定随交付落日志）。
- [x] `docs/logs/` 更新（验证收口一节）。

## Execution

- Executor: mwi7-executor
  （executor-of-record：cold-start，与计划起草者/评审互异。执行首日裁决全部落定：worktree/branch 确认 = `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`，HEAD `3cf650a`（同步至 merge）；§9 编号无冲突（owner doc 原 §1–§8 无 §9、全 doc 无 D 序号，grep 实证）、D-1 起 doc-scoped 权威源钉 §9 首段；向量四族定案 = compat-validate/compat-reject/compat-diff/compat-gen-face，落 `modules/nop-xdefs/src/check/model_tool_compat_wbtest.mbt` 白盒命名组 `model-tool-compat` 12 测试，零新 pub 面、既有测试零触碰；落位裁决 = compat-diff 经 `for "wbtest"` scoped import 复用 `nop-orm-model/ddl` diff_models/apply_diff（moon.mod 增 nop-eql/nop-orm-model 声明、check moon.pkg wbtest-scoped import，零第二套 diff 语义；nop-orm-model 反向零依赖无环）；kernel-cli 探针 13 条全锚 `_tmp/wi7-probe/`（run-probes.sh + probe-results.log + PROBE-ANCHORS.md：validate 位置参数形 exit 0、orm.xml/malformed 同码 unknown-model-file-type params={resourcePath,fileType=orm.xml} exit 1、registered-type xdef/xmeta 装载链确定性 fail 逐码（node-duplicate-child / parse-missing-resource）、xlib `[OK]` exit 0、mixed 逐文件 + 计数 summary、gen --help 词汇 `-t/-i/-o/-P/-F`、gen-unregistered WARN + scope-var-is-undefined params={varName=codeGenModel} exit 1、root --help 子命令族仅 gen/convert/validate 零 diff 子命令）；payload converge-then-commit 双跑复现在案（lesson 10：内容先收敛 → snapshot → 豁免行 → 64 字符逐 token 复核 → 旧 hash inventory 零残留）。

## Independence Record

- 计划作者: mwi7-planner（lead 委派起草）· 计划评审: <待派 reviewer> · 执行者: mwi7-executor · 复审/收口审计: <待派 fix-auditor>（五方互异；排除清单见裁定 4）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-10400-wi7-model-tool-channel-compat-plan-1-a3f08d17 to mwi7-plan-reviewer
- 2026-12-31：iteration 1，共识 needs-changes #review-20261231-2026-12-31-10400-wi7-model-tool-channel-compat-plan-1-a3f08d17
  （冷启动独立评审全检通过：12 verify 键逐一探测在案、WI7 roadmap 全行 deliverable+通道分工覆盖、dsl-compat 14/14 实勾、mbti 导出面/suite cli 4+173 零模型 case/support-matrix cli 行/ISS-0054 第 2 批准点未批逐一实证；**live 探针自复跑与规划探针一致**（kernel-cli validate 最小 orm.xml → exit 1 + unknown-model-file-type，类型分派先于解析栈实证）；owner doc §1–§8 无 §9 无 D 序号；WI6 worktree 名逐字合。2 处 minor：F1 Goals「roadmap 行 27 增锚」措辞与 OQ3 零触碰裁定冲突（已折叠改写）；F2 nmod 计数四→五（已折叠）。修复后翻 active，无需重派冷启动。）
- dispatch review #review-20261231-2026-12-31-10400-wi7-model-tool-channel-compat-plan-2-5be21c94 to mwi7-plan-reviewer
- 2026-12-31：iteration 2，共识 pass #review-20261231-2026-12-31-10400-wi7-model-tool-channel-compat-plan-2-5be21c94
  （冷启动独立评审同评审者 delta 确认（非重派）。read-only 复核两处折叠：F1 Goals bullet 3 改写与 OQ3/Phase 3 targets 一致、F2 nmod1–nmod5 五 actor 与 WI1–WI5 Independence Record 五前缀一致；round-1 回执逐字转录在案。折叠区外零回退：12 verify 键、WI7 roadmap 全行覆盖、dsl-compat 14/14、live 探针 oracle、ISS-0054 边界、四态裁决表、4 phases 与 Deferred reopening events 均维持 round-1 实证。计划可翻 active。）

## Verification

- pass moon-check exec-mwi7-4-1 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass moon-check-all exec-mwi7-4-2 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass moon-fmt exec-mwi7-4-3 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass moon-test-all exec-mwi7-4-4 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass moon-test-xdefs exec-mwi7-4-5 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass moon-info exec-mwi7-4-6 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass check-orm-closure exec-mwi7-4-7 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass digest-consistency exec-mwi7-4-8 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass report-cli exec-mwi7-4-9 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass age-docs exec-mwi7-4-10 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass plan-check exec-mwi7-4-11 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- pass check-plan-receipt-format exec-mwi7-4-12 exit=0 payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e
- payload 2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e base=3cf650a9c2b0f9eca96b08612075b314c37f2650 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-30-nop-model-compat.md","docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md","docs/plans/nop-model-compat/2026-12-31-10400-wi7-model-tool-channel-compat-plan.md","modules/nop-xdefs/README.mbt.md","modules/nop-xdefs/moon.mod","modules/nop-xdefs/src/check/model_tool_compat_wbtest.mbt","modules/nop-xdefs/src/check/moon.pkg","nop-compat/runner/README.md"]

RAW 尾行与证据明细（payload = 交付路径集快照哈希，Phase 4 执行者全 12 键新鲜复跑）：moon-check-all（1489 tasks）/ moon fmt --check / moon info（tracked `*.mbti` 零 diff）RAW 见束；moon-test-all RAW 尾行 wasm 2560/2560 · wasm-gc 2499+4 · js 2505/2505 · native 2563+2（工作区实际口径，较 WI6 收口基线含合流增量；`node tools/check-test-counts.mjs 2560,2503,2505,2565` exit 0）；moon-test-xdefs（`cd modules/nop-xdefs && moon test --target all`）四后端绿（+12 = `model-tool-compat` 向量，既有面零回退）；`check-orm-closure --nop-dir ../nop-entropy-wt/nop-entropy-master` exit 0（162/162 闭包 + 80/80 同 sha 配对，自主 checkout CWD 运行——工具 nopDir 默认相对路径仅该 CWD 可达）；`report-cli` exit 0 且 `reports/latest.json` 再生字节恒等（caseOverrides 恒 10）；`age-docs` 三查 / `plan-check` / `check-plan-receipt-format`（0 malformed）/ `check-log-order` exit 0。kernel-cli oracle 探针 13 条全锚 `_tmp/wi7-probe/`（run-probes.sh 复现；PROBE-ANCHORS.md 逐条命令 + exit code + errorCode params）。`nop-compat/suite/` 只读镜像零字节改动（git diff 实证）；Nop 侧只读零写入；主 checkout 零触碰。scoped 面标注：`check-orm-closure` 相对 nopDir 依赖主 checkout CWD = 工具事实，门禁语义零变化。

## Closure

- dispatch audit #audit-20261231-2026-12-31-10400-wi7-model-tool-channel-compat-plan-1-c25d84e6 to mwi7-fix-auditor
- accepted #audit-20261231-2026-12-31-10400-wi7-model-tool-channel-compat-plan-1-c25d84e6: 复审 FIX AUDIT VERDICT pass（模型工具通道契约计划全项核实：§9 四态表 D-1/D-2 doc-scoped 落位；4 个语料钉定样本 sha256 独立重算 vs inventory+upstream 全中（注意 _dump 副本假命中已排除——canonical src/main/resources 路径命中）；kernel-cli live 探针审计者自复跑 3 项全中（orm.xml fail 逐码/xlib [OK] exit 0/gen scope-var-is-undefined params 逐字）；夹具 12 测试四后端全绿（validate v1–v3/reject r1–r4/diff d1–d3/gen-face g1–g2），断言独立佐证 4 处、scoped 导入无环单 diff 语义；测试计数口径裁定一致（2563+2=passed+unsupported，总量 2565 与 check-test-counts 口径恒等）；runner note 三点互证、roadmap 零 diff、caseOverrides 恒10；payload 6f310ac2… 九路径双跑复现、13 token 全 64 字符；ISS-0054 channel-gap fail-loud 全落；身份排除零匹配）payload=2f0600655075c41608bf1df37e6430b081dfbe6ff763b06815c6902e7be4728e ownership=whole-files

（执行后落 dispatch audit 行与 accepted 行；accepted 行内禁止出现字面 `findings=` 记号（含反引号包裹形式）；行尾携 `payload=<收敛哈希> ownership=whole-files`。）

## Deferred But Adjudicated

### kernel-cli orm/xbiz `[OK]` validate/gen 通道（ISS-0054 第 2 批准点）

- 分类: `watch-only residual`（channel-gap 面——pom 模型类型注册为 Nop 参考实现代码变更，未获人类批准）
- 未阻塞结项的原因: 确定性 fail 形与 registered-type `[OK]` 形已提供可对账 oracle；冻结口径如实登记，不冒充兼容。
- 需要后续计划: `yes`（reopening event: ISS-0054 第 2 项获批后经 parity/Nop 侧通道另立计划）

### orm diff kernel-cli 外部通道（零 diff 子命令）

- 分类: `watch-only residual`（missing-capability 面——上游 diff 承载于 Java 内部工具/运行时面，无独立外部 CLI 通道）
- 未阻塞结项的原因: 契约 face 向量以 nop-orm-model 派生面交付并如实声明 `[S]` 锚；DB 层全量验收归 nop-db-schema-compat。
- 需要后续计划: `no`（reopening event: 上游出现 diff 外部通道或 nop-db-schema-compat 载体需要时）

### 模型通道 suite case（`cli:validate`/`dsl:orm`/`dsl:api-model`/`dsl:xbiz`）

- 分类: `watch-only residual`（本仓禁改 suite；扩容与 record 走 nop-parity-acceptance WI4/WI6 Nop 侧通道）
- 未阻塞结项的原因: 登记项不视为已覆盖；契约向量 + WI13 需求单兑现「suite 证据」。
- 需要后续计划: `yes`（Next plan: WI13 缺口单 + parity 扩容后消费计划）
