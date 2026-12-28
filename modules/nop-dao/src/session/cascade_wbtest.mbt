/// cascade 测试矩阵（WI3 DELTA ③④⑤）：version 冲突投影（INV-CA1）、级联保存
/// 派发序（INV-CA2）、级联删除派发序 + 非 cascade 关系零派生 + gone 跳过
/// （INV-CA3）、孤儿仅 is_orphan 派生（INV-CA4）、dirty diff 最小更新集 +
/// update_with_baseline no-op 消除（INV-CA5/CA6）+ flush UPDATE 仅变更列。
/// 测试驱动为本包本地 priv struct 显式 `impl CascadeGraph`（跨包 trait
/// pub(open) 实现，wbtest 先例族同 session_wbtest.mbt）。

///|
/// 内存级联图：关系表按实体注册（声明序）+ 装载子元素/孤儿/gone/transient 表
priv struct MemGraph {
  rels : Map[String, Array[CascadeRelation]]
  one_refs : Map[String, CascadeNode]
  many_children : Map[String, Array[CascadeNode]]
  mut gone_set : Array[CascadeNode]
  mut transient_set : Array[CascadeNode]
  mut orphans : Array[CascadeNode]
  unrefed : Array[CascadeNode]
}

///|
fn mem_graph() -> MemGraph {
  {
    rels: Map([]),
    one_refs: Map([]),
    many_children: Map([]),
    gone_set: [],
    transient_set: [],
    orphans: [],
    unrefed: [],
  }
}

///|
fn node(table : String, id : String) -> CascadeNode {
  { table, id, }
}

///|
fn is_in(set : Array[CascadeNode], n : CascadeNode) -> Bool {
  for x in set {
    if x == n {
      return true
    }
  }
  false
}

///|
impl CascadeGraph for MemGraph with fn relations(self, table) -> Array[
  CascadeRelation,
] raise Error {
  match self.rels.get(table) {
    Some(r) => r
    None => []
  }
}

///|
impl CascadeGraph for MemGraph with fn to_one_ref(self, table, id, rel) -> CascadeNode? raise Error {
  let _ = (table, id)
  match self.one_refs.get(rel) {
    Some(n) => if is_in(self.unrefed, n) { None } else { Some(n) }
    None => None
  }
}

///|
impl CascadeGraph for MemGraph with fn to_many_children(self, table, id, rel) -> Array[
  CascadeNode,
] raise Error {
  let _ = (table, id)
  match self.many_children.get(rel) {
    Some(c) => c
    None => []
  }
}

///|
impl CascadeGraph for MemGraph with fn is_gone(self, table, id) -> Bool raise Error {
  is_in(self.gone_set, node(table, id))
}

///|
impl CascadeGraph for MemGraph with fn is_transient(self, table, id) -> Bool raise Error {
  is_in(self.transient_set, node(table, id))
}

///|
impl CascadeGraph for MemGraph with fn is_orphan(
  self,
  parent_table,
  rel,
  child_id,
) -> Bool raise Error {
  let _ = parent_table
  is_in(self.orphans, node(rel, child_id))
}

///|
/// SessionError 捕获助手（typed raise 定型 catch，session 包先例同族）
fn catch_se(f : () -> Unit raise SessionError) -> SessionError? {
  let captured : Array[SessionError] = []
  try f() catch {
    e => captured.push(e)
  } noraise {
    _ => ()
  }
  match captured {
    [] => None
    [e, ..] => Some(e)
  }
}

///|
test "version 冲突投影：不等抛 EVersionChanged 逐参对应，相等/同值不抛（INV-CA1）" {
  let err = catch_se(fn() -> Unit raise SessionError {
    check_version("User", "1", 3L, 4L)
  })
  assert_eq(err, Some(SessionError::EVersionChanged("User", "1", 3L, 4L)))
  // 相等版本不抛
  assert_eq(
    catch_se(fn() -> Unit raise SessionError {
      check_version("User", "1", 3L, 3L)
    }),
    None,
  )
}

///|
test "级联保存派发序：owner 先行 + 关系声明序 + 仅 transient 派生（INV-CA2）" {
  let g = mem_graph()
  g.rels["user"] = [
    {
      name: "orders",
      to_many: true,
      cascade_delete: false,
      auto_cascade_delete: false,
    },
    {
      name: "profile",
      to_many: false,
      cascade_delete: false,
      auto_cascade_delete: false,
    },
  ]
  let o1 = node("order", "o1")
  let o2 = node("order", "o2")
  let prof = node("profile", "p1")
  g.many_children["orders"] = [o1, o2]
  g.one_refs["profile"] = prof
  // o1 transient 新建；o2 已持久化（不派生）；profile 已装载（不 transient 不派生）
  g.transient_set = [o1]
  let ops = cascade_save_order(g, node("user", "u1"))
  assert_eq(ops, [
    { kind: SaveOp, node: node("user", "u1"), },
    { kind: SaveOp, node: o1, },
  ])
}

