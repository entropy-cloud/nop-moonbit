///|
/// 端到端测试 schema：order 示例（customerId 必填 + 前缀 pattern、amount 范围、
/// status 枚举、customer 嵌套对象 name 必填、type 条件必填 refundAccount）
fn order_schema() -> @schema.ObjectSchema {
  let fields : Array[@schema.FieldSchema] = [
    @schema.FieldSchema::of("customerId", [
      @rules.Required,
      @rules.PatternPrefix("^C"),
    ]),
    @schema.FieldSchema::of("amount", [@rules.Min(@value.VInt(0))]),
    @schema.FieldSchema::of("status", [
      @rules.EnumOf([@value.VStr("NEW"), @value.VStr("PAID")]),
    ]),
    @schema.FieldSchema::of("refundAccount", [
      @rules.When(
        fn(_, ctx) {
          match ctx.get("type") {
            Some(@value.VStr(s)) => s == "refund"
            _ => false
          }
        },
        @rules.Required,
      ),
    ]),
  ]
  let customer : @schema.ObjectSchema = @schema.ObjectSchema::of([
    @schema.FieldSchema::of("name", [@rules.Required, @rules.MinLen(2)]),
  ])
  @schema.ObjectSchema::of(fields).with_nested("customer", customer)
}

///|
/// 端到端 1：嵌套对象路径——嵌套缺失报 `customer.name` 点分路径错误。
test "端到端：嵌套对象路径（customer.name 点分路径）" {
  let c = @error.ValidationCollector::new()
  let obj : Map[String, @value.Value] = Map([
    ("customerId", @value.VStr("C001")),
    ("amount", @value.VInt(10)),
    ("status", @value.VStr("NEW")),
    ("type", @value.VStr("order")),
  ])
  @schema.validate_object(order_schema(), obj, prefix="", collector=c)
  // 嵌套缺失以空字段表承载：name 的 required 与 MinLen(2) 都在嵌套路径上报
  assert_eq(c.error_count(), 2)
  assert_eq(c.all_errors()[0].path, "customer.name")
  assert_eq(c.all_errors()[0].code, "required")
  assert_eq(c.all_errors()[1].path, "customer.name")
  assert_eq(c.all_errors()[1].code, "length")
}

///|
/// 端到端 2：collect-all 多错误——多字段失败一次收集 + 嵌套多字段全收。
test "端到端：collect-all 多错误一次收集" {
  let c = @error.ValidationCollector::new()
  let obj : Map[String, @value.Value] = Map([
    ("customerId", @value.VStr("X001")),
    ("amount", @value.VInt(-5)),
    ("status", @value.VStr("BAD")),
    ("type", @value.VStr("refund")),
  ])
  @schema.validate_object(order_schema(), obj, prefix="", collector=c)
  // customerId pattern + amount range + status enum + refundAccount 条件必填
  // + 嵌套缺失 customer.name required/length = 6
  assert_eq(c.error_count(), 6)
  let paths : Array[String] = []
  for e in c.all_errors() {
    paths.push(e.path)
  }
  assert_eq(paths[0], "customerId")
  assert_eq(c.all_errors()[0].code, "pattern")
  assert_eq(paths[1], "amount")
  assert_eq(c.all_errors()[1].code, "range")
  assert_eq(paths[2], "status")
  assert_eq(c.all_errors()[2].code, "enum")
  assert_eq(paths[3], "refundAccount")
  assert_eq(c.all_errors()[3].code, "required")
  assert_eq(paths[4], "customer.name")
  assert_eq(c.all_errors()[4].code, "required")
  assert_eq(paths[5], "customer.name")
  assert_eq(c.all_errors()[5].code, "length")
}

///|
/// 端到端 3：全绿面——合法对象零错误（条件必填条件不成立跳过）。
test "端到端：合法对象零错误" {
  let c = @error.ValidationCollector::new()
  let obj : Map[String, @value.Value] = Map([
    ("customerId", @value.VStr("C001")),
    ("amount", @value.VInt(10)),
    ("status", @value.VStr("PAID")),
    ("type", @value.VStr("order")),
    ("customer", @value.VMap(Map([("name", @value.VStr("Ann"))]))),
  ])
  @schema.validate_object(order_schema(), obj, prefix="", collector=c)
  assert_eq(c.error_count(), 0)
}

///|
/// 端到端 4：fail-fast——首错即经 nop-validate/error 桥接 raise，汇总可读回。
test "端到端：fail-fast 首错桥接 raise + 汇总转换读回" {
  let c = @error.ValidationCollector::new(fail_fast=true)
  let obj : Map[String, @value.Value] = Map([
    ("customerId", @value.VStr("X001")),
    ("amount", @value.VInt(-5)),
    ("status", @value.VStr("BAD")),
    ("type", @value.VStr("order")),
  ])
  let raised : Bool = try {
    @schema.validate_object(order_schema(), obj, prefix="", collector=c)
    false
  } catch {
    _ => true
  }
  assert_eq(raised, true)
  assert_eq(c.error_count(), 1)
  let ctx = c.to_err_ctx(loc={ path: "api", line: 1, col: 1, }, seq=5)
  assert_eq(ctx.params.get("count"), Some(@value.VInt(1)))
  assert_eq(ctx.params.get("firstCode"), Some(@value.VStr("pattern")))
}

