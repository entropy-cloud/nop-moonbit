# moonbit-guide 索引

> 这是 `docs/moonbit-guide/` 的唯一入口。文档按主题分目录，本文件负责四种路由：**任务 → 主题 → 关键词 → 阅读路径**。
> 状态图例：✅ 已完成 · 🚧 编写中 · ⏳ 计划中（见 `docs/roadmaps/moonbit-guide-roadmap.md`）

## 0. 60 秒用法

- 有具体任务：查 §1「按任务路由」。
- 想按主题浏览：查 §2「目录」。
- 已经知道关键词（如 `lexscan`、`extend`、`raise`、`native-stub`）：查 §4「关键词」。
- 第一次让 AI 接手这个仓库：按 §5「阅读路径」走。
- 每条“必须/禁止”结论的证据等级：`[V]` 本仓库实测 · `[S]` 官方文档/源码 · `[U]` 未验证。

## 1. 按任务路由

| 我要… | 读这个 |
| --- | --- |
| 第一次了解 MoonBit / 这套指南 | [00-introduction.md](00-introduction.md) ✅ |
| 写一个解析器（JSON/DSL/配置文件） | [01-parsing/parser-landscape.md](01-parsing/parser-landscape.md) ✅ |
| 写第一个解析器（可运行端到端样例） | [01-parsing/parser-walkthrough.md](01-parsing/parser-walkthrough.md) ✅ |
| 决定手写 RD / moonyacc / tree-sitter / 增量 CST | [01-parsing/parser-landscape.md](01-parsing/parser-landscape.md) ✅ |
| 移植 XLang（nop-xlang / flux-xlang） | [01-parsing/xlang-porting.md](01-parsing/xlang-porting.md) ✅ |
| 建 CST、错误恢复、增量重解析 | [01-parsing/cst-and-incremental.md](01-parsing/cst-and-incremental.md) ✅ |
| 用 moonlex / moonyacc | [01-parsing/parser-generators.md](01-parsing/parser-generators.md) ✅ |
| 写解释器 / 字节码 VM | [01-parsing/vm-and-interpreter.md](01-parsing/vm-and-interpreter.md) ✅ |
| 移植 Delta 结构合并 | [01-parsing/delta-merge.md](01-parsing/delta-merge.md) ✅ |
| 定义类型、枚举、模式匹配 | [02-language/types-and-patterns.md](02-language/types-and-patterns.md) ✅ |
| 处理错误、`raise`、`suberror`、`noraise` | [02-language/errors-and-effects.md](02-language/errors-and-effects.md) ✅ |
| 写 trait / 泛型 / 控制可见性 | [02-language/generics-traits-visibility.md](02-language/generics-traits-visibility.md) ✅ |
| 搞清 `mut`、视图、集合语义 | [02-language/mutability-views-collections.md](02-language/mutability-views-collections.md) ✅ |
| 处理 String/Bytes/JSON/XML | [02-language/strings-bytes-json-xml.md](02-language/strings-bytes-json-xml.md) ✅ |
| 组织包、写 moon.mod / moon.pkg | [03-engineering/packages-and-build.md](03-engineering/packages-and-build.md) ✅ |
| 写测试（黑盒/白盒/快照/属性/文档测试） | [03-engineering/testing.md](03-engineering/testing.md) ✅ |
| 做 FFI、选后端、导出 wasm | [03-engineering/ffi-and-backends.md](03-engineering/ffi-and-backends.md) ✅ |
| 写 async / 并发代码 | [03-engineering/async-and-concurrency.md](03-engineering/async-and-concurrency.md) ✅ |
| 优化性能、跑 benchmark、看 profile | [03-engineering/performance.md](03-engineering/performance.md) ✅ |
| 调试编译错误 / 运行期 panic | [03-engineering/debugging.md](03-engineering/debugging.md) ✅ |
| 打包、发布到 mooncakes.io | [03-engineering/publishing.md](03-engineering/publishing.md) ✅ |
| 把 Java/Spring 代码映射到 MoonBit | [04-porting/java-to-moonbit.md](04-porting/java-to-moonbit.md) ✅ |
| 把 TS/React 代码映射到 MoonBit | [04-porting/ts-react-to-moonbit.md](04-porting/ts-react-to-moonbit.md) ✅ |
| 看 nop-xlang / flux kernel 的具体映射 | [04-porting/nop-xlang-flux-mapping.md](04-porting/nop-xlang-flux-mapping.md) ✅ |
| 理解 nop 平台整体包含什么 | [05-nop-platform/platform-landscape.md](05-nop-platform/platform-landscape.md) ✅ |
| 理解 Nop 内核（IoC/配置/插件/启动） | [05-nop-platform/kernel-core.md](05-nop-platform/kernel-core.md) ✅ |
| 理解模型驱动、ORM 模型与代码生成 | [05-nop-platform/model-first-and-codegen.md](05-nop-platform/model-first-and-codegen.md) ✅ |
| 理解 ORM 运行时、EQL 与事务 | [05-nop-platform/persistence-and-orm.md](05-nop-platform/persistence-and-orm.md) ✅ |
| 理解服务框架、GraphQL 与三层权限 | [05-nop-platform/service-framework.md](05-nop-platform/service-framework.md) ✅ |
| 复用/移植业务模块（规则、流处理、工作流、报表、元数据） | [05-nop-platform/reusable-modules.md](05-nop-platform/reusable-modules.md) ✅ |
| 理解双宿主、集群、集成与可观测性 | [05-nop-platform/hosts-and-runtime.md](05-nop-platform/hosts-and-runtime.md) ✅ |
| 复用 AI 子系统与开发者工具链 | [05-nop-platform/ai-and-tooling.md](05-nop-platform/ai-and-tooling.md) ✅ |
| 理解校验模型与不变式门禁 | [05-nop-platform/validation-and-invariants.md](05-nop-platform/validation-and-invariants.md) ✅ |
| 理解网络/协议层（netty/http/mqtt/rpc/codec） | [05-nop-platform/network-and-protocols.md](05-nop-platform/network-and-protocols.md) ✅ |
| 移植规则引擎（决策树/决策矩阵） | [05-nop-platform/rule-engine.md](05-nop-platform/rule-engine.md) ✅ |
| 移植工作流引擎（审批/会签/投票/扫描） | [05-nop-platform/workflow-engine.md](05-nop-platform/workflow-engine.md) ✅ |
| 解析 Excel/OOXML/PDF 或做 record mapping | [05-nop-platform/data-formats-and-records.md](05-nop-platform/data-formats-and-records.md) ✅ |
| 移植流处理 / CEP / GraphIR | [05-nop-platform/stream-engine.md](05-nop-platform/stream-engine.md) ✅ |
| 理解 VFS/资源解析/缓存契约 | [05-nop-platform/resources-and-cache.md](05-nop-platform/resources-and-cache.md) ✅ |
| 理解 DQL/RPC/DTO 与 JSON | [05-nop-platform/query-rpc-dto.md](05-nop-platform/query-rpc-dto.md) ✅ |
| 写 XPL/XLib、处理 `${}` 转义、XPath/XT | [05-nop-platform/xlang-xpl-xpath.md](05-nop-platform/xlang-xpl-xpath.md) ✅ |
| 理解并发控制与事务边界 | [05-nop-platform/concurrency-and-transactions.md](05-nop-platform/concurrency-and-transactions.md) ✅ |
| 查 datav / duckdb / pdf / ai-gateway | [05-nop-platform/remaining-modules.md](05-nop-platform/remaining-modules.md) ✅ |
| 评估/解决某个移植技术难点 | [07-porting-difficulties/index.md](07-porting-difficulties/index.md) ✅ |
| 理解 ERP 应用（18 域、凭证/成本引擎、Delta 定制） | [06-applications/erp-landscape.md](06-applications/erp-landscape.md) ✅ |
| 理解 IoT 应用（Quarkus、MQTT、CEP、时序库、多租户） | [06-applications/iot-landscape.md](06-applications/iot-landscape.md) ✅ |
| 在大型 Nop 应用项目里工作（AGE、铁律） | [06-applications/app-project-common.md](06-applications/app-project-common.md) ✅ |
| 把业务域移植成 MoonBit kernel | [06-applications/biz-domain-idioms.md](06-applications/biz-domain-idioms.md) ✅ |
| 理解/移植页面渲染管线（Flux/AMIS） | [06-applications/frontend-rendering.md](06-applications/frontend-rendering.md) ✅ |
| 调研 MoonBit Web/服务框架生态、做 HTTP/数据库/GraphQL 服务方案 | [08-web-frameworks/00-index.md](08-web-frameworks/00-index.md) ✅（11/11 完成） |
| 把验证原型提升为可发布 module（流程/门禁/陷阱） | [09-nop-porting-practices.md](09-nop-porting-practices.md) ✅ |
| 选定逐 module 验证命令口径（`-p` 包级形态） | [09-nop-porting-practices.md](09-nop-porting-practices.md) §2 |
| 判断某后端缺测试是拒选还是覆盖缺口（`supported_targets`/计数口径） | [09-nop-porting-practices.md](09-nop-porting-practices.md) §3 |
| 划分离线/live 测试边界、统一值谱系（第二套值模型收敛） | [09-nop-porting-practices.md](09-nop-porting-practices.md) §7/§8 |

