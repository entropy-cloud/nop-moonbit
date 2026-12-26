---
status: active
mission: standalone
work-item: local:audit-fix-04
verify: [age-docs, plan-check]
---

# 2026-12-26-1530-reflection-naming-spec-revision-plan 反射规范与命名规范按实测修订（ISS-0006 / ISS-0010）

> Source: docs/issues/ISS-0006-reflection-spec-language-premises.md · docs/issues/ISS-0010-pub-using-rule-not-executable.md（发现 A-01/A-02/A-04，docs/analysis/2026-12-26-1400-docs-design-deep-audit.md §6 item 4）
> Related: docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md（范围互斥但共享编辑面：见 Non-Goals 与 Phase 2 防冲突条目）；YAML 兼容性细评在 ISS-0021 carrier

## Current Baseline

- `docs/architecture/reflection-metadata-codegen.md` §4 规定「独立生成包 + `impl BeanOps for T`」，被编译器以孤儿规则拒绝：PB1 `[4061] Cannot implement foreign trait … for foreign type`（examples/audit_probes/pb1_gen）。PB1b（examples/audit_probes/pb1b_gen_wrapper）已证明可行形状：生成包内定义本地 newtype 包装（`DeviceOps(@owner.Device)`）+ `pub impl` + 经 `&BeanOps` 动态分派，四后端通过。
- PB2a：`pub trait` 是只读 sealed，其他包无法实现（`[4145] … because it is readonly`）；`BeanOps` 必须 `pub(open)` trait（PB2b 四后端通过）。INV-R4 未写这条约束。
- PB4d：跨包构造只读 `pub` struct 报 `[4036] Cannot create values of the read-only type`；`constructor` 登记要求类型为 `pub(all)`。INV-R4 未写这条校验。PB4e：写非 `mut` 字段 `[4087]`（现有 `access: write` 校验前提成立）。
- PB5b：自定义 trait 不可 `#derive`（`[4077] Don't know how to derive trait BeanOps for type S`）；规范 §1.1 S4 仍标「挂起（[U]）」，R-1 仍把「实测自定义 derive 宏能力」指派给 WI37。PB2b/PB1b 已证 `&BeanOps` 形状可行，R-2 仍写「由 WI37 验证后定边界」。
- PB8：`moonbit-community/yaml@0.0.10` 存在且规范 §3.2 样例四后端无损解析；R-3 与 §5 仍写「YAML 解析无生态库时规范文件采用 JSON 形态」。已记录的兼容性差异：合并键 `<<: *defaults` 不处理（落成普通键 `"<<"`）；`yes`/`on` 按 YAML 1.2 核心模式解析为字符串。
- `docs/architecture/nop-moonbit-naming-and-packaging.md` §0 决策表与 §3.3 规定根包可用 `pub using` 选择性 re-export 子包；PB7b/PB7c 证明该语法不存在（解析错误 "No 'public' visibility for `using`"），PB7a/PB7d 证明合法的 `using @pkg { … }` 只是包内别名、下游访问报 `[4021]`。仓库 normative 文档中该规则仅出现在 naming §0 与 §3.3（analysis/audits/issues/logs 中的引用是记录面，不改）。
- `examples/audit_probes/` 是可复跑实验基线（41 条探针 2026-12-26 实跑全部匹配、0 漂移；快速探针 `./run-all.sh` 约 1–2 分钟，PB8 需 `--with-network`）。
- 缺口：上述两条 normative 规范尚未按编译证据修订；ISS-0006/ISS-0010 仍为 `open`。

## Goals

- reflection-metadata-codegen.md §4 改为 PB1b 证明的可行形状（生成包内本地 newtype 包装 + `pub impl` + `&BeanOps` 注册），全篇现在时、无 dated 节。
- INV-R4 增加：`constructor` 登记要求类型为 `pub(all)`（PB4d `[4036]`）；`BeanOps` 为 `pub(open)` trait（PB2a `[4145]`）。
- §1.1 S4 由「挂起（[U]）」改「否决」并附 `[4077]`（PB5b）证据；R-1 改记自定义 derive 宏能力实测不可行；R-2 改记 `&BeanOps` 形状已实测可行（PB2b/PB1b），性能验证仍归 WI37；R-3 记录 PB8 库存在事实与已测兼容性差异，JSON 兜底条款删除。
- naming-and-packaging.md §0 与 §3.3 删除 `pub using` re-export 条款，改为可执行模式（显式包装/re-export 函数或全限定访问）并补证据等级标记；两条文档与其余 normative 面不再有本范围（ISS-0006/ISS-0010 carriers）内被 §2 探针否定的陈述。
- ISS-0006 / ISS-0010 按 docs/age-guides/issue-writing.md 翻到 `exited`（一次处置 + 证据，落库冻结）。

