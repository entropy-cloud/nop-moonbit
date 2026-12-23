# Development Log - 2026-12-23

### 2026-12-23

- User decision: 启动「移植难点」roadmap——为 nop 平台、nop-chaos-flux、nop-app-erp、nop-app-iot 移植到 MoonBit 建立逐难点的调研/方案/原型文档集（35 个 WI，M1–M7）。
- AI decision: 文档根定为 `docs/moonbit-guide/07-porting-difficulties/`，骨架按「一个 index 唯一入口 + 一个固定模板 + 四个项目子目录 README」组织：index 负责路由与全量状态聚合（35 个 WI→交付物映射表），README 只做项目内清单，不复制状态。
- AI decision: `template.md` 采用 roadmap「Difficulty Doc Template」的八节固定结构，头部保留「源项目 · 影响面 · 证据 · 状态」四行元信息；每节补充填写指引（写什么、什么算完成），让 WI2 起的盘点/方案写作可以机械复制。
- AI decision: 状态图例四档（⏳ 计划中 / 🚧 调研 / 📐 方案 / ✅ 原型已验证）与证据等级三档（`[V]` 本仓库实测 / `[S]` 官方文档·源码 / `[U]` 未验证）沿用 `moonbit-guide` 主索引既有惯例，不另起一套。
- AI decision: 尚不存在的 WI 交付物（WI6–WI25 难点文档、`examples/prototypes/`）在表格中以代码路径占位、不加 markdown 链接，避免悬空引用打挂 `check-doc-references`；WI 文档落盘时再改为实链。
- Bookkeeping: `docs/moonbit-guide/index.md` §1 任务路由与 §2 目录树已登记 `07-porting-difficulties/`（🚧，与主索引图例一致）。WI1 骨架待验收后由 coordinator 勾选 roadmap。
- Verification: `moon check --deny-warn` exit 0；`check-doc-references` / `check-doc-timeliness` / `check-docs-garbled` exit 0。

### WI2 nop-platform 盘点

- WI2 完成 nop-platform 移植难点盘点（[00-inventory.md](../../moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md)）：共 10 项难点（7 项 roadmap 已知 + 3 项新发现待立项）。严重度分布：高 ×5（error model、无反射、值与数值、并发事务、持久化），中 ×4（语言前端、序列化资源、依赖缓存、Office 格式栈），低 ×1（ThreadLocal 上下文）。全部难点均附 `~/app/nop-entropy` 只读取证的绝对路径与关键类名（未引用 `_tmp/` 副本），并附 5 条证据抽查记录。
- 关键发现：① 反射层（`nop-core/reflect` 的 `IClassModel` 体系）是序列化/IoC/ORM 实体访问的共同地基，其替代范式（静态注册 vs 元描述驱动）会约束 D2/D5/D7 三个难点的 API 形状，应在 WI7 尽早锁定；② MoonBit 十进制库与 Java `BigDecimal` 的逐操作语义对齐是数值难点的最大未决风险，建议差分测试先行。
- 状态同步：`nop-platform/README.md` WI2 行改实链 🚧 并新增「待立项候选」小节；`07-porting-difficulties/index.md` §3 WI2 行 ⏳→🚧 加实链（roadmap 勾选由 coordinator 验收后执行）。

### WI3 nop-chaos-flux 盘点

- WI3 完成 nop-chaos-flux 移植难点盘点（[00-inventory.md](../../moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md)）：共 7 项难点（5 项 roadmap 已知 + 2 项新发现待立项）。严重度分布：高 ×4（kernel/UI 分层与 wasm 互操作、zustand 状态模型、TS 类型系统映射、表达式编译器与差分测试），中 ×3（测试迁移、动态值 ValueAdapter、globalThis 全局注册表）。全部难点均附 flux 语料仓库（`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`，只读）的绝对路径与关键导出名，未引用 `_tmp/`/`tests/e2e/artifacts/`/`dist/`/`node_modules/` 副本，并附 5 条证据抽查记录。
- 关键发现：① `flux-core` 全目录零 `from 'react'`（kernel 无 UI 依赖），但契约层（renderer-definition/prop-contracts/capability-contract-drift）类型面大，wasm ABI 定型后难返工，应在 WI13 最先锁定；② `flux-runtime/src/scope-store.ts` 把写观察者注册表挂 `globalThis`（`__NOP_FLUX_STORE_WRITE_REGISTRY__`）以支撑宿主多模块副本共享——MoonBit/wasm 无等价宿主全局单例，需显式注入（新发现 N2）。
- 状态同步：`nop-chaos-flux/README.md` WI3 行改实链 🚧 并新增「待立项候选」小节；`07-porting-difficulties/index.md` §3 WI3 行 ⏳→🚧 加实链（roadmap 勾选由 coordinator 验收后执行）。

### WI4 nop-app-erp 盘点