## 2. 目录

```
docs/moonbit-guide/
├── index.md                          ← 你在这里
├── README.md                         ✅ 目录说明（入口索引见 index.md）
├── 00-introduction.md                ✅ MoonBit 使用介绍（移植视角）
├── 01-parsing/                       解析与语言实现
│   ├── parser-landscape.md           ✅ JSON/XML/tree-sitter/增量/生成器全景
│   ├── parser-walkthrough.md         ✅ 端到端可运行样例（算术表达式 RD）
│   ├── xlang-porting.md              ✅ XLang 移植分析
│   ├── cst-and-incremental.md        ✅ CST、错误恢复、增量解析
│   ├── parser-generators.md          ✅ moonlex / moonyacc
│   ├── vm-and-interpreter.md         ✅ Executable 层次 → enum VM
│   └── delta-merge.md                ✅ Delta 结构合并
├── 02-language/                      语言与类型系统
│   ├── types-and-patterns.md         ✅
│   ├── errors-and-effects.md         ✅
│   ├── generics-traits-visibility.md ✅
│   ├── mutability-views-collections.md ✅
│   └── strings-bytes-json-xml.md     ✅
├── 03-engineering/                   工程与工具链
│   ├── packages-and-build.md         ✅
│   ├── testing.md                   ✅
│   ├── ffi-and-backends.md           ✅
│   ├── async-and-concurrency.md      ✅
│   ├── performance.md                ✅
│   ├── debugging.md                  ✅
│   └── publishing.md                 ✅
├── 04-porting/                       生态对标
│   ├── java-to-moonbit.md            ✅
│   ├── ts-react-to-moonbit.md        ✅
│   └── nop-xlang-flux-mapping.md     ✅
├── 05-nop-platform/                  Nop 平台全景
│   ├── platform-landscape.md        ✅ 模块分组、分层、移植相关性
│   ├── kernel-core.md               ✅ IoC、配置、插件状态机、安全、启动
│   ├── model-first-and-codegen.md   ✅ ORM 模型、xdef/xmeta、codegen、Delta
│   ├── persistence-and-orm.md       ✅ DAO/ORM/EQL/事务/迁移
│   ├── service-framework.md         ✅ BizModel、GraphQL、网关、权限
│   ├── reusable-modules.md          ✅ 规则/流处理/工作流/报表/元数据等
│   ├── hosts-and-runtime.md         ✅ Spring/Quarkus、集群、集成、可观测性
│   ├── ai-and-tooling.md            ✅ nop-ai、tree-sitter、lint、refactor、code index
│   ├── validation-and-invariants.md ✅ 校验模型、不变式门禁
│   ├── network-and-protocols.md     ✅ netty/http/mqtt/rpc/codec
│   ├── rule-engine.md               ✅ 决策树/矩阵、二重 DSL
│   ├── workflow-engine.md           ✅ 审批、会签、状态机、扫描契约
│   ├── data-formats-and-records.md   ✅ Excel/OOXML/PDF/record mapping
│   ├── stream-engine.md             ✅ GraphIR、算子、CEP、SQL 前端
│   ├── resources-and-cache.md       ✅ VFS、分层解析、缓存契约
│   ├── query-rpc-dto.md             ✅ DQL 主子表对齐、RPC、DTO/JSON
│   ├── xlang-xpl-xpath.md           ✅ XPL、转义、XPath、XT Transform
│   ├── concurrency-and-transactions.md ✅ 乐观锁、事务边界、会话缓存
│   └── remaining-modules.md         ✅ datav/duckdb/pdf/ai-gateway
├── 06-applications/                  应用项目（ERP/IoT）
│   ├── erp-landscape.md              ✅ nop-app-erp 技术全景
│   ├── iot-landscape.md              ✅ nop-app-iot 技术全景
│   ├── app-project-common.md         ✅ AGE、开发闭环、实战铁律
│   ├── biz-domain-idioms.md          ✅ 业务域 → MoonBit 映射
│   └── frontend-rendering.md         ✅ Flux/AMIS/View/Page DSL
├── 07-porting-difficulties/          移植技术难点（方案 + 原型，35/35 完成）
│   ├── index.md                     ✅ 难点总表、四项目路由、原型清单
│   ├── template.md                  ✅ 难点文档八节固定模板
│   ├── nop-platform/                ✅ WI2、WI6–WI12（7 篇方案 + 00-inventory）
│   ├── nop-chaos-flux/              ✅ WI3、WI13–WI17（6 篇 + 00-inventory）
│   ├── nop-app-erp/                 ✅ WI4、WI18–WI21（4 篇 + 00-inventory）
│   └── nop-app-iot/                 ✅ WI5、WI22–WI25（4 篇 + 00-inventory）
├── 08-web-frameworks/                Web/服务框架调研与实现（11/11 完成）
    ├── 00-index.md                  ✅ 唯一入口：W1–W11 WI 映射、复用资产指针
    ├── 01…05                        ✅ 矩阵 / 服务端 / 数据访问 / GraphQL 裁决 / 架构总纲
    ├── 06…10                        ✅ minimal_http / pg_crud / fullstack / graphql_schema / graphql_exec
    └── 11-closeout.md               ✅ 完成快照、重开条件表
└── 09-nop-porting-practices.md       ✅ nop 移植工程实践：原型→module 提升流程、验证口径、后端矩阵、测试边界（nop-first-batch WI24 沉淀）
```

