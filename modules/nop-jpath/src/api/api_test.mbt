// api 包测试：@api.compile/@api.execute/@api.query 端到端 + 错误面映射 + JsonAccessor 读面 +
// 写面降级 + 严格访问错误。

///|
/// Map 字面量构建 helper（`{ "k": v, ... }` 语法包装，保插入序测试断言）。
fn m(entries : Array[(String, @value.Value)]) -> @value.Value {
  let map : Map[String, @value.Value] = Map([], capacity=16)
  for e in entries {
    map.set(e.0, e.1)
  }
  @value.VMap(map)
}

///|
let root : @value.Value = m([
  (
    "store",
    m([
      ("name", @value.VStr("main")),
      (
        "books",
        @value.VList([
          m([
            ("title", @value.VStr("alpha")),
            ("price", @value.VInt(10)),
            ("isbn", @value.VStr("978-1")),
          ]),
          m([
            ("title", @value.VStr("beta")),
            ("price", @value.VInt(25)),
            ("isbn", @value.VStr("978-2")),
          ]),
          m([
            ("title", @value.VStr("gamma")),
            ("price", @value.VInt(10)),
            ("isbn", @value.VStr("978-3")),
          ]),
        ]),
      ),
    ]),
  ),
])

///|
fn syntax_pos(expr : String) -> Int32? {
  try {
    let _ = @api.compile(expr)
    None
  } catch {
    @exec.JPathError::Syntax(_, pos) => Some(pos)
    _ => None
  }
}

///|
fn unsupported(expr : String) -> Bool {
  try {
    let _ = @api.compile(expr)
    false
  } catch {
    @exec.JPathError::UnsupportedFeature(_) => true
    _ => false
  }
}

///|
test "INV-J8 @api.compile → @api.execute：编译产物可复用于多 root（无缓存——绑定约束⑤）" {
  let cp = @api.compile("$.store.name")
  assert_eq(cp.expr, "$.store.name")
  // 融合：store.name → FusedProperty
  assert_eq(cp.segments.length(), 2)
  assert_eq(@api.execute(cp, root), [@value.VStr("main")])
  // 复用于另一棵树
  let other : @value.Value = m([("store", m([("name", @value.VStr("branch"))]))])
  assert_eq(@api.execute(cp, other), [@value.VStr("branch")])
  assert_eq(@api.execute(cp, m([])), [])
}

///|
test "INV-J8 @api.query 一步式端到端（嵌套对象/数组/下标/切片/通配/深扫/谓词组合）" {
  assert_eq(@api.query("$.store.name", root), [@value.VStr("main")])
  assert_eq(@api.query("$.store.books[1].title", root), [@value.VStr("beta")])
  assert_eq(@api.query("$.store.books[-1].title", root), [@value.VStr("gamma")])
  assert_eq(@api.query("$.store.books[0:2].title", root), [
    @value.VStr("alpha"),
    @value.VStr("beta"),
  ])
  assert_eq(@api.query("$.store.books[*].price", root), [
    @value.VInt(10),
    @value.VInt(25),
    @value.VInt(10),
  ])
  assert_eq(@api.query("$.store.books[?(@.price == 10)].title", root), [
    @value.VStr("alpha"),
    @value.VStr("gamma"),
  ])
  assert_eq(
    @api.query("$.store.books[?(@.price >= 25 && @.title =~ '^be')].isbn", root),
    [@value.VStr("978-2")],
  )
  assert_eq(@api.query("$..isbn", root).length(), 3)
  assert_eq(@api.query("$..[*]", root).length() > 3, true)
}

///|
test "INV-J8 @api.eval_one / @api.eval_raw：上游 evalOne / @api.execute 本体面" {
  let cp = @api.compile("$.store.books[*].title")
  // @api.eval_one：列表取首元素（上游 evalOne 实态）
  assert_eq(@api.eval_one(cp, root), Some(@value.VStr("alpha")))
  // @api.eval_raw：@api.execute 本体面——列表结果保留为 VList
  match @api.eval_raw(cp, root) {
    Some(@value.VList(items)) => assert_eq(items.length(), 3)
    _ => abort("expected VList result from @api.eval_raw")
  }
  // 链 null → None
  assert_eq(@api.eval_one(@api.compile("$.missing.x"), root), None)
  assert_eq(@api.eval_raw(@api.compile("$.missing.x"), root), None)
  // 单值直通
  assert_eq(
    @api.eval_raw(@api.compile("$.store.name"), root),
    Some(@value.VStr("main")),
  )
}

///|
test "INV-J8 错误面：Syntax 带位置（PSyntax 映射）" {
  // 缺 $ → 位置 0
  assert_eq(syntax_pos("a.b"), Some(0))
  // 缺 ] → expect(']') 失败位置 6
  assert_eq(syntax_pos("$.['x'"), Some(6))
  // @api.query 传播 Syntax
  let via_query = try {
    let _ = @api.query("nope", root)
    false
  } catch {
    @exec.JPathError::Syntax(_, _) => true
    _ => false
  }
  assert_true(via_query)
  assert_eq(syntax_ok("$.a"), true)
}

