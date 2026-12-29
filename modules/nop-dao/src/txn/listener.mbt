/// nop-dao/txn/listener：ITransactionListener 注册面（WI4 INV-TX6 证据载体）。
///
/// 上游锚：`nop-dao/.../txn/ITransactionListener.java`（监听面）+
/// `impl/AbstractTransaction.java` L379/393（commit 成功后 afterCommit，仅成功
/// 路径注册可观察）/L440（rollback 路径）。注册表 = `TxTemplate.listeners`
/// （DefaultTransactionManager/TransactionRegistry 最小可观察投影）。

///|
/// 事务监听（ITransactionListener 投影：afterCommit 仅成功 commit 后触发，
/// afterRollback 于 rollback 路径触发）
pub(open) trait TransactionListener {
  fn after_commit(Self) -> Unit
  fn after_rollback(Self) -> Unit
}

///|
/// mock 监听：回调记入共享事件数组（测试断言「回调晚于 Commit/Rollback 事件」）
#derive(Eq, Debug)
pub struct MockListener {
  log : Array[TxEvent]
  mut commit_calls : Int32
  mut rollback_calls : Int32
}

///|
pub fn MockListener::new(log : Array[TxEvent]) -> MockListener {
  { log, commit_calls: 0, rollback_calls: 0, }
}

///|
pub impl TransactionListener for MockListener with fn after_commit(self) -> Unit {
  self.log.push(AfterCommit)
  self.commit_calls = self.commit_calls + 1
}

///|
pub impl TransactionListener for MockListener with fn after_rollback(self) -> Unit {
  self.log.push(AfterRollback)
  self.rollback_calls = self.rollback_calls + 1
}

///|
/// 注册监听（注册序 = 触发序；run_in_transaction 成功 commit/rollback 路径消费）
pub fn TxTemplate::register_listener(
  self : TxTemplate,
  l : &TransactionListener,
) -> Unit {
  self.listeners.push(l)
}