- WI4 完成 nop-app-erp 移植难点盘点（[00-inventory.md](../../moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md)）：共 6 项难点（4 项 roadmap 已知 + 2 项新发现待立项）。严重度分布：高 ×2（域模型+Delta+codegen 三层模型栈、凭证/成本/库存核心算法），中 ×3（状态机/审批/权限、数据规模与性能、报表聚合新发现），低 ×1（i18n 资源横切新发现）。全部难点均附 `/Users/abc/app/nop-app-erp` 只读取证的绝对路径与关键类名（模型 XML 引 `src/main/resources/_vfs/` 原件，未引用 `target/`/`_tmp/` 等副本），并附 5 条证据抽查记录。
- 关键发现：① 语料内 xbiz/xmeta 各 736 组，`_ErpFinVoucher.xbiz` 的 `x:gen-extends`/`x:post-extends` 依赖 `biz-gen.xlib` 运行期模型求值注入标准 CRUD——生成策略（编译期翻译 vs 运行期裁剪）不定型则全部业务 WI 无法开工，应在 WI18 最先锁定；② 库存核心难点是「算法 + 事务 + ORM 会话」三者耦合：`StockMoveBookkeeper`（482 行）以 `tryUpdateWithVersionCheck` 乐观锁过账，`TraceChainQuery.batchTrace` 按批次全量聚合移动单与流水，性能等价依赖平台层 WI10 的查询边界结论。
- 状态同步：`nop-app-erp/README.md` WI4 行改实链 🚧（「验收中」）并新增「待立项候选」小节；`07-porting-difficulties/index.md` §3 WI4 行 ⏳→🚧 加实链（roadmap 勾选由 coordinator 验收后执行）。
- WI4 验收闭环（coordinator）：独立审计 accepted（payload ea5edac3…，6 路径全文件）。审计 nit 已处置：D2「8 种成本策略」勘误为「7 种策略 + CostMethodResolver 选择器」。Record-note 评估：无产品缺陷，不写 docs/bugs/；「盘点证据禁引构建副本目录（_dump/、target/ 等）」为可复用实践但已内化为 plan 排除清单条款，暂不单独立 docs/lessons/（ reopened trigger：后续 WI 重复踩坑时升级为 lesson）。

### WI5 nop-app-iot 盘点

- WI5 完成 nop-app-iot 移植难点盘点（[00-inventory.md](../../moonbit-guide/07-porting-difficulties/nop-app-iot/00-inventory.md)）：共 9 项难点（4 项 roadmap 已知 + 5 项新发现待立项）。严重度分布：高 ×3（多协议接入面、时序双后端与查询/降采样语义、CEP/规则链/影子），中 ×4（租户限流/边缘水位/吞吐管道、视频 SIP 信令、OTA 灰度升级、数据导出与云桥），低 ×2（告警通知渠道、数字孪生投影）。全部难点均附 `/Users/abc/app/nop-app-iot` 只读取证的绝对路径与关键类名（语料根 `_vfs/` 运行期副本未取证；未引用 `_tmp/`/`_dump/`/`target/` 等副本），并附 5 条证据抽查记录。
- 关键发现：① 协议面宽于 roadmap 四协议——语料实际并存 8 种接入面（MQTT/CoAP/HTTP/PLC4X-Modbus/OPC-UA/SNMP/BACnet/SIP），且最大单类达 858 行（`SnmpPollingCollectorService`），WI22 必须先定「MoonBit codec 核心 / host I/O 适配」切分线；② 时序存储双后端存在已成文的逐位一致裁决（ANSI `ROW_NUMBER()` + 整数除法分桶、写队列深度 1000 满时丢弃计数），是 WI23 的硬不变量基础；CEP 走 nop-stream 进程内引擎（`CepRuleEvaluator` 753 行、三模式 + 滑/滚窗口），Groovy 链脚本动作的动态编译在 MoonBit 侧无对应物。
- 状态同步：`nop-app-iot/README.md` WI5 行改实链 🚧（「验收中」）并新增「待立项候选」小节（5 项）；`07-porting-difficulties/index.md` §3 WI5 行 ⏳→🚧 加实链（roadmap 勾选由 coordinator 验收后执行）。
- WI5 验收闭环（coordinator）：独立审计 accepted（payload 00a12bc0…，6 路径全文件；20 条证据独立复核）。Record-note 评估：无产品缺陷，不写 docs/bugs/；「语料根 _vfs/ 运行期副本 vs module 内 src/main/resources/_vfs/ 原件」的取证区分已内化为 plan 排除条款（WI4/WI5 均复用），暂不单独立 docs/lessons/（reopened trigger：后续 WI 误引副本时升级）。M1 盘点阶段（WI1–WI5）至此全部收口。

## WI6 错误模型方案落盘（2026-12-23，wi6-executor）

