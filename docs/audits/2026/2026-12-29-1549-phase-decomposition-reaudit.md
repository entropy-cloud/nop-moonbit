# 2026-12-29-1549-phase-decomposition-reaudit — 切分 WI 计划骨架的实质 phase 分解重审

- Auditor: phase-decomposition-auditor（冷启动独立；无前序 reviewer/executor/closure auditor 上下文）
- Date: 2026-12-29（Asia/Shanghai）
- Baseline HEAD: `1326a23cdfd8bb17ba928f481a62121dc8e16ff5`（`docs(audit): confirm split WIs yield 2-6 phase plans`）
- 前序切分设计 commit: `b5d7b876eaf7e5394a6f279c7cb24f520fa3825f`（`docs(roadmap): split oversized compat work items with design slices`）
- Scope: `b5d7b87` 切出的 10 个 compatibility work item：`nop-model-compat` WI6/WI14/WI15/WI16/WI17，`nop-db-schema-compat` WI6/WI13，`nop-engine-compat` WI7/WI15/WI16。
- Working tree: 审计开始时 `git status --porcelain=v1` 仅显示三个有意未提交修改：`docs/age-guides/plan-authoring-and-execution.md`、`docs/skills/common/plan-audit-prompt.md`、`docs/architecture/nop-compatibility-work-slicing.md`。本审计未改动它们；本报告是本次唯一新增文件。
- 本报告是冻结记录；finding 的 disposition 状态只活在 carrier，不回写本报告。

## Verdict 摘要

**VERDICT: issues（未通过）** — 本次新增 findings：**P0 × 0，P1 × 1，P2 × 0**。

- **核心问题已被实质推进**：10/10 切片都不再把“全部工程输出”压在 review 前的唯一一个 phase；每片都有 **至少 2 个**实质工作 phase（9 片为 3 个，`nop-db-schema-compat` WI13 为 2 个）。
- **但修正尚未收干净**：`nop-db-schema-compat` WI13 的 Phase 1 仍是纯基线/setup phase（pin、方言集合、no-sampling、可观察面清单），没有可核验交付；这与修正后 §6 的“前 3 个 phase 都是……实质工作分片”直接冲突，也正是本轮要求严格核查的“基线凑数”形状。故不能给 pass。
- **前次 phase-count-only 的 pass 在本维度上作废**：`docs/audits/2026/2026-12-29-1527-plan-readiness-audit-oversized-wi-split.md` 只核了“每片 4 个 phase 且落在 2–6 内”，没有检查每个 phase 是否承包独立交付；在本次新规则下，它不能作为 phase 分解合规的证据。其其余维度（计数、指针、血缘等）仍可保留，但在 phase 分解维度必须由本重审替代。

## 审查依据与独立证据

读取并交叉核对（均为当前工作树，不以 HEAD 代替三个脏文件的当前内容）：

1. `AGENTS.md`（Hard Rules：一个 WI 一个 plan、2–6 phases、独立执行/审核/收口）。
2. `docs/age-guides/plan-authoring-and-execution.md` 的 `## Plan Size: 2–6 Phases`、独立执行/审核规则、ledger phase 模板与结尾的 phase 说明；并检查全文中的 phase 约束是否互相矛盾。
3. `docs/skills/common/plan-audit-prompt.md` 全部 review dimensions，含新增的 `phase decomposition` 维度。
4. `docs/architecture/nop-compatibility-work-slicing.md` §1–§6 全文（含 49-family 矩阵、10 个计划骨架、§5 指针、§6 检查声明）。
5. `docs/age-guides/audit-execution.md`（finding 格式、severity、carrier 规则）。
6. `git diff HEAD -- docs/age-guides/plan-authoring-and-execution.md docs/skills/common/plan-audit-prompt.md docs/architecture/nop-compatibility-work-slicing.md`，逐条比较 10 个骨架的旧/新文本。
7. 从 `nop-compat/suite/inventories/nop-builtin-models.json` 独立重数 families/items，并逐 phase 求和核对骨架里的族分组。重数结果：**49 families / 11008 items**；`asset-*` 为 **13 families / 1450 items**。模型五片重数为 4/2915、6/1323、8/1350、5/1221、13/1450，与设计 §2、§6 一致；新骨架的 phase 分组之和逐片相等，无漏族、无重复计数。

10 个 roadmap WI 行均为 unchecked，且都只指向对应设计节与 Owner 指针；本审计没有创建或修改任何 plan、roadmap、设计、日志或 code，也没有运行实现级测试（本次是计划设计静态审计）。

## 新规则是否足以拒绝旧形状

