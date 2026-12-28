/// nop-boot/assembly — 运行时装配/启动兼容证据包（nop-service-runtime-compat WI1）。
///
/// 端到端装配序列契约投影：CoreInitialization 优先级阶梯 + initializeTo 分级推进 +
/// boot-fail 签名（initialize-fail → destroy → rethrow + parent-container 恢复）+
/// 关闭语义（逆序 destroy、destroy-fail 记日志不中断）+ bean 装配序 + 模块扫描 +
/// ServiceContext 全链传播 + §4.4 第 2 层服务面配置键 + 插件边界 fail-closed 登记。
/// 全部宿主面以注入闭包承载（无真实 HTTP/RPC/DB 端点——计划 Non-Goals）。
///
/// 上游探针（path@commit，ISS-0045 全形钉定；read-only 祖先已验）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// - `nop-kernel/nop-core/src/main/java/io/nop/core/initialize/CoreInitialization.java:92-128`
///   （initializeTo 按 order() 升级执行 + CFG_CORE_MAX_INITIALIZE_LEVEL 截断；
///   :125-128 失败 → `nop.core.initialize-fail` log + destroy() + NopException 重抛；
///   :157-206 destroy = reverseList 逐 initializer、per-initializer destroy-fail 记 log
///   不中断、cleanups 逐个守护、`nop.core.destroy`）
/// - `nop-kernel/nop-core/src/main/java/io/nop/core/CoreConstants.java:198-221`
///   （INITIALIZER_PRIORITY_INTERNAL=3000-200=2800 / START_CONFIG=+40=2840 /
///   REGISTER_VFS=+50=2850 / REGISTER_COMPONENT=+100=2900 / IOC=ANALYZE(5000)-100=4900 /
///   POST_PROCESS=ANALYZE+100=5100——REGISTER_VFS < IOC < POST_PROCESS 阶梯）
/// - `nop-core-framework/nop-ioc/src/main/java/io/nop/ioc/initialize/IocCoreInitializer.java:44-77`
///   （IOC order；start 失败 → BeanContainer.registerInstance(parentContainer) 恢复后重抛；
///   destroy 先 stop 后切 parent 指针）
/// - `nop-core-framework/nop-ioc/src/main/java/io/nop/ioc/loader/AppBeanContainerLoader.java:76-95,113-176`
///   （merged-beans 命中即单源 → 否则 auto-config → 各 enabled module `_app.beans` →
///   `main` → `nop.ioc.app-beans-files` csv；:117-119 `nop.ioc.process-auto-config-fail`）
/// - `nop-kernel/nop-core/src/main/java/io/nop/core/module/ModuleManager.java:80-104,105-127`
///   （`*/*/_module` 扫描 + disabled 过滤 + enabled 非空 allow-list + TreeMap 排序 +
///   `app.module.yaml` 缺省 version=1.0）
/// - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopApplication.java:31-78`
///   （run：ShutdownHook 注册 destroy → initialize → banner → started → task → run-success）
/// - `nop-kernel/nop-commons/src/main/java/io/nop/commons/service/ShutdownHook.java:33-60`
///   （单例 hook + SafeOrderedComparator 有序 disposables + AtomicBoolean destroyed-once）
/// - `nop-kernel/nop-api-core/src/main/java/io/nop/api/core/context/ContextProvider.java:28-66`
///   （volatile provider 两段式注册：重复非 null 注册 → ALREADY_INITIALIZED、null 注销后
///   instance() → NOT_INITIALIZED；get/setContextAttr；runWithTenantId/runWithoutTenantId）
/// - `nop-kernel/nop-api-core/src/main/java/io/nop/api/core/context/IContext.java:41-68`
///   （tenantId/userId/locale attribute 面）
/// - `nop-kernel/nop-core/src/main/java/io/nop/core/context/ServiceContextImpl.java:122-132`
///   （newServiceContextImpl 派生——此处投影为已交付 @biz.ServiceContext 字段更新派生）
/// - `nop-service-framework/nop-biz/src/main/java/io/nop/biz/decorator/TransactionActionDecorator.java:41-45`
///   （txn 传播经 decorator → ITransactionTemplate propagation——投影为装饰器闭包内
///   txn_depth 派生下传）
/// - 配置面：§4.4 第 2 层平台公开配置变量（`docs/architecture/nop-compatibility-scope.md`）——
///   增量仅服务面键集，复用已交付 `nop-config/source` TypedConfigVar/boot_rejections/
///   runtime_rejection/env 映射拒绝面（零重做）。
/// - 插件边界：已交付 `nop-plugin` sm 六态机 + defn run_lifecycle ↔ `nop-boot/app`
///   PluginActivation/PluginState（fail-closed：门控不满足落 LOADED 非 FAILED，不静默激活）。
///
/// 换范式声明：线程/线程局部存储不可移植——ContextProvider 的 volatile/ThreadLocal
/// 载体降级为单线程显式 holder（README 降级表）；JVM ServiceLoader/JNDI/真实容器 =
/// 宿主（闭包注入）。
///
/// 不变量（INV）：
/// - INV-A1：优先级阶梯钉定 CONFIG(2840) < VFS(2850) < IOC(4900) < POST_PROCESS(5100)
///   （CoreConstants L198-221：REGISTER_VFS < IOC=ANALYZE−100 < POST_PROCESS=ANALYZE+100）。
/// - INV-A2：initializeTo 投影——order 升序稳定排序；order ≤ from_level（固定捕获）跳过；
///   order > max_level 显式 skip（skip-initializer-for-high-level 面）；逐 initializer
///   推进 initializationLevel。
/// - INV-A3：boot-fail 签名——initialize 中途失败 → `nop.core.initialize-fail` 记录 +
///   已运行前缀真逆序 destroy（per-destroy-fail 记 log 不中断）→ 原错误重抛；
///   IoC 步失败 → parent-container 恢复 → 重抛（IocCoreInitializer :44-77）；
///   IoC destroy = 先 stop 后切 parent。
/// - INV-A4：bean 装配序钉定——merged-beans 命中即单源；否则 auto-config →
///   enabled modules `_app.beans` → `main` → `nop.ioc.app-beans-files` csv
///   （AppBeanContainerLoader :76-95/113-176 逐序）。
/// - INV-A5：模块扫描投影——`*/*/_module` 发现、disabled 集跳过、enabled 非空
///   allow-list、TreeMap 字典序落定；`app.module.yaml` 缺省 version="1.0"
///   （ModuleManager :80-104/105-127）。
/// - INV-A6：关闭语义——destroy 真逆序、per-initializer destroy-fail 记 log 不中断、
///   cleanups 逐个守护、`nop.core.destroy` 收尾；ShutdownHook destroyed-once
///   （第二次 run 零效果，AtomicBoolean 投影）。
/// - INV-A7：ServiceContext 全链传播——provider 两段式注册 fail-closed（重复非 null
///   → EAlreadyInitialized、注销后 → ENotInitialized）；attrs set/get 经已交付
///   @biz.ServiceContext；tenant 作用域运行（run-with/without-tenant-id 恢复原值）；
///   txn 装饰器 = 最小 order 最外层，深度 +1 下传、外层原 ctx 深度不变
///   （TransactionActionDecorator :41-45 传播投影）。
/// - INV-A8：§4.4 第 2 层服务面键——默认（resolve 无值 → 无拒绝、默认生效）、覆盖
///   （合法值放行）、非法值拒绝（Boolean 键 `yes` → var-convert-to-type-fail，BootEager
///   boot 期拒绝；RuntimeLazy 键 boot 期不读——惰性契约），复用已交付 nop-config 拒绝面。
/// - INV-A9：插件边界 fail-closed——门控不满足 → LOADED（永不静默 Activated/FAILED）；
///   门控满足 → 六态机全段；非法状态迁移 = 类型化 PluginError 拒绝；聚合非空 →
///   EPluginFailed（已交付 sm/defn ↔ app.PluginActivation 面）。

