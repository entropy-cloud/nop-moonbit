# 07-porting-difficulties 索引

> 这是移植难点文档集的唯一入口。目标：为把 **nop 平台**、**nop-chaos-flux**、**nop-app-erp**、**nop-app-iot** 移植到 MoonBit，逐个技术难点沉淀「调研 + 候选方案 + 推荐方案 + 可运行原型 + 验收标准」。
> 配套 roadmap：[docs/roadmaps/porting-difficulties-roadmap.md](../../roadmaps/porting-difficulties-roadmap.md)（42 个 WI，M1–M9）。

## 0. 60 秒用法

- 新会话冷启动：读本文件 + roadmap，即可知道每个 WI 的交付物路径与当前状态。
- 领到某个 WI：查 §3「全量 WI→交付物映射」找到文档路径 → 复制 [`template.md`](template.md) 到位 → 按八节填写。
- 想按项目看难点：查 §2「按项目路由」，进项目子目录 README。
- 想看可运行原型：查 §4「原型索引」（M6 起才有内容）。
- 状态只在本文件与项目 README 的表格中更新；roadmap 勾选由 coordinator 在验收后执行。

## 1. 状态与证据图例

**状态图例**：

| 图标 | 含义 |
| --- | --- |
| ⏳ 计划中 | WI 已入 roadmap，文档未开始 |
| 🚧 调研 | 问题/证据收集中，尚无推荐方案 |
| 📐 方案 | 推荐方案已定，原型未验证 |
| ✅ 原型已验证 | 原型 `moon check --deny-warn` + `moon test` 通过，验收标准达成 |
| 🚧 验收中 | 交付物已落盘且实测通过、等待 coordinator 验收/roadmap 勾选的过渡态；§3 表中大量使用该复合措辞（可叠加括注，如「🚧 验收中（方案已落盘……）」），勾选状态一律以 roadmap 为准 |

**证据等级**（每条结论必须标注）：

| 等级 | 含义 |
| --- | --- |
| `[V]` | 本仓库实测（代码编译/测试通过，或语料实测复现） |
| `[S]` | 官方文档 / 源码直接支持 |
| `[U]` | 未验证（推断、待确认） |

## 2. 按项目路由

| 项目 | 子目录 | 说明 |
| --- | --- | --- |
| nop-platform（平台层） | [nop-platform/](nop-platform/README.md) | 错误模型、反射替代、值模型、并发事务、持久化、语言前端、序列化（WI2、WI6–WI12） |
| nop-chaos-flux（低代码渲染器） | [nop-chaos-flux/](nop-chaos-flux/README.md) | kernel/UI 分层、状态模型、TS 类型、表达式编译器、测试迁移（WI3、WI13–WI17） |
| nop-app-erp（ERP 业务域） | [nop-app-erp/](nop-app-erp/README.md) | 领域模型与 Delta、凭证成本库存、状态机审批权限、数据规模（WI4、WI18–WI21） |
| nop-app-iot（IoT 业务域） | [nop-app-iot/](nop-app-iot/README.md) | 协议解析、时序存储、CEP 规则引擎、多租户边缘同步（WI5、WI22–WI25） |

## 3. 全量 WI→交付物映射（live roadmap：42 个 WI，M1–M9；下表已落盘映射 WI1–WI35，M1–M7）

状态列与 roadmap Work Item Status 一致（勾选状态以 roadmap 为准，本表仅汇总；截至 2026-12-24：M1–M6 已收口，WI1–WI32 全部交付并在 roadmap 勾选、全 roadmap 已勾 33 项；M7 进行中——WI33 检查已交付且 roadmap 已勾选、行措辞「验收中」实链；WI34 深度审计已交付且回执已登记 roadmap Deep Audit Record、行实链审计文档；WI35 修复审计发现并记录完成总结「验收中」——该行状态保持 ⏳ 计划中，行内 ⏳ 与本前导「验收中」叙述为显式登记的并存口径而非矛盾，行的勾选状态以 roadmap 为准）。计数核对：本表 35 行对应 WI1–WI35（M1–M7）；live roadmap（2026-12-26 重数）现为 **42 个 WI、M1–M9**——M8 反射元数据规范与代码生成（WI36–WI38）、M9 注释元数据提取标准（WI39–WI42，并发会话新增），WI36–WI42 待交付后按 §5 维护规则补登本表。表中尚未落盘的文档路径省略 `.md` 后缀（落盘后改为实链并补全后缀）；仅已交付 WI 的 Owner 文档当前已存在。

