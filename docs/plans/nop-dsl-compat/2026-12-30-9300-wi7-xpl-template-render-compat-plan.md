---
status: active
mission: nop-dsl-compat
work-item: WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-xpl, moon-test-xlang, moon-info, digest-consistency, report-cli, age-docs, plan-check]
---

# 2026-12-30-9300-wi7-xpl-template-render-compat-plan XPL/XLib/XGen 模板渲染兼容执行契约

> 来源：`docs/roadmaps/nop-dsl-compat-roadmap.md` M2-WI7；所有者：`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`
> 相关：依赖 WI6 ✓（`dsl:xlang` 拒绝面 + runner `driver_xlang.mbt` adapter 先例 + `flip_override` per-case 矩阵机制）、nop-kernel-runtime WI15 ✓（`modules/nop-xpl` 模板层）、nop-parity-acceptance WI1 ✓（adapter 执行框架）；前置 WI1–WI6 全部 ✓。交付物：`dsl:xpl` 兼容证据 + XLib/XGen 通道契约扩展。
> 协调者裁决（2026-12-30，lead）：(1) `work-item` 沿用本 roadmap 既有先例的裸 `WI7` 形；(2) plan-id `9300`（既有 6200–9100 顺延，目录实测无占用）；(3) 渲染能力落位预期在 `nop-compat/runner/` adapter 层或 module 内（沿 WI6 Execution 记录先例：执行首日按实态裁决并记录理由，不预设）；(4) payload 不动点卫生：日志/回执 prose **不得内联完整 payload hash**——一律截断-8 或「plan 行实时值」措辞（WI6 closure 审计发现的中间时点 hash 残留教训）；(5) 执行者 Phase 1 必须逐个读 4 份冻结 xpl case 的 case.json/expected/checks/README.md；(6) 错误码映射口径（open question 2 裁决）：adapter 层逐 case 错误码映射**合法**——冻结 expected 钉的是 Nop 外部可观察码文本，adapter 产出外部对等行为即兼容目标；映射必须逐 case 显式表列进 owner doc 偏差清单续编（锚冻结 case 依据），不得全局推断、不得在 `[U]` 项宣称已验证；(7) c:include 落位（open question 3）：留给执行首日落位裁决，但硬约束=若落 adapter 层，`modules/nop-xpl` README 降级表必须如实更新（「c:include 在 module 层不落、在 adapter 通道内实现」），不得留双源矛盾；(8) `.xrun` 模板文件在本通道的行为（open question 4）= Phase 1 探针裁决行。

## Current Baseline

