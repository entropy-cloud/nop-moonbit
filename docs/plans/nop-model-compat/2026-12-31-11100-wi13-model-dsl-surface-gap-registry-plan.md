---
status: active
mission: nop-model-compat
work-item: WI13
verify: [digest-consistency, report-cli, age-docs, plan-check, check-plan-receipt-format, check-log-order]
---

# 2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan 模型面 dsl surface 套件缺口登记与扩容需求单

> 来源: `docs/roadmaps/nop-model-compat-roadmap.md` WI13（全行实读——「模型面 dsl surface 套件缺口登记与扩容需求单：对 `dsl:orm`/`dsl:api-model`/`dsl:xbiz` 等尚无 active cases 的模型加载/校验/Delta/继承/默认值场景形成缺口清单与 driver 契约需求（本仓禁改 suite/expected；扩容与 record 走 nop-parity-acceptance WI4/WI6 的 Nop 侧通道，登记项不得视为已覆盖）」）；Owner: `docs/architecture/nop-compatibility-and-parity-testing.md` §3–§5。deps WI1 ✓ / WI2 ✓ / WI3 ✓ / WI4 ✓（全勾实核）。
> 协调者裁定（2026-12-31，lead）：(1) bare work-item WI13；plan-id `11100`（既有最大 10400，+700）；(2) worktree `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`，日志 `docs/logs/{year}/{month}-{day}-nop-model-compat.md`；(3) receipt 语法全套（canonical sections；receipt sections bare prose；Closure accepted 行禁字面 `findings=` 记号含反引号包裹；单条裸 `- Executor:` 行 + 附注缩进 prose；payload converge-then-commit 不动点、64 字符逐 token 复核；base 哈希全长度；折叠声明以 grep 实证）；(4) suite 只读（零 case 新增、零 caseOverride 翻转、零 driver 契约文件改动）、Nop 只读（ISS-0054 边界）；(5) 审计者排除 = nmod1–nmod5 五 actor + model-wi6-* 全部 + mwi7 四 actor + 跨 roadmap Independence Record 在案 actor（ndsl1–ndsl5、dsl-wi9 四 actor、neng1–neng6、nsr1–nsr2、norm1–norm5、ndb1–ndb4、npar1–npar3）+ 本计划自有 actor；re-audit-until-pass；(6) roadmap WI13 勾选 = coordinator 专属。
> 规划探针（2026-12-31，实探在案，只读）：
> (1) **suite v1.1.0 dsl surface 实态（逐 case 实数）**：232 active cases——`dsl:xdef` 5、`dsl:xdsl` 5、`dsl:xlang` 2、`dsl:xmeta` 2、`dsl:xpl` 4、`dsl:xt` 4、**`dsl:orm` 1（orm-minimal-cli-gap，channel-gap 冻结形）**、**`dsl:api-model` 1（xbiz-minimal-cli-gap 冻结形）**。两者唯一 case 均为 `[FAIL]` + `unknown-model-file-type` 冻结快照，非 `[OK]` 覆盖；**无独立 `dsl:xbiz` feature 键**（parity WI4 通道裁决：xbiz 外部面由 api-model 契约承载，不新建契约）。
> (2) **driver 契约面实态**：`drivers/dsl/orm.md`/`api-model.md` 已声明 `orm.validate`/`xbiz.validate` action 词汇位（沿 `xdef.validate` §b 形：工作区复制 + `{exitCode, files, summary}` json-normalized）并显式登记 cli 通道不可达 → 首批 case = channel-gap 冻结形、「`[OK]` 形态 = ISS-0054 人类批准点」。ORM 语义经 graphql 投影两例、xbiz 经 graphql+http 投影两例部分承载。
> (3) **WI7 交付锚（消费，不重复登记）**：owner doc `model-first-and-codegen.md` §9 Deferred 行「登记归 WI13 缺口单」+ D-1/D-2（doc-scoped）；runner README model-channel note 三点互证；coverage_matrix 零 case 契约 carrier 守卫。**本计划 = 消费端**：Deferred 行兑现为具名需求单文档，§9/runner note 仅指针级回写，不新增登记事实。
> (4) **WI1/WI2 证据面（消费）**：inventory pin `8d1d72abfe` 10925 items/49 families/orm 162/xbiz 912/xmeta 1033/xdef 368（评审 F1 勘误口径）；WI2 `check-orm-closure.mjs` 162/162 MoonBit 侧闭包（裁决⑤：不宣称 suite 侧覆盖，缺口 carrier=parity-wi4）；WI7 夹具花名册四语料钉定样本可作 case 语料粒度先例。
> (5) **parity 通道实态**：parity WI4 ✓ batch-1（含模型面需求单承载职责）；WI6 未勾（scope=format/protocol）。**模型面后续批次 carrier 归属为 OQ1**。
> (6) **登记面裁决**：需求单落 `docs/requirements/`（stable name、current-tense；doc-organization 规则）；不建 machine-readable registry（消费方 WI8 按名读 doc 已足够——OQ2 备选留档）；roadmap WI13 勾选零触碰。
> (7) **OQ3 预裁**：162 ORM 全量 vs 代表性钉定——裁决规则落需求单 §2（沿 WI2 裁决⑤口径：闭包守卫背书全量性、suite 钉定代表形，执行期定案）；OQ4 裁定：零代码改动 → verify 不加 MoonBit 键（scoped 排除显式声明，非遗漏）。

