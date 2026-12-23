---
status: active
mission: porting-difficulties
work-item: M3-WI14
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1320-wi14-state-model-plan 状态模型：zustand stores → 纯 MoonBit 状态变换

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M3-WI14（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`（D2 + N2）、`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md`（INV-4，已交付）、`docs/plans/porting-difficulties/2026-12-23-1310-wi13-kernel-ui-split-plan.md`（先例）

## Current Baseline

- M3-WI13 已交付（HEAD `41042b9`）：kernel/UI 分层方案 + ABI 草案；INV-4（globalThis 写观察注册表 `__NOP_FLUX_STORE_WRITE_REGISTRY__` 不可入 wasm kernel，宿主显式注入）已登记、详细处理归本 WI。
- flux 盘点 D2「zustand 状态模型」严重度=高：`packages/flux-runtime/src/{form,page,surface,scope}-store.ts` 均 `import { createStore } from 'zustand/vanilla'`；use-sync-external-store React 订阅（fork 文件实存）。
- `07-porting-difficulties/nop-chaos-flux/02-state-model.md` 尚不存在（README WI14 行占位）。
- MoonBit 基线全绿；不可变数据/结构参考 `docs/moonbit-guide/02-language/mutability-views-collections.md`（worktree 实存）。
- flux 源码语料：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读；证据禁取 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/`）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/02-state-model.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) store 拓扑盘点：form/page/surface/scope 四类 store 的职责、相互引用与生命周期 → MoonBit kernel 内的状态树设计（单树 vs 分域结构）；(b) 变换语义：zustand set/subscribe（含 selector 订阅粒度）→ 纯函数状态变换 `state × action → state'` + 显式变更通知（替代隐式订阅）；(c) N2/INV-4 落地：写观察注册表（调试/审计用）→ 宿主显式注入的 observer 接口设计；(d) 与 WI13 ABI 的对接：状态下行（render 快照）与事件上行（dispatch）在状态变换管线中的位置；selector 等价性（React 订阅粒度不回退）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无状态模型原型 WI——本 WI 以 §5 scratch 样例（[V]）为最小可运行验证，§6 双分支写死原型归置。
- 同步更新：`nop-chaos-flux/README.md`（WI14 行实链 + 状态）、`07-porting-difficulties/index.md`（WI14 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不实现完整 MoonBit 状态树（仅设计 + 最小样例）。
- 不迁移 React 订阅层（use-sync-external-store fork 留 TS，只定接口）。
- 不处理 WI15+ 难点。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`（D2 + N2 行）、`docs/moonbit-guide/02-language/mutability-views-collections.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/state-model-scratch/`（gitignore、独立包、不并入根 workspace）。
- flux 语料只读取证；MoonBit 侧验证不依赖 flux 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 状态面取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/02-state-model.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的 store 变换或订阅调用点，如某 store 的 set 调用或 selector 订阅处。）

- [x] Add: 取证：四类 store 的 set 调用点统计与典型变换（form 校验态、page 状态机、surface、scope 路径写入 getIn/setIn）、selector 订阅模式（useScopeSelector 等价物）、跨 store 引用（store 间 get/set）、写观察注册表读写点（`scope-store.ts:16-27` 已知，记录全部消费方）。引用前 `ls`/`grep` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（含 INV-4 显式注入不变量的落地细化；订阅粒度等价；状态序列确定性——同一 action 序列同一状态）、§3 候选方案 ≥3 个含否决理由（如：单棵不可变树 + 路径更新（类 redux）/ 分域可变结构 + 显式通知（类 zustand 直译）/ 事件溯源（action log 重放）；selector 粒度策略随之定；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含 observer 注入接口草案 + 变换函数签名约定）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的 store 变换/订阅调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D2/N2 一致；候选方案有否决理由；observer 接口草案完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `02-state-model.md`（§5、§6）, `_tmp/state-model-scratch/`, `nop-chaos-flux/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（状态树 + 纯变换函数 `apply(state, action) -> (state', notifications)` + 显式 observer 注入接口（接 INV-4）+ 内联测试：同一 action 序列确定性、通知粒度）。在 `_tmp/state-model-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「action 序列重放确定性测试」「selector 等价粒度对照现有 store 测试向量」「observer 注入后行为与全局注册表一致」），并显式处理原型归置（双分支写死：建议 roadmap 增补状态差分原型 WI 或论证推迟至 WI16/WI17 测试基线合流）。
- [x] Fix: `nop-chaos-flux/README.md` WI14 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI14 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI14 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi14-executor

## Draft Review Record

- dispatch review #review-20261223-wi14-state-model-1-d0187b36 to wi14-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi14-state-model-1-d0187b36
  - 无 blocking。P2 ×2 已采纳：set 调用点统计须显式声明文件口径（form-store 家族 form-store-{owned,summary,value-diff,commit-diagnostics,diagnostics-bridge}.ts 与 projected-scope-store.ts、store-backed-scope-adapter.ts 一并覆盖，计数可复现）；盘点 N1（Value/unknown 适配，交叉 WI14/WI15/WI16）的交互须在 §2 约束或 §7 风险显式登记其处理归属（深度处理归 WI15）。Nit ×1 备案：Executor 行 dispatch 时以真实子代理名落笔。

## Verification

- pass moon-check 20261223-1323 exit=0 payload=75598f50e44d98a0ba51b5421a1664dd8b663f39d464a96a2bc2ca20e0924fa5
- pass moon-test 20261223-1323 exit=0 payload=75598f50e44d98a0ba51b5421a1664dd8b663f39d464a96a2bc2ca20e0924fa5
- pass age-docs 20261223-1323 exit=0 payload=75598f50e44d98a0ba51b5421a1664dd8b663f39d464a96a2bc2ca20e0924fa5
- payload 75598f50e44d98a0ba51b5421a1664dd8b663f39d464a96a2bc2ca20e0924fa5 base=41042b9a2b3cebad8792aef559cb573ca43db18e paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/02-state-model.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md","docs/plans/porting-difficulties/2026-12-23-1320-wi14-state-model-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi14-state-model-1-73e6c0b8 to wi14-auditor
- accepted #audit-20261223-wi14-state-model-1-73e6c0b8 payload=75598f50e44d98a0ba51b5421a1664dd8b663f39d464a96a2bc2ca20e0924fa5 ownership=whole-files
  - 结论：八节结构合规；4 候选含否决理由；R-5 裁决落位（per-instance 注入 StoreWriteObserver，跨实例共享降级为宿主组合语义）；[V] 独立复跑成立（scratch 四后端 4/4：重放确定性、通知粒度、等值零通知、跨实例注入）；11 文件口径统计精确复现（19 setState / 6 subscribe / 3 notify）；证据行级引用复核（form-store.ts:332-341、scope-store.ts:16-27/:130-154、hooks.ts:96-99、stability.ts:15-37 等）；N1 深度处理显式归 WI15（INV-S7 + R-1）；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI14 tick（digest 归一化收敛）；nit ×3（scratch 行数陈旧但已声明「以 scratch 为准」、行号范围 ±1、引文改写）不处置。

## Deferred But Adjudicated