> 注：目录树中的 `graphql_schema` token 对应实存文档 `08-web-frameworks/09-graphql-schema.md`；其实现已提升为 `modules/nop-graphql-schema`，示例副本已删除。

## 3. 文档登记表

| 文档 | 主题 | 何时读 | 证据 |
| --- | --- | --- | --- |
| [00-introduction.md](00-introduction.md) | 总览、工具链、生态、移植心智模型 | 第一次进入 | [V]/[S] |
| [README.md](README.md) | 目录用途与外部入口 | 从仓库根进入 | [S] |
| [01-parsing/parser-landscape.md](01-parsing/parser-landscape.md) | 解析器实现的四条路线与选型 | 写/移植解析器 | [S] + 语料实测 |
| [01-parsing/parser-walkthrough.md](01-parsing/parser-walkthrough.md) | 算术表达式的 RD 解析器：词法→AST→求值（不是 JSON/XML/tree-sitter 实现） | 第一次写解析器 | [V] |
| [01-parsing/xlang-porting.md](01-parsing/xlang-porting.md) | XLang 分层移植顺序与方案 | 移植 XLang | [S] + 源码实测 |
| [01-parsing/cst-and-incremental.md](01-parsing/cst-and-incremental.md) | 绿色树、interner、事件流、错误恢复、增量 | 建 CST/编辑器 | [S] |
| [01-parsing/parser-generators.md](01-parsing/parser-generators.md) | moonlex/moonyacc 用法与取舍 | 用生成器 | [S] |
| [01-parsing/vm-and-interpreter.md](01-parsing/vm-and-interpreter.md) | 类层次 → enum + match、解释器循环、性能 | 移植 exec/VM | [S] |
| [01-parsing/delta-merge.md](01-parsing/delta-merge.md) | DeltaDiffer/Merger 算法与顺序规则 | 移植 delta | [S] |
| [02-language/types-and-patterns.md](02-language/types-and-patterns.md) | struct/enum/模式匹配/derive/整数宽度 | 写代码 | [S]/[V] |
| [02-language/errors-and-effects.md](02-language/errors-and-effects.md) | checked errors、raise/catch/try!/noraise、raise?、Java 对照 | 写错误处理 | [S]/[V] |
| [02-language/generics-traits-visibility.md](02-language/generics-traits-visibility.md) | 泛型约束、trait、extend、可见性 | 设计 API | [S]/[V] |
| [02-language/mutability-views-collections.md](02-language/mutability-views-collections.md) | `let mut`、`mut` 字段、视图、Array/Map | 处理数据 | [S]/[V] |
| [02-language/strings-bytes-json-xml.md](02-language/strings-bytes-json-xml.md) | UTF-16 String、Bytes、@json、XML | 文本/数据 | [S]/[V] |
| [03-engineering/packages-and-build.md](03-engineering/packages-and-build.md) | module/package/import/pkgtype/targets/依赖/后端 | 建项目 | [S]/[V] |
| [03-engineering/testing.md](03-engineering/testing.md) | 黑盒/白盒/快照/属性/文档测试/覆盖率/移植 | 写测试 | [S]/[V] |
| [03-engineering/ffi-and-backends.md](03-engineering/ffi-and-backends.md) | extern C/JS、native-stub、foreign_library、四后端 | 接宿主 | [S]/[V] |
| [03-engineering/async-and-concurrency.md](03-engineering/async-and-concurrency.md) | async/await-free、task group、取消、Java/TS 对照 | 写并发 | [S]/[V] |
| [03-engineering/performance.md](03-engineering/performance.md) | bench、profile、wasm-opt、数据结构选择 | 优化 | [S]/[V] |
| [03-engineering/debugging.md](03-engineering/debugging.md) | moon explain、moon ide、最小复现、错误码表 | 修错 | [S]/[V] |
| [03-engineering/publishing.md](03-engineering/publishing.md) | moon package/publish、版本、mooncakes | 发布 | [S]（发布未执行 `[U]`） |
| [04-porting/java-to-moonbit.md](04-porting/java-to-moonbit.md) | Java/Spring/Jackson/JDBC/JUnit → MoonBit | 从 nop 移植 | [S]/[V] |
| [04-porting/ts-react-to-moonbit.md](04-porting/ts-react-to-moonbit.md) | TS/Zustand/Vitest/pnpm → MoonBit、kernel+UI 分层 | 从 nop-chaos 移植 | [S]/[V] |
| [04-porting/nop-xlang-flux-mapping.md](04-porting/nop-xlang-flux-mapping.md) | nop-xlang 与 flux 的概念映射、共享 kernel | 两项目对照 | [S]/[V] |
| [05-nop-platform/platform-landscape.md](05-nop-platform/platform-landscape.md) | nop-entropy 全模块分组、分层、移植相关性、ERP/IoT 定位 | 全面理解 nop 平台 | [S] + 源码实测 |
| [05-nop-platform/kernel-core.md](05-nop-platform/kernel-core.md) | IoC/bean 容器、配置源、插件六态状态机、安全、启动 | 理解或移植内核机制 | [S] |
| [05-nop-platform/model-first-and-codegen.md](05-nop-platform/model-first-and-codegen.md) | ORM 模型双类型维度、xdef/xmeta、codegen 链、Delta 定制 | 改模型或移植生成器 | [S] |
| [05-nop-platform/persistence-and-orm.md](05-nop-platform/persistence-and-orm.md) | EQL 语言前端、DAO/ORM 运行时边界、事务、租户/逻辑删除 | 移植数据访问层 | [S] |
| [05-nop-platform/service-framework.md](05-nop-platform/service-framework.md) | BizModel、GraphQL、网关、三层权限、MoonBit 映射 | 理解或移植服务层 | [S] |
| [05-nop-platform/reusable-modules.md](05-nop-platform/reusable-modules.md) | sys/report/rule/batch/dyn/file/retry/tcc/metadata/stream/wf/job/message 的可移植核心 | 选择复用模块 | [S] |
| [05-nop-platform/hosts-and-runtime.md](05-nop-platform/hosts-and-runtime.md) | 双宿主、集群、网络、集成、Micrometer/OTel 默认 | 部署或观测 | [S] |
| [05-nop-platform/ai-and-tooling.md](05-nop-platform/ai-and-tooling.md) | nop-ai、nop-treesitter、lint、refactor、jq、code index、git 工具 | 移植工具链 | [S] |
| [05-nop-platform/validation-and-invariants.md](05-nop-platform/validation-and-invariants.md) | API/xmeta/xdef/record-mapping 校验、可执行不变式门禁 | 设计校验或门禁 | [S] |
| [05-nop-platform/network-and-protocols.md](05-nop-platform/network-and-protocols.md) | HTTP 文件传输契约、MQTT、RPC、codec、netty 边界 | 接网络/协议 | [S] |
| [05-nop-platform/rule-engine.md](05-nop-platform/rule-engine.md) | 决策树/矩阵、谓词与输出双 DSL、Excel、聚合 | 移植规则引擎 | [S] |
| [05-nop-platform/workflow-engine.md](05-nop-platform/workflow-engine.md) | 步骤状态机、会签/加签/投票、条带锁/fencing/扫描、账本保留 | 移植工作流 | [S] |
| [05-nop-platform/data-formats-and-records.md](05-nop-platform/data-formats-and-records.md) | Excel/OOXML/PDF/record 模型与 record-mapping DSL | 处理文档格式 | [S] |
| [05-nop-platform/stream-engine.md](05-nop-platform/stream-engine.md) | GraphIR/normalize、窗口聚合、CEP、SQL 前端、运行时边界 | 移植流处理 | [S] |
| [05-nop-platform/resources-and-cache.md](05-nop-platform/resources-and-cache.md) | VFS 分层解析、Delta 资源、ICache 原子性契约 | 资源/缓存 | [S] |
| [05-nop-platform/query-rpc-dto.md](05-nop-platform/query-rpc-dto.md) | DQL 三层查询、主子表维度对齐、RPC 三层模型、DTO/Message Bean | 查询与跨进程 | [S] |
| [05-nop-platform/xlang-xpl-xpath.md](05-nop-platform/xlang-xpl-xpath.md) | XPL 模板与求值、`${}` 上下文转义、XPath 子集、XT Transform | 写模板或移植树转换 | [S] |
| [05-nop-platform/concurrency-and-transactions.md](05-nop-platform/concurrency-and-transactions.md) | 乐观锁 fetch→tryLock、REQUIRES_NEW、Session 缓存 | 并发/事务设计 | [S] |
| [05-nop-platform/remaining-modules.md](05-nop-platform/remaining-modules.md) | datav、duckdb、pdf、ai-gateway 的边界与可移植核心 | 补齐模块 | [S] |
| [06-applications/erp-landscape.md](06-applications/erp-landscape.md) | ERP 的 18 个业务域、跨域架构、8 项定制能力、移植相关性 | 研究大型 Nop 应用 | [S] |
| [06-applications/iot-landscape.md](06-applications/iot-landscape.md) | IoT 分层架构、十域、存储分层、数据流、前端门禁、移植相关性 | 研究 IoT 应用 | [S] |
| [06-applications/app-project-common.md](06-applications/app-project-common.md) | AGE 文档纪律、开发闭环、后端/前端实战铁律 | 进入应用项目 | [S] |
| [06-applications/biz-domain-idioms.md](06-applications/biz-domain-idioms.md) | 实体/服务/状态机/凭证/成本/库存的 MoonBit 设计 | 移植业务域 | [S] |
| [06-applications/frontend-rendering.md](06-applications/frontend-rendering.md) | view.xml → Flux JSON 编译管线、layout DSL、NormalizeAction | 改页面或移植页面生成 | [S] |
| [07-porting-difficulties/index.md](07-porting-difficulties/index.md) | 四个源项目的移植难点、方案与原型 | 评估/解决移植难点 | [V]/[S] |
| [07-porting-difficulties/template.md](07-porting-difficulties/template.md) | 每个难点文档的固定八节模板与填写指引 | 新建难点文档 | [S] |
| [07-porting-difficulties/nop-platform/README.md](07-porting-difficulties/nop-platform/README.md) | nop 平台难点（WI2、WI6–WI12）WI 交付物路由（已交付） | 移植 nop 平台 | ✅ |
| [07-porting-difficulties/nop-chaos-flux/README.md](07-porting-difficulties/nop-chaos-flux/README.md) | flux 难点（WI3、WI13–WI17）WI 交付物路由（已交付） | 移植 flux | ✅ |
| [07-porting-difficulties/nop-app-erp/README.md](07-porting-difficulties/nop-app-erp/README.md) | ERP 难点（WI4、WI18–WI21）WI 交付物路由（已交付） | 移植 ERP | ✅ |
| [07-porting-difficulties/nop-app-iot/README.md](07-porting-difficulties/nop-app-iot/README.md) | IoT 难点（WI5、WI22–WI25）WI 交付物路由（已交付） | 移植 IoT | ✅ |
| [08-web-frameworks/00-index.md](08-web-frameworks/00-index.md) | Web/服务框架调研总入口：WI→交付物映射、状态图例（已交付） | 进入 Web 框架调研 | ✅ |
| [08-web-frameworks/01-ecosystem-matrix.md](08-web-frameworks/01-ecosystem-matrix.md) | MoonBit Web 生态能力矩阵：官方/社区/生态三域逐项取证 | 查生态库可用性 | ✅ |
| [08-web-frameworks/02-server-models.md](08-web-frameworks/02-server-models.md) | async/http 两版 handler、moonback 路由/中间件/TypedKey、warren 工作流深读 | 选服务骨架 | [V] |
| [08-web-frameworks/03-data-access.md](08-web-frameworks/03-data-access.md) | postgres.mbt client/pgpool/事务流语义、wasm-gc 切分线源码实证 | 选数据访问组件 | [V] |
| [08-web-frameworks/04-graphql-orm-status.md](08-web-frameworks/04-graphql-orm-status.md) | moongql/moonorm 实证、自研范围与 ORM 复用裁决（重开条件在案） | GraphQL/ORM 选型 | [V] |
| [08-web-frameworks/05-recommended-architecture.md](08-web-frameworks/05-recommended-architecture.md) | 五层架构裁决 + 后端矩阵（dual-scheduler 前的架构基线） | 搭建服务时 | [V] |
| [08-web-frameworks/06-minimal-http.md](08-web-frameworks/06-minimal-http.md) | moonback 最小 HTTP 服务示例（含真机冒烟与后端矩阵） | 起一个服务 | [V] |
| [08-web-frameworks/07-pg-crud.md](08-web-frameworks/07-pg-crud.md) | 真实 PostgreSQL CRUD + SqlDesc 读路径绑定 + 缺口裁决 | 接数据库 | [V] |
| [08-web-frameworks/08-fullstack-notes.md](08-web-frameworks/08-fullstack-notes.md) | fullstack SSR+hydration 示例、warren 0.6.1 工作流、dual-scheduler Decision | 做 fullstack | [V] |
| [08-web-frameworks/09-graphql-schema.md](08-web-frameworks/09-graphql-schema.md) | GraphQL schema 子集 parser（四后端 20/20、EBNF、错误模型） | 解析 schema | [V] |
| [08-web-frameworks/10-graphql-exec.md](08-web-frameworks/10-graphql-exec.md) | executor + resolver 注册表 + postgres resolver（真库 7/7、缺口裁决表） | 做查询执行 | [V] |
| [08-web-frameworks/11-closeout.md](08-web-frameworks/11-closeout.md) | 完成快照、46 测试交付清单、11 行重开条件表、后续建议 | 收口/回顾 | [V] |
| [09-nop-porting-practices.md](09-nop-porting-practices.md) | 原型→module 提升五步流程、包级 `-p` 验证口径、`supported_targets` 拒选语义与计数口径、pub impl 可见性、只读 suberror API 面、workspace 未发布成员 import/pin、离线/live 测试分拆、值模型单一谱系 | 提升/验证/移植适配层时 | [V] |