///|
/// 初始化优先级：POST_PROCESS（CoreConstants：ANALYZE 5000 + 100；app 包未交付此常量，
/// 证据包内局部钉定，零公共 API 变更）。
pub const INITIALIZER_PRIORITY_POST_PROCESS : Int32 = 5100

///|
/// 优先级阶梯投影（INV-A1）：段名 + 优先级，逐值对齐 CoreConstants L198-221。
pub fn priority_ladder() -> Array[(String, Int32)] {
  [
    ("config", 2840),
    ("vfs", 2850),
    ("component", 2900),
    ("ioc", 4900),
    ("post-process", 5100),
  ]
}

///|
/// 核心初始化步（ICoreInitializer 投影：name/order + 宿主 initialize/destroy 闭包注入——
/// ServiceLoader 发现换范式为显式闭包列表）。
#derive(Debug)
pub(all) struct CoreStep {
  name : String
  order : Int32
  initialize : () -> Unit raise @app.BootError
  destroy : () -> Unit raise @app.BootError
}

///|
pub fn CoreStep::new(
  name~ : String,
  order~ : Int32,
  initialize~ : () -> Unit raise @app.BootError,
  destroy~ : () -> Unit raise @app.BootError,
) -> CoreStep {
  { name, order, initialize, destroy, }
}