- **MoonBit 侧已交付渲染面（实探 `modules/nop-xpl/`，四后端绿）**：`ast`（XplModel 四面节点 + 内置标签任务树 c:unit/c:for/c:if/c:choose·when·otherwise/c:var/c:out/c:print/c:break/c:continue + slot 声明 + xpl:is 动态标签 AST）、`parse`（INV-P1~P4：`${...}` 插值扫描、逐属性校验、xlib **声明 only** 解析、`XplError` PSyntax/PUnsupportedTag/PEval/PSlot、表达式文本子集解析）、`exec`（INV-E1/E2：注入 `ExprEvaluator`（缺省 `XlangEvaluator` = `nop-xlang::eval` 直通）、父链 `Scope`、c: 族任务执行、命名 slot 机制、escape xml/none 输出面、孤儿 impl `XplRenderer : @render.TemplateRenderer`）。**关键实态边界**：`XplEngine::render(model~, scope~) -> String` 是**单模型内存渲染**——无模板目录装载、无文件产物落盘/捕获、无 c:include 文件解析（c:include/c:import 在 README 降级表为「不落 → PUnsupportedTag 显式报错」）、无 XML 输出模式声明头注入、无 gen 通道信封。**MoonBit 端今日没有任何 xpl.render gen 通道可执行面**：`nop-compat/runner/` 无 `driver_xpl.mbt`（仅 `driver_xlang.mbt` validate 先例）。
- **冻结 driver 契约**（`nop-compat/suite/drivers/dsl/xpl.md`，suite v1.1.0，digest `65e812b8…`，tag `nop-compat-v1.1.0` @ `cc59fa9ab0`）：`xpl.render` action = `gen <model> -t <name>=<tpl-dir> [-i JSON] [-P k=v] [-o dir] -F`，模板目录经 `-Dnop.core.resource.dir-override-vfs` 挂 VFS；`.xgen`/`.xrun` 作 XPL 执行、`.xpl` 等非模板文件**逐字节复制**、空产物自动删除、`@` 前缀忽略；expected 信封 `{exitCode, errorCodes:[...], outputs:[{file, sha256, text}...]}` 按 `json-normalized` 对照，outputs 排序自动捕获。**XLib impl 通道不可达**（impl_*.xpl 渲染依赖业务模型类型 classpath 注册，`.xwf` 未注册 → 如实登记不落 case）；**XGen 无独立外部通道**——`.xgen` 是本面 case 模板的表示形（driver §a「XGen 表示」说明），经核心 XLib `c:` 标签 + `xpl:lib` 机制执行；XGen 独立通道在 frozen drivers/ 目录实测不存在（WI4 xt.md/xlang.md 裁决均未给 XGen 落通道，xt.md 为 XRun/XT 面缺通道同口径）。
- **冻结 case 族（`nop-compat/suite/cases/dsl/xpl/`，4 个 active case，suite v1.1.0 实测目录）**：`render-text-loop`（exit 0，c:include tpl-text.xpl + c:for 循环 → 2 产物 bytes-exact + text 钉）、`render-xml-interp`（exit 0，c:include tpl-xml.xpl + `${2+3}` → 2 产物，含 `<?xml version…?>` 声明头注入形态）、`render-error-bad-template`（exit 1、`nop.err.xlang.xpl.not-allow-unknown-tag`、0 产物）、`render-undefined-function`（exit 1、`nop.err.xlang.exec.scope-var-is-undefined`、0 产物——WI4 Phase 1 三分支裁决的分支 (2) 深化：xlib 未注册函数确定性拒绝经 xpl.render gen 通道钉住；boot 后运行时投影（分支 3）归 WI5/WI7 carrier 声明不可达，本计划如实登记不实现）。
- **MoonBit 端矩阵现状**：`nop-compat/runner/support-matrix.json` dsl surface 条目（WI6 note 口径）`xpl model loaders still missing` → 4 个 xpl case 解析为 `not-run(missing-capability)`；WI6 已交付 per-case `flip_override` 机器派生机制与 `driver_xlang.mbt` adapter 注册先例（`dsl:xlang` 经 suite.json 声明契约 → INV-WI1-R1 合法路径；`dsl:xpl` 同为 suite.json 声明面）。
- **WI6 已交付先例可复用**：runner adapter 信封语义（`json_normalized_excluding` 对冻结 expected）、契约向量测试形态、矩阵 caseOverride 派生、`ci-report.sh` 全链守卫。owner doc §10 四态裁决表（dsl:xlang，WI6）已落——本计划 WI7 裁决表**交叉引用 §10 不重述**（`${'$'}` 转义决策表引 §3/INV-P1~P4，值谱系偏差引 §10.2 D-1~D-5）。
- **ISS-0054 边界**：items 1/2（Nop 参考实现代码变更）OPEN——本计划零触碰 Nop 侧，全程只读 oracle；套件扩容仅经 nop-parity-acceptance carrier，`nop-compat/suite/` 只读镜像零字节改动。

## Goals