## 4. 关键词

| 关键词 | 文档 |
| --- | --- |
| `lexscan` / `lexmatch` / 正则字面量 | 01-parsing/parser-landscape.md |
| 递归下降 / lookahead / AST / 求值 | [parser-walkthrough.md](01-parsing/parser-walkthrough.md) |
| ANTLR / 递归下降 / LL(k) / LR(1) | [parser-landscape.md](01-parsing/parser-landscape.md), [parser-generators.md](01-parsing/parser-generators.md) |
| tree-sitter / 增量 / CST / 绿色树 | [parser-landscape.md](01-parsing/parser-landscape.md), [cst-and-incremental.md](01-parsing/cst-and-incremental.md) |
| `moonlex` / `moonyacc` | [parser-generators.md](01-parsing/parser-generators.md) |
| `raise` / `suberror` / `catch` / `noraise` / `try!` | [errors-and-effects.md](02-language/errors-and-effects.md) |
| `#derive` / `extend` / `pub(all)` / `internal` | [generics-traits-visibility.md](02-language/generics-traits-visibility.md) |
| `StringView` / `Bytes` / `to_owned` | [mutability-views-collections.md](02-language/mutability-views-collections.md) |
| `moon.mod` / `moon.pkg` / `pkgtype` / `supported_targets` | [packages-and-build.md](03-engineering/packages-and-build.md) |
| `_test.mbt` / `_wbtest.mbt` / `inspect` / `--update` | [testing.md](03-engineering/testing.md) |
| `extern "C"` / `extern "js"` / `native-stub` / `foreign_library` | [ffi-and-backends.md](03-engineering/ffi-and-backends.md) |
| `async` / `with_task_group` / `nocancel` | [async-and-concurrency.md](03-engineering/async-and-concurrency.md) |
| HTTP 服务 / moonback / http_router / WebSocket / TLS | [08-web-frameworks/00-index.md](08-web-frameworks/00-index.md), [01-ecosystem-matrix.md](08-web-frameworks/01-ecosystem-matrix.md) |
| PostgreSQL / pgpool / sqlite3 / wasm-gc 无 socket | [01-ecosystem-matrix.md](08-web-frameworks/01-ecosystem-matrix.md) |
| Spring / IoC / JDBC / Jackson / JUnit | [java-to-moonbit.md](04-porting/java-to-moonbit.md) |
| nop-entropy / Nop 平台 / Quarkus / BizModel / ORM / ERP / IoT | [platform-landscape.md](05-nop-platform/platform-landscape.md) |
| IoC / BeanContainer / 配置源 / 插件状态机 / HMR | [kernel-core.md](05-nop-platform/kernel-core.md) |
| orm.xml / xdef / xmeta / codegen / Delta 定制 / stdSqlType | [model-first-and-codegen.md](05-nop-platform/model-first-and-codegen.md) |
| EQL / DAO / ORM Session / 事务 / 租户 / 逻辑删除 | [persistence-and-orm.md](05-nop-platform/persistence-and-orm.md) |
| BizModel / GraphQL / 数据权限 / 操作权限 / 多租户 | [service-framework.md](05-nop-platform/service-framework.md) |
| nop-rule / nop-stream / nop-wf / nop-report / nop-metadata / nop-sys | [reusable-modules.md](05-nop-platform/reusable-modules.md) |
| Quarkus / Spring / 集群 / Micrometer / OTel / 可观测性 | [hosts-and-runtime.md](05-nop-platform/hosts-and-runtime.md) |
| nop-ai / tree-sitter / lint / refactor / jq / code index | [ai-and-tooling.md](05-nop-platform/ai-and-tooling.md) |
| validation / invariant guard / baseline 快照 | [validation-and-invariants.md](05-nop-platform/validation-and-invariants.md) |
| netty / HTTP / MQTT / RPC / codec / 断点续传 | [network-and-protocols.md](05-nop-platform/network-and-protocols.md) |
| 规则引擎 / 决策树 / 决策矩阵 / Excel 规则 | [rule-engine.md](05-nop-platform/rule-engine.md) |
| 工作流 / 会签 / 加签 / 投票 / 条带锁 / fencing | [workflow-engine.md](05-nop-platform/workflow-engine.md) |
| Excel / OOXML / PDF / record / record-mapping / tablesaw | [data-formats-and-records.md](05-nop-platform/data-formats-and-records.md) |
| GenReverseMappings 反向名 split 语义、JS split 空侧陷阱 | [data-formats-and-records.md](05-nop-platform/data-formats-and-records.md) |
| nop-stream / CEP / GraphIR / 窗口 / 背压 | [stream-engine.md](05-nop-platform/stream-engine.md) |
| VFS / _vfs / Delta 资源 / ICache / 缓存淘汰 | [resources-and-cache.md](05-nop-platform/resources-and-cache.md) |
| QueryBean / DQL / 主子表 / RPC / /px/ / DTO / Message Bean | [query-rpc-dto.md](05-nop-platform/query-rpc-dto.md) |
| XPL / xlib / xgen / `${}` 转义 / XPath / XT | [xlang-xpl-xpath.md](05-nop-platform/xlang-xpl-xpath.md) |
| 乐观锁 / version / REQUIRES_NEW / Session 缓存 | [concurrency-and-transactions.md](05-nop-platform/concurrency-and-transactions.md) |
| datav / duckdb / pdf / ai-gateway / failover | [remaining-modules.md](05-nop-platform/remaining-modules.md) |
| `Array::sort` / 排序确定性 / canonical 序 / 指纹 | [mutability-views-collections.md](02-language/mutability-views-collections.md), [09-nop-porting-practices.md](09-nop-porting-practices.md) |
| Int32 / 移位 / 取模 32 / 回绕 | [types-and-patterns.md](02-language/types-and-patterns.md), [09-nop-porting-practices.md](09-nop-porting-practices.md) |
| 声明未消费 / declared-unconsumed / 语义镜像 / 注入闭包 / 降级表 | [09-nop-porting-practices.md](09-nop-porting-practices.md) |
| ERP / 凭证引擎 / 成本引擎 / 18 域 | [erp-landscape.md](06-applications/erp-landscape.md) |
| IoT / MQTT / CEP / TDengine / 时序存储 / 设备影子 | [iot-landscape.md](06-applications/iot-landscape.md) |
| AGE 文档纪律 / 模型驱动闭环 / 返工铁律 | [app-project-common.md](06-applications/app-project-common.md) |
| 状态机 / 凭证引擎 / 成本引擎 / 库存三层 / 业务域移植 | [biz-domain-idioms.md](06-applications/biz-domain-idioms.md) |
| Flux / AMIS / view.xml / page.yaml / layout DSL / GenPage | [frontend-rendering.md](06-applications/frontend-rendering.md) |
| 移植难点 / 错误模型 / 原型 / 方案取舍 | [07-porting-difficulties/index.md](07-porting-difficulties/index.md) |
| 原型提升 / module 发布 / `moon work sync` / pin 一致性 | [09-nop-porting-practices.md](09-nop-porting-practices.md), [packages-and-build.md](03-engineering/packages-and-build.md) |
| `supported_targets` / 拒选 / unsupported 计数 / 后端矩阵 | [09-nop-porting-practices.md](09-nop-porting-practices.md), [ffi-and-backends.md](03-engineering/ffi-and-backends.md) |
| 离线测试 / live 面 / `Row` / `GenericClient` / 值谱系 / `SqlValue` / `SqlDesc` | [09-nop-porting-practices.md](09-nop-porting-practices.md) |
| `pub impl` / trait impl 可见性 / 只读 suberror | [09-nop-porting-practices.md](09-nop-porting-practices.md), [generics-traits-visibility.md](02-language/generics-traits-visibility.md), [errors-and-effects.md](02-language/errors-and-effects.md) |
| React / zustand / Vitest / pnpm | [ts-react-to-moonbit.md](04-porting/ts-react-to-moonbit.md) |