///|
/// 初始化推进记录（INV-A2 观察面）。
pub struct InitRun {
  ran : Array[String]
  skipped_below : Array[String]
  skipped_high_level : Array[String]
  rollback : Array[String]
  log : Array[String]
}

///|
pub fn InitRun::new() -> InitRun {
  { ran: [], skipped_below: [], skipped_high_level: [], rollback: [], log: [], }
}

///|
/// 带外部日志 sink 的构造（失败路径重抛后仍可观察投影日志——上游 LOG.error 面）。
pub fn InitRun::with_log(log : Array[String]) -> InitRun {
  { ran: [], skipped_below: [], skipped_high_level: [], rollback: [], log, }
}

///|
pub fn InitRun::ran(self : InitRun) -> Array[String] {
  self.ran
}

///|
pub fn InitRun::skipped_below(self : InitRun) -> Array[String] {
  self.skipped_below
}

///|
pub fn InitRun::skipped_high_level(self : InitRun) -> Array[String] {
  self.skipped_high_level
}

///|
pub fn InitRun::rollback(self : InitRun) -> Array[String] {
  self.rollback
}

///|
pub fn InitRun::log(self : InitRun) -> Array[String] {
  self.log
}

///|
/// order 升序稳定排序（SafeOrderedComparator.DEFAULT 投影；平序保插入序——lesson-14
/// 合同面禁用平台裸 sort）。
fn sort_steps(steps : Array[CoreStep]) -> Array[CoreStep] {
  let tagged : Array[(Int32, Int32, CoreStep)] = []
  for i, it in steps {
    tagged.push((it.order, i, it))
  }
  // 内建 sort_by 在本工具链有 mis-sort 复现（nop-stream sortutil 先例；本包 5 元
  // 输入实测错序）——合同面插入排序，lesson-14。
  insertion_sort_by_tagged(tagged)
  let out : Array[CoreStep] = []
  for t in tagged {
    out.push(t.2)
  }
  out
}

///|
/// 已运行前缀（按计数）真逆序 destroy；per-destroy-fail 记 log 不中断（INV-A3）。
fn destroy_prefix(
  steps : Array[CoreStep],
  count : Int32,
  log : Array[String],
) -> Unit {
  let mut i = count - 1
  while i >= 0 {
    let it = steps[i]
    log.push("nop.core.destroy-initializer:class=" + it.name)
    (it.destroy)() catch {
      _ => log.push("nop.core.destroy-initializer-fail:class=" + it.name)
    }
    i -= 1
  }
}

