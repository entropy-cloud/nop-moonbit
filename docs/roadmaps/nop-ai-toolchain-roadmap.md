---
audit-rounds: 0
---

# Nop AI、工具链与协议 Roadmap

> 目标：把模块地图 §6.7 的 6 个 module（`nop-ai`、`nop-jq`、`nop-code`、`nop-codec`、`nop-http`、`nop-duckdb`）落成正式 module，覆盖纯计算编解码/查询/索引与 AI 契约模型；网络传输、LLM HTTP、DuckDB 引擎等宿主能力不重做。
> 来源：用户 2026-12-25 指令；owner doc `docs/architecture/nop-moonbit-module-map.md` §6.7 与 `docs/architecture/nop-moonbit-naming-and-packaging.md`。
> 前置：`nop-first-batch` 的 workspace 基线（WI2）、`nop-core`（WI4）、`nop-xlang`（WI14）；`nop-kernel-runtime` 的 `nop-serialization`（WI1）、`nop-graph`（WI5）。下列 `deps:` 只写能力依赖；workspace 前置对每个 module 工作项都成立。

## Work Item Status

### M1 — 编解码、协议与查询

- [x] WI1 `nop-codec`：通用字节级编解码工具（长度前缀/varint/校验和等纯计算） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7; Evidence: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`, `docs/moonbit-guide/05-nop-platform/hosts-and-runtime.md`; Deliverable: `modules/nop-codec/`)
- [x] WI2 `nop-http`：HTTP 请求/响应协议模型与上传/断点续传协议语义（传输宿主 `moonback`/`async`） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7; Evidence: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`; Deliverable: `modules/nop-http/`; deps: nop-kernel-runtime WI1)
- [x] WI3 `nop-duckdb`：DuckDB 分析层可移植面（SQL 文本生成、CSV/Parquet 解析、结果集模型；引擎宿主） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7; Evidence: `docs/moonbit-guide/05-nop-platform/remaining-modules.md`; Deliverable: `modules/nop-duckdb/`; deps: nop-kernel-runtime WI1)
- [x] WI4 `nop-jq`：jq 查询引擎（纯计算） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7; Evidence: `docs/moonbit-guide/05-nop-platform/ai-and-tooling.md`; Deliverable: `modules/nop-jq/`; deps: nop-kernel-runtime WI1)

### M2 — 代码索引与 AI 契约

- [x] WI5 `nop-code`：多语言代码索引/执行流/图分析 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7; Evidence: `docs/moonbit-guide/05-nop-platform/ai-and-tooling.md`; Deliverable: `modules/nop-code/`; deps: nop-first-batch WI4, nop-kernel-runtime WI5)
- [x] WI6 `nop-ai`：AI gateway failover/渠道选择/流式切换策略、agent DSL、tool/MCP 契约、RAG 数据模型（LLM HTTP 属宿主） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7; Evidence: `docs/moonbit-guide/05-nop-platform/ai-and-tooling.md`, `docs/moonbit-guide/05-nop-platform/remaining-modules.md`; Deliverable: `modules/nop-ai/`; deps: nop-kernel-runtime WI1, nop-first-batch WI14)

### M3 — 集成、审核与修复

- [x] WI7 工具链竖切片集成示例：code 索引 → jq 转换 → ai 契约模型的离线链路 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7; Deliverable: `examples/nop-ai-toolchain/`; deps: WI1, WI2, WI3, WI4, WI5, WI6)
- [x] WI8 跨层依赖/契约一致性检查（实际 `moon.mod`/`moon.pkg` 边对账 module map §6），更新已验证状态 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6; Deliverable: 依赖对账与状态更新记录; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7)
- [x] WI9 独立深度审核：冷启动独立审计者（非本 roadmap 执行者）全量复核本 roadmap 交付的 6 个 module、工具链集成示例、测试与文档，检查协议/AI 契约保真、宿主边界、值/错误单一谱系、后端矩阵与证据口径；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI8)
- 2026-12-28：WI13 复盘与清理（wi13at-executor 冷启动执行 + wi13at-reverifier 兼任独立 plan reviewer/reverifier 双角色（DRR 在案，WI31 先例）+ wi13at-closure-auditor 独立收口审计 auditor≠reviewer 门成立，HEAD cc200498 零代码 diff）：Part A 经验提炼——guide 三增补（packages-and-build §8 裸 -p 前缀匹配陷阱/types-and-patterns §7 struct 遮蔽内建 Unit/java-to-moonbit §3 纯逻辑+时钟与传输端口注入模式）+ WI8 四处 README 披露收敛单点引用 + 三份 survey guide 交付指针；no-new-lesson 裁决（一事实一面）；Part B 清理候选消费——3 族全跨包私有重复零同包归宿 → 零代码 diff 裁决（hex_val Result-vs-Bool 语义分歧禁合并/sorted_keys 比较器异构/bytes_eq 测试私有 pub 化超授权；uses≥2 验证）；门禁 moon clean 重建复跑逐位合基线（1200/1157+4/1163/1203+2、check-test-counts exit 0、示例 383×4）；snapshot 8b17a7bd 复现恒等；交付 f927393（payload 8b17a7bd…）。**nop-ai-toolchain roadmap 13/13 全部完成。**


