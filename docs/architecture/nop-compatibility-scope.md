# Nop 兼容性范围设计

> 定位：定义“Nop 兼容”的对象、边界、可验收含义与明确不要求一致的部分。它回答**什么必须与 Nop 一致**；套件模块/格式/子目录由 [nop-compat-suite.md](nop-compat-suite.md) 规定，使用/贡献/审核流程由 [nop-compatibility-and-parity-testing.md](nop-compatibility-and-parity-testing.md) 规定，module/package 范围由 [nop-moonbit-module-map.md](nop-moonbit-module-map.md) 规定。
> 依据：Nop 上游对外接口与模型文档（只读参考 `~/app/nop-entropy/docs-for-ai/02-core-guides/api-and-graphql.md`、`xdef-and-xdsl.md`、`orm-model-design.md`、`api-model-and-codegen.md`、`code-style.md`）与本仓已确认的 MoonBit 边界（[测试策略与写法](../moonbit-guide/03-engineering/testing.md)、module map §6.8 宿主边界）。

## 1. 定义与结论

**Nop 兼容 = 在已声明支持的对外界面上，对同一外部输入/上下文/状态，MoonBit 实现与固定版本的 Nop 参考实现产生相同的可观察结果、状态变化和外部错误；内部实现结构、类库 API 与对象模型不要求一致。**

因此兼容性是**边界兼容（boundary compatibility）**，不是源码、二进制或 Java API 兼容：

- 必须一致的是调用方、DSL 作者、部署者、持久化数据/外部协议对端能够看见的东西；
- MoonBit 内部用什么类、trait、enum、AST 表示、解析器/求值器算法、IoC 装配方式、线程/异步机制，由 MoonBit 侧的架构与编码规范决定；
- 例如 `XNode` 的方法集、AST 节点类型/访问者接口、内部工具类、Java bean 容器 API 都可以与 Nop 大幅不同，也不需要保留；**只有通过下文外部界面可观察到的行为才是兼容契约**；
- 某个 Java 类即使声明为 `public` 或能被上游单元测试直接调用，也不自动成为对外契约；只有在 owner doc 明确声明为对外扩展契约，或可由外部界面触发并观察时，才进入兼容范围。

## 2. 边界判据与外部界面清单

一个输入、输出、名字或行为进入兼容范围，当且仅当它满足下列判据之一：

1. **跨进程/网络调用**：HTTP/REST、GraphQL、RPC、JSON-RPC 或其他外部协议；
2. **外部文件/配置**：由外部作者、部署者或工具编写的 DSL、模型、模板、配置文件、VFS 资源；或平台输出、会被外部工具/另一个 Nop 实例再读取的同类文件；
3. **持久化与交换数据**：数据库 schema/DDL/迁移、跨进程传输的 DTO/JSON/XML/YAML/Excel/OOXML/PDF/record 等格式，或会被其它系统消费的字节/协议格式；
4. **明确声明的外部 CLI/进程契约**（仅在某个交付 owner doc 声明该 CLI 是兼容面时）。跨后端事实（PB6，ISS-0023）：MoonBit 侧 CLI 兼容面的参数解析必须归一化 `@env.args()` 的后端偏移（js 后端用户参数从下标 2 开始，前两项为 node 与脚本路径；wasm/wasm-gc/native 从下标 1 开始），作为声明 CLI 兼容面时的实现约束注记。

不满足这些判据的代码级 API、内部数据结构、辅助类、生成器内部模板、单测夹具形状属于内部实现，不属于 Nop 兼容契约。