| WI | 里程碑 | 交付物 | Owner 路径 | 状态 |
| --- | --- | --- | --- | --- |
| WI1 | M1 | 索引与难点模板（本目录 `index.md` + `template.md` + 四个 README） | `docs/moonbit-guide/07-porting-difficulties/index.md` | 🚧 验收中 |
| WI2 | M1 | [nop-platform 难点清单（含证据与严重度）](nop-platform/00-inventory.md) | `docs/moonbit-guide/07-porting-difficulties/nop-platform/` | 🚧 调研（清单已落盘，验收中） |
| WI3 | M1 | [nop-chaos-flux 难点清单（含证据与严重度）](nop-chaos-flux/00-inventory.md) | `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/` | 🚧 调研（清单已落盘，验收中） |
| WI4 | M1 | [nop-app-erp 难点清单（含证据与严重度）](nop-app-erp/00-inventory.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/` | 🚧 调研（清单已落盘，验收中） |
| WI5 | M1 | [nop-app-iot 难点清单（含证据与严重度）](nop-app-iot/00-inventory.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/` | 🚧 调研（清单已落盘，验收中） |
| WI6 | M2 | [错误模型（Java 异常/ErrorCode → checked errors）](nop-platform/01-error-model.md) | `docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md` | 🚧 验收中（方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI7 | M2 | 无运行时反射（IoC/bean/注解/xmeta → trait/注册表） | [docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection](docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md) | 🚧 验收中 |
| WI8 | M2 | [动态值与数值精度（`Value` enum + 数值策略）](nop-platform/03-value-and-numeric-model.md) | `docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md` | 🚧 验收中（方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI9 | M2 | [并发、异步与事务（结构化并发 + host 事务适配）](nop-platform/04-concurrency-and-transactions.md) | `docs/moonbit-guide/07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md` | 🚧 验收中（方案已落盘，scratch 样例 wasm/js/native 实测通过、wasm-gc async unsupported 已登记；状态以 roadmap 验收为准） |
| WI10 | M2 | [持久化边界（JDBC/DAO/session → kernel + host/moondb）](nop-platform/05-persistence-boundary.md) | `docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md` | 🚧 验收中（方案已落盘，scratch 样例四后端 9/9 实测通过；状态以 roadmap 验收为准） |
| WI11 | M2 | [语言前端（ANTLR → moonyacc/手写 RD；AST/VM）](nop-platform/06-language-frontend.md) | `docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md` | 🚧 验收中（方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI12 | M2 | [序列化、格式与资源（JSON/XML/YAML/Excel、VFS）](nop-platform/07-serialization-and-resources.md) | `docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` | 🚧 验收中（方案已落盘，scratch 样例四后端 10/10 实测通过；状态以 roadmap 验收为准） |
| WI13 | M3 | [Kernel/UI 分层与 wasm 互操作](nop-chaos-flux/01-kernel-ui-split.md) | `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md` | 🚧 验收中（方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI14 | M3 | [状态模型（zustand → 纯 MoonBit 状态变换）](nop-chaos-flux/02-state-model.md) | `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/02-state-model.md` | 🚧 验收中（方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI15 | M3 | [TS 类型系统 → MoonBit（unions/optionals/structural/generics）](nop-chaos-flux/03-ts-types.md) | `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/03-ts-types.md` | 🚧 验收中（方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI16 | M3 | [表达式/公式编译器移植与差分测试](nop-chaos-flux/04-expression-and-compiler.md) | `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md` | 🚧 验收中（方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI17 | M3 | [测试迁移（Vitest 向量 → `moon test` golden）](nop-chaos-flux/05-test-migration.md) | `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/05-test-migration.md` | 🚧 验收中（方案已落盘，scratch 样例四后端 12/12 实测通过；状态以 roadmap 验收为准） |
| WI18 | M4 | [领域模型、Delta 定制与代码生成映射](nop-app-erp/01-domain-model-and-delta.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md` | 🚧 验收中（方案已落盘，scratch 样例四后端 7/7 实测通过；状态以 roadmap 验收为准） |
| WI19 | M4 | [凭证、成本与库存核心算法](nop-app-erp/02-voucher-cost-inventory.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md` | 🚧 验收中（方案已落盘，scratch 样例四后端 12/12 实测通过；状态以 roadmap 验收为准） |
| WI20 | M4 | 状态机、审批与权限 | [03-state-machine-and-auth](nop-app-erp/03-state-machine-and-auth.md) | 🚧 验收中 |
| WI21 | M4 | [数据规模与性能](nop-app-erp/04-data-scale-and-performance.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md` | 🚧 验收中（方案已落盘，scratch 样例四后端 9/9 实测通过；状态以 roadmap 验收为准） |
| WI22 | M5 | [协议解析（MQTT/Modbus/OPC-UA/CoAP）](nop-app-iot/01-protocol-parsing.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md` | 🚧 验收中（方案已落盘，scratch 样例四后端 4/4 实测通过；状态以 roadmap 验收为准） |
| WI23 | M5 | [时序存储与查询下推](nop-app-iot/02-time-series.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md` | 🚧 验收中（方案已落盘，scratch 样例四后端 5/5 实测通过；状态以 roadmap 验收为准） |
| WI24 | M5 | [CEP、规则引擎与设备影子](nop-app-iot/03-cep-rule-shadow.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md` | 🚧 验收中（方案已落盘，scratch 样例独立模块四后端 7/7 实测通过；状态以 roadmap 验收为准） |
| WI25 | M5 | [多租户、边缘同步与吞吐](nop-app-iot/04-tenant-edge-throughput.md) | `docs/moonbit-guide/07-porting-difficulties/nop-app-iot/04-tenant-edge-throughput.md` | 🚧 验收中（方案已落盘，scratch 样例独立模块四后端 9/9 实测通过；状态以 roadmap 验收为准） |
| WI26 | M6 | 原型：错误模型 + `Value` + 数值策略（[examples/prototypes/value_and_errors/](../../../examples/prototypes/value_and_errors/)） | `examples/prototypes/value_and_errors/` | 🚧 验收中（原型已落盘，17 内联测试四后端实测通过；状态以 roadmap 验收为准，不声称 roadmap tick） |
| WI27 | M6 | 原型：EQL 子集（lexer/parser/SQL 生成）（[examples/prototypes/eql_subset/](../../../examples/prototypes/eql_subset/)） | `examples/prototypes/eql_subset/` | 🚧 验收中（原型已落盘，13 内联测试四后端实测通过；状态以 roadmap 验收为准，不声称 roadmap tick） |
| WI28 | M6 | 原型：AST → enum VM（[examples/prototypes/enum_vm/](../../../examples/prototypes/enum_vm/)） | `examples/prototypes/enum_vm/` | 🚧 验收中（原型已落盘，10 内联测试四后端实测通过；状态以 roadmap 验收为准，不声称 roadmap tick） |
| WI29 | M6 | 原型：schema 感知的 delta 合并（[examples/prototypes/delta_merge/](../../../examples/prototypes/delta_merge/)） | `examples/prototypes/delta_merge/` | 🚧 验收中（原型已落盘，8 内联测试四后端实测通过；状态以 roadmap 验收为准，不声称 roadmap tick） |
| WI30 | M6 | 原型：业务状态机 + 凭证平衡（[examples/prototypes/state_machine/](../../../examples/prototypes/state_machine/)） | `examples/prototypes/state_machine/` | 🚧 验收中（原型已落盘，11 内联测试四后端实测通过；状态以 roadmap 验收为准，不声称 roadmap tick） |
| WI31 | M6 | 原型：MQTT 报文 codec（[examples/prototypes/mqtt_codec/](../../../examples/prototypes/mqtt_codec/)） | `examples/prototypes/mqtt_codec/` | 🚧 验收中（原型已落盘，10 内联测试四后端实测通过；状态以 roadmap 验收为准，不声称 roadmap tick） |
| WI32 | M6 | 原型：时序查询模型（[examples/prototypes/ts_query/](../../../examples/prototypes/ts_query/)） | `examples/prototypes/ts_query/` | 🚧 验收中（原型已落盘，9 内联测试四后端实测通过；状态以 roadmap 验收为准，不声称 roadmap tick） |
| WI33 | M7 | [交叉引用与索引一致性检查（本 index §3/§4/五份 README）](index.md) | `docs/moonbit-guide/07-porting-difficulties/index.md` | 🚧 验收中（检查已交付且 roadmap 已勾选；登记 5 项口径漂移见 §5） |
| WI34 | M7 | [全部难点文档与原型的独立深度审计](../../audits/2026/2026-12-24-porting-difficulties-deep-audit.md) | `docs/audits/` | 🚧 验收中（审计已交付，结论「需修复后接受」major:3 minor:6，回执已登记 roadmap Deep Audit Record） |
| WI35 | M7 | 修复审计发现并记录完成总结 | `docs/logs/` | ⏳ 计划中 |

计数说明：上表共 35 行 = M1（WI1–WI5，5）+ M2（WI6–WI12，7）+ M3（WI13–WI17，5）+ M4（WI18–WI21，4）+ M5（WI22–WI25，4）+ M6（WI26–WI32，7）+ M7（WI33–WI35，3），覆盖 WI1–WI35（M1–M7）；M8（WI36–WI38）与 M9（WI39–WI42）见 roadmap，交付后补登本表。

## 4. 原型索引（`examples/prototypes/`）

M6（WI26–WI32）启动前此目录不存在；每个原型落盘后在此登记一行：

| 原型 | 路径 | 对应难点文档 | 验证状态 |
| --- | --- | --- | --- |
| value_and_errors（错误模型 + `Value` + 数值策略） | `examples/prototypes/value_and_errors/` | [01-error-model](nop-platform/01-error-model.md)、[03-value-and-numeric-model](nop-platform/03-value-and-numeric-model.md)（WI26 映射，M6 首个原型） | 🚧 验收中 |
| eql_subset（EQL 子集 lexer/parser/SQL 生成） | `examples/prototypes/eql_subset/` | [05-persistence-boundary](nop-platform/05-persistence-boundary.md)（§6 W-1～W-4 契约）、[06-language-frontend](nop-platform/06-language-frontend.md)（EQL 选型结论 = 手写 RD + 同步点恢复，INV-L4 可执行化）（WI27 映射） | 🚧 验收中 |
| enum_vm（AST → enum VM：编译器 + 解释循环 + 树遍历对拍） | `examples/prototypes/enum_vm/` | [06-language-frontend](nop-platform/06-language-frontend.md)（§6 W-1～W-4 求值契约 + §3 操作码裁决可执行化；WI16 差分向量 30 条对拍）（WI28 映射） | 🚧 验收中 |
| delta_merge（schema 感知 delta 合并：模型表 + DeltaLayer + merge_delta + 生成 struct 对账） | `examples/prototypes/delta_merge/` | [01-domain-model-and-delta](nop-app-erp/01-domain-model-and-delta.md)（§6 验收清单 A-3～A-6 可执行化 + 凭证头 xmeta 基线取样）（WI29 映射） | 🚧 验收中 |
| state_machine（业务状态机 + 凭证平衡：数据驱动 StateTable + 纯转移函数 + 谓词注册表 + 权限检查点） | `examples/prototypes/state_machine/` | [03-state-machine-and-auth](nop-app-erp/03-state-machine-and-auth.md)（§6 验收清单 A-2～A-7 可执行化；fin-voucher 端到端 + sal-approval SoD 谓词，A-1 sal_approval 6 边表经 Non-Goals 披露排除、A-8 属 WI20 交付物）（WI30 映射） | 🚧 验收中 |
| mqtt_codec（MQTT v3.1.1 报文编解码子集：固定头/varint + 帧编解码 + PUBLISH 负载校验（INV-5 metric·value 必填拒收）+ topic 校验/层级匹配/订阅 ACL + 错误分类枚举） | `examples/prototypes/mqtt_codec/` | [01-protocol-parsing](nop-app-iot/01-protocol-parsing.md)（§4 MQTT 行切分线（负载校验/topic 路由/ACL 入 kernel 纯函数，连接/QoS 会话归 host）与 §6 A-10 MQTT 负载向量（IotMqttHandler.parseJsonPayload 语义）可执行化；超出子集差异登记：QoS2/TLS/SUBSCRIBE·SUBACK 编解码/downlink 分块切分归 host）（WI31 映射） | 🚧 验收中 |
| ts_query（时序查询模型：整数除法分桶聚合 + 最新值 rn=1 行号选择 + 双方言下推 SqlDesc（PG ROW_NUMBER 子查询 / TDengine 拉回分桶，全参数化）+ 有界写队列丢弃计数背压 + 双实现对拍向量） | `examples/prototypes/ts_query/` | [02-time-series](nop-app-iot/02-time-series.md)（§4 语义规格（分桶/行号选择/背压/SqlDesc）与 §6 A-1…A-10 中 WI32 落地子集可执行化；真连对拍偏离 owner A-7 字面 exit-0 标准经评审登记 Deferred，R-1 avg ULP 容差口径登记）（WI32 映射） | 🚧 验收中 |

## 5. 维护规则

- 一个难点只写一篇文档，结构固定为 [`template.md`](template.md) 的八节；同一事实不在多处复制。
- WI 文档落盘/状态变化时，同一次改动内更新 §3 映射表与对应项目 README 表。
- 文档中文书写，代码/API 保持英文；结论标证据等级；引用路径写完整。
- 机械门：`node tools/check-doc-references.mjs`、`node tools/check-doc-timeliness.mjs`、`node tools/check-docs-garbled.mjs` 必须通过。

### 已知口径漂移登记（2026-12-24，WI33；登记不回写——下列来源文档为已验收交付物，正文维持验收时点口径）

1. **ERP 顶层 FSM 计数**：`nop-app-erp/00-inventory.md` §摘要表 D3 行与 §D3 描述写「5 个顶层 FSM」；实测 `/Volumes/data2/app/nop-app-erp/state-machines/`（只读语料）顶层为 4 个 `fsm.xml`（fin-voucher/sal-approval/inv-move/ct-contract）+ `generated/` 目录（103 个生成 fsm.xml，见 WI30 交付记录 A-7 抽样）。以「4 顶层 + 103 生成」为准，盘点正文不回写。
2. **flux-formula 测试文件计数 16 vs 18**：`nop-chaos-flux/00-inventory.md` §D4/§D5（及 D4 证据行）写「16 个 `*.test.ts`」（src/ 顶层口径，漏计 `compile/` 下 2 个）；WI17 交付记录（`docs/logs/2026/12-23-porting-difficulties.md` WI17 节「计数校准」）已校准为 18 并在 `nop-chaos-flux/05-test-migration.md` §8 登记口径。此后以 18 为准，盘点 D4/D5 正文不回写。
3. **sal_approval 归属**：sal-approval 审批轴属 nop-app-erp（`nop-app-erp/00-inventory.md` §D3、`nop-app-erp/03-state-machine-and-auth.md`）；WI30 原型（`examples/prototypes/state_machine/`）经 Non-Goals 披露排除其 6 边表落地、A-8 归 WI20 交付物（登记见 `docs/logs/2026/12-23-porting-difficulties.md` WI30 节）。归属勘误已在 WI20 交付时落位，此处留档防回潮。
4. **语料行号引用随行漂移**：盘点/方案中的语料行号（如 `nop-chaos-flux/00-inventory.md` §D4「`parser.ts`，592 行处导出」）为验收时点快照值；语料仓库只读且持续演进，行号存在邻近漂移（nit 级，多处）。不回写正文；后续 WI34 深度审计若需行级引用，以复核时点重验为准。
5. **README 与 index 状态措辞分工（有意，登记备查）**：四份项目 README WI 表用 📐（交付态：方案已落盘且 scratch 样例实测通过），index §3 用 🚧 验收中（验收态：等待 coordinator 验收/roadmap 勾选）；两者描述同一事实的不同阶段，勾选状态一律以 roadmap 为准。该分工为有意设计，各 README 已加口径说明行，不做措辞统一改写。

### 深度审计口径登记（2026-12-24，WI35；登记不回写——下列来源文档为已验收交付物/审计移交清单，正文维持验收时点口径）

1. **原型验证口径（M-2，disposition b）**：`examples/prototypes/` 下 7 个原型包均为同一 `moon.mod`（worktree 根）内的包，非独立 module；`cd examples/prototypes/<pkg> && moon test --target all` 实际解析到模块根并运行全模块测试（字节级验证：任意包目录运行输出与根级一致，四后端 Total 同值——wasm 115 pass、wasm-gc 114+1 unsupported、js 117 pass、native 114+2 unsupported）。「逐包循环」若按包级隔离理解不成立：包级测试计数以包内 `^test` 块实数为准（`grep -c '^test'` 口径，7 包合计 78，全后端 ok）。各方案 plan verify 表中的「逐包循环」绑定注释为已废弃口径，保留命令仅作触发器（全模块测试仍等价执行）。**快照口径（2026-12-26 增补）**：本条 wasm 115 / wasm-gc 114+1 / js 117 / native 114+2 为 2026-12-24 WI 基线快照；2026-12-26 porting_verify 20 包（157 个内联测试）迁移入库后整仓计数上移，现行计数以 `docs/references/moonbit-guide-verification.md`（唯一权威）表头日期的实跑为准。
2. **ts_query SqlValue 绑定值面（M-3）**：`ts_query/model.mbt` 的 `SqlValue` 仅 SVStr/SVInt 两变体，为 WI8 `Value` 的 2 变体最小投影；INV-T5「契约同型」指 `SqlDesc { sql, values }` 的结构形状同型，非绑定值全域同型。WI10 五值全量绑定面（VInt/VDec/VStr/VNull/VBool）已在 eql_subset W-4 原型实测（`examples/prototypes/eql_subset/contract.mbt`）；金额/比率类绑定值超 ts_query 2 变体面时归 eql_subset 全量面承接，ts_query 正文不回写。
3. **flux 测试计数 982→986（m-1）**：`nop-chaos-flux/00-inventory.md` 写「全仓 982 个 test 文件」；实测 `find packages -name "*.test.ts"` = 986（只读语料持续演进）。此后以 986 为准（本条为全仓最新校准，覆盖 WI17 对 flux-formula 16→18 的局部校准口径中的全仓计数），盘点正文不回写。
4. **Value 双谱系终态口径（m-2）**：仓库现存两条 `Value` 谱系并存（各自服务 nop/flux 两 corpus，不合并）：value_and_errors 的 Java/BigDecimal 语义域（VNull/VBool/VInt/VDec/VStr/VList/VMap，承袭 WI8）为主谱系；enum_vm 的 JS 语义域（VNull/VUndef/VBool/VNum/VStr/VList/VObj，承袭 WI16 flux/JS scratch）为语义投影的隔离实例。终态统一（是否收敛）推迟至生产化阶段裁决，本 roadmap 内不做收敛改造。
5. **ErrorKind::Other 收敛责任（m-3）**：value_and_errors 拥有错误分类跨包收敛责任——`ErrorKind { Dao, Eql, Other }` 的收敛面（含 `Other` 吞纳后续新增域错误）由该包维护者扩展维护；其他包按域分立的错误族（mqtt_codec `MqttError` 9 变体、enum_vm `EvalError`、delta_merge `MergeError`/`WriteError`）维持不回写（WI6「按域拆 suberror」范式 + WI31 日志已登记理由），新错误类登记宿主例外即可，不强制并入 ErrorKind。
6. **garbled Σ heuristic 备案（m-6）**：`node tools/check-docs-garbled.mjs` 的 heuristic 曾报 `docs/logs/2026/12-23-porting-difficulties.md` 两处 `Σ`（U+03A3）unexpected-letter；实为 Σdebit/Σcredit 数学语义正当使用，非乱码。机械门 exit 0 维持，备案防后续误判。
