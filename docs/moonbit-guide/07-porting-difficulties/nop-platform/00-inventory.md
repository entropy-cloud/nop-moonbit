# nop-platform 移植难点盘点（证据 + 严重度）

> 源项目：nop · 影响面：平台层（nop-kernel / nop-persistence / nop-format 等） · 证据：`~/app/nop-entropy`（只读取证） · 状态：调研
> 对应 WI：M1-WI2 · 日期：2026-12-23

## 1. 问题

本文盘点把 nop 平台层（Java，约 IoC / XLang / ORM / 事务 / 序列化 / VFS）移植到 MoonBit 时遇到的平台级难点。每个难点给出：难点描述 · 源码证据（绝对路径 + 关键类/文件）· 严重度（高=阻塞语义等价 / 中=需要适配层 / 低=机械替换）· 对应 WI · 候选方向一句话。所有证据路径在引用前已用 `ls`/`grep` 核验存在（见 §6 抽查记录）；证据只取自 `~/app/nop-entropy` 实际源码树，不引用任何 `_tmp/` 副本。

**范围说明**：本文是盘点（inventory），不是方案文档——只回答「难在哪、证据是什么、有多严重、归哪个 WI」，不给出候选方案对比与推荐方案。因此按 [`../template.md`](../template.md) 八节结构填写时**省略「5. MoonBit 代码」节**（盘点阶段无任何原型代码；方案选型留给 WI6–WI12 各自的难点文档），其余各节的职能并入下文的统一表格 + 分难点小节。

### 难点总表

| # | 难点 | 严重度 | 理由 | 对应 WI |
| --- | --- | --- | --- | --- |
| D1 | 错误模型：ErrorCode + 异常继承树 → MoonBit checked errors | 高 | 错误传播是全平台横切契约，异常语义无法机械映射 | WI6 |
| D2 | 无运行时反射：IoC/bean/注解/xmeta 全靠 IClassModel 反射 | 高 | 平台的核心扩展机制整体失效，需换范式 | WI7 |
| D3 | 动态值与数值精度：Object 万能值 + BigDecimal | 高 | 数值精度语义是业务正确性红线 | WI8 |
| D4 | 并发、异步与事务边界 | 高 | 事务边界 + 线程绑定语义是数据一致性红线 | WI9 |
| D5 | 持久化边界：JDBC/DAO/session/懒加载 | 高 | 依赖 host 侧数据库能力，形状需重设计 | WI10 |
| D6 | 语言前端：ANTLR grammar → MoonBit 解析器 | 中 | 有成熟替代路径（moonyacc/手写 RD），工作量大但可行 | WI11 |
| D7 | 序列化、格式与资源：JSON/XML/YAML/Excel + VFS | 中 | 大量格式层代码需重写，但无语义级阻塞 | WI12 |
| N1 | XLang 增量/依赖跟踪与资源缓存（新发现） | 中 | roadmap 未单列，属 WI7/WI12 交界 | 待立项 |
| N2 | Excel/Office 二进制格式栈（新发现） | 中 | 纯 Java 生态格式库无 MoonBit 对应物 | 待立项 |
| N3 | 多租户 ThreadLocal 上下文传播（新发现） | 低 | MoonBit 无线程局部存储，需显式上下文参数 | 待立项 |

## 2. 约束与不变量

1. 错误码体系（`ErrorCode` 注册表、错误消息参数化、`NopException` 源码定位链）在 MoonBit 侧必须保持等价的可定位与可映射能力。
2. 反射替代方案必须覆盖平台所有「按名字取属性/按名字调方法/按注解读元数据」的调用点（bean 工具、序列化、IoC 注入、ORM 实体）。
3. 数值运算必须保持十进制精度语义（金额/汇率场景），不得静默退化为二进制浮点。
4. 事务边界（`txnGroup` 分组、注册/挂起/恢复、提交后回调）语义必须保持，即使并发模型从线程改为 async。
5. 持久化会话（脏检查、懒加载、状态机 `OrmEntityState`）行为不变量在 MoonBit 侧需有等价物或明确裁剪决定。
6. XLang/EQL 语法与执行语义（闭包、运算符重载、SQL 生成）必须可被 MoonBit 解析器/求值器等价覆盖。
7. VFS 协议（`/` 前缀虚拟路径、delta 定制层叠、watch）必须保持，资源加载 API 不得泄漏宿主文件系统差异。