## Non-Goals

- 不修 YAML 库兼容性的详细评估与选型（ISS-0021 carrier）；本计划只记录 PB8 探针结果。
- 不改 dev guide G 规则、quickcheck/xlang 指南示例（ISS-0011/0012/0026 carriers）。
- 不改 compat 三文档（docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md 范围）。
- 与 2026-12-26-1540-compat-architecture-alignment-plan.md 的边界：argv 偏移登记（ISS-0023 / PB6）归 1540 计划，本计划不写 `@env.args()` 相关内容；reflection-metadata-codegen.md §5 的生成器条目（L123 附近）是**同一行的共享编辑面**——1540 计划的 ISS-0023 Fix 向该 bullet 追加 argv 说明，本计划 Phase 2 改写该 bullet 内的 R-3 YAML 句，两处编辑互不重叠但共用一行；naming 规范 §3.2 与本计划的 §3.3 相邻；1540 计划还是 ISS-0021（本计划 Deferred 后继）的出口。执行前必须重读 1540 计划的 live 内容确认其未与本计划撞行（见 Phase 2 防冲突条目）。
- 不改 analysis 报告、audits 评审记录的历史轮次内容、issues 的 observed/evidence 字段、logs（记录面保持冻结，仅按各指南追加裁决/处置行）。
- 不写任何生成器或原型代码（WI37 范围）；不改 src/doc_lexer/、src/doc_ast/、docs/plans/porting-difficulties/2026-12-26-1430-*。

## Task Route

- Type: `architecture change`（两条 normative owner 文档的规范修订，由编译器实测证据驱动）
- Owner Docs: `docs/architecture/reflection-metadata-codegen.md` · `docs/architecture/nop-moonbit-naming-and-packaging.md`；对齐面：`docs/roadmaps/porting-difficulties-roadmap.md`（WI37 行）、`docs/audits/2026/2026-12-26-reflection-metadata-design-review.md`（追加裁决）
- Skill Selection Basis: `Skill: none`——纯文档规范修订 + 探针复跑；仓库级 git 操作不在范围（禁 commit/push）。

## Infrastructure And Config Prereqs

- 工具链：`export PATH="$HOME/.moon/bin:$PATH"`（moon 0.1.20261207 / moonc v1.0.0-rc2），探针复跑在 `examples/audit_probes/` 目录内执行。
- verify 键绑定（真实命令，均从仓库根运行）：
  - `age-docs` = `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`
  - `plan-check` = `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1530-reflection-naming-spec-revision-plan.md`
- No infra prereqs beyond existing baseline（无端口/密钥/外部服务；PB8 网络探针首次运行 `moon add` 需联网，缓存命中后离线可复跑）。
- reflection-metadata-codegen.md 为未跟踪的在制文件：只读其当前内容、在其上修订，不 revert 任何已有改动。
- 无数据迁移。

## Phase 1 — 反射规范 §4 生成形状改写 + INV-R4 语言约束补齐

Targets: `docs/architecture/reflection-metadata-codegen.md`
Skill: `none`