- WI6 完成 nop 错误模型移植难点方案（[01-error-model.md](../../moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md)，八节结构）：**推荐方案一句话**——按域拆 `suberror`（变体对应错误码）+ 统一 `ErrCtx` 不可变载荷（code/status/seq/loc/params/bizFatal/notRollback）承载 NopException 全部语义字段，域内 `raise` 传播、仅 API 边界 `catch` 降级为 `Result[T, FailureBean]`。
- 关键取舍：错误码注册表从 Java 运行期 `ErrorCode.define` 字符串注册改为 MoonBit 编译期变体 + 字符串双轨（变体供类型判定、字符串供跨层映射），换取 `catch` 分支编译期穷尽性检查；代价是失去配置文件驱动的动态注册/i18n 映射，需代码生成补齐（记入 R-2，与 WI7 同范式）。
- 样例验证 [V]：`_tmp/error-model-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` 四后端（wasm/wasm-gc/js/native）各 5/5 通过；根工作区 `moon check --deny-warn` / `moon test --target all` 复跑仍绿。
- 状态同步：`nop-platform/README.md` WI6 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI6 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。P0 原型规则衔接：完整原型归 WI26 `examples/prototypes/value_and_errors/`，本文档 §6 已显式引用。
- WI6 验收闭环（coordinator）：独立审计 accepted（6 路径全文件；[V] 样例四后端独立复跑 5/5；6 处 throw/catch 行级引用复核）。Record-note 评估：无产品缺陷，不写 docs/bugs/；「MoonBit 错误构造以仓库 guide 记载为准、未记载构造须 scratch 实测」为可复用实践，但已内化为 plan 条款，暂不立 docs/lessons/（reopen trigger：guide 未覆盖的新构造再次引发语义误判时升级）。工具链废弃告警（derive()→#derive()、Show→Debug 等）已记录在文档 §5，属语料维护信息而非缺陷。

## WI7 无运行时反射方案落盘（2026-12-23，wi7-executor）

- WI7 完成 nop 无运行时反射移植难点方案（[02-no-reflection.md](../../moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md)，八节结构）：**推荐方案一句话**——静态已知类型走「显式 registry + trait 分派（`impl BeanOps` 即元对象）+ 类型级 meta 表」，xmeta/xmir 用户自定义模型保留数据驱动解释路线（接 WI8 `Value`/WI11 解释器），AOP 为源生成/显式包装（`AopCodeGenerator` 本就非织入），GraalVM 反射注册面在 MoonBit 侧自然消失。
- 关键取舍：属性名分派从 Java 运行期哈希查表改为编译期 `match`（热路径可内联为直接字段访问），代价是失去按字符串动态扩展属性的能力——该能力由解释路线承接；两路线分界与 Java 语料现实（`IClassModel` 只服务静态类、xmeta 本就数据驱动）一致。
- 样例验证 [V]：`_tmp/no-reflection-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` 四后端各 6/6 通过；根工作区复跑仍绿。P0 原型规则衔接：M6 清单（WI26–WI32）无反射原型，完整原型推迟（依赖 IoC 装配方案定型），建议 roadmap 增补原型 WI，scratch 为当前最小可运行验证（§6 已显式说明）。
- 状态同步：`nop-platform/README.md` WI7 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI7 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI7 验收闭环（coordinator）：独立审计 round 1 rejected——blocking B1：roadmap WI7 勾选在本 payload 中先于独立验收出现（与 plan Non-Goals 及 guide「coordinator 为唯一 roadmap 写手」表述不一致），已回退为未勾选，待审计 accepted 后再由 coordinator 落勾。P2 更正：`GenAopProxy.java` 存在于 `nop-codegen/task/`（执行者误报为不存在），`ReflectConfigGenerator` 位于 `nop-codegen/graalvm/`；plan 取证条目已按实际位置更正。Record-note 评估：B1 暴露「coordinator 先行 tick + 文档措辞『验收后执行』」的时序矛盾在 WI1–WI6 未被抓出（审计对措辞敏感度不一）——值得沉淀为流程教训：先审计 accepted、后 tick（或统一措辞）。按 guide 记录规则在首个 closure 完成时一并写入 docs/lessons/，本条先留 reopen 记号。

## WI8 动态值与数值精度方案落盘（2026-12-23，wi8-executor）

- WI8 完成 nop 动态值/数值精度移植难点方案（[03-value-and-numeric-model.md](../../moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md)，八节结构）：**推荐方案一句话**——`Value` enum（VNull/VBool/VInt/VDec/VStr/VList/VMap）统一 Java `Object` 万能值，数值走 i64 十进制定点 `Dec { unscaled : Int64, scale : Int }`（与 BigDecimal unscaledValue+scale 同构），静态提升表 + compareTo 比较 + 数值感知 `value_eq` 与结构化 Eq 双轨，JSON 边界以 `Json::Number(repr=精确文本)` 保证定点/长整型往返恒等。
- 关键取舍：用 `Int64` unscaled 的有限值域（±9.2×10^18，乘法可溢出，溢出可判定）换「四后端语义一致」的确定性——否决 f64 一刀切（精度红线）、字符串十进制（热路径性能）、host decimal 适配（后端语义分叉）；i128 与 host 加速作为 §7 升级路径推迟到 WI26 实测后再定。equals 含 scale 陷阱（`BigDecimal.equals` vs `compareTo`）以 derive Eq 与 `value_eq` 双轨显式建模并写入验收 A-5。
- 取证注意：盘点草拟的 `NopValue`/`ObjectOrMissing` 经 grep 核验在语料中不存在（未采信）；证据以 `MathHelper.java`（第 1100/1163/1173 行 RoundingMode 调用点、第 483 行提升表）与 `ConvertHelper.java`（第 525–553 行 `toBigDecimal` 分派链）为中心。
- 样例验证 [V]：`_tmp/value-numeric-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` 四后端各 8/8 通过（含 100 组定点 round-trip、提升表逐格、equals-with-scale 陷阱、2^53+1 repr 往返）；根工作区复跑仍绿。P0 原型规则衔接：完整原型归 WI26 `examples/prototypes/value_and_errors/`（与 WI6 错误模型合流），本文档 §6 已写成 WI26 可直接执行的验收清单。

