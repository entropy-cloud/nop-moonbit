# segment — JPath 语法段模型 + 递归下降解析 + 融合优化（INV-J1~J3）

`entropy-cloud/nop-jpath/segment` 是段模型底座：`Segment` enum（含 Filter 谓词树）+ 手写递归下降解析器 + 连续 Property 融合优化。零包依赖（纯字符串/纯数据面）。

## 职责

- **Segment enum**（INV-J1，逐文件对齐上游 Segment 实现族）：`Root`/`Property`（`.prop`/`['a']`/`["a"]`/裸 `[a]`）/`ArrayIndex(index, allow_negative)`（负索引 = size+i）/`RangeSlice(start, end, end_open)`（绑定约束①冒号切片：end_open = 上游 MAX_VALUE 哨兵、负端 clamp）/`WildCard`/`DeepScan(String?)`（None = scan-all）/`FilterPredicate(Filter)`/`FusedProperty(Array[String])`（绑定约束④）。
- **Filter 谓词树**（INV-J1/INV-J2，对齐 `Filter`/`CompareFilter`/`LogicFilter`/`RegexFilter`）：`FCmp`（六 op + 单 `=` 视同 `==` 上游实态）/`FRegex`（子集 pattern）/`FLogic`（`&&`/`||` 左结合无嵌套括号）。操作数仅 `@.prop`（裸 `@` `expect('.')` 拒绝，保真）；值仅 string/number（bool/null → `PUnsupported` 降级，绑定约束②）。
- **解析器**（INV-J2，对齐 `JsonPathParser.java` 逐方法）：`parse(expr) -> Array[Segment] raise ParseIssue`——`PSyntax(msg, pos)` 语法错带位置；`PUnsupported(msg, pos)` 钉定降级面（bool/null 过滤值、正则元字符超子集）。`ParseIssue` 本包独立承载（api 包映射 `JPathError`，避免 segment↔exec 环）。
- **融合优化**（INV-J3，对齐 `SegmentOptimizer.optimize`/`flushPendingProps`）：连续 ≥2 Property → `FusedProperty`，单 Property 原样；非 Property 段 flush 后透传。
- **正则子集校验**：字面/`^` 前缀/`$` 后缀锚剥离后残留元字符 → `PUnsupported`（完整 regex 引擎降级声明）。
- 偏差声明：`.[]` = 通配（上游空名报错）、`..*` = scan-all（上游读字面名 `"*"`）、裸 `[a]` 以 `]` 终止（上游缺 `]` 终止符缺陷）、`[:-n]` 省略 start = 0（上游不接受 `:` 起始）——均为绑定约束②①钉定。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 递归下降 | `JsonPathParser` | `Parser` priv struct + `parse` | ✅ 保真 |
| 错误面 | `NopJqException(ERR_JQ_COMPILE_ERROR)` | `ParseIssue` suberror（带位置） | ✅ 重指向 |
| 融合 | `SegmentOptimizer` | `optimize` + `flush_pending` | ✅ 保真 |
| 编译缓存 | `JsonPathCompiler` LocalCache | 本期无（绑定约束⑤） | ⬇ 降级声明 |

契约来源：plan Draft Review Record ①②④⑤；上游逐文件见 module README。
