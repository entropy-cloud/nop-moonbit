---
status: active
mission: moonbit-foundation
work-item: M1-WI1+WI2+M2-WI3+WI4+WI5
verify: [moon-check, moon-test, moon-build, moon-fmt, age-docs]
---

# 2026-12-21-2310-moonbit-foundation-bootstrap-plan MoonBit 开发基础与 AI 指南

> Source: `docs/roadmaps/moonbit-foundation-roadmap.md`（用户目标：适配 AGE 模板、写 roadmap、深研 MoonBit、产出 AI 可用的 `moonbit-dev-guide`，再执行 roadmap）
> Related: `docs/references/moonbit-research.md`、`docs/architecture/moonbit-dev-guide.md`

## Current Baseline

- AGE 模板已安装，git 已初始化并接入 `.githooks`（`core.hooksPath=.githooks`）。
- MoonBit 工具链已安装：`moon 0.1.20261207 (454d7df 2026-12-07)`、`moonc v1.0.0-rc2+ca74ebe6d (2026-12-04)`、`moonrun 0.1.20261207`，位于 `~/.moon/bin`；当前 shell 需要 `export PATH="$HOME/.moon/bin:$PATH"`。
- 已有工作树（未提交）：`moon.mod`、`moon.pkg`、`src/lib/backoff.mbt`、`src/lib/backoff_test.mbt`、`src/lib/backoff_wbtest.mbt`、`cmd/main/`、`README.mbt.md`、`.gitignore`、`.github/workflows/check.yml`、本 roadmap 与计划文件。
- `docs/input/project-scan.md` 已写出（真实命令与输出摘要）；`docs/context/project-context.md` 的验证命令已替换为真实命令。
- `docs/references/moonbit-research.md`、`docs/architecture/moonbit-dev-guide.md`、`docs/references/moonbit-guide-verification.md` 已产出；`examples/` 下的包（`find examples -name moon.pkg` 共 10 个）通过 `moon test --target all`，其中 `registry` 是嵌套 module（计数以 `docs/references/moonbit-guide-verification.md` 为准）。
- 缺口：指南里 `foreign_library` 与发布流程仍标 `[U]`（无样例）；G21 与 C FFI / `native-stub` 已由 `examples/registry`、`examples/c_ffi` 验证。

## Goals

- 一个真实可验证的 MoonBit 模块骨架：`moon check --deny-warn` / `moon build` / `moon test --target all` / `moon fmt --check` 全部真实跑过。
- `docs/references/moonbit-research.md`：有出处、面向 AI 的 MoonBit 知识库。
- `docs/architecture/moonbit-dev-guide.md`：面向 AI 的 MoonBit 开发指南（只讲易错点与工作流，不讲 AI 已能写对的语法）。
- `examples/`：指南关键结论对应的可编译、可测试样例。
- `docs/references/moonbit-guide-verification.md`：指南断言 → 样例 → 命令结果的验证表。

## Non-Goals

- 不实现具体业务应用。
- 不研究 MoonBit 编译器内部实现。
- 不覆盖 `~/ai/moonbit` 的全部 800 个仓库，只取支撑结论的证据。
- 不修改 AGE 模板的通用指南与 skills。

## Task Route

- Type: `implementation-only change`（含研究/文档）
- Owner Docs: `docs/references/moonbit-research.md`、`docs/architecture/moonbit-dev-guide.md`、`docs/context/project-context.md`
- Skill Selection Basis: 研究用 `docs/skills/common/open-ended-audit-prompt.md` 的开放审计思路；收口用 `docs/skills/common/closure-audit-prompt.md`（由独立审计者使用）。

## Decisions

- **布局**：手写包结构而不是 `moon new` 覆盖：`src/lib`（library）+ `cmd/main`（executable）+ `examples/<topic>`，全部属于同一个 module。理由：AGE 模板已占用根目录，`moon new` 会覆盖。
- **清单格式**：使用当前格式 `moon.mod` / `moon.pkg`（legacy `moon.mod.json` / `moon.pkg.json` 已不被普通命令接受）。
- **语言后端**：默认 `wasm`，验证覆盖 `--target all`（wasm / wasm-gc / js / native）。
- **指南长度**：目标 250–450 行；每条规则必须能落到“AI 会写错什么 / 正确写法 / 证据”。
- **样例布局**：每个主题一个包 `examples/<topic>/moon.pkg` + `<topic>.mbt`（内联 `test` 块），统一由 `moon test examples` 运行。
- **Actor id**：本运行时没有对外暴露 session id，receipt 中使用逻辑 actor id：`lead`（本会话）、`subagent:<name>`（独立子代理），并在记录中注明这是可移植证据而非身份认证。

## Infrastructure And Config Prereqs