## Current Baseline

- **套件实态（实探）**：suite v1.1.0 `65e812b8…`，九 surfaces/232 active cases；dsl surface 八 feature 键如探针 (1)；`support-matrix.json` 各 surface `not-run(missing-capability)` 口径不变；caseOverrides 恒 10。
- **MoonBit 侧证据实态**：WI1 inventory+哈希守卫、WI2 ORM 闭包守卫、WI3 api 结构校验、WI4 xbiz 加载/投影契约、WI5 codegen 八家族契约向量、WI6 核心族守卫、WI7 `model-tool-compat` 四族向量。**全部为 MoonBit 侧/契约层证据，不构成 suite 侧模型面 active-case 覆盖**。
- **ISS-0054 边界**：模型面 `[OK]` validate/gen 形态全部冻结于 channel-gap；当前可 record 合法形态 = 冻结 `[FAIL]` 形（确定性 fail oracle）与既有投影 case。
- **缺口单载体**：roadmap WI13 行（勾选权威）+ 本计划交付的需求单 doc（内容权威）；§9 Deferred 行与 runner note 为既有登记锚（本计划补具名指针）。

## Goals

- **需求单文档交付**：`docs/requirements/nop-model-dsl-surface-gap-requirements.md`（stable name，current-tense）两层内容：
  - **缺口清单（scenario 级）**——surface:feature × 场景维（加载/校验/Delta/继承/默认值/投影）逐格登记：现状/目标形态/阻塞条件/唯一 carrier/等级；行编号 `GAP-<FEATURE>-nn`；至少覆盖：`dsl:orm`——162 ORM 全量加载/校验（现 0 例 `[OK]`）、`x:extends` 继承链、`_vfs/_delta` 覆盖、默认值语义对账、ORM→codegen 投影 case；`dsl:api-model`——4 项 api family 逐项加载/校验、必需 `ext` 属性/API vs SPI 校验；`dsl:xbiz`（api-model 名下）——912 项加载/校验（pin 现值）、继承/gen-extends/post-extends、`bo:`/自定义动作/auth 声明校验、GraphQL/REST 投影扩容；`dsl:xmeta`——Delta/继承/默认值扩容（现 2 例 vs 1033 项族）；`dsl:xdef`——校验场景扩容（现 5 例 vs 368 项族）。每行携带「登记项不得视为已覆盖」。
  - **driver 契约需求**——逐 feature 声明扩容 case 的 action 词汇（复用既有词汇位，零新 action）、expected 形（`{exitCode, files, summary}` json-normalized）、语料选取口径（实名 + inventory sha256 钉定，WI7 先例；全量 vs 代表性裁决规则 OQ3）、record 通道（Nop 侧 recorder）、验收规则（登记项在 support-matrix/报告中 not-run/carrier 口径，永不计 pass）、ISS-0054 重开条件。