### 规则文本

- Plan guide `Plan Size` 新增段：每个 phase 必须承包“a bounded, independently checkable slice of the deliverable with its own exit evidence”；把全部实现放一个 phase 再加 baseline/review/closure 不是分解；Decision/design 与 review/fix phase 只有在产出具名决定或 artifact 时才算数；“A valid two-phase plan has two substantive work phases”。
- Plan audit prompt 新增 review dimension：phase 必须把工作分块成“bounded, independently checkable deliverables with distinct exit evidence”；明确拒绝 `Phase 1 = all implementation` / `Phase 2 = review + closure` 与 placeholder phases。
- 切片设计 §1：最后 phase 可合并独立审核、finding 修复与收口，但前面至少两个实质工作 phase；评审必须检查每个 phase 的交付与退出证据，而非只数 phase。
- 切片设计 §6：每个切片 4 phases；前 3 个是互相独立、各有可核验交付的实质工作分片；最后 1 个合并独立审核/finding 修复与收口；“不存在‘基线确认—单一实施—审核—收口’的包装式骨架”。

### 判断

- **能正确拒绝** `Phase 1 = 全部实现 → Phase 2 = 审核+收口`：Plan guide 直接点名此形状，audit prompt 也把它列为拒绝项；即使 reviewer 只机械数到 2 个 phase，新的 substance 维度也要求检查每 phase 的 deliverable 与 exit evidence。
- **能正确拒绝纯 placeholder**：guide 要求每个 phase 都有独立可核验交付；audit prompt 明写 “reject placeholder phases”。一个只读文件/确认基线、没有 artifact 的 phase 现在应被拒。
- **与 2–6 不矛盾**：2–6 约束的是 phase 数；2-phase plan 只要两个都是实质工作 phase 即可（独立审核/收口可作为 plan 外的 receipt/流程，不必强占 phase）。切片设计允许最后 phase 合并审核+修复+收口，对应 3 个实质 + 1 个收口 = 4 phases，也在 2–6 内。guide 末尾“minimum shape, not a target count”与 2–6 上限不冲突。
- **但规则文本与一个现有骨架不一致**：规则说每个 phase 都要有交付，而 `nop-db-schema-compat` WI13 的新骨架 Phase 1 仍是基线/setup-only。这是 F-1 的规范内部矛盾；规则本身没有漏洞，漏洞是修正没有把该骨架改到位。

## 逐切片评估（当前工作树的新 4-phase 骨架）

“实质工作 phase 数”只计最终 `独立审核/finding 修复与收口` phase 之前、有独立可核验交付的 phase；最后的 review+closure phase 不计。计数/义务列给出族数与 items（DB/engine 按 ORM 数或格式数）。

