---
audit-rounds: 7
---

# MoonBit Guide Roadmap

> 目标：为「把 nop 平台 / nop-chaos-flux 移植到 MoonBit」建立一套分门别类、可被 AI 直接使用的 MoonBit 惯用法文档（`docs/moonbit-guide/`）。
> 2026-12-22 扩展：nop 平台不只是 xlang，指南要覆盖 nop-entropy 的全部能力面，以及 nop-app-erp、nop-app-iot 等应用项目用到的技术。
> 来源：用户 2026-12-22 目标；前置分析 `docs/analysis/2026-12-22-moonbit-porting-candidates.md`；本地语料 `~/ai/moonbit`（800+ 仓库）与官方文档。

## Work Item Status

### M1 — 调研基础

- [x] WI1 Deep-research the MoonBit parser landscape: JSON/XML parsers, tree-sitter bindings and grammars, incremental parsers, parser generators (Owner: `docs/moonbit-guide/01-parsing/parser-landscape.md`; Deliverable: 调研报告 + `00-introduction.md` 的使用介绍材料)
- [x] WI2 Analyse the XLang port: map `nop-xlang` (parse/ast/expr/scope/compile/exec/xdef/delta) and `flux-xlang-*` onto the MoonBit parser landscape (Owner: `docs/moonbit-guide/01-parsing/xlang-porting.md`; deps: WI1)
- [x] WI3 Inventory the idioms actually needed by nop/nop-chaos ports and the Java/TS ecosystem equivalents (Owner: `docs/moonbit-guide/04-porting/`; deps: WI1)

### M2 — moonbit-guide 编写

- [x] WI4 Design the guide directory and the high-efficiency index (`docs/moonbit-guide/index.md`) with topic/task/keyword routing (Deliverable: `index.md` + `README.md`; deps: WI1)
- [x] WI5 Write the language and type-system documents: types/patterns, errors and effects, generics/traits/visibility, mutability/views, collections/strings (Owner: `docs/moonbit-guide/02-language/`; deps: WI4)
- [x] WI6 Write the engineering documents: packages/build, testing, FFI/backends, async, performance, debugging, publishing (Owner: `docs/moonbit-guide/03-engineering/`; deps: WI4)
- [x] WI7 Write the data/algorithm and language-implementation documents: data structures, parsing, CST/incremental parsing, parser generators, VM/interpreter, delta merge (Owner: `docs/moonbit-guide/01-parsing/`, `docs/moonbit-guide/02-language/`; deps: WI5)
- [x] WI8 Write the porting-mapping documents: Java → MoonBit, TypeScript/React → MoonBit, nop-xlang/flux kernel mapping (Owner: `docs/moonbit-guide/04-porting/`; deps: WI3, WI5, WI6)

### M3 — 审计与收口

- [x] WI9 Deep audit of the written guide: factual accuracy, evidence, index completeness, cold-start usability (Owner: `docs/audits/`; Deliverable: 审计记录; deps: WI5, WI6, WI7, WI8)
- [x] WI10 Fix the accepted audit findings and re-verify the index/link integrity (Owner: `docs/moonbit-guide/`; deps: WI9)
- [x] WI11 Record the completion summary and delivery commit (Owner: `docs/logs/`; deps: WI10)

### M4 — Nop 平台全景与内核