- **登记锚闭环**：§9 Deferred 行与 runner README model-channel note 补具名指针（指针级单行更新，事实零新增零重复）；roadmap 零 diff。
- **需求可消费性**：结构化到 WI8 深审可按 `GAP-*` 行号逐行引用、parity 后续 batch 逐项认领。
- **边界 fail-loud**：suite 零字节改动（实证）；Nop 只读；登记项不计覆盖；`[OK]` 形态不承诺；orm diff/gen 投影不越 WI5/WI7 已裁决边界。
- 证据：`digest-consistency`/`report-cli` exit 0（镜像零漂移实证）+ `age-docs`/`plan-check`/`check-plan-receipt-format` exit 0 + 需求单自证。

## Non-Goals

- `nop-compat/suite/` 只读镜像任何修改；扩容与 record 走 parity Nop 侧通道。
- Nop 参考实现任何代码变更（ISS-0054）；Nop 侧全程只读。
- 任何 MoonBit 代码/测试新增（本 WI 为登记/需求单；MoonBit 证据面 WI1–WI7 已交付——verify 键 scoped 排除显式声明）。
- runner adapter 新增与 caseOverride 翻转。
- suite 侧登记项视作已覆盖（登记 ≠ 覆盖）。
- 逐文件 10925 items 清单复制入需求单（scenario 级 + inventory 引用；inventory 为唯一全量权威）。
- xbiz 独立 `dsl:xbiz` 契约新建（parity WI4 通道裁决：api-model 契约承载）。
- roadmap 任何勾选变更（coordinator 专属）。

## Task Route

- 类型: `registration`（缺口登记 + 需求单文档；无实现面）
- Owner Docs: `docs/architecture/nop-compatibility-and-parity-testing.md` §3–§5、`docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md` §9（Deferred 行指针回写）、`nop-compat/runner/README.md`（note 指针回写）、`docs/architecture/nop-compat-suite.md` §3–§7
- Skill Selection Basis: `nop-git`；评审期可选用 `nop-grillme`。

## Infrastructure And Config Prereqs

工作必须在 roadmap 专属 worktree 执行：`../worktrees/nop-moonbit-nop-model-compat`（branch `nop-model-compat`），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-model-compat.md`（slug 后缀）。

| key | command |
| --- | --- |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan.md` |
| `check-plan-receipt-format` | `node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat` |
| `check-log-order` | `node tools/check-log-order.mjs` |

零网络/端口/数据库/密钥前置；Nop 侧 oracle 只读（pin `5b0e96ca` checkout，仅在需求单语料引用需要时只读探针）；`NOP_PG_LIVE_TESTS` 不设。无 MoonBit 编译/测试门禁（零代码改动——scoped 排除显式声明，非遗漏）。

## Phase 1 — 缺口清单裁决: 套件/守卫面只读探针 + scenario 缺口矩阵定稿

Targets: 需求单 doc 缺口清单节，`docs/logs/{year}/{month}-{day}-nop-model-compat.md`
Skill: none

- [x] Add: 族规模复核——以镜像 `nop-compat/suite/inventories/nop-builtin-models.json` 现值（pin `8d1d72abfe`：10925/49/orm 162/xbiz 912/xmeta 1033/xdef 368）复核全部族规模引用，禁沿用 WI1 旧 pin 时代计数（评审 F1）。
- [x] Add: 只读探针收口——`suite.json` v1.1.0 dsl surface 逐 feature case 分桶实数复核；`drivers/dsl/*.md` 八契约词汇位与 channel-gap 裁决行实读；WI7 `model-tool-compat` 向量与夹具花名册引用口径确认；WI1 inventory 族规模/WI2 闭包守卫结论引用确认；§9 Deferred 行与 runner note 逐字实读（指针回写锚定位）。
- [x] Decision: 缺口矩阵裁决——scenario 维 × feature 键逐格定稿：现状/目标/阻塞/carrier/等级；`GAP-<FEATURE>-nn` 命名规则定案；「全量 vs 代表性钉定」逐 feature 裁决（OQ3 预裁口径：闭包守卫背书全量性、suite 钉定代表形）；「登记项不得视为已覆盖」逐行携带。
- [x] Proof: 矩阵每行可溯源；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。

Exit Criteria:

- [x] 缺口矩阵定稿：冷启动读者可据此执行 Phase 2 需求单正文。
- [x] 「Owner-doc update required」评估落日志（指针回写在 Phase 2 本体；不新开 issue 则显式声明无需）。
- [x] `docs/logs/` 更新（裁决记录一节）。

