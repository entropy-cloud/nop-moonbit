/// INV-J1 Segment 模型 + 钉定语法面（上游只读探针逐文件对齐，
/// 绑定约束见 docs/plans/nop-kernel-runtime/2026-12-28-0700-wi6-nop-jpath-plan.md
/// Draft Review Record ①②③④⑤）：
/// - `Segment.java`：段接口——每段接受当前结果产出下一段结果。编译-执行两段
///   架构的上游实态：`JsonPathParser.java`（手写递归下降）产出 `Segment[]`，
///   `SegmentOptimizer.java` 融合优化，`JsonPathExecutor.java` 执行。
/// - `PropertySegment.java`：`.prop` / `['a']` / `["a"]` / 裸 `[a]` 命名属性段，
///   current == null 短路。
/// - `ArrayAccessSegment.java`：`[i]` 下标段，负索引 = size + index，越界 null。
/// - `RangeSegment.java`：`[start:end]` 冒号切片（绑定约束①纠正为冒号切片，
///   非 `[i..j]`）；end == Integer.MAX_VALUE 哨兵 = 开放端 → size；负 start/end
///   = size + v 并 clamp 到 [0, size]。
/// - `WildCardSegment.java`：`[*]` / `[]`（空括号 = 数组迭代器）/ `.*` 通配段；
///   数组展开全部元素、map 展开全部值、其余 null。
/// - `DeepScanSegment.java`：`..name` / `..['a']` / `..[a]` / `..[*]` / `..` 深扫段；
///   null 名 = scan-all（绑定约束②：`..*` 同为 scan-all——上游
///   `JsonPathParser.parseDeepScan` 将 `..*` 读成字面属性名 "*"、且 null 名
///   扫描不收集任何值（上游怪癖：deepScan(null) 恒空表），绑定约束钉定
///   scan-all 语义，见 exec 包 deep_scan；`...` 显式报错保真）。
/// - `FilterSegment.java` + `Filter.java`/`CompareFilter.java`/`LogicFilter.java`/
///   `RegexFilter.java`：`[?(@.prop op value)]` 谓词段（绑定约束②逐项钉定：
///   操作数仅 `@.prop`——裸 `@` 被上游 `parseFilterTerm` `expect('.')` 拒绝，
///   保真；值仅 string|number——bool/null 字面量降级为显式
///   `PUnsupported`；比较 op =（单 `=` 视同 `==`，上游实态）/`==`/`!=`/`<`/`<=`/
///   `>`/`>=`/`=~` 正则/`&&`/`||` 左结合无嵌套括号，保真）。
/// - `FusedPropertySegment.java`（绑定约束④）：连续 Property 段融合为单步求值；
///   `SegmentOptimizer.java` flushPendingProps——单 Property 保持原样、≥2 融合。
/// - 本期无编译缓存（绑定约束⑤；上游 `JsonPathCompiler.java` LocalCache 面
///   降级声明，避免计划外 nop-cache 依赖）。
/// - 解析错误 `ParseIssue` suberror：`PSyntax(msg, pos)` 语法错（带位置）/
///   `PUnsupported(msg, pos)` 钉定语法面内的降级面（bool/null 过滤值、
///   超出正则子集的 pattern）；api 包负责映射到 `JPathError`。

///|
/// 比较算子（对齐上游 `CompareFilter.Op`：EQ/NE/GT/GE/LT/LE）。
#derive(Eq, Debug)
pub(all) enum CmpOp {
  CEq
  CNe
  CGt
  CGe
  CLt
  CLe
}

///|
/// 逻辑连接词（对齐上游 `LogicFilter.LogicOp`：AND/OR）。
#derive(Eq, Debug)
pub(all) enum LogicOp {
  LAnd
  LOr
}

///|
/// 过滤谓词字面值（绑定约束②：仅 string|number；上游 `parseFilterValue`
/// 同面——bool/null 报错；数值统一 Double 承载对齐上游
/// `CompareFilter.compareTo` 的 `Number.doubleValue()` 比较实态）。
#derive(Eq, Debug)
pub(all) enum FilterValue {
  FStr(String)
  FNum(Double)
}

///|
/// 过滤谓词树（对齐上游 `Filter` 接口族：CompareFilter/LogicFilter/RegexFilter；
/// 左结合 `&&`/`||`，无嵌套括号——上游 parseFilterExpression 实态）。
#derive(Eq, Debug)
pub(all) enum Filter {
  /// CompareFilter(propName, op, expectedValue)
  FCmp(String, CmpOp, FilterValue)
  /// RegexFilter(propName, pattern)——pattern 限定正则子集（字面/前缀/^锚/后缀
  /// $锚/包含），完整 regex 引擎降级（parse 期 PUnsupported 拒绝元字符）
  FRegex(String, String)
  /// LogicFilter(left, op, right)
  FLogic(Filter, LogicOp, Filter)
}

///|
/// 查询段（对齐上游 Segment 实现族 + `FusedPropertySegment`）。
#derive(Eq, Debug)
pub(all) enum Segment {
  /// RootSegment——恒为首段
  Root
  /// PropertySegment（`.prop` / `['a']` / `["a"]` / 裸 `[a]`）
  Property(String)
  /// ArrayAccessSegment：index、allow_negative（上游解析器恒允许负索引 =
  /// size + index；字段保留上游 Java 语义面）
  ArrayIndex(Int32, Bool)
  /// RangeSegment：start、end、end_open（end_open = 上游 Integer.MAX_VALUE
  /// 哨兵 → 取到 size；end<0 = size+end，双向 clamp [0, size]）
  RangeSlice(Int32, Int32, Bool)
  /// WildCardSegment（`.*` / `[*]` / `[]` / `.[]`）
  WildCard
  /// DeepScanSegment：None = scan-all（`..` / `..[*]` / `..*`），Some(name) =
  /// `..name` / `..['name']` / `..[name]`
  DeepScan(String?)
  /// FilterSegment
  FilterPredicate(Filter)
  /// FusedPropertySegment：连续 ≥2 个 Property 融合（SegmentOptimizer.flushPendingProps
  /// 单 Property 不融合，保真）
  FusedProperty(Array[String])
}

///|
/// 解析错误面（api 包映射为 `JPathError`：PSyntax → Syntax、
/// PUnsupported → UnsupportedFeature）。
/// 本包独立承载（api/exec 组合点映射），避免 segment→exec 环。
#derive(Eq, Debug)
pub(all) suberror ParseIssue {
  /// 语法错误（对齐上游 `NopJqException(ERR_JQ_COMPILE_ERROR)` 面），
  /// 携带失败位置
  PSyntax(String, Int32)
  /// 钉定语法面内的降级面：bool/null 过滤值（绑定约束② degraded）、
  /// 超出正则子集的 pattern（完整 regex 引擎降级声明）
  PUnsupported(String, Int32)
}
