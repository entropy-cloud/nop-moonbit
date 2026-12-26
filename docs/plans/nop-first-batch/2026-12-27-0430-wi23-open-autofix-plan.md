---
status: active
mission: nop-first-batch
work-item: M6-WI23
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, receipt-guard, yaml-parse, age-docs, plan-check]
---

# 2026-12-27-0430-wi23-open-autofix-plan 按开放式审核报告自动修复（O-1/O-2/O-3/O-4）

> Source: `docs/roadmaps/nop-first-batch-roadmap.md` M6-WI23；报告：`docs/audits/2026/2026-12-27-0330-wi22-open-audit.md`（冻结）findings O-1..O-4（O-5 纯记录无动作）；Owner: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.5、`docs/age-guides/plan-authoring-and-execution.md`（receipt 语法）、`docs/lessons/`（规则 9 promotion）
> Related: WI22（唯一 findings 来源）；WI24（roadmap 收尾，下一项）

## Current Baseline

- O-1（P2）：三处现状句仍列已删除的 `examples/web/graphql_schema`——`docs/context/codebase-map.md:17`（包清单行）、`docs/architecture/module-boundaries.md:29`（library packages 句）、`docs/moonbit-guide/index.md:138`（目录树行）；`ls examples/web` 实存 5 包。
- O-2（P2）：plan Draft Review 结论行「id 后带注记」格式破坏 `plan-status --check` 解析，三次复发（WI20 F-3 → WI21 → WI22），每次靠 coordinator 手工移行。AGENTS 规则 9：lesson → 可复用提示 → 复发成 pattern 时升格 check script。现有工具 `tools/check-docs-garbled.mjs` 等为独立 node 检查脚本先例。
- O-3（P2）：`publish.yml` 无 `moon check`/`moon test` 步，且 tag 可打在任意 commit（无 main-CI-green 强制）——「tag 只打已过门提交」是 naming §4.5 无人承载的隐含假设。WI21 已加 sync/pin 守门（manifest 面）。
- O-4（P3）：CI fresh runner 需从 mooncakes.io 拉全部外部 pin（根参考面 6 个外部依赖），无 cache，假设未登记于 ISS-0042。

## Goals（本 plan 固定裁决）

- **O-1 修复**：`codebase-map.md:17` 与 `module-boundaries.md:29` 移出 graphql_schema 并注记「已提升为 `modules/nop-graphql-schema`（WI18 删示例副本）」；`moonbit-guide/index.md:138` 为章节目录树（token 对应实存文档 09-graphql-schema.md），**仅注记不改 token**（实现已提升指 module，文档仍存在）；current-tense 保持；不加日期叙述。
- **O-2 模式级 guard**：新立 `tools/check-plan-receipt-format.mjs`（node ESM，沿现有 check-* 脚本风格）：扫描 `docs/plans/**/*.md` 的 Draft Review 结论行，canonical 形态 = 「`- <日期>：iteration <N>，共识 <verdict> #<id>` 行尾即 id 结束」（注记必须另起缩进续行）；标点容错 `[：:]`/`[，,]`（与 consumer-ledger.mjs 实际解析一致）；仅触发 `## Draft Review Record` 节内列 0 `- ` 结论行（缩进续行不触发）；只查行形态不建 verdict 白名单（needs-changes/rejected/fail 迭代是合法历史）；Draft Review Record 为空的 plan（draft 态）pass。违例列出文件:行并以 exit 1 失败。`plan-authoring-and-execution.md` receipt 语法小节增一行工具指引（owner 文档同步）。本 plan verify 增 `receipt-guard` key 实跑之（对本 plan 自身应 pass——本 plan 结论行即按 canonical 形态书写）。
- **O-3 二选一裁决（本 plan 拍板）**：publish.yml 在 sync/pin 守门步之后、写凭据之前插入 `moon check --deny-warn --target all` 步（无凭据依赖，先行失败更廉价）；**不**加 `moon test` 步（发布门禁以 §4.5 既有 test 矩阵在 check.yml 主 CI 承载），并在 naming §4.5 显式登记人工纪律一行：「tag 只打在主 CI 全绿的 commit 上；publish 面由 check + sync/pin + dry-run 守门」。yaml-parse 复验。
- **O-4 注记**：`docs/issues/ISS-0042-first-ci-run-never-verified.md` 增一条 CI runner 外部 pin 拉取（6 个外部依赖、无 cache）假设注记（open 状态不变）。
- 门禁复跑 + 新 guard 实跑；无新红项静默。

## Non-Goals

- 不动 lessons 归档结构（promotion 产物即 guard 脚本 + 日志记录；如 WI24 复盘认为需 lesson 文件另立）；不改 plan-status 工具本身；F-2/O-5 无动作。

## Task Route

