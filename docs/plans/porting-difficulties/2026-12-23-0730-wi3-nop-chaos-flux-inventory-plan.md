---
status: active
mission: porting-difficulties
work-item: M1-WI3
verify: [moon-check, age-docs]
---

# 2026-12-23-0730-wi3-nop-chaos-flux-inventory-plan nop-chaos-flux 移植难点盘点（证据 + 严重度）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M1-WI3（用户 2026-12-23 目标）
> Related: `docs/plans/porting-difficulties/2026-12-23-0730-wi2-nop-platform-inventory-plan.md`（已交付）、`docs/moonbit-guide/07-porting-difficulties/index.md`

## Current Baseline

- WI1（commit `cd2c940`）与 WI2（commit `b2525ed`）已交付：骨架 + nop-platform 盘点（10 难点）。WI3 依赖 WI2，依赖已满足。
- `07-porting-difficulties/nop-chaos-flux/README.md` 为占位：WI3 行 `00-inventory.md` 标注 ⏳，WI13–WI17 文档名与 roadmap Owner 列对齐。
- WI3 无其他未满足依赖，是当前唯一可执行项（WI4 依赖 WI2 已满足，可与 WI3 并行，但本 roadmap 内计划串行，按序执行）。
- flux 源码语料：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（pnpm workspace：`packages/flux-core → flux-formula → flux-compiler → flux-action-core → flux-runtime → flux-react → flux-renderers-*`）；仓库规范见其 `AGENTS.md`。只读取证，不修改该仓库。
- 本 worktree 及 git 历史均无 `docs/moonbit-guide/05-nop-platform/`、`06-applications/` 目录——盘点文档不得引用不存在的文件；仅可引用 worktree 内实际存在的 guide 文档（如 `04-porting/ts-react-to-moonbit.md`）与外部源码绝对路径。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`：flux 移植难点盘点，每个难点含「难点描述 · 源码证据（绝对路径 + 关键文件/模块）· 严重度（高/中/低 + 理由）· 对应 WI（WI13–WI17 或“待立项”）· 候选方向一句话」。
- 盘点至少覆盖 roadmap 已知的 5 个 flux 难点（kernel/UI split+wasm interop / zustand state model / TS 类型系统映射 / 表达式编译器移植与差分测试 / 测试迁移），并允许补充新难点（标“待立项”，不改 roadmap）。
- 同步更新：`nop-chaos-flux/README.md`（WI3 行实链 + 🚧）、`07-porting-difficulties/index.md`（WI3 状态 🚧 + 实链）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不撰写 WI13–WI17 的具体难点文档（M3 内容）。
- 不写任何 MoonBit 代码或原型（M6）。
- 不修改 roadmap 的勾选与结构（WI3 勾选由 coordinator 在验收后执行）。
- 不盘点 ERP / IoT（WI4–WI5）。

## Task Route

- Type: `verification or audit work`（研究 + 证据盘点）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md`
- Skill Selection Basis: Skill: none（纯调研文档；证据收集直接读源码）。

## Infrastructure And Config Prereqs

- flux 源码语料在本地 `/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读；证据路径不得取自任何 `_tmp/`、`tests/e2e/artifacts/`、`dist/` 或 `node_modules/` 副本）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 源码取证与盘点撰写

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`
Skill: none

