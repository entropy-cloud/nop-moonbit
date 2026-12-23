---
status: active
mission: porting-difficulties
work-item: M7-WI33
verify: [moon-check, age-docs]
---

# 2026-12-24-0330-wi33-crossref-consistency-plan 交叉引用与索引一致性检查

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M7-WI33（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/index.md`（唯一入口）、四份项目 README、`examples/prototypes/` 七包、`docs/logs/2026/12-23-porting-difficulties.md`

## Current Baseline

- M1–M6 已收口（WI1–WI32 全部交付，HEAD `83c51ee`）：盘点 5 份 + 方案 17 份 + 原型 7 包；index.md §3 WI 映射表 35 行、§4 原型索引 7 行；四份项目 README 各含 WI 表。
- 已知历史漂移（交付过程中积累，需本轮统一核对）：盘点计数口径差异（D3「5 个顶层 FSM」实为 4+generated；D4/D5 计数 982/16 vs 982/18）；owner 方案中 sal_approval 归属勘误（WI20）；行号引用随语料行漂移的邻近偏差（多处 nit 级）。
- 已核实的当前不一致（评审实证，属本 WI 修复范围）：index.md §3 前导快照措辞陈旧（「截至 2026-12-23：M1 骨架与盘点进行中」而 roadmap 已勾 32 项）；四份 README WI 表状态措辞（📐 方案（样例已验证）/🚧 调研（…验收中））与 index §3（🚧 验收中（方案已落盘…））存在措辞分歧——统一为 index 口径或登记为有意分工（README=交付态、index=验收态），以核对结论为准。
- MoonBit 基线全绿。

## Goals

- 对 07-porting-difficulties 文档集做全量交叉引用与索引一致性检查并修复发现项：① index.md §3 35 行 WI 映射表逐行核对（Owner 路径存在性、状态列与 roadmap 勾选一致性——roadmap 已勾 32 行 vs index 状态列的措辞一致性）；② §4 原型索引 7 行与 `examples/prototypes/` 实际包一一对应（路径/内容/WI 映射）；③ 四份 README 的 WI 表与 roadmap/index 一致；④ index/README/方案文档间链接无悬空（check-doc-references 已覆盖，人工复核相对路径语义）；⑤ 计数口径漂移清单化（在 §8 或口径说明登记，不回写历史盘点正文——盘点为已验收交付物）。
- 发现项分类：实链缺失/路径错 → 修复（Fix）；计数口径漂移 → 口径说明登记（不回写已验收正文）；状态措辞不一致 → 统一。
- MoonBit 基线保持全绿（本 WI 纯文档+可能的索引修复）。
- 同步更新：`docs/logs/2026/12-23-porting-difficulties.md` 追加一致性检查结果记录（检查范围/发现数/修复数/登记数）。

## Non-Goals

- 不回写已验收的盘点/方案文档正文（历史交付物；漂移以口径说明登记）。
- 不处理 WI34（独立深度审计）/WI35（修复审计发现）。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `verification or audit work`（一致性检查 + 修复）
- Owner Docs: `docs/moonbit-guide/07-porting-difficulties/index.md`、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（核对 + 修复）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 全量核对与修复

Targets: `docs/moonbit-guide/07-porting-difficulties/index.md`, `nop-platform/README.md`, `nop-chaos-flux/README.md`, `nop-app-erp/README.md`, `nop-app-iot/README.md`
Skill: none

- [x] Add: 逐项核对并修复：① index §3 35 行（Owner 路径存在 + 状态措辞与 roadmap 32 个 [x] 一致——已交付 WI 行为「验收中/✅」措辞与实际一致性，未交付行 ⏳）+ **§3 前导快照措辞**（行 44「M1 骨架与盘点进行中」陈旧，须同步为当前状态）；② §4 原型索引 7 行 vs `examples/prototypes/` 实际目录（7 包一一对应）；③ 四 README WI 表与 roadmap/index 状态一致（README=交付态 📐、index=验收态 🚧 的分工若保留则显式登记为有意分工）；④ 相对链接语义复核；⑤ 计数口径漂移清单化登记（不回写正文；各漂移项注明来源文件+节）。发现项逐条记录（修复/登记分类）。
- [x] Proof: 核对清单（35+7+4 表 × 检查维度）完成记录；修复清单与登记清单分列。

Exit Criteria:

- [x] 核对完成：发现项全部分类处置（修复或口径登记），无静默遗留。
- [x] No owner-doc update required（index/README 即 owner，修复即更新）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 验证与状态同步

Targets: `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Proof: 全部 verify 命令 exit 0（moon check + age-docs 三工具）。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI33 一致性检查结果（检查范围、发现数、修复数、登记数）。

Exit Criteria:

- [x] 全部 verify 命令 exit 0。
- [x] 日志落盘。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi33-executor

## Draft Review Record

- dispatch review #review-20261223-wi33-crossref-consistency-1-bd84a6c2 to wi33-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi33-crossref-consistency-1-bd84a6c2
  - 无 blocking。P2 ×2 已采纳：§3 前导快照措辞陈旧显式纳入 ① 范围；四 README/index 状态措辞分歧加入已知漂移清单（核对后统一或登记有意分工）。Nit ×2 采纳：漂移项注明来源文件+节；Closure Findings 缺席为家族一致可接受。评审实证：roadmap [x]=32、index §3 35 行、§4 7 行、prototypes 7 包、HEAD `83c51ee` 均与 plan 基线一致。

## Verification

- pass moon-check 20261224-0436 exit=0 payload=22f47d650328516db1a13b5a917cabeb0f1f4aff14b56a41aca4e0c8547530a0
- pass age-docs 20261224-0436 exit=0 payload=22f47d650328516db1a13b5a917cabeb0f1f4aff14b56a41aca4e0c8547530a0
- payload 22f47d650328516db1a13b5a917cabeb0f1f4aff14b56a41aca4e0c8547530a0 base=83c51ee6abd4b93156042d14fa4eea32a3fa8660 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md","docs/moonbit-guide/07-porting-difficulties/nop-app-iot/README.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-24-0330-wi33-crossref-consistency-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi33-crossref-consistency-1-df08e1c3 to wi33-auditor
- accepted #audit-20261223-wi33-crossref-consistency-1-df08e1c3 payload=22f47d650328516db1a13b5a917cabeb0f1f4aff14b56a41aca4e0c8547530a0 ownership=whole-files
  - 结论：核对清单 35+7+4 表全维度完成；修复 3 项（§3 前导快照陈旧更新、WI1 行措辞统一、四 README 状态口径注记=有意分工登记）；登记 5 项（R1 FSM 计数、R2 测试文件计数 18 为准、R3 sal_approval 勘误归档、R4 行号快照漂移、R5 口径分工）各引来源文件+节，未回写已验收正文；§4 原型索引 7 行与实际 7 包一一对应；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI33 tick（digest 归一化收敛）；nit（审计指示中「8 paths」计数笔误，实际 7 路径在盘）不处置。

## Deferred But Adjudicated
