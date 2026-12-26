/// WI27 原型：契约验收测试（W-1～W-4 + WI11 结论可执行化 + 注入防护），对应 plan Phase 2 清单 ①～⑥。

///|
/// 构造典型查询的辅助：解析并断言零错误
fn parse_ok(src : String) -> Select raise Error {
  let out = parse(src)
  assert_eq(out.errors, [])
  match out.ast {
    Some(s) => s
    None => fail("expected AST")
  }
}

///|
fn count_qmarks(sql : String) -> Int32 {
  let mut qmarks = 0
  for i in 0..<sql.length() {
    match sql.get_char(i) {
      Some('?') => qmarks = qmarks + 1
      _ => ()
    }
  }
  qmarks
}

///|
/// ① W-1：典型查询（WHERE and/or + IN + IS NULL + LIKE + ORDER BY + LIMIT/OFFSET）
/// 解析后 SqlDesc 文本与绑定值分离——值永不出现在 sql 字符串（INV-S6）
test "W-1 典型查询解析与 SqlDesc 文本/值分离" {
  let sel = parse_ok(
    "SELECT name, age FROM User WHERE (status = 1 AND age > 18) OR dept_id IN (10, 20, 30) AND note IS NULL AND name LIKE 'A%' ORDER BY age DESC, name LIMIT 10 OFFSET 20",
  )
  assert_eq(sel.distinct, false)
  assert_eq(sel.entity, "User")
  assert_eq(sel.columns, ["name", "age"])
  match sel.where_cond {
    Some(_) => ()
    None => fail("expected where")
  }
  assert_eq(sel.order_by, [
    OrderItem::{ col: "age", desc: true, },
    OrderItem::{ col: "name", desc: false, },
  ])
  assert_eq(sel.limit, Some(Limit::{ limit: 10, offset: 20, }))
  let desc = gen_sql(sel, MySql)
  // 文本/值分离：占位符计数 == 绑定值个数；字面量文本不出现在 SQL
  assert_eq(count_qmarks(desc.sql), desc.values.length())
  assert_eq(desc.sql.contains("'"), false)
  assert_eq(desc.sql.contains("18"), false)
  assert_eq(
    desc.sql,
    "SELECT `name`, `age` FROM `User` WHERE (`status` = ? AND `age` > ? OR `dept_id` IN (?, ?, ?) AND `note` IS NULL AND `name` LIKE ?) ORDER BY `age` DESC, `name` ASC LIMIT 10 OFFSET 20",
  )
  assert_eq(desc.values, [
    VInt(1L),
    VInt(18L),
    VInt(10L),
    VInt(20L),
    VInt(30L),
    VStr("A%"),
  ])
}

///|
/// ② W-2：同一 AST 经两方言生成两种分页尾缀（+ 标识符引用差异）
test "W-2 同一 AST 两方言分页尾缀分派" {
  let sel = parse_ok("SELECT id FROM Order LIMIT 5 OFFSET 25")
  let my = gen_sql(sel, MySql)
  let pg = gen_sql(sel, Postgres)
  assert_eq(my.sql.has_suffix("LIMIT 5 OFFSET 25"), true)
  assert_eq(pg.sql.has_suffix("OFFSET 25 ROWS FETCH FIRST 5 ROWS ONLY"), true)
  // 标识符引用差异至少一项：反引号 vs 双引号
  assert_eq(my.sql.contains("`Order`"), true)
  assert_eq(pg.sql.contains("\"Order\""), true)
  assert_eq(pg.sql.contains("`Order`"), false)
  // 仅 LIMIT 无 OFFSET 时两方言各自的单边尾缀
  let only = parse_ok("SELECT id FROM Order LIMIT 5")
  assert_eq(gen_sql(only, MySql).sql.has_suffix("LIMIT 5"), true)
  assert_eq(
    gen_sql(only, Postgres).sql.has_suffix("FETCH FIRST 5 ROWS ONLY"),
    true,
  )
}