## WI9 并发、异步与事务方案落盘（2026-12-23，wi9-executor）

- WI9 完成 nop 并发/事务移植难点方案（[04-concurrency-and-transactions.md](../../moonbit-guide/07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md)，八节结构）：**推荐方案一句话**——任务编排统一落 MoonBit 结构化并发（`with_task_group`/`spawn`/`protect_from_cancel`），事务与上下文从「线程绑定 ThreadLocal」改为显式作用域对象（`TxScope` + `ctx~`），编程式 `withTx` 骨架镜像 `TransactionTemplateImpl` 的六值传播 switch 与 `shouldRollback` rollback 判定，真并发需求收敛到边界处 host 原语（`@asy.Mutex`/`Timer`）。
- 关键取舍：否决全同步单线程化（吞吐红线）与每后端三套运行时（语义对齐无编译期保障，记为 native 真并发需求回归时的升级路径）；代价是 `ThreadLocal` 隐式传播改显式参数的签名侵入面与 CPU 密集并行负载的放弃（语料无业务面证据）。注解通道裁决：语料存在 Spring 式 `@Transactional`（经 `TransactionalMethodInterceptor`/`TransactionActionDecoratorCollector` 落到编程式模板调用），非独立事务机制，MoonBit 侧由调用点显式化或源生成承接（与 WI7 AOP 同范式）。
- 样例验证 [V]：`_tmp/concurrency-tx-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` wasm/js/native 各 10/10 通过；wasm-gc async 测试 unsupported: 10（guide §6 明文预期的后端差异，如实登记非失败）；根工作区复跑仍绿。P0 原型规则衔接：M6 清单（WI26–WI32）无并发/事务原型，§6 已写成双分支裁决——建议 roadmap 增补 `examples/prototypes/concurrency_tx/` 原型 WI（验收 A-8），若不增补则推迟至 WI10 持久化边界定型后合流验证。
- 状态同步：`nop-platform/README.md` WI9 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI9 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- 状态同步：`nop-platform/README.md` WI8 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI8 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI8 验收闭环（coordinator）：独立审计 accepted（round 1，6 路径；scratch 四后端 8/8 独立复跑；行级引用逐条复核）。accept-then-tick 顺序（lessons/02）首次完整执行：审计期间 roadmap 保持未勾，accepted 后 coordinator 落勾并复 snapshot（digest 归一化收敛）。Record-note 评估：无产品缺陷，不写 docs/bugs/；lessons/02 本轮已按新流程落地验证，暂不需新增 lesson（reopen trigger：后续审计再抓到时序/措辞矛盾时复盘 lessons/02 条款）。
- WI9 验收闭环（coordinator）：独立审计 accepted（round 1；scratch wasm/js/native 10/10 + wasm-gc unsupported 按 guide §6 如实登记；15+ 证据路径复核）。重要取证更正：语料存在 Spring 式 `@Transactional`（TransactionalMethodInterceptor 等），定性为编程式事务模板的声明式外壳——MoonBit 侧需显式化或源生成承接。P0 裁决双分支写死：建议 roadmap 增补 concurrency_tx 原型 WI，否则推迟至 WI10 合流。Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（accept-then-tick 流程 round 1 即通过，lessons/02 运行有效）。

## WI10 持久化边界方案落盘（2026-12-23，wi10-executor）

