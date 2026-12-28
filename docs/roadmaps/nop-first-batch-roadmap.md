---
audit-rounds: 0
---

# Nop 首批发布模块 Roadmap

> 目标：把已有验证原型的 10 个 nop module 从参考 module 内的原型/示例提升为 `modules/nop-*` 下的正式 module（独立 `moon.mod`、`source = "src"`），并建立整套 Nop 迁移共用的发布基线（许可证、`moon.work`、CI 与发布门禁）；全部 10 个 module 达到 0.1.0 发布就绪（`moon publish --dry-run` 通过）。实际发布到 mooncakes.io 仍需人工批准，不在本 roadmap 的完成条件内。
> 来源：用户 2026-12-25 指令；owner docs `docs/architecture/nop-moonbit-module-map.md` §2–§4、§7 与 `docs/architecture/nop-moonbit-naming-and-packaging.md` §4–§5。
> 执行：计划隔离于 `docs/plans/nop-first-batch/`；本 roadmap 是 5 个 Nop 实现 roadmap 的第一段（顺序见 `docs/roadmaps/README.md`）。

## Work Item Status

### M1 — 发布基线

- [x] WI1 确认许可证（人类决定）并补齐 `LICENSE` 与所有发布 module 的 `license` 字段 (Owner: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.4、§7; Deliverable: `LICENSE` + module 元数据)
- [x] WI2 建立 `moon.work` 与 `modules/` 正式 module 布局，根 module 继续作为参考/示例 module (Owner: `docs/architecture/nop-moonbit-naming-and-packaging.md` §5.4; Deliverable: `moon.work`、`modules/`)
- [x] WI3 接入 workspace CI 与逐 module 发布门禁（check/fmt/test 矩阵、package 清单审阅、`moon publish --dry-run`） (Owner: `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.5、§5.4; Deliverable: `.github/workflows/`; deps: WI2)

### M2 — 离线核心

- [x] WI4 `nop-core`：提升 `Value`/`Dec` 与错误模型为 `value`/`error` 两子包的正式 module (Owner: `docs/architecture/nop-moonbit-module-map.md` §2; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md`, `docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`; Deliverable: `modules/nop-core/`; deps: WI2)
- [x] WI5 `nop-eql`：提升 EQL lexer/parser/AST、`SqlDesc` 与 `gen_sql` (Owner: `docs/architecture/nop-moonbit-module-map.md` §2; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`, `docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`; Deliverable: `modules/nop-eql/`; deps: WI4)
- [x] WI6 `nop-delta`：提升 schema 感知 Delta 合并（`ModelTable`/`FieldDef`/`DeltaLayer`/`merge_delta`/`check_write`） (Owner: `docs/architecture/nop-moonbit-module-map.md` §2; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md`; Deliverable: `modules/nop-delta/`; deps: WI2)
- [x] WI7 `nop-state-machine`：提升数据驱动 `StateTable`、`PredicateRegistry`、`PermissionTable` (Owner: `docs/architecture/nop-moonbit-module-map.md` §2; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md`, `docs/moonbit-guide/05-nop-platform/workflow-engine.md`; Deliverable: `modules/nop-state-machine/`; deps: WI4)
- [x] WI8 `nop-mqtt-codec`：提升 MQTT v3.1.1 帧编解码、PUBLISH 负载校验与 topic 匹配/ACL (Owner: `docs/architecture/nop-moonbit-module-map.md` §2; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md`; Deliverable: `modules/nop-mqtt-codec/`; deps: WI2)
- [x] WI9 `nop-graphql-schema`：提升 GraphQL SDL 子集 lexer/parser/AST/printer (Owner: `docs/architecture/nop-moonbit-module-map.md` §2; Evidence: `docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md`; Deliverable: `modules/nop-graphql-schema/`; deps: WI2)

### M3 — 阶段审核与修复（离线核心）

- [x] WI10 独立深度审核（阶段 1：M1 的 workspace/CI 基线与 M2 的 6 个离线核心 module）：冷启动独立审计者（非本 roadmap 执行者）复核 6 个离线核心 module 与 workspace/CI 基线，检查 owner-doc 契约保真、Value/error 单一谱系、跨模块一致性、测试/验证真实性与后端矩阵；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段深度审核报告与 findings 清单; deps: WI3, WI4, WI5, WI6, WI7, WI8, WI9)
- [x] WI11 按阶段深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)
- [x] WI12 独立开放式审核（阶段 1）：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对阶段交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段开放式审核报告与 findings 清单; deps: WI11)
- [x] WI13 按阶段开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI12)