///|
test "级联删除派发序：cascade 子元素先删、owner 最后、非级联零派生、gone 跳过（INV-CA3）" {
  let g = mem_graph()
  g.rels["user"] = [
    {
      name: "logs",
      to_many: true,
      cascade_delete: false,
      auto_cascade_delete: false,
    },
    {
      name: "orders",
      to_many: true,
      cascade_delete: true,
      auto_cascade_delete: false,
    },
  ]
  let o1 = node("order", "o1")
  let o2 = node("order", "o2")
  let log1 = node("log", "l1")
  g.many_children["orders"] = [o1, o2]
  g.many_children["logs"] = [log1]
  g.gone_set = [o2]
  let ops = cascade_delete_order(g, node("user", "u1"))
  // o2 gone 跳过；logs 非 cascade_delete 零派生；owner 最后一位 = 调用方删除意图
  assert_eq(ops, [
    { kind: DeleteOp, node: o1, },
    { kind: DeleteOp, node: node("user", "u1"), },
  ])
}

///|
test "to-one cascade-delete：ref 未装载（None）不递归；已装载非 gone 先删（INV-CA3）" {
  let g = mem_graph()
  g.rels["order"] = [
    {
      name: "detail",
      to_many: false,
      cascade_delete: true,
      auto_cascade_delete: true,
    },
  ]
  // 未装载 ref：None → 不入派发序（waitDeletes 入队位 = 宿主队列域）
  let ops0 = cascade_delete_order(g, node("order", "o1"))
  assert_eq(ops0, [{ kind: DeleteOp, node: node("order", "o1"), }])
  // 已装载 ref：先删 ref 后删 owner
  let d1 = node("detail", "d1")
  g.one_refs["detail"] = d1
  let ops1 = cascade_delete_order(g, node("order", "o1"))
  assert_eq(ops1, [
    { kind: DeleteOp, node: d1, },
    { kind: DeleteOp, node: node("order", "o1"), },
  ])
}

///|
test "孤儿处理：仅 is_orphan 成立的被移除子元素派生 DeleteOp（INV-CA4）" {
  let g = mem_graph()
  g.orphans = [node("orders", "c1")]
  let ops = delete_orphans(g, node("user", "u1"), "orders", [
    node("order", "c1"),
    node("order", "c2"),
  ])
  assert_eq(ops, [{ kind: DeleteOp, node: node("order", "c1"), }])
}

///|
test "dirty diff 最小更新集：仅值不同字段 + baseline 缺席算变更（INV-CA5）" {
  let baseline = [
    ("name", @vae.VStr("a")),
    ("age", @vae.VInt(1L)),
    ("status", @vae.VStr("on")),
  ]
  let current = [
    ("name", @vae.VStr("a")),
    ("age", @vae.VInt(2L)),
    ("extra", @vae.VStr("new")),
  ]
  assert_eq(diff_fields(baseline, current), [
    ("age", @vae.VInt(2L)),
    ("extra", @vae.VStr("new")),
  ])
}

///|
test "update_with_baseline：无变更零脏登记；有变更仅登记变更列且 flush UPDATE 仅含变更列（INV-CA6）" {
  let drv = @driver.MockDriver::new()
  let s = Session::new(drv)
  let baseline = [("name", @vae.VStr("a")), ("age", @vae.VInt(1L))]
  // 全等：no-op，零脏
  assert_eq(
    Session::update_with_baseline(s, "t_user", baseline, baseline),
    false,
  )
  assert_eq(Session::is_dirty(s), false)
  // 变更 age：仅登记变更列
  assert_eq(
    Session::update_with_baseline(s, "t_user", baseline, [
      ("name", @vae.VStr("a")),
      ("age", @vae.VInt(5L)),
    ]),
    true,
  )
  assert_eq(Session::is_dirty(s), true)
  assert_true(
    try {
      Session::flush(s)
      true
    } catch {
      _ => false
    } noraise {
      _ => true
    },
  )
  let evs = @driver.Driver::events(drv)
  let mut update_sql = ""
  for e in evs {
    match e {
      @driver.DriverEvent::Exec(desc) =>
        if desc.sql.contains("UPDATE") {
          update_sql = desc.sql
        }
      _ => ()
    }
  }
  assert_true(update_sql.contains("age"))
  assert_true(!update_sql.contains("name"))
}
