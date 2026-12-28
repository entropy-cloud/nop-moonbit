---
audit-rounds: 0
---

# Nop 业务引擎与文档格式 Roadmap

> 目标：把模块地图 §6.5 的 15 个业务/可复用引擎 module 与 §6.6 的 7 个文档/格式 module 落成正式 module；优先离线、四后端可验的确定性引擎与格式内核，报表等组合能力排在依赖之后。
> 来源：用户 2026-12-25 指令；owner doc `docs/architecture/nop-moonbit-module-map.md` §6.5–§6.6 与 `docs/architecture/nop-moonbit-naming-and-packaging.md`。
> 前置：`nop-first-batch` 的 workspace 基线（WI2）、`nop-core`（WI4）、`nop-eql`（WI5）、`nop-state-machine`（WI7）、`nop-xlang`（WI14）；`nop-kernel-runtime` 的 `nop-serialization`（WI1）、`nop-xdefs`（WI13）、`nop-ioc`（WI21）；`nop-data-service` 的 `nop-dao`（WI1）。下列 `deps:` 只写能力依赖；workspace 前置对每个 module 工作项都成立。

## Work Item Status

### M1 — 规则、流程与任务引擎

- [x] WI1 `nop-rule`：决策树/决策矩阵确定性映射引擎、多输出与聚合 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/rule-engine.md`; Deliverable: `modules/nop-rule/`; deps: nop-first-batch WI14)
- [x] WI2 `nop-wf`：工作流/审批（会签/加签/投票/子流程/超时升级/状态生命周期） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/workflow-engine.md`; Deliverable: `modules/nop-wf/`; deps: nop-first-batch WI7, nop-first-batch WI14)
- [x] WI3 `nop-task`：任务编排（DAG/状态机） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-task/`; deps: nop-first-batch WI7)
- [x] WI4 `nop-job`：定时任务调度（cron/依赖/选主边界） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-job/`; deps: nop-kernel-runtime WI21)
- [x] WI5 `nop-batch`：批处理分片/checkpoint/断点续传 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-batch/`; deps: nop-first-batch WI7)
- [x] WI6 `nop-retry`：重试策略/退避算法 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-retry/`; deps: nop-first-batch WI4)
- [x] WI7 `nop-tcc`：TCC 分布式事务/补偿状态机 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-tcc/`; deps: nop-first-batch WI7, nop-data-service WI1)

### M2 — 阶段审核与修复（规则、流程与任务引擎）

- [x] WI8 独立深度审核（阶段 1：M1 的 7 个引擎 module）：冷启动独立审计者（非本 roadmap 执行者）复核 `nop-rule`/`nop-wf`/`nop-task`/`nop-job`/`nop-batch`/`nop-retry`/`nop-tcc`，检查 Nop 引擎语义保真、宿主边界、状态机/表达式契约、测试/验证真实性与四后端矩阵；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段深度审核报告与 findings 清单; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7)
| 2026-12-29 | WI35 | nef35-open-auditor（冷启动独立；非 nef33/nef34/nef1-nef32/其它 roadmap 审计者/lead） | 0940e7c | passes open-ended audit — P2 ×1（F-1 datav 指数 Int32 回绕静默错值 1e±2147483648→1.0 探针实测（WI34 esign 修复引入第二回绕面），证伪 README 行②全称断言——README-claim-falsified 族第 4 次，carrier WI36+边界/负例测试+饱和 vs fail-loud 裁决）、P3 ×2（F-2 examples/nop-report 第 4 个嵌套零 CI 实例→ISS-0048 追记；F-3 嵌套 143×4 成员变更无强制复跑+check-test-counts 死默认基线→WI37）；对抗检查全过（3 plan 证伪采样对账/硬行④无悬挂 carrier/近 12 commit 零 compat 污染/lesson 候选+1：分歧表全称句需逐分支实证）；门禁实跑全绿（1829/1790=1786+4/1792/1834=1832+2、nested 143×4）· docs/audits/2026/2026-12-29-0500-wi35-engines-formats-final-open-audit.md |

| 2026-12-29 | WI21 | nef21-open-auditor（冷启动独立；非 nef19/nef1-nef18/其它 roadmap 审计者/lead） | d68f986 | needs revision — P1 ×1（F-1 WI20 回执「F-3→datav 降级表登记注记」未落地，d68f986 零 datav README 触碰、grep NaN 零命中，carrier WI22+回执勘误）、P2 ×3（F-2 credential W11 创建路径归属裁定切宿主矛盾+错误闭面缺 ADMIN_REQUIRED/OWNER_NOT_ALLOWED 两码；F-3 datav JSON 解析器代理对不合并/指数 Int32 溢出可挂起/接受非法 JSON 未登记未测试；F-4 WI31 checklist 硬行只存散文无载体）、P3 ×1（F-5 nop-sys map 行缺 WI12 收尾标记=lesson-11 族第四实例）；跨会话污染零（13 commit 触碰面全对账）；门禁实跑全绿 1672/1633=1629+4/1635/1677=1675+2 · docs/audits/2026/2026-12-29-0200-wi21-engines-formats-stage2-open-audit.md |
| 2026-12-29 | WI22 | lead（消费 WI21 报告；复审归 nef21-open-auditor） | 工作树 | F-1 落地：datav 降级表补 NaN fail-silent 登记行（WI20 回执不实——勘误在案）+JSON 解析器三分歧接受面登记（代理对/Int32 指数回绕理论挂起面/前导零与裸控制字符——ISS-0053 族新实例登记）；F-2 落地：credential README 明示裁切行（ADMIN_REQUIRED/OWNER_NOT_ALLOWED 两码未入闭面+W11 创建路径归属强制切宿主编排+零生产者原因——「闭面」表述勘误）；F-4 落地：WI31 文本写入复盘 checklist 硬行四条+carry-over 候选合并裁决面；F-5 落地：nop-sys 行补 WI12 收尾标记（lesson-11 族第四实例闭合）；受影响门禁复跑 exit 0（doc 三检）。复审 pass #nef21-rr-3f9c2e7a @af2dd91（HEAD 直验零修正；非阻塞 P3 ×3 修正落地：map L189 补收尾 |/credential typo EOwnershipImmutable/datav NaN 行 WI19 F-3 正名） |

| 2026-12-29 | WI19 | nef19-deep-auditor（冷启动独立，非 nef1-nef18 任一角色/非 lead） | dfef487 | pass-with-findings — P2 ×1（F-1 map §6.5 nop-sys 行缺已交付 cell+declared-unconsumed 标记，carrier WI20）、P3 ×3（guide 指针不对称 F-2/datav NaN fail-silent F-3/复盘裁决 F-4：无 dead code；SHA-256 双实现有据复制；sibling-parity/交付窗口 map 行同步晋 WI31 checklist 硬行 lesson-11 族三振）；门禁全量实跑：check/fmt exit 0，test --target all wasm 1672·wasm-gc 1633=1629+4·js 1635·native 1677=1675+2，计数 346=14 module 逐条吻合，14 plan delivery-ready · docs/audits/2026/2026-12-29-0100-wi19-engines-formats-stage2-deep-audit.md |
| 2026-12-29 | WI20 | lead（消费 WI19 报告） | 工作树 | F-1 修齐：map §6.5 nop-sys 行补「已交付」cell（serial+sysm 两包 32 测试摘要）+「声明未消费」标记（同侪形，WI11 口径）——lesson-11 族三振落 checklist（WI31 承接）；F-2/F-3/F-4 按报告 carrier 登记（F-2→WI31 裁决、F-3→datav 降级表登记注记、F-4 登记不修）。受影响门禁复跑 exit 0（doc 三检） |

- 2026-12-28 · WI10 阶段 1 开放式审核 needs revision（nef10-open-auditor 冷启动独立，非 nef1-nef9/lead，HEAD 06a63c4，报告 docs/audits/2026/2026-12-28-3500-wi10-engines-formats-stage1-open-audit.md）：P1 ×2（F-1 06a63c4 未声明越面编辑把已删除越权 nop-parity-roadmap.md 写入 module map §ORM 段 L167——check-doc-references HEAD exit 1/CI 红、WI9「门禁复跑 exit 0」回执证伪；F-2 ISS-0052「pre-commit 实际拦截」为未验证反事实）；P2 ×2（F-3 WI9 复选框未勾；F-4 workflow-engine.md 仍载已否决 SignPolicy enum 映射）；P3 ×2（F-5 WI8 冻结报告引用已删越权日志 erratum；F-6 弱证明 watchfulness 登记）。报告冻结。

- 2026-12-28 · WI11 修复（lead 消费 WI10 报告，复审 re-review pass #nef10-rr-7c42e9d1 @bf43c3b）：F-1——module map §ORM 段 nop-parity 指针移除（改 compat-scope 唯一口径锚+ISS-0052 引用），check-doc-references 0→绿；F-2——ISS-0052 追加节（反事实勘误+hook 缺口+WI8 报告 L75 erratum+防线缺口清单）；F-3——WI9 勾选（根因=替换目标行文本不符致 commit message 超额声明）；F-4——workflow-engine.md 勘误（SignPolicy 映射行改 WfExecGroupType 五组型实态+草拟块勘误注记+backoff 差一移位勘误（闭裁决 (d) 源形））；F-6 登记不修。复审于 HEAD 直验（refs 0→0/garbled/log-order/plan-status exit 0），无修正。复盘候选：子代理触碰面显式枚举+git log -S 扫描（WI复盘 承接）。

- 2026-12-28 · WI8 阶段 1 深度审核 pass-with-findings（nef8-deep-auditor 冷启动独立，异于 nef1-nef7 全部角色，HEAD bd282b5，报告 docs/audits/2026/2026-12-28-3400-wi8-engines-formats-stage1-deep-audit.md）：7 module 全量复核 + wf/tcc 深抽全 pass；门禁实跑全绿（1501/1462=1458+4/1464/1506=1504+2、counts/receipt-format/plan-status delivery-ready ×7/age-docs 三检/log-order exit 0）；机械 per-module 计数 25/28/34/13/35/13/27 逐条吻合；findings P2 ×2（F-1 map §6.5 job/batch/tcc nop-core 声明未消费未标 L126 口径；F-2 nop-retry README 缺 ISS-0045 钉节——7 中唯一）、P3 ×2（F-3 WI4 plan 任务行 exec 7→8 陈旧登记不修；F-4 复盘预扫无 dead code、lesson 候选均 dedup 至 lesson 12 不晋级）；报告冻结。

- 2026-12-28 · WI9 修复（lead 消费 WI8 报告 findings，复审 #a3f19c42 pass）：F-1——map §6.5 nop-job/nop-batch/nop-tcc 三行补「声明未消费——」标注（各模块理由，L126 口径一致，grep 三行全标）；F-2——nop-retry README 补「契约来源」ISS-0045 钉节（nop-wf 同形，7/7 同级一致恢复）；F-3/F-4 按报告登记处理。受影响门禁复跑 exit 0（doc 三检+log-order）。复盘候选（同级 README 结构 parity 检查）留 roadmap 复盘 WI。

- [x] WI9 按阶段深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI8)
- [x] WI10 独立开放式审核（阶段 1）：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对阶段交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段开放式审核报告与 findings 清单; deps: WI9)
- [x] WI11 按阶段开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)

### M3 — 平台复用与数据引擎

- [x] WI12 `nop-sys`：序列号/数据字典/i18n/Maker-Checker 审批/分布式锁模型 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-sys/`; deps: WI11, nop-first-batch WI4)
- [x] WI13 `nop-dyn`：动态表单/实体运行时模型与校验 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-dyn/`; deps: WI11, nop-kernel-runtime WI13)
- [x] WI14 `nop-metadata`：元数据语义层/血缘/数据质量对账、SQL 血缘抽取 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-metadata/`; deps: WI11, nop-first-batch WI5)
- [x] WI15 `nop-stream`：流处理 GraphIR/normalize/算子/CEP/流 SQL 前端（core 优先；runtime/checkpoint/rocksdb 属宿主） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/stream-engine.md`; Deliverable: `modules/nop-stream/`; deps: WI11, nop-first-batch WI4)
- [x] WI16 `nop-datav`：Dashboard/Screen/AlertRule/ReportTask 配置模型与快照 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/remaining-modules.md`; Deliverable: `modules/nop-datav/`; deps: WI11, nop-first-batch WI4)
- [x] WI17 `nop-file`：文件去重哈希/元数据（上传下载宿主） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-file/`; deps: WI11, nop-first-batch WI4)
- [x] WI18 `nop-credential`：凭证模型/授权判定（OAuth 流程/存储宿主） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-credential/`; deps: WI11, nop-first-batch WI4)

