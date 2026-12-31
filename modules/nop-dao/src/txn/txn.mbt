/// nop-dao/txn：WI4 DELTA——事务边界语义投影（with_tx/事务模板/传播/group 子事务/
/// rollback/afterCommit 监听/@Tx 拦截/mutation 默认事务/@SingleSession 复用/只读
/// 路由 fail-safe）。
///
/// 上游锚（@ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，逐文件实名，闭裁决 (a)）：
/// - `nop-persistence/nop-dao/src/main/java/io/nop/dao/txn/ITransactionTemplate.java`
///   L53：`runInTransaction(txnGroup, propagation, task)`，缺省传播 REQUIRED。
/// - `nop-dao/.../txn/impl/TransactionTemplateImpl.java`：`runWithoutTransaction`
///   挂起/恢复；`TransactionPropagation` 传播分支 + 组事务 sub-transaction。
/// - `nop-kernel/nop-api-core/.../annotations/txn/TransactionPropagation.java`：
///   REQUIRED/REQUIRES_NEW/NOT_SUPPORTED/SUPPORTS/MANDATORY/NEVER 传播闭集。
/// - `nop-dao/.../txn/impl/AbstractTransaction.java`：L379/393 commit 成功后
///   afterCommit 回调（仅成功路径）；L440 回滚路径（rollback 监听）；状态断言
///   fail-fast。监听面 `ITransactionListener.java`。
/// - `nop-dao/.../txn/interceptor/TransactionalMethodInterceptor.java`（读注解→
///   `runInTransaction`）+ `interceptor/TransactionServiceInterceptor.java`（@Tx 形）。
/// - `nop-service-framework/nop-biz/.../decorator/TransactionActionDecoratorCollector.java`
///   L53-55：`BIZ_ACTION_TYPE_MUTATION` → defaultTransactional（本包为该边界投影，
///   nop-biz 源零触碰）。
/// - `nop-kernel/nop-api-core/.../annotations/orm/SingleSession.java` +
///   `nop-persistence/nop-orm/.../utils/SingleSessionFunctionInvoker.java`（方法域
///   单 session 复用；Method/Service 拦截器 = ormTemplate.runInSession 包裹）。
/// - `nop-dao/src/main/java/io/nop/dao/jdbc/datasource/ReadWriteRoutingDataSource.java`
///   L109-110：PRIMARY/UNSET hint → 写库 fail-safe；L131+：副本失败冷却/半开探测。
///   + `ReadWriteHint.java`、`ReplicaChannel.java`、`IReadWriteLoadBalancer.java`。
///
/// 投影边界（闭裁决 (c)(d)）：事务边界 = 宿主注入闭包/`TxResource` trait（延续
/// WI2/WI3 `OrmRowLoader` 注入形）——记录面闭包记录 begin/commit/rollback/
/// suspend/resume 事件序；真实连接/池/JDBC = 宿主（db-schema WI5 live 载体）。
/// 断言为事件序可观察结果，不做真实连接。
///
/// INV-TX1（REQUIRED 缺省传播）：`run_in_transaction` 无显式传播即 REQUIRED
///   （ITransactionTemplate L53）；已有活跃事务 → join（不重复 begin，commit
///   归外层），无活跃 → begin→body→commit，body 失败 → rollback + 原错上抛。
/// INV-TX2（REQUIRES_NEW 挂起/恢复）：外层活跃 → Suspend → begin/commit|rollback
///   内层 → Resume 外层（事件序可观察；内层失败 rollback 内层 + 恢复外层 + 原错
///   上抛；外层自身边界不受内层结果影响）。
/// INV-TX3（runWithoutTransaction / NOT_SUPPORTED / SUPPORTS）：挂起语义同
///   INV-TX2（无事务 begin/commit；NOT_SUPPORTED 无活跃时也零 begin）。
/// INV-TX4（group 子事务）：同 txnGroup 内层调用记 Join 复用外层物理事务，仅
///   外层边界落 begin/commit（TransactionTemplateImpl sub-transaction 面）。
/// INV-TX5（MANDATORY/NEVER）：MANDATORY 无活跃事务 → `ETxNoActiveTransaction`；
///   NEVER 有活跃事务 → `ETxProhibited`（TransactionPropagation 闭集 fail-fast）。
/// INV-TX6（rollback/afterCommit）：监听回调仅挂在成功 commit 之后
///   （AbstractTransaction L379/393——afterCommit 只在 commit 成功后触发）；
///   rollback 路径触发 afterRollback（L440）；注册序 = 触发序。
/// INV-TX7（@Tx 拦截面）：注解在位 → 按注解传播 runInTransaction（缺省
///   REQUIRED）；注解缺位 → body 直跑零事务（TransactionalMethodInterceptor 形）。
/// INV-TX8（mutation 默认事务）：BIZ_ACTION_TYPE_MUTATION → defaultTransactional
///   = true；查询/其它 → false（TransactionActionDecoratorCollector L53-55 投影，
///   nop-biz 源零触碰）。