- `xpl.render` gen 通道**兼容执行契约**落盘：以已交付 `nop-xpl`/`nop-xlang` 实态为「支持」基线，逐项钉定 模板目录 VFS 挂载、`-i`/`-P` scope 注入、产物自动捕获（排序/sha256/text）、非模板文件逐字节复制、空产物删除、`c:` 标准标签库、`xpl:lib` 解析、include/槽位/输出模式、`${}` 插值与转义决策表、渲染失败 `errorCodes` 形态 的「支持 / 显式拒绝 / channel-gap / Deferred」四态裁决表，写入 owner doc `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md` 新 §（evidence-based，交叉引用 §3/§10 不重述；Nop 侧只读探针锚定，不发明规则）。
- **`dsl:xpl` 4 个冻结 case 在 MoonBit 端可执行化**：runner adapter 层落 `xpl.render` 执行面（模板目录装载 → parse → exec 渲染 → 产物捕获/复制/删除 → `{exitCode, errorCodes, outputs}` 信封），经 `flip_override` 机器派生逐 case 翻转矩阵（沿 WI6 Execution 记录先例），不手改 report。
- **XLib/XGen 通道契约扩展如实登记**：XLib impl 模板依赖业务模型注册的通道不可达（分支 3 boot 投影）按 driver §a 口径声明 channel-gap；XGen 无独立通道、以 `.xgen` 表示形承载的实测事实写入 owner doc；宏标签/`c:script`/try/throw/未知标签按 WI6 已交付显式不支持口径延续声明（交叉引用 §10，不重述）。
- 显式拒绝面完整一致：已交付子集外构造 fail-loud（`XplError` 显式分类），绝不静默降级；无 case 通道不以内部单测冒充兼容证据。
- 证据：`dsl:xpl` 契约形镜像测试（4 冻结 case 形内联回归基线）+ 矩阵翻转证据 + 全树门禁不回退。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054 items 1/2 OPEN；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像的任何直接修改（expected/断言/case/digest）；套件扩容走 nop-parity-acceptance carrier。
- XLib impl 模板渲染通道（`.xwf`/业务模型 classpath 注册 = 分支 3 boot 投影，driver §a 冻结不可达口径；WI5/WI7 carrier 仅登记不实现）。
- XGen 独立外部通道新建（frozen contracts 无此通道；如 Phase 1 探针确认需要，走 Deferred 登记 + nop-parity-acceptance 扩容需求）。
- XRun/XT/XPath 通道契约（WI8）；宏标签/`c:script`/c:try/c:throw/c:import 等编译器专属面实现（维持 WI6 显式不支持口径，仅登记）。
- 完整 XLang/XScript 求值面扩展（`xlang.evaluate` 维持 `not-run(missing-capability)`，gate=ISS-0054 item 1）。

## Task Route

- 类型：`implementation`（xpl.render 通道外部契约投影 + runner adapter 执行面）
- 所有者文档：`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（WI6/WI7 owner）、`docs/architecture/nop-compat-suite.md`（suite 契约）、`nop-compat/suite/drivers/dsl/xpl.md`（driver 冻结契约）
- 技能选择依据：`nop-git`（worktree/commit 纪律）；评审期可选用 `nop-grillme` 澄清裁决表边界；其余无专属 skill。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`，自当期 main HEAD 含 WI6 交付分叉——Phase 2 首日显式确认/创建），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`（slug 后缀，并行 worktree 规则）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-xpl` | `cd modules/nop-xpl && moon test --target all` |
| `moon-test-xlang` | `cd modules/nop-xlang && moon test --target all` |
| `moon-info` | `cd modules/nop-xpl && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-9300-wi7-xpl-template-render-compat-plan.md` |

Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（branch `feat/nop-compat-migration` @ `cc59fa9ab0`）与既有 master checkout；oracle jar（`nop-kernel-cli-2.0.0-SNAPSHOT.jar`）仅作只读探针，不得重建/修改 Nop 源；探针工作区在 gitignored `_tmp/`（不写 Nop 仓受控路径）。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：Nop 侧只读探针 + 四态裁决表落 owner doc

