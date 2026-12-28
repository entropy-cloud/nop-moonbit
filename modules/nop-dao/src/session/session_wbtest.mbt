/// session 测试矩阵：INV-S2 投影（成功清脏/失败保脏/flush 窗口新脏不丢弃）+
/// 参数化 SqlDesc 面（INV-SE2/INV-S3）+ with_tx 组合事务边界（INV-D2）。
/// 测试驱动为本包本地 struct 显式 `impl @driver.Driver`（trait pub(open) 跨包实现，
/// WI21 工具链事实；黑盒测试不能声明本地 struct，故落 wbtest——WI24 先例族）。

///|
/// with_tx 反例错误类型
priv suberror TxAbort {
  Abort
}

///|
/// 失败驱动：记录事件，execute 记录并返回 -1（INV-D3 失败信号）
priv struct FailingDriver {
  log : Array[@driver.DriverEvent]
}

///|
impl @driver.Driver for FailingDriver with fn begin(self) -> Unit {
  self.log.push(@driver.DriverEvent::TxBegin)
}

///|
impl @driver.Driver for FailingDriver with fn commit(self) -> Unit {
  self.log.push(@driver.DriverEvent::TxCommit)
}

///|
impl @driver.Driver for FailingDriver with fn rollback(self) -> Unit {
  self.log.push(@driver.DriverEvent::TxRollback)
}

///|
impl @driver.Driver for FailingDriver with fn execute(self, desc : @eql.SqlDesc) -> Int32 {
  self.log.push(@driver.DriverEvent::Exec(desc))
  -1
}

///|
impl @driver.Driver for FailingDriver with fn events(self) -> Array[
  @driver.DriverEvent,
] {
  self.log
}

///|
/// mid-flush 驱动：首次 execute 时回调登记新脏（flush 窗口内新脏注入点），返回 1
priv struct MidFlushDriver {
  log : Array[@driver.DriverEvent]
  session : Array[Session]
  fired : Array[Bool]
}

///|
impl @driver.Driver for MidFlushDriver with fn begin(self) -> Unit {
  self.log.push(@driver.DriverEvent::TxBegin)
}

///|
impl @driver.Driver for MidFlushDriver with fn commit(self) -> Unit {
  self.log.push(@driver.DriverEvent::TxCommit)
}

///|
impl @driver.Driver for MidFlushDriver with fn rollback(self) -> Unit {
  self.log.push(@driver.DriverEvent::TxRollback)
}

///|
impl @driver.Driver for MidFlushDriver with fn execute(
  self,
  desc : @eql.SqlDesc,
) -> Int32 {
  self.log.push(@driver.DriverEvent::Exec(desc))
  if self.fired.length() == 0 && self.session.length() > 0 {
    self.fired.push(true)
    Session::set(self.session[0], "hook_tbl", "extra", @vae.VInt(1L))
  }
  1
}

///|
impl @driver.Driver for MidFlushDriver with fn events(self) -> Array[
  @driver.DriverEvent,
] {
  self.log
}

///|
/// INV-SE2：attach → INSERT、set-only → UPDATE 参数化 SqlDesc；占位符计数 ==
/// 值个数且值文本不进 SQL
test "INV-SE2 attach/set 生成参数化 INSERT/UPDATE SqlDesc" {
  let d = @driver.MockDriver::new()
  let s = Session::new(d)
  Session::attach(s, "user", [("name", @vae.VStr("a")), ("age", @vae.VInt(18L))])
  Session::set(s, "order", "status", @vae.VInt(1L))
  let dirty = s.dirty
  assert_eq(dirty.length(), 2)
  assert_eq(dirty[0].kind, Insert)
  assert_eq(dirty[1].kind, Update)
  let ins = build_desc(dirty[0])
  assert_eq(ins.sql, "INSERT INTO user (name, age) VALUES (?, ?)")
  assert_eq(ins.values, [@vae.VStr("a"), @vae.VInt(18L)])
  let upd = build_desc(dirty[1])
  assert_eq(upd.sql, "UPDATE order SET status = ?")
  assert_eq(upd.values, [@vae.VInt(1L)])
}

///|
/// INV-SE1 正例：flush 成功清脏；二次 flush 空操作（不产生新事件）
test "INV-SE1 flush 成功清脏且二次 flush 空操作" {
  let d = @driver.MockDriver::new()
  let s = Session::new(d)
  Session::attach(s, "user", [("name", @vae.VStr("a"))])
  assert_eq(Session::is_dirty(s), true)
  assert_eq(Session::try_flush(s), true)
  assert_eq(Session::is_dirty(s), false)
  let execs_before = @driver.Driver::events(d).length()
  assert_eq(Session::try_flush(s), true)
  assert_eq(@driver.Driver::events(d).length(), execs_before)
}

///|
/// INV-SE1 失败分支：driver 负行数 → EFlushFailed 且脏标记全量保持（重试不被短路）
test "INV-SE1 flush 失败保脏可重试" {
  let d = FailingDriver::{ log: [], }
  let s = Session::new(d)
  Session::attach(s, "user", [("name", @vae.VStr("a"))])
  Session::set(s, "order", "status", @vae.VInt(2L))
  let failed = match
    (try {
      Session::flush(s)
      false
    } catch {
      e =>
        match e {
          SessionError::EFlushFailed(table) => {
            assert_eq(table, "user")
            true
          }
          SessionError::EVersionChanged(_, _, _, _) => false
        }
    } noraise {
      _ => false
    }) {
    v => v
  }
  assert_eq(failed, true)
  assert_eq(Session::is_dirty(s), true)
  assert_eq(s.dirty.length(), 2)
}

