/// nop-dao/txn/routing：读写分离只读路由投影（WI4；WI13 OA-3 按上游语义
/// 重写——per-replica 冷却状态机 + 失败阈值 + 时钟注入 seam + 时间半开 +
/// 冷却副本跳过 + 全冷却显式失败，裁定 10 破坏性 API 随改无 shim）。
///
/// 上游锚（实名 cite；本面重写时实读 checkout 实 HEAD `c8bee6e4…`）：
/// - `nop-persistence/nop-dao/.../datasource/ReadWriteRoutingDataSource.java`
///   L109-110（PRIMARY/UNSET → 写库；读 hint → getReplicaConnection）+
///   `getReplicaConnection0`（L135-152 位）：available = 非 cooling 副本集；
///   **available 空 → `noReplicaAvailable` 显式抛错，不回退写库**（DaoErrors
///   L73 设计注「不静默回退主库（否则从库故障静默演变为全量主库压力）」）；
///   逐副本按负载均衡序尝试，失败立即换下一台。
/// - 同文件 `monoNanos()` 时钟 seam（plan 2572 P4：单调纳秒域——墙钟前跳
///   会跳过冷却期 = 故障从库提前放行；回拨则冷却延长）。
/// - `ReplicaChannel.java`：`isCooling(now)` = `now < cooldownUntil`；
///   `isHalfOpen(now)` = `cooldownUntil > 0 && now >= cooldownUntil`（曾冷却
///   且期满 = 半开探测态，可参与选择）；`recordSuccess()` = 失败计数清零 +
///   冷却撤除；`recordFailure(threshold, cooldownMillis, now)` = 连续失败达
///   threshold 才进冷却（计数清零）；半开探测失败立即重新冷却（不累积计数）。
/// - `DaoErrors.java` L73：`ERR_DAO_NO_REPLICA_AVAILABLE` define 字面
///   `nop.err.dao.readwrite.no-replica-available`（携 querySpace + 副本状态
///   摘要）——本面 `ERR_ORM_NO_REPLICA_AVAILABLE` 主码名面投影。
///
/// INV-RW1（写库面）：`Primary`/`Unset` hint 恒路由写库（L109-110——显式
/// 强制主库、写语句、语义未知 fail-safe）；**读 hint 永不落写库**：冷却副本
/// 被跳过取下一可用副本，全部不可用 = 显式抛错（上游裁定：静默回退写库会
/// 使从库故障演变为全量主库压力——旧「冷却回落写库 = fail-safe」表述为对
/// 上游语义的冒充，已随 WI13 OA-3 删除）。
/// INV-RW2（冷却状态机，ReplicaChannel 逐谓词）：per-replica 冷却表（副本名
/// → cooldown_until 单调纳秒）；`record_failure` 仅在连续失败达 threshold 时
/// 进冷却（阈值下只累积计数）；冷却判定 `now < cooldown_until`；时间半开：
/// `cooldown_until > 0 && now >= cooldown_until` = 半开探测态可参与选择；
/// 探测成功（`report_success`）计数清零 + 冷却撤除；半开探测失败立即重新
/// 冷却（不累积计数）。时钟 = 注入 seam（缺省零时钟，宿主/测试注入单调域）。
/// INV-RW3（负载均衡面 + 全冷却投影）：副本选择经注入 `RwLoadBalancer` 于
/// available（非 cooling）副本集上 pick；available 空（含池空）→ raise
/// `ETxNoReplicaAvailable`（错误码字面 `ERR_ORM_NO_REPLICA_AVAILABLE`，携
/// 逐副本状态摘要——上游 `noReplicaAvailable(now)` describe 投影）。

///|
/// 全副本不可用错误码主码名面（DaoErrors L73 define 字面
/// `nop.err.dao.readwrite.no-replica-available` 投影；WI13 OA-3）
pub const NO_REPLICA_AVAILABLE : String = "ERR_ORM_NO_REPLICA_AVAILABLE"

///|
/// 只读路由 hint（ReadWriteHint 投影：PRIMARY/UNSET/READ_ONLY(channel)）
#derive(Eq, Debug)
pub(all) enum ReadWriteHint {
  Primary
  Unset
  ReadOnlyChannel(String)
}