## Phase 2 — 需求单文档交付 + 登记锚指针闭环

Targets: `docs/requirements/nop-model-dsl-surface-gap-requirements.md`、`docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md` §9（具名指针）、`nop-compat/runner/README.md`（具名指针）
Skill: nop-git

Phase 首日显式动作：确认 worktree 与 branch；确认 §9 行回写为指针级（grep 实证 diff 仅含 doc 路径注入）；确认 roadmap 零 diff。

- [x] Add: 需求单正文——§1 判定口径 → §2 缺口清单（逐行 `GAP-*` 编号）→ §3 driver 契约需求 → §4 扩容通道与批次归属（OQ1 裁定落档）→ §5 重开条件 → §6 消费方索引。current-tense，stable name。
- [x] Add: §9 Deferred 行与 runner model-channel note 各补一处具名指针；三点互证升级为四点（roadmap WI13 行 / §9 行 / runner note / 需求单），事实权威仍在需求单 + roadmap。
- [x] Proof: `digest-consistency` exit 0；`report-cli` exit 0 且 `reports/latest.json` 字节恒等（caseOverrides 恒 10）；suite 零字节改动 git diff 实证；roadmap 零 diff 实证；`age-docs`/`plan-check` exit 0。

Exit Criteria:

- [x] 需求单交付：WI8 深审可按 `GAP-*` 行号逐行引用；parity 后续 batch 计划可逐项认领。
- [x] §9 / runner note 指针回写完成（事实零新增）。
- [x] `docs/logs/` 更新（登记一节）。

## Phase 3 — 证据固化 + 冷启动独立审计收口

Targets: 需求单与指针回写（Phase 2 已落）、本计划
Skill: none

- [x] Proof: `verify` 全清单 6 键实跑 exit 0 并落 `## Verification` pass 行；scoped 排除面如实标注；证据等级 `[V]/[S]/[U]` 逐条标注。
- [x] 独立复审（冷启动子代理，命名排除 = 裁定 (5) 全集）：复核缺口矩阵逐行溯源真实性、「登记 ≠ 覆盖」逐行携带、suite/Nop/roadmap 三零触碰实证、指针回写事实零新增、需求单 current-tense 与 stable name 合规 → 复审回执。
- [x] Follow-up（晋升触发器）：ISS-0054 第 2 批准点获批；parity 后续 batch 认领模型面扩容项；WI8 深审 findings 裁定需求单增补。登记触发条件于需求单 §5。
- [x] Proof: 复审通过（re-audit-until-pass；cold-start auditor 须异于裁定 (5) 全集与本计划自有 actor）；`check-plan-receipt-format` 0 malformed。

Exit Criteria:

- [x] 全部门禁 key（frontmatter `verify` 全清单 6 键）实跑 exit 0；scoped 排除面如实标注。
- [x] `nop-compat/suite/` 只读镜像零字节改动（实证 + 审计者复核）；Nop 侧只读零写入；主 checkout 零触碰；roadmap 勾选零触碰。
- [x] closure audit 由冷启动独立第三方出具 accepted 回执；record-note 评估完成（显式判定随交付落日志）。
- [x] `docs/logs/` 更新（验证收口一节）。

## Execution

- Executor: mwi13-executor
  （executor-of-record：cold-start，与计划起草者/评审互异。执行首日裁决全部落定：worktree/branch 确认 = `../worktrees/nop-moonbit-nop-model-compat`，branch `nop-model-compat`，HEAD `ca1c1d1`；缺口矩阵 19 行定案（GAP-ORM 6/GAP-API-MODEL 8/GAP-XMETA 5/GAP-XDEF 1），全量 vs 代表性裁决 = orm 162 全量口径（WI2 闭包背书）/xbiz 912 全量口径（WI4 xbiz 闭包背书）/api 4 全量/xmeta·xdef 代表形钉定，suite 逐 feature 只落代表形 case；需求单落 `docs/requirements/nop-model-dsl-surface-gap-requirements.md` §1–§6；指针回写两处各一处路径注入、事实零新增；零 MoonBit 键 scoped 排除按 OQ4 如实标注；复核 dispatch 与 Closure 收口归 coordinator。）

## Independence Record

