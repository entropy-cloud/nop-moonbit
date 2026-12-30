---
status: active
mission: nop-dsl-compat
work-item: WI8
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-xpath, moon-test-xlang, moon-info, digest-consistency, report-cli, age-docs, plan-check]
---

# 2026-12-30-9500-wi8-xrun-xt-xpath-contract-gap-plan XRun/XT/XPath 语义契约与套件缺口登记

> 来源：`docs/roadmaps/nop-dsl-compat-roadmap.md` M2-WI8；所有者：`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`
> 相关：依赖 WI6 ✓（`dsl:xlang` 拒绝面 + `driver_xlang.mbt` adapter + `.xrun` 装载通道 reject face）、nop-kernel-runtime WI16 ✓（`modules/nop-xpath/` XPath 子集 + XT 规则引擎）、nop-parity-acceptance WI4 ✓（xt.md 新契约 + 4 active XT case、xlang.md §b/§c 通道缺口冻结形态、ISS-0054 登记）、WI7 ✓（`xpl.render` gen 通道，`.xrun` 在 gen 通道执行 + D-6c `not-allow-output` 拒绝面）。前置 WI1–WI7 全部 ✓。交付物：XRun/XT/XPath 语义契约 + 套件缺口登记单（roadmap 明文）。
> 协调者裁决（2026-12-30，lead）：(1) `work-item` 裸 `WI8` 形（先例一致）；(2) plan-id `9500`（实测无占用）；(3) 本 WI 是**声明与登记计划，不是通道/能力新建计划**——MoonBit 侧只读（实态探针与向量测试允许，行为面零扩展，XT 加载器/xdef 校验面对接均超范围）；(4) 缺口登记单落 owner doc 新节（单一登记面）——三缺口均有实名 roadmap carrier（parity WI4/WI6），不重复立 issue；ISS-0054 gate 不动；(5) suite 只读镜像零字节改动；support-matrix.json 的 dsl surface note 属端口能力声明面（非 suite 镜像），按实态如实更新；(6) payload 卫生：日志/回执 prose 不内联完整 payload hash——截断-8 或「plan 行实时值」措辞；(7) Phase 1 全读 2 份冻结 xlang case + 4 份冻结 xt case；(8) 裁决表交叉引用 §10（WI6）/§11（WI7）不重述；(9) open question 2 已预答：`coverage_matrix_data.mbt` 头注实测已为 v1.1.0/232（WI4 Phase 4 再生），预期零漂移——执行时复核并在 Execution 记录确认结论，如发现漂移如实报告（归属 parity carrier，不直接改）。

## Current Baseline

