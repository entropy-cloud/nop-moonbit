/// dyn 包：DynamicConfigSource + 变更订阅/应用面移植（上游探针锚：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
/// /nop-core-framework/nop-config/src/main/java/io/nop/config/ 下
/// source/DynamicConfigSource.java、impl/{ConfigChangeApplier,ChangeSubscriptions,
/// ChangeSubscription,DefaultConfigProvider}.java 逐文件核实，ISS-0045）。
///
/// 变更语义钉定（Draft Review 约束③）：
/// 1. dirty-flag 合并——ConfigChangeApplier：requestUpdate CAS 置位（shouldUpdate
///    false→true）→ executor 执行 applyChange；applyChange 先清位再跑 handler
///    （清位后新到 requestUpdate 可再排程——合并窗口语义）。
/// 2. 变更集 = 新旧快照 diff 的 Map<name, oldValue>——DefaultConfigProvider.applyChange
///    实态：新增/更新键放旧值（新键旧值 = null）、删除键放旧值（removed included）。
/// 3. pattern 匹配 ChangeSubscription——ChangeSubscriptions：无 '*' = simple 精确名
///    订阅（按变更键直查），含 '*' = pattern 订阅（变更键集任一命中即触发）。
/// 单线程语义：并发原语（AtomicBoolean/CAS/CopyOnWriteArrayList/volatile）=
/// 宿主并发面降级，以布尔 cell + 顺序回调承载。

///|
/// DynamicConfigSource 移植（上游 source/DynamicConfigSource.java）：
/// set_config_vars 整体替换快照 → trigger_on_change 顺序触发订阅者
/// （上游 CopyOnWriteArrayList 顺序 run 的单线程投影）。
pub struct DynamicConfigSource {
  source_name : String
  values_cell : Array[Map[String, @source.ConfigValue]]
  listeners : Array[() -> Unit]
  on_close_cell : Array[(() -> Unit)?]
}

///|
pub fn DynamicConfigSource::new(source_name : String) -> DynamicConfigSource {
  let empty : Map[String, @source.ConfigValue] = Map([])
  { source_name, values_cell: [empty], listeners: [], on_close_cell: [None], }
}

///|
pub fn DynamicConfigSource::get_name(self : DynamicConfigSource) -> String {
  self.source_name
}

///|
pub fn DynamicConfigSource::set_config_vars(
  self : DynamicConfigSource,
  values : Map[String, @source.ConfigValue],
) -> Unit {
  self.values_cell[0] = values
  self.trigger_on_change()
}

///|
pub fn DynamicConfigSource::trigger_on_change(
  self : DynamicConfigSource,
) -> Unit {
  for cb in self.listeners {
    cb()
  }
}

///|
pub fn DynamicConfigSource::set_on_close(
  self : DynamicConfigSource,
  on_close : () -> Unit,
) -> Unit {
  self.on_close_cell[0] = Some(on_close)
}

///|
/// 显式 close 契约（上游 IConfigSource extends AutoCloseable）。
pub fn DynamicConfigSource::close(self : DynamicConfigSource) -> Unit {
  match self.on_close_cell.get(0) {
    Some(Some(cb)) => cb()
    Some(None) => ()
    None => ()
  }
}

///|
pub impl @source.ConfigSource for DynamicConfigSource with fn get_config_values(
  self : DynamicConfigSource,
) -> Map[String, @source.ConfigValue] {
  self.values_cell[0]
}

///|
pub impl @source.ConfigSource for DynamicConfigSource with fn add_on_change(
  self : DynamicConfigSource,
  callback : () -> Unit,
) -> Unit {
  self.listeners.push(callback)
}

///|
/// 变更集（约束③②）：name → oldValue（旧值域、含 removed 键；
/// 新增键旧值 = VNull 承载上游 Java null）。
pub fn diff_config_values(
  old_values : Map[String, @source.ConfigValue],
  new_values : Map[String, @source.ConfigValue],
) -> Map[String, @value.Value] {
  let changed : Map[String, @value.Value] = Map([])
  for name, nv in new_values {
    let old_value = match old_values.get(name) {
      Some(ov) => ov.value
      None => @value.VNull
    }
    if @value.value_eq(nv.value, old_value) {
      continue
    }
    changed[name] = old_value
  }
  for name, ov in old_values {
    if new_values.contains(name) {
      continue
    }
    changed[name] = ov.value
  }
  changed
}

///|
/// matchSimplePattern 语义投影（上游 StringHelper.matchSimplePattern）：
/// pattern 按 '*' 分段——首段锚定开头、末段锚定结尾、中段按序出现。
fn match_simple_pattern(name : String, pattern : String) -> Bool {
  let parts = split_by_star(pattern)
  if parts.length() == 1 {
    return name == parts[0]
  }
  let n = name.length()
  let mut pos = 0
  let first = parts[0]
  if first.length() > 0 {
    if !prefix_at(name, 0, first) {
      return false
    }
    pos = first.length()
  }
  let last = parts[parts.length() - 1]
  let mut end = n
  if last.length() > 0 {
    if n - last.length() < pos {
      return false
    }
    if !prefix_at(name, n - last.length(), last) {
      return false
    }
    end = n - last.length()
  }
  let mut i = 1
  while i < parts.length() - 1 {
    let part = parts[i]
    if part.length() > 0 {
      match find_in_range(name, part, pos, end) {
        Some(p) => pos = p + part.length()
        None => return false
      }
    }
    i += 1
  }
  true
}