///|
/// 事务事件（记录面证据载体：begin/commit/rollback/suspend/resume/join +
/// afterCommit/afterRollback 监听回调事件；AbstractTransaction L379/393/440）
#derive(Eq, Debug)
pub(all) enum TxEvent {
  Begin
  Commit
  Rollback
  Suspend
  Resume
  Join
  AfterCommit
  AfterRollback
}

///|
/// 传播闭集（TransactionPropagation.java 逐值）
#derive(Eq, Debug)
pub(all) enum TxPropagation {
  Required
  RequiresNew
  NotSupported
  Supports
  Mandatory
  Never
}

///|
/// WI4 事务错误面（additive；MANDATORY/NEVER fail-fast，INV-TX5）
#derive(Eq, Debug)
pub suberror TxError {
  /// MANDATORY 无活跃事务
  ETxNoActiveTransaction
  /// NEVER 有活跃事务
  ETxProhibited
  /// 全副本不可用（读写分离读 hint；WI13 OA-3 全冷却投影——错误码主码
  /// `NO_REPLICA_AVAILABLE`，携逐副本状态摘要，上游 DaoErrors L73 位）
  ETxNoReplicaAvailable(String)
}

///|
/// 宿主注入事务资源闭包（闭裁决 (c)：延续 WI2/WI3 `OrmRowLoader` 注入形；
/// 真实连接/池 = 宿主 db-schema WI5 live 载体）
pub(open) trait TxResource {
  fn begin(Self) -> Unit
  fn commit(Self) -> Unit
  fn rollback(Self) -> Unit
  fn tx_suspend(Self) -> Unit
  fn tx_resume(Self) -> Unit
}

///|
/// mock 事务资源：只记录事件序列，供测试断言（MockDriver 同形）
#derive(Eq, Debug)
pub struct MockTxResource {
  log : Array[TxEvent]
}

///|
pub fn MockTxResource::new() -> MockTxResource {
  { log: [], }
}

///|
pub impl TxResource for MockTxResource with fn begin(self) -> Unit {
  self.log.push(Begin)
}

///|
pub impl TxResource for MockTxResource with fn commit(self) -> Unit {
  self.log.push(Commit)
}

///|
pub impl TxResource for MockTxResource with fn rollback(self) -> Unit {
  self.log.push(Rollback)
}

///|
pub impl TxResource for MockTxResource with fn tx_suspend(self) -> Unit {
  self.log.push(Suspend)
}

///|
pub impl TxResource for MockTxResource with fn tx_resume(self) -> Unit {
  self.log.push(Resume)
}

///|
/// 事务模板状态：活跃标记 + 当前 txnGroup + 监听注册表 + 事件记录面
/// （DefaultTransactionManager/TransactionRegistry 注册表投影的最小可观察形）
pub(all) struct TxTemplate {
  res : &TxResource
  mut active : Bool
  mut group : Int32
  listeners : Array[&TransactionListener]
  events : Array[TxEvent]
}