- **`.xrun` 通道事实（冻结，全部已有实名锚，本计划只对账不重探）**：kernel-cli 仅有 `gen`/`convert`/`validate` 三子命令、无 `.xrun` 执行通道；quarkus `nop-cli run` 可执行 `.xrun` 但**求值成功形态 exit 0/stdout 0 字节/`-o` 不落产物**——文本输出不可观测（`drivers/dsl/xlang.md` §b 冻结实测记录）；`.xrun` 装载通道（validate，fileType `xrun` 已注册）reject face 已由 WI6 交付并翻矩阵（2 冻结 case：`xrun-unknown-root-tag-cli-gap`、`xrun-unknown-tag-attr-cli-gap`）；`.xrun` 在 gen 通道执行+输出丢弃、文本输出 `not-allow-output` 显式拒绝已由 WI7 交付（owner doc §11.1/§11.3 D-6c）。**求值面 gate=ISS-0054 item 1（人类批准未获），维持不变。**
- **XT 契约与 case（WI4 已冻结，suite v1.1.0）**：`drivers/dsl/xt.md` 新契约 = 校验面 only（`xt.validate` 沿 xdsl.validate 通道，fileType `xt.xml` 已注册）；4 个 active case（`xt-simple-value-validate`/`xt-template-apply-validate`/`xt-mapping-inherits-validate`/`xt-complex-example-validate`，上游语料逐字节复制）为**装载/校验**面；XT 运行时求值（apply-template 实际渲染）无独立确定性外部通道（xt.md §a 冻结口径）；import 依赖族批次登记为后续扩容项（xt.md §a 明文）。MoonBit 端 `modules/nop-xpath/src/xt`（实探）：规则表程序面 13 指令中 **8 landed**（If/Choose/Each/Value/ValueOutput/CopyNode/CopyBody/Script——README 指令表；其中 Script 的 output-XPL 联动面为 Deferred 子项）+ **5 指令整体 deferred**（ApplyMapping/ApplyTemplate/CustomTag/Gen/Composite）——计数域：13 = 8 landed + 5 deferred（评审 round-1 P2-1 计数域显式化）；**xt.xdef 校验面对接 = Deferred**（README 兼容性节明文），MoonBit 无 XT 文件加载器 → 4 个 `dsl:xt` case 端侧维持 `not-run(missing-capability)`（xt.md §d 口径）。
- **XPath 通道事实**：`drivers/dsl/` 目录实测**无 xpath 契约**（WI4 xt.md 裁决明文：XPath 不另立契约——kernel-cli 无 xpath 子命令、服务端无 xpath 端点，可观测语义仅经 `xpl.render` 产物字节间接钉住，显式登记为既有通道覆盖非静默遗漏）。MoonBit 端 `modules/nop-xpath/src/path`（实探）：XPath 子集 AST+解析+求值 landed（路径/谓词/终端算子/级联/并集面，边界清单钉定：全轴语法 `axis::name`、`$name` 命名算子与其余终端算子 fail-loud `POpUnknown`/`PSyntax`/`PEval`；谓词文本形仅投影子集，完整 xlang 文法 Deferred）。
- **MoonBit 端矩阵现状**：`nop-compat/runner/support-matrix.json` dsl surface note（WI7 口径）——`xlang.evaluate` 维持 missing-capability（gate=ISS-0054）；`dsl:xt` 4 case 无 driver adapter → `not-run(missing-capability)`；runner 已有先例可复用：`driver_xlang.mbt`（`xlang.evaluate` 结构性拒绝）、`driver_xpl.mbt`（gen 通道）、`flip_override` 机器派生、契约向量测试形态。WI6/WI7 owner doc §10/§11 四态裁决表与 D-1~D-9 偏差清单为既成契约面。
- **登记面先例**：nop-parity-acceptance WI3 缺口登记 = `nop-compat/runner/coverage_matrix_data.mbt` 零 case carrier 表（`dsl:xlang` → `parity-wi4` 等）+ WI4 roadmap 行明文承载 xlang 求值、`.xrun` 可观测输出、XT/XPath、XLib impl 通道需求单；WI6 行承载第三批扩容。本 WI 缺口登记单与该 carrier 体系**对账**而非另立账本（one fact, one surface）；`coverage_matrix_data.mbt` 头注实测已为 v1.1.0/232（WI4 Phase 4 再生，ruling 9）。
- **ISS-0054 边界**：Nop 参考实现代码变更（求值通道/结构化输出通道）OPEN——本计划零触碰 Nop 侧，全程只读 oracle；套件扩容仅经 nop-parity-acceptance carrier。

## Goals

