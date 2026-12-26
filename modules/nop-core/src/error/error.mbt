/// WI26 原型：错误模型（WI6 方案 §5 落地 + WI26 定义项：错误码注册表 + ErrorCodeMapping 映射层）
/// 域 suberror + ErrCtx 载荷 + Result 边界降级；params 与 WI8 Value 合流为 Map[String, Value]。

///|
/// 源码定位载荷（对应 Java `SourceLocation`，NopException.loc / xplStack 的可追溯性）
#derive(Eq, Debug)
pub struct SourceLoc {
  path : String
  line : Int32
  col : Int32
}

///|
/// 错误上下文载荷：对应 NopException 的 errorCode/status/seq/params/notRollback/bizFatal
/// params 与 WI8 Value enum 合流（Map[String, Value]），字符串参数以 VStr 承载。
#derive(Eq, Debug)
pub struct ErrCtx {
  code : String
  status : Int32
  seq : Int32
  loc : SourceLoc
  params : Map[String, @value.Value]
  biz_fatal : Bool
  not_rollback : Bool
}

///|
/// 错误分类：按域拆 suberror，每个变体携带统一 ErrCtx（错误码注册表的编译期对应物）
#derive(Eq, Debug)
pub suberror DaoError {
  /// OrmErrors.ERR_DAO_PROP_NOT_TO_ONE_RELATION 的对应物
  PropNotToOneRelation(ctx~ : ErrCtx)
}

///|
#derive(Eq, Debug)
pub suberror EqlError {
  /// OrmEqlErrors.ERR_EQL_INVALID_INTERVAL_UNIT 的对应物
  InvalidIntervalUnit(ctx~ : ErrCtx)
}

///|
/// 统一构造入口：等价于 `new NopException(ERR_XXX).loc(...).param(...)`
pub fn DaoError::prop_not_to_one_relation(
  loc~ : SourceLoc,
  seq~ : Int32,
  entity_name~ : String,
  prop_name~ : String,
) -> DaoError {
  let params : Map[String, @value.Value] = Map([])
  params["entityName"] = @value.VStr(entity_name)
  params["propName"] = @value.VStr(prop_name)
  DaoError::PropNotToOneRelation(ctx={
    code: "nop.err.orm.dao.prop-not-to-one-relation",
    status: -1,
    seq,
    loc,
    params,
    biz_fatal: false,
    not_rollback: false,
  })
}

///|
pub fn EqlError::invalid_interval_unit(
  loc~ : SourceLoc,
  seq~ : Int32,
  value~ : String,
) -> EqlError {
  let params : Map[String, @value.Value] = Map([])
  params["value"] = @value.VStr(value)
  EqlError::InvalidIntervalUnit(ctx={
    code: "nop.err.orm.eql.invalid-interval-unit",
    status: -1,
    seq,
    loc,
    params,
    biz_fatal: false,
    not_rollback: false,
  })
}

///|
/// 错误分类可判定：Error → 域枚举（等价 Java `e instanceof` + errorCode 判等）
#derive(Eq, Debug)
pub enum ErrorKind {
  Dao
  Eql
  Other
}

///|
pub fn classify(err : Error) -> ErrorKind {
  match err {
    DaoError::_ => ErrorKind::Dao
    EqlError::_ => ErrorKind::Eql
    _ => ErrorKind::Other
  }
}

///|
/// 事务回滚判定：等价 Java `NopException.shouldRollback(e)`（notRollback=true 则不回滚）
pub fn should_rollback(err : Error) -> Bool {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => !ctx.not_rollback
    EqlError::InvalidIntervalUnit(ctx~) => !ctx.not_rollback
    _ => true
  }
}

///|
/// 错误携带数据可读回：等价 `e.getParam(name)`
pub fn get_param(err : Error, name : String) -> @value.Value? {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => ctx.params.get(name)
    EqlError::InvalidIntervalUnit(ctx~) => ctx.params.get(name)
    _ => None
  }
}

///|
/// 位置信息可追溯：等价 `e.getErrorLocation()`
pub fn get_loc(err : Error) -> SourceLoc? {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => Some(ctx.loc)
    EqlError::InvalidIntervalUnit(ctx~) => Some(ctx.loc)
    _ => None
  }
}