| # | 切片 | 前三个 phase 的交付（P1 / P2 / P3） | 实质工作 phase 数 | 计数与义务闭合（独立重数） | 冷启动可起草 | 判定 |
| --- | --- | --- | ---: | --- | --- | --- |
| 1 | `nop-model-compat` WI6（§2.1） | P1 `view` 947 + `xml-model` 582 全量加载/校验证据（含 pin 计数与哈希对账）；P2 `xdef` 358 + `xmeta` 1028 全量加载/校验证据，保留 DSL 语义边界；P3 四族唯一 unsupported carrier、未知 family fail-closed 负例、owner 标签一致性 | 3 | 4 families / 2915 items；P1 1529 + P2 1386 = 2915；P3 不新增族，只收束 carrier/负例；无漏族/重复 | 是（§2.1 + scope §4.5/owner doc） | 结构通过 |
| 2 | `nop-model-compat` WI14（§2.2） | P1 `dict` 311 + `i18n` 252；P2 `json-config` 108 + `yaml-config` 99 + `yml-config` 24 与 IoC 边界对账；P3 `beans` 529 + 六族计数/唯一 unsupported carrier/fail-closed 负例 | 3 | 6 families / 1323 items；P1 563 + P2 231 + P3 529 = 1323；IoC 语义仍指向 service-runtime WI1；无漏/无重 | 是 | 结构通过 |
| 3 | `nop-model-compat` WI15（§2.3） | P1 `xgen` 282 + `xpl` 191 + `xlib` 171 的 full-load 证据与模板/求值边界；P2 `xjs` 461 + `xrun` 63 + `xtask` 6 的 full-load 证据并登记 eval→dsl WI8；P3 `flux` 28 + `prompt` 148 证据 + 8 族计数/唯一 carrier/fail-closed | 3 | 8 families / 1350 items；P1 644 + P2 530 + P3 176 = 1350；eval 不入本片兼容声明；无漏/无重 | 是 | 结构通过 |
| 4 | `nop-model-compat` WI16（§2.4） | P1 `mapper` 36 + `register-model` 105 支持子集声明与唯一 carrier；P2 `xdoc` 2 + `xpt` 24 声明 + `amis-page` 1054 out-of-scope carrier；P3 49-family carrier 对账（唯一、0 空白/重复、无 `WI6 登记` 残留）与 owner 标签核对 | 3 | 5 families / 1221 items；P1 141 + P2 1080 = 1221；P3 的 49 行是全量 reconciler，不是重新申领其他片的族；无漏/无重 | 是（§2.4 + §2.0/§5.2 + scope §6） | 结构通过 |
| 5 | `nop-model-compat` WI17（§2.5） | P1 先裁定 13 族 full-load 证据形态/边界，再交付 `asset-css` 4、`asset-csv` 10、`asset-graphql` 6、`asset-properties` 2、`asset-txt` 28、`asset-md` 74 六族证据；P2 `asset-java` 394、`asset-js` 97、`asset-ts` 14、`asset-sql` 16 四族证据；P3 `asset-html` 12、`asset-xlsx` 145、`asset-other` 648 三族证据 + 13 族计数/唯一 carrier/fail-closed | 3 | 13 families / 1450 items；P1 124 + P2 521 + P3 805 = 1450；6+4+3=13；无漏/无重；P1 的裁定有实际交付并列在 P1，不再只是 setup | 是（P1 承担前次 F-1 的 asset 证据形态裁定） | 结构通过 |
| 6 | `nop-db-schema-compat` WI6（§3.1） | P1 固定 pin 162 ORM 全量加载/校验与引用闭包证据 + 钉死声明方言集合、对齐 model WI2 口径；P2 规范化 schema 语义证据（表/列/类型、默认值/继承/Delta、约束/索引/自增/命名）；P3 逐声明方言 DDL 可观察矩阵（顺序、幂等、缺失宿主 `not-run` 唯一 carrier、N×162 不抽样） | 3 | 输入 162 ORM、N 个声明方言；三层义务（加载/闭包、schema 语义、DDL）分别取证；§3 preamble 的 no-sampling/哈希对账/digest 仍覆盖；无重复计数 | 是（§3 preamble + §3.1 + persistence/orm；方言集合的 12 vs 13 仍由声明/前次 F-3 carrier 处理） | 结构通过；见残差风险 R1 |
| 7 | `nop-db-schema-compat` WI13（§3.2） | **P1 仅基线：固定 pin 162 ORM、声明方言集合、no-sampling/哈希对账基线，列清迁移可观察面——没有新增交付证据/具名 artifact**；P2 gen-migration 输出证据（差分、schema/内容、changeset 顺序、version comparator）；P3 migrate 可观察结果（实际建库结果、migration history、失败行为、缺失宿主 `not-run` carrier） | **2**（P2、P3） | 162 ORM 的迁移义务由 P2/P3 承接，没有计数丢失；但 P1 的交付/退出证据缺失，`§6` 的“前 3 个……实质工作分片”不成立 | 可起草，但按新规则 P1 需重写（见 F-1） | **不通过（F-1）** |
| 8 | `nop-engine-compat` WI7（§4.1） | P1 `xlsx` 读写契约、字节编码、往返损失证据；P2 `pptx`/`docx` 的 OOXML 读写契约/字节/往返损失证据；P3 三类格式显式拒绝面、可复用夹具、外部可观察输出闭合（含缺失能力唯一 carrier） | 3 | xlsx/pptx/docx 三格式；P1/P2/P3 合计覆盖 §4.1 全部义务；无漏/无重 | 是（§4.1 + data-formats owner doc） | 结构通过 |
| 9 | `nop-engine-compat` WI15（§4.2） | P1 证据通道与缺失 module 边界裁定（明示未立项 module 不在本片扩实现）+ PDF 外部格式证据；P2 SVG 外部格式证据；P3 Markdown 外部格式证据 + 缺失 module `not-run(missing-capability)` carrier（重开条件） | 3 | PDF/SVG/Markdown 三格式 + 5 个缺失 module 边界；P1 的裁定覆盖全部 5 个边界，P3 登记 carrier；无漏/无重；P1 的“未立项 module 不在本片扩实现”也关闭了前次 F-2 的二义性 | 是 | 结构通过 |
| 10 | `nop-engine-compat` WI16（§4.3） | P1 二进制 record 编解码的字节编码、framing/长度/端序、往返损失证据；P2 格式转换的外部字节/内容结果与损失规则证据；P3 不支持/未知格式与畸形输入的显式拒绝、负例、可复用夹具闭合（唯一 carrier） | 3 | 编解码、格式转换、拒绝三类义务分别取证；record-mapping 明确不重复归 engine WI6；无漏/无重 | 是 | 结构通过 |

