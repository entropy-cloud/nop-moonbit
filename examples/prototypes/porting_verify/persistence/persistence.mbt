/// porting_verify/persistence — 07-porting-difficulties/nop-platform/05-persistence-boundary.md §5
/// [V] 验证包：kernel 最小驱动面 + 实体状态机 + session flush/snapshot/with_tx（最小实现）。

///|
/// 绑定值：Value 的最小投影（正式表示见 03-value-and-numeric-model.md §4）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int64)
  VStr(String)
}

///|
/// 参数化 SQL 描述：文本只含 `?` 占位符（INV-S3）
#derive(Eq, Debug)
pub struct SqlDesc {
  sql : String
  values : Array[Value]
}

///|
#derive(Eq, Debug)
pub suberror DbError {
  Failed(msg~ : String)
}

///|
/// kernel 最小驱动面：JDBC 的 Connection+Statement+事务三步收窄于此
pub trait Driver {
  fn execute(Self, desc : SqlDesc) -> Unit raise Error
  fn begin(Self) -> Unit raise Error
  fn commit(Self) -> Unit raise Error
  fn rollback(Self) -> Unit raise Error
}

///|
/// 内存 mock driver：记录 execute 序列供测试断言；可指定某表 UPDATE 失败模拟驱动错误
pub struct MockDriver {
  log : Array[String]
  execs : Array[SqlDesc]
  mut fail_on_table : String
}

///|
pub fn MockDriver::new() -> MockDriver {
  { log: [], execs: [], fail_on_table: "", }
}

///|
impl Driver for MockDriver with fn execute(self, desc) {
  self.execs.push(desc)
  self.log.push("execute:\{desc.sql}")
  if self.fail_on_table != "" &&
    desc.sql.has_prefix("UPDATE \{self.fail_on_table}") {
    raise DbError::Failed(
      msg="mock driver failure on table \{self.fail_on_table}",
    )
  }
}

///|
impl Driver for MockDriver with fn begin(self) {
  self.log.push("begin")
}

///|
impl Driver for MockDriver with fn commit(self) {
  self.log.push("commit")
}

///|
impl Driver for MockDriver with fn rollback(self) {
  self.log.push("rollback")
}

///|
/// 实体状态机（= OrmEntityState 最小投影）
#derive(Eq, Debug)
pub(all) enum EntityState {
  New
  Managed
  Deleted
}

///|
pub struct Prop {
  name : String
  mut value : Value
}

///|
pub struct Entity {
  table : String
  id : Int64
  props : Array[Prop]
  mut state : EntityState
  mut dirty : Array[String]
}

///|
pub fn Entity::new(
  table : String,
  id : Int64,
  props~ : Array[(String, Value)],
) -> Entity {
  {
    table,
    id,
    props: props.map(fn(p) {
      let (name, value) = p
      { name, value, }
    }),
    state: New,
    dirty: [],
  }
}

///|
/// 修改属性：managed 态且值变化时登记脏（INV-S2 的登记端）；返回是否登记
pub fn Entity::set(self : Entity, name : String, value : Value) -> Bool {
  for prop in self.props {
    if prop.name == name {
      if prop.value == value {
        return false
      }
      prop.value = value
      if self.state is Managed {
        self.dirty.push(name)
        return true
      }
      return false
    }
  }
  false
}

///|
/// 显式 session：驱动经类型参数注入（工具链事实：trait 不能直接作字段类型）
pub struct Session[D] {
  driver : D
  mut entities : Array[Entity]
}

///|
pub fn[D] Session::new(driver : D) -> Session[D] {
  { driver, entities: [], }
}

///|
pub fn[D] Session::attach(self : Session[D], e : Entity) -> Unit {
  self.entities.push(e)
}

///|
/// flush：按 attach 顺序把脏实体转成参数化 SqlDesc 交给 driver；
/// 成功清脏（New→Managed、Deleted 出列）；失败保留脏（可重试）——INV-S2
pub fn[D : Driver] Session::flush(self : Session[D]) -> Unit raise Error {
  let kept : Array[Entity] = []
  for e in self.entities {
    match e.state {
      New => {
        let cols = ["id"]
        let values = [VInt(e.id)]
        for p in e.props {
          cols.push(p.name)
          values.push(p.value)
        }
        let desc : SqlDesc = {
          sql: "INSERT INTO \{e.table} (\{cols.join(", ")}) VALUES (\{cols.map(fn(_) { "?" }).join(", ")})",
          values,
        }
        self.driver.execute(desc)
        e.state = Managed
        e.dirty = []
        kept.push(e)
      }
      Managed =>
        if e.dirty.length() > 0 {
          let sets : Array[String] = e.dirty.map(fn(name) { "\{name} = ?" })
          let values : Array[Value] = []
          for name in e.dirty {
            for p in e.props {
              if p.name == name {
                values.push(p.value)
              }
            }
          }
          values.push(VInt(e.id))
          let desc : SqlDesc = {
            sql: "UPDATE \{e.table} SET \{sets.join(", ")} WHERE id = ?",
            values,
          }
          self.driver.execute(desc)
          e.dirty = []
          kept.push(e)
        } else {
          kept.push(e)
        }
      Deleted => {
        let desc : SqlDesc = {
          sql: "DELETE FROM \{e.table} WHERE id = ?",
          values: [VInt(e.id)],
        }
        self.driver.execute(desc)
        // Deleted 出列：不进 kept
      }
    }
  }
  self.entities = kept
}