- **XRun/XT/XPath 语义契约落盘**：以 `modules/nop-xpath`（path + xt）与 `modules/nop-xlang` 已交付实态为「支持」基线，在 owner doc `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md` 新增一节四态裁决表（支持 / 显式拒绝 / channel-gap / Deferred），覆盖：`.xrun` 脚本执行的外部通道形态（装载 reject face + gen 通道执行 + 求值通道缺口，交叉引用 §10/§11 不重述）、XT 树转换规则引擎的 MoonBit 程序面（13 指令 = 8 landed 逐项 + Script output-XPL 联动面 Deferred 子项 + 5 指令整体 deferred 逐项——计数域显式，评审 P2-1）与 xt.xdef 校验面 Deferred 口径、XPath 子集求值的语法面/边界清单/显式拒绝面（交叉引用 module README 钉定边界，不重述表格全文）。每行锚 Nop 实名文件/冻结 case/module 实态；无法确证如实标 `unverified`。含「与 Nop 参考语义的已知偏差清单」（沿 D-序列续编）。
- **套件缺口登记单（正式交付物）**：落 owner doc 同节登记单表，逐项登记：①XRun 求值成功形态外部通道不可观测（exit 0/0 字节/`-o` 不落盘）→ carrier nop-parity-acceptance WI4，gate=ISS-0054 item 1；②XT 覆盖广度缺口（import 依赖族批次 + XT 运行时求值/apply-template 渲染通道）→ carrier nop-parity-acceptance WI4/WI6；③XPath 独立外部通道不存在（现经 xpl.render 间接覆盖）→ carrier nop-parity-acceptance WI4/WI6（若判定需独立通道则同 ISS-0054 类人类批准 gate）。每项带：证据锚（driver/case/实测记录）、carrier、gate/重开触发器、「无 case 通道不宣称兼容」声明。登记单与 `coverage_matrix_data.mbt` carrier 表、parity WI4/WI6 roadmap 行三方对账一致。
- **显式拒绝面固化（能力已存在处）**：runner 契约向量补齐——`xlang.evaluate` 结构性拒绝（既有）、`dsl:xt` 4 case 端侧 `not-run(missing-capability)` 口径守卫（无 XT 加载器，不静默降级不虚翻矩阵）、XPath「无契约无 case = 既有通道覆盖」声明一致性；`support-matrix.json` dsl surface note 更新为 WI8 口径。**本计划零矩阵翻转**（无新可执行 case；已翻转的 6 caseOverrides 不动）。
- 证据：契约向量测试全绿 + 矩阵口径守卫 + `digest-consistency`（suite 镜像零改动实证）+ 全树门禁不回退。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054 items 1/2 OPEN；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像的任何修改（expected/断言/case/digest/契约文件）；缺口扩容走 nop-parity-acceptance WI4/WI6 carrier。
- 新建 `.xrun` 求值通道、XT 运行时求值通道、XPath 独立外部通道（均为 Nop 侧代码变更 + 人类批准 gate）。
- MoonBit 侧行为面扩展：XT 文件加载器、xt.xdef 校验面对接、XPath 全轴/命名算子/完整谓词文法、XLib impl、`xpl:is`、完整 XScript（均维持既有 Deferred/显式不支持口径，仅登记）。runner 侧不新建 `driver_xt.mbt` adapter（无 MoonBit 端可执行判定面可接）。
- `dsl:xlang` 求值面实现（维持 `not-run(missing-capability)`，gate=ISS-0054 item 1）。
- WI9 CLI 通道面（convert 信封等，独立 work item 不吸收）。

## Task Route

- 类型：`verification or audit work`（语义契约声明 + 缺口登记 + 拒绝面/矩阵口径固化；MoonBit 侧只读）
- 所有者文档：`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（§10/§11 既有裁决 + 本计划新增节）、`docs/architecture/nop-compat-suite.md`、`nop-compat/suite/drivers/dsl/{xlang,xt}.md`（冻结契约）、`docs/architecture/nop-compatibility-and-parity-testing.md`
- 技能选择依据：`nop-git`（worktree/commit 纪律）；评审期可选用 `nop-grillme` 澄清登记单项边界；其余无专属 skill。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`，自当期 main HEAD 含 WI7 交付分叉——Phase 1 首日显式确认/创建），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`（slug 后缀，并行 worktree 规则）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-xpath` | `cd modules/nop-xpath && moon test --target all` |
| `moon-test-xlang` | `cd modules/nop-xlang && moon test --target all` |
| `moon-info` | `cd modules/nop-xpath && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-9500-wi8-xrun-xt-xpath-contract-gap-plan.md` |

Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（branch `feat/nop-compat-migration` @ `cc59fa9ab0`）；driver §b/xt.md §a 的冻结实测记录为既有证据，本计划仅在登记单项证据不足时补只读探针（探针工作区 gitignored `_tmp/wi8-probe/`，不写 Nop 仓受控路径）。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：只读对账探针 + XRun/XT/XPath 四态裁决表落 owner doc