### M4 — 语言与查询

- [x] WI14 `nop-xlang`：先按 module map §4 裁决并记录值谱系（推荐收敛到 `nop-core` 的 `Value`），再提升 XLang AST → 编译/VM/树遍历求值 (Owner: `docs/architecture/nop-moonbit-module-map.md` §2、§4; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md`; Deliverable: `modules/nop-xlang/`; deps: WI4, WI13)
- [x] WI15 `nop-timeseries-query`：提升分桶聚合、最新值 `rn=1` 与 PG/TDengine 下推；统一到 `nop-eql` 的 `SqlDesc` 与 `nop-core` 的 `Value` (Owner: `docs/architecture/nop-moonbit-module-map.md` §2 注; Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md`; Deliverable: `modules/nop-timeseries-query/`; deps: WI4, WI5, WI13)

### M5 — 执行与持久化

- [x] WI16 `nop-graphql-exec`：提升通用 query/mutation parser、schema 校验、`ResolverRegistry` 与 executor（剔除示例 `users.mbt`/`db.mbt`） (Owner: `docs/architecture/nop-moonbit-module-map.md` §2、§7; Evidence: `docs/moonbit-guide/08-web-frameworks/10-graphql-exec.md`; Deliverable: `modules/nop-graphql-exec/`; deps: WI4, WI9, WI13)
- [x] WI17 `nop-postgres`：按 module map §2 抽取清单合并适配函数与连接助手，统一 `PgAdapterError`，通用化 URL/Config 入参 (Owner: `docs/architecture/nop-moonbit-module-map.md` §2、§7; Evidence: `docs/moonbit-guide/08-web-frameworks/07-pg-crud.md`, `docs/moonbit-guide/08-web-frameworks/10-graphql-exec.md`; Deliverable: `modules/nop-postgres/`; deps: WI4, WI5, WI13)

### M6 — 集成、审核与修复

- [x] WI18 把示例/原型切换到正式 module 的 import，并按 module map §7 的抽取清单移除重复的本地实现 (Owner: `docs/architecture/nop-moonbit-module-map.md` §2、§7; Deliverable: `examples/` 的 import/调用切换; deps: WI4, WI5, WI6, WI7, WI8, WI9, WI14, WI15, WI16, WI17)
- [x] WI19 跨模块一致性与发布就绪复核：逐 module 跑 `moon publish --dry-run`、核对支持后端矩阵与测试可迁移性口径，登记遗留项 (Owner: `docs/architecture/nop-moonbit-module-map.md` §7; Deliverable: 一致性与发布就绪复核记录; deps: WI1, WI3, WI18)
- [x] WI20 独立深度审核：冷启动独立审计者（非本 roadmap 执行者）全量复核本 roadmap 交付的 10 个 module、示例切换与发布基线，检查 owner-doc 契约保真、跨模块一致性、测试/验证真实性、后端矩阵与证据口径；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI19)
- [x] WI21 按深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI20)
- [x] WI22 独立开放式审核：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI21)
- [x] WI23 按开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI22)

### M7 — 经验沉淀与代码清理

- [x] WI24 复盘 MoonBit 设计模式与开发经验并清理代码：提炼本 roadmap 开发/审核中可复用的 MoonBit 设计模式、语言陷阱与工程经验，去重后按 owner 路由写入 `docs/lessons/` 与 `docs/moonbit-guide/` 对应主题（必要时 `docs/architecture/moonbit-dev-guide.md`）；待总结评审完善后，再按 `docs/skills/common/code-refactor-discovery-prompt.md` → `docs/skills/common/code-refactor-prompt.md` 做一次行为保持的代码清理（死代码/重复/命名/边界/测试），复跑全量验证与逐 module 发布 dry-run 门禁，记录 roadmap 完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI23)

## Framework / Platform Reuse

