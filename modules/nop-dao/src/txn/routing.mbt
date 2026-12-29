/// nop-dao/txn/routing：读写分离只读路由 fail-safe 投影（WI4）。
///
/// 上游锚：`nop-dao/src/main/java/io/nop/dao/jdbc/datasource/ReadWriteRoutingDataSource.java`
/// L109-110（PRIMARY/UNSET hint → 写库 fail-safe）+ L131+（副本失败冷却/
/// 半开探测恢复）+ `ReadWriteHint.java`、`ReplicaChannel.java`、
/// `IReadWriteLoadBalancer.java`。
///
/// INV-RW1（fail-safe）：`Primary`/`Unset` hint 恒路由写库（L109-110）；读
/// hint 命中冷却中副本 → 亦回落写库（fail-safe 一致形）。
/// INV-RW2（冷却/半开）：副本失败 → 进入冷却（L131），冷却期读请求不路由该
/// 副本；冷却副本成功探测（半开）→ 解除冷却恢复路由。
/// INV-RW3（负载均衡面）：副本选择经注入 `RwLoadBalancer`（宿主闭包形）。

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
/// 注入负载均衡器（IReadWriteLoadBalancer 投影：按通道选副本名）
pub(open) trait RwLoadBalancer {
  fn pick(Self, String) -> String
}

///|
/// mock 负载均衡器：固定返回注册副本名
#derive(Eq, Debug)
pub struct MockLoadBalancer {
  replica : String
}

///|
pub fn MockLoadBalancer::new(replica : String) -> MockLoadBalancer {
  { replica, }
}

///|
pub impl RwLoadBalancer for MockLoadBalancer with fn pick(self, _ch : String) -> String {
  self.replica
}

///|
/// 读写路由器（ReadWriteRoutingDataSource 投影）：fail-safe + 副本冷却
pub(all) struct ReadWriteRouter {
  lb : &RwLoadBalancer
  mut cooldown : String?
  mut failures : Int32
  mut probes : Int32
}

///|
pub fn ReadWriteRouter::new(lb : &RwLoadBalancer) -> ReadWriteRouter {
  { lb, cooldown: None, failures: 0, probes: 0, }
}

///|
/// 路由判定：PRIMARY/UNSET → 写库 fail-safe（L109-110）；读 hint → 副本，
/// 冷却中副本回落写库（INV-RW1/INV-RW2）
pub fn ReadWriteRouter::route(
  self : ReadWriteRouter,
  hint : ReadWriteHint,
) -> String {
  match hint {
    Primary => "write"
    Unset => "write"
    ReadOnlyChannel(ch) =>
      match self.cooldown {
        Some(c) =>
          if c == ch {
            // 冷却中：fail-safe 回落写库
            "write"
          } else {
            RwLoadBalancer::pick(self.lb, ch)
          }
        None => RwLoadBalancer::pick(self.lb, ch)
      }
  }
}

///|
/// 副本失败 → 进入冷却（L131；冷却期该副本读请求回落写库）
pub fn ReadWriteRouter::report_failure(
  self : ReadWriteRouter,
  ch : String,
) -> Unit {
  self.failures = self.failures + 1
  self.cooldown = Some(ch)
}

///|
/// 半开探测成功 → 解除冷却，恢复副本路由（L131+ 半开面，INV-RW2）
pub fn ReadWriteRouter::report_success(
  self : ReadWriteRouter,
  ch : String,
) -> Unit {
  if self.cooldown is Some(c) {
    if c == ch {
      self.probes = self.probes + 1
      self.cooldown = None
    }
  }
}