///|
/// 包内插入排序（(order, index) 复合键稳定序；内建 sort_by mis-sort 规避）。
fn insertion_sort_by_tagged(arr : Array[(Int32, Int32, CoreStep)]) -> Unit {
  let n = arr.length()
  let mut i = 1
  while i < n {
    let key = arr[i]
    let mut j = i - 1
    let mut go = true
    while j >= 0 && go {
      let a = arr[j]
      let c = if a.0 != key.0 { a.0 - key.0 } else { a.1 - key.1 }
      if c > 0 {
        arr[j + 1] = arr[j]
        j = j - 1
      } else {
        go = false
      }
    }
    arr[j + 1] = key
    i += 1
  }
}

///|
/// CoreInitialization.initializeTo 投影（INV-A2/A3）：steps 按 order 升序稳定排序；
/// order ≤ from_level 跳过（已初始化层）；order > max_level 显式 skip 记 log
/// （CFG_CORE_MAX_INITIALIZE_LEVEL 截断）；逐 initializer 推进层级并记
/// `nop.core.run-initializer` / `nop.core.end-initialize`。中途失败 →
/// `nop.core.initialize-fail` 记录 + 已运行前缀逆序 destroy（cleanups 逐个守护）+
/// 原错误重抛（:125-128；主任务不启动 = 重抛即返回，由调用方承载）。
pub fn initialize_sequence(
  steps : Array[CoreStep],
  from_level~ : Int32 = 0,
  max_level~ : Int32 = INITIALIZER_PRIORITY_POST_PROCESS,
  cleanups~ : Array[() -> Unit raise @app.BootError] = [],
  log_sink~ : Array[String]? = None,
) -> InitRun raise @app.BootError {
  let sorted = sort_steps(steps)
  let run : InitRun = match log_sink {
    Some(l) => InitRun::with_log(l)
    None => InitRun::new()
  }
  errdefer {
    run.log.push("nop.core.initialize-fail")
    destroy_prefix(sorted, run.ran.length(), run.log)
    for task in cleanups {
      task() catch {
        _ => run.log.push("nop.core.run-cleanup-fail")
      }
    }
    for i, _name in run.ran {
      run.rollback.push(sorted[run.ran.length() - 1 - i].name)
    }
  }
  initialize_loop(sorted, from_level, max_level, run)
  run
}

///|
/// initializeTo 主循环（from_level 固定捕获：上游 :100 `int fromLevel = initializationLevel`
/// 循环前一次性取值，比较恒用固定初值——同 order 的多条 initializer 全部运行，
/// initializationLevel 仅作最终推进；函数拆分仅为 raise 边界清晰）。
fn initialize_loop(
  sorted : Array[CoreStep],
  from_level : Int32,
  max_level : Int32,
  run : InitRun,
) -> Unit raise @app.BootError {
  for it in sorted {
    if it.order <= from_level {
      run.skipped_below.push(it.name)
      continue
    }
    if it.order <= max_level {
      run.log.push("nop.core.run-initializer:class=" + it.name)
      (it.initialize)()
      run.ran.push(it.name)
    } else {
      run.log.push("nop.core.skip-initializer-for-high-level:class=" + it.name)
      run.skipped_high_level.push(it.name)
    }
  }
  run.log.push("nop.core.end-initialize")
}

///|
/// CoreInitialization.destroy 投影（INV-A6）：initialization_level 以下（含）按真逆序
/// 逐 initializer destroy（order > level 者未初始化、跳过——:163-165 同构）；
/// per-destroy-fail 记 log 不中断；cleanups 逐个守护；`nop.core.destroy` 收尾。
/// 返回投影日志行。
pub fn destroy_sequence(
  steps : Array[CoreStep],
  initialization_level~ : Int32,
  cleanups~ : Array[() -> Unit raise @app.BootError] = [],
) -> Array[String] {
  let log : Array[String] = []
  let sorted = sort_steps(steps)
  let mut i = sorted.length() - 1
  while i >= 0 {
    let it = sorted[i]
    if initialization_level < it.order {
      i -= 1
      continue
    }
    log.push("nop.core.destroy-initializer:class=" + it.name)
    (it.destroy)() catch {
      _ => log.push("nop.core.destroy-initializer-fail:class=" + it.name)
    }
    i -= 1
  }
  for task in cleanups {
    task() catch {
      _ => log.push("nop.core.run-cleanup-fail")
    }
  }
  log.push("nop.core.destroy")
  log
}