**计数总览**：`nop-model-compat` WI6/WI14/WI15/WI16/WI17 = 各 3 个实质工作 phase；`nop-db-schema-compat` WI6 = 3 个、WI13 = **2 个**；`nop-engine-compat` WI7/WI15/WI16 = 各 3 个。即 **9 片 3 个、1 片 2 个；10/10 ≥ 2**。10 片的最终 phase 都是“独立审核、finding 修复与收口”，不计入上述数。

## Findings

### F-1 · P1（blocking）· `nop-db-schema-compat` WI13 的 Phase 1 仍是纯基线占位，且与 §6 的实质分解声明矛盾

- **Anchor**: `docs/architecture/nop-compatibility-work-slicing.md` §3.2 `nop-db-schema-compat` WI13 计划骨架 Phase 1；对照同文件 §6 第三条检查项（“前 3 个 phase 是相互独立、各有可核验交付的实质工作分片”）与 `docs/age-guides/plan-authoring-and-execution.md` §Plan Size 新增的 phase 规则。
- **Evidence**:
  - 当前工作树 §3.2 新骨架 Phase 1 全文：“固定 pin 162 ORM、声明方言集合与 no-sampling/哈希对账基线，列清迁移可观察面”。它只重述既有 pin/方言语义并“列清”可观察面；没有命名要留下的 artifact、写入路径、计数/矩阵结果或其它可核验退出证据。与旧骨架“基线确认：162 ORM pin、声明方言、迁移可观察面与 no-sampling 口径”相比，只是把“基线确认”换成了“基线”，并把它余下的实质工作拆成 P2/P3。
  - 同文件所有其它 9 个切片的新 P1 都有新增交付（例如 WI6 的 view+xml-model 证据、WI14 的 dict+i18n 证据、WI17 的“先裁定……再交付六族证据”、DB WI6 的 162 ORM 加载/闭包证据、engine WI15 的 PDF 证据）；只有 DB WI13 的 P1 没有新增交付证据。
  - §6 第三条却断言“每个切片的计划骨架……前 3 个 phase 是相互独立、各有可核验交付的实质工作分片”。对 DB WI13 而言，review 前只有 P2（gen-migration）与 P3（migrate）两个实质 phase；P1 是基线/流程 phase。故该断言为假。
  - Plan guide 新增规则要求“Each phase must own a bounded, independently checkable slice of the deliverable with its own exit evidence”，并明确“do not append a baseline/review/closure phase solely to make the phase count look larger”；audit prompt 新增维度也要求“reject placeholder phases”。按这些规则，DB WI13 的 Phase 1 应被 draft reviewer 拒绝，或必须在起草前重新切分/改写。
- **Severity rationale**: **P1（major）**。这是设计层规范与它自己的实质分解声明直接冲突，会让执行者/评审者按“前 3 个都是实质工作”的指引写出或放过一个无交付的基线 phase；以新维度评审时必然产生返工。它不是 P0，因为该片仍有 2 个实质工作 phase，162 ORM 的迁移义务与计数在 P2/P3 中完整承接；也不是 P2（仅措辞/清晰度），因为它正是用户指出的“用基线 phase 凑数”的形状，直接违背本轮修正的目的与 §6 的合规结论。
- **Why-new**: 前次审计 `2026-12-29-1527-plan-readiness-audit-oversized-wi-split.md` 只核了 phase 数（10/10 为 4，落在 2–6）与可起草性，没有检查每个 phase 的实质交付；其通过不能覆盖本问题。检索 `docs/audits/`、`docs/issues/` 及现有设计文本，未见对该 Phase 1 占位问题的记录；本问题由本轮新增的实质分解规则暴露，属于新 finding。
- **Suggested carrier / Disposition**: → `nop-db-schema-compat` WI13（unchecked roadmap WI）。在其 plan 起草前/中修正 §3.2 的骨架：把 P1 改写成有具名、可核验交付的 phase（例如把迁移可观察面/方言裁定写成带路径与判据的 Decision artifact，并明确它只是 Decision 而非第三个实质工作 phase；或更好的做法是把该裁定折入 P2/P3，前面补一个真正的新增证据层），同时把 §6 的“前 3 个 phase 都是实质工作分片”改成与所有骨架一致；不得让一个仅确认基线的 P1 继续作为“实质工作 phase”计入。

  Disposition: → `nop-db-schema-compat` WI13

