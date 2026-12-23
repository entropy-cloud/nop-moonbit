---
status: active
mission: porting-difficulties
work-item: M2-WI8
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-0840-wi8-value-numeric-plan 动态值与数值精度：`Object`/`BigDecimal` → `Value` enum + numeric strategy

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M2-WI8（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D3）、`docs/plans/porting-difficulties/2026-12-23-0810-wi6-error-model-plan.md` 与 `2026-12-23-0820-wi7-no-reflection-plan.md`（已交付先例）

## Current Baseline

- WI6（error model）、WI7（no-reflection）已交付（HEAD `b6860c0`）：方案文档八节结构、scratch 四后端验证、accept-then-tick 流程（`docs/lessons/02-accept-before-roadmap-tick.md`）均已确立。
- 平台盘点 D3「value and numeric model」严重度=高（P0 级）：Java `Object` 动态值 + `BigDecimal` 精度语义是 EQL/ORM/DTO 的公共地基。
- `07-porting-difficulties/nop-platform/03-value-and-numeric-model.md` 尚不存在。
- MoonBit 基线全绿（`moon check --deny-warn`、`moon test --target all`）；数值/字符串能力参考 `docs/moonbit-guide/02-language/`（types-and-patterns、strings-bytes-json-xml）。
- 语料：`/Users/abc/app/nop-entropy`（只读；证据禁取 `_tmp/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 动态值表示：`Object`/装箱 → 统一 `Value` enum（null/bool/int/decimal/string/list/map/ref 等）与逃逸口（何时允许退化为具体类型）；(b) 数值精度：`BigDecimal`（scale/精度/舍入模式）→ MoonBit 无内置 decimal 下的策略（i64/i128 定点、字符串十进制、host decimal 适配）；(c) 类型提升与比较语义：Java 数值二元提升（int/long/BigDecimal 混算）、equals/compareTo 语义（`BigDecimal` equals 含 scale 的坑）→ 明确的提升表与比较规则；(d) 序列化边界：值 ↔ JSON/字符串的往返规则（`Value.toJsonValue`）。
- P0 原型要求衔接：roadmap 分级标准要求 P0 难点必须有可运行原型——**WI26 `examples/prototypes/value_and_errors/` 即本难点的原型 WI**；本 WI §6 必须把验收标准写成 WI26 可直接执行的形式，§5 scratch 样例为最小可运行验证（[V]）。
- 同步更新：`nop-platform/README.md`、`07-porting-difficulties/index.md`（WI8 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不创建 `examples/prototypes/value_and_errors/`（那是 WI26）。
- 不实现生产级 `Value` 库（仅推荐方案 + 最小样例）。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，见 lessons/02）。
- 不处理 WI9+ 难点。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D3 行）、`docs/moonbit-guide/02-language/types-and-patterns.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/value-numeric-scratch/`（gitignore、独立包、不并入根 workspace）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 动态值/数值面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的 `BigDecimal` 或动态值转换调用点。）

- [x] Add: 取证：`BigDecimal` 使用密度与舍入模式分布（`RoundingMode` 调用点）、动态值转换入口（如 `ConvertHelper`/`NopValue`/`ObjectOrMissing` 类似物、`toString`/parse 双向转换）、EQL/ORM 中的数值字面量与比较实现、JSON 序列化中数值的输出规则（scale 保留/科学计数法）、装箱与 `Object` 容器（如 `Map<String,Object>` 参数面）。引用前 `ls`/`grep` 核验；禁取副本目录。
- [x] Add: 写 §1 问题、§2 约束与不变量（金额计算精度不可丢、Java 与 MoonBit 数值语义差异表、往返稳定性）、§3 候选方案 ≥3 个含否决理由（如：f64 一刀切（否决：精度）/ i64 分单位定点 / i128 十进制定点 / 字符串十进制 + 算术库 / host（JS BigInt 等）适配；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含数值策略表：金额/数量/比率各用什么表示与舍入）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的 BigDecimal 调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D3 一致；候选方案有否决理由；数值策略表完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `03-value-and-numeric-model.md`（§5、§6）, `_tmp/value-numeric-scratch/`, `nop-platform/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（`Value` enum + 提升表 + decimal 定点表示 + 比较/equals 语义 + JSON 往返 + 内联测试）。在 `_tmp/value-numeric-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后样例与命令、输出摘要写入 §5 并标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：写成 WI26 可直接执行的清单（如「BigDecimal 字符串→定点→字符串 round-trip 100 组抽样」「Java/MoonBit 提升表逐格对照」「equals-with-scale 差异有显式测试」），并标注 WI26 `examples/prototypes/value_and_errors/` 为原型落点。
- [x] Fix: `nop-platform/README.md` WI8 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI8 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI8 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi8-executor

## Draft Review Record

- dispatch review #review-20261223-wi8-value-numeric-1-f0b3a7c9 to wi8-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi8-value-numeric-1-f0b3a7c9
  - 无 blocking。P2 ×2 处置：BigDecimal/RoundingMode 生产密度集中在 `nop-commons/util/MathHelper.java` 与 `ConvertHelper.java`（nop-core 密度低、其余多为 demo/test）——行级调用点引用以此为中心；`NopValue`/`ObjectOrMissing` 为未核实符号，落文档前必须逐个 `ls`/`grep` 核验（沿用 WI7 符号名教训）。

## Verification

- pass moon-check 20261223-1130 exit=0 payload=37de7428b98c251c72cac6af5403bab67a30f30d88c2cf5f7d62fe732dd4bb57
- pass moon-test 20261223-1130 exit=0 payload=37de7428b98c251c72cac6af5403bab67a30f30d88c2cf5f7d62fe732dd4bb57
- pass age-docs 20261223-1130 exit=0 payload=37de7428b98c251c72cac6af5403bab67a30f30d88c2cf5f7d62fe732dd4bb57
- payload 37de7428b98c251c72cac6af5403bab67a30f30d88c2cf5f7d62fe732dd4bb57 base=b6860c0b51275b323cdafda23f41df86a6d0cc9c paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-23-0840-wi8-value-numeric-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi8-value-numeric-1-d94e02af to wi8-auditor
- accepted #audit-20261223-wi8-value-numeric-1-d94e02af payload=37de7428b98c251c72cac6af5403bab67a30f30d88c2cf5f7d62fe732dd4bb57 ownership=whole-files
  - 结论：八节结构合规，6 候选含否决理由与 [S]/[U]/[V] 分级；[V] 独立复跑成立（scratch 四后端 8/8，签名与 §5 一一对应）；证据路径与行级引用复核（MathHelper 1100/1104/1163、ConvertHelper 525+、EvalScopeImpl 27/30、JsonMatchHelper 47–49）；符号卫生（WI7 教训）达标——`NopValue`/`ObjectOrMissing` 仅作为 §7 R-6 未证实项出现；状态措辞真实；roadmap 在审计时保持未勾（accept-then-tick，lessons/02）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI8 tick（digest 归一化收敛）；nit（§3 候选 E 全角标点）为 cosmetic 不处置；garbled 既有 Σ 为登记在案历史项。

## Deferred But Adjudicated
