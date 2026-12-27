/// INV-J4 JPathError suberror（对齐上游 `NopJqErrors.java` 错误族的重指向面，
/// 保留族真实错误码的 MoonBit suberror 三分类——绑定约束②降级面 + 计划钉定）：
/// - `Syntax(String, Int)` ← `ERR_JQ_COMPILE_ERROR`/`ERR_JQ_INVALID_PATH`
///   （解析面；由 api 包从 segment `ParseIssue` 映射，携带位置）。
/// - `TypeMismatch(String)` ← `ERR_JQ_NOT_ARRAY`/`ERR_JQ_NOT_OBJECT`/
///   `ERR_JQ_INDEX_OUT_OF_BOUNDS`（严格访问辅助面）。
/// - `UnsupportedFeature(String)` ← 钉定降级面：bool/null 过滤值、
///   完整 regex 引擎、写路径（上游 `ERR_JQ_SET_FAILED`/
///   `ERR_JQ_REMOVE_FAILED` 与 `JsonAccessor.setProperty/setArrayItem`
///   写点，本期只读）。
/// 不落上游 `ERR_JQ_FILTER_ERROR`/`ERR_JQ_INDEX_OUT_OF_BOUNDS` 执行面抛出
/// （上游执行器类型不匹配返回 null 不抛错，保真）。

///|
#derive(Eq, Debug)
pub(all) suberror JPathError {
  /// 语法/编译错误（携带表达式与失败位置）
  Syntax(String, Int32)
  /// 类型不匹配（严格访问面：非数组/非对象/越界）
  TypeMismatch(String)
  /// 钉定降级面显式拒绝（bool/null 过滤值、完整 regex、写路径）
  UnsupportedFeature(String)
}
