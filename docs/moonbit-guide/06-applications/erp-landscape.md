# nop-app-erp 技术全景

> 何时读我：要理解一个大型 Nop 应用的真实结构（18 个业务域、模型驱动、Delta 定制、凭证/成本引擎），或评估 ERP 领域哪些算法值得移植到 MoonBit 时。
> 证据：`~/app/nop-app-erp/README.md`、`AGENTS.md`、`docs/{architecture,design,context}/` 的 owner docs、模块目录实测（2026-12-22）。`[S]` 官方文档/源码。

## 1. 身份与规模

- Nop Platform 2.0 之上的企业 ERP 参考应用，采用 **AGE** 工作流（文档是唯一事实来源）。
- **18 个业务域** + 跨域通知（notify）+ 系统管理（复用 nop-auth/nop-sys）。
- 仓库有 21 个 `module-*` Maven 工程，README 记录的验证基线是 **156 个 reactor 模块**、**3,789 个测试**（0 failure / 0 error，1 个已知 `@Disabled`；2026-08-20 MV 基线）。
- 技术栈：JDK 17+、Maven 3.9.3+、Quarkus（uber-jar runner）、Nop 平台、AMIS/Flux 前端。

## 2. 业务域（README 摘要）

| 域 | 核心功能 |
| --- | --- |
| 采购 Purchase | 请购转订单、审批、入库生成库存移动、AP 发票过账、付款核销、三单匹配、退货红字 |
| 销售 Sales | 报价转订单、信用额度、出库、AR 发票、收款核销、退货退款 |
| 库存 Inventory | 三层模型（移动单→不可变流水→余额）、多成本法、可用量、负库存、追溯链、存货过账 |
| 财务 Finance | 过账引擎（凭证模板）、AR/AP 辅助账 + 核销、票据、费用报销、期末结账 |
| 资产 Assets | 资本化、折旧（直线/双倍余额/工作量法）、处置 |
| 制造 Manufacturing | BOM 多级展开（虚拟件、循环检测、深度上限）、标准成本卷算 |
| 主数据 Master Data | 物料/SKU/往来单位/仓库/币种/科目表、多单位换算、定价策略 |
| CRM | 线索→商机→报价、活动日历、线索评分、销售预测 |
| HR | 档案、合同、考勤、排班、薪酬（含个税）、招聘 |
| 项目管理 Projects | 立项/任务分解、工时、成本归集、预算 |
| 质量管理 Quality | 检验模板/质检单、NCR/CAPA、SPC、看板 |
| 合同管理 Contract | 版本、开票计划、电子签章、阶梯价/返利 |
| 客户服务 CS | 工单 + SLA 计时、满意度、知识库 |
| 设备维护 Maintenance | 台账、维护计划、工单、停机、备件 |
| 高级排程 APS | 有限产能正反向排程、派工、替代工艺、ATP/CTP |
| 分销需求 DRP | 网络补货、净需求、安全库存 |
| 物流 Logistics | 承运商三层 SPI、运费双轨过账、运输状态机 |
| B2B/EDI | EDI 格式 SPI（EDIFACT/X12）、信封状态机、ASN、MFT AS2/SFTP |

## 3. 仓库结构

```
nop-app-erp/
├── module-<domain>/             # 每个业务域一个 Maven 工程
│   ├── erp-<abbr>-api/          # 对外 RPC 接口
│   ├── erp-<abbr>-app/          # 应用启动/装配
│   ├── erp-<abbr>-codegen/      # 代码生成
│   ├── erp-<abbr>-dao/          # ORM 实体 + DAO
│   ├── erp-<abbr>-meta/         # xmeta 元数据
│   ├── erp-<abbr>-service/      # BizModel / 业务逻辑
│   ├── erp-<abbr>-web/          # 页面/action-auth
│   ├── model/*.orm.xml         # 唯一真相源
│   └── deploy/
├── app-erp-all/                 # 聚合应用（Quarkus runner）
├── db/                          # 数据库脚本
└── docs/                        # AGE 文档（context/design/architecture/…）
```

这是标准 Nop 应用分层（api/codegen/dao/meta/service/web/app）+ 模型目录。

## 4. 跨域架构 owner docs

`docs/architecture/` 里有大量真实设计文档（值得作为“大型应用如何组织文档”的范例）：