///|
/// IocCoreInitializer 初始化段投影（INV-A3，:44-77）：IoC start 失败 →
/// parent-container 恢复（BeanContainer.registerInstance(parentContainer)）→ 原错误重抛。
pub fn run_ioc_step(
  start : () -> Unit raise @app.BootError,
  restore_parent : () -> Unit,
) -> Unit raise @app.BootError {
  errdefer restore_parent()
  start()
}

///|
/// IocCoreInitializer.destroy 投影（INV-A3，:70-77）：先 stop 后切 parent 指针
/// （C6-008 顺序——销毁期内解析不落 parent 孤儿）。返回顺序记录。
pub fn destroy_ioc_step(
  stop : () -> Unit,
  switch_parent : () -> Unit,
) -> Array[String] {
  let order : Array[String] = []
  order.push("stop")
  stop()
  order.push("switch-parent")
  switch_parent()
  order
}

///|
/// bean 装配开关面（AppBeanContainerLoader CFG 投影）。
#derive(Eq, Debug)
pub(all) struct BeanLoadConfig {
  merged_enabled : Bool
  merged_exists : Bool
  auto_config_enabled : Bool
  app_beans_file_enabled : Bool
  /// nop.ioc.app-beans-files csv（None = 未配置）
  app_beans_files_csv : String?
}

///|
pub fn BeanLoadConfig::new(
  merged_enabled~ : Bool = false,
  merged_exists~ : Bool = false,
  auto_config_enabled~ : Bool = true,
  app_beans_file_enabled~ : Bool = true,
  app_beans_files_csv~ : String? = None,
) -> BeanLoadConfig {
  {
    merged_enabled,
    merged_exists,
    auto_config_enabled,
    app_beans_file_enabled,
    app_beans_files_csv,
  }
}

///|
/// bean 装配序投影（INV-A4，AppBeanContainerLoader :76-95/113-176 逐序）：
/// merged-beans 命中即单源返回；否则 auto-config 资源 → 各 enabled module
/// `_app.beans` → `main` → `nop.ioc.app-beans-files` csv 逐文件（stripedSplit 最小
/// 投影：逗号切分 + 空段丢弃，逐字 trim = 宿主面）。
pub fn bean_load_sequence(
  cfg : BeanLoadConfig,
  auto_config_files~ : Array[String] = [],
  enabled_modules~ : Array[String] = [],
  main_files~ : Array[String] = [],
) -> Array[String] {
  let out : Array[String] = []
  if cfg.merged_enabled && cfg.merged_exists {
    out.push("/nop/main/beans/merged-app.beans.xml")
    return out
  }
  if cfg.auto_config_enabled {
    for f in auto_config_files {
      out.push(f)
    }
  }
  if cfg.app_beans_file_enabled {
    for m in enabled_modules {
      out.push(m + "/_app.beans")
    }
    for f in main_files {
      out.push("main/" + f)
    }
  }
  match cfg.app_beans_files_csv {
    Some(csv) =>
      for item in csv.split(",").collect() {
        let text = item.to_owned()
        if text != "" {
          out.push(text)
        }
      }
    None => ()
  }
  out
}

///|
/// `*/*/_module` std path → 模块名（ResourceHelper.getModuleName 投影：
/// `/nop/dao/_module` → `nop.dao`）。
pub fn module_name_from_path(path : String) -> String {
  let segs = path.split("/").collect()
  let kept : Array[String] = []
  for seg in segs {
    let text = seg.to_owned()
    if text != "" && text != "_module" {
      kept.push(text)
    }
  }
  join_dots(kept)
}

