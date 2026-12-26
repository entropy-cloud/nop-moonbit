/// WI27 原型：Driver trait 底座 + mock Driver 事务/执行序列记录（W-3 骨架）。
/// 真实驱动接入属 host 适配层，不阻塞本原型（05-persistence-boundary.md W-3）。

///|
/// mock Driver 记录的事件：事务边界 + 执行的 SqlDesc
#derive(Eq, Debug)
pub(all) enum DriverEvent {
  TxBegin
  TxCommit
  TxRollback
  Exec(SqlDesc)
}

///|
/// Driver trait：with_tx 作用域内 execute（W-3 底座面）
pub trait Driver {
  fn begin(Self) -> Unit
  fn commit(Self) -> Unit
  fn rollback(Self) -> Unit
  fn execute(Self, SqlDesc) -> Int32
  fn events(Self) -> Array[DriverEvent]
}

///|
/// mock 实现：只记录事件序列，供测试断言
#derive(Eq, Debug)
pub struct MockDriver {
  log : Array[DriverEvent]
}

///|
pub fn MockDriver::new() -> MockDriver {
  { log: [], }
}

///|
impl Driver for MockDriver with fn begin(self) -> Unit {
  self.log.push(TxBegin)
}

///|
impl Driver for MockDriver with fn commit(self) -> Unit {
  self.log.push(TxCommit)
}

///|
impl Driver for MockDriver with fn rollback(self) -> Unit {
  self.log.push(TxRollback)
}

///|
impl Driver for MockDriver with fn execute(self, desc : SqlDesc) -> Int32 {
  self.log.push(Exec(desc))
  1
}

///|
impl Driver for MockDriver with fn events(self) -> Array[DriverEvent] {
  self.log
}

///|
/// 事务作用域：begin → body → commit；body 失败则 rollback 并向上抛（W-3 执行序列契约）
pub fn with_tx(d : &Driver, body : () -> Unit raise Error) -> Unit raise Error {
  Driver::begin(d)
  let _ = {
    errdefer Driver::rollback(d)
    body()
  }
  Driver::commit(d)
}

///|
test "with_tx 正常路径记录 begin→execute→commit 顺序" {
  let d = MockDriver::new()
  let desc = SqlDesc::{ sql: "SELECT 1", values: [], }
  try with_tx(d, fn() { let _rows = Driver::execute(d, desc) }) catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  let events = Driver::events(d)
  assert_eq(events.length(), 3)
  match events[0] {
    TxBegin => ()
    _ => fail("expected TxBegin")
  }
  match events[1] {
    Exec(_) => ()
    _ => fail("expected Exec")
  }
  match events[2] {
    TxCommit => ()
    _ => fail("expected TxCommit")
  }
}