///|
/// 快照/恢复（= IOrmSession.reset 的回滚语义面，INV-S5）
pub struct SessionSnapshot {
  entities : Array[Entity]
}

///|
pub fn[D] Session::snapshot(self : Session[D]) -> SessionSnapshot {
  let copy : Array[Entity] = self.entities.map(fn(e) {
    {
      table: e.table,
      id: e.id,
      props: e.props.map(fn(p) { { name: p.name, value: p.value, } }),
      state: e.state,
      dirty: e.dirty.copy(),
    }
  })
  { entities: copy, }
}

///|
pub fn[D] Session::restore(self : Session[D], snap : SessionSnapshot) -> Unit {
  // 原地恢复：与会话中现存实体按 (table, id) 配对后回写字段（对应 IOrmSession.reset
  // 的语义面——实体对象身份不变，只有值/状态回到快照点）
  let restored : Array[Entity] = []
  for se in snap.entities {
    let mut target : Entity? = None
    for e in self.entities {
      if e.id == se.id && e.table == se.table {
        target = Some(e)
      }
    }
    match target {
      Some(e) => {
        for p in e.props {
          for sp in se.props {
            if p.name == sp.name {
              p.value = sp.value
            }
          }
        }
        e.state = se.state
        e.dirty = se.dirty.copy()
        restored.push(e)
      }
      None => restored.push(se)
    }
  }
  self.entities = restored
}

///|
/// with_tx：镜像 WI9 withTx 骨架（INV-S1/S5）：
/// begin → 快照 → body → commit 前 flush → commit；异常 → 驱动 rollback（失败压制）→ 恢复快照 → raise
pub fn[D : Driver, T] with_tx(
  session : Session[D],
  body : () -> T raise Error,
) -> T raise Error {
  session.driver.begin()
  let snap = session.snapshot()
  let outcome : Result[T, Error] = Ok(body()) catch { e => Err(e) }
  match outcome {
    Ok(result) => {
      session.flush()
      session.driver.commit()
      result
    }
    Err(e) => {
      let _ = session.driver.rollback() catch { _ => () }
      session.restore(snap)
      raise e
    }
  }
}

///|
fn new_user_entity(id : Int64, name : String, city : String) -> Entity {
  Entity::new("user", id, props=[("name", VStr(name)), ("city", VStr(city))])
}

///|
test "INSERT 参数化描述逐字断言（值不进 SQL 文本）" {
  let d = MockDriver::new()
  let s = Session::new(d)
  s.attach(new_user_entity(1, "alice", "hz"))
  s.flush() catch {
    _ => fail("unexpected")
  }
  let desc = d.execs[0]
  assert_eq(desc.sql, "INSERT INTO user (id, name, city) VALUES (?, ?, ?)")
  assert_eq(desc.values, [VInt(1), VStr("alice"), VStr("hz")])
  assert_false(desc.sql.contains("alice"))
}

///|
test "UPDATE 仅脏属性进 SET 子句" {
  let d = MockDriver::new()
  let s = Session::new(d)
  let e = new_user_entity(2, "bob", "sh")
  s.attach(e)
  s.flush() catch {
    _ => fail("unexpected")
  }
  let changed = e.set("city", VStr("bj"))
  assert_true(changed)
  s.flush() catch {
    _ => fail("unexpected")
  }
  let desc = d.execs[1]
  assert_eq(desc.sql, "UPDATE user SET city = ? WHERE id = ?")
  assert_eq(desc.values, [VStr("bj"), VInt(2)])
}

///|
test "DELETE 参数化描述" {
  let d = MockDriver::new()
  let s = Session::new(d)
  let e = new_user_entity(3, "carol", "sz")
  s.attach(e)
  s.flush() catch {
    _ => fail("unexpected")
  }
  e.state = Deleted
  s.flush() catch {
    _ => fail("unexpected")
  }
  let desc = d.execs[1]
  assert_eq(desc.sql, "DELETE FROM user WHERE id = ?")
  assert_eq(desc.values, [VInt(3)])
  assert_eq(s.entities.length(), 0)
}

