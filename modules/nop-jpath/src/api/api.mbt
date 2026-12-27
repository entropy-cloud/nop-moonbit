/// INV-J8 编译/执行 API（对齐上游 `JsonPathCompiler.java` + `NopCompiledJsonPath.java`
/// + `NopJsonPath.java` 门面）：
/// - `compile(expr)` → 可复用编译产物（Parser → SegmentOptimizer 两步，上游
///   doCompile 实态）。**本期无编译缓存**（绑定约束⑤：上游
///   `LocalCache<String, List<Segment>>` 面降级——每次 compile 重解析，
///   Deferred 注入式后续 WI，避免计划外 nop-cache 依赖）。
/// - 解析错误面映射：`ParseIssue::PSyntax` → `JPathError::Syntax(msg, pos)`、
///   `PUnsupported` → `JPathError::UnsupportedFeature(msg)`（降级面显式拒绝）。
/// - `execute(compiled, root)` → 全部匹配集（上游 `eval` + executeAll 面）；
///   `eval_one` = 首匹配（上游 evalOne：列表取首元素/空 → null）；
///   `eval_raw` = 上游 execute 本体面（列表结果保留为 `VList`）。
/// - `query(expr, root)` = 一步式（上游 `NopJsonPath` 门面实态）。

///|
/// 编译产物：可复用于多个 root（上游 NopCompiledJsonPath 实态——持有
/// pathString + segments）。
#derive(Eq, Debug)
pub(all) struct CompiledPath {
  /// 原始表达式文本（上游 getPathString）
  expr : String
  /// 融合优化后的段序列（上游 getSegments）
  segments : Array[@segment.Segment]
}

///|
/// 编译：解析 + 融合优化（无缓存，本期每次重解析——绑定约束⑤）。
pub fn compile(expr : String) -> CompiledPath raise @exec.JPathError {
  let segs = @segment.parse(expr) catch {
    issue =>
      match issue {
        @segment.ParseIssue::PSyntax(msg, pos) =>
          raise @exec.JPathError::Syntax(msg, pos)
        @segment.ParseIssue::PUnsupported(msg, _) =>
          raise @exec.JPathError::UnsupportedFeature(msg)
      }
  }
  { expr, segments: @segment.optimize(segs), }
}

///|
/// 执行编译产物，返回全部匹配集（上游 eval → executeAll 面）。
pub fn execute(cp : CompiledPath, root : @value.Value) -> Array[@value.Value] {
  @exec.execute_all(cp.segments, root)
}

///|
/// 首匹配（上游 evalOne：列表取首元素、空列表/链 null → None）。
pub fn eval_one(cp : CompiledPath, root : @value.Value) -> @value.Value? {
  let found = execute(cp, root)
  if found.is_empty() {
    None
  } else {
    Some(found[0])
  }
}

///|
/// 上游 execute 本体面：单值/列表值保留（列表结果以 `VList` 承载）、
/// 链 null → None。
pub fn eval_raw(cp : CompiledPath, root : @value.Value) -> @value.Value? {
  match @exec.execute(cp.segments, root) {
    None => None
    Some(@exec.One(v)) => Some(v)
    Some(@exec.Many(items)) => Some(VList(items))
  }
}

///|
/// 一步式查询（上游 NopJsonPath 门面实态）。
pub fn query(
  expr : String,
  root : @value.Value,
) -> Array[@value.Value] raise @exec.JPathError {
  execute(compile(expr), root)
}