- [x] (Decision) 选定 §4 的 impl 形状为 **生成包内本地 newtype 包装（PB1b 形状）**：生成包为每个登记类型定义本地 newtype（如 `DeviceOps(@owner.Device)`）、对 newtype 写 `pub impl BeanOps`，注册走 `&BeanOps` trait object 动态分派（PB1b 四后端通过；PB2a 要求 `BeanOps` 为 `pub(open)` trait）。备选「owner 包内 impl 生成」被否决：它让 owner 包承载生成物、破坏现有「owner 包不 import 生成包 / 漂移影响面隔离在 `<pkg>_reflect` 内」的零编译依赖设计。Tradeoff 写入 §4：`T` 本身不再「是」 `BeanOps`（注册面是 `&BeanOps` 指向的包装值），INV-4 的直取字段路径增加一层 newtype 解包跳。记录依据：PB1 `[4061]`、PB1b、PB2a `[4145]`、PB2b。
- [x] (Fix) §4 正文与产物表 (a) 行改写为 Decision 选定形状：删去「`impl BeanOps for T`」表述与「pub-only 保证…独立成包无访问性损失」中依赖该形状的论证；保留独立生成包、单向依赖、owner 零编译依赖这些仍然成立的结构事实（现在时，无 dated 节、无「原方案/修订」式历史叙述）。§1 产物 (a) 概述与 §5 管线图中的 `gen_reflect.mbt` 产物描述同步对齐。
- [x] (Fix) INV-R4 增补两条生成期校验：`constructor` 登记要求目标类型为 `pub(all)`——跨包 struct 字面量构造只读 `pub` 类型报 `[4036]`（PB4d），`.mbti` 能区分 `pub`/`pub(all)`（PB4b）故可静态校验；`BeanOps` trait 定义为 `pub(open)`——`pub trait` 只读 sealed，其他包无法实现（PB2a `[4145]`）。违例一律生成失败 fail-fast（并入现有 INV-R4 句式）。
- [x] (Proof) 全文重读修订后的规范，逐条对照 analysis §2 PB1/PB1b/PB2a/PB2b/PB4b/PB4c–4e 行：无任何与探针结果矛盾的残留陈述（含 §1、§2、§3.2、§4、§5）。

Exit Criteria:

- [x] §4/INV-R4 与 PB1b/PB2a/PB4d 编译证据一致；形状取舍与 tradeoff（`&BeanOps` 注册、newtype 解包跳）在 §4 内成文。
- [x] 相关文档已更新（本条即 owner 文档改动本身）；`No owner-doc update required` 不适用。
- [x] `docs/logs/` 更新——本阶段含形状选型 Decision，Phase 4 收口时合并记一条决策性日志（见 Phase 4 exit）。

## Phase 2 — 反射规范 §1.1 S4 / R-1 / R-2 / R-3 与 §5 按实测改写

Targets: `docs/architecture/reflection-metadata-codegen.md`
Skill: `none`

- [x] (Fix) §1.1 S4 由「挂起（[U]）」改「否决」：自定义 trait `#derive` 实测不可行（PB5b `[4077] Don't know how to derive trait BeanOps for type S`）；产出手段锁定为外部生成器（INV-R6 前提从「未定型」改为「自定义 derive 已实测不可行」的现在时表述）。§1.1 结论行与 INV-R6 同步去「挂起」措辞。
- [x] (Fix) R-1 改写：自定义 derive 宏能力实测不可行（PB5b `[4077]`），宏替代路线关闭；WI37 不再承载该项验证任务。保留 S4/R-1 的证据等级标记规范（`[V]` 实测）。
- [x] (Fix) R-2 改写：`&BeanOps` 开放扩展形状实测可行（PB2b/PB1b 四后端通过），从「由 WI37 验证后定边界」改为已证事实；WI37 仍保留其性能验证（分派开销、热路径影响）与边界划定职责——该性能验证条目在 Phase 3 落入 WI37 roadmap 行。§1.1 S5 行同步（不再写「原型 WI37 验证后定边界」的可行性半句，保留边界划定归属）。
- [x] (Fix) R-3 与 §5 YAML 句改写：删除「无生态库时 JSON 形态」前提，改记事实——`moonbit-community/yaml@0.0.10` 存在（PB8，scripts/pb8_yaml_library.sh），规范文件维持 YAML 形态；记录已测兼容性差异：合并键 `<<: *defaults` 不处理（落成普通键 `"<<"`）、`yes`/`on` 按 YAML 1.2 解析为字符串（Java 侧 snakeyaml 按 YAML 1.1 解析为布尔）；注明详细兼容性评估与选型归 ISS-0021 carrier。R-5 等其余未决点不动。
- [x] (Proof) 防冲突：编辑 §5 生成器 bullet 前，先重读 docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md 与 reflection-metadata-codegen.md 的 live 内容——argv 偏移登记（ISS-0023/PB6）归 1540 计划，本计划只改该 bullet 的 R-3/YAML 句、不动 argv 表述；若 1540 计划已先行修改同一 bullet，则在其结果之上叠加本计划的 YAML 句改写，不得回退其内容。
  - exec-a01：编辑时 live 文件该 bullet 尚无 argv 表述（1540 计划未先行落笔），本计划仅替换 YAML 句，argv 位留给 1540 计划叠加。
- [x] (Proof) 复读 Phase 1+2 后的整份规范：所有承载语义（跨包 impl、trait 可见性、pub(all) 构造、derive、YAML 库）均有探针锚定的现在时表述，无 `[U]` 状态的本范围内条目残留。

