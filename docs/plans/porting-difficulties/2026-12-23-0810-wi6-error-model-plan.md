---
status: active
mission: porting-difficulties
work-item: M2-WI6
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-0810-wi6-error-model-plan nop 错误模型移植难点（Java exceptions/ErrorCode → MoonBit checked errors）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M2-WI6（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D1，已盘点）、`docs/moonbit-guide/02-language/errors-and-effects.md`

## Current Baseline

- M1 已收口（WI1–WI5 交付）：平台盘点 D1「error model」严重度=高，已知证据：`NopException`（`~/app/nop-entropy/nop-kernel/nop-api-core/.../exceptions/NopException.java`，extends RuntimeException implements IException/ISourceLocationSetter）、ErrorCode 体系。
- `07-porting-difficulties/nop-platform/` 已有 README 与 `00-inventory.md`；`01-error-model.md` 尚不存在（roadmap Owner 路径）。
- MoonBit 基线：`moon check --deny-warn`、`moon test --target all` 全绿（worktree 实测）；语言能力参考 `docs/moonbit-guide/02-language/errors-and-effects.md`（`raise`/`suberror`/`noraise`）。
- 语料：`/Users/abc/app/nop-entropy`（只读取证；证据禁取 `_tmp/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`：按 `../template.md` 八节结构，完成「问题 → 约束不变量 → 候选方案（含否决理由）→ 推荐方案（可行性/优雅/效率）→ MoonBit 代码 → 验证计划与验收标准 → 风险与未决点 → 证据」全链路。
- 覆盖核心子问题：(a) 受检异常 vs 运行时异常的语义分界；(b) ErrorCode 字符串/枚举体系与位置信息（source location）携带；(c) 异常携带数据（`NopException` 的 param/context）→ MoonBit error 载荷设计；(d) 与 Result-式 API 的边界（何时 raise 何时返回 Result）。
- P0 原型要求衔接：roadmap「分级标准」规定每个 P0/P1 难点必须有可运行原型或说明为何无法原型化；error model 为 P0，本 WI 交付 §5 可编译样例（[V]），完整可运行原型归 WI26 `examples/prototypes/value_and_errors/`，本文档 §6 必须显式引用该衔接作为 P0 规则的满足路径。
- MoonBit 代码节给出推荐方案的最小编译样例：在 `_tmp/` scratch 包实际 `moon check`/`moon test` 验证后标 [V]（scratch 验证后保留在 `_tmp/`，属 gitignore，不入库）。
- 同步更新：`nop-platform/README.md`（WI6 行实链 + ✅ 或 📐 状态）、`07-porting-difficulties/index.md`（WI6 行状态 + 实链，措辞不声称 roadmap tick 状态）、日志追加一条。

## Non-Goals