///|
/// 错误码可读：等价 `e.getErrorCode()`
pub fn get_code(err : Error) -> String? {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => Some(ctx.code)
    EqlError::InvalidIntervalUnit(ctx~) => Some(ctx.code)
    _ => None
  }
}

///|
/// 域层：受检错误用 raise 传播（等价 `throw new NopException(...)` 的调用面）
pub fn check_to_one_prop(
  loc~ : SourceLoc,
  seq~ : Int32,
  entity_name~ : String,
  prop_name~ : String,
) -> Unit raise DaoError {
  raise DaoError::prop_not_to_one_relation(loc~, seq~, entity_name~, prop_name~)
}

///|
/// 域层第二域：跨层传播（签名 raise Error 宽化，等价 Java 隐式向上冒泡）
pub fn parse_interval(
  loc~ : SourceLoc,
  seq~ : Int32,
  raw~ : String,
) -> Unit raise Error {
  raise EqlError::invalid_interval_unit(loc~, seq~, value=raw)
}

///|
/// 边界层失败条目：等价 Java `DashboardPanelDataItem.failure(id, e.getErrorCode(), safeMsg(e))`
/// （错误跨边界后降级为数据：code + 渲染消息 + 位置）
#derive(Eq, Debug)
pub struct FailureBean {
  code : String
  message : String
  loc : SourceLoc?
}

///|
/// WI26 定义项：错误码注册表——错误码 → ErrCtx 模板的运行期注册 + 重复注册检测。
/// （对应 Java 侧 ErrorCode 静态常量字典；自动生成器归 WI29+，见 plan Deferred。）
pub struct ErrorCodeRegistry {
  entries : Map[String, ErrCtx]
}

///|
pub fn ErrorCodeRegistry::new() -> ErrorCodeRegistry {
  { entries: Map([]), }
}

///|
/// 注册一个错误码模板；同一 code 重复注册返回 Err（fail-fast，防多域抢码）
pub fn ErrorCodeRegistry::register(
  self : ErrorCodeRegistry,
  ctx : ErrCtx,
) -> Result[Unit, String] {
  match self.entries.get(ctx.code) {
    Some(_) => Err("duplicate error code: \{ctx.code}")
    None => {
      self.entries[ctx.code] = ctx
      Ok(())
    }
  }
}

///|
/// 按错误码取模板（构造域错误时填充 seq/loc/params）
pub fn ErrorCodeRegistry::lookup(
  self : ErrorCodeRegistry,
  code : String,
) -> ErrCtx? {
  self.entries.get(code)
}

///|
/// 已注册错误码 → 域错误构造：以注册表模板为基础，注入本次调用的 seq/loc/params
pub fn ErrorCodeRegistry::raise_from(
  self : ErrorCodeRegistry,
  code : String,
  seq~ : Int32,
  loc~ : SourceLoc,
  params~ : Map[String, @value.Value],
) -> Error raise Error {
  let base = match self.lookup(code) {
    Some(ctx) => ctx
    None => {
      let params : Map[String, @value.Value] = Map([])
      raise EqlError::InvalidIntervalUnit(ctx={
        code,
        status: -1,
        seq,
        loc,
        params,
        biz_fatal: false,
        not_rollback: false,
      })
    }
  }
  raise DaoError::PropNotToOneRelation(ctx={
    code: base.code,
    status: base.status,
    seq,
    loc,
    params,
    biz_fatal: base.biz_fatal,
    not_rollback: base.not_rollback,
  })
}

///|
/// WI26 定义项：ErrorCodeMapping 映射层——域错误 → FailureBean 的统一映射。
/// 域 suberror 各自实现 trait；边界层只依赖 trait 面。
pub trait ErrorCodeMapping {
  fn map_failure(Self) -> FailureBean
}

///|
pub fn failure_bean(err : Error) -> FailureBean {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => {
      let entity_name = str_param(ctx.params, "entityName")
      let prop_name = str_param(ctx.params, "propName")
      {
        code: ctx.code,
        message: render_dao_msg(entity_name, prop_name),
        loc: Some(ctx.loc),
      }
    }
    EqlError::InvalidIntervalUnit(ctx~) => {
      let value = str_param(ctx.params, "value")
      let sb = StringBuilder()
      sb.write_string("EQL interval 单位非法: [")
      sb.write_string(value)
      sb.write_string("]")
      { code: ctx.code, message: sb.to_string(), loc: Some(ctx.loc), }
    }
    _ =>
      {
        code: "nop.err.unclassified",
        message: "unclassified error",
        loc: None,
      }
  }
}

