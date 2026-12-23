---
status: active
mission: porting-difficulties
work-item: M6-WI30
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2420-wi30-state-machine-prototype-plan 原型：业务状态机 + 凭证平衡（examples/prototypes/state_machine/）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M6-WI30（用户 2026-12-23 目标；deps WI20 已满足）
> Related: 已交付方案 `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md`（§6 A-1…A-10 为本 WI 验收标准）、`nop-app-erp/02-voucher-cost-inventory.md`（WI19 平衡谓词）、已交付原型 `delta_merge/`（先例）

## Current Baseline

- WI29 已交付（HEAD `873bab3`）：四个原型包落盘；WI20 方案含数据驱动 StateTable + 谓词注册表（fin.balance_ok/sod.approver_not_creator）+ 权限检查点设计；WI19 scratch `_tmp/voucher-cost-scratch/` 已含 `validate_balance`/`can_post`（平衡断言语义）四后端实测。
- `examples/prototypes/state_machine/` 尚不存在。
- MoonBit 基线全绿；语料锚点（已交付方案 §8 可引）：`state-machines/fin-voucher.fsm.xml:11`（when 平衡条件）、`sal-approval.fsm.xml:17`（SoD）、`ErpFinExpenseClaim.xbiz` auth 节点。
- 语料证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`。

## Goals

- 交付 `examples/prototypes/state_machine/` 原型库包：fin-voucher 状态机端到端——(1) 数据驱动 StateTable（DRAFT/POSTED 状态 + post 单向转移边；**语料无反审边**：POSTED `final="true"` 零出边，冲销=新反向凭证不改原单——fsm 文件头注释实证）；(2) 纯转移函数 `transition(state, event, ctx, entity, perms)`（固定序：未知状态→无边含终态→权限检查点→when 合取 fail-closed，承袭 WI20 语义）；(3) 谓词注册表（`fin.balance_ok` 接 WI19 平衡校验纯函数的 Dec 定点布尔投影、`sod.approver_not_creator`）；(4) 权限检查点（ErpFinVoucher:post 权限投影）。复用 delta_merge/value_and_errors 的可复用面（或最小复制，如实登记选择）。
- 包内测试满足 WI20 §6 A-1…A-10 中标注 WI30 落地的可执行子集（Phase 2 逐条列出，以 owner 方案 §6 为准，含 A-4 顺序断言、A-6 Dec 投影复验、A-7 生成 fsm 覆盖抽样登记）。
- 新包零 unsupported、四后端全通过；根级 unsupported 与既有基线一致（纯同步逻辑）。
- 同步更新：`07-porting-difficulties/index.md`（原型索引节登记 + WI30 行「验收中」措辞）、`docs/logs/2026/12-23-porting-difficulties.md` 追加一条。

## Non-Goals

- 不覆盖语料全部 4 个 fsm（fin-voucher 端到端 + sal-approval SoD 谓词；其余登记差异清单）。
- 不实现真实权限框架/审批工作流全栈。
- 不处理 WI31+ 难点。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `implementation-only change`（原型代码）
- Owner Docs: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md`（§6 A-1…A-10）、`docs/roadmaps/porting-difficulties-roadmap.md`
- Skill Selection Basis: Skill: none（原型实现）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`。
- 包布局随 `examples/prototypes/` 先例。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 原型包实现（StateTable/转移/谓词注册表/权限检查点）

Targets: `examples/prototypes/state_machine/`
Skill: none

- [x] Add: 创建包 `examples/prototypes/state_machine/`（moon.pkg + StateTable + transition + 谓词注册表 + 权限检查点 + 内联测试）：`StateTable{states, transitions, finals}`（fin-voucher：DRAFT/POSTED、**仅 post 边**、POSTED `final="true"` 零出边——语料实态）；`transition` 固定序语义（承袭 WI20 §4：未知状态→无边含终态→权限检查点→when 合取 fail-closed，**权限先于 when 求值**）；谓词注册表 `fin.balance_ok`（接 WI19 `validate_balance` 的 Dec 定点布尔投影——借=贷、null→ZERO 归一）与 `sod.approver_not_creator`；权限检查点 `perms.contains("ErpFinVoucher:post")`。实现以 WI20 方案 §5 已验证设计为准。
- [x] Proof: 根 `moon check --deny-warn` exit 0；包编译通过。

Exit Criteria:

- [x] 原型包落盘且通过根级 moon check。
- [x] No owner-doc update required（索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 契约验收测试与状态同步

Targets: `examples/prototypes/state_machine/`（测试补全）, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: 补全契约验收测试（WI20 §6 A-1…A-10 中 WI30 落地子集，逐条对应；以 owner 方案 §6 实际清单为准）：① 全部转移正反例——DRAFT+post 平衡→POSTED；DRAFT+post 不平衡→when 拒绝；POSTED+post→无边拒绝（**语料无反审边**，POSTED final 零出边，取证登记）；② SoD 谓词正反例（approver == creator 拒绝）；③ 权限检查点正反例（无 post 权限拒绝、fail-closed：权限表缺失拒绝）+ **A-4 顺序断言**（权限先于 when：权限拒绝时 balance 谓词未被求值，以计数器断言）；④ 谓词注册表——balance_ok 缺失注册时转移拒绝（依赖不可绕过）+ **A-6 Dec 投影复验**（balance_ok 为 WI19 validate_balance 的 Dec 定点布尔投影，以 A-2 同款平衡/不平衡向量复验）；⑤ 未知状态/未知事件拒绝；⑥ **A-7 登记**——generated/ coverage-report.json 与 proof-report.json 复核记录（登记于本 WI 的 `docs/logs/2026/12-23-porting-difficulties.md` 条目，非 owner 文档 §8 回写，不实现）。内联测试覆盖全部条款。
- [x] Proof: `moon test --target all` 新包零 unsupported、四后端全通过；根级 unsupported 计数与既有基线一致（wasm-gc 1/native 2）；测试计数与清单条目数对照记录。
- [x] Fix: `07-porting-difficulties/index.md`：原型索引节登记 `examples/prototypes/state_machine/`（路径/WI30 映射到 `03-state-machine-and-auth.md`/「验收中」措辞）；WI30 行状态同步（「验收中」，不声称 roadmap tick）。
- [x] Proof: 全部 verify 命令 exit 0；引用无悬空。
- [x] Add: `docs/logs/2026/12-23-porting-difficulties.md` 追加 WI30 记录（状态表规模、测试数、四后端结果）。

Exit Criteria:

- [x] 契约验收清单全部条目有对应测试且通过；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi30-executor

## Draft Review Record

- dispatch review #review-20261223-wi30-state-machine-prototype-1-a0d93e47 to wi30-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 rejected #review-20261223-wi30-state-machine-prototype-1-a0d93e47
  - blocking ×1：fin-voucher 反审边与语料矛盾——实测 fsm 文件头注释「DRAFT→POSTED 单向（冲销=新反向凭证不改原单）」、POSTED final 零出边；plan 无条件写 post/reverse 边（与 WI20 的 sal_approval reverseApprove 混淆）——已修复：Goals/Phase 1 改为 post 单向 + POSTED final 零出边（语料实态），测试 ① 改「POSTED+reverse→无边拒绝（取证登记）」。
  - P2 ×2 已采纳：A-4 顺序断言（权限先于 when，计数器断言）、A-6 Dec 投影复验、A-7 generated 覆盖抽样登记纳入清单；「四后端全通过无 unsupported」改为「新包零 unsupported、根级 unsupported 与既有基线一致」。
- dispatch review #review-20261223-wi30-state-machine-prototype-2-c19f6b20 to wi30-reviewer
- 2026-12-23：iteration 2，共识 pass #review-20261223-wi30-state-machine-prototype-2-c19f6b20
  - blocking 修复经复审确认（post 单向 + POSTED final 零出边语料实态落位；测试 ① 改无边拒绝取证登记）；P2 A-4/A-6/A-7 措辞与措辞不一致全部落位。Nit ×3 执行时采纳：Goals 第三条款与 Proof 措辞对齐（已改）；A-7 登记位置明确为日志条目（已改）；「逐条对应」改为「A-1 的 sal_approval 部分经 Non-Goals 披露排除、A-8 属 WI20 交付物」口径（执行者在实现与日志中保持该口径）。

## Verification

- pass moon-check 20261224-0248 exit=0 payload=80526ac42164b92a3766b2f3c9f91e30091af1020bc12aeff0c45e79aad5ba35
- pass moon-test 20261224-0248 exit=0 payload=80526ac42164b92a3766b2f3c9f91e30091af1020bc12aeff0c45e79aad5ba35
- pass age-docs 20261224-0248 exit=0 payload=80526ac42164b92a3766b2f3c9f91e30091af1020bc12aeff0c45e79aad5ba35
- payload 80526ac42164b92a3766b2f3c9f91e30091af1020bc12aeff0c45e79aad5ba35 base=873bab3dd40389580501e4552651f078eb1c2264 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/plans/porting-difficulties/2026-12-23-2420-wi30-state-machine-prototype-plan.md","docs/roadmaps/porting-difficulties-roadmap.md","examples/prototypes/state_machine/contract.mbt","examples/prototypes/state_machine/moon.pkg","examples/prototypes/state_machine/state_table.mbt"]

## Closure

- dispatch audit #audit-20261223-wi30-state-machine-prototype-1-c9d40215 to wi30-auditor
- accepted #audit-20261223-wi30-state-machine-prototype-1-c9d40215 payload=80526ac42164b92a3766b2f3c9f91e30091af1020bc12aeff0c45e79aad5ba35 ownership=whole-files
  - 结论：八节计划全项落地；原型包 examples/prototypes/state_machine/ 落盘（moon.pkg import @vae + state_table.mbt 256 行 + contract.mbt 11 测试）；StateTable 固定序转移（未知状态→无边含终态→权限检查点→when 合取 fail-closed，权限严格先于 when）+ POSTED final 零出边（语料无反审边实证）；谓词注册表 3 项（fin.balance_ok Dec 投影经 @vae.dec_compare + fin.period_open + sod.approver_not_creator）；11 测试四后端独立复跑全通过零 unsupported（根计数 96/95+1/98/95+2 = WI29 基线 +11）；契约清单 ①–⑥ 逐项覆盖（含 A-4 计数器顺序断言、A-6 四 Dec 向量复验、POSTED+reverse 无边拒绝取证）；A-7 generated 报告复核登记于日志（coverage 105/103/0、proof C0–P5 全 PASS、103 生成 fsm 零 when 元素）；索引原型节登记 + WI30 行「验收中」；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI30 tick（digest 归一化收敛）；执行期间 coordinator 自身一次误编辑已提交的 WI24 plan（perl 误匹配）被 git status 审查发现并立即 checkout 回滚（未入任何快照/提交，教训：批量 perl 须限定单文件目标，已在本轮处置记录）。

## Deferred But Adjudicated