- 不改 roadmap 勾选（coordinator 验收后执行）。
- 不实现生产级 `nop` MoonBit 错误库（仅推荐方案 + 最小样例；生产化为后续 WI/原型）。
- 不迁移任何调用方代码（语料只读）。
- 不处理 WI7+ 的其他平台难点（reflection/value/并发等在各自文档）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`（D1 行）、`docs/moonbit-guide/02-language/errors-and-effects.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例；语言能力查既有 guide）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/error-model-scratch/`（gitignore，不入库）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 语义取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径中至少 1 条为实际 throw/catch 调用点，带文件+行号。）

- [x] Add: 取证：`NopException` 全量字段与构造（errorCode/param/sourceLocation/context）、`IException`/`ISourceLocationSetter` 接口面、ErrorCode 的定义与解析（如 `errno` 配置或常量类）、典型 throw/catch 调用面 2–3 处（含业务层用法）。引用前 `ls`/`grep` 核验；禁取副本目录。
- [x] Add: 写 §1 问题、§2 约束与不变量（语义等价要求：错误分类可判定、位置信息可追溯、错误数据可携带、性能热路径不可退化为堆分配字符串拼接）、§3 候选方案 ≥3 个含否决理由（如：全 Result 化 / 全异常化（raise failwell） / 混合：域错误 raise + 边界 Result / error as enum + suberror；对照 MoonBit 错误处理构造时，以 `docs/moonbit-guide/02-language/errors-and-effects.md` 记载的 `raise`/`raise?`/`try!`/`suberror` 为准，不得引用 guide 未记载的构造——若需其他构造，先在 scratch 包实测确认语义再写）、§4 推荐方案（可行性/优雅/效率论证）。
- [x] Proof: 每个子问题 (a)–(d) 在 §3/§4 中有明确结论；证据 ≥5 条真实路径。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D1 一致；候选方案有否决理由而非罗列。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `01-error-model.md`（§5、§6）, `_tmp/error-model-scratch/`, `nop-platform/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（error enum + suberror + 位置载荷 + Result 边界 + 测试）。在 `_tmp/error-model-scratch/` 建独立 moon 包，`moon check --deny-warn` 与 `moon test` 实跑通过后，样例与命令、输出摘要写入 §5 并标 [V]；若某后端不支持，如实标注。scratch 验证为 scoped（`_tmp` 内独立包，不并入根 workspace）；根目录 `moon check --deny-warn` / `moon test --target all` 在 scratch 工作完成后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：给出可执行验收（如「样例 `moon test` 全后端通过」「错误分类判定可单测」「位置信息在 error 显示中保留」），并注明与未来 `examples/prototypes/value_and_errors/`（WI26）的衔接。
- [x] Fix: `nop-platform/README.md` WI6 行实链 + 状态（📐 方案，若含 [V] 代码可标「📐 方案（样例已验证）」）；`07-porting-difficulties/index.md` WI6 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 `_tmp` scratch 的 `moon check`/`moon test` 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI6 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据支撑；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi6-executor

## Draft Review Record

- dispatch review #review-20261223-wi6-error-model-1-9e4c2f71 to wi6-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi6-error-model-1-9e4c2f71
  - blocking ×1 已修复：frontmatter `work-item` M1-WI6 → M2-WI6。
  - P2 ×3 已采纳：错误构造以 guide 记载的 `raise`/`raise?`/`try!`/`suberror` 为准（禁用未记载构造）；显式引用 roadmap P0「必须有可运行原型」规则并锚定 WI26 衔接；scratch scoped 验证 + 根绿复跑要求。
  - Nit ×1 已采纳：Phase 1 证据 ≥5 条中至少 1 条为带文件+行号的 throw/catch 调用点。

## Verification

- pass moon-check 20261223-0814 exit=0 payload=0343b6193aef093e8b4678bd74c1bc20421432a1bebbcb08373d36a08d172a43
- pass moon-test 20261223-0814 exit=0 payload=0343b6193aef093e8b4678bd74c1bc20421432a1bebbcb08373d36a08d172a43
- pass age-docs 20261223-0814 exit=0 payload=0343b6193aef093e8b4678bd74c1bc20421432a1bebbcb08373d36a08d172a43
- payload 0343b6193aef093e8b4678bd74c1bc20421432a1bebbcb08373d36a08d172a43 base=d0e608914cfc4db153100049ce04821f66a05444 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-23-0810-wi6-error-model-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi6-error-model-1-b2d84fa6 to wi6-auditor
- accepted #audit-20261223-wi6-error-model-1-b2d84fa6 payload=0343b6193aef093e8b4678bd74c1bc20421432a1bebbcb08373d36a08d172a43 ownership=whole-files
  - 结论：八节结构合规；[V] 独立复跑成立（scratch 独立包 `moon check --deny-warn` + `moon test --target all` 四后端 5/5）；10 条证据路径与 6 处 throw/catch 行级引用复核（OrmErrors.java:410、OrmEntityDao.java:214、EqlASTBuildVisitor.java:629、NopDatavDashboardBizModel.java:610、TransactionTemplateImpl.java:210、MarkdownTestFile.java:110–119）；状态措辞真实；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：nit ×2（§5 骨架省略已声明、可接受；index 措辞在允许的「验收中」范围内）不处置；record-note 评估落 `docs/logs/2026/12-23-porting-difficulties.md` 闭环条目。

## Deferred But Adjudicated