目标：`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（owner doc 新 §），`docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`
技能：无

- [x] 新增：Nop 侧只读语义探针（pin `cc59fa9ab0` checkout / oracle jar），逐项取证并钉实名锚：`xpl.render` gen 通道全链（`KernelCliGenCommand.renderTemplate` → XCodeGenerator 实名文件）、模板目录 VFS 挂载（`nop.core.resource.dir-override-vfs`）、`-i`/`-P` scope 注入变量名与优先级、产物捕获/排序/sha256/逐字节复制/空产物删除/`@` 前缀忽略、`.xgen` vs `.xpl` 输出模式决策表（含 `render-xml-interp` expected 的 `<?xml…?>` 声明头注入来源——driver §a「.xgen = text 输出模式」表述与该 expected 形态的差异须实测裁决，open question 1）、`xpl:lib` 解析机制实名锚、渲染失败 errorCodes 提取链（`errorCode=<token>` 提取 + `not-allow-unknown-tag`/`scope-var-is-undefined` 两码族实名定义行）、`.xrun` 模板文件在本通道的行为（open question 4）。**证据规则：每个裁决行锚 Nop 实名文件/实测 record；无法确证如实标 `unverified`。**
- [x] 决策：四态裁决表逐构造落 owner doc 新 §——以 `modules/nop-xpl` 实态（`XplEngine::render` 单模型内存面 + 11 内置标签 + escape xml/none）为「支持」基线：模板目录装载/产物捕获/逐字节复制/空产物删除/`-i`/`-P` 注入为「MoonBit 端待落地（Phase 2）」状态行而非已支持；c:include 文件解析当前为显式不支持（README 降级表）→ 裁决 Phase 2 落地范围 vs Deferred；XML 输出模式声明头、`${'$'}` 转义引 §3/INV-P1~P4 交叉引用；XLib impl 不可达与 XGen 无独立通道按冻结口径如实登记；宏标签/c:script/try/throw 交叉引用 §10 显式不支持口径。裁决表含「与 Nop 参考语义的已知偏差清单」（沿 §10.2 D-序列续编，含：MoonBit `EBadCallTarget` vs Nop `nop.err.xlang.exec.scope-var-is-undefined` 码文本映射裁决位——按 Coordinator ruling 6 口径落表）。
- [x] 证明：裁决表每行可溯源（实名锚/实测命令/退出码）；4 份冻结 case 的 case.json/expected/checks-README 全读并逐条对照裁决表行（裁决 5）；`age-docs` exit 0；`plan-check` exit 0。

退出标准：

- [x] owner doc 新 § 就位：四态裁决表 + 偏差清单 + XLib/XGen 通道登记 + 探针证据锚，冷启动读者可据此执行 Phase 2/3；§10 交叉引用零重述。
- [x] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需）。
- [x] `docs/logs/` 更新（裁决记录一节；slug 后缀日志文件）。

## Phase 2 — `xpl.render` MoonBit 执行面裁决 + runner adapter 落位

目标：`nop-compat/runner/`（新 `driver_xpl.mbt`，或执行首日裁决的落位 module——Coordinator ruling 3）、`modules/nop-xpl/`（如需模板目录装载/include 解析/输出模式扩展）、`nop-compat/runner/support-matrix.json`（矩阵翻转），module README/INV
技能：nop-git

Phase 首日显式动作：确认 roadmap 专属 worktree `../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`）。

- [x] 决策：渲染面落位裁决（执行首日定案写入 Execution 记录，ruling 3）：候选 (a) 纯 runner adapter（wire `nop-xpl` parse+exec 现有面，目录装载/产物捕获在 adapter 层新建）vs (b) `nop-xpl` module 内扩展目录级 render + adapter 薄壳。裁决依据：c:include 文件解析、输出模式决策、产物文件系统语义的归属层次与 module 依赖方向（exec → nop-codegen render 契约已存在）；沿 WI6「不重建第二套语义」判据，落位理由实写。若 c:include 落 adapter 层，`modules/nop-xpl` README 降级表如实更新（ruling 7 硬约束）。
- [x] 决策：错误码映射裁决（执行首日定案，ruling 6 口径）：`render-undefined-function` 冻结 expected 钉 `nop.err.xlang.exec.scope-var-is-undefined`，MoonBit 侧为 `EBadCallTarget`/`EUndefinedVar`（§10.2 D-3/D-5 声明不复刻码文本）——adapter 层逐 case 错误码映射表（合法口径：冻结 expected 钉 Nop 外部可观察码文本，adapter 产出外部对等行为即兼容目标；映射逐 case 显式表列进 owner doc 偏差清单续编、锚冻结 case 依据，不全局推断、`[U]` 不宣称已验证）。
- [x] 新增：`xpl.render` 执行面——模板目录装载（`.xgen`/`.xrun` 执行、非模板逐字节复制、`@` 前缀忽略）、parse（未知标签 → `PUnsupportedTag` → `not-allow-unknown-tag` 形）、exec 渲染、产物排序捕获（sha256/text，空产物删除语义按冻结 expected 断言面）、`-i`/`-P` scope 注入等价物、`{exitCode, errorCodes, outputs}` 信封对齐 driver §b——逐项对 4 冻结 case 的 expected 断言形；比较/信封复用 WI6 已交付语义（`json_normalized_excluding`），零重实现。
- [x] 新增：矩阵翻转——经 `flip_override` 机器派生对恰 4 条 `dsl:xpl#render-*` 落 caseOverride（NotRun→Pass 按 adapter 实测判定；dsl surface 条目维持 not-run 口径仅更新 note），矩阵守卫 `node nop-compat/tools/check-support-matrix.mjs` exit 0（intra-phase guard，frontmatter verify 清单外的显式路径守卫——评审 P2-1）；XLib impl/XGen 缺口维持矩阵缺失能力注记（gate 登记，不翻转）。
- [x] 证明：`moon-test-xpl`/runner 契约向量全绿（含 4 冻结 case 形内联镜像：两成功形 exit 0 + 逐产物 sha256/text 断言、两拒绝形 exit 1 + errorCodes 精确断言；正例对照 + 显式拒绝形各覆盖）；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0；若 adapter 落 runner 层，runner 测试覆盖随 `moon-test-all` 与 `ci-report.sh` step4 双通道实跑并记 NOTE（沿 WI6 caveat 形）。