## 3. 候选方向（一句话级，详案留给 WI6–WI12）

- D1：用 MoonBit `enum` + `Result[T, NopError]` 建错误码注册表，错误定位链改为显式结构体字段（见 WI6）。
- D2：以 trait + 静态生成注册表替代反射（xmeta/xdef 描述驱动 + 编译期代码生成），见 WI7。
- D3：定义 `Value` enum（含 `Decimal` 变体，接 moonton decimal 库或自实现 BigDecimal 语义），见 WI8。
- D4：把事务模板改写为 async/结构化并发下的 scoped resource；事务注册表改为单任务作用域 Map，见 WI9。
- D5：把 JDBC/session 边界收窄为 MoonBit kernel trait + host FFI（moondb/宿主驱动），见 WI10。
- D6：以 moonyacc 或手写 RD 重写 `XLangParser.g4`/`Eql.g4`，AST 换 enum，见 WI11。
- D7：JSON/XML/YAML 自写 codec（XNode 树为轴），Excel 走最小 OOXML 子集或 host 侧转换，见 WI12。

## 4. 难点详情（证据 + 严重度 + WI 映射）

### D1 错误模型：ErrorCode + 异常继承树（WI6，高）

- **描述**：平台错误处理建立在 Java 异常机制上：`NopException extends RuntimeException`，携带 `ErrorCode`（错误码 + 描述 + 参数）、源码定位（`ISourceLocationSetter`）、序号去重（`getSeq()`）。异常的隐式传播、cause 链、`try-with-resources` 语义在 MoonBit 中不存在，需整体改为显式 `Result` 传播；同时错误码注册表、消息参数化、跨层错误映射（`ErrorCodeMapping`）必须保留。
- **证据**：
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/NopException.java`（`extends RuntimeException implements IException, ISourceLocationSetter`，`NopException(ErrorCode, Throwable)`）
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/ErrorCode.java`
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/exceptions/ErrorCodeMapping.java`、`ErrorCodeMappingsLoader.java`、`ErrorCodeExtracter.java`
  - 同目录异常族：`NopEvalException`、`NopTimeoutException`、`NopValidateException`、`NopBreakException` 等（`~/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/`）
- **严重度：高**——错误传播是所有模块的横切契约；改 `Result` 会触及每一个函数签名，且异常隐式传播 → 显式传播的语义差异（遗漏传播点）直接破坏语义等价。
- **WI 映射**：WI6（`01-error-model.md`）
- **候选方向**：`enum NopError` + 错误码编译期注册表，源码定位/序号改为 error 结构体显式字段。

### D2 无运行时反射：IoC / bean / 注解 / xmeta（WI7，高）

- **描述**：平台的可扩展性核心是 Java 反射：`IClassModel` 抽象整个类的属性/方法/构造器/注解元数据，`BeanTool`/`BeanPropertyModel` 按名字读写任意对象属性，IoC（`BeanContainer`）按注解扫描与注入，`AnnotationProxy` 动态生成注解实现。MoonBit 无运行时反射、无 class 继承、无动态代理——这一整层必须换范式（元数据描述 + 静态注册/代码生成）。
- **证据**：
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/`（`IClassModel.java`、`ReflectionManager.java`、`IAnnotationData.java`、`impl/ClassModelBuilder.java`、`impl/RecordBeanModelBuilder.java`、`proxy/AnnotationProxy.java`）
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/bean/`（`BeanToolImpl.java`、`BeanPropertyModel.java`、`BeanDiffer.java`、`MapBeanObjectAdapter.java`）
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/ioc/IBeanContainerProvider.java` 与 `annotations/ioc/`（`BeanMethod.java`、`InjectValue.java`）
  - Spring/Quarkus 双容器：`/Users/abc/app/nop-entropy/nop-spring/nop-spring-core-starter/src/main/java/io/nop/spring/core/ioc/NopSpringBeanContainer.java`、`/Users/abc/app/nop-entropy/nop-quarkus/nop-quarkus-core-starter/src/main/java/io/nop/quarkus/core/ioc/NopQuarkusBeanContainer.java`
  - 元描述体系：`/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/`（`ISchema.java`、`IObjMeta.java` 等）