| 外部界面类别 | 是否兼容对象 | 应兼容的可观察内容 | 不要求一致 |
| --- | --- | --- | --- |
| HTTP/REST/GraphQL/RPC API | 是（仅已声明支持的入口/操作） | 入口路径与方法、operationName、请求参数与默认值、GraphQL schema/selection/响应包裹、状态码/错误码、权限与副作用 | Controller/BizModel 的 Java 类名与方法签名、内部引擎接口、DTO 类层次/注解、IoC 装配方式、线程模型 |
| 加载的 DSL/模型/模板/配置文件 | 是（仅已声明支持的 DSL 类型/子集/版本） | 文件语法、引用/schema 校验、默认值与覆盖/Delta 继承、加载与求值语义、接受/拒绝行为与外部错误码/定位、对外生成结果（如 API schema/DDL） | AST/XNode/AST 方法集、visitor/trait 形态、解析器/编译器算法与内部数据结构、内部代码生成源文件结构、错误文案措辞（除非它是外部契约） |
| 持久化与交换格式 | 是（若数据会跨实现/跨系统使用） | 表/列/类型/约束/DDL/迁移的可观察语义、序列化字段名/别名/默认值/未知字段/规范输出、协议/文件字节和编码、往返损失规则 | 内部实体/DAO 类、内存对象布局、数据库连接池/驱动 API、内部缓存与索引结构 |
| 配置与部署资源 | 是（已声明支持的配置格式、平台公开键及来源/优先级；应用自定义键作为通用配置数据） | 配置文件/资源路径解析、配置键名/类型/默认值/可接受值、覆盖/profile/继承优先级、启动/生命周期可观察结果；详见 §4.4 | 配置类/bean 类、依赖注入 API、宿主配置框架内部实现、未声明的宿主/JVM 专有配置开关 |
| CLI/进程入口 | 仅当 owner doc 明确声明为兼容面时 | 参数、stdin/stdout/stderr 契约、退出码、产物文件 | 命令内部实现、Java/宿主启动器 |
| 进程内类库/内部 API | **否** | — | 全部：XNode 等方法集、AST/IR/XMeta 对象类、`I*` 内部接口、工具类、异常类、mock/spy 与测试辅助 API、生成 Java 代码的类/包结构等 |
| 宿主/框架适配与 UI | **否**（不构成 Nop 行为兼容） | —（另由宿主模块 owner doc 规划） | Spring/JDBC/Netty、socket/TLS、浏览器/React/AMIS 渲染与 e2e、线程池/反射/注解机制、日志与监控后端 |

## 3. 支持范围优先于“完整 Nop”

兼容义务只覆盖**明确声明支持的对外功能/入口/DSL 子集/格式版本**：

- 每个 module/交付的 owner doc 或 plan 必须声明其对外支持范围（例如支持哪些 HTTP 入口、哪些 operation/GraphQL 能力、哪些 DSL 种类或子集、哪些存储/交换格式、目标数据库方言）。module map 只定义目标模块及依赖，不自动把 Nop 全部功能变成兼容义务。
- 对声明支持的入口/构造，行为（包括边界、拒绝路径、错误码与副作用）必须按本设计对齐；未实现或声明不支持的 Nop 功能不是“已兼容”，不得引用 Nop 的完整能力作完成声明。
- 声明为支持子集（例如仅支持某 DSL 的某部分语法）时，遇到不支持但 Nop 可接受的构造必须**显式拒绝并报告不支持**，不得静默忽略字段/节点或用不同语义执行；声明支持的部分必须完整一致。支持/不支持清单与对 Nop 版本的基线一起固定。
- **内置模型文件不适用“样例/子集”裁剪**：Nop 平台固定版本内置的全部 ORM 模型文件及其他内置模型/DSL/资源是数据库层兼容的全量强制输入（§4.5）；仅自写/示例模型或挑选少量内置文件通过，不能宣称数据库层兼容。
- 若上游行为本身有歧义或缺陷，按对照测试规范的 `upstream-ambiguous`/`upstream-defect` 处理，不把猜测写成兼容真值。

## 4. 核心兼容面的具体含义

### 4.1 REST / GraphQL / RPC 调用

Nop 平台已有的对外调用入口包括（以对应入口/模块被本移植声明的支持范围为准）：`POST /graphql`、`GET|POST /r/{opName}`、`GET|POST /p/{opName}[/path]`、`POST /px/{serviceName}/{opName}`、`POST /jsonrpc`，以及明确对外暴露的类型化 RPC；Nop 文档同时规定 `/r/` 与 `/graphql` 共享 `{bizObj}__{method}` 的 operationName 体系。兼容对象是这些**入口的调用契约与执行结果**，不是承载它们的类：