## 5. 阅读路径

- **AI 新会话第一次接手**：[00-introduction.md](00-introduction.md) → 本索引 → [docs/architecture/moonbit-dev-guide.md](../architecture/moonbit-dev-guide.md)（G1–G30）→ 任务相关专题。
- **移植 XLang**：[parser-landscape.md](01-parsing/parser-landscape.md) → [xlang-porting.md](01-parsing/xlang-porting.md) → [vm-and-interpreter.md](01-parsing/vm-and-interpreter.md) → [delta-merge.md](01-parsing/delta-merge.md) → [java-to-moonbit.md](04-porting/java-to-moonbit.md)。
- **移植 flux kernel**：[parser-landscape.md](01-parsing/parser-landscape.md) → [ts-react-to-moonbit.md](04-porting/ts-react-to-moonbit.md) → `02-language/*` → [testing.md](03-engineering/testing.md)。
- **写一个新的 MoonBit 库**：[packages-and-build.md](03-engineering/packages-and-build.md) → `02-language/*` → [testing.md](03-engineering/testing.md) → [publishing.md](03-engineering/publishing.md)。
- **调试一次失败**：[debugging.md](03-engineering/debugging.md) → [docs/architecture/moonbit-dev-guide.md](../architecture/moonbit-dev-guide.md) §10。


## 6. 维护规则

- 新增文档必须在 §2 目录、§3 登记表、§1/§4 路由中出现（三者缺一即视为索引不完整）。
- 一个主题只有一个 owner 文档；其它文档只链接，不复制正文。
- 删除/重命名文档时，同一改动内更新本索引与所有引用（`node tools/check-doc-references.mjs` 必须通过）。
- 状态只写在 §3 的“证据”列或目录树图例里，不写第二套状态表。