- **严重度：高**——反射是平台所有动态能力的地基（序列化、IoC、ORM 实体访问、脚本取属性都经 `IClassModel`）；没有等价范式则整个平台无法运作，且 MoonBit 无对应语言机制，只能靠架构级替代。
- **WI 映射**：WI7（`02-no-reflection.md`）
- **候选方向**：以 xmeta/xdef 元描述为中心的静态注册表 + MoonBit trait 分发，注解信息在模型层（而非语言层）表达。

### D3 动态值与数值精度：Object 万能值 + BigDecimal（WI8，高）

- **描述**：XLang 是动态类型语言：表达式求值中值以 Java `Object` 流转，数值运算依赖 `BigDecimal` 精确十进制语义（财务/ORM 场景大量使用），类型转换靠 `TypeConverter` 族的运行期规则。MoonBit 是静态类型语言且无 `Object` 万能类型——需要显式 `Value` enum 建模动态值，且 `Decimal` 变体的精度/舍入/比较语义必须与 `BigDecimal` 对齐，否则业务计算结果不可信。
- **证据**：
  - BigDecimal 使用面：`grep -rl BigDecimal` 于 `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/`（含 `lang/json/utils/JsonMatchHelper.java`、`type/PredefinedGenericTypes.java` 等）
  - 类型转换：`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/converter/`（`ArrayTypeConverter.java`、`EnumTypeConverter.java`、`XNodeTypeConverter.java` 等）
  - 表达式执行器：`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/eval/`（`IExpressionExecutor.java`、`DefaultExpressionExecutor.java`、`IEvalScope.java`）
  - XLang 运算执行：`/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/exec/`（`PlusExecutable.java`、`AbstractBinaryExecutable.java` 等）
- **严重度：高**——数值精度是业务正确性红线（金额错一分即事故）；且 `Object` → `Value` enum 的建模决定会约束后续所有模块的 API 形状，属于「全局地基」级难点。
- **WI 映射**：WI8（`03-value-and-numeric-model.md`）
- **候选方向**：`Value` enum（Int/Long/Double/Decimal/String/Bool/Null/List/Map/…），`Decimal` 优先复用现成十进制库并差分测试 `BigDecimal` 语义。

### D4 并发、异步与事务边界（WI9，高）