### M4 — 阶段审核与修复（平台复用与数据引擎）

- [x] WI19 独立深度审核（阶段 2：累计 14 个 module，规则/流程/任务 7 + 平台复用/数据 7）：冷启动独立审计者（非本 roadmap 执行者）全量复核规则/流程/任务引擎与平台复用/数据引擎两组交付，检查 Nop 语义保真、宿主边界、跨模块契约、四后端矩阵与证据口径；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段深度审核报告与 findings 清单; deps: WI12, WI13, WI14, WI15, WI16, WI17, WI18)
- [x] WI20 按阶段深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI19)
- [x] WI21 独立开放式审核（阶段 2）：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对阶段交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段开放式审核报告与 findings 清单; deps: WI20)
- [x] WI22 按阶段开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI21)

### M5 — 文档与格式

- [x] WI23 `nop-record`：记录/表格数据模型 + record-mapping 字段变换与条件校验 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6; Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: `modules/nop-record/`; deps: WI22, nop-first-batch WI14)
- [x] WI24 `nop-record-netty`：二进制 record 编解码（可移植核心=字节编解码；Netty 传输属宿主） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6; Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: `modules/nop-record-netty/`; deps: WI22, WI23)
- [x] WI25 `nop-excel`：Excel 读写 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6; Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: `modules/nop-excel/`; deps: WI22, WI23)
- [x] WI26 `nop-ooxml`：OOXML 包（docx/xlsx/pptx）解析/生成 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6; Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: `modules/nop-ooxml/`; deps: WI22, nop-first-batch WI4)
- [x] WI27 `nop-pdf`：PDF 解析/抽取/生成模型（渲染可宿主） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6; Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: `modules/nop-pdf/`; deps: WI22, nop-first-batch WI4)
- [x] WI28 `nop-svg`：SVG 生成/解析 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6; Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: `modules/nop-svg/`; deps: WI22, nop-first-batch WI4)
- [x] WI29 `nop-markdown-ext`：Markdown 扩展 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6; Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`; Deliverable: `modules/nop-markdown-ext/`; deps: WI22, nop-first-batch WI4)
- [x] WI30 `nop-report`：报表模型/表达式/布局（Excel/PDF/DOCX 渲染接同层格式 module） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5; Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`; Deliverable: `modules/nop-report/`; deps: WI23, WI25, WI26, WI27, nop-first-batch WI14)