- WI10 完成 nop 持久化边界移植难点方案（[05-persistence-boundary.md](../../moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md)，八节结构）：**推荐方案一句话**——kernel 侧收窄为最小 `Driver` trait（execute + 事务三步）+ 显式 `Session[D]` 脏跟踪骨架（attach/modify/flush 生成参数化 `SqlDesc { sql, values }`，绑定值经 WI8 `Value`），真实驱动逐后端落 host 适配层（native C stub libpq/sqlite3、js `extern "js"` 宿主 driver、wasm/wasm-gc host import），session 生命周期挂接 WI9 `with_tx`（begin 快照 → commit 前 flush → rollback 恢复快照）。
- 关键取舍：JDBC API 不做完整复刻——`DatabaseMetaData` 元数据探测移出 kernel trait（按需扩展，返工点记 §7 R-4）；连接池在单任务后端退化为作用域连接；roadmap 提名的 `moondb` 因 guide/依赖无 API 记载、无四后端实测证据被否决为当下方案，保留为候选 C 的 `Driver` 实现观察项（§7 R-5，接口不变无返工）。工具链事实：trait 不能直接作字段类型，session 经 `D : Driver` 泛型约束注入（§7 R-6 随上游演进复跑）。
- 取证注意：语料无字面 `IDao.java`，DAO API 实为 `IDaoProvider`/`IDaoComponent`/`IDaoEntity`（provider 模式，review P2 处置）；带行号调用点以 `JdbcTemplateImpl.java`（连接第 130/231 行、PreparedStatement 第 326/364/431 行）与 `OrmSessionImpl.java`（flush 脏标记裁定第 221-233 行、attach 第 1435 行、detach 第 1472 行）为中心。
- 样例验证 [V]：`_tmp/persistence-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` 四后端（wasm/wasm-gc/js/native）各 9/9 通过（纯同步 kernel 逻辑，无 WI9 的 wasm-gc async unsupported 差异）；根工作区复跑仍绿。P0 原型规则衔接：WI27 EQL subset deps 明示依赖本 WI，§6 已给出 W-1～W-4 前置验收项（`SqlDesc` 参数化输出、方言表分派、`Driver` 执行底座、WI8 `Value` 统一值表示）。
- 状态同步：`nop-platform/README.md` WI10 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI10 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI10 验收闭环（coordinator）：独立审计 accepted（round 1；scratch 四后端 9/9 全绿无 unsupported；证据行级引用逐条复核含 OrmSessionImpl flush 裁定）。推荐方案：最小 Driver trait + Session[D] 泛型脏跟踪 + SqlDesc 参数化描述；`moondb` 显式候选并 [U] 否决（保留观察项）。§6 交付 WI27 前置契约 W-1～W-4（SqlDesc 参数化、方言表分派、Driver 执行底座、WI8 Value 统一值表示）。Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（流程稳定运行）。M2 平台难点至此完成 WI6–WI10 五项，剩 WI11（语言前端）、WI12（序列化与资源）。

## WI11 语言前端方案落盘（2026-12-23，wi11-executor）

- WI11 完成 nop 语言前端移植难点方案（[06-language-frontend.md](../../moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md)，八节结构）：**推荐方案一句话**——词法手写（或 moonlex）+ 语法手写 RD（谓词→布尔函数、左递归→运算符分层）+ enum AST match 穷尽遍历（替代 visitor 双分派）+ 树遍历解释 VM（操作码化推迟为 WI28 原型）+ 同步 token 集错误恢复（`;` 同步点 + 占位节点）。
- 关键取舍：moonyacc 全文法直译被否决——XLangParser.g4 的 13 处语义谓词（:166/:179/:202 等）超出生成器能力边界（parser-generators :109-110），谓词改写等价于重写文法且丢失错误恢复；代价是「文法文件作为单一事实源」的丧失，语义等价靠 WI16 差分测试兜底。
- 取证注意：XLang 侧谓词承重（手写基类 XLangParserBase.java:64/:68），EQL 侧 9 个 .g4 共 2490 行谓词 0 处——两 grammar 特征差异支撑分语法的选型表；解释分派证据以 AbstractExecutable.java:76/:139 双分派入口与 128 个 *Executable.java 覆写为中心。
- 样例验证 [V]：`_tmp/lang-frontend-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` 四后端各 7/7 通过（lex→parse→AST→eval 全链路 + 错误恢复测试）；根工作区复跑仍绿。P0/P1 规则衔接：操作码原型即 roadmap WI28（deps: WI11），§6 已给出 W-1～W-4 前置验收契约；EQL 选型结论同时作为 WI27 lexer/parser 输入契约。
- 状态同步：`nop-platform/README.md` WI11 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI11 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI11 验收闭环（coordinator）：独立审计 accepted（round 1；scratch 四后端 7/7 全链路样例独立复跑；谓词/动作计数 XLang 13 vs EQL 0 逐项核对）。推荐方案：手写词法 + 手写 RD（谓词→布尔函数、左递归→运算符分层）+ enum AST match 穷尽遍历 + 树遍历解释 VM；moonyacc 全文法直译否决（13 处语义谓词超生成器能力 + 无错误恢复）。选型结论作为 WI27 输入契约，W-1～W-4 为 WI28 前置验收项。Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（流程稳定）。M2 平台难点完成 6/7，剩 WI12（序列化与资源）。

## WI12 序列化与资源方案落盘（2026-12-23，wi12-executor）

