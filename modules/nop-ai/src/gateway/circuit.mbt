/// circuit.mbt：三态熔断状态机 + 冷却期事件（裁决 1 封闭面）。
///
/// 上游锚（path@commit 5b0e96ca…，ISS-0045）：
/// - nop-ai-core/src/main/java/io/nop/ai/core/reliability/CircuitState.java（三态逐字；
///   HALF_OPEN 探活独占由内部原语保证，非第四公共态）
/// - nop-ai-gateway/src/main/java/io/nop/ai/gateway/failover/CooldownEventType.java（三值逐字）
///
/// 工具链事实：struct `mut` 字段不可用（WI4 先例族）——可变面以单元素 Array cell 承载；
/// 单调时钟（Int 毫秒）注入（流式窗口同口径，宿主 monotonic nanoTime 投影）。

///|
/// 熔断三态（CircuitState.java 逐字）。
#derive(Eq, Debug)
pub(all) enum CircuitState {
  CLOSED
  OPEN
  HALF_OPEN
}

///|
/// 冷却期事件三值（CooldownEventType.java 逐字）：
/// - STARTED：迁移至 OPEN（CLOSED→OPEN 或 HALF_OPEN→OPEN），冷却计时（重）启动
/// - REJECTED：OPEN 下 allowCall 未期满拒绝
/// - PROBE_REJECTED：HALF_OPEN 探活占用拒绝
#derive(Eq, Debug)
pub(all) enum CooldownEventType {
  STARTED
  REJECTED
  PROBE_REJECTED
}

///|
/// 熔断器可变快照（cell 单元素承载；struct 无 mut 字段）。
#derive(Eq, Debug)
pub(all) struct CircuitCell {
  state : CircuitState
  consecutive_failures : Int32
  opened_at_ms : Int32
  probe_in_flight : Bool
}

///|
/// 阈值熔断器（ThresholdBreaker 投影）：
/// - CLOSED：连续失败达 threshold → OPEN（STARTED，冷却计时启动）
/// - OPEN：冷却期满后下一次 allow_call 惰性迁移 HALF_OPEN 并放行探活；未期满 → REJECTED
/// - HALF_OPEN：探活独占（probe_in_flight）——在飞 → PROBE_REJECTED；
///   探活成功 → CLOSED（失败计数清零）；探活失败 → OPEN（STARTED，冷却重启）
pub(all) struct CircuitBreaker {
  failure_threshold : Int32
  cooldown_ms : Int32
  /// 注入单调时钟（毫秒）；测试注入可控时钟，宿主 = monotonic 源
  clock : () -> Int32
  /// 单元素 cell（工具链无 mut 字段的承载形）
  cell : Array[CircuitCell]
  /// 冷却期事件观测序列（OBS-01 三事件全可达的投影）
  events : Array[CooldownEventType]
}

///|
/// 构造（参数非法 fail-loud EBadConfig：threshold <= 0 或 cooldown_ms < 0）。
pub fn CircuitBreaker::new(
  failure_threshold~ : Int32,
  cooldown_ms~ : Int32,
  clock~ : () -> Int32,
) -> CircuitBreaker raise AiError {
  if failure_threshold <= 0 {
    raise EBadConfig("failure_threshold must be > 0")
  }
  if cooldown_ms < 0 {
    raise EBadConfig("cooldown_ms must be >= 0")
  }
  {
    failure_threshold,
    cooldown_ms,
    clock,
    cell: [
      {
        state: CLOSED,
        consecutive_failures: 0,
        opened_at_ms: 0,
        probe_in_flight: false,
      },
    ],
    events: [],
  }
}

///|
/// 近似观测（上游 CircuitObservation 契约：getState 前后对比派生）。
pub fn CircuitBreaker::state(self : CircuitBreaker) -> CircuitState {
  self.cell[0].state
}

///|
/// 探活是否在飞（HALF_OPEN 独占的内部原语投影）。
pub fn CircuitBreaker::probe_in_flight(self : CircuitBreaker) -> Bool {
  self.cell[0].probe_in_flight
}

///|
/// 冷却期事件观测序列（防御拷贝）。
pub fn CircuitBreaker::cooldown_events(
  self : CircuitBreaker,
) -> Array[CooldownEventType] {
  let out : Array[CooldownEventType] = []
  for e in self.events {
    out.push(e)
  }
  out
}

///|
/// allowCall 投影：CLOSED 放行；OPEN 冷却期满 → 惰性迁移 HALF_OPEN + 放行探活
/// （首任探活者），未期满 → REJECTED 拒绝；HALF_OPEN 在飞探活 → PROBE_REJECTED。
pub fn CircuitBreaker::allow_call(self : CircuitBreaker) -> Bool {
  let cell = self.cell[0]
  match cell.state {
    CLOSED => true
    OPEN => {
      let now = (self.clock)()
      if now - cell.opened_at_ms >= self.cooldown_ms {
        // 惰性迁移 OPEN → HALF_OPEN，本次调用即探活
        self.cell[0] = {
          state: HALF_OPEN,
          consecutive_failures: cell.consecutive_failures,
          opened_at_ms: cell.opened_at_ms,
          probe_in_flight: true,
        }
        true
      } else {
        self.events.push(REJECTED)
        false
      }
    }
    HALF_OPEN =>
      if cell.probe_in_flight {
        // 探活独占：并发调用者按 OPEN 拒绝
        self.events.push(PROBE_REJECTED)
        false
      } else {
        self.cell[0] = { ..cell, probe_in_flight: true, }
        true
      }
  }
}

///|
/// recordSuccess 投影：HALF_OPEN 探活成功 → CLOSED（失败计数清零、探活在飞清除）；
/// CLOSED → 失败计数清零；OPEN 下无迁移（拒绝路径不产生成功记账）。
pub fn CircuitBreaker::record_success(self : CircuitBreaker) -> Unit {
  let cell = self.cell[0]
  match cell.state {
    CLOSED => self.cell[0] = { ..cell, consecutive_failures: 0, }
    OPEN => ()
    HALF_OPEN =>
      self.cell[0] = {
        state: CLOSED,
        consecutive_failures: 0,
        opened_at_ms: cell.opened_at_ms,
        probe_in_flight: false,
      }
  }
}

///|
/// recordFailure 投影：CLOSED 连续失败达 threshold → OPEN（STARTED，冷却计时启动）；
/// HALF_OPEN 探活失败 → OPEN（STARTED，冷却重启）；OPEN 下无迁移。
pub fn CircuitBreaker::record_failure(self : CircuitBreaker) -> Unit {
  let cell = self.cell[0]
  match cell.state {
    CLOSED => {
      let failures = cell.consecutive_failures + 1
      if failures >= self.failure_threshold {
        self.cell[0] = {
          state: OPEN,
          consecutive_failures: failures,
          opened_at_ms: (self.clock)(),
          probe_in_flight: false,
        }
        self.events.push(STARTED)
      } else {
        self.cell[0] = { ..cell, consecutive_failures: failures, }
      }
    }
    OPEN => ()
    HALF_OPEN => {
      // 探活失败 → OPEN，冷却重启
      self.cell[0] = {
        state: OPEN,
        consecutive_failures: cell.consecutive_failures,
        opened_at_ms: (self.clock)(),
        probe_in_flight: false,
      }
      self.events.push(STARTED)
    }
  }
}