目标：`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（新节），`docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`
技能：无

- [x] 新增：实态探针复核——`modules/nop-xpath`（`src/path` 边界清单逐行、`src/xt` 13 指令表逐项 landed/deferred 状态）与 `modules/nop-xlang`（expr.mbt AST 变体集，交叉引 §10 基线不重读全表）实态与 README 声明逐项对账；2 份冻结 xlang case + 4 份冻结 xt case 的 case.json/expected/checks/README.md 全读（裁决 7）；driver xlang.md §b/§c 与 xt.md §a 冻结结论逐条引用（已冻结事实不重做 Nop 探针；仅登记单项证据缺口时按 prereqs 补只读探针并实名锚）。**证据规则：每个裁决行锚实名文件/冻结 case/实测 record；无法确证如实标 `unverified`。**
- [x] 决策：四态裁决表逐构造落 owner doc 新节——XRun 面（装载 reject face [§10 交叉引]、gen 通道执行/D-6c [§11 交叉引]、求值通道 channel-gap [xlang.md §b 锚]、quarkus `run` 可观测边界逐条）、XT 面（MoonBit 程序面 13 指令 = 8 landed 逐项为「支持（程序面）」+ Script output-XPL 联动面 Deferred 子项 + 5 指令整体 deferred 逐项、xt.xdef 校验面对接 Deferred、4 冻结 case 校验面归属 Nop 侧 / 端侧 missing-capability、运行时求值 channel-gap）、XPath 面（子集语法面支持清单、显式拒绝清单、`xpl.render` 间接覆盖声明、「无独立契约」事实锚 xt.md 裁决）。偏差清单沿 D-序列续编（MoonBit 程序面 vs Nop 语义差异，如 XT 指令子集、XPath 谓词文本形投影）。
- [x] 证明：裁决表每行可溯源（实名锚/冻结 case/实测命令）；§10/§11 交叉引用零重述（抽查逐行核对）；`age-docs` exit 0；`plan-check` exit 0。

退出标准：

- [x] owner doc 新节就位：三面四态裁决表 + 偏差清单 + 探针/冻结证据锚，冷启动读者可据此理解端侧交付状态与通道边界。
- [x] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 判定（本计划预期零新 issue——缺口均有 carrier，显式声明判定结论）。
- [x] `docs/logs/` 更新（裁决记录一节；slug 后缀日志文件）。

## Phase 2 — 套件缺口登记单 + 能力边界声明 + 矩阵口径固化

目标：owner doc 新节（登记单表），`nop-compat/runner/support-matrix.json`（dsl surface note），`nop-compat/runner/README.md`（如需 note 对账行）
技能：nop-git

- [x] 新增：登记单表落 owner doc 新节（裁决 4 的单一登记面）——三个缺口逐项：缺口描述 / 冻结证据锚（driver §b、xt.md §a、裁决表行）/ 影响（无 active case 的能力面清单）/ carrier（nop-parity-acceptance WI4 或 WI6，逐项实名）/ gate（ISS-0054 item 1 类人类批准，逐项标注适用性）/ 重开触发器；表尾固定声明：「无 active case 通道不宣称兼容；不以内部单测冒充兼容证据；Nop side read-only」。逐项与 parity WI4/WI6 roadmap 行措辞、`coverage_matrix_data.mbt` carrier 表对账一致（发现漂移以实名锚记录并报告，不直接改 parity 侧数据面——漂移处置在执行记录裁决；预期零漂移见 ruling 9）。
- [x] 新增：`support-matrix.json` dsl surface note 更新为 WI8 口径（xt 4 case missing-capability 依据、xpath 无契约间接覆盖声明、xlang.evaluate gate 不变）；note 为端口声明面，不触 suite 镜像与已翻转的 6 条 caseOverrides。
- [x] 决策：XPath「既有通道覆盖」声明充分性裁决——`xpl.render` 产物字节对 XPath 语义的间接钉住范围（插值/谓词实际覆盖到的子集面）如实划界；若判定间接覆盖不足以背书子集求值语义，登记为第 4 缺口项并入 WI4/WI6 需求单措辞（不落 case、不新建通道）。
- [x] 证明：`digest-consistency` exit 0（suite 镜像零字节改动实证）；登记单逐项 carrier 在 parity roadmap 中实名存在；`check-support-matrix.mjs`（intra-phase guard，沿 WI7 先例）exit 0。

退出标准：

- [x] 登记单就位且三方（owner doc 登记单 / parity WI4·WI6 roadmap 行 / coverage_matrix carrier 表）对账一致，漂移零或有实名处置记录。
- [x] `support-matrix.json` 更新后矩阵守卫全绿；suite 镜像零改动。
- [x] `docs/logs/` 更新（登记与对账一节）。

## Phase 3 — 显式拒绝面契约向量 + 全树验证

目标：`nop-compat/runner/driver_xlang_tests.mbt`（或同包新向量测试），全树门禁
技能：无

- [x] 新增：契约向量补齐（复用 WI6/WI7 测试形态，零新语义实现）：`xlang.evaluate` 结构性拒绝向量（既有，复核覆盖 ISS-0054 gate 措辞）；`dsl:xt` 端侧 not-run(missing-capability) 口径守卫向量（嵌入 registry 派生：4 xt case 状态=not-run + reason=missing-capability，无 flip_override）；显式拒绝负例对照（XPath 子集边界构造 → fail-loud `POpUnknown`/`PSyntax`/`PEval`，module 既有测试面引用+runner 侧口径注释，不重实现）。向量逐条标注 `[V]/[S]/[U]`。
- [x] 证明：`moon-test-xpath`/`moon-test-xlang`/runner 测试全绿；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0；`moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0）；`report-cli` 报告 `suiteVersion=1.1.0`/digest 一致、6 条既有 caseOverrides 判定不变、全量 not-run 口径如实（pass/fail 计数与 WI7 收口基线一致）。
- [x] 证明：证据等级 `[V]/[S]/[U]` 逐条标注于向量注释与 owner doc 新节；channel-gap 事实与「无 case 通道不宣称兼容」写入 owner doc 与执行记录。

