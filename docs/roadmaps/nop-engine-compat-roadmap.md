---
audit-rounds: 0
---

# Nop 业务引擎与交换格式兼容 Roadmap

> 目标：在 `nop-engines-formats` 交付的引擎/格式 module 之上补齐外部 DSL 模型/输入文件到可观察结果、状态变化与交换格式字节的兼容契约，使固定版本 `nop-compat` 套件对应 active cases 通过。
> 来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）。
> Owner docs：`docs/architecture/nop-compatibility-scope.md` §4.2/§4.3、`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`。
> 前置：`nop-engines-formats` 交付的引擎/格式 module（rule/wf/task/job/batch/retry/tcc/sys/dyn/metadata/stream/datav/file/credential/record/record-netty/excel/ooxml/pdf/svg/markdown-ext/report）与 `nop-kernel-runtime` 的 xlang/xpl；`nop-parity-acceptance` WI1–WI3；`nop-first-batch` WI8（`nop-mqtt-codec`，仅协议面 WI9 使用）。下列 `deps:` 只写额外能力依赖。
> 执行：计划隔离于 `docs/plans/nop-engine-compat/`。

## Work Item Status

### M1 — 业务引擎 DSL 与运行语义

- [x] WI1 规则引擎外部兼容（内置 rule 模型与决策树/决策矩阵 DSL、Excel 规则源、谓词三层降级（自动比较/运算符简写/完整 XLang）与输出表达式、first-match/multi-match/`ALWAYS_TRUE`/`-` 空条件兜底、聚合/权重/缺格/NULL_ACTION 语义、`beforeExecute`/`afterExecute` XPL 钩子、`ruleName`+`ruleVersion` 复合键与执行日志可观察面） (Owner: `docs/moonbit-guide/05-nop-platform/rule-engine.md`; Deliverable: rule 兼容证据 + 模型加载/求值契约扩展; deps: nop-engines-formats WI1, nop-parity-acceptance WI1)
- [x] WI2 工作流引擎外部兼容（内置 `xwf` 模型、step/transition/action/assignment、14 态生命周期与状态历史/待办工作项可观察状态、`WfExecGroupType` 五组型会签/并签/串签/加签/投票双阈值/驳回/抄送/子流程/信号/超时升级、backoff 源形公式、`(stepId,actor,action)` 幂等键与终态守卫、持久化/扫描/条带锁宿主边界） (Owner: `docs/moonbit-guide/05-nop-platform/workflow-engine.md`; Deliverable: wf 兼容证据 + 模型求值契约扩展; deps: nop-engines-formats WI2, nop-parity-acceptance WI1)
- [x] WI3 任务/调度/批处理/重试/TCC 外部兼容（DAG 编排/三通道/choose/if/selector、cron/calendar/trigger/once、分片/checkpoint/断点续传/fencing、重试/退避/deadline、TCC 16 状态/补偿/聚合/幂等） (Owner: `docs/moonbit-guide/05-nop-platform/remaining-modules.md`; Deliverable: task/job/batch/retry/tcc 兼容证据; deps: nop-engines-formats WI3, nop-engines-formats WI4, nop-engines-formats WI5, nop-engines-formats WI6, nop-engines-formats WI7, nop-parity-acceptance WI1)
- [x] WI4 流处理与 CEP 外部兼容（内置 stream 模型/stream XML/流 SQL、GraphIR/算子/normalize/canonical JSON 与指纹、窗口/聚合算子语义、CEP 模式/NFA/SharedBuffer 投影、状态与计时器、checkpoint/恢复边界（含 owner doc 能力边界：CEP×RocksDB 不可用、`SKIP_GAP` 限制）、连接器宿主边界） (Owner: `docs/moonbit-guide/05-nop-platform/stream-engine.md`; Deliverable: stream 兼容证据 + 宿主边界声明; deps: nop-engines-formats WI15, nop-parity-acceptance WI1)
- [x] WI5 平台数据引擎外部兼容（nop-sys 序列/字典/i18n/Maker-Checker 审批状态/锁、nop-dyn 动态表单/实体、nop-metadata 语义/血缘/质量、nop-datav Dashboard/Screen/AlertRule/ReportTask 配置与快照模型、nop-file 元数据、nop-credential 凭证/授权判定与 OAuth 流程宿主边界） (Owner: `docs/moonbit-guide/05-nop-platform/remaining-modules.md`; Deliverable: 平台数据引擎兼容证据 + 宿主降级声明; deps: nop-engines-formats WI12, nop-engines-formats WI13, nop-engines-formats WI14, nop-engines-formats WI16, nop-engines-formats WI17, nop-engines-formats WI18, nop-parity-acceptance WI1)

