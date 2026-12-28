/// assembly 包 — 运行时装配/启动兼容证据包（nop-service-runtime-compat WI1）。
///
/// 职责：CoreInitialization 优先级阶梯/initializeTo 分级推进/boot-fail 签名/
/// 关闭语义/bean 装配序/模块扫描的端到端序列契约投影 + ServiceContext 全链传播 +
/// §4.4 第 2 层服务面配置键接入 + 插件边界 fail-closed 登记。宿主面以注入闭包承载。
///
/// 上游探锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// （逐文件锚见 assembly.mbt 包头注——CoreInitialization.java:92-128/125-128/157-206、
/// CoreConstants.java:198-221、IocCoreInitializer.java:44-77/70-77、
/// AppBeanContainerLoader.java:76-95/113-176、ModuleManager.java:80-104/105-127、
/// NopApplication.java:31-78、ShutdownHook.java:33-60、ContextProvider.java:28-66、
/// IContext.java:41-68、ServiceContextImpl.java:122-132、
/// TransactionActionDecorator.java:41-45）。
///
/// 不变量：INV-A1 优先级阶梯钉定（CONFIG<VFS<IOC<POST_PROCESS 逐值）；INV-A2
/// initializeTo 分级推进（同 order 首个运行后 level 推进、后续同 order 跳过）；
/// INV-A3 boot-fail 签名（initialize-fail → 前缀逆序 destroy → 重抛；IoC 步失败
/// → parent 恢复 → 重抛；IoC destroy 先 stop 后切 parent）；INV-A4 bean 装配序
/// （merged 单源 → auto-config → module _app.beans → main → csv）；INV-A5 模块扫描
/// （disabled/enabled 过滤 + TreeMap 逐码点字典序 + version 缺省 1.0）；INV-A6
/// 关闭语义（逆序 destroy、destroy-fail 记 log 不中断、cleanups 守护、destroy-once
/// shutdown hook）；INV-A7 ServiceContext 全链传播（两段式注册 fail-closed、attrs、
/// tenant 作用域、txn 装饰器深度下传）；INV-A8 §4.4 第 2 层服务面键（默认/覆盖/
/// 非法值拒绝/惰性时机）；INV-A9 插件边界 fail-closed（gate 不满足落 LOADED 非
/// FAILED、非法迁移类型化拒绝、聚合非空 EPluginFailed）。