- 计划作者: mwi13-planner（lead 委派起草）· 计划评审: <待派 reviewer> · 执行者: <待派 executor> · 复审/收口审计: <待派 fix-auditor>（五方互异；排除清单见裁定 5）

## Draft Review Record

- dispatch review #review-20261231-2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan-1-3d91c7f5 to mwi13-plan-reviewer
- 2026-12-31：iteration 1，共识 needs-changes #review-20261231-2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan-1-3d91c7f5
  （冷启动独立评审逐项复核：格式/回执语法与 WI7 模板逐节吻合；6 verify 键全实存——零 MoonBit 键配三处显式 scoped 排除声明诚实自洽；roadmap WI13 全行核符 deps WI1–WI4 全勾；suite.json dsl 分桶实数逐位核符、两 gap case 亲读为 channel-gap 冻结形、drivers 契约词汇位与 ISS-0054 批准点行逐字在案、§9/runner/roadmap 三点锚全实存、parity WI4 batch-1 措辞核符、requirements 落位规则核符。1 处 must-fix：F1 inventory pin/计数错配——「8d1d72ab+11008/1028/358」混用新 pin 与 WI1 旧 pin 时代计数，实数 10925/1033/368（已折叠统一为 pin `8d1d72abfe` 现值 + Phase 1 增族规模复核指令禁沿旧数）。修复后 delta 复核即可，无需重派冷启动。）
- dispatch review #review-20261231-2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan-2-7e4a1b09 to mwi13-plan-reviewer
- 2026-12-31：iteration 2，共识 needs-changes #review-20261231-2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan-2-7e4a1b09
  （delta 复核（git diff ef2376d 亲读 9 行全审）：F1 折叠不完整——Goals/Phase-1 两处已折核符，残留两处（R1 探针(4) L16、R2 Non-Goals L45 仍 11008/8d1d72ab）；**流程旗标：pass 门禁未过即翻 active——回滚 draft 待残留修复 + round-3 delta 复核后再翻**。折区外零回退实证。本轮教训再证 lesson 09 增补口径：折叠声明必须全文件 grep 实证（本 coordinator 连续第三次同模式失误——已列 WI14 类复盘收割清单）。）
- dispatch review #review-20261231-2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan-3-c85f21d4 to mwi13-plan-reviewer
- 2026-12-31：iteration 3，共识 pass #review-20261231-2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan-3-c85f21d4
  （冷启动独立评审 round-3 delta 确认（非重派）。git diff ef2376d 全 diff 亲读：R1 修正核符——探针(4) L16 与镜像 inventory（pinnedCommit `8d1d72abfed0…`）逐位吻合；R2 修正核符——Non-Goals L45「逐文件 10925 items」；流程旗标兑现——status 回滚 draft、round-2 回执逐字转录含原文。残留 `11008` 仅存回执 prose 引文（逐字记录非规范主张，合规）。折区外零回退全项维持 round-1 实证。计划可翻 active。）

## Verification

- pass digest-consistency exec-mwi13-3-1 exit=0 payload=a873d8b90c52d0eef412a9ec8b04954da1519ed159bcaa6c83e8eb462c386809
- pass report-cli exec-mwi13-3-2 exit=0 payload=a873d8b90c52d0eef412a9ec8b04954da1519ed159bcaa6c83e8eb462c386809
- pass age-docs exec-mwi13-3-3 exit=0 payload=a873d8b90c52d0eef412a9ec8b04954da1519ed159bcaa6c83e8eb462c386809
- pass plan-check exec-mwi13-3-4 exit=0 payload=a873d8b90c52d0eef412a9ec8b04954da1519ed159bcaa6c83e8eb462c386809
- pass check-plan-receipt-format exec-mwi13-3-5 exit=0 payload=a873d8b90c52d0eef412a9ec8b04954da1519ed159bcaa6c83e8eb462c386809
- pass check-log-order exec-mwi13-3-6 exit=0 payload=a873d8b90c52d0eef412a9ec8b04954da1519ed159bcaa6c83e8eb462c386809
- payload a873d8b90c52d0eef412a9ec8b04954da1519ed159bcaa6c83e8eb462c386809 base=ca1c1d144c18d25943737f9890213f8776494e49 paths=["docs/requirements/nop-model-dsl-surface-gap-requirements.md","docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md","nop-compat/runner/README.md","docs/logs/2026/12-30-nop-model-compat.md","docs/plans/nop-model-compat/2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan.md"]

