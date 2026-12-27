/// INV-V1 结构化错误：校验错误是结构化数据 `ValidationError{code,message,path}`，不是字符串
/// （Evidence §4 设计要点「错误是结构化数据」逐字落地；§6 AI 错误表第一行正例）。
/// INV-V2 collect-all/fail_fast 显式化：收集器是显式参数，collect-all 为缺省模式、
/// `fail_fast` 开关首个错误即 raise（上游探针 api-core validate 包：
/// ThrowValidationErrorCollector.addError = fail-fast 语义、ListValidationErrorCollector =
/// collect-all 语义，双模式显式化对齐 Evidence §6「明确 collect-all 或 fail-fast」）；
/// fail-fast 经 nop-core ErrCtx/suberror raise 风格桥接 API 抛出（collector 汇总转换）。
/// 不变式门禁裁决：本包不建通用不变式运行时框架——Evidence §2 门禁沉淀思想以 module
/// README「复发失败模式 → check 脚本」指引承载（门禁跑在 CI，属脚本面非库面）。

///|
/// 结构化校验错误：code（机器可判定的错误码）+ message（人读消息）+ path（点分字段路径，
/// 嵌套对象逐段拼接，如 `order.customer.name`）。对应上游 `IValidationErrorCollector`
/// 传递的结构化错误信息面。
#derive(Eq, Debug)
pub(all) struct ValidationError {
  code : String
  message : String
  path : String
}

///|
/// ErrCtx 同形载荷：nop-core `ErrCtx` 的字段形状镜像（code/status/seq/loc/params/
/// biz_fatal/not_rollback），params 同为 `Map[String, nop-core Value]`。
/// 降级声明：nop-core `ErrCtx`/`SourceLoc` 为 `pub struct`（字段私有、跨 module 不可
/// 构造），故桥接以同形子错误承载——字段读取面同 ErrCtx 语义，宿主侧收口时经
/// `@core_error.classify` 归入 `Other` 域宽化互通（raise 域一致，suberror 风格桥接）。
pub(all) struct ValidateLoc {
  path : String
  line : Int32
  col : Int32
}

///|
/// ErrCtx 同形载荷（见 ValidateLoc 降级声明）。collector 汇总 → ErrCtx 面转换 API 的产物。
pub(all) struct ValidateErrCtx {
  code : String
  status : Int32
  seq : Int32
  loc : ValidateLoc
  params : Map[String, @value.Value]
  biz_fatal : Bool
  not_rollback : Bool
}

///|
/// 本域 suberror（nop-core suberror + ErrCtx 风格桥接）：fail-fast 首错与
/// `raise_if_any` 汇总检查点都经 `ValidateError::Failed(ctx~)` 抛出。
pub(all) suberror ValidateError {
  Failed(ctx~ : ValidateErrCtx)
}

///|
/// 桥接码：fail-fast 首错（对应上游 ThrowValidationErrorCollector 单错即抛）
pub const VALIDATE_FAIL_FAST_CODE : String = "nop.err.validate.fail-fast"

///|
/// 桥接码：collect-all 汇总检查点（collector 汇总 → ErrCtx 面转换 API 的缺省码）
pub const VALIDATE_COLLECT_CODE : String = "nop.err.validate.collect"

///|
/// 显式校验收集器（Evidence §4「收集器是显式参数，便于测试」）：collect-all 为缺省
/// 模式；`fail_fast = true` 时首个错误即经桥接 raise（两模式显式化，Evidence §6）。
/// 可变状态以 Array 容器承载（本工具链 struct mut 字段不可用，WI5 先例）：
/// `errors` 追加序错误表、`path_prefix` 嵌套路径栈（push/pop 承载嵌套对象路径前缀）。
pub struct ValidationCollector {
  errors : Array[ValidationError]
  fail_fast : Bool
  path_prefix : Array[String]
}

///|
/// 构造收集器：缺省 collect-all；`fail_fast~` 显式切换 fail-fast 模式。
pub fn ValidationCollector::new(
  fail_fast~ : Bool = false,
) -> ValidationCollector {
  { errors: [], fail_fast, path_prefix: [], }
}

