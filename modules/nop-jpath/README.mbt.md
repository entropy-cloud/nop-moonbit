# nop-jpath

`entropy-cloud/nop-jpath` 是 nop 平台 MoonBit 移植的 JPath 路径查询/属性访问 module：JSON/对象树（`@value.Value`）上的段式路径查询——**核心查询段编译-执行两段架构**（解析 → Segment 序列 + SegmentOptimizer 连续 Property 融合 → Executor 遍历 Value 树产出匹配集）。对象树 = `entropy-cloud/nop-core/value` 的 `Value`（VMap/VList/标量）；module map 行依赖 `nop-core`、`nop-serialization`（本 module 代码面经 `nop-core/value` 承载 Value，`nop-serialization` 为 module map 声明的伴生依赖，moon.mod 双 import 保行一致）。

## 上游来源（只读探针，逐文件）

`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-kernel/nop-jpath/src/main/java/io/nop/jpath/`（24 Java 文件全数核对；56 文件为整个 nop-jpath 上游 module 计）：

- `JsonPathParser.java`（338 行）：手写递归下降解析器——`$` 根、`.prop`、`['a']`/`["a"]`、`[i]`、`[start:end]`、`[*]`、`[]`、`..` 深扫、`[?(@.prop op value)]` 谓词（op/值/逻辑/正则）。
- Segment 族：`Segment.java`（接口）、`RootSegment.java`、`PropertySegment.java`、`ArrayAccessSegment.java`（负索引 size+i）、`RangeSegment.java`（MAX_VALUE 哨兵开放端 + 负端）、`WildCardSegment.java`（数组元素/对象值展开）、`DeepScanSegment.java`（递归子树）、`FilterSegment.java`、`FusedPropertySegment.java`（连续 Property 融合单步）。
- Filter 族：`Filter.java`（接口）、`CompareFilter.java`（六比较 op + Double 比较 + null 面）、`LogicFilter.java`（AND/OR）、`RegexFilter.java`（`Pattern.compile` + `find()` 包含语义）。
- `SegmentOptimizer.java`：连续 Property 融合（单 Property 不融合）。
- `JsonPathCompiler.java`：`LocalCache<String, List<Segment>>` 编译缓存。
- `JsonPathExecutor.java`：段管线执行 + 列表传播（Property 展平/非 Property 直用/null 短路/单段快速路径）+ `executeAll`。
- `JsonAccessor.java` / `NopJsonAccessor.java`：属性访问抽象 + Map/Collection 分派实现（读写点分离：写 = `setProperty`/`setArrayItem` 两点）。
- `NopCompiledJsonPath.java` / `NopJsonPath.java` / `NopJqException.java`：编译产物复用、门面、异常族。
- `NopJqErrors.java`：`NOP_JQ-001..008` 错误码族（compile/not-array/not-object/index/filter/set/remove）。
- `JqJPathInitializer.java`：上游 service 初始化面——宿主面，本 module 不落。

## 包布局（`source = "src"`）

- `segment`（`entropy-cloud/nop-jpath/segment`）：`Segment` enum + Filter 树（CmpOp/LogicOp/FilterValue）+ 手写递归下降 `parse`（错误 `ParseIssue` suberror，带位置）+ `optimize` 融合。INV-J1~J3。
- `exec`（`entropy-cloud/nop-jpath/exec`）：`JPathError` suberror（Syntax/TypeMismatch/UnsupportedFeature）+ `execute`/`execute_all` 遍历器（绑定约束③列表传播语义）+ Filter 求值 + 正则子集匹配。INV-J4~J7。
- `api`（`entropy-cloud/nop-jpath/api`）：`compile` → 可复用 `CompiledPath`、`execute`/`eval_one`/`eval_raw`、一步式 `query`；`JsonAccessor` trait（读面 + 两写点声明）+ `ValueAccessor` 交付实现；严格访问错误面。INV-J8~J9。

依赖方向：`exec` → `segment`；`api` → `segment`/`exec`。本期无编译缓存（绑定约束⑤）。

## 保真 / 降级表