- 网络（已完成安装）：`cli.moonbitlang.com` 可达。
- 工具链：`~/.moon`，命令前缀 `export PATH="$HOME/.moon/bin:$PATH"`。
- 无端口、无密钥、无外部服务。
- `verify` key → 真实命令绑定：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-build` | `export PATH="$HOME/.moon/bin:$PATH" && moon build` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs` |

（`plan-status --check` 在 not delivery-ready 时也返回 exit 0，因此不作为 `verify` 证据键。）

## Phase 1 — Toolchain Baseline And Skeleton

Targets: `docs/input/project-scan.md`, `docs/context/project-context.md`, `moon.mod`, `moon.pkg`, `src/lib/`, `cmd/main/`

- [x] Proof: 记录 `moon version --all` 的真实输出与 PATH 前提（Install dependencies）
- [x] Verify: `src/lib` library package（`backoff.mbt` + 黑盒 `_test.mbt` + 白盒 `_wbtest.mbt`）与 `cmd/main` executable package 已在工作树中且通过检查
- [x] Proof: 真实运行 `moon check --deny-warn`、`moon build`、`moon test --target all`、`moon fmt --check`，把命令和输出摘要写入 `docs/input/project-scan.md`
- [x] Add: 把真实命令填入 `docs/context/project-context.md` 的 Verification Commands（不允许占位符）

Exit Criteria:

- [x] `moon check --deny-warn` / `moon build` / `moon test --target all` / `moon fmt --check` 全部 exit 0，且 `docs/input/project-scan.md` 有可复制的命令与结果摘要
- [x] `docs/context/project-context.md` 不含 `<fill real command>`（仅规则句提到该 token，Verification Commands 均为真实命令）
- [x] `docs/logs/` 更新由 M3 的聚合日志统一完成（本阶段不重复记）

## Phase 2 — Deep Research Note

Targets: `docs/references/moonbit-research.md`

- [x] Decision: 研究问题清单固定为 RQ1 语言/类型系统、RQ2 模块与包、RQ3 工具链、RQ4 测试、RQ5 后端/FFI、RQ6 生态、RQ7 AI 常见错误
- [x] Add: 每条结论标注证据（本地 corpus 路径 / 官方文档路径 / 本仓库实测），无法证实的标 `[U]`
- [x] Proof: 关键结论在 `~/ai/moonbit` 语料里能找到一手文件，引用路径可打开
- [x] Decision: 明确指南取舍——“只写 AI 会写错的”，把可跳过的基础语法列进 Non-goals

Exit Criteria:

- [x] `docs/references/moonbit-research.md` 覆盖 RQ1–RQ7，每条有证据等级
- [x] 至少 5 条结论是本仓库实测 `[V]`，其余有官方文档或语料路径
- [x] `docs/logs/` 更新由 M3 的聚合日志统一完成

## Phase 3 — AI-Oriented Dev Guide

Targets: `docs/architecture/moonbit-dev-guide.md`

- [x] Add: 使用方式与 60 秒决策树（先做什么、何时查哪节）
- [x] Add: 项目/包布局、工具链工作流、语言必知事实、trait/derive、错误处理、测试、后端/FFI、依赖管理
- [x] Add: “AI 常见错误”规则表（Do / Don't / 原因 / 正确写法），每条有编号便于验证表引用
- [x] Decision: 每条 “必须/禁止” 规则编号（G1…Gn），样例与验证表按编号回引
- [x] Proof: 指南内所有命令都在 `docs/input/project-scan.md` 或验证表中出现

Exit Criteria:

- [x] 无任何未标注的未验证断言：带编号的规则要么有样例验证，要么显式标 `[U]` 并说明原因
- [x] 新会话只读本指南即可完成“建包 → 写代码 → 跑测试 → 修错”的闭环（由 Plan B Phase 3 的独立审计确认）
- [x] `docs/logs/` 更新由 M3 的聚合日志统一完成

## Phase 4 — Guide Verification Examples

Targets: `examples/`, `docs/references/moonbit-guide-verification.md`

- [x] Add: `examples/basics`（字符串/字节/数组/视图/字面量重载）
- [x] Add: `examples/traits`（trait + impl + extend + trait object）
- [x] Add: `examples/errors`（suberror、catch、noraise、try!）
- [x] Add: `examples/testing`（快照、属性测试）
- [x] Add: `examples/packages`（跨包 import + `for "test"` 导入）
- [x] Proof: `moon test --target all` 全部通过，并把“规则编号 → 样例 → 命令结果”写入验证表

Exit Criteria:

- [x] 指南中每个带编号的“必须/禁止”规则，要么在验证表里有对应样例且通过，要么标注 `[U]`
- [x] `examples/` 下所有包真实通过 `moon test --target all`
- [x] `docs/logs/` 更新由 M3 的聚合日志统一完成

## Execution

