---
status: active
mission: porting-difficulties
work-item: M1-WI2
verify: [moon-check, age-docs]
---

# 2026-12-23-0730-wi2-nop-platform-inventory-plan nop-platform 移植难点盘点（证据 + 严重度）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M1-WI2（用户 2026-12-23 目标）
> Related: `docs/plans/porting-difficulties/2026-12-23-0700-wi1-index-and-template-plan.md`（已交付）、`docs/moonbit-guide/07-porting-difficulties/index.md`

## Current Baseline

- WI1 已交付（commit `cd2c940`）：`07-porting-difficulties/` 骨架、template.md、四项目 README 占位、主索引 §1/§2/§3 登记完成。
- `07-porting-difficulties/nop-platform/README.md` 为占位：WI2 行 `00-inventory.md` 标注 ⏳，WI6–WI12 文档名已与 roadmap Owner 列对齐。
- roadmap WI2 无未满足依赖，是当前唯一可执行项（WI3–WI5 依赖 WI2）。
- nop 平台源码语料：`~/app/nop-entropy`（XLang 在 `nop-kernel/nop-xlang`、ORM/EQL 在 `nop-persistence/nop-orm-*`、API/异常在 `nop-kernel/nop-api-core`、DAO/事务在 `nop-persistence/nop-dao`）；另有 `~/app/nop-entropy-r8base`、`~/app/nop-entropy-wt` 等副本可交叉取证。
- 已有对标文档可引用：仅 worktree 内实际存在的 guide 文档（如 `docs/moonbit-guide/04-porting/java-to-moonbit.md`）与外部源码绝对路径。本 worktree 及 git 历史均无 `docs/moonbit-guide/05-nop-platform/`、`06-applications/` 目录——盘点文档不得引用不存在的文件。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`：nop 平台移植难点盘点，每个难点含「难点描述 · 源码证据（绝对路径 + 关键类/文件）· 严重度（高/中/低 + 理由）· 对应 WI（WI6–WI12 或“待立项”）· 候选方向一句话」。
- 盘点覆盖至少 roadmap 已知的 7 个平台难点（error model / no-reflection / value+numeric / concurrency+tx / persistence / language frontend / serialization+resources），并允许补充 roadmap 未列出的新难点（标“待立项”，不改 roadmap）。
- 同步更新：`nop-platform/README.md`（WI2 行落盘 + 状态 🚧）、`07-porting-difficulties/index.md`（WI2 状态与文档链接）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不撰写 WI6–WI12 的具体难点文档（那是 M2 的内容）。
- 不写任何 MoonBit 代码或原型（M6）。
- 不修改 roadmap 的勾选与结构（WI2 勾选由 coordinator 在验收后执行）。
- 不盘点 nop-chaos-flux / ERP / IoT（WI3–WI5）。

## Task Route

- Type: `verification or audit work`（研究 + 证据盘点）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md`
- Skill Selection Basis: Skill: none（纯调研文档；证据收集直接读源码）。

## Infrastructure And Config Prereqs