退出标准：

- [x] `xpl.render` 执行面行为落地：4 冻结 case 形确定性判定，已交付子集外构造 fail-loud 零静默。
- [x] 矩阵恰 4 条 caseOverride 翻转有 machine-derived 证据（`report-cli` 逐 case 判定，`digest-consistency` exit 0——镜像零改动实证）。
- [x] module README/INV 更新（保真/降级表登记新增面与宿主排除项）。
- [x] `docs/logs/` 更新（实现一节）。

## Phase 3 — `dsl:xpl` 证据固化 + 全树验证

目标：契约测试向量（Phase 2 已落），`nop-compat/reports/latest.json`（由 `ci-report.sh` 再生，如矩阵变化则入库）
技能：无

- [x] 证明：`moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0，新基线计数实记）；`report-cli` 报告 `suiteVersion=1.1.0`/digest `65e812b8…` 一致（`E-REPORT-SUITE-VERSION` 守卫）；`digest-consistency` exit 0。
- [x] 证明：证据等级 `[V]/[S]/[U]` 逐条标注于契约测试注释与 owner doc 裁决表；channel-gap 事实（XLib impl、XGen 独立通道、求值面延续 WI6 口径）与「无 case 通道不宣称兼容」写入 owner doc §与执行记录。
- [x] Follow-up（晋升触发器：ISS-0054 获批或 nop-parity-acceptance 落 XLib/XGen 可执行 case 载体）：登记触发条件于 Deferred 段与 owner doc §；本计划内仅登记，不动 suite。

退出标准：

- [x] 全部门禁 key（frontmatter `verify` 全清单）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [x] `nop-compat/suite/` 只读镜像零字节改动（`digest-consistency` + git 状态实证）。
- [x] `docs/logs/` 更新（验证收口一节，slug 后缀文件）。

## Phase 4 — 独立复审 + 收口

目标：`docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`，本计划
技能：无

- [x] 独立复审（冷启动子代理 dsl-wi7-reverifier，≠ 起草者/执行者）：复核 4 冻结 case 判定面（逐 sha256/text diff 字节命中）、矩阵翻转（恰 6 caseOverrides）、owner doc 裁决表（锚点自证）、payload 不动点卫生（双跑复现 9875fc04、prose 零完整 hash）→ 复审回执（Draft Review Record iteration 2）。
- [x] 证明：复审 pass（dsl-wi7-reverifier delta 轮见 Draft Review Record iteration 2）；`plan-check` exit 0；`node tools/check-plan-receipt-format.mjs` 0 malformed（208 plans）。

退出标准：

- [x] 复审 pass；closure audit 由独立第三方（dsl-wi7-closure-auditor，≠ 执行者/起草者/复审者）出具 accepted 回执（本节 accepted 行，payload=67a9d36c385a1eb8b220b2e3b9bcab680ddcf5ca1e4bc0fcc098cb31c648f3a2 时点——后经 coordinator 文本修正轮重钉至交付时点，见 Verification 现值）。
- [x] record-note 评估完成（结论 + 载体或记录否定），记入 closure 日志节（coordinator 主 checkout 日志）。——结论：oracle 探针记录保存（probe scratch 即弃）由独立复审自跑复现兜底有效；成员级 gate 措辞注记与日志计数标注歧义均为措辞级（无 truthiness 影响），低于 lesson 立项阈值；load-tool 链还原教训（仅经记录的工具链再生 payload 文件）已由审计者披露留痕。结论与载体随交付在主 checkout docs/logs/2026/12-30.md 收口条目落位。

## Execution

- Executor: dsl-wi7-executor
- （executor-of-record = 交付负载产出者，冷启动独立子代理，≠ 起草者 dsl-wi7-planner/评审者 dsl-wi7-plan-reviewer/复审者 dsl-wi7-reverifier/closure dsl-wi7-closure-auditor；worktree `../worktrees/nop-moonbit-nop-dsl-compat`，branch `nop-dsl-compat`。）op-dsl-compat`，branch `nop-dsl-compat` @ `91f43a8`。2026-12-30 执行。）
- Decision 1（渲染面落位，ruling 3）：**module 层落位（候选 b：`modules/nop-xpl/src/gen` gen 通道面 + runner 薄 adapter 壳）**。理由：c:include 文件解析与 html 输出模式 prolog 是模板语义（模板面归属），与 exec 单模型渲染同属 `nop-xpl`；若落 adapter 层 = runner 携带第二套模板语义实现（违背 WI6「不重建第二套语义」判据）。runner `driver_xpl.mbt` 仅承载 request 形参、scope 注入（`-P` 胜 `-i` probe 等价）、信封与 D-6 映射。依赖方向 runner → nop-xpl/gen（root `moon.mod` 增 `entropy-cloud/nop-xpl@0.1.0` import）；ruling 7 硬约束同步满足：`modules/nop-xpl` README 降级表如实更新（c:include 在 gen 通道面内落，parse/exec 单模型主面口径不变）。执行中新发现的解析面增量（锚冻结 case）：属性表达式 `${expr}` 剥壳形、数组字面量 `[...]`（nop-xlang `EList`→VList + VM `BuildList` + nop-code 两 match 面补臂）、调用后缀 `f(args)`（ECall）——均收窄增量、契约向量双向断言。
- Decision 2（错误码映射，ruling 6）：adapter 层逐 case 显式映射表（owner doc §11.4 D-6a~D-6d），每行锚冻结 case/oracle probe：`PUnsupportedTag`→`not-allow-unknown-tag`（render-error-bad-template [V]）；`EBadCallTarget`（exec `XlangEvaluator` 包装为确定性 `PEval("expression evaluation failed: EBadCallTarget…")` 前缀，adapter 按前缀识别）→`scope-var-is-undefined`（render-undefined-function [V]）；`.xrun` 非空产物→`not-allow-output`（edges probe [V]）；其余失败类不映射码（fail-loud exit 1 + errorCodes []，D-6d 负例向量：EDivZero 不发码）。成功形态恒 errorCodes=[]——映射码仅在对应真实失败类上发出。