- 2026-12-28：WI9 最终深度审核（wi9at-deep-auditor 冷启动独立，非本 roadmap 执行者/前审者、非 lead、非前 roadmap 审计者，HEAD 7d9344f；报告 docs/audits/2026/2026-12-28-2000-wi9-ai-toolchain-final-deep-audit.md）findings=items: P2 1 + P3 1（F-1 module map §6.7 nop-codec 行状态列未随交付同步——缺已提升段与 13 测试计数 → WI10；F-2 roadmap Current Baseline 现时态叙述与已交付态矛盾（WI27 F-3 同族新实例）→ WI10）；verdict pass-with-findings（P0 0 / P1 0）；门禁独立实跑全绿逐位合基线（check/check-all/fmt/test-all wasm 1200、wasm-gc 1157+4、js 1163、native 1203+2；示例成员级 383×4；age-docs 三检 exit 0；7 plan plan-status 全 exit 0）；契约保真抽查全部在案（http 头常量逐字/续传决策表、ai 分类矩阵+三态熔断+窗口、jq 13 锚向量+全序、duckdb 8 信封形、code ECall 回填、codec 向量）；双 pin ancestor 实测 OK（ISS-0045 口径成立，本 roadmap 无 unpinned 复发）；宿主边界/值错误单一谱系成立。报告冻结。
- 2026-12-28：WI10 修复（lead 消费 WI9 报告 2 findings，两轮复审）：F-1——§6.7 nop-codec 行提升段+13 测试计数落地（常量名顺手补全 UNDETERMINED_LENGTH/CORRUPTED_FRAME）；F-2——roadmap 立项时点限定+现时态括注（L50/L54 首轮合格；复审 #re-review-wi10at-1-f48c45f8 初判 corrections ×1 抓获 L52 依赖句未限定——grep-verify 后补 WI2/WI3/WI6 裁决括注）；ISS-0048 追记第二实例（nop-ai-toolchain 嵌套示例）。终审 pass（同 token f48c45f8，F-1/F-2 全结清无保留）。受影响门禁复跑 exit 0（doc 三检）。WI13 候选：WI8 报告建议的 4 处 README 披露收敛（非阻塞）。
- 2026-12-28：WI8 依赖对账（wi8-recon-auditor 冷启动独立，非本 roadmap 任一 WI 执行者/前审者、非 lead；报告 docs/audits/2026/2026-12-28-1900-wi8-ai-toolchain-deps-reconciliation.md）7 面（6 module + examples/nop-ai-toolchain）moon.mod×moon.pkg×@alias 使用机械对账：✅5 / ⚠️1；边级偏差 1 = nop-codec→core 声明未消费且规划行「—」漏记（报告冻结）；已裁决标注行 4（http/duckdb/code/ai）+ jq 双边实消费三方一致复核在位；示例 7 声明边全实消费、嵌套 workspace 同形先例；WI26 deps 列口径规则行对新行全部适用，README 披露收敛 4 处建议留后续文档轮。WI18 应用：§6.7 nop-codec deps 列行编辑（—→声明未消费预留边）落地；复审 3f7a9c21 pass（paste-ready 逐字一致、单行替换确认），WI8 载体结清。
- [x] WI10 按深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI9)
- [x] WI11 独立开放式审核：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI10)
- [x] WI12 按开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI11)

### M4 — 经验沉淀与代码清理