///|
/// 模块名 → moduleId（ResourceHelper.getModuleIdFromModuleName 投影：
/// `nop.dao` → `nop/dao`）。
pub fn module_id_from_name(name : String) -> String {
  name.replace(old=".", new="/")
}

///|
fn join_dots(items : Array[String]) -> String {
  let mut out = ""
  for i, item in items {
    if i > 0 {
      out = out + "."
    }
    out = out + item
  }
  out
}

///|
/// 模块扫描投影（INV-A5，ModuleManager :80-104）：`*/*/_module` 发现 → disabled 集
/// 命中跳过 → enabled allow-list 非空时白名单外跳过 → TreeMap 字典序落定。
/// enabled_names = None 表示未配置（CFG_MODULE_ENABLED_MODULE_NAMES null 分支）。
pub fn module_scan(
  module_files~ : Array[String],
  enabled_names~ : Array[String]? = None,
  disabled_names~ : Array[String]? = None,
) -> Array[String] {
  let found : Array[String] = []
  for path in module_files {
    let name = module_name_from_path(path)
    match disabled_names {
      Some(disabled) => if disabled.contains(name) { continue }
      None => ()
    }
    match enabled_names {
      Some(enabled) =>
        if !enabled.is_empty() && !enabled.contains(name) {
          continue
        }
      None => ()
    }
    found.push(name)
  }
  let sorted = found.copy()
  // TreeMap 字典序 = Java String.compareTo 逐码点序（内建 String 序为长度优先——
  // nop-vfs lex_cmp 先例；内建 sort_by 在本工具链 blackbox-test 语境有 mis-sort 复现
  // ——nop-stream sortutil 先例，包内插入排序，lesson-14 合同面禁用平台裸 sort）。
  insertion_sort_by(sorted, lex_cmp)
  sorted
}

///|
/// 码点字典序比较（Java String.compareTo 投影；nop-vfs store.lex_cmp 同形先例）。
fn lex_cmp(a : String, b : String) -> Int32 {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  for i in 0..<n {
    let ca = a[i]
    let cb = b[i]
    if ca != cb {
      return if ca < cb { -1 } else { 1 }
    }
  }
  if a.length() < b.length() {
    -1
  } else if a.length() > b.length() {
    1
  } else {
    0
  }
}

///|
/// 包内插入排序（稳定；nop-stream sortutil 同形先例——内建 sort_by mis-sort 规避）。
fn insertion_sort_by(
  arr : Array[String],
  cmp : (String, String) -> Int32,
) -> Unit {
  let n = arr.length()
  let mut i = 1
  while i < n {
    let key = arr[i]
    let mut j = i - 1
    let mut go = true
    while j >= 0 && go {
      if cmp(arr[j], key) > 0 {
        arr[j + 1] = arr[j]
        j = j - 1
      } else {
        go = false
      }
    }
    arr[j + 1] = key
    i += 1
  }
}

///|
/// ModuleModel 投影（ModuleManager loadModuleById :105-127）：`app.module.yaml` 存在
/// 则承载其 version，否则缺省 "1.0"；moduleId 由名派生。
#derive(Eq, Debug)
pub(all) struct ModuleModel {
  module_id : String
  version : String
}

///|
pub fn load_module_model(
  module_name : String,
  config_version~ : String? = None,
) -> ModuleModel {
  {
    module_id: module_id_from_name(module_name),
    version: match config_version {
      Some(v) => v
      None => "1.0"
    },
  }
}

///|
/// ContextProvider 注册错误面（ApiErrors ERR_CONTEXT_PROVIDER_* 投影）。
#derive(Eq, Debug)
pub suberror ContextProviderError {
  /// 重复注册非 null provider（ERR_CONTEXT_PROVIDER_ALREADY_INITIALIZED）
  EAlreadyInitialized
  /// 注销后取用（ERR_CONTEXT_PROVIDER_NOT_INITIALIZED）
  ENotInitialized
}