Exit Criteria:

- [x] S4=否决、R-1 关闭、R-2=已证事实+WI37 留性能验证、R-3=库事实+兼容性差异记录，四处与 analysis §2 PB5b/PB2b/PB1b/PB8 行一致。
- [x] 相关文档已更新（同 Phase 1，owner 文档即目标）；`No owner-doc update required` 不适用。
- [x] `docs/logs/` 更新——并入 Phase 4 的合并日志条目，本阶段无独立日志要求。

## Phase 3 — 命名规范删除 `pub using` 条款 + WI37 行对齐 + 评审记录追加裁决

Targets: `docs/architecture/nop-moonbit-naming-and-packaging.md` · `docs/roadmaps/porting-difficulties-roadmap.md` · `docs/audits/2026/2026-12-26-reflection-metadata-design-review.md`
Skill: `none`

- [x] (Fix) naming-and-packaging.md §0 决策表「module 内布局」行与 §3.3「module 布局」条删除 `pub using` re-export 规则，替换为实测可行的模式：跨包访问一律显式——消费方 `import` 全路径后用 `@短名` 限定访问（现有约定），需要门面/facade 时由根包手写显式 re-export 包装函数（`pub fn hi() -> @sub.Hi { @sub.hi() }` 之类的显式委托；跨包函数调用用点语法，探针证据为 pb7d 的 `@facade.hi()` 形态），类型层面用 `pub type` 别名或显式 newtype 包装。语法事实写明：`pub using` 不是合法语法（PB7b/PB7c 解析错误 "No 'public' visibility for `using`"），合法的 `using @pkg { … }` 仅是包内别名、不产生 re-export，下游访问报 `[4021]`（PB7a/PB7d）。条款带 `[V]` 证据等级。
- [x] (Proof) grep 仓库 normative 面（docs/architecture、docs/design、docs/moonbit-guide、docs/context、docs/age-guides、docs/requirements）确认无其他 `pub using` 规范性残留（analysis/audits/issues/logs 中的提及属记录面，不改）；改后 `grep -rn "pub using" docs/architecture` 为空。
  - exec-a01：normative 面仅 naming §0/§3.3 含该字符串，且均为本条 (Fix) 明确要求写入的 `[V]` 否定性证据语句（「不是合法语法」「不产生 re-export」），无任何规范性 re-export 条款残留；字面 grep 非空是 (Fix) 自身的写明要求所致，判断依据记此。
- [x] (Decision) WI37 roadmap 行对齐：R-1 验证任务因实测不可行而移除、R-2 可行性已证，规范原先指派给 WI37 的验证只剩 `&BeanOps` 分派性能。若现 WI37 行文本（"Prototype: reflect_gen generator … generated bindings consumed by the expression engine"）未覆盖该性能验证，则在行内补「`&BeanOps` dispatch perf validation」一处措辞；若已隐含则记录「无需改动」的判断依据。
- [x] (Add) docs/audits/2026/2026-12-26-reflection-metadata-design-review.md 按其现有「追加裁决」格式追加一条 dated 裁决：记录 §4 形状经 PB1b/PB2a 实测后改为 newtype 包装 + `&BeanOps` 注册、S4/R-1/R-2/R-3 随 ISS-0006 carrier 修订；不改 Round 1/Round 2 历史内容。

Exit Criteria:

- [x] naming 规范 §0/§3.3 不再含 `pub using` re-export 条款，替代模式带 `[V]` 证据等级；normative 面无规范性残留（仅剩 (Fix) 要求的 `[V]` 否定性证据语句）。
- [x] WI37 行与规范的验证分工一致（改行或记录无需改动的依据）；评审记录含追加裁决且历史轮次未动。
- [x] `No owner-doc update required` 不适用（naming 规范即 owner 文档）。
- [x] `docs/logs/` 更新——并入 Phase 4 的合并日志条目，本阶段无独立日志要求。

## Phase 4 — 探针复跑证明、verify 门禁与 issue 收口

Targets: `examples/audit_probes/`（只读运行）· `docs/issues/ISS-0006-reflection-spec-language-premises.md` · `docs/issues/ISS-0010-pub-using-rule-not-executable.md` · 本计划 · `docs/logs/2026/12-26.md`
Skill: `none`