///|
impl ErrorCodeMapping for DaoError with fn map_failure(self) -> FailureBean {
  failure_bean(self)
}

///|
impl ErrorCodeMapping for EqlError with fn map_failure(self) -> FailureBean {
  failure_bean(self)
}

///|
fn render_dao_msg(entity_name : String, prop_name : String) -> String {
  let sb = StringBuilder()
  sb.write_string("实体上的[")
  sb.write_string(entity_name)
  sb.write_string("]的属性[")
  sb.write_string(prop_name)
  sb.write_string("]不是对象引用")
  sb.to_string()
}

///|
fn str_param(params : Map[String, @value.Value], name : String) -> String {
  match params.get(name) {
    Some(@value.VStr(s)) => s
    _ => ""
  }
}

///|
/// 边界层：只在 API 边界转换为 Result（等价 Java `catch (NopException e) → failure 条目`）
pub fn resolve_prop_as_result(
  entity_name~ : String,
  prop_name~ : String,
) -> Result[String, FailureBean] {
  try
    check_to_one_prop(
      loc={ path: "orm/app.orm.xml", line: 12, col: 5, },
      seq=7,
      entity_name~,
      prop_name~,
    )
  catch {
    err => Err(failure_bean(err))
  } noraise {
    _ => Ok("resolved")
  }
}

///|

///|
test "错误分类可判定" {
  let err = try
    check_to_one_prop(
      loc={ path: "a.orm.xml", line: 3, col: 1, },
      seq=1,
      entity_name="Order",
      prop_name="customer",
    )
  catch {
    err => err
  } noraise {
    _ => fail("expected DaoError")
  }
  assert_eq(classify(err), ErrorKind::Dao)
  assert_eq(get_code(err), Some("nop.err.orm.dao.prop-not-to-one-relation"))
}

///|
test "位置信息与参数在 error 中保留" {
  let err = try
    check_to_one_prop(
      loc={ path: "orm/app.orm.xml", line: 12, col: 5, },
      seq=7,
      entity_name="Order",
      prop_name="customer",
    )
  catch {
    err => err
  } noraise {
    _ => fail("expected DaoError")
  }
  assert_eq(get_loc(err), Some({ path: "orm/app.orm.xml", line: 12, col: 5, }))
  assert_eq(get_param(err, "entityName"), Some(@value.VStr("Order")))
  assert_eq(get_param(err, "propName"), Some(@value.VStr("customer")))
  assert_eq(get_param(err, "missing"), None)
}

///|
test "跨域错误宽化传播后分类仍可判定" {
  let err = try
    parse_interval(
      loc={ path: "query.eql", line: 9, col: 2, },
      seq=8,
      raw="foo",
    )
  catch {
    err => err
  } noraise {
    _ => fail("expected EqlError")
  }
  assert_eq(classify(err), ErrorKind::Eql)
  assert_eq(get_param(err, "value"), Some(@value.VStr("foo")))
}

///|
test "Result 边界转换：错误降级为 FailureBean 数据" {
  let result = resolve_prop_as_result(entity_name="Order", prop_name="items")
  let failed = match result {
    Err(_) => true
    Ok(_) => false
  }
  assert_eq(failed, true)
  match result {
    Err(bean) => {
      assert_eq(bean.code, "nop.err.orm.dao.prop-not-to-one-relation")
      assert_eq(
        bean.message,
        "实体上的[Order]的属性[items]不是对象引用",
      )
      assert_eq(bean.loc, Some({ path: "orm/app.orm.xml", line: 12, col: 5, }))
    }
    Ok(_) => fail("expected Err")
  }
}

///|
test "should_rollback 遵循 notRollback 语义（正反例）" {
  // 正例：默认 notRollback=false → 回滚
  let err = try
    check_to_one_prop(
      loc={ path: "a", line: 1, col: 1, },
      seq=2,
      entity_name="X",
      prop_name="y",
    )
  catch {
    err => err
  } noraise {
    _ => fail("expected DaoError")
  }
  assert_eq(should_rollback(err), true)
  // 反例：notRollback=true → 不回滚
  let params : Map[String, @value.Value] = Map([])
  let nr = DaoError::PropNotToOneRelation(ctx={
    code: "nop.err.orm.dao.prop-not-to-one-relation",
    status: -1,
    seq: 9,
    loc: { path: "a", line: 1, col: 1, },
    params,
    biz_fatal: false,
    not_rollback: true,
  })
  assert_eq(should_rollback(nr), false)
  assert_eq(
    should_rollback(
      EqlError::invalid_interval_unit(
        loc={ path: "a", line: 1, col: 1, },
        seq=3,
        value="x",
      ),
    ),
    true,
  )
}