- [x] WI13 复盘 MoonBit 设计模式与开发经验并清理代码：提炼本 roadmap 开发/审核中可复用的 MoonBit 设计模式、语言陷阱与工程经验，去重后按 owner 路由写入 `docs/lessons/` 与 `docs/moonbit-guide/` 对应主题（必要时 `docs/architecture/moonbit-dev-guide.md`）；待总结评审完善后，再按 `docs/skills/common/code-refactor-discovery-prompt.md` → `docs/skills/common/code-refactor-prompt.md` 做一次行为保持的代码清理（死代码/重复/命名/边界/测试），复跑全量验证与适用的发布门禁，记录 roadmap 完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI12)

## Framework / Platform Reuse

- **MoonBit 工具链**：`moon check --deny-warn`、`moon test --target all`、`moon fmt --check`；四后端矩阵做默认验证口径。
- **已验证内核**：首批 `nop-core`/`nop-xlang`，`nop-kernel-runtime` 的 `nop-serialization`/`nop-graph`；不重造 `Value`、表达式、序列化与图算法。
- **宿主生态**：HTTP 传输用 `moonback`/`moonbitlang/async`/`postgres.mbt` 等既有件；LLM 调用、DuckDB 引擎、文件系统、网络均为宿主，不立 `nop-*` module（module map §6.8）。
- **Research 基线**：`docs/moonbit-guide/05-nop-platform/ai-and-tooling.md`、`network-and-protocols.md`、`hosts-and-runtime.md`、`remaining-modules.md`。
- **审核与清理方法**：`docs/age-guides/audit-execution.md`、`docs/skills/common/open-ended-audit-prompt.md`、`docs/skills/common/code-refactor-discovery-prompt.md`、`docs/skills/common/code-refactor-prompt.md`、`docs/age-guides/lesson-writing.md`。
- **AGE 工作流**：roadmap → plan → 独立评审/执行/闭环审计 → checkbox 更新。

## Current Baseline

- module map §6.7 的 6 个 module 在本 roadmap 立项时点仅有「盘点」级依据（survey 文档与 Java 源证据已有），**当时尚无方案、原型或实现**（现时态：6 module 已全部交付正式实现——WI10 订正时态）；立项时规划名与规划依赖均为 `[U]`。
- 本 roadmap 依赖首批/kernel 前置交付（`nop-core`、`nop-xlang`、`nop-serialization`、`nop-graph`）；在这些契约可用前，仅纯标准库可做的探索先行，不改变依赖顺序。
- `nop-codec` 立项评估为无 nop 依赖（实际交付含 nop-core 声明未消费预留边——WI8 对账订正）；`nop-http`/`nop-duckdb`/`nop-jq`/`nop-ai` 立项评估依赖 `nop-serialization`、`nop-ai` 还依赖 `nop-xlang`（现时态：经 WI2/WI3/WI6 偏差裁决分别落 http→codec、duckdb→core、ai→core，jq 的 serialization 为实消费——WI10 订正），`nop-code` 依赖 `nop-graph`。
- 生态边界：protocol 编解码首批只覆盖 `nop-mqtt-codec`；Modbus/OPC-UA/CoAP 等未立项，不在此期间默默扩 scope。
- 仓库在本 roadmap 立项时点尚无 `moon.work`/`modules/` 布局（该前置由 `nop-first-batch` WI2 建立；现时态：moon.work 33 members + 全部 module 已交付——WI10 订正时态）。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 编解码、协议与查询"] --> M3["M3 集成、审核与修复"]
  M2["M2 代码索引与 AI 契约"] --> M3
  M3 --> M4["M4 经验沉淀与代码清理"]
