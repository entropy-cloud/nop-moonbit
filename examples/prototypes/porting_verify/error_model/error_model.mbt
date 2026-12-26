/// porting_verify/error_model — 07-porting-difficulties/nop-platform/01-error-model.md §5
/// [V] 验证包：域 suberror + ErrCtx 载荷 + Result 边界降级（候选 C 最小实现）。

///|
/// 源码定位载荷（对应 Java SourceLocation，INV-3）
#derive(Eq, Debug)
pub struct SourceLoc {
  path : String
  line : Int32
  col : Int32
}

///|
/// 错误上下文载荷：errorCode/status/seq/params/bizFatal/not_rollback（INV-2/4/5）
#derive(Eq, Debug)
pub struct ErrCtx {
  code : String
  status : Int32
  seq : Int32
  loc : SourceLoc
  params : Map[String, String]
  biz_fatal : Bool
  not_rollback : Bool
}

///|
/// 按域拆 suberror，变体对应错误码（INV-1）
#derive(Eq, Debug)
pub suberror DaoError {
  PropNotToOneRelation(ctx~ : ErrCtx)
}

///|
#derive(Eq, Debug)
pub suberror EqlError {
  InvalidIntervalUnit(ctx~ : ErrCtx)
}

///|
/// 统一构造入口：= new NopException(ERR_XXX).loc(...).param(...)
pub fn DaoError::prop_not_to_one_relation(
  loc~ : SourceLoc,
  seq~ : Int32,
  entity_name~ : String,
  prop_name~ : String,
) -> DaoError {
  DaoError::PropNotToOneRelation(ctx={
    code: "nop.err.orm.dao.prop-not-to-one-relation",
    status: -1,
    seq,
    loc,
    params: Map([("entityName", entity_name), ("propName", prop_name)]),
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
  EqlError::InvalidIntervalUnit(ctx={
    code: "nop.err.orm.eql.invalid-interval-unit",
    status: -1,
    seq,
    loc,
    params: Map([("value", value)]),
    biz_fatal: false,
    not_rollback: false,
  })
}

///|
/// 分类可判定（INV-1）：= e instanceof + errorCode 判等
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
/// 事务回滚判定（INV-5）：= NopException.shouldRollback(e)
pub fn should_rollback(err : Error) -> Bool {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => !ctx.not_rollback
    EqlError::InvalidIntervalUnit(ctx~) => !ctx.not_rollback
    _ => true
  }
}

///|
/// 位置读回（INV-3）：= e.getErrorLocation()
pub fn get_loc(err : Error) -> SourceLoc? {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => Some(ctx.loc)
    EqlError::InvalidIntervalUnit(ctx~) => Some(ctx.loc)
    _ => None
  }
}

///|
/// 参数读回（INV-4）：= e.getParam(name)
pub fn get_param(err : Error, name : String) -> String? {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => ctx.params.get(name)
    EqlError::InvalidIntervalUnit(ctx~) => ctx.params.get(name)
    _ => None
  }
}

///|
/// 域层：raise 传播（= throw new NopException(...) 的调用面）
pub fn check_to_one_prop(
  loc~ : SourceLoc,
  seq~ : Int32,
  entity_name~ : String,
  prop_name~ : String,
) -> Unit raise DaoError {
  raise DaoError::prop_not_to_one_relation(loc~, seq~, entity_name~, prop_name~)
}

///|
/// 域层第二域：跨层宽化传播（签名 raise Error，INV-6）
pub fn parse_interval(
  loc~ : SourceLoc,
  seq~ : Int32,
  raw~ : String,
) -> Unit raise Error {
  raise EqlError::invalid_interval_unit(loc~, seq~, value=raw)
}

///|
/// 边界层失败条目：= DashboardPanelDataItem.failure(id, errorCode, msg)（INV-8）
#derive(Eq, Debug)
pub struct FailureBean {
  code : String
  message : String
  loc : SourceLoc?
}

///|
/// 消息渲染推迟到边界（INV-7）
pub fn to_failure_bean(err : Error) -> FailureBean {
  let code = match get_code(err) {
    Some(c) => c
    None => "unknown"
  }
  match get_loc(err) {
    Some(loc) =>
      FailureBean::{
        code,
        message: "\{code} @_loc=\{loc.path}:\{loc.line}",
        loc: Some(loc),
      }
    None => FailureBean::{ code, message: code, loc: None, }
  }
}

///|
/// 错误码可读（INV-2）
pub fn get_code(err : Error) -> String? {
  match err {
    DaoError::PropNotToOneRelation(ctx~) => Some(ctx.code)
    EqlError::InvalidIntervalUnit(ctx~) => Some(ctx.code)
    _ => None
  }
}

///|
/// 边界层：只在 API 边界 catch → Result（INV-6/7/8）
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
    err => Err(to_failure_bean(err))
  } noraise {
    _ => Ok("resolved")
  }
}

///|
test "错误分类可判定" {
  let err : Error = DaoError::prop_not_to_one_relation(
    loc={ path: "a.xml", line: 1, col: 1, },
    seq=1,
    entity_name="User",
    prop_name="dept",
  )
  assert_eq(classify(err), ErrorKind::Dao)
}

///|
test "跨域错误宽化传播后分类仍可判定" {
  let outcome : Result[ErrorKind, Error] = Ok(
    {
      let _ = parse_interval(
        loc={ path: "q.eql", line: 3, col: 2, },
        seq=2,
        raw="bad-unit",
      )
      ErrorKind::Other
    },
  ) catch {
    err => Err(err)
  }
  match outcome {
    Err(e) => assert_eq(classify(e), ErrorKind::Eql)
    Ok(_) => fail("expected raise")
  }
}

///|
test "位置信息与参数在 error 中保留" {
  let err : Error = DaoError::prop_not_to_one_relation(
    loc={ path: "orm/app.orm.xml", line: 12, col: 5, },
    seq=7,
    entity_name="User",
    prop_name="dept",
  )
  let loc = match get_loc(err) {
    Some(l) => l
    None => fail("expected loc")
  }
  assert_eq(loc.path, "orm/app.orm.xml")
  assert_eq(loc.line, 12)
  assert_eq(get_param(err, "entityName"), Some("User"))
  assert_eq(get_param(err, "missing"), None)
}

///|
test "Result 边界转换：错误降级为 FailureBean 数据" {
  match resolve_prop_as_result(entity_name="User", prop_name="dept") {
    Err(bean) => {
      assert_eq(bean.code, "nop.err.orm.dao.prop-not-to-one-relation")
      assert_true(bean.loc is Some(_))
    }
    Ok(_) => fail("expected Err")
  }
}

///|
test "should_rollback 遵循 notRollback 语义" {
  let rolling : Error = DaoError::prop_not_to_one_relation(
    loc={ path: "a", line: 1, col: 1, },
    seq=1,
    entity_name="U",
    prop_name="p",
  )
  assert_true(should_rollback(rolling))
  let ctx : ErrCtx = {
    code: "biz",
    status: -1,
    seq: 2,
    loc: { path: "a", line: 1, col: 1, },
    params: Map([]),
    biz_fatal: true,
    not_rollback: true,
  }
  let no_rollback : Error = DaoError::PropNotToOneRelation(ctx~)
  assert_false(should_rollback(no_rollback))
}
