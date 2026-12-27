///|
/// fail-fast add_error 包装：单表达式 try 体使用（测试文件顶层 fn）
fn add_and_unit(
  c : @error.ValidationCollector,
  e : @error.ValidationError,
) -> Unit raise @error.ValidateError {
  c.add_error(e)
}

///|
/// raise_if_any 包装：单表达式 try 体使用
fn raise_any(
  c : @error.ValidationCollector,
  path~ : String,
  line~ : Int32,
  col~ : Int32,
  seq~ : Int32,
) -> Unit raise @error.ValidateError {
  c.raise_if_any(loc={ path, line, col, }, seq~)
}

///|
/// INV-V1/V2 证据草图向量：validate_order 一次 collect 两条结构化错误
/// （Evidence §4 "collects all errors" 用例逐字随迁）。
test "collects all errors（Evidence §4 草图向量）" {
  let errors : Array[@error.ValidationError] = []
  @error.validate_order({ customer_id: None, total_amount: -1.0, }, errors~)
  assert_eq(errors.length(), 2)
  assert_eq(errors[0].code, "required")
  assert_eq(errors[0].path, "order.customerId")
  assert_eq(errors[0].message, "missing value at order.customerId")
  assert_eq(errors[1].code, "negative-total")
  assert_eq(errors[1].path, "order.totalAmount")
  assert_eq(errors[1].message, "total must be >= 0")
}

///|
/// INV-V1：结构化错误非字符串；全绿路径零错误。
test "Evidence 草图正例零错误 + 错误字段结构化可判" {
  let errors : Array[@error.ValidationError] = []
  @error.validate_order(
    { customer_id: Some("c1"), total_amount: 9.5, },
    errors~,
  )
  assert_eq(errors.length(), 0)
  // 结构化面：code/message/path 三字段独立可判（非字符串拼接）
  let e : @error.ValidationError = { code: "x", message: "m", path: "a.b", }
  let expected : @error.ValidationError = {
    code: "x",
    message: "m",
    path: "a.b",
  }
  assert_eq(e.code, "x")
  assert_eq(e.path, "a.b")
  assert_eq(e, expected)
}

///|
/// INV-V2：collect-all 缺省模式——两条错误都收集，不 raise。
test "collector collect-all 缺省：多错误全收集不 raise" {
  let c = @error.ValidationCollector::new()
  assert_eq(c.is_fail_fast(), false)
  c.add_error({ code: "a", message: "m1", path: "p1", })
  c.add_error({ code: "b", message: "m2", path: "p2", })
  assert_eq(c.error_count(), 2)
  assert_eq(c.has_errors(), true)
  assert_eq(c.all_errors()[1].code, "b")
}

///|
/// INV-V2：fail_fast 显式模式——首个错误即经桥接 raise，错误数据可读回。
test "collector fail_fast：首错即经桥接 raise + 结构化读回" {
  let c = @error.ValidationCollector::new(fail_fast=true)
  assert_eq(c.is_fail_fast(), true)
  let first_code : String = try {
    add_and_unit(c, { code: "required", message: "missing", path: "a.b", })
    ""
  } catch {
    @error.ValidateError::Failed(ctx~) => {
      assert_eq(ctx.code, @error.VALIDATE_FAIL_FAST_CODE)
      assert_eq(ctx.status, -1)
      match ctx.params.get("code") {
        Some(@value.VStr(s)) => s
        _ => ""
      }
    }
  }
  // 首错 code 经桥接 params 读回
  assert_eq(first_code, "required")
  let bad : @error.ValidationError = {
    code: "range",
    message: "bad",
    path: "n",
  }
  let fe : @error.ValidationError? = try {
    add_and_unit(c, bad)
    None
  } catch {
    err => @error.ValidateError::first_error(err)
  }
  assert_eq(fe, Some(bad))
}