- 源码语料在本地 `~/app/nop-entropy`（只读取证，不修改外部仓库）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 源码取证与盘点撰写

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md`
Skill: none

- [x] Add: 对 `~/app/nop-entropy` 做证据收集：error model（ErrorCode/exceptions，如 `nop-kernel/nop-api-core` 的 `NopException`）、IoC/bean/注解/reflection 使用点、`Object`/`BigDecimal` 动态值与数值精度、线程池/锁/事务边界（`nop-persistence/nop-dao` 的 `ITransactionManager` 等）、JDBC/DAO 层、Expr/XLang 前端（ANTLR grammar 位置，`nop-kernel/nop-xlang/model/antlr/*.g4` 等）、序列化与 VFS（JSON/XML/YAML/Excel、`IVirtualFileSystem`）。每项记录真实文件路径与关键类名，引用前必须 `ls`/`grep` 确认存在；证据路径不得取自 `_tmp/` 副本。
- [x] Add: 按模板 `../template.md` 的「问题/约束/候选/推荐/风险/证据」骨架写 `00-inventory.md`（盘点文档允许省略“MoonBit 代码”节并注明理由：盘点非方案）；每个难点给严重度（高=阻塞语义等价 / 中=需要适配层 / 低=机械替换）与一行候选方向。
- [x] Proof: 盘点表中至少 7 个 roadmap 已知难点全部有非空证据路径；抽查 5 条证据路径真实存在（列出处）。

Exit Criteria:

- [x] `00-inventory.md` 落盘：结构完整、证据路径真实、严重度有理由、WI 映射明确；“待立项”新难点（如有）单独列出。
- [x] No owner-doc update required（README/索引状态同步属于 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2 落日志）。

## Phase 2 — 状态同步与登记

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md`, `docs/moonbit-guide/07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Fix: `nop-platform/README.md`：WI2 行改为实链 `00-inventory.md` + 状态 🚧 调研；如盘点产生“待立项”新难点，在 README 表下追加“待立项候选”小节（不改 roadmap）。
- [x] Fix: `07-porting-difficulties/index.md`：WI2 行状态 ⏳→🚧、补实链；状态说明行保持与 roadmap 勾选一致（WI2 此刻未勾选，措辞不得声称已勾选）。
- [x] Proof: 两处状态一致且无悬空链接；`check-doc-references` / `check-doc-timeliness` / `check-docs-garbled` exit 0；`moon check --deny-warn` exit 0。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI2 盘点完成记录（难点数量、严重度分布、1–2 个关键发现，不复制盘点内容）。

Exit Criteria:

- [x] 三处文档状态同步且一致；日志落盘。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi2-executor

## Draft Review Record

- dispatch review #review-20261223-wi2-nop-platform-inventory-1-5d02eb81 to wi2-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi2-nop-platform-inventory-1-5d02eb81
  - 无 blocking。P2 ×2 已修复：语料模块路径修正为实际树（`nop-kernel/nop-xlang` 等）；「05/06 未提交」改为可核验表述（worktree 与 git 历史均无该目录）。Nit ×2 已采纳：证据禁取 `_tmp/` 副本；补 per-phase `Skill: none`。

## Closure Findings

- [x] Fix: B1（audit round 1）— N1 证据路径勘误：`ResourceComponentManager.java` 实际位于 `resource/component/`（非 `resource/cache/`），同目录补 `IResourceComponentManager`；已 `ls` 复核。
- [x] Fix: B2（audit round 1）— 07 index WI2 行删去「roadmap 未勾选」子句（与 payload 内 roadmap tick 矛盾），改为「验收中」。

## Verification

- pass moon-check 20261223-0701 exit=0 payload=aff14c076c9c6cdfc4cc1b14bee9d1d120d19f68bd9b8dc78c68d4bab0084c99
- pass age-docs 20261223-0701 exit=0 payload=aff14c076c9c6cdfc4cc1b14bee9d1d120d19f68bd9b8dc78c68d4bab0084c99
- payload aff14c076c9c6cdfc4cc1b14bee9d1d120d19f68bd9b8dc78c68d4bab0084c99 base=cd2c9400e06ed90a8d2f90a785e89e136f5a8467 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md","docs/moonbit-guide/07-porting-difficulties/nop-platform/README.md","docs/plans/porting-difficulties/2026-12-23-0730-wi2-nop-platform-inventory-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi2-nop-platform-inventory-1-e83c15b9 to wi2-auditor
  - round 1 rejected：B1（N1 证据路径 `cache/` 应为 `component/`）+ B2（index 状态「roadmap 未勾选」与 payload 内 tick 矛盾）；已修复并记入 `## Closure Findings`。
- dispatch audit #audit-20261223-wi2-nop-platform-inventory-2-f1a2c6d4 to wi2-auditor
- accepted #audit-20261223-wi2-nop-platform-inventory-2-f1a2c6d4 payload=aff14c076c9c6cdfc4cc1b14bee9d1d120d19f68bd9b8dc78c68d4bab0084c99 ownership=whole-files
  - 结论：10 难点（7 已知 + 3 待立项）证据路径 20+ 处独立复核（无 `_tmp/` 副本）；WI6–WI12 映射与 roadmap 一致；状态措辞与 tick 一致；门禁 exit 0；payload 复算精确匹配；ownership 全文件。

## Deferred But Adjudicated