| 主题 | Owner doc |
| --- | --- |
| 竞争分析（8 个架构杠杆） | `competitive-comparison.md` |
| 定制能力（8 项） | `customization-capabilities.md` |
| 审批框架 | `approval-framework.md` |
| 跨域流程编排 | `cross-domain-flow-orchestration.md` |
| 跨域约束 / 数据依赖矩阵 | `cross-domain-constraints.md`、`data-dependency-matrix.md` |
| 实体状态机（bean 风格） | `entity-state-machine-bean.md`、`state-machine-matrix.md`、`state-machine-proof-check.md` |
| 单据/文档引擎 | `document-engine.md`、`doc-model-design.md` |
| 服务层编排 / Processor 扩展 | `service-layer-orchestration.md`、`processor-extension-pattern.md`、`processor-per-mutation-exemption-registry.md` |
| 多公司 / 税务框架 | `multi-company.md`、`tax-framework.md` |
| 数据归档 / 种子数据 | `data-archival-strategy.md`、`seed-data.md` |
| i18n 合规 | `i18n-compliance.md` |
| Flux 前端集成坑 | `flux-integration-gotchas.md`、`flux-page-export-and-validation.md` |
| 模块边界 | `module-boundaries.md` |

## 5. 定制能力（8 项，按改动成本排序）

`customization-capabilities.md` 的实测表 `[S]`（改动成本从低到高、灵活度从高到低）：

| 能力 | 本项目实际启用 |
| --- | --- |
| 配置驱动（字典/参数/编码规则） | ✅ 广泛（19 ORM 全 `ext:dict` + 300 字典 yaml） |
| 扩展字段 EAV | ⚠️ 平台能力，未启用（客户化字段经 codegen ORM 加列） |
| `nop-dyn` 动态实体 | ⚠️ 平台能力，未启用（选 codegen 类型安全） |
| Delta 定制（含 task.xml） | △ 平台机制可用，业务级零实证 |
| task.xml 编排 | ⚠️ 平台能力，未启用（复杂编排走 Processor + protected step） |
| 非下划线扩展层 | ✅ 广泛（19 模块 352 套 BizModel/xbiz/view） |
| 模块化组装 | ✅ 已验证（DAG dao-only 解耦 + app-erp-all 聚合） |
| BizModel/Processor 手写 | ✅ 广泛（Processor/Facade 两层 + per-mutation 子类） |

另有 BizLoader 计算字段作为独立能力，已业务启用（18 处）。未启用项是设计选择，不是能力缺失。

决策顺序仍是 Model → Delta → Java：能在 Delta 层解决就不改源码。

## 6. MoonBit 移植相关性

| 部分 | 相关性 | 理由 |
| --- | --- | --- |
| 凭证引擎（凭证模板、过账规则、回链） | **高** | 规则 + 状态机 + 纯计算 |
| 成本引擎（5 种已裁决成本法） | **高** | 算法与数据结构（LIFO/全月加权是 Non-Goal） |
| 库存三层模型（移动单/流水/余额） | **高** | 不可变流水 + 余额计算 |
| 实体状态机 + 矩阵 + proof check | **高** | enum + 转移表 + 属性测试 |
| 审批框架 | 高 | 状态机 + 权限 |
| 跨域 DAG 编排 | 高 | 图算法 |
| 税务/定价/阶梯价/返利 | 高 | 纯计算 |
| BOM 展开、标准成本卷算 | 高 | 树算法 |
| APS 有限产能排程、ATP/CTP | 高 | 调度算法 |
| DRP 净需求、安全库存 | 高 | 数值算法 |
| 单据/文档引擎模型 | 中 | 模型可移植，渲染靠宿主 |
| BizModel/Processor 模式 | 中 | 语义可借鉴，注解切面不可移植 |
| Quarkus/JDBC/AMIS/Flux 前端 | 否 | 宿主/UI |

## 7. 对 AI 开发的启示

- 大项目靠 **owner doc + 验证基线 + 模型真相源**，不是靠对话记忆。
- 每个业务域独立 Maven 工程、跨域通过 `I*Biz` 接口而不是数据库外键。
- 状态机、凭证、成本这类核心逻辑都有 owner doc 与测试，是移植时的验收标准。
- 前端 Flux 页面有专门的导出/校验门禁（`flux-page-export-and-validation.md`）。

## 8. 证据

- `~/app/nop-app-erp/README.md`、`AGENTS.md`
- `~/app/nop-app-erp/docs/{design/app-overview.md,architecture/*,context/*}`
- `~/app/nop-app-erp/module-sales/`（标准子模块结构样例）
- 平台背景：`../05-nop-platform/platform-landscape.md`