///|
test "flush 后脏集清空、二次 flush 空操作" {
  let d = MockDriver::new()
  let s = Session::new(d)
  let e = new_user_entity(4, "dan", "gz")
  s.attach(e)
  let _ = e.set("name", VStr("dan2"))
  s.flush() catch {
    _ => fail("unexpected")
  }
  assert_eq(e.dirty.length(), 0)
  let count = d.execs.length()
  s.flush() catch {
    _ => fail("unexpected")
  }
  assert_eq(d.execs.length(), count)
}

///|
test "未修改实体不产生 SQL" {
  let d = MockDriver::new()
  let s = Session::new(d)
  let e = new_user_entity(5, "erin", "cd")
  s.attach(e)
  s.flush() catch {
    _ => fail("unexpected")
  }
  let count = d.execs.length()
  let _ = e.set("city", VStr("cd")) // 值未变，不登记脏
  s.flush() catch {
    _ => fail("unexpected")
  }
  assert_eq(d.execs.length(), count)
}

///|
test "driver 失败后脏标记保留可重试" {
  let d = MockDriver::new()
  d.fail_on_table = "user"
  let s = Session::new(d)
  let e = new_user_entity(6, "frank", "wh")
  s.attach(e)
  s.flush() catch {
    _ => fail("unexpected")
  } // New→Managed
  let _ = e.set("name", VStr("frank2"))
  let outcome : Result[Unit, Error] = Ok(s.flush()) catch { err => Err(err) }
  assert_true(outcome is Err(_))
  assert_eq(e.dirty, ["name"]) // 失败保留脏（可重试）
  d.fail_on_table = ""
  s.flush() catch {
    _ => fail("unexpected")
  }
  assert_eq(e.dirty.length(), 0)
}

///|
test "with_tx 成功路径 begin→flush→commit 日志序" {
  let d = MockDriver::new()
  let s = Session::new(d)
  s.attach(new_user_entity(7, "grace", "nj"))
  let r = with_tx(s, fn() { "ok" })
  assert_eq(r, "ok")
  assert_eq(d.log, [
    "begin", "execute:INSERT INTO user (id, name, city) VALUES (?, ?, ?)", "commit",
  ])
}

///|
test "with_tx 业务异常 rollback + 属性值恢复 + 无部分写入" {
  let d = MockDriver::new()
  let s = Session::new(d)
  let e = new_user_entity(8, "henry", "hz")
  s.attach(e)
  s.flush() catch {
    _ => fail("unexpected")
  }
  let outcome : Result[String, Error] = Ok(
    with_tx(s, fn() raise Error {
      let _ = e.set("city", VStr("lost"))
      raise DbError::Failed(msg="biz failure")
    }),
  ) catch {
    err => Err(err)
  }
  assert_true(outcome is Err(_))
  // 属性值恢复到快照
  let city = match e.props[1].value {
    VStr(v) => v
    _ => ""
  }
  assert_eq(city, "hz")
  assert_eq(e.dirty.length(), 0)
  // 无部分写入：rollback 后没有新的 execute
  assert_false(d.log.contains("rollback:execute"))
  assert_eq(d.log[d.log.length() - 1], "rollback")
}

///|
test "rollback 恢复 New 态与删除标记" {
  let d = MockDriver::new()
  let s = Session::new(d)
  let fresh = new_user_entity(9, "ivy", "xm")
  let gone = new_user_entity(10, "jack", "cs")
  s.attach(fresh)
  s.attach(gone)
  s.flush() catch {
    _ => fail("unexpected")
  }
  let outcome : Result[Int32, Error] = Ok(
    with_tx(s, fn() raise Error {
      fresh.state = Deleted
      gone.state = New
      raise DbError::Failed(msg="restore case")
    }),
  ) catch {
    _err => Err(DbError::Failed(msg="captured"))
  }
  assert_true(outcome is Err(_))
  assert_true(fresh.state is Managed) // New 态不回退——快照取自 begin 时（已 flush 为 Managed）
  assert_true(gone.state is Managed)
  assert_eq(s.entities.length(), 2)
}

///|
test "rollback 恢复快照前的 New 态与删除标记（未 flush 场景）" {
  let d = MockDriver::new()
  let s = Session::new(d)
  let fresh = new_user_entity(11, "kate", "qy")
  s.attach(fresh) // 尚未 flush：快照里是 New
  let outcome : Result[Int32, Error] = Ok(
    with_tx(s, fn() raise Error {
      fresh.state = Deleted
      raise DbError::Failed(msg="new-state restore")
    }),
  ) catch {
    _err => Err(DbError::Failed(msg="captured"))
  }
  assert_true(outcome is Err(_))
  assert_true(fresh.state is New)
}