## Independence Record

- 计划作者：dsl-wi7-planner（冷启动起草）· 计划评审：dsl-wi7-plan-reviewer · 执行者：dsl-wi7-executor · 复审：dsl-wi7-reverifier · 结项审计：dsl-wi7-closure-auditor（五方互异，回执以实际 dispatch 为准）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-9300-wi7-xpl-template-render-compat-plan-1-a3f9c2d1 to dsl-wi7-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-9300-wi7-xpl-template-render-compat-plan-1-a3f9c2d1
  （冷启动独立评审：机械门禁 plan-status PASS + check-plan-receipt-format 0 malformed；deps 三项 [x] 复证；roadmap WI7 范围逐项覆盖、无 WI8/WI9 吸收；证据抽查全实——nop-xpl ast/parse/exec 实态、XplEngine::render 单模型内存面、README c:include/c:import 降级表 ：59、冻结 xpl.md 契约逐字、4 份冻结 case 全读（含 render-xml-interp `<?xml…?>` 头与 §a text 模式矛盾=open question 1）、support-matrix dsl 条目、ISS-0054、WI6 先例与交付物交叉引用准确；verify key 全部真实。裁决：ruling 6 错误码映射**非诚实风险**（映射真实 MoonBit 失败类→冻结外部可观察码，护栏齐备）+ P2-2 显式化句（已折叠）；P2-1 check-support-matrix 为 verify 清单外显式路径守卫（已折叠）；P3 裸 WI7=先例一致。residual：Nop 侧探针结论执行前未验证（计划已强制 [U] 标注）、xml 输出模式矛盾须 Phase 1 先裁决再进 Phase 2 信封（时序已排）。评审方按 guide 于接受时翻 status → active。）

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内；payload 完整 hash 只出现在 plan 回执行实时值，日志 prose 一律截断-8 或「plan 行实时值」措辞；本节起始为空，append-only。）