- WI12 完成 nop 序列化/格式/VFS 移植难点方案（[07-serialization-and-resources.md](../../moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md)，八节结构）：**推荐方案一句话**——JSON 走 `Value ⇄ Json` 通用 codec（WI8 `Value` 主路径）+ 热路径手写映射表 + 多态标签编译期注册表（替代 `@JsonTypeInfo`）+ 显式宽松绑定开关；XML 走手写事件流 → `XNode` enum 树 → xdef/xmeta 声明式绑定（接 WI11/WI7）；YAML 走声明子集（block map/seq/标量，超范围显式报错）→ 同一 Json/Value 出口；Excel 走 `Workbook` trait + host 桥接（全量 OOXML 推迟）；VFS 走 `ResourceStore` trait 分层组合 + delta 前缀路由 + 显式租户前缀（`/tenant:<id>/`，替代 ThreadLocal）。
- 关键取舍：`@json.parse` 不保留 `Json::Number` 的 repr（实测 repr=None）——文本往返靠整值回退规则保 Int64 精度、非整值显式降级 `VStr` 文本承载（完整精度待 WI8 `VDec` 接入，§7 R-1）；YAML 降级 JSON-only 被否决（snakeyaml 是生产依赖，`JsonTool.isYamlFileExt` 平级路由），全量 YAML 1.2 亦否决，取声明子集；Excel E2 推迟 + host 桥接对齐盘点 N2。
- 取证注意：语料 JSON 入口实为 `JsonTool.java:37`/`XJsonHelper.java`/`JsonParser`，无 `ObjectMapper`/`JsonHelper`；`@JsonTypeInfo` 主源码 3 处（BeanModelBuilder/OrmReferenceModel/ISqlFunctionModel）；XML 入口 `XNodeParser.java:67`/`XRootNodeParser.java:21`，`x:` 是前缀约定（`XDslKeys.java:20`）非 W3C namespace；VFS 实现 `DefaultVirtualFileSystem`/`MultiLayerResourceStore`/`DeltaResourceStore`（delta 路径顺序注释 :37-38）/`InMemoryResourceStore`；租户 `ResourceTenantManager.java:70` ThreadLocal。
- 样例验证 [V]：`_tmp/serialization-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` 四后端（wasm/wasm-gc/js/native）各 10/10 通过（Value↔JSON 100 组样例往返恒等 + 内存 VFS mount/resolve/read/`..`/租户前缀）；根工作区复跑仍绿（含已登记 unsupported 差异）。P0/P1 原型双分支写死：推荐 roadmap M6 增补「config codec + delta VFS」原型 WI，否则以 §5 + WI8/WI11 scratch 组合为最小验证并把 delta/YAML 语义显式登记为 [U]。
- 状态同步：`nop-platform/README.md` WI12 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI12 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI12 验收闭环（coordinator）：独立审计 accepted（round 1；scratch 四后端 10/10 独立复跑；7 条证据路径行级复核）。推荐方案：JSON 走 Value⇄Json 通用 codec + 热路径手写映射 + 多态标签编译期注册表；XML 手写事件流→XNode enum→声明式绑定；YAML 声明子集→同一出口；Excel Workbook trait + host 桥接；VFS ResourceStore trait 分层 + delta 前缀路由 + 显式租户前缀。P0/P1 裁决双分支写死（建议 M6 增补 config_codec_vfs 原型 WI，否则推迟至 WI16 合流）。**M2 nop 平台难点 7/7 全部收口**（WI6–WI12）。Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（流程稳定，accept-then-tick round 1 通过）。

## WI13 Kernel/UI 分层与 wasm 互操作方案落盘（2026-12-23，wi13-executor）