///|
/// ContextProvider 单线程 holder 投影（INV-A7，:28-66）：volatile provider 两段式注册
/// → 显式 registered 标志 + 当前 context cell；线程局部存储 = 单线程投影（README 降级）。
/// 默认 provider 已初始化（BaseContextProvider 同构：new 即已注册，context 为空默认面）。
pub struct CtxProvider {
  registered : Array[Bool]
  ctx_cell : Array[@biz.ServiceContext?]
}

///|
pub fn CtxProvider::new() -> CtxProvider {
  { registered: [true], ctx_cell: [Some(@biz.ServiceContext::new())], }
}

///|
/// 两段式注册（INV-A7 fail-closed）：已注册且非 null → EAlreadyInitialized；
/// null（None）= 注销（此后 instance() → ENotInitialized）；先注销再注册为合法替换序。
pub fn CtxProvider::register(
  self : CtxProvider,
  ctx : @biz.ServiceContext?,
) -> Unit raise ContextProviderError {
  if self.registered[0] && ctx is Some(_) {
    raise EAlreadyInitialized
  }
  self.registered[0] = ctx is Some(_)
  self.ctx_cell[0] = ctx
}

///|
/// 当前 provider 强制取用（instance() 投影；未注册 → ENotInitialized）。
pub fn CtxProvider::instance(
  self : CtxProvider,
) -> @biz.ServiceContext raise ContextProviderError {
  if !self.registered[0] {
    raise ENotInitialized
  }
  match self.ctx_cell[0] {
    Some(ctx) => ctx
    None => @biz.ServiceContext::new()
  }
}

///|
/// currentContext() 投影：无 context 返回 None（不抛）。
pub fn CtxProvider::current(self : CtxProvider) -> @biz.ServiceContext? {
  if !self.registered[0] {
    return None
  }
  self.ctx_cell[0]
}

///|
/// getContextAttr 投影：无 context 或无属性 → None。
pub fn CtxProvider::get_context_attr(
  self : CtxProvider,
  name : String,
) -> @value.Value? {
  match self.current() {
    Some(ctx) => ctx.attrs.get(name)
    None => None
  }
}

///|
/// setContextAttr 投影（getOrCreateContext 同构）：无 context 先建空 context。
pub fn CtxProvider::set_context_attr(
  self : CtxProvider,
  name : String,
  value : @value.Value,
) -> Unit raise ContextProviderError {
  let ctx = match self.current() {
    Some(existing) => existing
    None => {
      let created = @biz.ServiceContext::new()
      self.register(Some(created))
      created
    }
  }
  ctx.attrs.set(name, value)
}

///|
/// 当前 tenant（currentTenantId 投影；无 context → ""）。
fn current_tenant(self : CtxProvider) -> String {
  match self.current() {
    Some(ctx) => ctx.tenant
    None => ""
  }
}

///|
fn set_tenant(self : CtxProvider, tenant : String) -> Unit {
  match self.current() {
    Some(ctx) => {
      let derived = { ..ctx, tenant, }
      self.ctx_cell[0] = Some(derived)
    }
    None => ()
  }
}

///|
/// runWithTenantId 投影（INV-A7）：作用域内 tenant 生效，返回后恢复原值。
pub fn CtxProvider::run_with_tenant_id(
  self : CtxProvider,
  tenant : String,
  action : () -> Unit,
) -> Unit {
  let prev = current_tenant(self)
  set_tenant(self, tenant)
  action()
  set_tenant(self, prev)
}

///|
/// runWithoutTenantId 投影：作用域内 tenant 置空，返回后恢复原值。
pub fn CtxProvider::run_without_tenant_id(
  self : CtxProvider,
  action : () -> Unit,
) -> Unit {
  let prev = current_tenant(self)
  set_tenant(self, "")
  action()
  set_tenant(self, prev)
}