- **MoonBit 工具链**：`moon.work` workspace、`moon check --deny-warn`、`moon test --target all`、`moon fmt --check`、`moon package --list`、`moon publish --dry-run`；不重造构建/测试/发布机制。
- **已验原型与示例**：`examples/prototypes/` 的 7 个包（78 个内联测试，四后端）与 `examples/web/` 的 6 个示例目录（8 个包）；按 module map §7 的「可迁测试」口径复用，示例级 live 测试不计作发布 module 的单测。
- **既有规范**：`docs/architecture/nop-moonbit-naming-and-packaging.md`（module 命名、workspace、许可证与发布门禁）与 `docs/architecture/nop-moonbit-module-map.md`（职责/依赖/抽取清单）。
- **外部依赖**：`moonbit-community/postgres@0.1.4`、`moonbitlang/async@0.22.5`；提升时按 module map §3 的版本复核规则重核。
- **审核与清理方法**：`docs/age-guides/audit-execution.md`、`docs/skills/common/open-ended-audit-prompt.md`、`docs/skills/common/code-refactor-discovery-prompt.md`、`docs/skills/common/code-refactor-prompt.md`、`docs/age-guides/lesson-writing.md`。
- **AGE 工作流**：roadmap → plan → 独立评审/执行/闭环审计 → checkbox 更新。

## Current Baseline

- `docs/architecture/nop-moonbit-module-map.md` v2 已定稿首批 10 个 module 的名称、包布局、依赖边、后端限制与源码级抽取清单；§6 另列全平台后续 module 版图。
- 这 10 个 module 目前仍以普通 package 形式存在（原型在 `examples/prototypes/`，其余在 `examples/web/`），共用根 `moon.mod`（`entropy-cloud/nop-moonbit`，参考 module）；仓库尚无 `moon.work`、`modules/`、`LICENSE` 与正式发布门禁。
- 已有验证资产：7 个 prototype 包 78 测试四后端通过；`graphql_schema` 20 测试四后端通过；`graphql_exec` 7 测试、`pg_crud` 9 测试在 native/classic-wasm 真库路径通过（测试可迁移性见 module map §7）。
- 面向这些 module 的难点方案/原型与 Web 示例两条前置 roadmap 已收口（`porting-difficulties-roadmap.md` 35/35，`moonbit-web-framework-roadmap.md` 11/11）；本 roadmap 只做正式化与发布就绪，不重做难点调研。
- 仓库无 git remote、无 `LICENSE`；实际首次发布需要人工作出许可与发布审批（naming/packaging §7）。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 发布基线"] --> M2["M2 离线核心"]
  M2 --> M3["M3 阶段审核与修复（离线核心）"]
  M3 --> M4["M4 语言与查询"]
  M3 --> M5["M5 执行与持久化"]
  M4 --> M6["M6 集成、审核与修复"]
  M5 --> M6
  M1 --> M6
  M6 --> M7["M7 经验沉淀与代码清理"]