### M6 — 集成、审核与修复

- [x] WI31 报表竖切片集成示例：rule 判定 → record 组装 → excel/PDF 输出。**复盘 checklist 硬行（lesson-11 族三振+四振晋级，WI19/WI21 载入）**：①交付窗口内 module map §6.5 行必须与 module README 同步（已交付 cell+声明未消费标记+WI 收尾标记，同侪形）；②同级 module README 结构 parity 检查（ISS-0045 钉节/降级表/关键发现）；③guide survey 文档交付指针对称性（remaining-modules 先例形）；④本 roadmap carry-over 候选合并裁决面：WI9 F-2（sibling-parity）、WI19 F-2（guide 指针不对称 F-2 原文）、WI21 F-4（本行） (Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5–§6.6; Deliverable: `examples/nop-report/`; deps: WI1, WI23, WI25, WI30)
- [x] WI32 跨层依赖/契约一致性检查（实际 `moon.mod`/`moon.pkg` 边对账 module map §6），更新已验证状态 (Owner: `docs/architecture/nop-moonbit-module-map.md` §6; Deliverable: 依赖对账与状态更新记录; deps: WI1, WI2, WI3, WI4, WI5, WI6, WI7, WI8, WI9, WI10, WI11, WI12, WI13, WI14, WI15, WI16, WI17, WI18, WI19, WI20, WI21, WI22, WI23, WI24, WI25, WI26, WI27, WI28, WI29, WI30, WI31)
- [x] WI33 独立深度审核：冷启动独立审计者（非本 roadmap 执行者）全量复核本 roadmap 交付的 22 个 module、报表集成示例、测试与文档，检查 Nop 引擎/格式语义保真、宿主边界、跨模块契约、四后端矩阵与证据口径；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 深度审核报告与 findings 清单; deps: WI32)
- [x] WI34 按深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑受影响验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI33)
- [x] WI35 独立开放式审核：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对交付做对抗式审查，专找标准清单之外的风险（未登记假设、owner-doc 缺口、弱证明、脆性路径、重复失败模式）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 开放式审核报告与 findings 清单; deps: WI34)
- [x] WI36 按开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI35)