### M2 — 交换格式、报表竖切片与协议面

- [x] WI6 record/record-mapping 与通用数据交换兼容（`when`/`mandatory`/`schema`/`optional`/`ignoreWhenEmpty`/`varName`/嵌套 `mapping`/`itemMapping`/`itemFilterExpr`/`flattenFrom`/`flattenTo`/`patternField`/反向映射；JSON/XML/YAML/MessageBean/DTO/Jackson 多态与默认值/未知字段/往返规则） (Owner: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: record-mapping 交换兼容证据 + 格式契约扩展; deps: nop-engines-formats WI23, nop-kernel-runtime WI1, nop-parity-acceptance WI1)
- [x] WI7 Excel/OOXML 文档格式外部契约兼容（设计见 docs/architecture/nop-compatibility-work-slicing.md §4.1） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §4.1; Deliverable: Excel/OOXML 文档格式兼容证据 + 可复用夹具; deps: nop-engines-formats WI25, nop-engines-formats WI26, nop-parity-acceptance WI1)
- [x] WI8 报表模型与引擎-格式集成竖切片兼容（report 模型/表达式/布局与 Excel/PDF/DOCX 输出契约；rule→record→excel/PDF 等端到端输入文件到产物/状态的可观察结果） (Owner: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: 报表/竖切片兼容证据与报告; deps: WI1, WI6, WI7, WI15, WI16, nop-engines-formats WI30)
- [x] WI15 PDF/SVG/Markdown 与缺失 module 边界（设计见 docs/architecture/nop-compatibility-work-slicing.md §4.2） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §4.2; Deliverable: PDF/SVG/Markdown 兼容证据 + Word 文档模型/mermaid/converter/tablesaw 边界登记; deps: nop-engines-formats WI27, nop-engines-formats WI28, nop-engines-formats WI29, nop-parity-acceptance WI1)
- [x] WI16 二进制 record 编解码与格式转换（设计见 docs/architecture/nop-compatibility-work-slicing.md §4.3） (Owner: `docs/architecture/nop-compatibility-work-slicing.md` §4.3; Deliverable: 二进制 record 编解码与格式转换兼容证据; deps: nop-engines-formats WI24, nop-parity-acceptance WI1)

### M3 — 审核与修复