退出标准：

- [x] 全部门禁 key（frontmatter `verify` 全清单）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [x] 显式拒绝面零静默降级：子集外构造全部 fail-loud，端侧 missing-capability 词汇无一处虚翻。
- [x] `docs/logs/` 更新（验证收口一节，slug 后缀文件）。

## Phase 4 — 独立复审 + 收口

目标：`docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`，本计划
技能：无

- [x] 独立复审（冷启动子代理 dsl-wi8-closure-auditor，≠ 起草者/执行者）：三方对账零漂移、裁决表锚点自证、6 caseOverrides 未动、payload 不动点卫生（prose 零完整 hash）→ 复审回执（Draft Review Record iteration 2）。
- [x] 证明：复审 pass；`plan-check` exit 0；`node tools/check-plan-receipt-format.mjs` 0 malformed；closure audit 由独立第三方（≠ 执行者/起草者/复审者）出具 accepted 回执。
- [x] record-note 评估完成：结论=零新 bug note/lesson（声明型计划无行为面变更；payload 卫生教训已由 WI6/WI7 既有 ruling 4 措辞承载并有纪律执行）——显式否定判定，记入 closure 日志节（coordinator 主 checkout 日志随交付落位）。

退出标准：

- [x] 复审 pass + 独立 closure audit accepted 回执落 `## Closure`。
- [x] record-note 评估结论落日志；coordinator 按 roadmap-goal-execution 流程勾 WI8 roadmap checkbox（本计划不自勾）。

## Execution

