---
status: active
mission: web-frameworks
work-item: M2-WI8
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-24-1500-w8-fullstack-notes-plan 示例：fullstack 参考（SSR + hydration，warren 工作流变体）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M2-WI8（deps: W5 已交付 @5264eb0）
> Related: `docs/moonbit-guide/08-web-frameworks/02-server-models.md`（§3/§4 moonback+warren 深读）、`05-recommended-architecture.md` §7.3、`07-pg-crud.md` §8/§9（dual-scheduler + pool-TypedKey 移交）、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- W2 §3/§4 深读事实：warren dev/build 工作流（WARREN_MODE/PORT/CLIENT/DIST env 契约、`warren build` 产物 dist/、`--bundle` native 单执行体嵌 `warren_assets()`）；SSR 契约 = rabbita `Server::Server(api~, assets?)` + 注入 reload 脚本（非私有协议）；moonback App/Listener/Middleware/TypedKey DI 形态。
- W2 遗留：语料 `fullstack-moonbit` todo 示例钉旧坐标（hackwaly/moonback@0.8.1、async@0.21.0）——**升级验证是本 WI 首个 checkpoint**（ moonback 现为 0.10.0 registry / 语料 0.9.0）。
- W7 §8.1 移交（重开触发即本 WI）：dual-scheduler 边界——postgres pool 必须跑在 standalone async 调度器（core/async task group 下 pool.ready() SIGABRT）；moonback 骨架跑 core/async。**fullstack 装配若要接 db，必须先裁决两调度器共存形态**（本 WI 的 Decision 项）。
- W7 §9 移交：pool 经 moonback TypedKey provide 的集成演示归本 WI（若调度器裁决允许；否则记录否决理由）。
- rabbita 为前端框架（108.7k 行），warren 为 CLI；三者坐标以 mooncakes 实际解析为准（moon add 后记录版本）。

## Goals

- 交付 `examples/web/fullstack_notes/`：fullstack-moonbit 变体的最小可运行参考——moonback 服务端 + rabbita SSR 页面（一个 notes 列表页：服务端渲染列表 + hydration 挂载点）+ warren 工作流实测（dev 运行冒烟 + build 产物结构落盘）+ native 分发形态验证（`--bundle` 或 wasm 分发，按实测可行者）。
- 交付 `docs/moonbit-guide/08-web-frameworks/08-fullstack-notes.md`：示例说明（升级验证结论/双调度器 Decision/装配结构/工作流命令/产物清单/residual）。
- 回答 W2 遗留：旧坐标升级后 fullstack 组合是否仍成立（逐坐标对照落盘）。

## Non-Goals

- **数据库边界（条件式，消除歧义）**：dual-scheduler Decision 可行 ⇒ 本示例接真库 pgpool（沿 W7 `web_frameworks_w7` 先例与连接配置），TypedKey provide pool 演示落地；不可行 ⇒ 内存 stub 数据源 + 显式否决与重开条件登记。真库多页面应用/生产部署仍不做。
- 不修改 roadmap 勾选；不深读 rabbita 内部（当黑盒 API 用）。

## Task Route

- Type: `implementation-only change`（新增示例代码 + 说明文档）
- Owner Docs: `docs/moonbit-guide/08-web-frameworks/05-recommended-architecture.md`、`docs/roadmaps/moonbit-web-framework-roadmap.md`
- Skill Selection Basis: Skill: none（依赖坐标与 API 以语料/mooncakes 实证为准）。

## Infrastructure And Config Prereqs

- moon 工具链 + moonrun；mooncakes 网络；Node（warren build CLIENT 端产物可能需要，执行时按 warren 实际要求确认并登记）；**warren CLI 经 `moon install moonbit-community/warren` 获取**（语料 fullstack-moonbit README 先例；安装失败则原文登记并降级为 build 产物结构源码级说明）；**PostgreSQL 17.9 @127.0.0.1:5432 + `web_frameworks_w7` 库**（Decision 可行分支需要；连接配置沿 W7 先例，PG 不可用时走否决分支并以原文登记）。本机已有 W6/W7 的 moonback/postgres 依赖经验。
- `verify` key → 真实命令绑定（执行期按实际失败按 W6/W7 先例落盘）：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && cd examples/web/fullstack_notes && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && cd examples/web/fullstack_notes && moon test --target native -p nop/nop-moonbit/examples/web/fullstack_notes`（包级圈定；module 级并跑会连带 pg_crud 真库测试——W7 已登记口径） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Test Strategy

- Should have tests — 服务端路由/SSR 输出断言（ephemeral loopback + 字符串断言，W6 先例）；hydration 客户端行为不做自动化（浏览器环境超出本仓库 e2e 基建，登记 residual 交 W11 评估）。

## Phase 1 — fullstack 示例与工作流实测

Targets: `examples/web/fullstack_notes/`

- [x] Add: 创建示例：moonback 服务端（GET / 返回 SSR HTML：notes 列表渲染 + rabbita hydration 挂载点与 CLIENT 脚本引用；GET /api/notes 返回 JSON）+ 内存 stub 数据源 + TypedKey DI 装配点（服务定位经 TypedKey，为 W7 pool-TypedKey 移交留接口；接 db 与否按 dual-scheduler Decision）。
- [x] Add: **dual-scheduler Decision**：实测/源码级裁决 core/async（moonback）与 standalone async（postgres pool）在本示例装配中的共存形态——可行则 TypedKey provide pool 演示；不可行则显式否决 + 记录根因与重开条件（最终裁决归属 W5 架构结论的修订输入，登记到日志）。
- [x] Add: warren 工作流实测：dev 冒烟（或手工等价：build 后 `moon run` 分发产物 + curl 断言 SSR HTML 含列表与挂载点）+ `build` 产物结构清单落盘 + native/wasm 分发形态实测（可行者留命令，不可行者原文登记）。
- [x] Add: 服务端测试：SSR HTML 含 notes 项与挂载点标记、JSON 路由形状、TypedKey 解析路由 ≥1 断言。
- [x] Proof: `moon check --deny-warn` exit 0；native 测试全绿；SSR 冒烟断言通过；坐标升级验证结论（moonback/rabbita/warren 实际解析版本 vs W2 语料版本）逐条落盘。

Exit Criteria:

- [x] 示例可构建可运行，SSR+hydration 结构成立（挂载点+客户端产物引用）。
- [x] dual-scheduler Decision 有结论与证据（可行演示或显式否决）。
- [x] No owner-doc update required（说明文档在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 说明文档、索引与验证

Targets: `docs/moonbit-guide/08-web-frameworks/08-fullstack-notes.md`, `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: `08-fullstack-notes.md`：示例说明（坐标升级验证表/装配结构/dual-scheduler Decision 全文/工作流命令与产物清单/后端矩阵/residual）。
- [x] Add: `00-index.md` W8 行状态 ⏳ 计划中 → ✅ 已交付；日志追加 W8 小节（含 Decision 结论对 W5 架构结论的影响登记）。
- [x] Proof: age-docs 三门禁 exit 0；`plan-status --check` receipt integrity PASS。