///|
/// 端到端 5：条件必填正反例——type=refund 触发 refundAccount 必填（数据化 when）。
test "端到端：条件必填（when 数据化触发）正反例" {
  // 正例：type=refund + refundAccount 有值 → 该字段过
  let ok_c = @error.ValidationCollector::new()
  let ok_obj : Map[String, @value.Value] = Map([
    ("customerId", @value.VStr("C001")),
    ("amount", @value.VInt(10)),
    ("status", @value.VStr("NEW")),
    ("type", @value.VStr("refund")),
    ("refundAccount", @value.VStr("ACC-1")),
    ("customer", @value.VMap(Map([("name", @value.VStr("Ann"))]))),
  ])
  @schema.validate_object(order_schema(), ok_obj, prefix="", collector=ok_c)
  assert_eq(ok_c.error_count(), 0)
  // 反例：type=refund + 缺 refundAccount → 条件必填错误
  let bad_c = @error.ValidationCollector::new()
  let bad_obj : Map[String, @value.Value] = Map([
    ("customerId", @value.VStr("C001")),
    ("amount", @value.VInt(10)),
    ("status", @value.VStr("NEW")),
    ("type", @value.VStr("refund")),
    ("customer", @value.VMap(Map([("name", @value.VStr("Ann"))]))),
  ])
  @schema.validate_object(order_schema(), bad_obj, prefix="", collector=bad_c)
  assert_eq(bad_c.error_count(), 1)
  assert_eq(bad_c.all_errors()[0].path, "refundAccount")
  assert_eq(bad_c.all_errors()[0].code, "required")
}

///|
/// 端到端 6：validate_root 门面——VMap 根执行 + 非 VMap 根空表承载（顶层 required
/// 报缺失）。
test "端到端：validate_root VMap 根 + 非 VMap 根降级" {
  let c = @error.ValidationCollector::new()
  let root : @value.Value = @value.VMap(
    Map([
      ("customerId", @value.VStr("C001")),
      ("amount", @value.VInt(1)),
      ("status", @value.VStr("NEW")),
      ("type", @value.VStr("order")),
      ("customer", @value.VMap(Map([("name", @value.VStr("Bo"))]))),
    ]),
  )
  @schema.validate_root(order_schema(), root, collector=c)
  assert_eq(c.error_count(), 0)
  // 非对象根 → 顶层 required 在顶层路径报缺失
  let c2 = @error.ValidationCollector::new()
  @schema.validate_root(order_schema(), @value.VStr("nope"), collector=c2)
  assert_eq(c2.error_count() >= 2, true)
  assert_eq(c2.all_errors()[0].path, "customerId")
}

///|
/// schema 模型面：with_nested 不可变挂载（原 schema 不变）+ join_path。
test "schema 模型：with_nested 不可变 + join_path 拼接" {
  let base = @schema.ObjectSchema::of([
    @schema.FieldSchema::of("a", [@rules.Required]),
  ])
  let child = @schema.ObjectSchema::of([])
  let mounted = base.with_nested("child", child)
  let base_absent = match base.nested.get("child") {
    Some(_) => false
    None => true
  }
  assert_eq(base_absent, true)
  let has_child = match mounted.nested.get("child") {
    Some(_) => true
    None => false
  }
  assert_eq(has_child, true)
  assert_eq(@schema.join_path("", "top"), "top")
  assert_eq(@schema.join_path("order", "id"), "order.id")
}

///|
/// 端到端 7：嵌套内多字段 collect-all（customer 嵌套对象 name+code 双错，
/// 路径逐段拼接）。
test "端到端：嵌套内多字段 collect-all + 点分路径" {
  let fields : Array[@schema.FieldSchema] = [
    @schema.FieldSchema::of("id", [@rules.Required]),
  ]
  let child = @schema.ObjectSchema::of([
    @schema.FieldSchema::of("name", [@rules.Required]),
    @schema.FieldSchema::of("code", [@rules.MinLen(3)]),
  ])
  let schema = @schema.ObjectSchema::of(fields).with_nested("customer", child)
  let c = @error.ValidationCollector::new()
  let obj : Map[String, @value.Value] = Map([
    ("id", @value.VStr("1")),
    ("customer", @value.VMap(Map([("code", @value.VStr("ab"))]))),
  ])
  @schema.validate_object(schema, obj, prefix="", collector=c)
  assert_eq(c.error_count(), 2)
  assert_eq(c.all_errors()[0].path, "customer.name")
  assert_eq(c.all_errors()[1].path, "customer.code")
  assert_eq(c.all_errors()[1].code, "length")
}
