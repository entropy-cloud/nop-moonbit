# nop-boot/app

AppConfig 显式配置面 + App 组装 struct + 显式 initializer 序列（ServiceLoader 换范式）+
启动序列纯函数 `startup_sequence`（config→registry→plugins→app 换范式偏序）+
banner/命令分支/run-success 文本投影。

- 上游探针（path@commit，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopApplication.java`（启动序列①-⑧实态：logStarting → command-args → shutdown-hook → CoreInitialization.initialize() → banner → logStarted → command branch → destroy）
  - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopBootConfigs.java`（nop.banner.enabled=true / nop.boot.print-success=false）
  - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopBootConstants.java`（DEFAULT_BANNER_PATH）
  - `nop-kernel/nop-core/src/main/java/io/nop/core/initialize/CoreInitialization.java`（装配主体：ServiceLoader.load(ICoreInitializer) + order() 升序 initializeTo；失败 → destroy() → rethrow；destroy = reverseList 真逆序）
  - `nop-kernel/nop-core/src/main/java/io/nop/core/CoreConstants.java` L198-221（INTERNAL=2800 / CONFIG=2840 / VFS=2850 / IOC=4900）
- INV-B1~B7 见 `app.mbt` 头注；测试矩阵：启动序列偏序、initializer 升序 + 平序稳定、
  失败 → 已完成前缀逆序 destroy、优先级常量序、配置 face（StaticConfigSource/ConfigProvider）、
  banner gate、命令分支最小子集、插件段语义（gate=true 全段终 UNLOADED / false no-op LOADED）、
  装配缺依赖 → EAssembleFailed。
- 换范式声明：ServiceLoader 发现 → 显式 initializer 列表 + `sort_initializers` 稳定排序；
  注解扫描/类路径发现 → 显式构造（显式 BeanMeta + BeanOps impl）；插件激活非
  CoreInitialization 阶段（上游经 IoC bean 驱动）——config→registry→plugins→app 为
  MoonBit 换范式序列，不暗示上游 plugins 为 registry 后兄弟阶段。
- 投影声明：NopBanner classpath 读取 → 显式文本投影；CoreMetrics 时钟 → Int 毫秒注入
  （lifecycle 包）；命令分支 = 首参 `nop-exec`（ICommandExecutor.java L19 逐字）+ 开关。
