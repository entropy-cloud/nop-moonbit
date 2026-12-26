# nop-app-erp 移植难点盘点（证据 + 严重度）

> 源项目：nop-app-erp · 影响面：ERP 业务域（财务 / 库存 / 制造 / 销售 / 采购等） · 证据：`/Users/abc/app/nop-app-erp`（只读取证） · 状态：调研
> 对应 WI：M1-WI4 · 日期：2026-12-23

## 1. 问题

本文盘点把 nop-app-erp（Java 业务应用层，覆盖凭证 / 成本 / 库存 / 审批流 / 权限等业务域）移植到 MoonBit 时遇到的业务级难点。每个难点给出：难点描述 · 源码证据（绝对路径 + 关键类/文件）· 严重度（高=阻塞语义等价 ≈P0 / 中=需要适配层 ≈P1 / 低=机械替换 ≈P2）· 对应 WI · 候选方向一句话。所有证据路径在引用前已用 `ls`/`grep` 核验存在（见 §6 抽查记录）；证据只取自 ERP 语料实际源码树（模型 XML 引 `<artifact>-meta` / `<artifact>-service` 的 `src/main/resources/_vfs/` 原件），不引用任何 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/` 副本。

**范围说明**：本文是盘点（inventory），不是方案文档——只回答「难在哪、证据是什么、有多严重、归哪个 WI」，不给出候选方案对比与推荐方案。因此按 [`../template.md`](../template.md) 八节结构填写时**省略「5. MoonBit 代码」节**（盘点阶段无任何原型代码；方案选型留给 WI18–WI21 各自的难点文档），其余各节的职能并入下文的统一表格 + 分难点小节。

**交叉引用**：ERP 层的难点大量坐落在平台层难点的地基上——错误码 / 异常模型（见 [nop-platform/00-inventory.md](../nop-platform/00-inventory.md) D1）、ORM 会话与懒加载（同文 D5）、动态值与 BigDecimal 精度（同文 D3）、XLang 前端（同文 D6）。本文不重复平台层证据，只列出 ERP 语料中**业务侧特有**的卡点与规模。

### 难点总表

| # | 难点 | 严重度 | 理由 | 对应 WI |
| --- | --- | --- | --- | --- |
| D1 | 域模型 + Delta 定制 + 代码生成的三层模型栈 | 高 | 736 组 xbiz/xmeta 模型 + `_delta` 层叠 + `biz-gen` 运行期生成整体依赖 DSL 解释执行 | WI18 |
| D2 | 凭证 / 成本 / 库存核心算法（借贷平衡、7 种成本策略 + CostMethodResolver 选择器、库存过账） | 高 | 金额精度与库存层结转是业务正确性红线，无法机械翻译 | WI19 |
| D3 | 状态机 + 审批 + 权限（FSM 模型化、SoD、action/data-auth） | 中 | 模型已收拢为 5 个顶层 FSM + 统一 approveStatus 轴，有清晰替代路径但语义面广 | WI20 |
| D4 | 数据规模与性能（乐观锁过账、批次追溯全量聚合、分层结转扫描） | 中 | 无语义级阻塞，但性能等价需要 host 侧查询能力配合 | WI21 |
| N1 | 报表与批量导出跨模块 Report BizModel（新发现） | 中 | 各业务模块报表服务依赖 ORM 聚合查询 + 格式化输出，MoonBit 侧无对应宿主设施 | 待立项 |
| N2 | 多语言 i18n 资源横切（新发现） | 低 | 纯资源文件映射，机械替换即可，但量大且与 xmeta displayName 内联 | 待立项 |

## 2. 约束与不变量

1. 借贷平衡断言（`Σdebit == Σcredit`，null → ZERO）必须在过账前强制成立，金额运算保持十进制精度语义。
2. 成本结转策略（FIFO / LIFO / 移动加权 / 标准成本 / 批次 / 个别认定 / 加权平均）的层（cost layer）消耗顺序与剩余量语义必须逐操作等价。
3. 凭证过账单调性：`DRAFT → POSTED` 单向，红冲以新反向凭证实现，原单不可变更；期间 `CLOSED` / `CLOSED_FINAL` 状态下禁止过账。
4. 审批轴的职责分离（SoD：审核人 ≠ 创建人）与「反审核仅 APPROVED 可逆」语义必须保留。
5. Delta 定制层叠（`_delta/<env>/` 覆盖主模型）与 `x:extends` / `x:gen-extends` / `x:post-extends` 生成链的合并顺序必须等价。
6. 库存过账的乐观并发控制（`tryUpdateWithVersionCheck` 冲突重试）语义必须保留，避免并发移动导致的库存失衡。

## 3. 候选方向（一句话级，详案留给 WI18–WI21）

- D1：以编译期代码生成把 736 组 xbiz/xmeta 翻译为 MoonBit 静态实体/动作注册表，Delta 层叠改为生成期合并而非运行期解释（见 WI18）。
- D2：金额统一 Decimal 表示 + 显式 `Result` 传播；成本策略建模为 `CostingStrategy` trait，层消耗逻辑用不可变序列 + 显式游标重写（见 WI19）。
- D3：FSM 定义编译为 `enum` 状态 + 受检转移函数表，审批轴复用同一泛型骨架；权限改为静态能力注入（见 WI20）。
- D4：把 QueryBean/ORM 查询收窄到 kernel 查询 trait（对接平台 WI10 边界），追溯聚合与层扫描以批量预取 + 索引化结构替代逐条懒加载（见 WI21）。
- N1：报表服务先裁剪为「查询聚合」纯函数层，格式化输出交 host 侧（待立项后细化）。
- N2：i18n 资源编译为静态查找表，xmeta `i18n-en:` 内联属性纳入生成器（待立项后细化）。

## 4. 难点详情（证据 + 严重度 + WI 映射）

### D1 域模型 + Delta 定制 + 代码生成的三层模型栈（WI18，高）

- **描述**：ERP 全部领域模型以 XML 模型声明（`xmeta` 元数据 + `xbiz` 业务动作）表达，语料内共 **736 组** `*.xmeta` 与 **736 组** `*.xbiz`（`src/main/resources` 原件，不含 target 副本）。`_ErpFinVoucher.xbiz` 的 `x:gen-extends` / `x:post-extends` 通过 `/nop/core/xlib/biz-gen.xlib` 的 `DefaultBizGenExtends` 在**运行期模型求值**时注入标准 CRUD 动作；`ErpFinVoucher.xbiz` 以 `x:extends="_ErpFinVoucher.xbiz"` 做极薄覆盖；应用层的 Delta 定制集中在 `/Users/abc/app/nop-app-erp/app-erp-all/src/main/resources/_vfs/_delta/default/`（覆盖 `nop/auth/pages`、`nop/web/xlib/flux-control.xlib`、`erp/xlib/erp-page-lib.xlib`）。MoonBit 无运行时反射与 DSL 解释器，这套「模型 + 层叠 + 运行期生成」必须整体转为编译期生成 + 静态注册表，是 ERP 移植最大的工作量来源。代码生成入口见 `/Users/abc/app/nop-app-erp/module-finance/erp-fin-codegen/src/test/java/app/erp/fin/codegen/ErpFinCodeGen.java`（`XCodeGenerator.runPostcompile`）。
- **源码证据**：
  - `/Users/abc/app/nop-app-erp/module-finance/erp-fin-meta/src/main/resources/_vfs/erp/fin/model/`（xmeta 原件目录，如 `ErpFinAccountingPeriod/ErpFinAccountingPeriod.xmeta`）
  - `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/_ErpFinVoucher.xbiz`（biz-gen 生成链）
  - `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/ErpFinVoucher.xbiz`（`x:extends` 覆盖）
  - `/Users/abc/app/nop-app-erp/app-erp-all/src/main/resources/_vfs/_delta/default/`（Delta 层叠）
  - `/Users/abc/app/nop-app-erp/module-finance/erp-fin-codegen/src/test/java/app/erp/fin/codegen/ErpFinCodeGen.java`（codegen 入口）
- **严重度**：高（≈P0）——模型栈是所有业务模块的地基，生成策略不定型则后续全部 WI 无法开工；数量规模（736×2）也决定了必须走自动化生成而非手写。
- **对应 WI**：WI18（`01-domain-model-and-delta.md`）。
- **候选方向**：编译期把 xmeta/xbiz 翻译为 MoonBit 实体定义 + 动作注册表，Delta 在生成期合并（见 §3-D1）。

### D2 凭证 / 成本 / 库存核心算法（WI19，高）

- **描述**：财务凭证的过账断言聚合凭证行 `Σdebit` vs `Σcredit`（null→ZERO 后 `compareTo`），见 `ErpFinVoucherBizModel.java` 第 217–238 行附近的「F2.1（P1-CK-fin-002）过账边借贷平衡断言」；该文件及其依赖链内 `BigDecimal` 广泛使用（`erp-fin-service` 主源码 76 个文件、`erp-inv-service` 39 个文件引用）。库存侧成本结转有 8 种策略实现于同一目录：`FifoCostingStrategy` / `LifoCostingStrategy` / `MovingAverageCostingStrategy` / `WeightedAverageCostingStrategy` / `StandardCostingStrategy` / `BatchCostingStrategy` / `SpecificCostingStrategy` / `CostMethodResolver`（策略选择器），另有 `LandedCostAllocationEngine`（到岸成本分摊，174 行）与汇兑重估 `ExchangeRevaluationService`（349 行）。库存移动记账集中在 `StockMoveBookkeeper`（482 行）：依赖 `IOrmSession` / `IOrmTemplate` / `IOrmEntityDao`，通过 `tryUpdateWithVersionCheck` 做乐观并发控制——这是「算法 + 事务 + ORM 会话」三者耦合的最难点。
- **源码证据**：
  - `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/entity/ErpFinVoucherBizModel.java`（借贷平衡断言，240 行）
  - `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/`（`FifoCostingStrategy.java`、`CostMethodResolver.java` 等 8 策略族）
  - `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/stock/StockMoveBookkeeper.java`（库存移动记账 + 乐观锁）
  - `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/fx/ExchangeRevaluationService.java`（汇兑重估）
  - `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/LandedCostAllocationEngine.java`（到岸成本分摊）
- **严重度**：高（≈P0）——金额十进制精度与成本层消耗顺序是业务正确性红线，与平台层 D3（BigDecimal 对齐）叠加后是全项目风险最高的部分。
- **对应 WI**：WI19（`02-voucher-cost-inventory.md`）。
- **候选方向**：Decimal 统一 + `CostingStrategy` trait + 显式 Result 传播，层消耗用不可变序列重写（见 §3-D2）。

### D3 状态机 + 审批 + 权限（WI20，中）

- **描述**：单据状态机已模型化为顶层 FSM XML：`/Users/abc/app/nop-app-erp/state-machines/` 下 `fin-voucher.fsm.xml`（凭证过账轴：`DRAFT → POSTED` 单向，`when ctx.debitTotal == ctx.creditTotal && periodStatus != 'CLOSED'`）、`sal-approval.fsm.xml`（销售审批轴：`UNSUBMITTED → SUBMITTED → APPROVED/REJECTED`，`when ctx.approver != entity.createdBy` 即 SoD 职责分离，APPROVED 仅可 `reverseApprove` 反审核）、`inv-move.fsm.xml`、`ct-contract.fsm.xml`，及 `generated/` 目录。Java 侧每模块有对应状态机类（如 `ErpFinVoucherDocumentStateMachine.java`、`ErpFinEmployeeAdvanceApprovalStateMachine.java`、`module-inventory` 的 `statemachine/` 下 6 个：`ErpInvStockMoveStateMachine` 等）；审批轴在模型层是统一模式——`approveStatus` 属性出现在 46 个 xmeta 中（全仓 48 列复用同一轴）。权限走 `/nop/schema/data-auth.xdef` 与 action-auth 模型：`erp-fin.data-auth.xml`、`erp-fin.action-auth.xml`（service 与 web 两层）。难点在于：FSM 的 `when` 条件是 XLang 表达式（依赖平台层 D6 前端），权限模型是运行期按资源/动作匹配的注册表，MoonBit 侧需换为编译期枚举转移表 + 静态能力检查。
- **源码证据**：
  - `/Users/abc/app/nop-app-erp/state-machines/fin-voucher.fsm.xml`（过账轴 + 平衡 when 条件）
  - `/Users/abc/app/nop-app-erp/state-machines/sal-approval.fsm.xml`（审批轴 + SoD + 反审核）
  - `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/statemachine/ErpFinVoucherDocumentStateMachine.java`
  - `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/statemachine/ErpInvStockMoveStateMachine.java`（同目录共 6 个状态机类）
  - `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/auth/erp-fin.data-auth.xml`（data-auth 模型；同层另有 `erp-fin-web` 的 `erp-fin.action-auth.xml`）
  - `/Users/abc/app/nop-app-erp/module-sales/erp-sal-meta/src/main/resources/_vfs/erp/sal/model/ErpSalOrder/_ErpSalOrder.xmeta`（`approveStatus` 统一审批轴，第 108 行）
- **严重度**：中（≈P1）——语义面广（FSM + 审批 + 双层权限模型），但语料已把模式高度收拢（5 个顶层 FSM + 单一审批轴），替代路径清晰（enum 转移表 + 泛型审批骨架），无语义级阻塞。
- **对应 WI**：WI20（`03-state-machine-and-auth.md`）。
- **候选方向**：FSM 编译为 enum 状态 + 受检转移函数表，审批轴抽泛型骨架，权限改静态能力注入（见 §3-D3）。

### D4 数据规模与性能（WI21，中）

- **描述**：ERP 的性能敏感点集中在三处。其一，库存过账的并发正确性：`StockMoveBookkeeper.java` 以 `tryUpdateWithVersionCheck`（第 272 行附近）做乐观锁冲突处理——MoonBit 侧若事务模型改为平台层 D4/WI9 的 async 语义，重试边界必须显式化。其二，批次/序列追溯：`TraceChainQuery.java` 的 `batchTrace` 按 `batchNo` 跨 `ErpInvStockMoveLine` 与不可变流水 `ErpInvStockLedger` 聚合**全部**相关移动单（`findLinesByBatch`/`findLedgersByBatch` 逐条 `QueryBean` 过滤，无分页截断）——数据量增长后全量物化在 wasm 侧不可行，需要下推或流式聚合。其三，成本层扫描：FIFO/LIFO 策略按仓库+批次+账套逐层查询消耗（`FifoCostingStrategy.java` 第 97/180/193 行附近的 `warehouseId + batchNo + acctSchemaId` 过滤），层表规模随业务线性增长。平台层的查询/懒加载替代（nop-platform D5/WI10）决定这些点能否等价实现。
- **源码证据**：
  - `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/stock/StockMoveBookkeeper.java`（乐观锁过账）
  - `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/trace/TraceChainQuery.java`（批次追溯全量聚合，`QueryBean`）
  - `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/FifoCostingStrategy.java`（层扫描过滤键）
- **严重度**：中（≈P1）——无语义级阻塞，但性能等价依赖 host 侧查询/下推能力，追溯全量聚合在数据规模上是真实风险点。
- **对应 WI**：WI21（`04-data-scale-and-performance.md`）。
- **候选方向**：查询收窄到 kernel trait + 下推/流式聚合替代全量物化（见 §3-D4）。

### N1 报表与批量导出跨模块 Report BizModel（新发现，待立项，中）

- **描述**：各业务模块普遍存在独立的报表服务类（`report/ErpHrReportBizModel.java`、`report/ErpMfgReportBizModel.java`、`report/ErpAstReportBizModel.java` 等），模式为「ORM 聚合查询 + 跨模块关联 + 输出格式化」。MoonBit 侧既无宿主报表设施，也没有平台层 D7（序列化/Excel）的对应物落地；roadmap 未单列此项，属 WI19/WI21 交界，标「待立项」（不改 roadmap）。
- **源码证据**：
  - `/Users/abc/app/nop-app-erp/module-hr/erp-hr-service/src/main/java/app/erp/hr/service/report/ErpHrReportBizModel.java`
  - `/Users/abc/app/nop-app-erp/module-manufacturing/erp-mfg-service/src/main/java/app/erp/mfg/service/report/ErpMfgReportBizModel.java`
  - `/Users/abc/app/nop-app-erp/module-assets/erp-ast-service/src/main/java/app/erp/ast/service/report/ErpAstReportBizModel.java`
- **严重度**：中（≈P1）——跨模块聚合查询面广，且依赖尚未立项的输出格式能力。
- **对应 WI**：待立项。
- **候选方向**：报表裁剪为「查询聚合」纯函数层，格式化输出交 host 侧（见 §3-N1）。

### N2 多语言 i18n 资源横切（新发现，待立项，低）

- **描述**：每个 `*-meta` / `*-web` 工具的 `src/main/resources/_vfs/i18n/<locale>/` 下有成对（原件 + `_` 前缀副本）的 `*.i18n.yaml`（如 `erp-pur.i18n.yaml` 与 `erp-pur-web.i18n.yaml`，locale 含 `zh-CN` 与 `en`）；xmeta 内还有 `i18n-en:displayName` 内联属性（见 D3 证据 `ErpSalOrder.xmeta` 第 108 行）。资源量大但形状简单：机械替换为静态查找表即可，难点只在生成器要一并处理内联属性。
- **源码证据**：
  - `/Users/abc/app/nop-app-erp/module-purchase/erp-pur-meta/src/main/resources/_vfs/i18n/zh-CN/erp-pur.i18n.yaml`
  - `/Users/abc/app/nop-app-erp/module-purchase/erp-pur-web/src/main/resources/_vfs/i18n/en/_erp-pur-web.i18n.yaml`
- **严重度**：低（≈P2）——纯资源映射，无语义风险，工作量由生成器吸收。
- **对应 WI**：待立项。
- **候选方向**：编译为静态查找表并入 D1 生成器（见 §3-N2）。

## 5. 验证计划与验收标准

- 每条证据路径均已 `ls`/`grep` 核验存在（本文件撰写过程中逐条核验；抽查记录见 §6）。
- 证据路径不得落在 `_tmp/`、`_dump/`、`tmp/`、`test-results/`、`target/`、`dist/`、`node_modules/` 下——本文全部证据路径已满足。本仓可复现验证包位于 `examples/prototypes/porting_verify/`（根 moon.mod 内的包，不在上述排除目录）；原 gitignore 内的 domain-delta / voucher-cost / state-machine-auth / data-scale 验证 scratch 已于 2026-12-26 迁移入库为 `porting_verify/` 下同名 snake_case 包。
- `node tools/check-doc-references.mjs`、`node tools/check-doc-timeliness.mjs`、`node tools/check-docs-garbled.mjs` 全部 exit 0（机械门）。
- 后续 WI18–WI21 立项时，本文各难点的证据路径应可被其对应难点文档第 8 节直接复用。

## 6. 抽查记录（5 条证据路径核验）

| # | 抽查路径 | 核验方式 | 结果 |
| --- | --- | --- | --- |
| 1 | `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/entity/ErpFinVoucherBizModel.java` | `grep -n 'debit\|compareTo'` 命中第 217–238 行借贷平衡断言 | 存在 [V] |
| 2 | `/Users/abc/app/nop-app-erp/state-machines/fin-voucher.fsm.xml` | `head` 读到 `DRAFT→POSTED` 轴与 `when ctx.debitTotal == ctx.creditTotal` | 存在 [V] |
| 3 | `/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/stock/StockMoveBookkeeper.java` | `grep -n 'IOrmSession\|tryUpdateWithVersionCheck'` 命中第 32/237/272 行 | 存在 [V] |
| 4 | `/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/_ErpFinVoucher.xbiz` | `head` 读到 `biz-gen:DefaultBizGenExtends` 生成链 | 存在 [V] |
| 5 | `/Users/abc/app/nop-app-erp/module-sales/erp-sal-meta/src/main/resources/_vfs/erp/sal/model/ErpSalOrder/_ErpSalOrder.xmeta` | `grep -n 'approveStatus'` 命中第 108 行 | 存在 [V] |

## 7. 风险与未决点

- 736×2 组模型的生成策略（编译期翻译 vs 运行期解释的裁剪程度）未定，直接影响 WI18 的 API 形状与后续全部业务 WI 的工作量——应在 WI18 最先锁定。
- 平台层 D3（BigDecimal ↔ MoonBit Decimal 逐操作对齐）未决，D2 的全部金额算法语义等价依赖其结论。
- `x:gen-extends`/`x:post-extends` 生成链的标准动作集合（`biz-gen.xlib`）依赖平台层 xlib 能力（WI7/WI12）落地程度，存在返工点。
- 追溯聚合（`TraceChainQuery.batchTrace`）的数据量上限未知；性能等价的验收标准需在 WI21 与真实数据规模核对。

## 8. 证据

- 模型栈：`/Users/abc/app/nop-app-erp/module-finance/erp-fin-meta/src/main/resources/_vfs/erp/fin/model/ErpFinAccountingPeriod/ErpFinAccountingPeriod.xmeta`；`/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/_ErpFinVoucher.xbiz`；`/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/ErpFinVoucher.xbiz`；`/Users/abc/app/nop-app-erp/app-erp-all/src/main/resources/_vfs/_delta/default/`；`/Users/abc/app/nop-app-erp/module-finance/erp-fin-codegen/src/test/java/app/erp/fin/codegen/ErpFinCodeGen.java`（模型计数：xbiz 736 组、xmeta 736 组，`find .../src/main/resources | grep -v target` 实测）
- 凭证/成本/库存算法：`/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/entity/ErpFinVoucherBizModel.java`；`/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/FifoCostingStrategy.java`；`/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/CostMethodResolver.java`；`/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/costing/LandedCostAllocationEngine.java`；`/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/stock/StockMoveBookkeeper.java`；`/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/fx/ExchangeRevaluationService.java`
- 状态机/审批/权限：`/Users/abc/app/nop-app-erp/state-machines/fin-voucher.fsm.xml`；`/Users/abc/app/nop-app-erp/state-machines/sal-approval.fsm.xml`；`/Users/abc/app/nop-app-erp/state-machines/inv-move.fsm.xml`；`/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/java/app/erp/fin/service/statemachine/ErpFinVoucherDocumentStateMachine.java`；`/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/statemachine/ErpInvStockMoveStateMachine.java`；`/Users/abc/app/nop-app-erp/module-finance/erp-fin-service/src/main/resources/_vfs/erp/fin/auth/erp-fin.data-auth.xml`；`/Users/abc/app/nop-app-erp/module-finance/erp-fin-web/src/main/resources/_vfs/erp/fin/auth/erp-fin.action-auth.xml`；`/Users/abc/app/nop-app-erp/module-sales/erp-sal-meta/src/main/resources/_vfs/erp/sal/model/ErpSalOrder/_ErpSalOrder.xmeta`
- 数据规模与性能：`/Users/abc/app/nop-app-erp/module-inventory/erp-inv-service/src/main/java/app/erp/inv/service/trace/TraceChainQuery.java`
- 新发现 N1：`/Users/abc/app/nop-app-erp/module-hr/erp-hr-service/src/main/java/app/erp/hr/service/report/ErpHrReportBizModel.java`；`/Users/abc/app/nop-app-erp/module-manufacturing/erp-mfg-service/src/main/java/app/erp/mfg/service/report/ErpMfgReportBizModel.java`；`/Users/abc/app/nop-app-erp/module-assets/erp-ast-service/src/main/java/app/erp/ast/service/report/ErpAstReportBizModel.java`
- 新发现 N2：`/Users/abc/app/nop-app-erp/module-purchase/erp-pur-meta/src/main/resources/_vfs/i18n/zh-CN/erp-pur.i18n.yaml`；`/Users/abc/app/nop-app-erp/module-purchase/erp-pur-web/src/main/resources/_vfs/i18n/en/_erp-pur-web.i18n.yaml`