///|
pub fn TxTemplate::new(res : &TxResource) -> TxTemplate {
  { res, active: false, group: -1, listeners: [], events: [], }
}

///|
/// 事件记录面只读视图（事件序断言入口）
pub fn TxTemplate::events(self : TxTemplate) -> Array[TxEvent] {
  self.events
}

///|
fn TxTemplate::record(self : TxTemplate, ev : TxEvent) -> Unit {
  self.events.push(ev)
}

///|
/// ITransactionTemplate L53 投影：`runInTransaction(txnGroup, propagation,
/// task)`（缺省传播 REQUIRED 由 `run_in_txn` 便捷入口承载，INV-TX1）
pub fn TxTemplate::run_in_transaction(
  self : TxTemplate,
  group : Int32,
  propagation : TxPropagation,
  body : () -> Unit raise Error,
) -> Unit raise Error {
  match propagation {
    Required =>
      if self.active {
        // 已有活跃事务：join，commit 归外层（含同 group 子事务，INV-TX4）
        self.record(Join)
        body()
      } else {
        self.record(Begin)
        self.active = true
        self.group = group
        let _ = {
          errdefer {
            self.active = false
            self.rollback_with_listeners()
          }
          body()
        }
        self.record(Commit)
        self.active = false
        self.fire_after_commit()
      }
    RequiresNew =>
      if self.active {
        // 挂起外层 → 内层独立事务 → 恢复外层（INV-TX2；resume 全路径成对）
        self.record(Suspend)
        self.active = false
        let outer_group = self.group
        let _ = {
          errdefer {
            self.record(Resume)
            self.active = true
            self.group = outer_group
          }
          self.run_in_transaction(group, Required, body)
        }
        self.record(Resume)
        self.active = true
        self.group = outer_group
      } else {
        self.run_in_transaction(group, Required, body)
      }
    NotSupported =>
      if self.active {
        self.record(Suspend)
        self.active = false
        let outer_group = self.group
        let _ = {
          errdefer {
            self.record(Resume)
            self.active = true
            self.group = outer_group
          }
          body()
        }
        self.record(Resume)
        self.active = true
        self.group = outer_group
      } else {
        body()
      }
    Supports => {
      // 有事务则 join，无事务则以非事务方式执行
      if self.active {
        self.record(Join)
      }
      body()
    }
    Mandatory => {
      if !self.active {
        raise TxError::ETxNoActiveTransaction
      }
      self.record(Join)
      body()
    }
    Never => {
      if self.active {
        raise TxError::ETxProhibited
      }
      body()
    }
  }
}

///|
/// 缺省传播便捷入口（ITransactionTemplate L53 default REQUIRED）
pub fn TxTemplate::run_in_txn(
  self : TxTemplate,
  group : Int32,
  body : () -> Unit raise Error,
) -> Unit raise Error {
  self.run_in_transaction(group, Required, body)
}

///|
/// runWithoutTransaction（TransactionTemplateImpl）：挂起活跃事务后以非事务
/// 方式执行，完毕恢复（INV-TX3）
pub fn TxTemplate::run_without_transaction(
  self : TxTemplate,
  group : Int32,
  body : () -> Unit raise Error,
) -> Unit raise Error {
  self.run_in_transaction(group, NotSupported, body)
}

///|
/// commit 成功路径：TxCommit 记录之后触发 afterCommit 监听（AbstractTransaction
/// L379/393——afterCommit 仅在成功 commit 后可观察；注册序 = 触发序，INV-TX6）
fn TxTemplate::fire_after_commit(self : TxTemplate) -> Unit {
  self.record(AfterCommit)
  for l in self.listeners {
    l.after_commit()
  }
}

///|
/// rollback 路径：Rollback 记录之后触发 afterRollback 监听（AbstractTransaction
/// L440，INV-TX6）
fn TxTemplate::rollback_with_listeners(self : TxTemplate) -> Unit {
  self.record(Rollback)
  TxResource::rollback(self.res)
  self.record(AfterRollback)
  for l in self.listeners {
    l.after_rollback()
  }
}
