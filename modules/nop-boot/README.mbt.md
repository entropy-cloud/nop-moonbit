# nop-boot — 启动/模块装配/生命周期（M5-WI24）

`entropy-cloud/nop-boot` 是 nop 平台 MoonBit 移植的启动运行时 module（moon.work 第
26 member，装配收官）：显式 AppConfig 配置面、App 组装 struct、换范式启动序列
config→registry→plugins→app、显式 ordered initializer 列表（ServiceLoader 替代面）、
阶段化生命周期编排（真逆序 LIFO 停机）与 StartupInfoLogger 文本投影。

## 上游探针锚（path@commit 全形钉定，ISS-0045）

- `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-boot/src/main/java/io/nop/boot/`（6 文件子树逐文件核实：NopApplication.java 78 行 / NopBanner.java 28 / NopBootConfigs.java 24 / NopBootConstants.java 12 / StartupInfoLogger.java 222——启动序列/横切装配面小）
- 装配主体实跨初始化族：`nop-kernel/nop-core/src/main/java/io/nop/core/initialize/CoreInitialization.java`（ServiceLoader.load(ICoreInitializer) + SafeOrderedComparator 按 order() 升序 initializeTo 推进；loadBootstrapConfig；失败 → destroy() → rethrow；destroy = CollectionHelper.reverseList 逐 initializer.destroy + cleanups）+ `CoreConstants.java` L198-221（INITIALIZER_PRIORITY_INTERNAL=2800 / START_CONFIG=+40=2840 / REGISTER_VFS=+50=2850 / IOC=ANALYZE(5000)-100=4900——CONFIG<VFS<IOC<INTERNAL 序钉定）。
- 上游启动序列①-⑧（NopApplication.run 实态）：①logStarting → ②command-args（SimpleCommandLineArgsParser）→ ③shutdown-hook（destroy 注册）→ ④CoreInitialization.initialize() → ⑤banner（CFG_BANNER_ENABLED gate，容器初始化后）→ ⑥logStarted → ⑦command branch（nop-exec）→ ⑧destroy。**插件激活非 CoreInitialization 阶段**——上游经 IoC bean 驱动；MoonBit config→registry→plugins→app 为换范式序列，不得暗示上游 plugins 为 registry 后兄弟阶段。

## 包结构

| 包 | 职责 | 上游来源 |
| --- | --- | --- |
| `app` | AppConfig 显式配置面（nop-config provider 入口）+ App 组装 struct + 显式 initializer 序列（order 升序稳定排序）+ startup_sequence（config→registry→plugins→app 偏序）+ banner/命令/run-success 文本投影 | NopApplication.java + NopBootConfigs/Constants.java + CoreInitialization.java + CoreConstants.java L198-221 |
| `lifecycle` | 阶段化编排（startup 四阶段 + disposer 栈；shutdown 真逆序 LIFO）+ 失败部分回退 + StartupInfo 文本投影 | StartupInfoLogger.java + NopApplication.java 序列 + CoreInitialization.destroy |

依赖：`entropy-cloud/nop-core@0.1.0`（Value 值域）、`entropy-cloud/nop-config@0.1.0`
（Composite/Static source + ConfigProvider）、`entropy-cloud/nop-ioc@0.1.0`
（BeanRegistry::assemble 拓扑装配 + destroy_all 面）、`entropy-cloud/nop-plugin@0.1.0`
（六态机 sm + run_lifecycle/EffectScope——插件激活驱动面）。

## 保真 / 降级表

| 面 | Java/upstream 形态 | 本 module 形态 | 判定 |
| --- | --- | --- | --- |
| 启动序列 | NopApplication.run ①-⑧ | lifecycle.startup 四阶段投影 + app.startup_sequence（config→registry→plugins→app 换范式偏序声明） | 保真（换范式序列声明） |
| CoreInitialization 初始化族 | ServiceLoader 发现 + order() 升序（CONFIG<VFS<IOC<INTERNAL）+ initializeTo 分级推进 | **显式 initializer 列表 + sort_initializers 稳定排序**（优先级常量逐值 2840/2850/4900） | 范式换形声明（ServiceLoader = 显式列表） |
| destroy 生命周期 | reverseList 真逆序 + 失败仅记日志继续 + cleanups | shutdown 真逆序 LIFO disposer 栈（INV-L2/L4）；cleanups 面 = 同栈承载 | 保真（单线程面） |
| initialize 失败 | destroy() 全量回退 + rethrow | 已完成前缀真逆序部分回退 + rethrow（initializationLevel 语义同构——失败者不 destroy） | 保真（部分回退更精确化声明） |
| 注解扫描/类路径发现 | IClassModel/注解处理器/类路径扫描 | **范式消灭**：显式构造（BeanMeta + BeanOps impl 显式给出） | 范式消灭声明（Evidence §3） |
| NopBanner | ClassPathResource 文本读取 + System.out | 可选文本投影（banner_text gate = CFG_BANNER_ENABLED） | 降级声明（classpath 发现 = 范式消灭） |
| Web/HTTP 启动横切 | 上游无（宿主 servlet/容器承载） | 不落 | 宿主（计划 Non-Goals） |
| _gen bean 元数据 | XDef 模型生成族 | 显式 BeanMeta 注册表（手写） | 代码生成或显式注册表（谨慎——本期显式注册表） |
| 命令行参数 | SimpleCommandLineArgsParser 完整解析 + ApplicationArguments.set | 最小子集：首参逐字 `nop-exec` + command_executor_enabled 开关 | 降级声明（最小子集） |
| command branch 执行 | ExecCommandProcessor | should_exec_command 判定面（执行器路由 = 宿主） | 降级声明 |
| StartupInfoLogger | Starting/Started + hostname/pid/uptime/classpath/env debug 面 | starting/started 文本投影 + elapsed（时钟 Int 毫秒注入）；pid/uptime/classpath = 宿主环境 | 投影保真；环境面 = 宿主（降级） |
| 插件激活 | 非 CoreInitialization 阶段（IoC bean 驱动 activator） | run_lifecycle 六态机全段驱动（gate=true 全段终 UNLOADED / false no-op LOADED；聚合非空 → EPluginFailed） | 换范式声明（插件激活驱动面，不占上游阶段模型） |
| bootstrap.yaml 装载 | loadBootstrapConfig → ConfigProvider.assignConfigValue | AppConfig.config_vars → StaticConfigSource/ConfigProvider（显式键值） | 保真（注入化） |
| GraalVM native-image 面 | 宿主构建期 | 自然消失 | 非目标（计划 Non-Goals） |
| 并发原语 | synchronized/volatile | 顺序投影（单线程面保真） | 单线程保真；原子性 = 宿主并发面 |

## 发布要件

INV ×2（app/lifecycle 各包源文件头注 INV-B1~B7 / INV-L1~L5 + 包 README）+ 本 module
README + `moon info` mbti ×2；门禁：`moon check --deny-warn`（树/成员）、`--target all`、
`moon fmt --check`、`moon test --target all`（树级基线不回退 + 成员级全绿）、`moon info`
（无 diff）。