- Type: `fix-by-audit-report`（三处文档现状句 + 一个新守门脚本 + 一个 workflow 步 + 一条 issue 注记）
- Owner Docs: naming §4.5；plan-authoring-and-execution（receipt 工具指引一行）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `receipt-guard` | `node tools/check-plan-receipt-format.mjs` |
| `yaml-parse` | `python3 -c "import yaml; yaml.safe_load(open('.github/workflows/publish.yml')); print('ok')"` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-first-batch/2026-12-27-0430-wi23-open-autofix-plan.md` |

## Phase 1 — O-1 现状句修复 + O-2 guard 脚本

Targets: `docs/context/codebase-map.md`, `docs/architecture/module-boundaries.md`, `docs/moonbit-guide/index.md`, `tools/check-plan-receipt-format.mjs`（新）, `docs/age-guides/plan-authoring-and-execution.md`（一行工具指引）

- [x] Fix: 三处现状句就地更新（graphql_schema → module 指针注记）。
- [x] Add: guard 脚本落地（canonical 形态检测，exit 1 + 文件:行清单）；owner 文档一行指引；脚本对本仓全部现存 plan 应零误报（历史违例 plan 已由 coordinator 修平——若脚本报出未修历史违例，逐条如实登记并就地修复，属同 carrier）。
- [x] Proof: `receipt-guard` exit 0；age-docs exit 0（引用面变化过检）。

Exit Criteria:

- [x] `grep graphql_schema docs/context/codebase-map.md docs/architecture/module-boundaries.md docs/moonbit-guide/index.md` 仅剩 module 指针形态；`receipt-guard` exit 0。

## Phase 2 — O-3 workflow 步 + O-4 注记 + 回执

Targets: `.github/workflows/publish.yml`, `docs/architecture/nop-moonbit-naming-and-packaging.md`（§4.5 纪律行）, `docs/issues/ISS-0042-first-ci-run-never-verified.md`, `docs/logs/2026/12-27.md`, 本计划

- [x] Fix: publish.yml 插入 check 步并把「写凭据」步移到其后（实现序：sync/pin 守门 → check → 写凭据 → dry-run → publish；写凭据步整体后移，无其他改动）；§4.5 登记 tag 纪律一行；ISS-0042 增 O-4 假设注记。
- [x] Proof: `yaml-parse` 过；四门禁 + age-docs + receipt-guard 复跑 exit 0（G-4 对照 wasm 486 / js 449 / wasm-gc 443+4 / native 489+2）；计划回执。

Exit Criteria:

- [x] `plan-check` exit 0；全部门禁 exit 0；workflow 步序 = checkout → moon → tag 解析 → 目录检查 → 版本检查 → sync/pin → check → 凭据 → dry-run → publish。

## Verification

- pass moon-check exec-wi23-1-1 exit=0 payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823
- pass moon-check-all exec-wi23-1-2 exit=0 payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823
- pass moon-fmt exec-wi23-1-3 exit=0 payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823
- pass moon-test-all exec-wi23-1-4 exit=0 payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823
- pass receipt-guard exec-wi23-1-5 exit=0 payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823
- pass yaml-parse exec-wi23-1-6 exit=0 payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823
- pass age-docs exec-wi23-1-7 exit=0 payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823
- pass plan-check exec-wi23-1-8 exit=0 payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823
- payload 4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823 base=2f783d44be1b40d85b8bf449d17f46c8f752d68a paths=[".github/workflows/publish.yml","docs/age-guides/plan-authoring-and-execution.md","docs/architecture/module-boundaries.md","docs/architecture/nop-moonbit-naming-and-packaging.md","docs/context/codebase-map.md","docs/issues/ISS-0042-first-ci-run-never-verified.md","docs/logs/2026/12-27.md","docs/moonbit-guide/index.md","docs/plans/nop-first-batch/2026-12-27-0430-wi23-open-autofix-plan.md","docs/roadmaps/nop-first-batch-roadmap.md","tools/check-plan-receipt-format.mjs"]

## Independence Record

- Plan author: lead · Plan review: wi23-plan-reviewer · Executor: wi23-executor · Closure audit: wi23-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-0430-wi23-open-autofix-plan-1-c73a91d4 to wi23-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-0430-wi23-open-autofix-plan-1-c73a91d4
  （4 项必需修正后通过：①frontmatter active→draft（评审接受后 coordinator 翻回 active）；②O-3 Fix 显式写明「写凭据」步后移（实现序 sync/pin → check → 凭据 → dry-run → publish）；③moonbit-guide/index.md:138 改为仅注记不改 token（章节树 token 对应实存文档，移出会与真实文件脱同步）；④guard 规格硬化（标点容错 [：:]/[，,] 与 parser 一致、仅列 0 结论行触发、缩进续行不触发、无 verdict 白名单、空 Draft Review Record pass）。复核证实：O-1 三处引用现行精确；guard 形态与 consumer-ledger.mjs 实际正则一致不打架；全仓现存 plan 零违例残留（历史多迭代合法形态均 canonical）；tools/ 无同类脚本、pre-commit 仅对 staged plan 跑 plan-status（语料级缺口真实）；O-3 裁决为报告两选项的一致超集。）

## Execution

- Executor: wi23-executor
- 2026-12-27：Phase 1–2 全部落地。脚本设计：`tools/check-plan-receipt-format.mjs` 扫描根取 argv[2]（默认 `docs/plans`，绝对/相对均可）以便自测指向 /tmp fixture；候选行 = Draft Review Record 节内列 0 `- ` 且含 `iteration` 的行（与 consumer-ledger.mjs 的候选判定同型），canonical 正则 `^- \d{4}-\d{2}-\d{2}[：:]\s*iteration \d+[，,]\s*共识 .+? #[^\s]+-[0-9a-f]{8}\s*$`（标点容差与 parser 一致、行尾即 id、缩进续行不触发、verdict 不建白名单、空/缺节 plan 直接 pass）；违例输出 file:line + 行文本，exit 1；语料为空时显式报错防零覆盖假绿。自测证据：/tmp/receipt-guard-test 三 fixture——坏行（id 后带注记）被抓 exit 1、canonical 全角标点与半角标点行（verdict=rejected）均 pass、无 Draft Review Record 的 draft plan pass；对本仓实跑 82 plan（80 含 Draft Review Record）零违例 exit 0，历史行无需修复。O-1 三处现状句按裁决落笔：codebase-map 行改 5 包 + 提升注记（Last Verified 刷新 2026-12-27，经 `ls examples/web` 实证 5 目录）、module-boundaries 句移出 graphql_schema 加括号注记（graphql_exec/http_router_wasm_probe 措辞原样）、moonbit-guide 目录树 token 不动加树后注记一行。O-3：publish.yml 仅插 check 步 + 凭据步整体后移，终序 checkout → install → tag 解析 → 目录检查 → 版本检查 → sync/pin 守门 → moon check --deny-warn --target all → 凭据 → dry-run → publish；naming §4.5 增第 6 条人工纪律行；同文件 CI 认证段的 publish job 顺序描述（「凭据落盘 + dry-run + publish」）随同刷新为实际步序——同事实一变更内同步，非计划外扩面。O-4：ISS-0042 增注记一段，open 状态不变。验证全绿（见 Verification 行）：四门禁 + receipt-guard + yaml-parse + age-docs 三检查 + plan-status --check，moon test 计数与 G-4 基线逐位一致（wasm 486/486、js 449/449、wasm-gc 443+4、native 489+2）。WI23 节已记入 `docs/logs/2026/12-27.md`（reverse chronological 顶部）。