///|
/// 副本通道（ReplicaChannel 投影：命名 + 权重；选择由注入负载均衡器承载）
#derive(Eq, Debug)
pub struct ReplicaChannel {
  name : String
  weight : Int32
}

///|
pub fn ReplicaChannel::of(name : String, weight : Int32) -> ReplicaChannel {
  { name, weight, }
}

///|
/// 注入负载均衡器（IReadWriteLoadBalancer 投影：于 available 副本集上 pick；
/// 上游 `loadBalancer.order(available)` 序面投影——注入器自定序，路由器不
/// 重排）
pub(open) trait RwLoadBalancer {
  fn pick(Self, Array[String]) -> String
}

///|
/// mock 负载均衡器：按注册偏好序返回 available 中首个可选项（序面投影；
/// 无交集时回落 available 首项）
#derive(Eq, Debug)
pub struct MockLoadBalancer {
  order : Array[String]
}

///|
pub fn MockLoadBalancer::new(replicas : Array[String]) -> MockLoadBalancer {
  { order: replicas, }
}

///|
pub impl RwLoadBalancer for MockLoadBalancer with fn pick(
  self,
  available : Array[String],
) -> String {
  for r in self.order {
    for a in available {
      if a == r {
        return a
      }
    }
  }
  available[0]
}

///|
/// 副本冷却状态（ReplicaChannel per-instance 状态投影：冷却期 + 连续失败
/// 计数；`cooldown_until = 0` = 从未冷却/已恢复）
#derive(Eq, Debug)
pub(all) struct ReplicaState {
  mut cooldown_until : Int64
  mut consecutive_failures : Int32
}

///|
/// 读写路由器（ReadWriteRoutingDataSource 投影）：per-replica 冷却状态机 +
/// 阈值 + 时钟 seam + available pick + 全冷却显式失败
pub(all) struct ReadWriteRouter {
  lb : &RwLoadBalancer
  /// 副本池（登记序 = 池序；per-querySpace 单池投影）
  replicas : Array[String]
  /// per-replica 冷却态（副本名 → 状态；INV-RW2 per-replica 面）
  states : Map[String, ReplicaState]
  /// 连续失败冷却阈值（`replicaFailThreshold`；<=0 = 永不冷却仅计数）
  mut fail_threshold : Int32
  /// 冷却时长（单调纳秒域；毫秒口径由宿主换算——plan 2572 P4）
  mut cooldown_nanos : Int64
  /// 时钟注入 seam（`monoNanos()` 投影；缺省零时钟，测试/宿主覆写）
  mut now_fn : () -> Int64
}

///|
pub fn ReadWriteRouter::new(lb : &RwLoadBalancer) -> ReadWriteRouter {
  {
    lb,
    replicas: [],
    states: Map([]),
    fail_threshold: 1,
    cooldown_nanos: 0,
    now_fn: fn() { 0L },
  }
}

///|
/// 副本登记（池成员；幂等）
pub fn ReadWriteRouter::register_replica(
  self : ReadWriteRouter,
  name : String,
) -> Unit {
  let mut present = false
  for r in self.replicas {
    if r == name {
      present = true
    }
  }
  if !present {
    self.replicas.push(name)
    self.states[name] = { cooldown_until: 0L, consecutive_failures: 0, }
  }
}

///|
/// 时钟覆写（测试/宿主注入单调纳秒域；墙钟敏感面 = seam 闭包承载）
pub fn ReadWriteRouter::set_clock(
  self : ReadWriteRouter,
  now_fn : () -> Int64,
) -> Unit {
  self.now_fn = now_fn
}

///|
/// 冷却阈值覆写（`replicaFailThreshold` setter 投影）
pub fn ReadWriteRouter::set_threshold(
  self : ReadWriteRouter,
  threshold : Int32,
) -> Unit {
  self.fail_threshold = threshold
}

///|
/// 冷却时长覆写（单调纳秒域；`replicaCooldownMillis` 毫秒口径由调用侧换算
/// ——plan 2572 P4）
pub fn ReadWriteRouter::set_cooldown_nanos(
  self : ReadWriteRouter,
  nanos : Int64,
) -> Unit {
  self.cooldown_nanos = nanos
}

