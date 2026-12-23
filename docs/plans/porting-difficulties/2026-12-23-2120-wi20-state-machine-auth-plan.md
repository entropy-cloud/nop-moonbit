---
status: active
mission: porting-difficulties
work-item: M4-WI20
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-2120-wi20-state-machine-auth-plan ERP 状态机、审批与权限移植方案

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M4-WI20（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`（D3，中severity，已盘点）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`（XLib/xdef 表达式求值参考）、已交付 WI19（平衡条件已是 fsm when 的实例）

## Current Baseline

- WI18、WI19 已交付（HEAD `40d857a`）：域模型双轨与算法核心方案确立；WI19 已处理 `fin-voucher.fsm.xml` 的 DRAFT→POSTED when 条件（本 WI 将其泛化为完整状态机方案）。
- ERP 盘点 D3「状态机/审批/权限」严重度=中：已知锚点（`/Users/abc/app/nop-app-erp`）：`state-machines/` 下 **4 个**顶层 fsm.xml（ct-contract/fin-voucher/inv-move/sal-approval）+ `generated/`（约 105 个生成 fsm.xml + coverage/proof 报告）——盘点 D3 自身的「5 个顶层 FSM」计数有漂移，Phase 1 取证时以实数 4 为准并在 §8 口径说明登记差异；`fin-voucher.fsm.xml`（DRAFT→POSTED + when）、`sal-approval.fsm.xml`（SoD `when ctx.approver != entity.createdBy` + `reverseApprove`）、`module-finance/erp-fin-service/.../statemachine/` **12 个类**（模块 inventory 侧为 6 个——盘点 D3 的「6 个」属 inv 模块，勿混淆）、xbiz 内权限配置（`ErpFinExpenseClaim.xbiz` 第 17/30/43/56/69 行 `<auth permissions=...>`，仅 `src/main/resources/_vfs/` 路径为合法证据；`data-auth.xml` 在 `_vfs/erp/fin/auth/`）。
- `07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md` 尚不存在（README WI20 行占位）。
- MoonBit 基线全绿；表达式求值参考平台 `nop-platform/06-language-frontend.md` 的求值方案。
- ERP 源码语料：`/Users/abc/app/nop-app-erp`（只读；证据禁取 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、构建副本）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 状态机承载：`.fsm.xml` 模型（states/transitions/when 条件/final 标记）→ MoonBit 数据驱动状态表（模型即数据，接 WI18 ModelTable 双轨范式）+ 转移纯函数 `transition(state, event, ctx) -> state'|错误`（when 条件以 ctx 数据求值，表达式子集接 WI11/WI16 求值方案）；(b) 审批语义：多级审批链（`sal-approval.fsm.xml` 的审批转移 + `reverseApprove` 反审）→ 转移事件 + 审批记录建模 + SoD（职责分离 `approver != createdBy`）作为 when 谓词的规范化表达；(c) 权限模型：xbiz 内权限配置（role/permission 声明与检查点）→ MoonBit 权限表 + 检查点注入（显式权限检查函数，替代注解拦截，接 WI13 INV-4 显式注入范式）；(d) 与业务算法的对接：WI19 平衡条件即 fsm when 的实例——状态机层如何调用算法层谓词（依赖注入谓词注册表）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单 **WI30（业务状态机 + 凭证平衡原型）正是本难点原型**——本 WI §6 必须把验收标准写成 WI30 可直接执行的形式；§5 scratch 样例（[V]，fin-voucher 状态机端到端最小可运行样例：状态表 + 转移 + when 求值 + SoD 谓词）。
- 同步更新：`nop-app-erp/README.md`（WI20 行实链 + 状态）、`07-porting-difficulties/index.md`（WI20 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不迁移全部 4 个顶层 fsm.xml 与全部 xbiz 权限配置（fin-voucher + sal-approval 两个端到端样例 + 规则表）。
- 不实现生产级权限框架（仅模型与检查点设计）。
- 不处理 WI21+ 难点。
- 不创建 `examples/prototypes/` 目录（WI30）。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`（D3 行）、`docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/state-machine-auth-scratch/`（gitignore、独立包、不并入根 workspace）。
- ERP 语料只读取证；MoonBit 侧验证不依赖 ERP 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 状态机/审批/权限面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的转移条件或权限配置调用点，如 `sal-approval.fsm.xml` 的 SoD when 行或 xbiz 的 authz 配置行。）

- [x] Add: 取证：`state-machines/` 4 个顶层 fsm 文件 + `generated/` 的要素清单（states/transitions/when/final/initial；generated 为生成物取证抽样即可），`sal-approval.fsm.xml` 的审批链与 `reverseApprove`、SoD 条件全文，`erp-fin-service/.../statemachine/` 12 个类 vs inventory 侧 6 个类的职责（解释器 or 生成物），xbiz 权限配置形态（`ErpFinExpenseClaim.xbiz` `<auth permissions=...>` 节点 + `data-auth.xml`，取样 ≥2 组），fsm 运行时引擎位置——**不存在 nop-fsm 模块**（勿追查）；`state-machine.xdef` schema 在 `nop-entropy-r8base/nop-kernel/nop-xdefs`（`_vfs/nop/schema/biz/state-machine.xdef`），运行时解释器位置待证（很可能是 xdef 驱动的通用 biz 解释器）。引用前 `ls`/`grep`/`wc` 核验；禁取副本目录；未核实符号不得写入文档；盘点 D3 的「5 个顶层 FSM」计数漂移在 §8 口径说明登记。
- [x] Add: 写 §1 问题、§2 约束与不变量（状态集与转移语义等价；when 条件求值确定性（接 WI16 求值规则）；权限检查不可绕过（所有变更入口强制检查点）；SoD 不变量（审批人≠创建人）为可单测谓词；状态机与算法谓词解耦（注册表注入））、§3 候选方案 ≥3 个含否决理由（按 (a)–(c) 展开：数据驱动状态表 + 解释执行（推荐方向）vs 每状态机生成 enum + match vs 混合；权限：表驱动 + 检查点函数 vs 生成 guard 代码；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含 when 表达式求值的子集范围裁决 + 谓词注册表设计）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的转移条件/权限配置调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D3 一致；候选方案有否决理由；谓词注册表设计完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `03-state-machine-and-auth.md`（§5、§6）, `_tmp/state-machine-auth-scratch/`, `nop-app-erp/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（fin-voucher 状态机端到端：状态表（DRAFT/POSTED/final）+ 转移函数（when 条件含 WI19 平衡谓词经注册表注入）+ SoD 谓词 + 权限检查点小集 + 内联测试：合法转移、when 拒绝、SoD 违反、权限拒绝）。在 `_tmp/state-machine-auth-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「fin-voucher 全部转移有正反例」「SoD 谓词有单测」），并写成 **WI30（业务状态机 + 凭证平衡原型）可直接执行的前置验收项**（P0/P1 规则满足路径）；同时标注双分支归置（WI30 即原型落点，无需另行增补，或论证替代）。
- [x] Fix: `nop-app-erp/README.md` WI20 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI20 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI20 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi20-executor

## Draft Review Record

- dispatch review #review-20261223-wi20-state-machine-auth-1-f1a2b8d4 to wi20-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi20-state-machine-auth-1-f1a2b8d4
  - blocking ×2 已修复：statemachine 类计数勘误（erp-fin-service=12，inv 侧=6——盘点 D3 的「6」属 inv 模块）；fsm 计数勘误（**4 个顶层** + generated/ 约 105 生成物——盘点 D3「5 个顶层」自身漂移，Phase 1 以实数为准并在 §8 口径说明登记）。
  - P2 ×2 已采纳：fsm 运行时提示改写（无 nop-fsm 模块勿追查；`state-machine.xdef` 在 r8base nop-kernel/nop-xdefs，解释器位置待证）；xbiz authz 锚点确认合法路径仅 `_vfs/` 原件（`ErpFinExpenseClaim.xbiz:17/30/43/56/69`、`data-auth.xml` 在 `_vfs/erp/fin/auth/`）。WI30 归置裁定确认：roadmap WI30 存在，「无需另行增补」表述正确（不同于 WI19 的双分支）。

## Verification

- pass moon-check 20261223-2151 exit=0 payload=ba9356b1d38131871e58932fdaa429a0e0273cc3fac5dcecb277f477aa0541b1
- pass moon-test 20261223-2151 exit=0 payload=ba9356b1d38131871e58932fdaa429a0e0273cc3fac5dcecb277f477aa0541b1
- pass age-docs 20261223-2151 exit=0 payload=ba9356b1d38131871e58932fdaa429a0e0273cc3fac5dcecb277f477aa0541b1
- payload ba9356b1d38131871e58932fdaa429a0e0273cc3fac5dcecb277f477aa0541b1 base=40d857a2732da922c1bec19ecd98e6b209c4a32b paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md","docs/moonbit-guide/07-porting-difficulties/nop-app-erp/README.md","docs/plans/porting-difficulties/2026-12-23-2120-wi20-state-machine-auth-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi20-state-machine-auth-1-31d8f4a2 to wi20-auditor
- accepted #audit-20261223-wi20-state-machine-auth-1-31d8f4a2 payload=ba9356b1d38131871e58932fdaa429a0e0273cc3fac5dcecb277f477aa0541b1 ownership=whole-files
  - 结论：八节结构合规；数据驱动 StateTable + 固定序转移函数（未知状态→无边含终态→权限检查点→when 合取 fail-closed）+ 谓词注册表（WI19 fin.balance_ok / SoD sod.approver_not_creator）+ 权限显式检查点（INV-4）；when 子集裁决为命名谓词合取（XPL 直译否决）；[V] 独立复跑成立（scratch 四后端 10/10）；证据行级复核（fin-voucher.fsm.xml:11、sal-approval.fsm.xml:17/:28、ErpFinExpenseClaim.xbiz auth 6/17/28/39/50、action-auth.xml:25、r8base nop-fsm StateMachine.java 244 行——评审「无 nop-fsm」论断被执行者实证纠正）；口径说明登记全部 5 项漂移（fsm 4+103、类数 12/6、行号漂移、data-auth 文件名、xdef 实路径）；§6 WI30 即原型落点裁定明确；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI20 tick（digest 归一化收敛）；既有 garbled 债务维持登记不动。

## Deferred But Adjudicated