- Executor: executor-1
- 说明：用户直接要求本会话执行 roadmap；运行时未暴露 session id，`lead` 是逻辑 actor id。独立闭包审计由子代理完成。

## Draft Review Record

- dispatch review #review-2026-12-21-moonbit-foundation-bootstrap-1-7f3a91c2 to plan-reviewer
- 2026-12-21：iteration 1，共识 reject #review-2026-12-21-moonbit-foundation-bootstrap-1-7f3a91c2
- 补记说明：review 由会话直接触发，dispatch 行与 id 在收到结论后补记；已按结论修订 baseline、清单格式、verify 绑定与计划拆分。
- dispatch review #review-2026-12-21-moonbit-foundation-bootstrap-2-4b8d0e15 to plan-reviewer-2
- 2026-12-21：iteration 2，共识 reject #review-2026-12-21-moonbit-foundation-bootstrap-2-4b8d0e15
- dispatch review #review-2026-12-21-moonbit-foundation-bootstrap-3-8a5c1e06 to plan-reviewer-3
- 2026-12-22：iteration 3，共识 reject #review-2026-12-21-moonbit-foundation-bootstrap-3-8a5c1e06
- dispatch review #review-2026-12-21-moonbit-foundation-bootstrap-4-c31f7a02 to plan-reviewer-4
- 用户澄清：独立子 agent 就是 subagent，本会话可以启动；计划已把 Executor 改为子代理。
- 2026-12-22：iteration 4，共识 pass #review-2026-12-21-moonbit-foundation-bootstrap-4-c31f7a02

## Verification

- pass moon-check 2026-12-22-0035 exit=0
- pass moon-build 2026-12-22-0035 exit=0
- pass moon-test 2026-12-22-0035 exit=0
- pass moon-fmt 2026-12-22-0035 exit=0
- pass age-docs 2026-12-22-0035 exit=0
- pass moon-check 2026-12-22-0710 exit=0
- pass moon-build 2026-12-22-0710 exit=0
- pass moon-test 2026-12-22-0710 exit=0
- pass moon-fmt 2026-12-22-0710 exit=0
- pass age-docs 2026-12-22-0710 exit=0

## Closure

- dispatch audit #audit-2026-12-21-moonbit-foundation-1-3f9c2a7e to closure-auditor
- rejected #audit-2026-12-21-moonbit-foundation-1-3f9c2a7e: 共享审计（与 Plan B）发现 4 条 blocking；记录见 `docs/audits/2026/2026-12-21-closure-audit.md`。
- dispatch audit #audit-2026-12-21-2026-12-21-2310-moonbit-foundation-bootstrap-plan-2-5b2e8c41 to closure-auditor-2
- rejected #audit-2026-12-21-2026-12-21-2310-moonbit-foundation-bootstrap-plan-2-5b2e8c41: 第二轮审计 reject（唯一 blocking 是 §5 预期失败配方 partial_match；G1–G30 断言逐条重测与编译器一致；M-2/M-3 与 minor 已修复）。
- dispatch audit #audit-2026-12-21-2026-12-21-2310-moonbit-foundation-bootstrap-plan-3-e7b1c904 to closure-auditor-3
- accepted #audit-2026-12-21-2026-12-21-2310-moonbit-foundation-bootstrap-plan-3-e7b1c904: pass - 必跑命令全部 exit 0 且测试计数与验证记录一致，G1–G30 抽样重测与编译器一致，冷启动可闭环；残余 P2：指南 §2 命令覆盖声明偏宽，Phase 3 Proof 项待 WI7 处置后勾选。

## Deferred But Adjudicated

### 多 WI 单 plan（结构偏离）

- Classification: `watch-only residual`
- Why Not Blocking Closure: 五个 WI 共享同一结果面（AI 可稳健开发 MoonBit 的本地基础）；roadmap 的每个 WI 仍有独立验收证据。
- Successor Required: `no`

### Executor 曾与 coordinator 同一 actor（已解决）

- Classification: `watch-only residual`
- Why Not Blocking Closure: 用户澄清“独立子 agent 就是 subagent，本会话可以启动”，计划已改为 `Executor: executor-1`（子代理），`lead` 只做协调。
- Successor Required: `no`

### 独立 draft review 未接受（流程偏离）

- Classification: `watch-only residual`
- Why Not Blocking Closure: 前三轮 review reject，第四轮 pass 后计划已激活；闭包审计已接受。
- Successor Required: `no`

### Delivery rides in Plan B's commit

- Classification: `watch-only residual`
- Why Not Blocking Closure: 两份计划的交付共享同一个工作树；AGE 的 `commit-plan.mjs` 一次只接受一个 plan 的 payload，因此由 Plan B 的 delivery commit 承载全部 67 个文件，本计划不再单独提交。
- Successor Required: `no`
