/// nop-dao/driver：持久化边界 kernel 最小驱动契约面（Evidence 候选 C）。
///
/// 迁移注记（首例跨模块抽取先例）：本包五面——`Driver` trait
///（begin/commit/rollback/execute(SqlDesc)->Int32/events）、`DriverEvent`（4 变体）、
/// `MockDriver`、`MockDriver::new`、`with_tx`——自 `modules/nop-eql/src/driver.mbt`
/// 整体迁出（WI1 nop-data-service，评审裁决①形态=方案 b 所有权移转）。nop-eql 委托
/// shim 结构不可行（nop-dao 依赖 nop-eql 复用 SqlDesc、模块依赖无环、trait 无
/// re-export），故 nop-eql pub face 移除=文档化破坏性变更（module map §2 行 2+§2 注
/// 同步登记）。除下述两点外与迁移源逐字同形：
/// - `Driver` 由 `pub trait` 改 `pub(open) trait`：session 包测试驱动与后续 host
///   适配层需跨包实现（WI21 工具链事实：跨包 impl 要求 trait pub(open)）。
/// - `SqlDesc` 引用改 `@eql.SqlDesc`（复用 nop-eql 定义，不自定第二套）。
///
/// INV-D1：五面所有权归 nop-dao；真实驱动接入=host 适配层（候选 C），本包不含任何
///   具体驱动实现（MockDriver 仅供测试断言）。
/// INV-D2：`with_tx` 事务边界契约——begin → body → commit；body 失败则 rollback
///   （先前事件保留）并向上抛出原始错误。
/// INV-D3：`Driver::execute` 返回受影响行数（Int32）；mock 实现恒记事件并返回 1。
///   负行数约定为失败信号（session flush 消费该约定，见 session 包 INV-SE1）。
/// INV-D4：SQL 描述复用 nop-eql `SqlDesc`（占位符+绑定值，值永不进 SQL 文本）。

///|
/// mock Driver 记录的事件：事务边界 + 执行的 SqlDesc
#derive(Eq, Debug)
pub(all) enum DriverEvent {
  TxBegin
  TxCommit
  TxRollback
  Exec(@eql.SqlDesc)
}

///|
/// Driver trait：with_tx 作用域内 execute（持久化边界底座面）。
/// pub(open)：允许跨包实现（session 测试驱动、后续 host 适配器）。
pub(open) trait Driver {
  fn begin(Self) -> Unit
  fn commit(Self) -> Unit
  fn rollback(Self) -> Unit
  fn execute(Self, @eql.SqlDesc) -> Int32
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
pub impl Driver for MockDriver with fn begin(self) -> Unit {
  self.log.push(TxBegin)
}

///|
pub impl Driver for MockDriver with fn commit(self) -> Unit {
  self.log.push(TxCommit)
}

///|
pub impl Driver for MockDriver with fn rollback(self) -> Unit {
  self.log.push(TxRollback)
}

///|
pub impl Driver for MockDriver with fn execute(self, desc : @eql.SqlDesc) -> Int32 {
  self.log.push(Exec(desc))
  1
}

///|
pub impl Driver for MockDriver with fn events(self) -> Array[DriverEvent] {
  self.log
}

///|
/// 事务作用域：begin → body → commit；body 失败则 rollback 并向上抛（INV-D2）
pub fn with_tx(d : &Driver, body : () -> Unit raise Error) -> Unit raise Error {
  Driver::begin(d)
  let _ = {
    errdefer Driver::rollback(d)
    body()
  }
  Driver::commit(d)
}

///|
test "with_tx 正常路径记录 begin→execute→commit 顺序（迁自 nop-eql driver.mbt 内联测试）" {
  let d = MockDriver::new()
  let desc = @eql.SqlDesc::{ sql: "SELECT 1", values: [], }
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

///|
/// W-3 迁移测试①（迁自 nop-eql contract.mbt，事件序列逐字节等价断言；
/// import 面改为 nop-dao Driver 族 + nop-eql parse/gen_sql/SqlDesc）
test "W-3 mock Driver 执行序列与 SqlDesc 确定性（迁自 nop-eql contract.mbt）" {
  let out = @eql.parse("SELECT name FROM User WHERE id = 7 LIMIT 1")
  assert_eq(out.errors, [])
  let sel = match out.ast {
    Some(s) => s
    None => fail("expected AST")
  }
  // 往返确定：同一 AST → 同一方言两次生成结果相等
  assert_eq(
    @eql.gen_sql(sel, @eql.Dialect::Postgres),
    @eql.gen_sql(sel, @eql.Dialect::Postgres),
  )
  let d1 = @eql.gen_sql(sel, @eql.Dialect::Postgres)
  let d2 = @eql.gen_sql(sel, @eql.Dialect::Postgres)
  assert_eq(d1.sql, d2.sql)
  assert_eq(d1.values, d2.values)
  // with_tx 作用域内的执行序列
  let d = MockDriver::new()
  try
    with_tx(d, fn() {
      let _ = Driver::execute(d, d1)
      let _ = Driver::execute(d, d2)
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  let events = Driver::events(d)
  assert_eq(events.length(), 4)
  assert_eq(events[0], TxBegin)
  match events[1] {
    Exec(desc) =>
      assert_eq(
        desc.sql,
        "SELECT \"name\" FROM \"User\" WHERE \"id\" = ? FETCH FIRST 1 ROWS ONLY",
      )
    _ => fail("expected Exec")
  }
  match events[2] {
    Exec(desc) => assert_eq(desc.values, [@vae.VInt(7L)])
    _ => fail("expected Exec")
  }
  assert_eq(events[3], TxCommit)
}

///|
/// with_tx 反例用的最小错误类型（SourceLoc 跨包只读，不构造 sibling 域错误）
priv suberror TxTestError {
  Abort
}

///|
/// W-3 迁移测试②（迁自 nop-eql contract.mbt，事件序列逐字节等价断言）：
/// body 失败 → rollback 序列（事务语义反例；INV-D2 失败分支）
test "W-3 body 失败记录 rollback（迁自 nop-eql contract.mbt）" {
  let d = MockDriver::new()
  let raised = try
    with_tx(d, fn() -> Unit raise Error {
      let _ = Driver::execute(d, @eql.SqlDesc::{ sql: "SELECT 1", values: [], })
      raise TxTestError::Abort
    })
  catch {
    _ => true
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  let events = Driver::events(d)
  assert_eq(events.length(), 3)
  assert_eq(events[0], TxBegin)
  assert_eq(events[2], TxRollback)
}

///|
/// tx-boundary 补充：MockDriver 事件面——execute 返回 1（INV-D3）且事件逐条保序记录，
/// rollback 前已执行的事件保留（INV-D2「先前事件保留」正例直证）
test "MockDriver execute 返回 1 且先前事件在 rollback 后保留" {
  let d = MockDriver::new()
  let r = Driver::execute(d, @eql.SqlDesc::{ sql: "SELECT 1", values: [], })
  assert_eq(r, 1)
  Driver::begin(d)
  let _ = Driver::execute(d, @eql.SqlDesc::{ sql: "SELECT 2", values: [], })
  Driver::rollback(d)
  let events = Driver::events(d)
  assert_eq(events.length(), 4)
  match events[0] {
    Exec(_) => ()
    _ => fail("expected Exec")
  }
  assert_eq(events[1], TxBegin)
  match events[2] {
    Exec(desc) => assert_eq(desc.sql, "SELECT 2")
    _ => fail("expected Exec")
  }
  assert_eq(events[3], TxRollback)
}