///|
/// TransactionActionDecorator 投影（INV-A7，:41-45）：order 最小 = 最外层装饰器；
/// 进入内层前派生 txn_depth+1 的 context 下传（ITransactionTemplate propagation）；
/// 外层原 context 不变（上游 decorator 不改调用方 context 同构）。
pub fn txn_decorator(order : Int32) -> @biz.BizDecorator {
  {
    order,
    wrap: fn(inner) {
      fn(data, ctx) raise @biz.BizError {
        let inner_ctx = { ..ctx, txn_depth: ctx.txn_depth + 1, }
        inner(data, inner_ctx)
      }
    },
  }
}

///|
/// §4.4 第 2 层服务面键集（平台公开配置变量——增量仅此键集，拒绝/映射/profile 机制
/// 复用已交付 nop-config/source 面零重做）。Boolean 键 BootEager（boot 装配期检查），
/// 其余 String 键 RuntimeLazy（惰性读取契约，boot 期不读不拒）。
pub fn service_plane_config_vars() -> Array[@source.TypedConfigVar] {
  [
    @source.TypedConfigVar::new(
      "nop.orm.init-database-schema",
      "Boolean",
      @source.BootEager,
    ),
    @source.TypedConfigVar::new("nop.profile", "String", @source.RuntimeLazy),
    @source.TypedConfigVar::new(
      "nop.web.render-mode",
      "String",
      @source.RuntimeLazy,
    ),
    @source.TypedConfigVar::new(
      "nop.datasource.jdbc-url",
      "String",
      @source.RuntimeLazy,
    ),
  ]
}

///|
/// ShutdownHook 投影（INV-A6，:33-60）：单例 hook + SafeOrderedComparator 有序
/// disposables（priority 升序先运行）+ AtomicBoolean destroyed-once（run 后再 run
/// 零效果）。返回每次 run 运行的 disposable 数。
pub struct ShutdownRunner {
  destroyed : Array[Bool]
  disposables : Array[(Int32, Int32, () -> Unit raise @app.BootError)]
  mut seq : Int32
}

///|
pub fn ShutdownRunner::new() -> ShutdownRunner {
  { destroyed: [false], disposables: [], seq: 0, }
}

///|
/// addDisposable 投影：SafeOrderedComparator 按优先级升序（delay 越小越先）。
pub fn ShutdownRunner::add_disposable(
  self : ShutdownRunner,
  priority : Int32,
  task : () -> Unit raise @app.BootError,
) -> Unit {
  let entry = (priority, self.seq, task)
  self.seq = self.seq + 1
  self.disposables.push(entry)
}

///|
/// run 投影：destroyed-once 守卫后按 (priority, 登记序) 升序逐 disposable 运行。
pub fn ShutdownRunner::run(self : ShutdownRunner) -> Int32 {
  if self.destroyed[0] {
    return 0
  }
  self.destroyed[0] = true
  // SafeOrderedComparator 有序 = (priority, 登记序) 复合键稳定序——包内插入排序
  // （内建 sort_by mis-sort 规避，同 sort_steps）。
  let tagged : Array[(Int32, Int32, () -> Unit raise @app.BootError)] = []
  for i, e in self.disposables {
    tagged.push((e.0, i, e.2))
  }
  let n = tagged.length()
  let mut i = 1
  while i < n {
    let key = tagged[i]
    let mut j = i - 1
    let mut go = true
    while j >= 0 && go {
      let a = tagged[j]
      let c = if a.0 != key.0 { a.0 - key.0 } else { a.1 - key.1 }
      if c > 0 {
        tagged[j + 1] = tagged[j]
        j = j - 1
      } else {
        go = false
      }
    }
    tagged[j + 1] = key
    i += 1
  }
  let mut count = 0
  for entry in tagged {
    (entry.2)() catch {
      _ => ()
    }
    count = count + 1
  }
  count
}

///|
/// 服务面键 boot 装配期拒绝检查（复用已交付 boot_rejections；resolve = 注入的生效值
/// 解析闭包——env > sysprops > bootstrap.yaml 优先级由调用方装配）。
pub fn service_plane_boot_rejections(
  resolve : (String) -> String?,
) -> Array[@source.ConfigRejection] {
  @source.boot_rejections(service_plane_config_vars(), resolve)
}