- **描述**：平台并发模型是「线程 + `CompletionStage`/`CompletableFuture` + `ThreadLocal`」三件套：事务管理器按 `txnGroup` 注册事务并支持挂起/恢复（隐含线程绑定语义），`FutureHelper` 桥接同步/异步，任务队列与 watch 服务依赖线程池，`ThreadLocal` 承载租户等上下文。MoonBit 的并发/异步语义（async、结构化并发）与线程模型不同，且无 `ThreadLocal`——事务边界的「谁持有事务」语义需要重新设计。
- **证据**：
  - `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/ITransactionManager.java`（`getRegisteredTransaction`/`suspendTransaction`，注释明确 `ITransactionTemplate` 为使用入口）
  - `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/ITransaction.java`（`txnGroup`、open/close/commit/rollback、`commitAsync` 经 `FutureHelper`）
  - `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/impl/DefaultTransactionManager.java`、`AbstractTransaction.java`、`GroupTransaction.java`、`TransactionRegistry.java`
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/util/FutureHelper.java`
  - 任务/线程设施：`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/execution/DefaultTaskExecutionQueue.java`、`TaskExecutionGraph.java`；`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/watch/NioFileWatchService.java`
  - ThreadLocal 上下文：`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/tenant/ResourceTenantManager.java`、`/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/datasource/DynamicDataSource.java`
- **严重度：高**——事务边界与并发语义是数据一致性红线；线程绑定语义（suspend/resume、事务注册表）在无线程环境下没有直接对应物，语义等价难。
- **WI 映射**：WI9（`04-concurrency-and-transactions.md`）
- **候选方向**：事务模板改造为作用域化（scoped）资源 + 显式上下文对象替代 `ThreadLocal`；异步统一到 MoonBit async。

### D5 持久化边界：JDBC / DAO / session / 懒加载（WI10，高）

- **描述**：DAO 层直接基于 JDBC：`JdbcTemplate`、数据源（动态/读写分离）、批量与 upsert 策略；ORM 层在 JDBC 上实现 session 语义（实体状态机、脏检查、懒加载、事务回调联动）。MoonBit 无 JDBC；持久化能力要么经 host FFI 桥接宿主数据库驱动，要么下沉到内核 trait —— 边界划在哪决定整个移植形状。懒加载/脏检查依赖对象代理（与 D2 反射难点耦合）。
- **证据**：
  - `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/`（`IJdbcTemplate.java`、`JdbcBatcher.java`、`impl/JdbcTemplateImpl.java`、`datasource/DynamicDataSource.java`、`txn/JdbcTransaction.java`）
  - `/Users/abc/app/nop-entropy/nop-persistence/nop-orm/src/main/java/io/nop/orm/`（`IOrmSession.java`、`IOrmSessionFactory.java`、`OrmEntityState.java`、`impl/OrmSessionRegistry.java`、`support/OrmEntity.java`、`txn/OrmTransactionListener.java`、`dao/OrmEntityDao.java`）
  - ORM 元模型：`/Users/abc/app/nop-entropy/nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/init/OrmModelInitializer.java` 等；懒加载并发加载测试 `src/test/java/io/nop/orm/model/lazy/TestLazyLoadConcurrentLoad.java`
- **严重度：高**——持久化完全依赖宿主平台能力（JDBC 驱动、连接池、事务协调）；边界不清则 MoonBit 侧要么造轮子要么无法落地，且 session 语义（懒加载、脏检查）与 D2/D4 联动，是复合难点。
- **WI 映射**：WI10（`05-persistence-boundary.md`）
- **候选方向**：把 JDBC/session 收窄为 MoonBit kernel 内的最小 trait（connect/execute/txn），host 桥接层负责真实驱动；ORM session 按裁剪后的语义用显式状态机重写。

### D6 语言前端：ANTLR grammar → MoonBit 解析器（WI11，中）

- **描述**：XLang 与 EQL 的前端由 ANTLR4 grammar 定义（lexer/parser 全套生成代码），上层是手工 AST（大量节点类）+ 解释执行器。MoonBit 无 ANTLR——需要 moonyacc 或手写 RD 解析器复刻语法；AST 从类层次改为 `enum`，解释器随之重写。语法本身复杂（闭包、运算符、SQL 方言、XPath），但替换路径成熟，属「大量机械 + 可验证」而非语义阻塞。
- **证据**：
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/model/antlr/XLangParser.g4`、`XLangLexer.g4`、`XLangCommon.g4`、`XLangTypeSystem.g4`
  - `/Users/abc/app/nop-entropy/nop-persistence/nop-orm-eql/model/antlr/Eql.g4`（及 `DMLStatement.g4`、`SQL92Keyword.g4`、`Literals.g4` 等）
  - AST：`/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/ast/`（`ArrowFunctionExpression.java`、`AssignmentExpression.java` 等）
  - 解释执行：`/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/exec/`（数十个 `*Executable.java`）；编译作用域 `io/nop/xlang/scope/XLangCompileScope.java`、`LexicalScope.java`
- **严重度：中**——语法覆盖工作量大（XLang+EQL 两个前端），但 ANTLR→moonyacc/RD 是成熟替换路径，可用 Java 侧既有测试向量做差分验证；不阻塞语义等价的设计决策。
- **WI 映射**：WI11（`06-language-frontend.md`）
- **候选方向**：手写 RD（lexer 手写 + 递归下降）或 moonyacc；AST 全量 `enum` 化，用 Java 测试集做 golden 差分。

### D7 序列化、格式与资源：JSON/XML/YAML/Excel + VFS（WI12，中）