///|
/// collect-all/fail_fast 模式可读（两模式显式化的自省面）
pub fn ValidationCollector::is_fail_fast(self : ValidationCollector) -> Bool {
  self.fail_fast
}

///|
/// 已收集错误数
pub fn ValidationCollector::error_count(self : ValidationCollector) -> Int32 {
  self.errors.length()
}

///|
/// 是否存在错误
pub fn ValidationCollector::has_errors(self : ValidationCollector) -> Bool {
  self.errors.length() > 0
}

///|
/// 已收集错误表（追加序快照）
pub fn ValidationCollector::all_errors(
  self : ValidationCollector,
) -> Array[ValidationError] {
  self.errors
}

///|
/// 嵌套路径前缀推入（嵌套对象进入时调用；full_path 拼接用）
pub fn ValidationCollector::push_path(
  self : ValidationCollector,
  seg : String,
) -> Unit {
  self.path_prefix.push(seg)
}

///|
/// 嵌套路径前缀弹出（嵌套对象退出时调用；空栈弹出为 no-op）
pub fn ValidationCollector::pop_path(self : ValidationCollector) -> Unit {
  let _ = self.path_prefix.pop()
}

///|
/// 叶子字段全路径：嵌套前缀逐段 `.` 拼接 + 叶子段（Evidence §4 `order.customerId`
/// 点分路径形态；空段跳过）
pub fn ValidationCollector::full_path(
  self : ValidationCollector,
  leaf~ : String,
) -> String {
  let mut sb = ""
  for seg in self.path_prefix {
    if seg != "" {
      if sb != "" {
        sb = sb + "."
      }
      sb = sb + seg
    }
  }
  if leaf != "" {
    if sb != "" {
      sb = sb + "."
    }
    sb = sb + leaf
  }
  sb
}

///|
/// 错误入 collector：collect-all 追加即返回；fail_fast 追加后立即经桥接 raise
/// （上游 ThrowValidationErrorCollector.addError 语义）。结构化错误非字符串（INV-V1）。
pub fn ValidationCollector::add_error(
  self : ValidationCollector,
  err : ValidationError,
) -> Unit raise ValidateError {
  self.errors.push(err)
  if self.fail_fast {
    let params : Map[String, @value.Value] = Map([])
    params["count"] = @value.VInt(1)
    params["code"] = @value.VStr(err.code)
    params["path"] = @value.VStr(err.path)
    params["message"] = @value.VStr(err.message)
    raise ValidateError::Failed(ctx={
      code: VALIDATE_FAIL_FAST_CODE,
      status: -1,
      seq: 0,
      loc: { path: "", line: 0, col: 0, },
      params,
      biz_fatal: false,
      not_rollback: false,
    })
  }
}

///|
/// 桥接 API：collector 汇总 → ErrCtx 同形面转换（INV-V2 collect-all 汇总检查点的
/// 数据产物）。code = `nop.err.validate.collect`；params 携带 count + 首错
/// code/path/message（错误码族与 ErrCtx 面对齐，宿主侧可直接读回）。
pub fn ValidationCollector::to_err_ctx(
  self : ValidationCollector,
  loc~ : ValidateLoc,
  seq~ : Int32,
) -> ValidateErrCtx {
  let params : Map[String, @value.Value] = Map([])
  params["count"] = @value.VInt(self.errors.length().to_int64())
  match self.errors.get(0) {
    Some(e) => {
      params["firstCode"] = @value.VStr(e.code)
      params["firstPath"] = @value.VStr(e.path)
      params["firstMessage"] = @value.VStr(e.message)
    }
    None => ()
  }
  {
    code: VALIDATE_COLLECT_CODE,
    status: -1,
    seq,
    loc,
    params,
    biz_fatal: false,
    not_rollback: false,
  }
}