### M7 — 经验沉淀与代码清理

- [x] WI37 复盘 MoonBit 设计模式与开发经验并清理代码：提炼本 roadmap 开发/审核中可复用的 MoonBit 设计模式、语言陷阱与工程经验，去重后按 owner 路由写入 `docs/lessons/` 与 `docs/moonbit-guide/` 对应主题（必要时 `docs/architecture/moonbit-dev-guide.md`）；待总结评审完善后，再按 `docs/skills/common/code-refactor-discovery-prompt.md` → `docs/skills/common/code-refactor-prompt.md` 做一次行为保持的代码清理（死代码/重复/命名/边界/测试），复跑全量验证与适用的发布门禁，记录 roadmap 完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI36)

## Framework / Platform Reuse

- **MoonBit 工具链**：`moon check --deny-warn`、`moon test --target all`、`moon fmt --check`；四后端矩阵做默认验证口径。
- **已验证内核**：首批的 `nop-core`（`Value`/`Dec`/错误模型）、`nop-state-machine`、`nop-xlang`、`nop-eql`，`nop-kernel-runtime` 的 `nop-xdefs`/`nop-serialization`/`nop-ioc`；不重造它们已有的值/表达式/注册表机制。
- **已验原型**：`examples/prototypes/{enum_vm,delta_merge,state_machine,ts_query,mqtt_codec}` 的 AST/VM、状态与查询模式；只作设计参照，不直接充当新 module 测试。
- **Research 基线**：`docs/moonbit-guide/05-nop-platform/` 的 `rule-engine.md`、`workflow-engine.md`、`reusable-modules.md`、`stream-engine.md`、`data-formats-and-records.md`、`remaining-modules.md`。
- **宿主边界**：Netty 传输、HTTP 上传下载、渲染引擎、数据库/消息中间件等由宿主或既有生态承担，本 roadmap 只做可移植模型/算法层（module map §6.8）。
- **审核与清理方法**：`docs/age-guides/audit-execution.md`、`docs/skills/common/open-ended-audit-prompt.md`、`docs/skills/common/code-refactor-discovery-prompt.md`、`docs/skills/common/code-refactor-prompt.md`、`docs/age-guides/lesson-writing.md`。
- **AGE 工作流**：roadmap → plan → 独立评审/执行/闭环审计 → checkbox 更新。