- 入口、HTTP 方法、路径/operationName 命名、请求体/查询参数/必需的 GraphQL 操作结构；
- GraphQL schema 的可见类型、字段、参数、枚举、非空/列表修饰与选择语义（含已声明支持的变量、fragment、别名、多操作等），以及响应 envelope、数据、错误路径/错误码格式；
- REST/JSON-RPC 的请求字段结构、响应包裹（如 `ApiResponse`）、字段名/类型/默认值/序号与日期格式、状态码、内容类型和二进制/文件响应边界；
- BizModel/业务操作经这些入口表现出的行为：查询过滤/排序/分页/关联展开、CRUD 与动作语义、校验、鉴权/租户等权限结果、事务提交/回滚、幂等与可观察副作用；
- 错误响应中的错误码、稳定参数、错误分类/HTTP 状态；错误 prose、日志与异常栈不属于契约，除非 owner doc 明确约定。

不要求一致的包括：Controller/BizModel 的类层次、方法签名、注解/反射、内部 DTO 类、`IGraphQLEngine` 等引擎内部接口、handler/过滤器设计、执行线程模型和对象生命周期实现。跨语言测试通过同一 HTTP/GraphQL/RPC 请求与响应（加外部状态断言）对照，而不是比较两侧内部对象。

运行时形态注记：moonback（core/async）与 postgres.mbt（standalone async）同进程互斥的裁决存续期间（`docs/moonbit-guide/08-web-frameworks/11-closeout.md` §2/§4），套件 `http` surface 的边界兼容验证按「HTTP 进程 + DB 进程经 IPC/HTTP 桥接」的进程隔离形态运行（carrier：`docs/roadmaps/nop-data-service-roadmap.md` WI19）；「同进程装配不可行」是运行时形态约束，不记为兼容失败类别。

### 4.2 加载的 DSL、模型与模板文件

DSL/格式兼容是外部文件兼容，不是 AST 节点 API 兼容。适用范围覆盖平台加载的各类 DSL/定义文件，按 loader 归属包括：XDef/XDSL/XMeta 元模型、XLang/XPL/XLib/XGen 表达式与模板、ORM/API/BizModel 模型（如 `*.orm.xml`、`*.api.xml`、`*.xbiz`）、工作流/规则/报表等业务模型，以及后续列入支持范围的 DSL/模板种类；具体语法、路径与文件扩展名以对应 loader 的 owner doc 与 Nop 源为准。

**必须对齐：**

1. **格式与定位**：文件发现/扩展名/VFS 路径、资源查找顺序、`x:extends`/引用/导入/Delta 继承与覆盖优先级、模块/分类路径解析；
2. **词法与语法**：同写法可被接受并解释为同一语义（包括空白/注释/引号/转义、模板插值与转义、关键字与非保留字、表达式/运算优先级与结合性）；
3. **schema 校验与规约**：元素/属性允许集与未知项策略、必填/可选/默认值、基数与类型转换、继承层合并与覆盖、自动补全/生成字段规则；
4. **求值与执行语义**：变量作用域、空值/null/missing、数值/字符串/日期/布尔转换、表达式与模板求值、模型加载后对业务行为或生成外部契约的影响；
5. **失败语义**：Nop 拒绝的非法输入在 MoonBit 侧同样被拒绝，且外部可见的错误码/参数/定位（若该 loader 的对外错误契约包含）一致；不得静默丢字段、丢节点或按不同语义继续执行；
6. **对外生成物**：由 DSL 生成并被外部消费的契约（如 GraphQL schema、REST 操作面、数据库 DDL）按外部界面规则一致；仅内部使用的 Java 生成源码结构不要求一致。

**不要求对齐：**