## 内部矛盾检查

- **Plan guide 与 2–6 phase 约束**：不矛盾。2–6 是数量范围；新增的“2-phase plan 必须两个都是实质工作 phase”只是把数量下限解释为工作分解下限，允许 2 个实质 phase 的 plan 把独立审核/收口留在 phase 外的 receipt/流程。若走“3 个实质 + 1 个收口”的 4-phase 形式，也落在 2–6 内。
- **Plan guide 与 audit prompt**：一致。guide 给出规则与反例；prompt 把同一规则提升为必须逐项回答的 review dimension，并明确拒绝 placeholder phase 和两个反例。
- **切片设计 §1 与 §6**：§1 的“最后 phase 可合并审核/收口、前面至少两个实质工作 phase”与 §6 的“前 3 个是实质工作分片”在一般形状上一致；但 §6 的“每个切片”并不适用于 DB WI13（P1 只有 2 个实质工作 phase）。这是 F-1 的规范内部矛盾，不是 2–6 规则本身的矛盾。
- **设计中的 Decision/design phase 例外**：§1 允许缺失设计时以第一个 phase 做设计；plan guide 也允许具名 Decision/artifact 的 phase。二者与“placeholder 必须拒”相容（关键是必须产出 named artifact/exit evidence）。DB WI13 的 P1 当前没有达到这个门槛。

## 前次 phase-count-only pass 的效力

- `2026-12-29-1527-plan-readiness-audit-oversized-wi-split.md` 的结论主要回答“每片是否有单一结果面、能否起草一份 2–6 phase 的 plan”，其机械核对只记录了“10 个骨架 phase 数均为 4”。它没有（也不具备当时的新规则）检查 P1/P2 是否真的产生独立交付，因此其“pass”在 **phase 分解这一维度上不再是有效的通过证据，应视为已被本重审取代**；不能用来证明本轮修正已经足够。
- 其已记录的 3 条 P2（asset full-load 语义、engine WI15 缺失 module 二义、DB 声明方言 12 vs 13）并未因本轮 phase 文字改写而自动关闭：F-2 的二义性已因 engine WI15 P1 明确“未立项 module 不在本片扩实现”而明显收敛；F-1/F-3 仍由原 carrier 处理。本报告不重复计它们为新 finding。

## 残差风险（不构成 finding 的部分）

- **R1 · DB WI6 的 per-dialect 限定主要依赖 §3 preamble 的措辞。** §3.1 的 P1/P2 文字只说“全量加载/校验”“规范化 schema 语义证据”，没有像 P3 那样再次写 N×162 / 逐声明方言；读者若只看骨架标题，可能把 P1/P2 误读为每个 ORM 只做一次、而非每个声明方言各做。§3 preamble 的“都按每个声明方言给出可观察结果”仍能约束，且不构成本轮 phase 实质性的问题；建议后续把限定词显式写进 P1/P2 或 plan 的 Exit Criteria，以免 cold-start 执行者缩窄基数。此项不作为本次 finding，不改变 verdict。
- **R2 · 骨架只是一行指导，不等于已通过 draft review。** 本审计确认的是“新 4-phase 骨架在结构上可被写成实质 phase”；实际 plan 仍须为每个 phase 写 Targets、Skill、Exit Criteria、Proof/verify 与 Closure criteria，并由冷启动 draft reviewer 按新维度检查。本报告不预先批准任何尚未起草的 plan。
- **R3 · 本轮未复跑实现级门禁。** 审计只做了设计/文本与 inventory 计数的静态核对，没有运行 `moon check/test`、runner tests 或 orm closure gates；前次审计已指出 `check-inventory.mjs` 因 upstream pin 漂移而失败、`nop-compat` runner/suite 证据通道仍有缺口。本报告不宣称这些命令已绿，也不构成 closure audit。

## 审核结论（一句话）

在 HEAD `1326a23` 的当前脏工作树上，10/10 切片都已离开“唯一实现 phase + 审核/收口”的旧形状，9 片有 3 个、DB WI13 有 2 个实质工作 phase；但 DB WI13 的 Phase 1 仍是仅确认基线的占位 phase，且与 §6 的“前 3 个 phase 都是实质工作分片”相矛盾，因此修正尚未完全闭合，**verdict: issues**（P0×0、P1×1、P2×0；F-1 的 carrier 为 `nop-db-schema-compat` WI13）。前次仅按 phase 数给出的 pass 在本维度上已被取代。
