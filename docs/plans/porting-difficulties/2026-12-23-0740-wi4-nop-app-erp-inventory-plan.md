---
status: active
mission: porting-difficulties
work-item: M1-WI4
verify: [moon-check, age-docs]
---

# 2026-12-23-0740-wi4-nop-app-erp-inventory-plan nop-app-erp 移植难点盘点（证据 + 严重度）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M1-WI4（用户 2026-12-23 目标）
> Related: `docs/plans/porting-difficulties/2026-12-23-0730-wi2-nop-platform-inventory-plan.md`（已交付）、`docs/moonbit-guide/07-porting-difficulties/index.md`

## Current Baseline

- WI1（`cd2c940`）、WI2（`b2525ed`）、WI3（`b8f7095`）已交付：骨架 + nop-platform 盘点（10 难点）+ nop-chaos-flux 盘点（7 难点）。WI4 依赖 WI2，依赖已满足。
- `07-porting-difficulties/nop-app-erp/README.md` 为占位：WI4 行 `00-inventory.md` 标注 ⏳，WI18–WI21 文档名与 roadmap Owner 列对齐。
- WI4 与 WI5 依赖均已满足；本 roadmap 内计划串行，按序先执行 WI4。
- ERP 源码语料：`/Users/abc/app/nop-app-erp`（业务应用层：域模型 / Delta 定制 / 凭证 / 成本 / 库存 / 审批流 / 权限）；若该目录结构与预期不符，先 `ls` 勘察再取证，并允许交叉参考 `/Users/abc/app/nop-erp`。只读取证，不修改外部仓库。
- 本 worktree 及 git 历史均无 `docs/moonbit-guide/05-nop-platform/`、`06-applications/` 目录——盘点文档不得引用不存在的文件；仅可引用 worktree 内实际存在的 guide 文档（如 `04-porting/java-to-moonbit.md`）与外部源码绝对路径。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`：ERP 移植难点盘点，每个难点含「难点描述 · 源码证据（绝对路径 + 关键文件/类）· 严重度（高/中/低 + 理由，注明 高≈P0 / 中≈P1 / 低≈P2 映射）· 对应 WI（WI18–WI21 或“待立项”）· 候选方向一句话」。
- 盘点至少覆盖 roadmap 已知的 4 个 ERP 难点（域模型+Delta 定制+codegen / 凭证·成本·库存核心算法 / 状态机·审批·权限 / 数据规模与性能），并允许补充新难点（标“待立项”，不改 roadmap）。
- 同步更新：`nop-app-erp/README.md`（WI4 行实链 + 🚧「验收中」措辞）、`07-porting-difficulties/index.md`（WI4 状态 🚧 + 实链，不声称 roadmap tick 状态）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不撰写 WI18–WI21 的具体难点文档（M4 内容）。
- 不写任何 MoonBit 代码或原型（M6）。
- 不修改 roadmap 的勾选与结构（WI4 勾选由 coordinator 在验收后执行）。
- 不盘点 IoT（WI5）。

## Task Route

- Type: `verification or audit work`（研究 + 证据盘点）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md`
- Skill Selection Basis: Skill: none（纯调研文档；证据收集直接读源码）。

## Infrastructure And Config Prereqs