- `XNode`/AST/表达式节点/模型类的类型层次与**方法集**（如各类 getter/setter/builder/visitor/transform 方法）、访问者/反射/注解 API；
- 解析器实现（ANTLR/moonyacc/手写递归下降）、内部 AST/IR/编译指令/缓存结构、节点对象身份与枚举方式；
- 仅供 MoonBit 内部调用的库 API 名称、模块划分、函数签名与错误类型形态；以 [nop-moonbit-naming-and-packaging.md](../architecture/nop-moonbit-naming-and-packaging.md) 为准；
- 内部代码生成器的模板/产物源码布局（只要求其对外生成契约与运行行为一致）。

**测试含义：**DSL 兼容测试在两侧使用同一份 DSL/配置/模板文件或等价的同一语义输入，通过“加载/校验/执行/生成对外契约”的边界驱动观察结果与错误；不要求、也不应以 `XNode` 方法输出对比作为兼容证据。内部单元测试可用于实现质量，但不是 Nop 兼容测试，也不必与上游类一一对应。

### 4.3 持久化、配置与其他外部格式

原则相同：外部读取/消费的 schema、文件和字节必须兼容（数据库表/列/约束/DDL/迁移语义；序列化字段与规范输出；Excel/OOXML/PDF/record 等文件；协议字节；配置键/文件与覆盖规则；被其他系统调用的 CLI/进程契约）。内部实体/DAO/序列化器类、连接/线程/缓存实现与库 API 不在兼容范围。

### 4.4 配置格式、配置变量与取值

配置兼容分三层，必须区分“平台契约”与“应用数据”：

1. **配置格式与加载语义（必须兼容）**：对已声明支持的配置格式，文件语法、文件/资源发现路径、profile 激活与 `application-{profile}.yaml` 覆盖、YAML 嵌套键的展开、占位符/默认值、类型转换、空值/列表/映射、环境变量与启动参数的键映射、来源优先级与非法配置的拒绝行为必须一致。Nop 示例包括 `bootstrap.yaml`、`application.yaml`、`NOP_*` 环境变量映射（单下划线→`.`、双下划线→`-`、三下划线→`_`）及 `-D`/对应启动覆盖通道。PB8 事实（ISS-0021）：`moonbit-community/yaml@0.0.10` 不处理 `<<:` 合并键（落成普通键 `"<<"`）、按 YAML 1.2 将 `yes`/`on` 解析为字符串（Java 侧 snakeyaml 按 YAML 1.1 解析为布尔；探针 `examples/audit_probes/scripts/pb8_yaml_library.sh`）。语料统计结论（2026-12-26，nop-entropy HEAD `26c47f9f`，1968 个 yaml/yml 文件）：合并键与裸 `yes`/`no`/`on`/`off` 1.1 布尔取值**零实际使用**（原始记录见 [2026-12-26-1600-yaml-merge-key-boolean-corpus-stats.md](../analysis/2026-12-26-1600-yaml-merge-key-boolean-corpus-stats.md)）→ 按 watch-only 登记，不阻塞 `nop-config`（kernel roadmap WI22）开工；若语料演进出现实际使用，WI22 开工前必须补语义对齐探针。
2. **平台公开配置变量（必须同名同语义）**：对已声明支持的平台能力，Nop 文档/公开契约定义的配置键名、默认值、可接受值/枚举、值类型、单位及覆盖优先级必须一致（例如 `nop.profile`、`nop.datasource.jdbc-url`、`nop.web.render-mode`、`nop.orm.init-database-schema` 等，以对应功能 owner doc 为准）。新增/废弃公开配置键随支持面/套件版本管理，不能在端口静默改名。
3. **应用自定义配置变量与部署取值（不预先固定、通用保留）**：业务应用自定义的键名及具体取值（URL、路径、凭据、租户设置、任意嵌套数据等）是部署输入数据，不是兼容常量；平台必须按同一解析、覆盖、占位符/默认值及注入语义通用承载并交给上层。测试用代表性键名/值验证这些通用语义，不要求平台预定义每个键，也不要求不同部署使用固定值。