```

## Cross-Cutting

- **宿主边界**：网络传输、LLM HTTP、DuckDB 引擎、文件系统等不做 MoonBit 重写；本 roadmap 只交付可移植协议/模型/纯计算面，宿主契约在 module doc 写清。
- **值与错误单一谱系**：一律使用 `nop-core` 的 `Value`/`Dec`/错误模型；`nop-ai` 的表达式接 `nop-xlang`，不另建值模型。
- **证据先于推断**：AI gateway/agent DSL/RAG 等语义按 Java 源与 survey 文档确认，不从名字发明；差异登记在 owner doc。
- **后端矩阵**：纯算法 module 四后端可验；涉及宿主 I/O 的示例只在 native + classic wasm 上验证，离线面与 live 面分开报告。
- **规划名先验证**：plan 若需改 module 名/依赖，先更新 module map 并说明证据，再同步 roadmap `deps`。
- 正文中文，代码/API/命令/关键字英文。
- **审核与修复**：独立深度审核 → 按报告自动修复 → 独立开放式审核 → 按报告自动修复；报告冻结在 `docs/audits/`，findings 只归单一 carrier（本 roadmap WI / fixing plan / `docs/issues/`），复审回执写入 plan/receipt，不把进度抄回报告。
- **最终复盘与清理**：最后一个 WI 先把可复用的 MoonBit 设计模式/开发经验写入 owner docs 并完善总结，再做行为保持的代码清理；发现需行为变更的问题另立 WI/issue，不在清理中夹带。
- **Nop 兼容与对照测试**：对外兼容范围以 `docs/architecture/nop-compatibility-scope.md` 为准（REST/GraphQL/RPC 调用、加载的 DSL/模型/模板/配置文件、持久化与交换格式；不含 XNode 等内部类/方法 API）；有对外兼容声明的交付以固定版本 `nop-compat` 套件的全部适用 active cases 通过为验收（套件设计 `docs/architecture/nop-compat-suite.md`；使用/贡献/审核见 `docs/architecture/nop-compatibility-and-parity-testing.md`），Nop 参考侧生成输入/期望，端口只 verify；内部单测不要求 Nop 对照、不能冒充通过。
- **兼容验收边界（Nop Compatibility Roadmap Family）**：本 roadmap 已收口，交付的 6 个 module（`nop-ai`/`nop-jq`/`nop-code`/`nop-codec`/`nop-http`/`nop-duckdb`）的对外兼容面当前无任何 `nop-*-compat-roadmap.md` WI 承载（套件 `protocol`/`format` surface active cases 为 0；AI gateway/MCP/RAG 契约、jq、duckdb SQL 文本生成、续传协议语义、帧编解码按 `docs/architecture/nop-compatibility-scope.md` §2 仅在 owner doc 声明为兼容面时进入范围）；是否为其立项承载面由 lead/用户显式裁决，本 roadmap 不在此期间默默扩 scope，也不新增兼容验收 WI。

## Deep Audit Record

索引（各审核记录全文见对应 WI 条目下回执行；此处为单一索引面）：

- WI8 依赖对账（wi8-recon-auditor）→ 报告 docs/audits/2026/2026-12-28-1900-wi8-ai-toolchain-deps-reconciliation.md（✅5/⚠️1，nop-codec 行标记落地，复审 3f7a9c21）
- WI9 最终深度审核（wi9at-deep-auditor）→ 报告 docs/audits/2026/2026-12-28-2000-wi9-ai-toolchain-final-deep-audit.md（P2 1 + P3 1，WI10 修毕两轮复审 f48c45f8 终审 pass）
- WI11 最终开放式审核（wi11at-open-auditor）→ 报告 docs/audits/2026/2026-12-28-2100-wi11-ai-toolchain-final-open-audit.md（P2 3 + P3 2，findings=items → WI12 修 + WI13 消费）

- 2026-12-28：WI12 修复（lead 消费 WI11 报告 5 findings）：F-1——ISS-0044 孤片文件（同 ID 双文件，「一事实一面」违例元实例）并回主文件+孤片删除（追记 3/4 检索指引在案）；F-2——Deep Audit Record 索引面填充（WI30 先例，(empty) 消除，3 份报告+复审 token 在案）；F-4——ISS-0049 落地（check-test-counts 零 gate 覆盖+默认基线过时；CI 接入留 issue 载体）；F-3/F-5 → WI13 消费（3 族跨包重复：hex/base64 族、sorted_keys×2、bytes_of/bytes_eq×4——WI31 zero-diff+登记先例预裁决；2 条 lesson 候选：裸 -p 前缀匹配陷阱、struct 遮蔽内建 Unit）。受影响门禁复跑 exit 0（doc 三检——孤片删除触发 git add -A 暂存后恢复，与 gate 自身提示一致）。复审（两轮）：#reverify-wi11at-open-auditor-1-a93d4c27 初判 corrections ×1——F-2 索引落点错位（落 M3 Work Item Status 而非 Deep Audit Record 节内，且首轮移位产生双实例——ISS-0044 家族落点/静默缺陷同族）抓获；第二轮终审 pass #reverify-wi11at-open-auditor-1-a93d4c27——索引块唯一实例落 ## Deep Audit Record 节内（L83/L85 grep 验证）、token 占位替换、F-1/F-3/F-4/F-5 维持 pass，5 findings 全结清，WI12 载体关闭。