- [x] WI9 MQTT 等协议字节面外部兼容（`nop-mqtt-codec` MQTT v3.1.1 帧编解码/PUBLISH 负载校验/topic 合法性与匹配/订阅 ACL 投影的 `protocol` surface driver 契约消费；字节级 record→verify 对照、帧边界/错误帧拒绝语义与网络传输宿主边界声明；补齐 `nop-first-batch` 收口登记的「protocol 面无 compat WI 承载」缺口） (Owner: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`; Deliverable: protocol 协议字节兼容证据 + 宿主边界声明; deps: nop-first-batch WI8, nop-parity-acceptance WI6)
- [x] WI10 独立深度审核（业务引擎/数据引擎/交换格式/协议面/报表竖切片交付）：冷启动独立审计者复核 DSL 求值语义、宿主/可移植边界、字节与状态断言真实性与后端矩阵；报告落 `docs/audits/{year}/`，回执记入 `## Open Audit Record

- dispatch audit #audit-20261230-wi12-open-1-3e8f5b20 to eng-wi12-open-auditor
- 2026-12-30：开放式审核共识 passes open-ended audit #audit-20261230-wi12-open-1-3e8f5b20
  （冷启动对抗式审计 eng-wi12-open-auditor，身份排除全前序 actor；报告 docs/audits/2026/2026-12-30-2245-engine-compat-open-audit.md。零 P0/P1，4 findings 全部 carrier=WI13：F-1 P2 §9 LV 解码侧长度拒绝行漂移（wire len 静默接受/NoEnoughData，夹具锚 encode 侧检查——可重放探针在案）；F-2 P2 WI15 勘误未回写权威面（§7 两处+note 仍 22 main java，实 21——one-fact-one-surface 违反，WI10 知情未落 carrier）；F-3 P3 D-10 Int64 投影弱声明（实为前导零修剪+长度+逐位 BigInteger-exact）；F-4 P3 module map/§9 测试计数快照措辞歧义。对抗对账通过：宿主冒充零命中（quirk/转置/自然序/五缺失 module 计数/POI 13 复放全中）、桥面披露一致、链一致、RAW 探针全在树。门禁实跑零漂移。lead 注：F-2 模式两度出现——「勘误必须回写权威面」lesson 化候选，归 WI14 复盘。）

- dispatch audit #audit-20261230-wi10-deep-1-9d41e2c7 to eng-wi10-deep-auditor
- 2026-12-30：深度审核共识 passes deep audit #audit-20261230-wi10-deep-1-9d41e2c7
  （冷启动独立审计 eng-wi10-deep-auditor，身份排除全前序 actor；报告 docs/audits/2026/2026-12-30-2158-engine-compat-deep-audit.md。零 P0/P1；findings：F-1 P2 探针 RAW 锚未指明 checkout（→WI11 修复）、F-2 P3 format note 分隔符 cosmetic（→WI11）、F-3 P2 Nop 侧跨工作流污迹归属——**lead 裁决（2026-12-30）**：160 个 modified 文件全为 ai-dev/* trace/docs 族（plan 2721 trace replay、r21/r24 evidence），migration.xdef/nop-vfs-index.txt 经 git diff 实测**内容零变更**（仅 mtime 漂移）；engine-compat 探针产物全部 confined 于 gitignored _tmp/wi*-probe/——归属=既有跨工作流（非本 roadmap），无需 issue/回退，WI11 以勘误注记承载。审计者独立重算逐族字节/状态断言全中（MQTT framing/varint 四界、codec 截断/f64 偏移、SVG 矩阵/computeArc、PDF pageOffset、Excel serial 60 与 1904 窗口、markdown 谓词、report e2e 产物）；后端矩阵本机实跑与 WI9 回执逐位一致零漂移；suite 镜像 0 commit 纪律成立。）`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI8, WI9, WI15, WI16)
- [x] WI11 按深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)
- [x] WI12 独立开放式审核：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对抗式审查隐藏语义漂移、宿主冒充与弱证明；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI11)
- [x] WI13 按开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI12)

### M4 — 经验沉淀与代码清理

- [x] WI14 复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI13)

## Framework / Platform Reuse

- `nop-engines-formats` 的全部引擎/格式 module 与四后端测试基线（不重复 module 交付 WI；本 roadmap 只承接外部兼容契约与验收）。
- `nop-kernel-runtime` 的 `nop-xdefs`/`nop-xpl`/`nop-vfs`/`nop-serialization`/`nop-pdf` 依赖链；`nop-data-service` 的 `nop-dao`（tcc 等）。
- Nop 上游固定 pin 只读模型/文档/测试作为语义 oracle；`nop-compat` 套件/报告格式与 Nop 参考 record 流程。
- MoonBit 工具链与既有文档门禁脚本；不新增对 Nop Java 运行时的发布依赖。

## Current Baseline

- `nop-engines-formats` 正在按 37 个 WI 交付 22 个 module 与集成示例；其中 rule/wf/task/job/batch/retry/tcc 已落地，其余平台引擎与格式/报表尚在推进。
- `nop-compat` 套件 v1.0.0 中 format/protocol surface 无 active cases，引擎面尚无专门 surface；既有 220 cases 不覆盖这些引擎外部语义。
- 协议面缺口已登记：`nop-first-batch` 收口记录「`nop-mqtt-codec` 的 `protocol` 外部面无 compat roadmap WI 承载」，由本 roadmap WI9 补位；其 active cases 依赖 `nop-parity-acceptance` WI6 的 Nop 侧扩容。
- Word 文档模型（`nop-office-model`/`nop-office-doc-model`）、`nop-mermaid`/`nop-converter`/`nop-tablesaw` 未列入 `nop-engines-formats` 交付清单（§6.6 亦未立项），其外部契约按 WI15 的显式降级/拒绝口径处理。
- `support-matrix.json` 各 surface 仍 `not-run(missing-capability)`；内部 module 单测与 examples 不能替代 Nop 兼容证据。
- 兼容范围与验收口径以 `docs/architecture/nop-compatibility-scope.md` §4.2/§4.3/§7 为准；`nop-compat/suite/` 只读镜像不得修改。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 业务引擎 DSL 与运行语义"] --> M2["M2 交换格式与报表/竖切片"]
  M2 --> M3["M3 审核与修复"]
  M3 --> M4["M4 经验沉淀与代码清理"]
```

## Cross-Cutting

- **外部边界限定**：只测 DSL/模型/配置文件输入、状态变化与跨进程/交换字节；不测内部 AST/XNode 方法、内部类结构或宿主框架实现。
- **宿主边界显式**：引擎的网络/存储/定时/渲染/传输宿主能力（wf 条带锁/DB 乐观锁、stream runtime/checkpoint/connector、MQTT 网络传输、OAuth 流程/存储等）按 owner doc 登记 `host-unavailable` 或 `missing-capability`，不得冒充通过。
- **套件单向 oracle**：`nop-compat/suite/` 固定只读；扩容与换钉由 `nop-parity-acceptance` 承载并经 Nop 侧流程。
- **证据等级**：沿用 `[V]/[S]/[U]`；模型/语义以固定 pin 的只读源码/文档/record 为依据。
- **审核与修复**：独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复；findings 单一 carrier。
- **完成收口**：最后 WI 先沉淀经验再做行为保持清理；需行为变更的问题另立 WI/issue。

## Open Audit Record

- dispatch audit #audit-20261230-wi12-open-1-3e8f5b20 to eng-wi12-open-auditor
- 2026-12-30：开放式审核共识 passes open-ended audit #audit-20261230-wi12-open-1-3e8f5b20
  （冷启动对抗式审计 eng-wi12-open-auditor，身份排除全前序 actor；报告 docs/audits/2026/2026-12-30-2245-engine-compat-open-audit.md。零 P0/P1，4 findings 全部 carrier=WI13：F-1 P2 §9 LV 解码侧长度拒绝行漂移（wire len 静默接受/NoEnoughData，夹具锚 encode 侧检查——可重放探针在案）；F-2 P2 WI15 勘误未回写权威面（§7 两处+note 仍 22 main java，实 21——one-fact-one-surface 违反，WI10 知情未落 carrier）；F-3 P3 D-10 Int64 投影弱声明（实为前导零修剪+长度+逐位 BigInteger-exact）；F-4 P3 module map/§9 测试计数快照措辞歧义。对抗对账通过：宿主冒充零命中（quirk/转置/自然序/五缺失 module 计数/POI 13 复放全中）、桥面披露一致、链一致、RAW 探针全在树。门禁实跑零漂移。lead 注：F-2 模式两度出现——「勘误必须回写权威面」lesson 化候选，归 WI14 复盘。）

- dispatch audit #audit-20261230-wi10-deep-1-9d41e2c7 to eng-wi10-deep-auditor
- 2026-12-30：深度审核共识 passes deep audit #audit-20261230-wi10-deep-1-9d41e2c7
  （冷启动独立审计 eng-wi10-deep-auditor，身份排除全前序 actor；报告 docs/audits/2026/2026-12-30-2158-engine-compat-deep-audit.md。零 P0/P1；findings：F-1 P2 探针 RAW 锚未指明 checkout（→WI11 修复）、F-2 P3 format note 分隔符 cosmetic（→WI11）、F-3 P2 Nop 侧跨工作流污迹归属——**lead 裁决（2026-12-30）**：160 个 modified 文件全为 ai-dev/* trace/docs 族（plan 2721 trace replay、r21/r24 evidence），migration.xdef/nop-vfs-index.txt 经 git diff 实测**内容零变更**（仅 mtime 漂移）；engine-compat 探针产物全部 confined 于 gitignored _tmp/wi*-probe/——归属=既有跨工作流（非本 roadmap），无需 issue/回退，WI11 以勘误注记承载。审计者独立重算逐族字节/状态断言全中（MQTT framing/varint 四界、codec 截断/f64 偏移、SVG 矩阵/computeArc、PDF pageOffset、Excel serial 60 与 1904 窗口、markdown 谓词、report e2e 产物）；后端矩阵本机实跑与 WI9 回执逐位一致零漂移；suite 镜像 0 commit 纪律成立。）