///|
/// 冷却判定（ReplicaChannel `isCooling(now)` = `now < cooldownUntil` 逐谓词）
pub fn ReadWriteRouter::is_cooling(
  self : ReadWriteRouter,
  name : String,
  now : Int64,
) -> Bool {
  match self.states.get(name) {
    Some(s) => now < s.cooldown_until
    None => false
  }
}

///|
/// 半开判定（ReplicaChannel `isHalfOpen(now)` = 曾冷却且期满 → 探测态，
/// 可参与选择）
pub fn ReadWriteRouter::is_half_open(
  self : ReadWriteRouter,
  name : String,
  now : Int64,
) -> Bool {
  match self.states.get(name) {
    Some(s) => s.cooldown_until > 0L && now >= s.cooldown_until
    None => false
  }
}

///|
/// 路由判定：PRIMARY/UNSET → 写库（L109-110 fail-safe 面，INV-RW1）；
/// 读 hint → available（非 cooling）副本集上负载均衡 pick（冷却副本被跳过，
/// **永不落写库**）；available 空 → `ETxNoReplicaAvailable` 显式失败（INV-RW3
/// 全冷却投影，错误码字面 `NO_REPLICA_AVAILABLE`）。半开副本属 available
/// （探测态放行——INV-RW2 时间半开谓词）。
pub fn ReadWriteRouter::route(
  self : ReadWriteRouter,
  hint : ReadWriteHint,
) -> String raise TxError {
  match hint {
    Primary => "write"
    Unset => "write"
    ReadOnlyChannel(_ch) => {
      let now = (self.now_fn)()
      let available : Array[String] = []
      for r in self.replicas {
        if !ReadWriteRouter::is_cooling(self, r, now) {
          available.push(r)
        }
      }
      if available.length() == 0 {
        let mut summary = ""
        for r in self.replicas {
          if summary != "" {
            summary = "\{summary}, "
          }
          if ReadWriteRouter::is_cooling(self, r, now) {
            summary = "\{summary}\{r}:cooling"
          } else if ReadWriteRouter::is_half_open(self, r, now) {
            summary = "\{summary}\{r}:half-open"
          } else {
            summary = "\{summary}\{r}:available"
          }
        }
        if summary == "" {
          summary = "read pool is empty"
        }
        raise TxError::ETxNoReplicaAvailable(
          "\{NO_REPLICA_AVAILABLE} [\{summary}]",
        )
      }
      RwLoadBalancer::pick(self.lb, available)
    }
  }
}

///|
/// 获取失败记录（ReplicaChannel `recordFailure(threshold, cooldown, now)` 逐
/// 谓词投影）：半开探测失败 → 立即重新冷却 + 计数清零（不累积）；否则连续
/// 计数累积，仅达 threshold 才进冷却（冷却至 `now + cooldown_nanos`，计数
/// 清零）；threshold <=0 = 仅累积不冷却。
pub fn ReadWriteRouter::report_failure(
  self : ReadWriteRouter,
  name : String,
) -> Unit {
  let now = (self.now_fn)()
  let s = match self.states.get(name) {
    Some(s) => s
    None => {
      let s : ReplicaState = { cooldown_until: 0L, consecutive_failures: 0, }
      self.states[name] = s
      s
    }
  }
  if s.cooldown_until > 0L && now >= s.cooldown_until {
    // 半开探测失败：重新进入冷却
    s.cooldown_until = now + self.cooldown_nanos
    s.consecutive_failures = 0
    return
  }
  s.consecutive_failures = s.consecutive_failures + 1
  if self.fail_threshold > 0 && s.consecutive_failures >= self.fail_threshold {
    s.cooldown_until = now + self.cooldown_nanos
    s.consecutive_failures = 0
  }
}

///|
/// 探测/获取成功（ReplicaChannel `recordSuccess()` 逐谓词投影）：计数清零 +
/// 冷却撤除（半开探测成功 → 恢复正常态）。
pub fn ReadWriteRouter::report_success(
  self : ReadWriteRouter,
  name : String,
) -> Unit {
  match self.states.get(name) {
    Some(s) => {
      s.consecutive_failures = 0
      s.cooldown_until = 0L
    }
    None => ()
  }
}