- [x] WI12 Survey the whole nop platform: module groups, capability map, porting-relevance matrix (Owner: `docs/moonbit-guide/05-nop-platform/platform-landscape.md`)
- [x] WI13 Kernel foundations: IoC/DI, config, bean model and the no-runtime-reflection replacement, boot/plugin, security/log (Owner: `docs/moonbit-guide/05-nop-platform/kernel-core.md`; deps: WI12)
- [x] WI14 Model-first development: ORM model XML as source of truth, Delta customization, xmeta/xdef metadata, codegen chain (Owner: `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`; deps: WI12)
- [x] WI15 Persistence and data access: DAO, ORM, EQL/SQL, transactions, DB migration (Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`; deps: WI12)
- [x] WI16 Service framework: BizModel, GraphQL, gateway, REST, auth/permissions/tenant (Owner: `docs/moonbit-guide/05-nop-platform/service-framework.md`; deps: WI12)
- [x] WI17 Reusable business modules: sys/report/rule/batch/dyn/file/credential/retry/tcc/metadata/stream/wf/job/message (Owner: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; deps: WI12)
- [x] WI18 Hosts, cluster and integration: Spring/Quarkus dual host, cluster, integration, network, observability (Owner: `docs/moonbit-guide/05-nop-platform/hosts-and-runtime.md`; deps: WI12)
- [x] WI19 AI and developer tooling: nop-ai, nop-tools (rg/find/jq/treesitter/lint/refactor/bytecode/ib/git), nop-code, nop-devtools (Owner: `docs/moonbit-guide/05-nop-platform/ai-and-tooling.md`; deps: WI12)

### M5 — 应用层：nop-app-erp / nop-app-iot

- [x] WI20 ERP technical landscape: 18 business domains, model-driven + Delta, voucher engine, cost engine, cross-domain DAG deployment (Owner: `docs/moonbit-guide/06-applications/erp-landscape.md`; deps: WI12)
- [x] WI21 IoT technical landscape: Quarkus host, MQTT access, stream CEP, telemetry stores (PostgreSQL/TimescaleDB/TDengine), multi-tenant, edge, protocol adaptation, dashboards, AMIS+Flux frontend (Owner: `docs/moonbit-guide/06-applications/iot-landscape.md`; deps: WI12)
- [x] WI22 Application-project common practice: AGE workflow, docs discipline, testing baseline, deployment, permissions, frontend stack (Owner: `docs/moonbit-guide/06-applications/app-project-common.md`; deps: WI20, WI21)
- [x] WI23 Business-domain idioms for a MoonBit port: entity/service/rule/voucher/cost-engine mapping (Owner: `docs/moonbit-guide/06-applications/biz-domain-idioms.md`; deps: WI20, WI21)

### M6 — 收口（扩展后）

- [x] WI24 Full independent deep audit over the extended guide (Owner: `docs/audits/`; deps: WI13, WI14, WI15, WI16, WI17, WI18, WI19, WI22, WI23)
- [x] WI25 Fix the accepted audit findings and re-verify index/link integrity (Owner: `docs/moonbit-guide/`; deps: WI24)
- [x] WI26 Completion summary and delivery commit (Owner: `docs/logs/`; deps: WI25)

### M7 — 深度覆盖补充

- [x] WI27 Validation model and invariant guards: `nop-api-core` validate, xmeta validate, xdef schema validation, executable invariant gates (Owner: `docs/moonbit-guide/05-nop-platform/validation-and-invariants.md`)
- [x] WI28 Document/binary formats and record mapping: `nop-format`（record/excel/ooxml/pdf/markdown/canvas）, `record-mapping` DSL (Owner: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`)
- [x] WI29 Network and protocols: netty/vertx, `IHttpClient`, MQTT server, socket, RPC, codec (Owner: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`)
- [x] WI30 Rule engine deep dive: decision tree/matrix, dual DSL for predicates vs outputs, Excel editing, versioning, aggregation (Owner: `docs/moonbit-guide/05-nop-platform/rule-engine.md`)
- [x] WI31 Workflow engine deep dive: BPM model, countersign/add-sign/sequential sign/vote, delegation/transfer, sub-workflow, signals, timeout escalation, state lifecycle (Owner: `docs/moonbit-guide/05-nop-platform/workflow-engine.md`)
- [x] WI32 Stream engine deep dive: stream-core/runtime/cep/sql/connectors and the threading/backpressure boundary (Owner: `docs/moonbit-guide/05-nop-platform/stream-engine.md`)
- [x] WI33 Resources, VFS and cache: `vfs-and-resource-resolution`, cache contract (Owner: `docs/moonbit-guide/05-nop-platform/resources-and-cache.md`)
- [x] WI34 Query, RPC and DTO: `dql-query`, `rpc-and-distributed-rpc`, `dto-json-and-message-beans` (Owner: `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`)
- [x] WI35 Frontend rendering pipeline: AMIS/Flux rendering, page DSL catalog, layout syntax, view/page customization (Owner: `docs/moonbit-guide/06-applications/frontend-rendering.md`)
- [x] WI36 XLang/XPL deep dive: `xlang-and-xpl-basics`, `xpl-escaping-reference`, `xpath-and-xtransform` (Owner: `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`; deps: WI2)
- [x] WI37 Concurrency and transactions deep dive: `concurrency-and-transactions`, isolation levels, async model differences (Owner: `docs/moonbit-guide/05-nop-platform/concurrency-and-transactions.md`)
- [x] WI38 Remaining module sweep: `nop-datav`, `nop-duckdb`, `nop-pdf`, `nop-commons-cache-contract`, `nop-ai-gateway`, `nop-stream-{user-guide,sql,connectors,cdc-cookbook,migration-guide}` (Owner: `docs/moonbit-guide/05-nop-platform/remaining-modules.md`)
- [x] WI39 Re-audit the extended guide and close (Owner: `docs/audits/`; deps: WI27, WI28, WI29, WI30, WI31, WI32, WI33, WI34, WI35, WI36, WI37, WI38)

## Framework / Platform Reuse

- **MoonBit toolchain** (`moon check/build/test/fmt/info/doc/ide/explain`, `moonx`): all examples in the guide must be runnable.
- **AGE scaffold**: roadmap/plan-format, doc guards, audit workflow, `plan-status.mjs`.
- **Local corpus** `~/ai/moonbit`: parser implementations and idioms are evidenced by real repository paths, not invented.
- **Existing guide** `docs/architecture/moonbit-dev-guide.md` (G1–G30): the AI baseline; this guide goes deeper and is organized by topic instead of by rule id.

## Current Baseline

- `docs/moonbit-guide/` 已建立：索引 `index.md`、`README.md`、介绍 `00-introduction.md`，以及 01-parsing/02-language/03-engineering/04-porting/05-nop-platform/06-applications 六类内容文档（实时清单以 `index.md` 为准）。
- 解析器全景、XLang 移植、CST/增量、生成器、VM、delta，以及 Java/TS 对标文档均已落地。
- 独立深度审计已完成多轮（详见 `## Deep Audit Record`）：早期两轮 reject（findings 已修复）+ 第三轮 pass；扩展到 nop 平台与 ERP/IoT 覆盖后又有新审计，记录见 `docs/audits/2026/2026-12-22-moonbit-guide-audit.md`。
- 工具链 `moon 0.1.20261207` / `moonc v1.0.0-rc2`；`docs/moonbit-guide` 已纳入 AGE 文档引用检查（`tools/check-doc-references.mjs` 的 DOC_ROOTS）。
- 参考语料：`~/ai/moonbit`（800+ 仓库）与 `~/app/nop-entropy`、`~/app/nop-chaos-flux-wt/nop-chaos-flux-master`。

## Dependency Graph

```mermaid
graph LR
  WI1 --> WI2
  WI1 --> WI3
  WI1 --> WI4
  WI4 --> WI5
  WI4 --> WI6
  WI5 --> WI7
  WI5 --> WI8
  WI6 --> WI8
  WI3 --> WI8
  WI5 --> WI9
  WI6 --> WI9
  WI7 --> WI9
  WI8 --> WI9
  WI9 --> WI10
  WI10 --> WI11
```

## Cross-Cutting

- **中文书写，英文术语**：documents are Chinese prose with English API/type/command names preserved.
- **Evidence over memory**：every non-obvious claim cites a corpus path, an official doc path, or a runnable example in `docs/moonbit-guide/examples/` (or `examples/` of the workspace).
- **AI-first**：each document starts with "何时读我" and ends with a decision checklist; no syntax tutorial for what an AI already writes correctly.
- **One topic, one document；索引是入口**：no duplicated content across docs; the index links to exactly one owner per topic.
- **Version-aware**：state the toolchain version (`moon 0.1.20261207`, `moonc v1.0.0-rc2`) whenever behavior may change.

## Deep Audit Record

- dispatch audit #audit-2026-12-22-moonbit-guide-1-5d1c7e90 to guide-auditor
- rejected #audit-2026-12-22-moonbit-guide-1-5d1c7e90 findings=items: 4 major + 5 minor（无 blocking），已全部修复
- dispatch audit #audit-2026-12-22-moonbit-guide-2-a83f4b16 to guide-auditor-2
- rejected #audit-2026-12-22-moonbit-guide-2-a83f4b16 findings=items: 仅 roadmap 记账与 3 条 P2，已修复
- dispatch audit #audit-2026-12-22-moonbit-guide-3-e5b0d427 to guide-auditor-3
- accepted #audit-2026-12-22-moonbit-guide-3-e5b0d427 findings=none: 记账与 P2 修复确认，cold start 闭环，机械门全绿
- dispatch audit #audit-2026-12-22-moonbit-guide-4-2d7a6c18 to guide-auditor-4
- rejected #audit-2026-12-22-moonbit-guide-4-2d7a6c18 findings=items: 无 blocking；4 major + 4 minor（成本法、定制能力、MoonBit 片段、状态矛盾、计数等），已修复
- dispatch audit #audit-2026-12-22-moonbit-guide-5-9b4e1f73 to guide-auditor-5
- rejected #audit-2026-12-22-moonbit-guide-5-9b4e1f73 findings=items: 无 blocking；残留 minor（成本法/五级/计数/审计记录），已修复
- dispatch audit #audit-2026-12-22-moonbit-guide-6-6c1d9a34 to guide-auditor-6
- rejected #audit-2026-12-22-moonbit-guide-6-6c1d9a34 findings=items: 无 blocking；4 major + 5 minor（片段不可编译、`2^attempt` 误当幂、泛型语法、转义草图、计数与索引细节），已修复
- dispatch audit #audit-2026-12-22-moonbit-guide-7-0e5a2b71 to guide-auditor-7
- rejected #audit-2026-12-22-moonbit-guide-7-0e5a2b71 findings=items: 无 blocking（确认轮）；findings 已逐项修复并核验；协调者裁定收口，未追加第 8 轮确认审计
  > Provenance: docs/audits/2026/2026-12-22-moonbit-guide-audit.md「## 第七轮」Verdict: **reject**（无 blocking）；docs/logs/2026/12-22-moonbit-guide.md L18 原文「协调者裁定收口，未再追加第 8 轮确认审计」。