- WI13 完成 flux kernel/UI 分层与 wasm 互操作移植难点方案（[01-kernel-ui-split.md](../../moonbit-guide/07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md)，八节结构）：**推荐方案一句话**——分层 kernel：schema 编译 + 公式求值 + 动作引擎 + 状态变换进 MoonBit kernel，React 渲染订阅留 TS；kernel 对宿主只暴露「扁平导出函数 + 实例私有句柄表 + JSON 序列化边界」的 ABI（`kernel_new/load_schema/get/set/dispatch/render/free/abi_version`），事件上行 dispatch 返回 commitSeq、状态下行 `kernel_render` 产确定性命令描述；迁移先 js 后端直译（零序列化边界）后切 wasm（同一源，`moon test --target all` 保证一致）。
- 关键取舍：全 kernel 化（UI 入 wasm，否决：DOM/React 生态不可随行）与纯 TS 保留（否决：放弃单语言 kernel，公式求值与平台 EQL 双实现漂移）双双否决；事件溯源式无状态 kernel 因全量状态每事件跨界拷贝违反 INV-3 不整体采用，但其「render→命令描述」接口形态被吸收；TS 绑定层手写薄绑定（`flux-kernel-host.ts`）而非全表面代码生成（66 条 export 中类型导出过半，生成器依赖 WI15 未完成的类型翻译）。取证更正：renderer 对 flux-core 的 import 面实测为 2512 处语句 / 801 个非测试 src 文件（review round 1 预估约 180 为低估，按统计口径落档）；「无既有 wasm 构建 / 独立 kernel 包」为 verified negative（语料唯一 wasm 痕迹是 barcode 渲染器的第三方资源加载）。
- N2 边界锁定：`globalThis` 写观察者注册表（scope-store.ts 第 16–27 行）不可入 wasm kernel——kernel 侧零全局可变状态，注册表由宿主初始化时显式注入（INV-4，详细归 WI14）；句柄表是实例私有 ABI 设施而非宿主全局注册表。
- 样例验证 [V]：`_tmp/kernel-ui-scratch/` 独立 moon 包（foreign_library + `#export_name` 导出面），`moon check --deny-warn` 0 告警，`moon test --target all` 四后端（wasm/wasm-gc/js/native）各 4/4 通过（schema→状态→render 命令描述全链路 + 差分性质 + 显式 VNull + ABI 句柄表含无效句柄）；根工作区复跑仍绿。
- P0/P1 原型归置双分支写死：建议 roadmap M6 增补 `kernel_differential` 原型 WI（deps WI13/WI16，交付 TS 对照差分 runner）；若 coordinator 否决增补，则差分等价（A-1）推迟至 WI16/WI17 测试基线合流执行，合流前 A-1 保持「未验证」登记不声称差分已证明。
- 状态同步：`nop-chaos-flux/README.md` WI13 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI13 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI13 验收闭环（coordinator）：独立审计 accepted（round 1；scratch 四后端 4/4 独立复跑；证据行级复核含 hooks.ts:2-7 边界调用点、scope-store.ts:16-27 INV-4）。推荐方案：分层 kernel（schema+公式+动作引擎+状态变换进 MoonBit，渲染订阅留 TS）；ABI = 扁平导出 8 函数 + 实例私有句柄表 + JSON 序列化边界；迁移先 js 后端直译再切 wasm。import 面实测 2512 语句/801 非测试文件。P0 双分支裁决写死（建议 M6 增补 kernel_differential 原型 WI，否则推迟 WI16/WI17 合流）。Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（流程稳定）。
- WI14 完成 flux 状态模型（zustand stores → 纯 MoonBit 状态变换）移植难点方案（[02-state-model.md](../../moonbit-guide/07-porting-difficulties/nop-chaos-flux/02-state-model.md)，八节结构）：**推荐方案一句话**——分域不可变快照 struct（form/page/surface/scope 四域 `DomainState { data, revision }` + `commit_seq`）+ 纯变换 `apply(state, action) -> (state', notifications)` + 显式通知（域 revision + 路径集，写相同值零通知）+ per-instance 注入观察者（`pub(open) trait StoreWriteObserver` + `ObserverSet`，跨实例共享降级为宿主组合语义，WI13 R-5 裁决）。
- 关键取舍：单棵不可变树（否决：MoonBit 无内建持久化 Map，HAMT 自实现成本高 + 单树压平域 revision 粒度）与事件溯源主载体（否决：读路径高频同步订阅下重放推导不可行，仅保留「重放」为确定性验收机制）双双否决；与 flux 现状同构的分域整片替换（19 处 `setState` 写入点逐条机械映射）优先；N1 叶子 `unknown/any` 建模显式登记交叉 WI15（INV-S7），本 WI 只落 `Value` 最小子集占位。
- 样例验证 [V]：`_tmp/state-model-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` 四后端（wasm/wasm-gc/js/native）各 4/4 通过（action 序列重放确定性、域粒度通知、等值零通知、ObserverSet 跨实例注入）；根工作区复跑仍绿。
- P0/P1 原型归置双分支写死：建议 roadmap M6 增补「状态差分原型 WI」（`examples/prototypes/state_diff/`，deps WI14/WI15，交付 TS store 测试向量 → 通知序列 golden 差分）；若不增补则差分验证推迟至 WI17 测试基线合流，并入其验收标准。
- 状态同步：`nop-chaos-flux/README.md` WI14 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI14 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI14 验收闭环（coordinator）：独立审计 accepted（round 1；scratch 四后端 4/4 独立复跑；11 文件口径统计精确复现 19 setState/6 subscribe/3 notify；证据行级引用复核）。推荐方案：分域不可变快照 struct（DomainState{data, revision} + commit_seq）+ 纯变换 apply(state, action) -> (state', notifications) + 等值写入零通知 + per-instance 注入 StoreWriteObserver（WI13 R-5 裁决：跨实例共享降级为宿主组合语义）。N1 Value/unknown 叶子建模显式归 WI15（INV-S7）。P0 双分支裁决写死。Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（流程稳定）。
- WI15 完成 flux TS 类型系统移植难点方案（[03-ts-types.md](../../moonbit-guide/07-porting-difficulties/nop-chaos-flux/03-ts-types.md)，八节结构）：**推荐方案一句话**——union 走 enum（字面量 union 直接枚举 + 反序列化边界 `parse`；判别 union 的 `kind` 折叠为构造器标签由穷尽 match 承担收窄；大开放 union 加 `Other(String)` 保真）、optional 走 `T?` 字段 + `unwrap_or` 显式缺省（null 与缺失坍缩为 `None` 登记语义损失）、工具类型（Omit/Pick/Partial/Record）走逐类型手写展开 + 字段对账测试钉住派生关系、泛型走 trait 约束 + 条件类型裁剪为显式键表 + 完整性测试、`unknown/any` 叶子统一 `Value`（对齐 WI8 全集，INV-S7 落地）+ per-site 三条例外规则（内部不变量具体类型/类型已知站点/显式 `as_*` 逃逸口）。
- 关键取舍：结构化类型改 nominal 是最大显式化成本（「形状即兼容」消失，兼容关系必须 `impl` 声明，换来 impl 一致性与无歧义 ABI 面）；工具类型粒度裁决为逐类型手写而非泛型 trait 近似（MoonBit 无类型级计算，技术不可行 [S]）；如实记录语料 `flux-core/src` 无 `infer` 命中（条件类型仅 `extends ? :` 与映射类型两形，裁剪面收窄）。
- 样例验证 [V]：`_tmp/ts-types-scratch/` 独立 moon 包，`moon check --deny-warn` 0 告警，`moon test --target all` 四后端（wasm/wasm-gc/js/native）各 7/7 通过（literal/discriminated/open union、optional→Option、Omit/Partial/structural→trait、泛型约束 + 键表完整性、Value 叶子 + `as_*` 正反例）；根工作区复跑仍绿。
- P0/P1 原型归置双分支写死：建议 roadmap M6 增补「类型映射原型 WI」（`examples/prototypes/ts_type_mapping/`，deps WI15/WI8，交付 types/ 33 文件契约全量映射 + 字段对账矩阵）；若不增补则全量契约覆盖由 WI16（schema/AST 契约类型落地）与 WI17（对账清单并入 golden 验收）分段兜底。
- 状态同步：`nop-chaos-flux/README.md` WI15 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI15 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI15 验收闭环（coordinator）：独立审计 round 1 rejected（B1：§8 一条证据路径笔误 types/ 段多余）→ 修复 → round 2 accepted。推荐方案：union→enum（含 Other(String) 开放兜底）、optional→T?+显式缺省、工具类型逐类型手写展开+字段对账测试、泛型 trait 约束+条件类型裁剪键表、unknown/any 叶子统一 Value（INV-S7 落地）+ per-site 三条例外。统计如实落档（infer=0，Record 298/Partial 26/Omit 9/unknown 620）。P0 双分支裁决写死（建议 M6 增补 ts_type_mapping 原型 WI，否则 WI16/WI17 分段兜底）。Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（证据路径笔误属既有行级复核纪律覆盖范围）。
- WI16 完成 flux 表达式/公式编译器移植与差分测试难点方案（[04-expression-and-compiler.md](../../moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md)，八节结构）：**推荐方案一句话**——前端承袭 WI11 手写 RD + 双字符长优先 lexer + enum AST（12 层优先级/结合性逐层机械对应 parseFormula），求值走 `Value` enum 叶子（null/undefined 显式双变体）+ 单点 `apply_bin` 提升/相等投影（JS 语义 R1–R15 规则表逐条映射），编译层按 TS 既有 compile/ 逐件映射为「AST 直解释 + 编译期折叠/依赖投影/显式 Map+epoch 缓存壳层」（操作码 VM 推迟归 WI28），差分测试走静态向量抽取 + 表驱动双向比对（16 个 formula 测试文件断言为基线，三类偏差裁决：数值表示/字符串语义/错误分类）。
- 关键取舍：AST 直解释 + 编译期分析壳层（采纳，TS 现状即「编译期分析 + 运行期闭包解释」）vs 操作码 VM（推迟，WI11/WI28 既定归置）；差分基线取静态向量抽取 + TS 断言取证（TS 侧样例执行保持 scope 外，review 备案）vs 双实现并跑（否决：依赖 WI13 ABI 未定型）与 golden 快照（留给 WI17，不抢跑归置决策）；`reportError` 容错通知通道 vs MoonBit checked error 的差异按「错误分类」偏差登记（R12），`UnpopulatedScopeAccessError` 消息跨包判别契约（verbatim）降级为错误构造匹配（R-3）。
- 样例验证 [V]：`_tmp/expression-compiler-scratch/` 独立 moon 包（13 变体 AST + 9 层 RD + 26+4 差分向量 + 11 内联测试，覆盖短路/提升/双空/成员访问/lazy IF/五类错误），`moon check --deny-warn` 0 告警，`moon test --target all` 四后端各 11/11 通过；根工作区复跑仍绿。新增工具链事实：`raise` 注解不支持 error union（宽化 `raise Error` 规避）、`test` 为保留字、match 分支多条语句须包块、`Double::NAN` 不可作构造器引用。
- P0/P1 原型归置双分支写死：建议 roadmap 增补「公式差分原型 WI」（`examples/prototypes/formula_differential/`，deps WI11/WI16，交付向量抽取脚本 + 全量向量集 + 偏差裁决器）；若不增补则推迟至 WI17 golden 基线合流，本 WI §4.2 向量格式与三类偏差裁决规则并入其验收标准。
- 状态同步：`nop-chaos-flux/README.md` WI16 行实链「📐 方案（样例已验证）」；`07-porting-difficulties/index.md` §3 WI16 行实链「验收中」（不声称 roadmap tick；roadmap 勾选由 coordinator 验收后执行）。
- WI16 验收闭环（coordinator）：独立审计 accepted（round 1；scratch 四后端 11/11 独立复跑；30 条差分向量核验 26+4；证据行级复核含 evaluator.ts:278 求值分派、builtins.ts:56 installBuiltins=33 registerFunction）。推荐方案：WI11 手写 RD + 双字符长优先 lexer + enum AST 承袭；求值 Value enum 叶子（null/undefined 显式双变体）+ apply_bin 提升/相等投影（R1–R15 逐条映射）；编译层映射为 AST 直解释 + 编译期折叠/依赖投影/显式缓存壳层；差分走静态向量抽取 + 表驱动双向比对（三类偏差裁决）。P0 双分支裁决写死（建议 M6 增补 formula_differential 原型 WI deps WI11/WI16，否则推迟 WI17 golden 合流）。Record-note 评估：无产品缺陷，不写 docs/bugs/；无新 lesson（流程稳定）。