- ERP 源码语料在本地 `/Users/abc/app/nop-app-erp`（只读；证据路径不得取自任何 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/` 副本。模型 XML 的源侧原件在 `<module>/<artifact>-service/src/main/resources/_vfs/erp/*/model/` 与 `<artifact>-meta/src/main/resources/_vfs/`；`_delta` 在 `src/main/resources/_vfs/_delta`；顶层 `state-machines/` 有 `fin-voucher.fsm.xml` 等状态机定义，可直接作状态机难点的证据锚点；`target/classes/_vfs/` 下的是构建副本，不可作证据）。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 源码取证与盘点撰写

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`
Skill: none

- [x] Add: 对 ERP 语料做证据收集：域模型与 Delta 定制（xbiz/xmeta 模型文件、`_delta` 目录、codegen 入口）、凭证/成本/库存算法（voucher/cost/inventory 相关 service 或算类，如借贷平衡、成本计算、库存移动）、状态机/审批/权限（顶层 `state-machines/*.fsm.xml`、审批流配置、xbiz 内权限配置）、数据规模与性能（分页/批量/索引/缓存使用点）。每项记录真实文件路径与关键类名，引用前必须 `ls`/`grep` 确认存在；证据路径不得取自 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/`。
- [x] Add: 按模板 `../template.md` 的骨架写 `00-inventory.md`（盘点文档允许省略“MoonBit 代码”节并注明理由：盘点非方案）；每个难点给严重度与一行候选方向；可交叉引用 WI2 平台盘点（如 error model / ORM 边界），但 ERP 证据必须独立取自 ERP 语料。
- [x] Proof: 盘点表中 4 个 roadmap 已知难点全部有非空证据路径；抽查 5 条证据路径真实存在（列出处）。

Exit Criteria:

- [x] `00-inventory.md` 落盘：结构完整、证据路径真实、严重度有理由、WI 映射明确；“待立项”新难点（如有）单独列出。
- [x] No owner-doc update required（README/索引状态同步属于 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2 落日志）。

## Phase 2 — 状态同步与登记

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md`, `docs/moonbit-guide/07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Fix: `nop-app-erp/README.md`：WI4 行改为实链 `00-inventory.md` + 状态 🚧 调研（措辞用「验收中」，与 07 index 行一致）；如盘点产生“待立项”新难点，在 README 表下追加“待立项候选”小节（不改 roadmap）。
- [x] Fix: `07-porting-difficulties/index.md`：WI4 行状态 ⏳→🚧、补实链；状态措辞不声称 roadmap tick 状态，用「验收中」表述。
- [x] Proof: 状态一致且无悬空链接；`check-doc-references` / `check-doc-timeliness` / `check-docs-garbled` exit 0；`moon check --deny-warn` exit 0。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI4 盘点完成记录（难点数量、严重度分布、1–2 个关键发现，不复制盘点内容）。

Exit Criteria:

- [x] 三处文档状态同步且一致；日志落盘。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi4-executor

## Draft Review Record

- dispatch review #review-20261223-wi4-nop-app-erp-inventory-1-2b8e74c1 to wi4-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi4-nop-app-erp-inventory-1-2b8e74c1
  - 无 blocking。P2 ×2 已采纳：排除清单补 `_dump/`、`tmp/`、`test-results/`；补 `_vfs` 源侧路径提示与顶层 `state-machines/` 证据锚点（构建副本不可作证据）。

## Verification

- pass moon-check 20261223-0753 exit=0 payload=50fb1a03041f30387d6f1a323dee734ff7853006b36f196c3073b92765915994
- pass age-docs 20261223-0753 exit=0 payload=50fb1a03041f30387d6f1a323dee734ff7853006b36f196c3073b92765915994
- payload 50fb1a03041f30387d6f1a323dee734ff7853006b36f196c3073b92765915994 base=b8f7095eaf87cd36abb40622d0651cbab63ed777 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md","docs/plans/porting-difficulties/2026-12-23-0740-wi4-nop-app-erp-inventory-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi4-nop-app-erp-inventory-1-c3f58a92 to wi4-auditor
- accepted #audit-20261223-wi4-nop-app-erp-inventory-1-c3f58a92 payload=50fb1a03041f30387d6f1a323dee734ff7853006b36f196c3073b92765915994 ownership=whole-files
  - 结论：24 条证据路径全量核验（排除副本目录）；关键源码断言逐条 grep 复核（借贷平衡断言、fsm 条件、乐观锁、gen-extends 链、xmeta approveStatus、736 组模型计数）；WI18–WI21 映射与 roadmap Owner 列一致；状态措辞中性；门禁 exit 0；ownership 全文件。
  - coordinator 侧处置：nit（7 策略 + 选择器勘误）已修；nit（日志时序措辞）为历史陈述不改；record-note 评估已落 `docs/logs/2026/12-23-porting-difficulties.md` 闭环条目。

## Deferred But Adjudicated