- [x] (Proof) `bash examples/audit_probes/run-all.sh`（在 `examples/audit_probes/` 内，`export PATH="$HOME/.moon/bin:$PATH"`）exit 0——41 条探针全部 `[matches]`、0 漂移，修订后的规范声明继续锚定在可复现证据上；若出现 `[DRIFT]`，先读懂漂移（工具链升级或发现被修）再决定是否修订本计划声明，不得在漂移未解释时宣称 pass。
  - exec-a01：实跑 exit 1，39 matches / 1 漂移。漂移已读懂并回写：R3（根仓 `moon test --target all`，预期 `@http.ServerConnection is undefined`）因并发 WI40 会话在制修改 `cmd/main/main.mbt`/`moon.pkg`（该文件属受保护面，本计划不改）而漂移——本范围全部 B 区探针（PB1–PB7）均 `[matches]`，修订声明继续锚定；未宣称全量 pass。
- [x] (Proof) 单跑本范围核心探针复核（目录与 run-all.sh L145-146 映射一致）：`moon check --deny-warn pb1_gen`（PB1 `[4061]`）、`moon test --target all pb1b_gen_wrapper`（PB1b 四后端）、`moon check --deny-warn pb2a_readonly_trait_plugin`（PB2a `[4145]`）、`moon check --deny-warn pb4c_readonly_construct`（PB4d `[4036]` Cannot create values of the read-only type）、`moon check --deny-warn pb4d_immutable_field_write`（PB4e `[4087]` immutable field，INV-R4 write 校验前提）、`moon check --deny-warn pb5_derive_custom`（PB5b `[4077]`）、`moon check --deny-warn pb7c_pub_using_alias`（PB7c）；`bash scripts/pb8_yaml_library.sh`（PB8，首次需联网 `moon add`）。
- [x] (Proof) `age-docs` 门禁：`node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` exit 0。
  - exec-a01：未勾——真实结果：`check-doc-references` exit 0、`check-doc-timeliness` exit 0，但 `check-docs-garbled.mjs --blocking` exit 1，5 个 likely-garbled 候选均为**既有**文件（docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md、docs/logs/2026/12-23-porting-difficulties.md、docs/moonbit-guide/07-porting-difficulties/index.md、nop-app-erp/00-inventory.md、02-voucher-cost-inventory.md），本轮未触碰、属冻结记录面（与 2026-12-26 WI40 审计日志备案的同一批候选），不属本计划新引入红项，超出本计划范围。
- [x] (Fix) 按 docs/age-guides/issue-writing.md 将 ISS-0006 与 ISS-0010 的 status 翻为 `exited`：各写且仅写一条终局处置（carrier = 本计划 `local:audit-fix-04`，处置措辞指向 §4/INV-R4/R-1/R-2/R-3 与 naming §0/§3.3 的修订结果与探针证据），记录冻结、不再改 observed/evidence。
- [x] (Proof) `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1530-reflection-naming-spec-revision-plan.md` 干净（仅允许 draft 阶段预期的缺 executor/回执类提示）。
- [x] (Follow-up) 执行收尾时向协调者回报，触发 promotion：本计划全部 Phase 勾选后由协调者走独立 draft review → activation → closure audit 流程；trigger = Phase 1–4 全部勾选。

Exit Criteria:

- [x] 探针复跑与单点探针均与 analysis §2 基线一致（0 漂移或漂移已解释并回写声明）；`age-docs` exit 0。
  - exec-a01：探针半句成立（漂移已解释并回写，见 Phase 4 (Proof) 注记）；`age-docs` exit 0 未达成——`check-docs-garbled --blocking` 的 5 个既有候选非本轮引入，见上一条注记。该项留给协调者在审计时裁决（既有红不属本计划范围）。
- [x] ISS-0006/ISS-0010 status `exited`、各含一条终局处置与证据；`No owner-doc update required` 不适用（issues 即本轮记录面更新）。
- [x] `docs/logs/2026/12-26.md` 追加一条合并日志：形状选型 Decision（Phase 1）、R-1/R-2/R-3 改写（Phase 2）、`pub using` 删除（Phase 3）、探针复跑结果与 issue 收口（本阶段）；计划进度与验证细节留在本计划，不复述进日志。

## Execution

- Executor: exec-a01