- Executor: dsl-wi8-executor
- Decision 1（ruling 9 三方对账复核）：零漂移。`coverage_matrix_data.mbt` 头注实测 v1.1.0/232（WI4 Phase 4 再生确证）；zero-case carrier 表登记集为空（232 契约各 ≥1 active case，dsl:xt 4 case 在册），与本登记单「覆盖广度/通道缺口非 zero-case 缺口」定位一致；parity WI4 roadmap 行明文承载「xlang 求值、`.xrun` 可观测输出、XT/XPath」需求单（登记单 ①②③ carrier 实名命中）；WI6 行为第三批扩容开放措辞（「等格式面」），承载登记单 ②④ 的批次扩容通道，无逐字漂移。未改 parity 数据面。
- Decision 2（XPath 间接覆盖充分性）：裁决为**不足**——`xpl.render` 产物字节对 XPath 子集求值语义钉住范围 ≈ 空（4 份冻结 xpl case 模板/产物全读无 XPath 构造；11 内置标签不以 XPath 为求值通道；「xpl→XT 运行时→XPath」间接链断于 XT 运行时 channel-gap 第一环），登记第 4 缺口项（owner doc §12.6 ④ + §12.7 划界），并入 WI4/WI6 需求单措辞，不落 case、不新建通道。

（本节由 coordinator dispatch 后记录实际会话 id：单行裸 `- Executor: <id>` 形，沿 WI7 先例；执行裁决/落位决定追加为缩进 Decision 行，不内联完整 payload hash。）

## Independence Record