不要求兼容：仅影响内部实现/性能且不通过公开文档改变的配置键（线程池/缓存调优、反射/宿主实现开关）、`java.*`/`quarkus.*` 等宿主/JVM 专有属性、配置类/注解/DI API 形态。若某个文档化的配置键会改变对外可观察行为，则在声明支持该能力时它属于第 2 层“平台公开配置变量”。平台公开配置变量的具体取值规则/枚举以对应外部契约 owner doc 与固定版本套件为准；部署环境的具体值只是 case 输入。

### 4.5 Nop 内置 ORM 文件与数据库层兼容

Nop 平台内置的 ORM 模型文件（固定 Nop 版本仓库中内置模块的全部 `*.orm.xml`，以及其引用的 xdef/xmeta/字典/常量等内置模型资源）是**数据库层兼容的强制全量输入**，不得只挑少量示例或自写模型：

- 必须支持全部内置 `*.orm.xml` 的加载、解析、校验、默认值/继承/Delta 等 schema 语义，及这些模型所依赖的内置模型资源；不使用“只支持少数 demo ORM 文件”来代表兼容。
- 在声明支持的每个数据库方言上，从这些 ORM 文件生成的数据库 schema 与迁移必须与 Nop 一致：表/列及类型映射、主键/外键/唯一约束/非空/默认值、索引/序列/自增、表/列/约束/索引命名、继承/多租户/分表等模型元素的对外 schema 语义（适用时）、DDL 与迁移的顺序/错误行为；以实际建库后的规范化 schema/迁移结果或明确外部契约文本对照为准。仅凭生成 SQL 文本相似或自写模型单测通过不能宣称数据库兼容。
- Nop 内置的其他模型/DSL/模板/配置资源（如内置 API/BizModel/xdef/xdsl/xpl/工作流/规则/报表/视图等，按对应支持面）同样按固定版本做全量清单与套件语料，不得以手写样例冒充全部内置文件覆盖；具体扩展名/类别以对应 loader 的 owner doc 与 Nop 源为准。
- 不要求兼容的仅是承载 ORM 模型的 Java 类/DAO/实体实现、内部代码生成器产物结构、JDBC/Hibernate 等宿主实现；模型文件的外部加载语义与数据库 schema/DDL/迁移可观察语义仍必须对齐。
- 上述全量清单、哈希对账与数据库 schema/DDL 验证方式由 [nop-compat-suite.md](nop-compat-suite.md) 规定；未完成全量内置 ORM 基线时只能宣称不覆盖数据库层的局部能力，不能宣称 Nop 数据库兼容。
- 内置模型全量清单的证据面按 49 family 分类 harness 承载：runner 侧处置表（`nop-compat/runner/model_inventory_data.mbt` 单载体：逐族 src/构建副本计数 + `full-load/eval/generate/out-of-scope-carrier` 处置类与能力 roadmap 归属，未知 family fail-closed）+ tools 侧对账/哈希守卫（`nop-compat/tools/reconcile-model-families.mjs` 三方对账、`check-model-hashes.mjs` 可检出子集逐项 sha256）；逐族语义深验由各能力 roadmap 的对应 work item 承载（见处置表 owner 列）。
- ORM family（162 项）的模型侧全量加载/校验/默认值对账证据面由 model-compat WI2 承载：`nop-compat/tools/check-orm-closure.mjs`（162 fail-closed 闭包计数、src-82 全量加载 + x:schema 挂载契约校验 + booted-VFS 传递闭包解析、build-80 逐 path 在盘同 sha 配对背书——背书≠语义重算、逐实体/属性默认值面抽取，无 DB 执行）+ runner 侧证据记录（`model_orm_closure_data.mbt` 生成单载体 + `model_orm_closure.mbt` typed 对账面，unresolved/srcCovered 缺口一律 fail-closed）。模型侧证据不构成套件侧 `dsl:orm` 覆盖声明；该缺口由 parity 验收 WI4/WI6 通道承载。

## 5. 对照测试的对象是边界场景与 nop-compat 套件