///|
/// 桥接 API：collect-all 显式检查点——存在错误时经 `to_err_ctx` 汇总转换并以
/// suberror raise（等价 Java `collector.throwIfError()` 的收口面；无错误静默返回）。
pub fn ValidationCollector::raise_if_any(
  self : ValidationCollector,
  loc~ : ValidateLoc,
  seq~ : Int32,
) -> Unit raise ValidateError {
  if self.has_errors() {
    raise ValidateError::Failed(ctx=self.to_err_ctx(loc~, seq~))
  }
}

///|
/// 桥接错误读回面：code 可读（ErrCtx 面语义，等价 `e.getErrorCode()`）
pub fn ValidateError::get_ctx(self : ValidateError) -> ValidateErrCtx? {
  match self {
    ValidateError::Failed(ctx~) => Some(ctx)
  }
}

///|
/// 桥接错误 → 首错结构化错误读回（fail-fast 首错原样可判；collect-all 汇总读
/// params.firstCode/firstPath）
pub fn ValidateError::first_error(self : ValidateError) -> ValidationError? {
  match self {
    ValidateError::Failed(ctx~) => {
      let code = match ctx.params.get("code") {
        Some(@value.VStr(s)) => Some(s)
        _ =>
          match ctx.params.get("firstCode") {
            Some(@value.VStr(s)) => Some(s)
            _ => None
          }
      }
      let path = match ctx.params.get("path") {
        Some(@value.VStr(s)) => Some(s)
        _ =>
          match ctx.params.get("firstPath") {
            Some(@value.VStr(s)) => Some(s)
            _ => None
          }
      }
      let message = match ctx.params.get("message") {
        Some(@value.VStr(s)) => Some(s)
        _ =>
          match ctx.params.get("firstMessage") {
            Some(@value.VStr(s)) => Some(s)
            _ => None
          }
      }
      match code {
        Some(c) =>
          match path {
            Some(p) =>
              match message {
                Some(m) => Some({ code: c, message: m, path: p, })
                _ => None
              }
            _ => None
          }
        _ => None
      }
    }
  }
}

///|
/// 桥接读回面：宽化 Error 域统一分类（等价 nop-core `classify`；本域错误归 Other 域，
/// suberror raise 域一致的桥接互通证明面）
pub fn classify_widened(err : Error) -> @core_error.ErrorKind {
  @core_error.classify(err)
}

///|
/// Evidence §4 草图：泛型必填校验（errors 数组为显式 collect-all 载体，逐字对齐
/// 草图 `validate_required(value : T?, path, errors)` 签名与错误内容）。
pub fn[T] validate_required(
  value : T?,
  path~ : String,
  errors~ : Array[ValidationError],
) -> Unit {
  match value {
    Some(_) => ()
    None =>
      errors.push({
        code: "required",
        message: "missing value at \{path}",
        path,
      })
  }
}

///|
/// Evidence §4 草图向量：Order 结构 + `validate_order`（customerId 必填 + total
/// 非负两条规则；一次 collect 两条错误）。
pub(all) struct SketchOrder {
  customer_id : String?
  total_amount : Double
}

///|
/// Evidence §4 草图：`validate_order(order, errors)`——草图逐字落地。
pub fn validate_order(
  order : SketchOrder,
  errors~ : Array[ValidationError],
) -> Unit {
  validate_required(order.customer_id, path="order.customerId", errors~)
  if order.total_amount < 0.0 {
    errors.push({
      code: "negative-total",
      message: "total must be >= 0",
      path: "order.totalAmount",
    })
  }
}

///|
/// collector 版必填校验（rules/schema 执行器的底层原语）：值缺失（None 或 VNull）
/// 即入 collector；fail_fast 模式下经桥接 raise。
pub fn require_value(
  value : @value.Value?,
  path~ : String,
  collector~ : ValidationCollector,
) -> Unit raise ValidateError {
  let missing = match value {
    None => true
    Some(@value.VNull) => true
    _ => false
  }
  if missing {
    collector.add_error({
      code: "required",
      message: "missing value at \{path}",
      path,
    })
  }
}
