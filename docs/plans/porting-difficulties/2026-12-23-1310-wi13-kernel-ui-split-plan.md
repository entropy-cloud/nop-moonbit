---
status: active
mission: porting-difficulties
work-item: M3-WI13
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-23-1310-wi13-kernel-ui-split-plan flux Kernel/UI 分层与 wasm 互操作：MoonBit kernel + TS renderer 边界

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M3-WI13（用户 2026-12-23 目标）
> Related: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`（D1，已盘点）、已交付 M2 先例（01–07 难点文档）、`docs/moonbit-guide/03-engineering/ffi-and-backends.md`

## Current Baseline

- M2 已收口（WI6–WI12，7/7）：方案文档八节流水线、scratch 四后端验证、accept-then-tick、符号卫生纪律全部稳定。
- flux 盘点 D1「kernel/UI 分层与 wasm 互操作」严重度=高：flux-core 全目录零 `from 'react'`（纯 kernel），但契约层类型面大（盘点 D1 证据：`packages/flux-core/src/types/schema.ts` 的 `ValidationTrigger`/`SchemaDefRule` 等）；wasm ABI 应最先锁定。
- `07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md` 尚不存在（README WI13 行占位）。
- MoonBit 基线全绿；wasm 导出/host 互操作参考 `docs/moonbit-guide/03-engineering/ffi-and-backends.md`（worktree 实存）。
- flux 源码语料：`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`（只读；证据禁取 `_tmp/`、`tests/e2e/artifacts/`、`dist/`、`node_modules/`）。

## Goals

- 交付 `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md`：按 `../template.md` 八节结构完整方案。
- 覆盖核心子问题：(a) 分层切分线：flux-core（kernel）与 flux-react/renderers（UI）的现有边界盘点 → MoonBit kernel 承载范围裁决（哪些模块进 kernel、哪些留 TS）；(b) wasm ABI：kernel 读写接口（render/act/state 快照）的导出面设计（扁平函数 + 序列化边界 vs 句柄表）、内存与字符串传递（String/UTF8/Value 编码，接平台盘点 WI8 Value 方案）；(c) TS 侧绑定层：generated bindings 的形态（手写 vs 代码生成）、事件上行/状态下行的通道设计；(d) 契约测试：kernel 语义等价的差分验证策略（与 WI17 测试迁移衔接）。
- P0/P1 原型要求衔接：分级标准要求 P0/P1 难点有原型或说明理由；M6 清单无 flux kernel 原型 WI——本 WI 以 §5 scratch 样例（[V]，MoonBit 侧最小 kernel 接口 + wasm/js 导出编译验证）为最小可运行验证，§6 双分支写死原型归置（建议 roadmap 增补，或论证推迟理由）。
- 同步更新：`nop-chaos-flux/README.md`（WI13 行实链 + 状态）、`07-porting-difficulties/index.md`（WI13 行状态 + 实链，「验收中」措辞）、日志追加一条。

## Non-Goals

- 不实现完整 MoonBit kernel（仅边界设计 + 最小样例）。
- 不迁移任何 renderer（TS 侧不动）。
- 不处理 WI14+ 难点（状态模型等各自成文）。
- 不创建 `examples/prototypes/` 目录。
- 不改 roadmap 勾选（tick 在审计 accepted 后由 coordinator 执行，lessons/02）。

## Task Route

- Type: `app-layer design change`（移植方案设计文档）
- Owner Docs: `docs/roadmaps/porting-difficulties-roadmap.md`、`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md`（D1 行）、`docs/moonbit-guide/03-engineering/ffi-and-backends.md`
- Skill Selection Basis: Skill: none（方案设计 + 小样例）。

## Infrastructure And Config Prereqs

- `export PATH="$HOME/.moon/bin:$PATH"`；scratch 包放 `_tmp/kernel-ui-scratch/`（gitignore、独立包、不并入根 workspace）。
- flux 语料只读取证；MoonBit 侧验证不依赖 flux 仓库构建。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Phase 1 — 分层边界取证与方案设计

Targets: `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md`（§1–§4、§7、§8）
Skill: none

（Phase 1 取证补充：证据 ≥5 条真实路径，至少 1 条带文件+行号的 kernel/UI 边界调用点，如 renderer 侧 import flux-core 的入口或 schema 类型消费处。）

- [x] Add: 取证：flux-core 的导出面（`src/index.ts` 导出清单规模）、renderer 对 flux-core 的消费点（import 统计、schema/公式/动作的类型依赖）、运行时与 UI 的状态交换（page store → React 订阅，盘点 WI14 相关证据可交叉引用但本 WI 聚焦边界）、既有 wasm/独立 kernel 迹象（是否已有 wasm 构建或 kernel 独立包）。引用前 `ls`/`grep` 核验；禁取副本目录；未核实符号不得写入文档。
- [x] Add: 写 §1 问题、§2 约束与不变量（渲染语义等价：同一 schema+事件序列产生同一状态序列；ABI 稳定性：kernel 升级不破坏 renderer；性能：状态快照跨边界拷贝可控）、§3 候选方案 ≥3 个含否决理由（如：全 kernel 化（UI 也进 wasm，否决：DOM 交互）/ 纯 TS 保留（否决：放弃单语言 kernel）/ 分层 kernel：schema+公式+动作引擎进 MoonBit，渲染订阅留 TS / 事件溯源式接口（render(input)→commands）；MoonBit 构造以 guide 记载为准，未记载构造先 scratch 实测）、§4 推荐方案（含 ABI 面：导出函数清单草案 + 数据编码表）。
- [x] Proof: 每个子问题 (a)–(d) 有明确结论；证据 ≥5 条真实路径（含 1 条带行号的边界调用点）。

Exit Criteria:

- [x] §1–§4、§7、§8 落盘且与盘点 D1 一致；候选方案有否决理由；ABI 草案完整。
- [x] No owner-doc update required（README/索引同步在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 可编译样例与状态同步

Targets: `01-kernel-ui-split.md`（§5、§6）, `_tmp/kernel-ui-scratch/`, `nop-chaos-flux/README.md`, `07-porting-difficulties/index.md`, `docs/logs/2026/12-23-porting-difficulties.md`
Skill: none

- [x] Add: §5 MoonBit 代码：推荐方案最小编译样例（最小 kernel 接口：schema 输入 → 内部状态 → render 输出描述 + 事件处理函数，`export` 面 + wasm/js 后端编译验证 + 内联测试）。在 `_tmp/kernel-ui-scratch/` 独立 moon 包实跑 `moon check --deny-warn` 与 `moon test --target all`，通过后标 [V]；某后端不支持则如实标注。根目录 verify 在 scratch 后复跑确认仍绿。
- [x] Add: §6 验证计划与验收标准：可执行清单（如「同一输入序列在 MoonBit kernel 与现 TS 实现产生等价输出描述（差分）」「ABI 函数签名变更检测」），并显式处理原型归置（双分支写死：建议 roadmap 增补 kernel 差分原型 WI 或论证推迟至 WI16/WI17 测试基线合流）。
- [x] Fix: `nop-chaos-flux/README.md` WI13 行实链 + 状态（📐 方案（样例已验证）若 [V] 成立）；`07-porting-difficulties/index.md` WI13 行同步（「验收中」措辞，不声称 roadmap tick 状态）。
- [x] Proof: 全部 verify 命令 exit 0（含 scratch 记录在案）；引用无悬空。
- [x] Add: 日志追加 WI13 记录（推荐方案一句话结论 + 关键取舍）。

Exit Criteria:

- [x] 八节结构完整；[V] 标注有实跑证据；三处状态同步一致。
- [x] 全部 verify 命令 exit 0。
- [x] plan 勾选完成后交 coordinator 走独立验收与交付。

## Execution

- Executor: wi13-executor

## Draft Review Record

- dispatch review #review-20261223-wi13-kernel-ui-split-1-a2f09c47 to wi13-reviewer
  - 补记：dispatch 由会话触发，id 在收到结论后补记；actor id 为子代理逻辑名（可移植证据而非身份认证）。
- 2026-12-23：iteration 1，共识 pass #review-20261223-wi13-kernel-ui-split-1-a2f09c47
  - 无 blocking。P2 ×2 已采纳：§2/§4 须显式登记 N2 globalThis 写观察注册表不可入 wasm kernel（需显式注入，详细归 WI14）；renderer 对 flux-core 的 import 面约 180 文件（量大，取证按统计口径预期）。Nit ×2 已采纳：Executor 行在 dispatch 时以真实子代理名落笔；「既有 wasm/独立 kernel 迹象」取证结论按已核验否定项记录（语料中不存在）。

## Verification

- pass moon-check 20261223-1312 exit=0 payload=5bdd4baf3aac619cd9d12e55a9bb8b41d67256068bf8e602c4308526b69d8924
- pass moon-test 20261223-1312 exit=0 payload=5bdd4baf3aac619cd9d12e55a9bb8b41d67256068bf8e602c4308526b69d8924
- pass age-docs 20261223-1312 exit=0 payload=5bdd4baf3aac619cd9d12e55a9bb8b41d67256068bf8e602c4308526b69d8924
- payload 5bdd4baf3aac619cd9d12e55a9bb8b41d67256068bf8e602c4308526b69d8924 base=ee78d9ff5e7745651f07f0d8efe9d7d7af2c70e3 paths=["docs/logs/2026/12-23-porting-difficulties.md","docs/moonbit-guide/07-porting-difficulties/index.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md","docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/README.md","docs/plans/porting-difficulties/2026-12-23-1310-wi13-kernel-ui-split-plan.md","docs/roadmaps/porting-difficulties-roadmap.md"]

## Closure

- dispatch audit #audit-20261223-wi13-kernel-ui-split-1-9b1e4d2a to wi13-auditor
- accepted #audit-20261223-wi13-kernel-ui-split-1-9b1e4d2a payload=5bdd4baf3aac619cd9d12e55a9bb8b41d67256068bf8e602c4308526b69d8924 ownership=whole-files
  - 结论：八节结构合规；5 候选含实质裁决理由；ABI 草案 8 函数导出表 + 数据编码表；[V] 独立复跑成立（scratch 四后端 4/4）；证据行级引用复核（index.ts 239 行/66 导出、hooks.ts:2-7 边界调用点、scope-store.ts:16-27 INV-4、evaluator.ts:496、schema.ts:40）；import 面 2512 语句/801 非测试文件统计复现；§6 双分支裁决写死；N2→INV-4 显式注入不变量落位；状态措辞真实；roadmap 审计期间未勾（accept-then-tick）；根门禁复跑 exit 0；ownership 全文件。
  - coordinator 侧处置：audit accepted 后执行 roadmap WI13 tick（digest 归一化收敛）；nit ×2 已修/备案——§8 第 2–5 条双反引号排版修正（audit 后 coordinator 修）；801/802 过滤口径备注进 §8 口径说明由后续维护吸收。

## Deferred But Adjudicated