///|
pub fn pattern_matches(name : String, pattern : String) -> Bool {
  match_simple_pattern(name, pattern)
}

///|
fn split_by_star(pattern : String) -> Array[String] {
  let parts : Array[String] = []
  let mut cur = ""
  for ch in pattern {
    if ch == '*' {
      parts.push(cur)
      cur = ""
    } else {
      cur = cur + ch.to_string()
    }
  }
  parts.push(cur)
  parts
}

///|
fn prefix_at(name : String, start : Int32, part : String) -> Bool {
  if name.length() - start < part.length() {
    return false
  }
  let mut i = 0
  for ch in name {
    if i >= start {
      if i - start >= part.length() {
        break
      }
      let pc = char_at(part, i - start)
      if ch != pc {
        return false
      }
    }
    i += 1
  }
  true
}

///|
fn char_at(s : String, idx : Int32) -> Char {
  let mut i = 0
  for ch in s {
    if i == idx {
      return ch
    }
    i += 1
  }
  '\u{0000}'
}

///|
fn find_in_range(
  name : String,
  part : String,
  from : Int32,
  until : Int32,
) -> Int32? {
  let n = name.length()
  let m = part.length()
  let mut i = from
  while i + m <= n && i <= until - m {
    if prefix_at(name, i, part) {
      return Some(i)
    }
    i += 1
  }
  None
}

///|
/// ChangeSubscription 移植（上游 impl/ChangeSubscription.java）：pattern + 监听器表。
/// 上游 synchronized 监听器表 → 顺序 Array（单线程面）。
pub(all) struct ChangeSubscription {
  pattern : String
  is_simple : Bool
  listeners : Array[(Map[String, @value.Value]) -> Unit]
}

///|
/// ChangeSubscriptions 移植（上游 impl/ChangeSubscriptions.java）：
/// subscribe 时按 pattern 含 '*' 分流 simple/pattern 两族（同 pattern 共享
/// 同一 subscription——computeIfAbsent 实态）；trigger 按变更集键名触发：
/// simple 按 name 直查、pattern 对变更键集模糊匹配任一命中即触发。
/// 触发顺序 = 订阅登记序（上游 LinkedHashSet 注册序契约 pin3 投影）。
/// 降级声明：反订阅移除「该订阅最近登记的一个监听器」（MoonBit 函数值
/// 无身份比较，上游 removeListener(listener) 精确移除 = 单线程近似）；
/// 跨订阅同监听器去重（上游 LinkedHashSet）同为函数身份面降级。
pub struct ChangeSubscriptions {
  subs : Array[ChangeSubscription]
}

///|
pub fn ChangeSubscriptions::new() -> ChangeSubscriptions {
  { subs: [], }
}

///|
fn is_simple_pattern(pattern : String) -> Bool {
  find_star(pattern) < 0
}

///|
fn find_star(s : String) -> Int32 {
  let mut idx = -1
  let mut i = 0
  for ch in s {
    if ch == '*' {
      idx = i
      break
    }
    i += 1
  }
  idx
}

///|
/// 登记订阅，返回反订阅闭包（上游 subscribe 返回 Runnable 移除句柄同形）。
pub fn ChangeSubscriptions::subscribe(
  self : ChangeSubscriptions,
  pattern : String,
  listener : (Map[String, @value.Value]) -> Unit,
) -> () -> Unit {
  let simple = is_simple_pattern(pattern)
  let mut target : ChangeSubscription? = None
  for sub in self.subs {
    if sub.pattern == pattern {
      target = Some(sub)
      break
    }
  }
  let sub = match target {
    Some(s) => s
    None => {
      let s = { pattern, is_simple: simple, listeners: [], }
      self.subs.push(s)
      s
    }
  }
  sub.listeners.push(listener)
  let subs = self.subs
  let pattern_copy = pattern
  fn() { unsubscribe_last(subs, pattern_copy) }
}

///|
fn unsubscribe_last(subs : Array[ChangeSubscription], pattern : String) -> Unit {
  for sub in subs {
    if sub.pattern == pattern && sub.listeners.length() > 0 {
      let _ = sub.listeners.pop()
      break
    }
  }
}

///|
/// trigger 移植（上游 ChangeSubscriptions.trigger）：命中订阅的监听器按订阅
/// 登记序顺序调用；单监听器异常面 = 回调不 raise，上游 try/catch +
/// 慢监听器计时观测 = 宿主日志面降级。
pub fn ChangeSubscriptions::trigger(
  self : ChangeSubscriptions,
  changed : Map[String, @value.Value],
) -> Unit {
  for sub in self.subs {
    let mut hit = false
    for name, _ in changed {
      if sub.is_simple {
        if name == sub.pattern {
          hit = true
          break
        }
      } else if match_simple_pattern(name, sub.pattern) {
        hit = true
        break
      }
    }
    if !hit {
      continue
    }
    for listener in sub.listeners {
      listener(changed)
    }
  }
}