RAW 尾行与证据明细: `digest-consistency`（`node nop-compat/tools/check-digest-consistency.mjs`）exit 0；`report-cli`（`moon run nop-compat/report-cli`）exit 0 且 `reports/latest.json` 再生字节恒等（git diff 空，caseOverrides 恒 10）；`age-docs` 三查（`check-doc-references`/`check-doc-timeliness`/`check-docs-garbled --blocking`）exit 0；`plan-check` exit 0（not delivery-ready 仅因复核回执未落，符合执行期口径）；`check-plan-receipt-format docs/plans/nop-model-compat` 0 malformed；`check-log-order` exit 0。scoped 排除面（OQ4 显式声明）: frontmatter `verify` 零 MoonBit 键——本 WI 为登记/需求单，零代码改动，MoonBit 证据面 WI1–WI7 已交付，非遗漏。需求单证据等级: `[V]` 实探锚（suite.json 分桶/冻结形 case 亲读/runner note/§9 行/ISS-0054）+ `[S]` 守卫派生锚（WI2 闭包/WI4 xbiz 闭包/WI6 守卫面），零 `[U]` 项。`nop-compat/suite/` 只读镜像零字节改动（git diff 实证）；Nop 侧只读零写入；主 checkout 零触碰；roadmap 零 diff（实证）。payload 双跑复现逐位一致；64 字符逐 token 复核在案；旧 hash inventory 零残留。

## Closure

- dispatch audit #audit-20261231-2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan-1-e91c4627 to mwi13-fix-auditor
- accepted #audit-20261231-2026-12-31-11100-wi13-model-dsl-surface-gap-registry-plan-1-e91c4627: 复审 FIX AUDIT VERDICT needs-fixes（单项 F-A1）后机械再收敛收口（登记型计划全项独立复验 pass：需求单全读——§1 判定口径/§2 19 行 GAP 矩阵逐行「登记≠覆盖」/§3 零新 action 词汇/§4 批次归属如实不静默指派/§5 ISS-0054 重开/§6 消费索引；ground-truth 抽验 suite 分桶/inventory json 10925/49/162/912/1033/368/WI2 闭包复审 162/162+defaults/drivers 契约行全中；指针回写恰一处路径注入事实零新增、四点互证；冻结面/脏集恰 5 交付路径/零 .mbt；六键 RAW 实跑全绿。F-A1 = 记录 payload 过时（Executor 回填后内容漂移）——按审计者 remediation 指令机械再收敛（worktree CWD snapshot，LIVE=8f3e3f9d…，全 pass/proof 行回写现值）后收口；snapshot 须自 worktree CWD 运行（新 doc 在 base 无 blob）已实证入档）payload=a873d8b90c52d0eef412a9ec8b04954da1519ed159bcaa6c83e8eb462c386809 ownership=whole-files

（执行后落 dispatch audit 行与 accepted 行；accepted 行内禁止出现字面 `findings=` 记号（含反引号包裹形式）；行尾携 `payload=<收敛哈希> ownership=whole-files`。）

## Deferred But Adjudicated

### 模型面 `[OK]` validate/gen case 批次（ISS-0054 第 2 批准点）

- 分类: `watch-only residual`（channel-gap 面——kernel-cli pom 模型类型注册为 Nop 参考实现代码变更，未获人类批准）
- 未阻塞结项的原因: 需求单 §5 已登记重开条件；channel-gap 冻结形 case 与 MoonBit 契约向量已提供可对账 oracle；登记项不冒充覆盖。
- 需要后续计划: `yes`（reopening event: ISS-0054 第 2 项获批后经 parity Nop 侧通道批次化立项）

### 模型面扩容项的 parity batch 归属（OQ1）

- 分类: `watch-only residual`（carrier 归属面——WI4 batch-1 已勾；后续认领批次待 coordinator 裁定落需求单 §4）
- 未阻塞结项的原因: 需求单如实登记「WI4 已交付 + 后续批次认领口径待裁」，不静默指派到未勾 WI。
- 需要后续计划: `yes`（Next plan: parity 侧认领计划，随 OQ1 裁定立项）