- **描述**：平台以 `XNode`（XML 树）为模型轴心，配套 JSON（`JsonTool`、delta/merge）、YAML、Excel（导入解析 + OOXML 输出栈）等多格式编解码，以及 VFS 虚拟文件系统（`IVirtualFileSystem`、`IResource`、DSL 资源加载/保存、watch）。这些都是自研的纯 Java 代码，MoonBit 侧需整体重写 codec；VFS 的 delta 层叠语义必须保留。无语义级阻塞，但代码量大、格式细节（XSD、OOXML、XML↔JSON 映射）多。
- **证据**：
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/xml/XNode.java` 及同目录 parse/ext/json 子包
  - `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/JsonTool.java`、`io/nop/core/lang/json/yaml/YamlParser.java`
  - VFS：`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/IVirtualFileSystem.java`、`IResource.java`、`IResourceObjectLoader.java`、`IResourceDslNodeLoader.java`
  - Excel：`/Users/abc/app/nop-entropy/nop-format/nop-excel/src/main/java/io/nop/excel/imp/ImportExcelParser.java`；OOXML 栈 `/Users/abc/app/nop-entropy/nop-format/nop-ooxml/`
- **严重度：中**——代码量大但无语言机制级阻塞；格式正确性可用既有测试向量/样例文件验证；风险集中在 OOXML 与 XSD 等重生态依赖的子集裁剪决策。
- **WI 映射**：WI12（`07-serialization-and-resources.md`）
- **候选方向**：以 `XNode` enum 树为统一中间表示自写 JSON/XML/YAML codec；VFS 按 delta 语义最小化重写；Excel 裁剪到实际用到的 OOXML 子集。

## 5. 待立项新难点（roadmap 未单列）

### N1 XLang 增量编译与资源依赖缓存（中）

- **描述**：资源组件管理器带缓存与依赖跟踪（资源变更 → 失效 → 重建，含 watch 回调与 `ThreadLocal` 缓存条目），XLang 模型重编译代价高，平台靠依赖图避免全量重算。MoonBit 侧若重写资源层，需要等价的依赖失效模型，否则性能不可用。roadmap 中横跨 WI7/WI12 但未单列。
- **证据**：`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/component/ResourceComponentManager.java`（同目录 `IResourceComponentManager`）、`cache/ResourceCacheEntry.java`、`deps/ResourceDependsManager.java`
- **严重度：中**——不做则性能塌方，但有 WI12 的 VFS 基础后可增量解决。
- **候选方向**：依赖图 + 版本号失效的纯函数式缓存（不可变快照 + 订阅）。

### N2 Excel/Office 二进制格式栈（中）

- **描述**：`nop-format` 下有成体系的 OOXML/Office 模型库（`nop-ooxml`、`nop-office-model`、`nop-excel`、PDF、docx），Java 生态靠 Apache POI 类库支撑的格式层在 MoonBit 生态完全缺失，需自行实现或桥接 host。
- **证据**：`/Users/abc/app/nop-entropy/nop-format/nop-ooxml/`、`/Users/abc/app/nop-entropy/nop-format/nop-office-model/`、`/Users/abc/app/nop-entropy/nop-format/nop-excel/`
- **严重度：中**——范围可裁剪（按业务实际用到的格式子集），但缺失是事实性的生态空白。
- **候选方向**：仅实现业务实际使用的 OOXML 子集，或经 host 侧服务转换。

### N3 多租户与上下文传播依赖 ThreadLocal（低）

- **描述**：租户上下文、数据源路由提示等靠 `ThreadLocal` 隐式传播（见 D4 证据中的 `ResourceTenantManager`、`ReadWriteHint`）。MoonBit 无线程局部存储，需改为显式上下文参数或 fiber-local。
- **证据**：同 D4 的 ThreadLocal 证据路径。
- **严重度：低**——机械替换（显式传参），无语义不确定性；但改签名波及面广。
- **候选方向**：编译期可见的显式 `Context` 参数，禁止隐式全局。

## 6. 证据抽查记录（5 条实核）

以下 5 条路径在写入本文前用 `ls`/`grep`/`find` 核验存在且内容与引用一致：

1. `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/NopException.java` —— `grep "class NopException"` 命中 `extends RuntimeException implements IException, ISourceLocationSetter`
2. `/Users/abc/app/nop-entropy/nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/ITransaction.java` —— 文件存在，含 `getTxnGroup()`/`commitAsync()`（`CompletionStage`）
3. `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/IClassModel.java` —— `ls` 于 `reflect/` 目录命中（同目录含 `ReflectionManager.java`、`proxy/AnnotationProxy.java`）
4. `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/model/antlr/XLangParser.g4` —— `find nop-kernel/nop-xlang -name "*.g4"` 命中 4 个 grammar
5. `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/resource/IVirtualFileSystem.java` —— `find . -name "IVirtualFileSystem.java"` 唯一命中于 `nop-core`

## 7. 风险与未决点

- MoonBit 十进制数值库的精度/舍入模式与 Java `BigDecimal` 的逐操作对齐尚未验证（影响 D3，需差分测试先行）。
- MoonBit async/并发运行时的最终形态未定，事务作用域设计可能随语言演进返工（影响 D4/N1）。
- OOXML 子集裁剪范围需按业务侧实际使用统计后决定（影响 N2），过窄会断功能、过宽则工作量失控。
- 反射替代范式（静态注册 vs 元描述驱动）的取舍影响 D2/D5/D7 三个难点的 API 形状，应在 WI7 尽早锁定。

## 8. 证据汇总

- 本地语料根：`/Users/abc/app/nop-entropy`（只读取证；未引用任何 `_tmp/` 副本）
- D1：`nop-kernel/nop-api-core/src/main/java/io/nop/api/core/exceptions/`（`NopException.java`、`ErrorCode.java` 等）；`nop-kernel/nop-core/src/main/java/io/nop/core/exceptions/`（`ErrorCodeMapping.java` 等）
- D2：`nop-kernel/nop-core/src/main/java/io/nop/core/reflect/`（全目录）；`io/nop/core/reflect/bean/`；`nop-kernel/nop-api-core/src/main/java/io/nop/api/core/ioc/`；`nop-spring/nop-spring-core-starter/src/main/java/io/nop/spring/core/ioc/NopSpringBeanContainer.java`；`nop-quarkus/nop-quarkus-core-starter/src/main/java/io/nop/quarkus/core/ioc/NopQuarkusBeanContainer.java`；`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/`
- D3：`nop-kernel/nop-core/src/main/java/io/nop/core/reflect/converter/`；`io/nop/core/lang/eval/`；`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/exec/`
- D4：`nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/`（`ITransactionManager.java`、`ITransaction.java`、`impl/` 全目录）；`nop-kernel/nop-api-core/src/main/java/io/nop/api/core/util/FutureHelper.java`；`nop-kernel/nop-core/src/main/java/io/nop/core/execution/`；`io/nop/core/resource/watch/NioFileWatchService.java`；`io/nop/core/resource/tenant/ResourceTenantManager.java`
- D5：`nop-persistence/nop-dao/src/main/java/io/nop/dao/jdbc/`；`nop-persistence/nop-orm/src/main/java/io/nop/orm/`（`IOrmSession.java`、`OrmEntityState.java` 等）；`nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/`
- D6：`nop-kernel/nop-xlang/model/antlr/`（4 个 .g4）；`nop-persistence/nop-orm-eql/model/antlr/`（9 个 .g4）；`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/ast/`、`exec/`、`scope/`
- D7：`nop-kernel/nop-core/src/main/java/io/nop/core/lang/xml/XNode.java`；`io/nop/core/lang/json/JsonTool.java`；`io/nop/core/lang/json/yaml/YamlParser.java`；`io/nop/core/resource/IVirtualFileSystem.java`；`nop-format/nop-excel/`；`nop-format/nop-ooxml/`
- N1：`nop-kernel/nop-core/src/main/java/io/nop/core/resource/cache/`、`io/nop/core/resource/deps/`
- N2：`nop-format/nop-ooxml/`、`nop-format/nop-office-model/`、`nop-format/nop-excel/`
- N3：同 D4 的 ThreadLocal 证据路径
- 本仓库既有对标文档：[docs/moonbit-guide/04-porting/java-to-moonbit.md](../../04-porting/java-to-moonbit.md)