```

## Cross-Cutting

- 所有 module 遵循 `docs/architecture/nop-moonbit-naming-and-packaging.md`：module 名 `entropy-cloud/nop-<component>`、`source = "src"`、package 名 `lower_snake_case`、版本 `0.x.y`、无未核实许可证的 vendored 代码。
- 值模型与错误模型只有一个谱系：除经 module map §4 裁决保留的 JS 语义投影外，绑定值/运算结果统一到 `nop-core` 的 `Value`/`Dec`/错误模型；`nop-timeseries-query` 提升时必须统一到 `nop-eql` 的 `SqlDesc` 与 `nop-core` 的 `Value`。
- 后端矩阵要显式：纯算法 module 四后端（wasm/wasm-gc/js/native）通过；依赖 socket/TLS/async 的 `nop-graphql-exec`/`nop-postgres` 只在 native + classic wasm 上验证，wasm-gc/js 的离线面不得冒充实测。
- 验证真实：`moon test --target all` 的实际通过范围、命令与版本以 plan 记录为准；不得把示例级 live 测试或旧原型测试误报为新 module 的单测（module map §7）。
- 正文中文，代码/API/命令/关键字英文；计划引用现有难点方案，不另起一套契约。
- 实际发布（mooncakes.io、tag、凭据）是受保护区动作，需人工明确批准；本 roadmap 的勾选只到「发布就绪」。
- **审核与修复**：独立深度审核 → 按报告自动修复 → 独立开放式审核 → 按报告自动修复；报告冻结在 `docs/audits/`，findings 只归单一 carrier（本 roadmap WI / fixing plan / `docs/issues/`），复审回执写入 plan/receipt，不把进度抄回报告。
- **最终复盘与清理**：最后一个 WI 先把可复用的 MoonBit 设计模式/开发经验写入 owner docs 并完善总结，再做行为保持的代码清理；发现需行为变更的问题另立 WI/issue，不在清理中夹带。
- **Nop 兼容与对照测试**：对外兼容范围以 `docs/architecture/nop-compatibility-scope.md` 为准（REST/GraphQL/RPC 调用、加载的 DSL/模型/模板/配置文件、持久化与交换格式；不含 XNode 等内部类/方法 API）；有对外兼容声明的交付以固定版本 `nop-compat` 套件的全部适用 active cases 通过为验收（套件设计 `docs/architecture/nop-compat-suite.md`；使用/贡献/审核见 `docs/architecture/nop-compatibility-and-parity-testing.md`），Nop 参考侧生成输入/期望，端口只 verify。凡声明对外兼容面的 WI（HTTP/GraphQL/RPC、DSL/模型/配置、持久化与交换格式、声明的 CLI），其交付动作包含按 `docs/architecture/nop-compatibility-and-parity-testing.md` §3 向 `nop-compat` 套件贡献对应 active case（Nop 参考侧 record → 审核 → 端口只 verify），验收按该文档 §5 口径执行——不能以无 active case 视为通过（对偶义务：`docs/roadmaps/nop-compat-suite-roadmap.md` WI13 `deps` 含本 roadmap 对应 module WI）。
- **兼容验收边界（Nop Compatibility Roadmap Family）**：本 roadmap 已收口，交付 module 的对外兼容面验收由兼容家族 roadmap 承载——GraphQL/REST/RPC 入口与 HTTP 宿主归 `nop-api-compat-roadmap.md`，postgres/H2 驱动与真实建库面归 `nop-db-schema-compat-roadmap.md`，内置模型通道归 `nop-model-compat-roadmap.md`；`nop-mqtt-codec` 的 `protocol` 外部面已由 `nop-engine-compat-roadmap.md` WI9 承载；`nop-graphql-schema` SDL 面当前无 compat roadmap WI 承载（套件 `protocol` surface active cases 为 0），归属待 lead 裁决；本 roadmap 不新增兼容验收 WI。

## Deep Audit Record

- dispatch audit #audit-2026-12-27-wi22-open-audit-1-8d43c9be to wi22-auditor
- accepted #audit-2026-12-27-wi22-open-audit-1-8d43c9be findings=items: P2 3（O-1 graphql_schema 删除后三处现状句滞后——ISS-0005 系第三次复发 → carrier WI23 一并裁决现状句 guard 升格；O-2 plan Draft Review 结论行格式破坏解析第三次复发 → 本 plan 实例 coordinator 移行已修、模式级裁决归 WI23；O-3 publish.yml 无 check/test 步且 tag 无 main-CI-green 强制 → carrier WI23 二选一裁决：workflow 加 check 步或 §4.5 登记人工纪律）+ P3 2（O-4 CI runner 拉外部 pin 无 cache 假设未登记 → 建议注记 ISS-0042；O-5 后端计数 delta 分解全可归因，纯记录）；verdict pass（P0 0 / P1 0），报告冻结；WI22 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-27-0330-wi22-open-audit.md（wi22-auditor 冷启动独立开放式审计，≠ wi20-auditor，非本 roadmap 执行者）。门禁独立复跑 exit 0 且计数与 G-4 逐位一致（wasm 486 / js 449 / wasm-gc 443+4 / native 489+2）；65 包 × 后端计数 delta 分解全可归因（js−wasm 37 = module 面 21 + examples 面 16；wasm-gc−js −2；native−wasm +5）无隐藏覆盖缺口；WI20 F-1/F-2/F-3 抽查吻合。WI23 修复范围预判：三处现状句 + O-2 模式级裁决（guard 升格候选 check-script）+ O-3 二选一 + O-4 注记。
- dispatch audit #audit-2026-12-27-wi20-deep-audit-1-e77c30a2 to wi20-auditor
- accepted #audit-2026-12-27-wi20-deep-audit-1-e77c30a2 findings=items: P2 1（F-1 publish.yml 无 sync/pin 守门步 → carrier WI21）+ P3 2（F-2 `repository=""` 已裁决延迟现状记录，无新 carrier；F-3 plan receipt 解析格式，coordinator 已修并复验 exit 0）；verdict pass（P0 0 / P1 0），报告冻结；WI20 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-27-0240-wi20-deep-audit.md（wi20-auditor 冷启动独立深度审核，未复用 WI10/WI12/WI19 actor，非本 roadmap 执行者）。七面全绿：owner-doc 契约保真（10 module 元数据/布局/§3 依赖边逐边吻合）、值谱系单一（Value/Dec 仅 nop-core、SqlDesc 仅 nop-eql）、示例 import 全指发布面且零重复实现残留、门禁独立复跑计数与 G-4 逐位一致（wasm 486 / js 449 / wasm-gc 443+4 / native 489+2）且测试抽样非 tautology、后端矩阵两面一致（拒选实测）、发布基线语义吻合（LICENSE 11/11、CI 语义、dry-run 255 login-required 预期态）、ISS-0042/0043 open 前提实测成立。WI21 修复范围预判：publish.yml 一 workflow 步骤 + 复跑受影响验证。
- dispatch audit #audit-2026-12-26-wi10-stage1-deep-audit-1-decbd815 to audit-wi10-1
- accepted #audit-2026-12-26-wi10-stage1-deep-audit-1-decbd815 findings=items: minor 1 + nit 2（无 blocking）；P2 F-1 归既有 WI19 承接，无新增 WI / 无新增 issues 记录；WI10 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-26-2200-wi10-stage1-deep-audit.md（audit-wi10-1 冷启动独立审计，非本 roadmap 执行者）。结论 pass（P0 0 / P1 0 / P2 1 / P3 2）：owner-doc 契约保真、Value/error 单一谱系（`Value`/`Dec` 仅定义于 `nop-core/src/value`，eql/state-machine 经 `@vae` 绑定）、§3 依赖边与零 nop 依赖声明、CI 语义（garbled `--blocking`、package --list、tag 校验、凭据落盘）逐项实测吻合；验证真实——`moon clean` 后冷跑 `moon check --deny-warn`（exit 0）、`--target all`（exit 0）、`moon fmt --check`（exit 0）、`moon test --target all`（wasm 431/431、js 411/411、wasm-gc 405+4 unsupported、native 434+2 unsupported，与声明一致），六 module 逐包四后端全绿（core value 10+error 7、eql 13、delta 8、state-machine 11、mqtt 10、graphql-schema 20），测试抽样非 tautology；age-docs 三门 exit 0；CI YAML 解析通过。F-1（P2）：`moon test -p entropy-cloud/nop-core` module 前缀形态因包 id 不含 `src/` 未命中而退化为全 workspace 选择并报假失败——nop-core 逐 module 验证须用包级 `-p entropy-cloud/nop-core/value|error`，口径归 WI19 复核记录钉死。F-2/F-3 为 nit（`repository=""` 延迟项 owner doc 未注记；根 module 无 `source` 键属预期口径），纯记录。报告已冻结。
- dispatch review of #audit-2026-12-26-wi10-stage1-deep-audit-1-decbd815 disposition to review-wi11-1
- accepted #audit-2026-12-26-wi10-stage1-deep-audit-1-decbd815 disposition findings=items: 0（carrier 收口=0）：逐条核对 findings 与 carrier 唯一对应——F-1（P2）单一 live carrier WI19（未勾选，复核时钉死 nop-core 包级 `-p` 验证口径），F-2（P3）指针 WI19（顺手注记，非义务），F-3（P3）纯记录无 carrier（audit-execution 允许）；P0 0 / P1 0，无待修代码/测试缺陷，本次消费产出零修复 diff（F-1 修复即 WI19 复核动作本身，`-p` module 前缀行为属工具链行为且包级命令已在 receipt 登记，非现存代码缺陷）；无受保护区动作、无静默降级，复审通过，WI11 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-26-2200-wi10-stage1-deep-audit.md（review-wi11-1 冷启动 disposition 复审，非本 roadmap 执行者）；carrier 状态以本 roadmap WI19 未勾选勾选项为准，report 冻结不回写。
- dispatch audit #audit-2026-12-26-wi12-stage1-open-audit-1-open4a17 to audit-wi12-1
- accepted #audit-2026-12-26-wi12-stage1-open-audit-1-open4a17 findings=items: minor 4 + nit 1（无 blocking）；P2 G-1→新立 ISS-0041、G-2→既有 WI19（dry-run 前加 `moon work sync` + pin 一致性核对）、G-3→新立 ISS-0042、G-4→既有 WI19（钉死四后端基线计数），P3 G-5 纯记录无 carrier；无新增 WI 项；WI12 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-26-2230-wi12-stage1-open-audit.md（audit-wi12-1 冷启动独立开放式审计，≠ audit-wi10-1、非本 roadmap 执行者）。结论 pass（P0 0 / P1 0 / P2 4 / P3 1）：全量门禁独立复测绿且计数与 receipts 一致（check/fmt exit 0；`moon test --target all` wasm 431/431、js 411/411、wasm-gc 405+4、native 434+2；age-docs 三门 0；plan-status 8/8 exit 0）；六份 promotion「行为零差异」receipt 经 diff -r 独立证实；`moon.work` 成员排序非脆性（/tmp 乱序探针 exit 0）；plan `status: active` 为派生完成合法语法。G-1（P2）naming §8 现状行仍写 `[".", "modules/nop-core"]`/nop-core 空脚手架，滞后于 WI4–WI9 六次提升（ISS-0005 同型复发）→ ISS-0041。G-2（P2）/tmp 探针实证 nop-core bump 后 `moon check` 静默容忍 stale `@0.1.0` pin、仅手动 `moon work sync` 对齐，而 publish.yml 无 sync 步（naming §7「sync 先行」）→ WI19。G-3（P2）无 remote，两 workflow 从未真跑，首个真实 CI run 无验证 carrier → ISS-0042。G-4（P2）unsupported 测试计为通过且无基线断言，被测面静默缩小时门禁全绿 → WI19 钉死基线计数。报告已冻结。
- dispatch review of #audit-2026-12-26-wi12-stage1-open-audit-1-open4a17 disposition to review-wi13-1
- accepted #audit-2026-12-26-wi12-stage1-open-audit-1-open4a17 disposition findings=items: 0（carrier 收口=0 待修缺陷）：逐条核对 findings 与 carrier 状态——G-1（P2）单一 carrier ISS-0041 已 exited，修复独立证实：naming §8「本仓库现状」行已如实写 7 成员 workspace（`[".", "modules/nop-core", "modules/nop-eql", "modules/nop-delta", "modules/nop-state-machine", "modules/nop-mqtt-codec", "modules/nop-graphql-schema"]`，与 `cat moon.work` 逐项一致）、六 module 全部已提升（与 `ls modules/`、六个 `modules/*/moon.mod` 一致）、nop-core value 10 + error 7 测试口径吻合；G-2（P2）与 G-4（P2）live carrier 均为既有未勾选 WI19（sync 先行 + pin 一致性核对；四后端基线计数 wasm 431 / js 411 / wasm-gc 405+4 / native 434+2 已在报告 §3 冻结供对照）；G-3（P2）ISS-0042 保持 open 是正确状态（`git remote -v` 仍空，reopen trigger=remote 落地，不阻塞交付）；G-5（P3）纯记录无 carrier（audit-execution 允许）；stale 现状句 grep sweep（`待 WI`/`无 moon.work`/`空脚手架`/`未运行该脚本`）在 `docs/architecture/` 全零命中；age-docs 三门复跑 exit 0（references 165 docs / timeliness 64 docs / garbled --blocking 0 likely-garbled）；本次 disposition 产出零修复 diff（G-1 修复切片由协调方完成并独立证实，无待修代码/测试缺陷）；无受保护区动作、无静默降级，复审通过，WI13 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-26-2230-wi12-stage1-open-audit.md（review-wi13-1 冷启动 disposition 复审，非本 roadmap 执行者，≠ audit-wi12-1）；carrier 状态以 `docs/issues/ISS-0041-naming-current-state-stale.md`（exited）、`docs/issues/ISS-0042-first-ci-run-never-verified.md`（open）与本 roadmap WI19 未勾选项为准，report 冻结不回写；naming §8 修复证据见 `docs/architecture/nop-moonbit-naming-and-packaging.md` §8 末条本仓库现状行。