- payload 146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff base=91f43a84dc6655561c5b3fae3f51c8bd2f423bde paths=["docs/logs/2026/12-30-nop-dsl-compat.md","docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md","docs/plans/nop-dsl-compat/2026-12-30-9300-wi7-xpl-template-render-compat-plan.md","modules/nop-code/src/index/calladapt.mbt","modules/nop-code/src/index/index.mbt","modules/nop-xlang/src/compiler.mbt","modules/nop-xlang/src/contract.mbt","modules/nop-xlang/src/expr.mbt","modules/nop-xlang/src/instr.mbt","modules/nop-xlang/src/vm.mbt","modules/nop-xpl/README.mbt.md","modules/nop-xpl/src/gen/gen.mbt","modules/nop-xpl/src/gen/gen_test.mbt","modules/nop-xpl/src/gen/moon.pkg","modules/nop-xpl/src/parse/expr.mbt","modules/nop-xpl/src/parse/parse.mbt","moon.mod","nop-compat/reports/latest.json","nop-compat/runner/README.md","nop-compat/runner/adapter_exec.mbt","nop-compat/runner/driver_xpl.mbt","nop-compat/runner/driver_xpl_tests.mbt","nop-compat/runner/moon.pkg","nop-compat/runner/registry_generated.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/support-matrix.json"]
- pass moon-check wi7-exec-g1 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass moon-check-all wi7-exec-g2 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass moon-fmt wi7-exec-g3 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass moon-test-all wi7-exec-g4 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass moon-test-xpl wi7-exec-g5 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass moon-test-xlang wi7-exec-g6 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass moon-info wi7-exec-g7 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass digest-consistency wi7-exec-g8 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass report-cli wi7-exec-g9 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass age-docs wi7-exec-g10 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff
- pass plan-check wi7-exec-g11 exit=0 payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff

（RAW 尾行：moon test --target all — wasm `Total tests: 2458, passed: 2458, failed: 0` · wasm-gc `Total tests: 2401, passed: 2397, failed: 0, unsupported: 4` · js `Total tests: 2403, passed: 2403, failed: 0` · native `Total tests: 2463, passed: 2461, failed: 0, unsupported: 2`——对 WI6 收口基线 2441/2384+4/2386/2446+2 均匀 +17/+17/+17/+17 零回退；`check-test-counts.mjs 2458,2401,2403,2463` exit 0。runner 包四后端 179/179；ci-report summary pass=6 fail=0 not-run=226 error=0 aggregate=not-run。intra-phase guard：`check-support-matrix.mjs` exit 0。payload 定点复现见下方 NOTE。）

## Closure

- dispatch audit #audit-20261230-2026-12-30-9300-wi7-xpl-template-render-compat-plan-1-5c8e21d4 to dsl-wi7-closure-auditor
- accepted #audit-20261230-2026-12-30-9300-wi7-xpl-template-render-compat-plan-1-5c8e21d4: final closure audit PASS by dsl-wi7-closure-auditor（独立子代理，冷启动，第 5 互异角色）——payload fixed point 审计者自行双跑复现 9875fc04…（26 路径 dirty 集合 diff 恰等）；行为核心 9 向量与冻结 expected 逐 sha256/text diff 字节命中（709c9c22/99585c11/527419cf/a81d3907）；owner doc §11 锚点自证（xpl.register-model.xml @ cc59fa9ab0 自读：xpl/xgen→HtmlXplModelLoader、xrun→NoneXplModelLoader）；矩阵恰 6 caseOverrides（2 WI6 + 4 WI7）、embed-suite 再生 moonfmt 字节稳定；report-cli pass=6/not-run=226；13 gate RAW 全符；诚实性/零触碰全过（审计过程自披露的 latest.json/registry 误覆盖已经 ci-report.sh 与 embed-suite --matrix + moonfmt 规范链完整还原，最终快照复现证明字节恒等）。record-note 评估=coordinator 主 checkout 日志职责（下方勾选注记）。payload=146a415765af575c2596a8d1f180d37ab4dd3027b3c7241d67332b2c604a1cff ownership=whole-files

## Deferred But Adjudicated

### XLib impl 模板渲染通道（业务模型注册投影）

- 分类：`channel-gap`（driver `xpl.md` §a 冻结不可达口径）
- 未阻塞结项的原因：impl_*.xpl 渲染依赖业务模型类型 classpath 注册（`.xwf` 未注册）；分支 3 boot 后运行时投影超出外部可观察边界，WI4 Phase 1 裁决归 WI5/WI7 carrier 如实登记，不落 case。
- 需要后续计划：`no`（reopening event：ISS-0054 item 2 类人类批准使模型类型注册通道可达，或 nop-parity-acceptance 落对应 case 载体时另立计划）

### XGen 独立外部通道

- 分类：`channel-gap`（frozen contracts 无 xgen 独立通道；`.xgen` 仅为本面模板表示形）
- 未阻塞结项的原因：Phase 1 探针裁决 XGen 表示面已由 `xpl.render` gen 通道承载；独立通道新增 = Nop 参考实现代码变更（ISS-0054 同类 gate）。
- 需要后续计划：`yes`（Next plan: 触发条件 = 人类批准通道新增或 nop-parity-acceptance 扩容需求登记后，经 parity carrier 走 record/审核/SemVer 流程）