///|
/// INV-V2：collect-all 显式检查点 raise_if_any——无错误静默、有错误汇总 raise。
test "raise_if_any 检查点：无错误静默 / 有错误经 to_err_ctx 汇总 raise" {
  let clean = @error.ValidationCollector::new()
  try {
    raise_any(clean, path="svc.mbt", line=1, col=1, seq=3)
    assert_eq(clean.error_count(), 0)
  } catch {
    _ => fail("expected silent")
  }
  let c = @error.ValidationCollector::new()
  c.add_error({ code: "a", message: "m1", path: "p1", })
  c.add_error({ code: "b", message: "m2", path: "p2", })
  let caught : @error.ValidateErrCtx? = try {
    raise_any(c, path="svc.mbt", line=7, col=2, seq=9)
    None
  } catch {
    @error.ValidateError::Failed(ctx~) => Some(ctx)
  }
  let ctx = match caught {
    Some(ctx) => ctx
    None => fail("expected raise")
  }
  assert_eq(ctx.code, @error.VALIDATE_COLLECT_CODE)
  assert_eq(ctx.seq, 9)
  assert_eq(ctx.loc.path, "svc.mbt")
  assert_eq(ctx.params.get("count"), Some(@value.VInt(2)))
  assert_eq(ctx.params.get("firstCode"), Some(@value.VStr("a")))
  assert_eq(ctx.params.get("firstPath"), Some(@value.VStr("p1")))
  let first : @error.ValidationError = { code: "a", message: "m1", path: "p1", }
  assert_eq(
    @error.ValidateError::first_error(@error.ValidateError::Failed(ctx~)),
    Some(first),
  )
}

///|
/// 桥接互通：ValidateError 宽化为 nop-core Error 域后可统一捕获/分类
/// （suberror raise 域一致的桥接面；ErrCtx 同形降级声明见 error.mbt 头注）。
test "桥接互通：宽化 Error 域捕获 + classify 归 Other + to_err_ctx 转换 API" {
  let c = @error.ValidationCollector::new(fail_fast=true)
  let bad : @error.ValidationError = { code: "a", message: "m", path: "p", }
  let kind : @core_error.ErrorKind? = try {
    add_and_unit(c, bad)
    None
  } catch {
    err => {
      // 宽化：与 nop-core 域错误同一 raise 域，classify 可判定（归 Other 域降级）
      let is_other = match @core_error.classify(err) {
        @core_error.ErrorKind::Other => true
        _ => false
      }
      assert_eq(is_other, true)
      assert_eq(@core_error.get_code(err), None)
      Some(@core_error.classify(err))
    }
  }
  let kind_other = match kind {
    Some(@core_error.ErrorKind::Other) => true
    _ => false
  }
  assert_eq(kind_other, true)
  // classify_widened 桥接读回面（本包 API 对宽化域的统一分类）
  let widened : Error = try {
    add_and_unit(c, bad)
    abort("unreachable")
  } catch {
    err => err
  }
  let widened_other = match @error.classify_widened(widened) {
    @core_error.ErrorKind::Other => true
    _ => false
  }
  assert_eq(widened_other, true)
  // to_err_ctx 转换 API：collector 汇总 → ErrCtx 同形面
  let c2 = @error.ValidationCollector::new()
  c2.add_error({ code: "enum", message: "bad value", path: "status", })
  let ctx = c2.to_err_ctx(loc={ path: "api", line: 2, col: 3, }, seq=11)
  assert_eq(ctx.code, @error.VALIDATE_COLLECT_CODE)
  assert_eq(ctx.params.get("firstMessage"), Some(@value.VStr("bad value")))
  assert_eq(ctx.biz_fatal, false)
  assert_eq(ctx.not_rollback, false)
}

///|
/// 嵌套路径：push/pop 前缀栈 + full_path 点分拼接（空段跳过）。
test "嵌套路径支持：push/pop + full_path 点分拼接" {
  let c = @error.ValidationCollector::new()
  assert_eq(c.full_path(leaf="x"), "x")
  c.push_path("order")
  c.push_path("customer")
  assert_eq(c.full_path(leaf="name"), "order.customer.name")
  assert_eq(c.full_path(leaf=""), "order.customer")
  c.pop_path()
  assert_eq(c.full_path(leaf="id"), "order.id")
  c.pop_path()
  c.pop_path()
  // 空栈 pop 为 no-op，不越界
  c.pop_path()
  assert_eq(c.full_path(leaf="top"), "top")
}

///|
/// require_value：None 与 VNull 均判缺失；collect-all 双缺失两条。
test "require_value：None/VNull 判缺失 + collector 版必填" {
  let c = @error.ValidationCollector::new()
  @error.require_value(None, path="a", collector=c)
  @error.require_value(Some(@value.VNull), path="b", collector=c)
  @error.require_value(Some(@value.VStr("x")), path="c", collector=c)
  assert_eq(c.error_count(), 2)
  assert_eq(c.all_errors()[0].path, "a")
  assert_eq(c.all_errors()[1].code, "required")
}