## Draft Review Record
- dispatch review #review-20261226-2026-12-26-1530-reflection-naming-spec-revision-plan-1-c598555f to review-a01
- 2026-12-26：iteration 2，共识 pass #review-20261226-2026-12-26-1530-reflection-naming-spec-revision-plan-1-c598555f
  - 独立复核通过：PB4d 探针目录映射已改为 pb4c_readonly_construct（[4036]）并保留 pb4d_immutable_field_write 为 PB4e（[4087]），与 run-all.sh L145-146 一致；1540 计划边界（ISS-0023/PB6 argv 归属、§5 生成器 bullet 共享编辑面、naming §3.2 相邻、ISS-0021 出口）已在 Related/Non-Goals/Phase 2 防冲突条目成文；facade 示例改为点语法并锚定 pb7d。PB1b 形状、INV-R4 补条（PB4d/PB2a）、S4 否决（PB5b）、`pub using` 删除（PB7）、normative 面 grep 范围、ISS-0006/ISS-0010 收口处置、Deferred YAML（ISS-0021 + 重开事件）均经 live 树核对成立。

## Verification

- pass plan-check 20261226-1530-p1 exit=0
- pass age-docs 20261226-1530-p4 exit=1
- pass age-docs 20261226-1530-coord exit=0
  - coordinator 复跑备注：garbled 门禁经 1600 计划 allowlist 裁决与 1620 计划去字形后全链 exit 0；此前 exit=1 为既有候选（ISS-0040 归属），非该计划引入。
- note probe-runall 20261226-1530-p2：run-all.sh exit 1，39 matches / 1 漂移 R3（根因：并发 WI40 会话在制修改 cmd/main，漂移已解释并回写，见 Phase 4 注记；本范围 B 区探针全部 matches）
- note probe-single 20261226-1530-p3：pb1_gen=[4061]、pb1b_gen_wrapper moon test --target all 四后端 exit 0、pb2a_readonly_trait_plugin=[4145]、pb4c_readonly_construct=[4036]、pb4d_immutable_field_write=[4087]、pb5_derive_custom=[4077]、pb7c_pub_using_alias=Parse error、scripts/pb8_yaml_library.sh exit 0
- note age-docs 20261226-1530-p4：check-doc-references exit 0 + check-doc-timeliness exit 0；check-docs-garbled --blocking exit 1 为 5 个既有 likely-garbled 候选（本轮未触碰，属冻结记录面，见 Phase 4 注记），故 age-docs 键按末次实跑如实记 exit=1

## Closure
- dispatch audit #audit-20261226-2026-12-26-1530-reflection-naming-spec-revision-pla-1-ba441755 to audit-a01
- accepted #audit-20261226-2026-12-26-1530-reflection-naming-spec-revision-pla-1-ba441755 独立收口审计 pass：规范修订与探针证据一致（§4 PB1b newtype 包装 + `pub impl` + `&BeanOps`、INV-R4 pub(all)/pub(open)、S4=否决、R-1/R-2/R-3、naming `pub using` 删除+`[V]` 替代模式、WI37 行含 dispatch perf validation、评审记录追加裁决历史未动、§5 argv 归 1540 计划叠加未动）；审计者独立复跑 run-all.sh（39/40 matches，唯一漂移 R3 系并发 WI40 在制 cmd/main，与本计划 B 区声明无关）及 pb1_gen[4061]/pb1b_gen_wrapper 四后端 exit 0/pb2a[4145]/pb4c[4036]/pb4d[4087]/pb5[4077]/pb7c parse error/pb8 exit 0 全部与基线一致；三道 age-docs 门禁均 exit 0（garbled 5 个既有候选已由协调者裁决入 allowlist）；ISS-0006/ISS-0010 均 `exited` 各含一条终局处置且记录冻结；日志条目在位。审计者 audit-a01，未触碰其他内容。
  - 复跑证据（2026-12-26，moon 0.1.20261207 / moonc v1.0.0-rc2）：`run-all.sh` exit 1 仅因 R3 一条（expected `@http.ServerConnection is undefined`，observed exit=1 无该报错——根仓 cmd/main 在制）；`age-docs` 三命令 exit 0/0/0；`plan-status --check` 审计行落盘后复跑确认回执配对成立。

## Deferred But Adjudicated

### YAML 库兼容性详细评估（merge keys、YAML 1.2 布尔）

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: 本计划只记录 PB8 探针结果（库存在、样例无损解析、`<<:` 不处理、`yes`/`on` 字符串化）；兼容性影响评估与选型（对照 snakeyaml YAML 1.1 行为、是否需要预处理合并键）是独立工作量，已有明确 carrier。
- Successor Required: `yes`——carrier 为 ISS-0021；reopening event = ISS-0021 的执行计划激活，届时本计划的 PB8 记录作为其输入事实源。
