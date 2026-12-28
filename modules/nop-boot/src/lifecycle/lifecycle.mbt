/// nop-boot/lifecycle — 启动/停机阶段化编排 + 启动信息面文本投影
/// （对齐上游 StartupInfoLogger 职责：Starting/Started 文本 + elapsed）。
///
/// 上游探针（path@commit，ISS-0045 全形钉定）：
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
/// - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/StartupInfoLogger.java`
///   （getStartingMessage="Starting <name>" / getStartedMessage="Started <name> in
///   <(end-begin)/1000.0> seconds"——文本投影逐字前缀）
/// - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopApplication.java`
///   （序列①-⑧：logStarting → command-args → shutdown-hook → initialize → banner →
///   logStarted → command branch → destroy）
/// - `nop-kernel/nop-core/src/main/java/io/nop/core/initialize/CoreInitialization.java`
///   （destroy = reverseList 逐 initializer.destroy；destroy 失败仅记日志继续；
///   initialize 失败 → destroy() → rethrow = 启动中途失败部分回退同构）
///
/// 投影声明：时钟（CoreMetrics.currentTimeMillis）不可移植——begin/end 以 Int 毫秒
/// 注入；JVM runtime/pid/uptime/classpath 信息面 = 宿主环境（降级，README 表）。
///
/// 不变量（INV）：
/// - INV-L1：startup 阶段严格顺序执行（run 成功才入 disposer 栈并推进阶段轨迹）。
/// - INV-L2：shutdown = 真逆序 LIFO（destroy = reverseList 逐 destroy 投影）。
/// - INV-L3：启动中途失败 → 已成功阶段部分回退（partial teardown）+ 投影
///   nop.core.initialize-fail + 原错误 rethrow（上游同构）。
/// - INV-L4：disposer 抛错不阻断后续回退（上游 destroy-initializer-fail 仅记日志继续）。
/// - INV-L5：启动信息面 = starting/started 文本投影 + elapsed 毫秒/秒记录；
///   停机投影 nop.core.destroy 逐字（上游 destroy 日志行）。

///|
/// 生命周期阶段（MoonBit 换范式序列投影——上游阶段为 CoreInitialization order() 分级，
/// 插件激活经 IoC bean 驱动不占独立阶段；此处为 boot 编排轨迹面）。
#derive(Eq, Debug)
pub(all) enum Phase {
  PConfig
  PRegistry
  PPlugins
  PApp
}

///|
/// 阶段动作（run + 对应 disposer；run 成功才入栈——INV-L1）。
#derive(Debug)
pub(all) struct PhaseAction {
  phase : Phase
  run : () -> Unit raise @app.BootError
  dispose : () -> Unit raise @app.BootError
}

///|
/// 启动信息（StartupInfoLogger 投影；时钟以 begin_ms 注入）。
#derive(Eq, Debug)
pub(all) struct StartupInfo {
  app_name : String
  begin_ms : Int32
}

///|
pub fn StartupInfo::make(app_name~ : String, begin_ms~ : Int32) -> Self {
  { app_name, begin_ms, }
}

///|
/// "Starting <name>"（getStartingMessage 投影：appendApplicationName）。
pub fn StartupInfo::starting_message(self : StartupInfo) -> String {
  "Starting " + self.app_name
}

///|
/// "Started <name> in <sec> seconds"
/// （getStartedMessage 投影：(end-begin)/1000.0 秒；elapsed=0 → "0" 秒面）。
pub fn StartupInfo::started_message(
  self : StartupInfo,
  end_ms : Int32,
) -> String {
  "Started " +
  self.app_name +
  " in " +
  ((end_ms - self.begin_ms).to_double() / 1000.0).to_string() +
  " seconds"
}

///|
/// elapsed 毫秒记录（CoreMetrics.currentTimeMillis 差值注入投影）。
pub fn StartupInfo::elapsed_ms(self : StartupInfo, end_ms : Int32) -> Int32 {
  end_ms - self.begin_ms
}

///|
/// 启动记录（阶段轨迹 + disposer 栈 + 投影日志 + elapsed + 失败落点）。
pub struct StartupRecord {
  phases : Array[Phase]
  disposers : Array[(Phase, () -> Unit raise @app.BootError)]
  log : Array[String]
  mut elapsed_ms : Int32?
  mut failed_at : Phase?
}

///|
pub fn StartupRecord::new() -> Self {
  { phases: [], disposers: [], log: [], elapsed_ms: None, failed_at: None, }
}

///|
pub fn StartupRecord::phases(self : StartupRecord) -> Array[Phase] {
  self.phases
}

///|
/// 当前未回退 disposer 深度（栈面）。
pub fn StartupRecord::disposer_depth(self : StartupRecord) -> Int32 {
  self.disposers.length()
}

///|
pub fn StartupRecord::log(self : StartupRecord) -> Array[String] {
  self.log
}

///|
pub fn StartupRecord::elapsed(self : StartupRecord) -> Int32? {
  self.elapsed_ms
}

///|
pub fn StartupRecord::failed_at(self : StartupRecord) -> Phase? {
  self.failed_at
}

///|
/// 真逆序 LIFO 回退（INV-L2/L4：失败不阻断后续；返回回退段数）。
fn teardown_reverse(rec : StartupRecord) -> Int32 {
  let mut count = 0
  let mut i = rec.disposers.length() - 1
  while i >= 0 {
    let (_, d) = rec.disposers[i]
    d() catch {
      _ => ()
    }
    count += 1
    i -= 1
  }
  rec.disposers.clear()
  count
}

///|
/// 启动编排（NopApplication.run ①-⑤ 投影：starting 投影 → 逐阶段 run → started 投影
/// + elapsed 记录）。中途失败：部分回退（INV-L3）+ initialize-fail 投影 + rethrow。
pub fn startup(
  info : StartupInfo,
  actions : Array[PhaseAction],
  end_ms : Int32,
) -> StartupRecord raise @app.BootError {
  let rec_ = StartupRecord::new()
  rec_.log.push(info.starting_message())
  for action in actions {
    errdefer {
      rec_.failed_at = Some(action.phase)
      let _ = teardown_reverse(rec_)
      rec_.log.push("nop.core.initialize-fail")
    }
    (action.run)()
    rec_.phases.push(action.phase)
    rec_.disposers.push((action.phase, action.dispose))
  }
  rec_.elapsed_ms = Some(info.elapsed_ms(end_ms))
  rec_.log.push(info.started_message(end_ms))
  rec_
}

///|
/// 停机编排（CoreInitialization.destroy 投影：真逆序 LIFO + nop.core.destroy 投影行；
/// 返回回退段数）。
pub fn shutdown(rec : StartupRecord) -> Int32 {
  let count = teardown_reverse(rec)
  rec.log.push("nop.core.destroy")
  count
}