## Current Baseline

- module map §6.5–§6.6 的 22 个 module 在本 roadmap 立项时点只有「盘点」级依据（survey 文档与 Java 源证据已有），立项时点尚无方案、原型或实现（现时态：M1 七个引擎 module 与 M3 WI12 `nop-sys` 已交付正式 module——WI9/WI11 修复链订正时态）；规划名与规划依赖均为 `[U]`。
- 本 roadmap 依赖首批/kernel/data 三类前置交付；在 `nop-core`/`nop-xlang`/`nop-state-machine`/`nop-ioc`/`nop-xdefs`/`nop-dao` 可用前，只有纯标准库可用的少量探索可先做，不改变依赖顺序。
- 已登记的生态边界：四个后端都能跑纯算法；有文件/网络/渲染宿主的 module 必须显式切分可移植核心与宿主绑定面（module map §6.8）。
- `docs/moonbit-guide/05-nop-platform/` 各 survey 文档是需求与源码证据入口，不是可直接照搬的实现规格；缺口需在 plan 内登记并回写 owner doc。
- 仓库在本 roadmap 立项时点尚无 `moon.work`/`modules/` 布局（该前置由 `nop-first-batch` WI2 建立；现时态：布局已在位——WI11 修复链订正时态）。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 规则、流程与任务引擎"] --> M2["M2 阶段审核与修复（规则、流程与任务引擎）"]
  M2 --> M3["M3 平台复用与数据引擎"]
  M3 --> M4["M4 阶段审核与修复（平台复用与数据引擎）"]
  M4 --> M5["M5 文档与格式"]
  M5 --> M6["M6 集成、审核与修复"]
  M6 --> M7["M7 经验沉淀与代码清理"]