## Closure

- dispatch audit #audit-20261227-2026-12-27-0430-wi23-open-autofix-plan-1-b8e20d53 to wi23-closure-auditor
- accepted #audit-20261227-2026-12-27-0430-wi23-open-autofix-plan-1-b8e20d53: 2026-12-27 closure audit PASS by wi23-closure-auditor（冷启动独立，异于 wi23-executor/wi23-plan-reviewer；HEAD 2f783d4，11 路径）。P0 0 / P1 0 / P2 0 / P3 3 记录性：O-1 三文件仅余提升指针注记（examples/web 实存 5 包）、O-2 guard 实质核证（82 plans 0 违例 exit 0；/tmp 恶意形态自测 exit 1 定位 bad.md:11；canonical/rejected/无节均 pass；与 consumer-ledger 正则对齐）、O-3 publish.yml 步序核证（sync/pin → check → 凭据 → dry-run → publish；YAML 可解析；§4.5 item 6 与 CI-auth 段一致）、O-4 ISS-0042 注记 open 不变；回执 8 行 payload=a73fc4f1…；快照独立复算一致；门禁独立重跑全 exit 0（wasm 486 / js 449 / wasm-gc 443+4 / native 489+2 = G-4 逐位）。P3 注记：guard id 形态为 parser 结构 id 的宽松超集（现状语料一致）；guard 不跳过 fenced code block（理论假阳）；Verification payload 快照行由 coordinator 随本 Closure 落入。payload=4c0ba822330220a4d8ead35623ced4ff9040d774dd330acdbf801c0c89bb7823 base=2f783d44be1b40d85b8bf449d17f46c8f752d68a paths=[".github/workflows/publish.yml","docs/age-guides/plan-authoring-and-execution.md","docs/architecture/module-boundaries.md","docs/architecture/nop-moonbit-naming-and-packaging.md","docs/context/codebase-map.md","docs/issues/ISS-0042-first-ci-run-never-verified.md","docs/logs/2026/12-27.md","docs/moonbit-guide/index.md","docs/plans/nop-first-batch/2026-12-27-0430-wi23-open-autofix-plan.md","docs/roadmaps/nop-first-batch-roadmap.md","tools/check-plan-receipt-format.mjs"] ownership=whole-files

（审计 provenance：auditor wi23-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi23-executor、wi23-plan-reviewer 互异。）

## Deferred But Adjudicated

（O-3 裁决=check 步进 workflow、test 纪律进 §4.5 人工登记；O-2 guard 覆盖 Draft Review 结论行形态，其余 receipt 语法仍归 plan-status；O-5 纯记录无动作；lessons 文件化归 WI24 复盘裁量）
