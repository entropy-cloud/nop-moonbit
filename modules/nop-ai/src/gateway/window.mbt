/// window.mbt：流式切换窗口（裁决 1 封闭面）。
///
/// 上游锚：nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/ChatServiceFailoverAdapter.java
/// :73-75 —— DEFAULT_BUFFER_SIZE = 10（N 元素）、DEFAULT_BUFFER_TIME_MS = 1000（T 毫秒），
/// 先到者越窗。窗口内（未转发任何数据）失败 → 分类 → 切换候选从头重订阅（FailoverStreamFlow）；
/// 已转发后失败 → 断流报错（不透明）。窗口时钟 = 注入单调时钟（Int 毫秒投影，
/// TestFailoverStreamWindowClock_C7_002 口径）。

///|
/// 默认窗口尺寸 N（元素数）。
pub const DEFAULT_BUFFER_SIZE = 10

///|
/// 默认窗口时长 T（毫秒）。
pub const DEFAULT_BUFFER_TIME_MS = 1000

///|
/// 窗口失败决策（二分支封闭）：
/// - Resubscribe：窗口内失败（未转发任何数据）→ 从头重订阅
/// - BreakStream：已转发后失败 → 断流报错
#derive(Eq, Debug)
pub(all) enum StreamFailDecision {
  Resubscribe
  BreakStream
}

///|
/// 窗口可变快照（cell 单元素承载）。
#derive(Eq, Debug)
pub(all) struct WindowCell {
  /// 当前窗口内已缓冲元素数
  buffered : Int32
  /// 当前窗口起点（毫秒）
  started_ms : Int32
  /// 是否已向下游转发过任何数据（置位后不可逆）
  forwarded_any : Bool
}

///|
/// 流式切换窗口（首段缓冲面）。
pub(all) struct StreamWindow {
  window_size : Int32
  window_time_ms : Int32
  /// 注入单调时钟（毫秒）
  clock : () -> Int32
  /// 单元素 cell
  cell : Array[WindowCell]
}

///|
/// 构造（默认 N=10 / T=1000；参数非法 fail-loud EBadConfig）。
pub fn StreamWindow::new(
  window_size~ : Int32 = DEFAULT_BUFFER_SIZE,
  window_time_ms~ : Int32 = DEFAULT_BUFFER_TIME_MS,
  clock~ : () -> Int32,
) -> StreamWindow raise AiError {
  if window_size <= 0 {
    raise EBadConfig("window_size must be > 0")
  }
  if window_time_ms < 0 {
    raise EBadConfig("window_time_ms must be >= 0")
  }
  {
    window_size,
    window_time_ms,
    clock,
    cell: [{ buffered: 0, started_ms: 0, forwarded_any: false, }],
  }
}

///|
/// 窗口内已缓冲元素数。
pub fn StreamWindow::buffered(self : StreamWindow) -> Int32 {
  self.cell[0].buffered
}

///|
/// 是否已向下游转发过任何数据。
pub fn StreamWindow::forwarded_any(self : StreamWindow) -> Bool {
  self.cell[0].forwarded_any
}

///|
/// 元素到达：首元素起窗；缓冲计数达 N 或自起窗 elapsed >= T —— 先到者越窗（返回 true，
/// 窗口重置、forwarded_any 置位）；否则 false（继续缓冲）。
pub fn StreamWindow::on_element(self : StreamWindow) -> Bool {
  let now = (self.clock)()
  let cell = self.cell[0]
  let started_ms = if cell.buffered == 0 { now } else { cell.started_ms }
  let buffered = cell.buffered + 1
  if buffered >= self.window_size || now - started_ms >= self.window_time_ms {
    // 越窗：整窗转发，重置缓冲（forwarded_any 置位后不可逆）
    self.cell[0] = { buffered: 0, started_ms: now, forwarded_any: true, }
    true
  } else {
    self.cell[0] = { ..cell, buffered, started_ms, }
    false
  }
}

///|
/// 失败决策：未转发任何数据 → Resubscribe（从头重订阅）；已转发 → BreakStream（断流）。
pub fn StreamWindow::failure_decision(
  self : StreamWindow,
) -> StreamFailDecision {
  if self.cell[0].forwarded_any {
    BreakStream
  } else {
    Resubscribe
  }
}