```

## Cross-Cutting

- **宿主边界**：Netty/socket、HTTP、消息中间件、渲染器、外部存储等不做 MoonBit 重写；只实现可移植模型/算法，并在 module doc 中标注宿主契约。
- **引擎语义源自 Nop**：规则/工作流/批量/流等语义以 Java 源与 survey 文档为证据；不得用“简化版”替代后不登记差异。差异登记在 owner doc 的 scope 节。
- **确定性优先**：纯算法与数据转换（状态机、record、格式编解码）先做四后端可重复验证的确定性面；时间/随机/外部调度必须由可注入依赖承接，便于测试。
- **值与错误单一谱系**：一律使用 `nop-core` 的 `Value`/`Dec`/错误模型；表达式求值接 `nop-xlang`，不另建值模型。
- **规划名先验证**：plan 若需改 module 名/依赖，先更新 module map 并说明证据，再同步 roadmap `deps`。
- **证据等级**：沿用 `[V]/[S]/[U]`；正文中文，代码/API/命令/关键字英文。
- **审核与修复**：独立深度审核 → 按报告自动修复 → 独立开放式审核 → 按报告自动修复；报告冻结在 `docs/audits/`，findings 只归单一 carrier（本 roadmap WI / fixing plan / `docs/issues/`），复审回执写入 plan/receipt，不把进度抄回报告。
- **最终复盘与清理**：最后一个 WI 先把可复用的 MoonBit 设计模式/开发经验写入 owner docs 并完善总结，再做行为保持的代码清理；发现需行为变更的问题另立 WI/issue，不在清理中夹带。
- **Nop 兼容与对照测试**：对外兼容范围以 `docs/architecture/nop-compatibility-scope.md` 为准（REST/GraphQL/RPC 调用、加载的 DSL/模型/模板/配置文件、持久化与交换格式；不含 XNode 等内部类/方法 API）；有对外兼容声明的交付以固定版本 `nop-compat` 套件的全部适用 active cases 通过为验收（套件设计 `docs/architecture/nop-compat-suite.md`；使用/贡献/审核见 `docs/architecture/nop-compatibility-and-parity-testing.md`），Nop 参考侧生成输入/期望，端口只 verify；内部单测不要求 Nop 对照、不能冒充通过。
- **兼容验收边界（Nop Compatibility Roadmap Family）**：本 roadmap 交付 module 的对外兼容面不由本 roadmap 验收——引擎 DSL 运行语义与交换/文档/报表格式兼容由 `nop-engine-compat-roadmap.md` 承载（其 WI 逐项消费本 roadmap 对应 module WI），adapter/覆盖矩阵/套件换钉与最终验收由 `nop-parity-acceptance-roadmap.md` 承载；本 roadmap 不新增兼容验收 WI，不重复家族口径。

## Deep Audit Record

| 日期 | WI | 审计者 | HEAD | 结论 |
| --- | --- | --- | --- | --- |
| 2026-12-29 | WI37 | nef37-retrospector（冷启动独立复盘审计者；非 nef1–nef36 任一角色/lead；复审不自签——复审待 coordinator 派发） | c74cdf5（工作树，未 commit） | 复盘落地（lesson 候选七族去重裁决）：lesson ×2 新写——lesson-14「canonical 序合同面禁用平台 sort」（ISS-0053 家族；守规实证：nop-stream sortutil/nop-jq sorted_keys/nop-orm-model stable_sort_by_rank 包内排序，残余 `.sort()` 仅非合同面 serialization 错误消息/code 展示序/rpc 测试，逐处核实）、lesson-15「分歧表概括句须逐分支实证」（README-claim-falsified 族四振 WI20/21/33/35）；lesson-10 晋级裁决 → reusable prompt `docs/skills/common/plan-payload-fixed-point-prompt.md`（五处回执漂移+WI24 偏差④，裁决 prompt 化非 check 脚本化——豁免面由 commit-plan 工具承载、脚本化边际收益低）；sibling-parity 硬行已落地实证（WI31 checklist+WI33 22/22）不另立新篇（lesson-11 族在案）；declared-unconsumed 模式/跨包投影四模式/22 module 语言陷阱速查 → moonbit-guide `09-nop-porting-practices.md` §11–§14 + `02-language` 两篇陷阱行 + index 关键词路由 3 行；lessons README 14/15 注册+lesson-10 晋级注记；skills README 注册 prompt。清理（refactor-discovery 发现式扫描 modules/+examples/）：TODO/FIXME/死代码标记零命中（.mooncakes vendored 除外）、WI33 §6 零 dead code 结论复验成立——**零清理 diff**；WI34 F-3（README 钉节两形并存）终局裁决登记不修（实质 parity WI33 实证达标，字面统一非复发面）；WI35 F-3 两候选 disposition：check-test-counts 死默认基线已在 ISS-0049 载体、嵌套复跑缺口并入 ISS-0048 追记（本 WI 仅登记）。门禁实跑全绿 exit 0：check --deny-warn / --target all / fmt --check / test --target all（wasm 1831·wasm-gc 1792=1788+4·js 1794·native 1836=1834+2——零代码 diff 与基线逐位一致）· check-test-counts 1831,1792,1794,1836 · age-docs 三检 / check-log-order；复审 pass #nef33-rr-9b04e5a1 @c74cdf5 工作树（lesson-14/15 形制合规+去重干净；lesson-10 prompt 化裁决正确关闭 WI33 §6 开面；guide 路由准确；零修正——**本 roadmap 37/37 完成**） |
| 2026-12-29 | WI36 | nef36-fixer（lead 消费 WI35 报告派发冷启动修复者；非 nef1–nef35 任一角色/lead；复审不自签——复审 pass #rr-nef35-wi36-a35f91c2 @ba6fad5 工作树（探针复绿：1e2147483648→+Inf/-1e→-Inf/1e-2147483648→0.0/1e99999999999→+Inf 全程 1.1s 近挂消除/1e-2 回归绿；饱和 |400| 钳+逐步施加+abs_int 删；README 逐分支措辞——lesson 候选兑现；WI21 F-3 负例落地）：由 coordinator 派发 nef35-open-auditor re-review） | ba6fad5（工作树） | F-1 落地：saturation 裁决（非 fail-loud）——json.mbt num_from_token 指数累加按 400 饱和钳制（消解 Int32::MIN 回绕静默 1.0 与 WI34 esign 二次回绕，兼消解 "1e99999999999" 近挂起循环）+ 指数逐乘/除应用（f64 饱和自然化：1e309→±Inf、1e-320 保 subnormal、1e-400→0.0、0e<huge> 零 mantissa 无 NaN 面）；README 分歧行改写为逐分支定性（②④ fail-silent 已修复/①③ 接受面放宽，依「分歧表全称句需逐分支实证」lesson 候选不写全称句）；测试 +2 13 断言（饱和边界：1e±2147483648/1e309/1e308/1e-320 nonzero subnormal/1e-400/1e99999999999/0e2147483648 + WI21 F-3 欠账负例：007/007.5/-007e2/裸控制字符）；F-2 确认已落地（ISS-0048 第 4 实例追记在案 ba6fad5，零改动）；F-3 确认 disposition 在 WI35 DAR 行（carrier WI37），零改动；门禁实跑全绿 exit 0：check --deny-warn（root）/ --target all / fmt --check / test --target all wasm 1831·wasm-gc 1792=1788+4·js 1794·native 1836=1834+2（基线均匀 +2）· check-test-counts 1831,1792,1794,1836 · 成员级 datav 四后端 · age-docs 三检 / log-order / receipt-format / plan-status；复审回执待 coordinator 派发 nef35-open-auditor re-review 后附记 |
| 2026-12-29 | WI34 | nef34-fixer（lead 消费 WI33 报告；复审归 nef33-deep-auditor，由 coordinator 派发，复审 pass #nef33-rr-4d81c2e7 @工作树（datav 指数符号修复 1e-2→0.01 探针复绿+README 措辞+两指针行；四后端 1829/1790=1786+4/1792/1834=1832+2）） | 43e84bf（工作树） | F-1 落地：nop-datav num_from_token 应用 esign（负指数 `1e-2`→0.01，WI33 探针错值面闭合）+ datav README 分歧表第四行（负指数 fail-silent 已修复 + 「无 fail-silent 值错误」措辞订正）+ 正/负指数测试 1 例 12 断言（1e2/1E2/1e+2/2.5e1/1e-2/2.5e-1/1E-3/-2e-2/0.5/-3.25/123/0e0）；F-2 落地：rule-engine.md / workflow-engine.md 各补 remaining-modules 先例形「已交付实现」指针行（状态权威 module map §6.5）；F-3 登记不修（README 钉节两形并存，WI37 候选）；门禁实跑全绿 exit 0：check --deny-warn（root）/ --target all / fmt --check / test --target all wasm 1829·wasm-gc 1790=1786+4·js 1792·native 1834=1832+2（基线均匀 +1 新测试）· check-test-counts 1829,1790,1792,1834 · 成员级 datav 四后端 · age-docs 三检 / check-log-order / check-plan-receipt-format / plan-status；复审回执待 coordinator 派发 nef33-deep-auditor re-review 后附记 |
| 2026-12-29 | WI33 | nef33-deep-auditor（冷启动独立；非 nef1-nef32 任一角色/其它 roadmap 审计者/lead） | 9448c41 | pass-with-findings — P2 ×1（F-1 nop-datav JSON 负指数符号丢弃静默错值 `1e-2`→100.0，/tmp 探针实测复现，README 分歧表「无 fail-silent 值错误」断言被证伪，carrier WI34+分歧表第四行）、P3 ×2（F-2 rule-engine.md/workflow-engine.md 缺「已交付实现」指针行——WI31 硬行③四文档口径外残差，carrier WI34 或 WI37；F-3 README 钉节 heading/bold 两形并存，登记不修落 WI37）、复盘 preview 六候选登记（declared-unconsumed 模式/lesson-10 fixed-point 五处/ISS-0053 合同面守规残余 `.sort()` 仅非合同面/lesson-10 晋级裁决/sibling-parity 已落地实证/零 dead code）；门禁实跑全绿：check/fmt ×2 exit 0，test --target all wasm 1828·wasm-gc 1789=1785+4·js 1791·native 1833=1831+2，nested nop-report 143×4，check-test-counts 1828,1789,1791,1833 exit 0，age-docs 三检/log-order/plan-receipt-format（165 plans 0 malformed）exit 0，23 plans delivery-ready；机械计数 22/22 逐条吻合（合计 502，简报「469」为简报算术误差非 repo 缺陷）· docs/audits/2026/2026-12-29-0400-wi33-engines-formats-final-deep-audit.md |
| 2026-12-29 | WI32 | nef32-dep-auditor（冷启动独立；非 nef1-nef31 任一角色/lead） | ec02501 | pass — 22 module `moon.mod`/`moon.pkg` 边对账 module map §6.5/§6.6 全吻合（rows checked 22 / ok 21 / map-fixed 1 / code-manifest findings 0）；14 处 declared-unconsumed 标记逐包复 grep 证成；零未声明层边；嵌套 `examples/nop-report` 闭包完备；根 `moon.work` 62 成员=61 module 完整；MINOR F-1（nop-report 行四 narrowing 依赖未明示 moon.mod 未声明）已本 WI 修齐 map 标注 · docs/audits/2026/2026-12-29-0300-wi32-dependency-reconciliation.md |