///|
test "错误码注册表：注册、查回与重复注册检测" {
  let reg = ErrorCodeRegistry::new()
  let loc = { path: "a.orm.xml", line: 1, col: 1, }
  let params : Map[String, @value.Value] = Map([])
  // 注册成功
  assert_eq(
    reg.register({
      code: "nop.err.orm.dao.prop-not-to-one-relation",
      status: -1,
      seq: 0,
      loc,
      params,
      biz_fatal: false,
      not_rollback: false,
    }),
    Ok(()),
  )
  // 查回模板并构造错误（注册表 → ErrCtx 构造路径）
  let base = reg.lookup("nop.err.orm.dao.prop-not-to-one-relation").unwrap()
  assert_eq(base.code, "nop.err.orm.dao.prop-not-to-one-relation")
  // 重复注册检测
  assert_eq(
    reg.register({
      code: "nop.err.orm.dao.prop-not-to-one-relation",
      status: -1,
      seq: 0,
      loc,
      params,
      biz_fatal: false,
      not_rollback: false,
    }),
    Err("duplicate error code: nop.err.orm.dao.prop-not-to-one-relation"),
  )
  // 未注册码走逃逸口
  let params2 : Map[String, @value.Value] = Map([])
  let unregistered = try
    reg.raise_from("nop.err.not.registered", seq=1, loc~, params=params2)
  catch {
    e => e
  } noraise {
    _ => fail("expected raise")
  }
  assert_eq(get_code(unregistered), Some("nop.err.not.registered"))
  assert_eq(classify(unregistered), ErrorKind::Eql)
  // 已注册码经 raise_from 构造并保留注册表语义
  let built = try
    reg.raise_from(
      "nop.err.orm.dao.prop-not-to-one-relation",
      seq=42,
      loc~,
      params=params2,
    )
  catch {
    e => e
  } noraise {
    _ => fail("expected raise")
  }
  assert_eq(get_code(built), Some("nop.err.orm.dao.prop-not-to-one-relation"))
  assert_eq(should_rollback(built), true)
}

///|
test "ErrorCodeMapping 映射层：域错误 → FailureBean" {
  // DaoError 映射
  let dao = DaoError::prop_not_to_one_relation(
    loc={ path: "orm/app.orm.xml", line: 12, col: 5, },
    seq=7,
    entity_name="Order",
    prop_name="items",
  )
  let bean = ErrorCodeMapping::map_failure(dao)
  assert_eq(bean.code, "nop.err.orm.dao.prop-not-to-one-relation")
  assert_eq(
    bean.message,
    "实体上的[Order]的属性[items]不是对象引用",
  )
  assert_eq(bean.loc, Some({ path: "orm/app.orm.xml", line: 12, col: 5, }))
  // EqlError 映射
  let eql = EqlError::invalid_interval_unit(
    loc={ path: "query.eql", line: 9, col: 2, },
    seq=8,
    value="foo",
  )
  let bean2 = ErrorCodeMapping::map_failure(eql)
  assert_eq(bean2.code, "nop.err.orm.eql.invalid-interval-unit")
  assert_eq(bean2.message, "EQL interval 单位非法: [foo]")
  assert_eq(bean2.loc, Some({ path: "query.eql", line: 9, col: 2, }))
  // 未分类错误走统一降级面
  let params3 : Map[String, @value.Value] = Map([])
  let unclassified = EqlError::InvalidIntervalUnit(ctx={
    code: "nop.err.other",
    status: -1,
    seq: 0,
    loc: { path: "x", line: 1, col: 1, },
    params: params3,
    biz_fatal: false,
    not_rollback: false,
  })
  let bean3 = ErrorCodeMapping::map_failure(unclassified)
  assert_eq(bean3.code, "nop.err.other")
  assert_eq(bean3.message, "EQL interval 单位非法: []")
}