- [x] Add: 对 flux 仓库做证据收集：kernel/UI 分层与渲染边界（`flux-core` vs `flux-react`/renderers，wasm 互操作面）、状态模型（`packages/flux-runtime`、`flux-react` 中 zustand store 与订阅模式）、TS 类型系统特征（union/optional/structural/generics 的重度使用点，如 schema 类型与 renderer props）、表达式/公式编译器（`flux-formula`/`flux-compiler` 的 lexer/parser/compile 管线与测试向量）、测试体系（Vitest 布局、golden/快照、e2e flux-test）。每项记录真实文件路径与关键模块/导出名，引用前必须 `ls`/`grep` 确认存在；证据路径不得取自 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/`。
- [x] Add: 按模板 `../template.md` 的骨架写 `00-inventory.md`（盘点文档允许省略“MoonBit 代码”节并注明理由：盘点非方案）；每个难点给严重度（高/中/低 + 理由）与一行候选方向；与 WI2 盘点交叉引用可复用（如 error model 两边共有）但证据必须独立取自 flux 仓库。
- [x] Decision: 盘点文档须注明严重度分级与 roadmap「分级标准」P0/P1/P2 的映射（高≈P0、中≈P1、低≈P2），沿用 WI2 兄弟文档的高/中/低口径，为 WI34 交叉审计预留一致性。
- [x] Proof: 盘点表中 5 个 roadmap 已知难点全部有非空证据路径；抽查 5 条证据路径真实存在（列出处）。

Exit Criteria:

- [x] `00-inventory.md` 落盘：结构完整、证据路径真实、严重度有理由、WI 映射明确；“待立项”新难点（如有）单独列出。
- [x] No owner-doc update required（README/索引状态同步属于 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2 落日志）。

## Phase 2 — 状态同步与登记

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md`, `docs/moonbit-guide/07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Fix: `nop-chaos-flux/README.md`：WI3 行改为实链 `00-inventory.md` + 状态 🚧 调研（措辞用「验收中」，与 07 index 行一致）；如盘点产生“待立项”新难点，在 README 表下追加“待立项候选”小节（不改 roadmap）。
- [x] Fix: `07-porting-difficulties/index.md`：WI3 行状态 ⏳→🚧、补实链；状态措辞不得声称 roadmap 已勾选或未勾选（避免与 payload 内 tick 状态矛盾），用「验收中」表述。
- [x] Proof: 状态一致且无悬空链接；`check-doc-references` / `check-doc-timeliness` / `check-docs-garbled` exit 0；`moon check --deny-warn` exit 0。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI3 盘点完成记录（难点数量、严重度分布、1–2 个关键发现，不复制盘点内容）。

Exit Criteria:

- [x] 三处文档状态同步且一致；日志落盘。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi3-executor

## Draft Review Record

- dispatch review #review-20261223-wi3-nop-chaos-flux-inventory-1-7c4d90ae to wi3-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi3-nop-chaos-flux-inventory-1-7c4d90ae
  - 无 blocking。Nit ×3 已采纳：补 per-phase `Skill: none`；严重度分级注明与 roadmap P0/P1/P2 的映射；README 状态措辞统一为「验收中」。

## Closure Findings

- [x] Fix: P2（audit round 1，coordinator 侧处置）— 07 index §3 状态说明行陈旧（声称「仅 WI1 已勾选」，与 WI2/WI3 已勾选矛盾且断言 tick 状态）；改为「勾选状态以 roadmap 为准」的中性表述。审计建议由 coordinator 在 tick 时处理，已照办；payload 更新为 5841f52f…（同一 6 路径）。

## Verification

- pass moon-check 20261223-0730 exit=0 payload=2d88fe9645902eb99b4a6b0faf8dae5c810108ac13c54725d629ea66b0eeb6ce
- pass age-docs 20261223-0730 exit=0 payload=2d88fe9645902eb99b4a6b0faf8dae5c810108ac13c54725d629ea66b0eeb6ce
- payload 2d88fe9645902eb99b4a6b0faf8dae5c810108ac13c54725d629ea66b0eeb6ce base=b2525ed997aac28923636c2df790a4bb72b96c1a paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md","docs/plans/porting-difficulties/2026-12-23-0730-wi3-nop-chaos-flux-inventory-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi3-nop-chaos-flux-inventory-1-a96d3e07 to wi3-auditor
  - round 1 accepted（payload e44f3281…，无 blocking）；审计建议 P2：index §3 状态说明行陈旧，由 coordinator tick 时修复（见 `## Closure Findings`，修复后 payload 5841f52f… 复算收敛，age-docs 三门禁复跑 exit 0）。
- accepted #audit-20261223-wi3-nop-chaos-flux-inventory-1-a96d3e07 payload=2d88fe9645902eb99b4a6b0faf8dae5c810108ac13c54725d629ea66b0eeb6ce ownership=whole-files
  - 结论：D1–D5 + N1/N2 证据 25 处独立复核（排除 `_tmp/`/artifacts/dist/node_modules）；关键源码断言 grep 验证（zustand/vanilla、tokenizeFormula、ValidationTrigger、globalThis 注册表、flux-core 零 react 依赖）；WI13–WI17 映射与 roadmap Owner 列一致；状态措辞中性；门禁 exit 0；ownership 全文件。

## Deferred But Adjudicated