- **兼容性由 `nop-compat` 套件验收**：以**外部边界场景**为单位，同一请求/文件/输入/初始状态 → 同一可观察响应、副作用或错误。套件包含可复用的输入/期望文件与声明式断言；case ID、目录、schema、comparator、record/verify 与持续纳入规则由 [nop-compat-suite.md](nop-compat-suite.md) 规定，如何贡献和审计由 [nop-compatibility-and-parity-testing.md](nop-compatibility-and-parity-testing.md) 规定。
- Nop 原有 JUnit/快照测试是测试素材与语义参考，**不是兼容对象清单**：绑定内部方法（例如 `XNode.getXxx`）的测试不直接迁移，也不登记为套件的 `not-applicable` case；只把其中反映外部行为/DSL 语义的断言提升为套件边界场景并在 Nop 参考侧 record、端口 verify，其余留在 Nop 侧作为其内部实现测试，MoonBit 内部质量测试按本仓需要自行编写。
- MoonBit module 的内部单元测试（包括纯算法、helper、数据结构、解析器内部不变量）按本仓测试策略正常编写；它们证明实现质量，不要求 Nop 有对应测试，也不计入 Nop 兼容证据。若某纯库 module 的下游最终承接外部边界，其边界投影（DSL 文本→语义结果、输入字节→协议输出、模型→DDL 等）按套件 driver/设计声明为外部场景并纳入套件。
- 上游 `JunitAutoTestCase`/`_cases`/`@var:` 等机制只决定 Nop 侧如何运行/录制，不定义跨实现数据格式或类结构；套件使用语言中立格式与可复用文件，可观察结果按套件 comparator 比较。

## 6. 非目标与明确排除

- **类库/API/ABI 兼容**：不要求 Java API、类/包名、方法签名、AST/XNode 对象模型、SPI/插件注解、序列化 Java 类、JVM 字节码或 JAR 级兼容；未在 owner doc 声明为对外扩展契约的内部 SPI 不纳入。
- **未实现的 Nop 功能**：不在当前声明支持范围内，不等同于兼容失败，但不能宣称已兼容；支持范围变化需按 owner doc 单独立项与对照。数据库层兼容例外地受 §4.5 全量内置 ORM 门槛约束：功能未移植也不能省略其内置 ORM 文件。
- **宿主与前端**：Spring/JDBC/Netty/Quarkus/浏览器 React UI/AMIS 渲染、e2e、线程池/反射/注解/日志/监控后端属于宿主适配面，按 module map §6.8 与宿主 owner doc 处理，不构成 Nop 行为兼容义务。
- **性能数值**：默认不把吞吐/延迟/内存数字作为行为兼容契约；性能基准另设目标与证据（除非某个对外契约显式规定确定性上限）。
- **上游测试形态**：不要求复用 JUnit 基类、mock 机制、快照目录或一样多的测试文件/用例数；兼容验收看外部场景覆盖与结果，不看测试形式或逐类映射。

## 7. 验收口径

一个对外能力/DSL 格式可宣称“与 Nop 兼容”，当且仅当：

1. 其外部界面/DSL 类别/支持子集/版本已写入 owner doc 或 plan 的支持声明；
2. 在固定版本的 `nop-compat` 套件中，该声明支持的**全部适用 active cases 通过**；套件期望来自固定 Nop 参考版本 record、端口只 verify，输入/期望/断言可跨语言复用，不得改 expected/删除断言/放宽比较；
3. 证据是套件中边界级场景的通过报告（含 suiteVersion/commit/摘要、逐 case 结果、支持后端/宿主矩阵与未运行项），不是内部类/方法对照或私有测试；
4. 不支持/不适用/宿主专属项与失败/差异有显式记录和唯一 carrier/重开条件；空集合、无 active cases、内部测试、单侧测试或把未运行算通过均不得宣称兼容。
5. 宣称**数据库层兼容**必须同时满足 §4.5：固定 Nop 版本的全部内置 ORM 文件及其引用内置模型资源全量纳入并支持，在每个声明支持的数据库方言上生成等价 schema/DDL/迁移并通过套件对应 cases；缺一不可，不能用少量自写/示例 ORM 模型替代。

内部 module API、`XNode` 等内部对象模型与算法结构只需遵循本仓 MoonBit 架构、命名与代码质量规范，不参与 Nop 兼容性审计。