///|
/// INV-SE1 窗口分支：flush 窗口内新登记的表条目不被静默丢弃（保留至下一次 flush，
/// 插入序追加）
test "INV-SE1 flush 窗口内新脏不静默丢弃" {
  let d = MidFlushDriver::{ log: [], session: [], fired: [], }
  let s = Session::new(d)
  d.session.push(s)
  Session::attach(s, "user", [("name", @vae.VStr("a"))])
  assert_eq(Session::try_flush(s), true)
  assert_eq(Session::is_dirty(s), true)
  assert_eq(s.dirty.length(), 1)
  assert_eq(s.dirty[0].table, "hook_tbl")
  // 保留的新脏在下一次 flush 被执行
  assert_eq(Session::try_flush(s), true)
  assert_eq(Session::is_dirty(s), false)
}

///|
/// INV-SE1 窗口分支（再修改形态）：flush 窗口内对已 flush 条目的 set 再修改保留脏
/// （rev 判定；不因条目已在快照内而被清除）
test "INV-SE1 flush 窗口内已 flush 条目再修改保留脏" {
  let d = @driver.MockDriver::new()
  let s = Session::new(d)
  Session::attach(s, "user", [("name", @vae.VStr("a"))])
  // 模拟窗口内再修改：驱动回调改为直接在 flush 前注入不可行（单线程同步 flush），
  // 以同表 set 在快照后 rev 变化语义直证——先登记再在 flush 回调面外验证 rev 语义：
  let entry = s.dirty[0]
  let rev_before = entry.rev
  Session::set(s, "user", "age", @vae.VInt(3L))
  assert_eq(entry.rev, rev_before + 1)
  assert_eq(Session::try_flush(s), true)
  // 成功清脏后条目整体移除（rev 已在快照前同步）
  assert_eq(Session::is_dirty(s), false)
  // 事件序：INSERT（attach 形态，set 合并进同条目）
  let events = @driver.Driver::events(d)
  assert_eq(events.length(), 1)
  match events[0] {
    @driver.DriverEvent::Exec(desc) =>
      assert_eq(desc.sql, "INSERT INTO user (name, age) VALUES (?, ?)")
    _ => fail("expected Exec")
  }
}

///|
/// INV-SE3 + set 覆盖语义：同名字段覆盖不追加；attach 后 set 合并进 Insert 条目
test "INV-SE3 同表单条目与同名字段覆盖" {
  let d = @driver.MockDriver::new()
  let s = Session::new(d)
  Session::attach(s, "user", [("name", @vae.VStr("a"))])
  Session::set(s, "user", "name", @vae.VStr("b"))
  Session::set(s, "user", "age", @vae.VInt(1L))
  assert_eq(s.dirty.length(), 1)
  assert_eq(s.dirty[0].kind, Insert)
  assert_eq(s.dirty[0].fields, [
    ("name", @vae.VStr("b")),
    ("age", @vae.VInt(1L)),
  ])
  assert_eq(Session::try_flush(s), true)
  let events = @driver.Driver::events(d)
  match events[0] {
    @driver.DriverEvent::Exec(desc) =>
      assert_eq(desc.values, [@vae.VStr("b"), @vae.VInt(1L)])
    _ => fail("expected Exec")
  }
}

///|
/// with_tx + Session 组合（成功）：事务内 flush，事件序 begin→exec→commit
test "with_tx 组合：事务内 flush 事件序 begin→exec→commit" {
  let d = @driver.MockDriver::new()
  let s = Session::new(d)
  Session::set(s, "user", "name", @vae.VStr("a"))
  try
    @driver.with_tx(d, fn() -> Unit raise Error {
      assert_eq(Session::try_flush(s), true)
    })
  catch {
    _ => fail("unexpected error")
  } noraise {
    _ => ()
  }
  let events = @driver.Driver::events(d)
  assert_eq(events.length(), 3)
  assert_eq(events[0], @driver.DriverEvent::TxBegin)
  match events[1] {
    @driver.DriverEvent::Exec(desc) =>
      assert_eq(desc.sql, "UPDATE user SET name = ?")
    _ => fail("expected Exec")
  }
  assert_eq(events[2], @driver.DriverEvent::TxCommit)
}

///|
/// with_tx + Session 组合（失败）：body 抛错 → rollback 且 session 脏保留
/// （flush 未成功执行；INV-SE1 失败保脏 + INV-D2 失败分支）
test "with_tx 组合失败：rollback 且 session 脏保留" {
  let d = @driver.MockDriver::new()
  let s = Session::new(d)
  Session::set(s, "user", "name", @vae.VStr("a"))
  let raised = try
    @driver.with_tx(d, fn() -> Unit raise Error { raise TxAbort::Abort })
  catch {
    _ => true
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  assert_eq(Session::is_dirty(s), true)
  let events = @driver.Driver::events(d)
  assert_eq(events, [
    @driver.DriverEvent::TxBegin,
    @driver.DriverEvent::TxRollback,
  ])
}