| 上游面 | Java 形态 | 本 module 面 | 判定 |
| --- | --- | --- | --- |
| 语法面（绑定约束②逐项钉定） | `$`、`.prop`/`.*`、`['a']`/`["a"]`、裸 `[a]`、空 `[]`=通配、`[*]`/`.[]`、`..name`/`..[...]`/`..*`、`[?(...)]`（`=`/`==`/`!=`/`<`/`<=`/`>`/`>=`/`=~` + `&&`/`||`，操作数仅 `@.prop`、裸 `@` 拒、值仅 string/number） | `segment` 包逐项实现，正/负例测试覆盖 | ✅ 保真 |
| `[start:end]` 冒号切片（绑定约束①） | `RangeSegment`：开放端 = `Integer.MAX_VALUE` 哨兵、负索引 = size+i、clamp [0,size] | `RangeSlice(start, end, end_open)` 同语义；`[:-n]` 省略 start = 0（上游不接受 `:` 起始，钉定扩展） | ✅ 保真 |
| `..*` 深扫通配 | 上游读字面属性名 `"*"`（怪癖）；null 名扫描恒空表（怪癖） | `..*`/`..`/`..[*]` = `DeepScan(None)` scan-all：收集子树全部非空值含自身 | ✅ 绑定约束②钉定（偏差声明） |
| `.[]` | 上游 parseProperty 空名报错 | = 通配（经 bracket 承载） | ✅ 绑定约束②钉定（偏差声明） |
| 裸 `[a]` | 上游 readPropertyName 不列 `]` 终止符 → `a]` 名 + expect 报错（缺陷） | bracket 模式以 `]` 终止，裸 `[a]` 可用 | ✅ 绑定约束②钉定（偏差声明） |
| 列表传播（绑定约束③） | Property 展平逐元素（嵌套列表结果 addAll 摊平、null 跳过）、非 Property 段直用列表、null 短路、单段快速路径 | `exec` 逐项实现 | ✅ 保真 |
| FusedPropertySegment（绑定约束④） | 连续 Property 融合；但 `instanceof PropertySegment` 不命中 → 列表直通后 getProperty 落 null（怪癖） | 融合段语义 = Property：列表展平传播（`$.items[*].x` 类面可用） | ✅ 绑定约束③④钉定（偏差声明） |
| 正则 filter | `java.util.regex.Pattern` 全引擎 + `find()` | 子集：字面包含/`^` 前缀/`$` 后缀/`^..$` 全等；元字符 parse 期 `UnsupportedFeature` 显式拒绝 | ⬇ 降级声明 |
| 写路径 | `NopCompiledJsonPath.set/remove` + `JsonAccessor.setProperty/setArrayItem` 写点 | `JsonAccessor` trait 两写点声明 + `ValueAccessor` 交付实现抛 `UnsupportedFeature`；执行面只读 | ⬇ 降级声明 |
| Jq 完整语法 | 上游 nop-jq 独立面（jq 过滤器/赋值/JqJPathInitializer） | 不落（独立 Jq 面，Non-Goal） | ⬇ Deferred |
| 编译缓存（绑定约束⑤） | `JsonPathCompiler` `LocalCache`（默认 1000） | 无缓存——compile 每次重解析；Deferred 注入式后续 WI | ⬇ 降级声明 |
| `NopJqErrors` 错误码族 | `NOP_JQ-001..008` | `JPathError` 三分类重指向（Syntax ← compile/invalid-path；TypeMismatch ← not-array/not-object/index-oob；UnsupportedFeature ← 降级面含 set/remove 写点）；filter-error 码不落（执行器类型不匹配返回 null 不抛，保真） | ✅ 重指向 |
| filter bool/null 值 | `parseFilterValue` 报编译错 | `PUnsupported` → `UnsupportedFeature`（degraded 显式声明） | ✅ 保真（错误面重指向） |
| `NopJsonAccessor` Map/Collection 分派 | isMap/isArray/size/getArrayItem… | `ValueAccessor`：VMap=map-like、VList=array-like、缺属性/VNull → None | ✅ 域映射保真 |
| 线程安全/缓存宿主设施 | Java 并发与 LocalCache 基建 | 宿主面（MoonBit 单线程） | ❌ 宿主 |

## 契约来源

- Draft Review Record 裁决①②③④⑤ + minor：`docs/plans/nop-kernel-runtime/2026-12-28-0700-wi6-nop-jpath-plan.md`。
- 包命名与发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §3/§4；module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §6.1 行 `nop-jpath`。