///|
/// 变更执行器契约（上游 IConfigExecutor 投影）：dirty-flag 排程的执行面注入。
pub(open) trait ChangeExecutor {
  fn execute(Self, () -> Unit) -> Unit
}

///|
/// 内联立即执行器（单线程缺省；上游线程池 executor = 宿主面降级）。
pub struct InlineExecutor {}

///|
pub fn InlineExecutor::new() -> InlineExecutor {
  InlineExecutor::{ }
}

///|
pub impl ChangeExecutor for InlineExecutor with fn execute(
  _self : InlineExecutor,
  run : () -> Unit,
) -> Unit {
  run()
}

///|
/// ConfigChangeApplier 移植（上游 impl/ConfigChangeApplier.java，约束③①）：
/// should_update/active 两布尔 cell 承载 AtomicBoolean 面（并发 CAS =
/// 单线程顺序投影）。
/// request_update：active 且置位成功（false→true）→ executor 排程 apply_change；
/// apply_change：先清位（此后新 request_update 可再排程——合并窗口），
/// active 时跑 handler。activate = 置 active 并立即 request_update
/// （上游 activate() 实态：active CAS true 后 requestUpdate）。
pub struct ConfigChangeApplier {
  executor : &ChangeExecutor
  handler : () -> Unit
  should_update_cell : Array[Bool]
  active_cell : Array[Bool]
}

///|
pub fn ConfigChangeApplier::new(
  executor : &ChangeExecutor,
  handler : () -> Unit,
) -> ConfigChangeApplier {
  { executor, handler, should_update_cell: [false], active_cell: [false], }
}

///|
pub fn ConfigChangeApplier::activate(self : ConfigChangeApplier) -> Unit {
  if !self.active_cell[0] {
    self.active_cell[0] = true
    self.request_update()
  }
}

///|
pub fn ConfigChangeApplier::deactivate(self : ConfigChangeApplier) -> Unit {
  self.active_cell[0] = false
}

///|
pub fn ConfigChangeApplier::request_update(self : ConfigChangeApplier) -> Unit {
  if self.active_cell[0] && !self.should_update_cell[0] {
    self.should_update_cell[0] = true
    ChangeExecutor::execute(self.executor, fn() { self.apply_change() })
  }
}

///|
pub fn ConfigChangeApplier::apply_change(self : ConfigChangeApplier) -> Unit {
  self.should_update_cell[0] = false
  if self.active_cell[0] {
    (self.handler)()
  }
}

///|
/// ConfigProvider 移植（上游 impl/DefaultConfigProvider 变更面投影）：
/// 持有 ConfigSource 快照 + ChangeSubscriptions；apply_change = 新旧快照 diff
/// （Map<name, oldValue>、removed included）→ 快照整体替换 → 订阅触发。
/// 上游值转换/refs 重建/enhance 编排 = enhance 包面（本包只承载变更应用语义）。
pub struct ConfigProvider {
  source : &@source.ConfigSource
  snapshot_cell : Array[Map[String, @source.ConfigValue]]
  subscriptions : ChangeSubscriptions
}

///|
pub fn ConfigProvider::new(source : &@source.ConfigSource) -> ConfigProvider {
  let initial = @source.ConfigSource::get_config_values(source)
  {
    source,
    snapshot_cell: [initial],
    subscriptions: ChangeSubscriptions::new(),
  }
}

///|
pub fn ConfigProvider::subscribe(
  self : ConfigProvider,
  pattern : String,
  listener : (Map[String, @value.Value]) -> Unit,
) -> () -> Unit {
  self.subscriptions.subscribe(pattern, listener)
}

///|
/// applyChange 移植（上游 DefaultConfigProvider.applyChange 实态）：
/// diff → 快照整体替换 → subscriptions.trigger(changed)。
pub fn ConfigProvider::apply_change(self : ConfigProvider) -> Unit {
  let last_values = self.snapshot_cell[0]
  let values = @source.ConfigSource::get_config_values(self.source)
  let changed = diff_config_values(last_values, values)
  self.snapshot_cell[0] = values
  self.subscriptions.trigger(changed)
}

///|
/// wire 变更应用器：provider.apply_change 为 handler、内联 executor 缺省。
/// 全链路：源变化（reload/set_config_vars 驱动）→ applier.request_update
/// （dirty-flag 排程）→ executor 执行 apply_change（清位重跑 handler）→
/// provider.apply_change（diff + 订阅触发）。
pub fn wire_change_applier(provider : ConfigProvider) -> ConfigChangeApplier {
  let provider_cell : Array[ConfigProvider] = [provider]
  let inline : &ChangeExecutor = InlineExecutor::new()
  ConfigChangeApplier::new(inline, fn() {
    ConfigProvider::apply_change(provider_cell[0])
  })
}