///|
/// ③ W-3：mock Driver 收到 SqlDesc；AST→SqlDesc 往返确定；with_tx 作用域内执行序列
/// begin→executes→commit 由 mock Driver 记录
test "W-3 mock Driver 执行序列与 SqlDesc 确定性" {
  let sel = parse_ok("SELECT name FROM User WHERE id = 7 LIMIT 1")
  // 往返确定：同一 AST → 同一方言两次生成结果相等
  assert_eq(gen_sql(sel, Postgres), gen_sql(sel, Postgres))
  let d1 = gen_sql(sel, Postgres)
  let d2 = gen_sql(sel, Postgres)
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
    Exec(desc) => assert_eq(desc.values, [VInt(7L)])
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
/// ③ W-3 补充：body 失败 → rollback 序列（事务语义反例）
test "W-3 body 失败记录 rollback" {
  let d = MockDriver::new()
  let raised = try
    with_tx(d, fn() -> Unit raise Error {
      let _ = Driver::execute(d, SqlDesc::{ sql: "SELECT 1", values: [], })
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
/// ④ W-4：绑定值全部为 Value（含 VInt/VDec/VStr/VNull/VBool）
test "W-4 绑定值五类 Value 覆盖" {
  let sel = parse_ok(
    "SELECT id FROM T WHERE a = 42 AND b = 3.14 AND c = 'txt' AND d = NULL AND e = TRUE AND f = FALSE",
  )
  let desc = gen_sql(sel, MySql)
  assert_eq(desc.values, [
    VInt(42L),
    VDec(@vae.Dec::{ unscaled: 314L, scale: 2, }),
    VStr("txt"),
    VNull,
    VBool(true),
    VBool(false),
  ])
  assert_eq(count_qmarks(desc.sql), 6)
}

///|
/// ⑤ 错误路径：非法 token / 不完整表达式 / 未知函数三类可区分
test "⑤ 三类解析错误可区分" {
  let illegal = parse("SELECT # FROM x")
  assert_eq(illegal.errors[0].kind, IllegalToken)
  let incomplete = parse("SELECT name FROM x WHERE a =")
  assert_eq(incomplete.errors[0].kind, IncompleteExpr)
  let unknown_fn = parse("SELECT f(name) FROM x")
  assert_eq(unknown_fn.errors[0].kind, UnknownFunction)
}

///|
/// ⑤ RD 错误恢复一例：单条语法错误后解析继续收集并报告，仍产出部分 AST（INV-L4）
test "⑤ RD 错误恢复：单错后继续解析收集多错误" {
  let out = parse(
    "SELECT name, #, age FROM User WHERE broken = AND age > 1 AND dept IN ('x') ORDER BY age LIMIT 3",
  )
  // 至少两处错误被收集：非法 '#' + 不完整比较（= 后缺操作数）
  assert_eq(out.errors.length() >= 2, true)
  assert_eq(out.errors[0].kind, IllegalToken)
  // AST 仍产出：列清单与后续子句完整解析
  match out.ast {
    Some(sel) => {
      assert_eq(sel.entity, "User")
      assert_eq(sel.columns.contains("age"), true)
      assert_eq(sel.order_by.length(), 1)
      assert_eq(sel.limit, Some(Limit::{ limit: 3, offset: 0, }))
      match sel.where_cond {
        Some(c) =>
          match c {
            Cond::And(_, right) =>
              match right {
                Cond::In(Expr::Col(col), _) => assert_eq(col, "dept")
                _ => fail("expected dept condition")
              }
            _ => fail("expected And")
          }
        None => fail("expected where")
      }
    }
    None => fail("expected partial AST")
  }
}

///|
/// ⑥ 注入防护：字符串值含引号/分号，参数化后不破坏 SQL
test "⑥ 注入防护：恶意字面量走参数通道" {
  let sel = parse_ok(
    "SELECT id FROM User WHERE name = 'a''; DROP TABLE User; --'",
  )
  let desc = gen_sql(sel, MySql)
  // 值完整保留为绑定参数（含转义还原后的引号与分号）
  assert_eq(desc.values, [VStr("a'; DROP TABLE User; --")])
  // SQL 文本不含任何恶意片段，只有占位符
  assert_eq(desc.sql.contains("DROP"), false)
  assert_eq(desc.sql.contains(";"), false)
  assert_eq(desc.sql.contains("'"), false)
  assert_eq(desc.sql, "SELECT `id` FROM `User` WHERE `name` = ?")
}

///|
/// 补充：DISTINCT + OR 条件生成
test "补充：DISTINCT 与 OR 条件生成" {
  let sel = parse_ok("SELECT DISTINCT a, b FROM T WHERE x = 1 OR y = 2")
  assert_eq(sel.distinct, true)
  let desc = gen_sql(sel, Postgres)
  assert_eq(
    desc.sql,
    "SELECT DISTINCT \"a\", \"b\" FROM \"T\" WHERE (\"x\" = ? OR \"y\" = ?)",
  )
  assert_eq(desc.values, [VInt(1L), VInt(2L)])
}