Exit Criteria:

- [x] 说明文档与实际代码一致（命令可照抄运行）。
- [x] age-docs 三门禁 exit 0。
- [x] 日志落 W8 小节。

## Execution

- Executor: w8-executor

## Draft Review Record

- dispatch review #review-20261224-w8-fullstack-notes-plan-1-6b2d0e44 to w8-reviewer
- 2026-12-24：iteration 1，共识 rejected #review-20261224-w8-fullstack-notes-plan-1-6b2d0e44
  - blocking ×3：db 边界在 Non-Goals 与 Phase 1 间矛盾（改条件式表述 + 补 PG prereq）；moon-test 未包级圈定（改 `-p` 显式圈定 + W7 口径注记）；warren CLI 获取方式缺失（补 `moon install` + 失败降级路径）。已全部修复。
- dispatch review #review-20261224-w8-fullstack-notes-plan-2-c9517f28 to w8-reviewer2
- 2026-12-24：iteration 2，共识 pass #review-20261224-w8-fullstack-notes-plan-2-c9517f28
  - blocking 0。非 blocking 已吸收：后端矩阵 residual（js/wasm-gc）须落盘；坐标升级表以 rabbita 0.19.0（W1 矩阵）为对照锚。

## Verification

- pass moon-check 20261224-1500 exit=0 payload=783a317ca9ee939e528b224d250eb39e38efbf00fac6fb20d27229eb87f6b730
- pass moon-test 20261224-1500 exit=0 payload=783a317ca9ee939e528b224d250eb39e38efbf00fac6fb20d27229eb87f6b730
- pass age-docs 20261224-1500 exit=0 payload=783a317ca9ee939e528b224d250eb39e38efbf00fac6fb20d27229eb87f6b730
- payload 783a317ca9ee939e528b224d250eb39e38efbf00fac6fb20d27229eb87f6b730 base=dec06449ff8c800293f963c7ee384e7ff4130461 paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/08-fullstack-notes.md","docs/plans/web-frameworks/2026-12-24-1500-w8-fullstack-notes-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md","examples/web/fullstack_notes/browser/main.mbt","examples/web/fullstack_notes/browser/moon.pkg","examples/web/fullstack_notes/notes/moon.pkg","examples/web/fullstack_notes/notes/notes.mbt","examples/web/fullstack_notes/public/index.html","examples/web/fullstack_notes/public/styles.css","examples/web/fullstack_notes/server/api.mbt","examples/web/fullstack_notes/server/main.mbt","examples/web/fullstack_notes/server/moon.pkg","examples/web/fullstack_notes/server/moon.pkg.in","examples/web/fullstack_notes/server/server_wbtest.mbt","moon.mod"]

## Closure

- dispatch audit #audit-20261224-w8-fullstack-notes-plan-1-8a4c3e17 to w8-auditor
- accepted #audit-20261224-w8-fullstack-notes-plan-1-8a4c3e17 payload=783a317ca9ee939e528b224d250eb39e38efbf00fac6fb20d27229eb87f6b730 ownership=whole-files
  - evidence renewed #audit-20261224-w8-fullstack-notes-plan-1-8a4c3e17 payload=783a317ca9ee939e528b224d250eb39e38efbf00fac6fb20d27229eb87f6b730（hook whitespace 修复 + §8 评估行，delta 1 行纯空白，审计者复验 4/4 绿后更新）
  - 结论：审计者独立重跑（check/test 4-4/warren build --bundle 异目录运行 200 + dev 注入脚本原文核对）全部吻合；dual-scheduler 否决的探针证据、源码级根因、W5 §6 影响、3 条重开条件齐备且无 pgpool 接入；升级断代表（rabbita 0.20 API 断代、warren 0.6.1 工作流断代）诚实登记；payload 复算匹配；ownership 全文件。非 blocking：roadmap W8 勾选系 coordinator 验收前预勾（与 W1–W7 同一口径，勾选归属 coordinator 验收事实，交付随本验收生效）；record-note 评估已补入日志 W8 小节；moon-test 键 -p 范围与 receipt 收窄差异为化妆性。

## Deferred But Adjudicated
