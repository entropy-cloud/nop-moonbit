# exec — Value 树执行器 + JPathError 错误域（INV-J4~J7）

`entropy-cloud/nop-jpath/exec` 执行编译后的段序列：遍历 `@value.Value` 树产出匹配集，承载绑定约束③列表传播语义与 `JPathError` suberror。依赖 `segment`（段模型）与 `nop-core/value`（查询对象树）。

## 职责

- **JPathError suberror**（INV-J4）：`Syntax(String, Int)`（← `ERR_JQ_COMPILE_ERROR`/`ERR_JQ_INVALID_PATH`，api 包从 `ParseIssue` 映射）/ `TypeMismatch(String)`（← `ERR_JQ_NOT_ARRAY`/`NOT_OBJECT`/`INDEX_OUT_OF_BOUNDS` 严格访问面）/ `UnsupportedFeature(String)`（钉定降级面：bool/null 过滤值、完整 regex、写路径）。
- **列表传播**（INV-J5，绑定约束③逐项）：Property/FusedProperty（绑定约束④融合段语义 = Property）遇列表 → 展平逐元素取属性，嵌套列表结果 addAll 摊平（含 null 元素，上游实态）、null 元素跳过、空列表原样返回；非 Property 段（ArrayIndex/RangeSlice/WildCard/FilterPredicate/DeepScan）直接作用于列表容器本体；null（Java null ≡ VNull/缺属性域映射）短路整链；单段快速路径不走传播包装（上游 `segments.size() == 1` 实态——故 `$.items` 单段返回列表本体）。偏差声明：FusedProperty 列表传播按绑定约束③④钉定（上游融合段未被 `instanceof PropertySegment` 命中、列表直通落 null 的怪癖）。
- **DeepScan**（INV-J6，对齐 `DeepScanSegment.deepScan`）：命名扫描 = map 节点收集匹配键非空值（先自身后子树、递归 map 值/数组元素）；scan-all（None 名，绑定约束②钉定语义）= 收集子树全部非空值含自身（上游 null 名恒空表怪癖 → README 声明）；VNull 起点空列表不短路（上游 `deepScan(null)` 实态）。
- **Filter 求值**（INV-J7）：比较数值走 Double（上游 `doubleValue()` 实态，VInt/VDec → f64）、string 走逐码元字典序（上游 `String.compareTo` 语义；`String::compare` 非纯字典序实测，自承载）；缺失/VNull 属性 + 非空 expected → 仅 `!=` 真（上游 null 面）；不可比（string↔number、bool）→ 仅 `!=` 真；正则 = 子集匹配（字面包含/`^` 前缀/`$` 后缀/`^..$` 全等，对齐上游 `find()` 包含语义；元字符已在 parse 期拒绝）。
- **入口**：`execute(segs, root) -> Curr?`（`Curr` = `One(Value)`/`Many(Array[Value])`，上游 Object/List 双态）、`execute_all(segs, root) -> Array[Value]`（null → 空、单值 → 单元素、列表 → 元素，对齐 `executeAll`）、`filter_apply`/`regex_subset_find`/`value_display`（上游 `toString()` 显示面）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 执行分派 | `JsonPathExecutor.evalSegment` | `eval_segment` + 列表传播 | ✅ 保真（融合段怪癖按约束钉定） |
| 错误码族 | `NopJqErrors` | `JPathError` 三分类重指向 | ✅ 重指向 |
| 正则引擎 | `java.util.regex` 全引擎 | 子集 + 降级声明 | ⬇ 降级声明 |
| filter-error 码 | `ERR_JQ_FILTER_ERROR` | 不落（执行器类型不匹配返回 null 不抛，保真） | ✅ 保真（不抛面） |

契约来源：plan Draft Review Record ①②③⑤；上游逐文件见 module README。