- 计划作者：dsl-wi8-planner（冷启动起草）· 计划评审：<reviewer-id> · 执行者：<executor-id> · 复审：<reverifier-id> · 结项审计：<auditor-id>（五方互异，回执以实际 dispatch 为准）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-9500-wi8-xrun-xt-xpath-contract-gap-plan-1-c3e8a715 to dsl-wi8-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-9500-wi8-xrun-xt-xpath-contract-gap-plan-1-c3e8a715
  （冷启动独立评审：plan-status receipt PASS；11 verify key 全部绑定真实命令；4 phase 对声明型计划实质充分；deps 三项 [x]；无 WI9/WI7 吸收；证据抽查全实——drivers 无 xpath 契约、xt.md 冻结口径、xlang.md §b 逐字、6 冻结 case 在盘、support-matrix 6 caseOverrides、coverage_matrix_data 头注 v1.1.0/232= ruling 9 无漂移预期、ISS-0054 open、§10/§11 D-6c 在案；裁决 a-d 全支持（登记面 one-fact-one-sound、声明+登记+守卫向量即 WI8 交付物、三缺口非阻塞带重开事件）。findings：P2-1 XT 计数域含混（「7 landed」实列 8 名且 output-XPL 联动为 Script 的 Deferred 子项非独立指令——已折叠为「13 = 8 landed + Script 联动面 Deferred 子项 + 5 整体 deferred」显式计数域，Baseline/Goals/Phase 1 三处同步）；minor Goals 同根因（同批折叠）。评审方按 guide 于接受时翻 status → active。）

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code>` 行；日志 prose 截断-8；本节起始为空，append-only。）

- payload afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf base=c7c5eecba184ac8fd6d1a8fcf87883398edef901 paths=["docs/logs/2026/12-30-nop-dsl-compat.md","docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md","docs/plans/nop-dsl-compat/2026-12-30-9500-wi8-xrun-xt-xpath-contract-gap-plan.md","nop-compat/runner/README.md","nop-compat/runner/driver_xt_posture_tests.mbt","nop-compat/runner/registry_generated.mbt","nop-compat/runner/support-matrix.json"]
- pass moon-check wi8-exec-g1 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass moon-check-all wi8-exec-g2 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass moon-fmt wi8-exec-g3 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass moon-test-all wi8-exec-g4 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass moon-test-xpath wi8-exec-g5 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass moon-test-xlang wi8-exec-g6 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass moon-info wi8-exec-g7 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass digest-consistency wi8-exec-g8 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass report-cli wi8-exec-g9 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass age-docs wi8-exec-g10 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf
- pass plan-check wi8-exec-g11 exit=0 payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf

NOTE：`moon-test-all` RAW 尾行（`tools/check-test-counts.mjs 2461,2404,2406,2466` exit 0）——wasm 2461/2461、wasm-gc 2404/2400+4 unsupported、js 2406/2406、native 2466/2464+2 unsupported（WI7 基线 2458/2401/2403/2463 + runner 3 例口径守卫向量）。runner 包四后端 182/182（179+3）；成员级 `moon-test-xpath`/`moon-test-xlang` exit 0。`moon-info`（nop-xpath）mbti 零 tracked diff。`report-cli`：suiteVersion=1.1.0、suiteDigest `65e812b8…` 一致、summary pass=6/fail=0/not-run=226/error=0（= WI7 收口基线）、moonbit caseOverrides=6 判定不变、`latest.json` 零改动。scoped 标注：`moon-test-xpath`/`moon-test-xlang` 为成员级 gate（退出码取自成员目录实跑）；suite 镜像 `git status` 零字节改动（digest-consistency + validate-suite digest `65e812b8…` 复算一致）。payload 双 snapshot 定点复现一致（hash 以本节 `- payload` 行实时值为准）。

## Closure

- dispatch audit #audit-20261230-2026-12-30-9500-wi8-xrun-xt-xpath-contract-gap-plan-1-7f2ab90c to dsl-wi8-closure-auditor
- accepted #audit-20261230-2026-12-30-9500-wi8-xrun-xt-xpath-contract-gap-plan-1-7f2ab90c: final closure audit PASS by dsl-wi8-closure-auditor（独立子代理，冷启动，合并复审+closure 授权）——§12 交付完整（三面四态表/D-10~D-12/登记单 4 项含 ④ XPath-insufficiency/12.5 纪律/12.7 划界）；三方对账零漂移；矩阵姿态恰 6 caseOverrides 不变 + suite 镜像零触碰；守卫向量 3 例实跑全绿（runner 182/182；全树 2461/2444+4/2406/2464+2 RAW 符计划）；payload fixed point 审计者自测 b7f4791b = 协调者重钉值（P1 闭合）；11 pass 行 + proof 行全部携带现值；计数域 13 = 8 landed + Script 联动子项 + 5 deferred 独立重数确认；登记单交付完整、非阻塞判定复核通过。payload=afe7d5540627645f4930203012a7c4ba15a458493d4c706cc853cd3f0a4ea8cf ownership=whole-files

## Deferred But Adjudicated

### XRun 求值成功形态外部通道

- 分类：`channel-gap`（driver xlang.md §b 冻结：quarkus `run` exit 0/stdout 0 字节/`-o` 不落产物）
- 未阻塞结项的原因：通道新增 = Nop 参考实现代码变更，gate=ISS-0054 item 1（人类批准未获）；登记单已实名 carrier=nop-parity-acceptance WI4。
- 需要后续计划：`no`（reopening event：ISS-0054 获批或 parity WI4 落求值通道 case 后，经 parity carrier 换钉扩容，届时另立 MoonBit 端求值面计划）

### XT 运行时求值通道与 import 批次扩容

- 分类：`channel-gap`（xt.md §a 冻结：校验面 only；import 依赖族批次明文登记为扩容项）
- 未阻塞结项的原因：运行时求值无独立确定性外部通道；import 批次属 Nop 侧套件扩容，carrier=nop-parity-acceptance WI4/WI6。
- 需要后续计划：`no`（reopening event：parity 落 XT 运行时 case 载体；届时 MoonBit 端 XT 加载器/xt.xdef 校验面对接另立计划——本计划显式不含）

### XPath 独立外部通道

- 分类：`channel-gap`（xt.md 裁决：不另立契约，xpl.render 间接覆盖；Phase 2 裁决其充分性）
- 未阻塞结项的原因：kernel-cli 无 xpath 子命令、服务端无 xpath 端点；通道新增 = ISS-0054 同类人类批准 gate。
- 需要后续计划：`no`（reopening event：ISS-0054 类批准或 parity 需求单扩容落地）