///|
fn syntax_ok(expr : String) -> Bool {
  syntax_pos(expr) |> is_empty
}

///|
fn is_empty(x : Int32?) -> Bool {
  match x {
    None => true
    Some(_) => false
  }
}

///|
test "INV-J8 错误面：UnsupportedFeature（bool/null 过滤值 + regex 元字符降级）" {
  assert_true(unsupported("$[?(@.x == true)]"))
  assert_true(unsupported("$[?(@.x == null)]"))
  assert_true(unsupported("$[?(@.s =~ 'a|b')]"))
  assert_false(unsupported("$[?(@.s =~ '^ab')]"))
  assert_false(unsupported("$[?(@.x = 1)]"))
}

///|
test "INV-J9 JsonAccessor 读面：@api.ValueAccessor 对齐 NopJsonAccessor 分派" {
  let a = @api.ValueAccessor::new()
  assert_true(@api.JsonAccessor::is_map(a, root))
  assert_false(@api.JsonAccessor::is_array(a, root))
  let store = @api.JsonAccessor::get_property(a, root, "store").unwrap()
  assert_true(@api.JsonAccessor::is_map(a, store))
  let arr = @api.JsonAccessor::get_property(a, store, "books").unwrap()
  assert_true(@api.JsonAccessor::is_array(a, arr))
  assert_eq(@api.JsonAccessor::size_of(a, arr), 3)
  assert_eq(
    @api.JsonAccessor::get_array_item(a, arr, 0),
    @api.JsonAccessor::get_array_item(a, arr, 0),
  )
  assert_eq(@api.JsonAccessor::get_array_item(a, arr, 9), None)
  assert_eq(@api.JsonAccessor::get_array_item(a, @value.VInt(1), 0), None)
  assert_eq(@api.JsonAccessor::size_of(a, @value.VStr("x")), 0)
  // 缺属性 / VNull 属性 → None（Java null 域映射）
  assert_eq(@api.JsonAccessor::get_property(a, root, "nope"), None)
  assert_eq(
    @api.JsonAccessor::get_property(a, m([("x", @value.VNull)]), "x"),
    None,
  )
  assert_false(
    @api.JsonAccessor::has_property(a, m([("x", @value.VNull)]), "x"),
  )
  assert_true(@api.JsonAccessor::has_property(a, root, "store"))
  // 属性名插入序 + 类型名
  assert_eq(
    @api.JsonAccessor::property_names(
      a,
      m([("b", @value.VInt(2)), ("a", @value.VInt(1))]),
    ),
    ["b", "a"],
  )
  assert_eq(@api.JsonAccessor::get_type_name(a, @value.VStr("s")), "string")
  assert_eq(@api.JsonAccessor::get_type_name(a, @value.VNull), "null")
  assert_eq(@api.value_type_name(@value.VList([])), "array")
  assert_eq(@api.value_type_name(m([])), "object")
}

///|
test "INV-J9 JsonAccessor 写面 = 显式降级（UnsupportedFeature）" {
  let a = @api.ValueAccessor::new()
  let target = m([("x", @value.VInt(1))])
  let degraded = try {
    @api.JsonAccessor::set_property(a, target, "y", @value.VInt(2))
    false
  } catch {
    @exec.JPathError::UnsupportedFeature(msg) => msg.contains("degraded")
    _ => false
  }
  assert_true(degraded)
  let arr = @value.VList([@value.VInt(1)])
  let degraded2 = try {
    @api.JsonAccessor::set_array_item(a, arr, 0, @value.VInt(9))
    false
  } catch {
    @exec.JPathError::UnsupportedFeature(_) => true
    _ => false
  }
  assert_true(degraded2)
  // 原树未被写入
  assert_eq(target, m([("x", @value.VInt(1))]))
}

///|
test "INV-J9 严格访问错误面：TypeMismatch（NopJqErrors 重指向）" {
  let e1 = try {
    @api.require_array(@value.VInt(1)) |> ignore
    "none"
  } catch {
    @exec.JPathError::TypeMismatch(msg) => msg
    _ => "other"
  }
  assert_eq(e1, "expected array but got int")
  let e2 = try {
    @api.require_object(@value.VStr("s")) |> ignore
    "none"
  } catch {
    @exec.JPathError::TypeMismatch(msg) => msg
    _ => "other"
  }
  assert_eq(e2, "expected object but got string")
  let e3 = try {
    @api.item_at(@value.VList([@value.VInt(1)]), 5) |> ignore
    "none"
  } catch {
    @exec.JPathError::TypeMismatch(msg) => msg
    _ => "other"
  }
  assert_eq(e3, "array index out of bounds: 5")
  assert_eq(
    @api.item_at(@value.VList([@value.VStr("ok")]), 0),
    @value.VStr("ok"),
  )
}
