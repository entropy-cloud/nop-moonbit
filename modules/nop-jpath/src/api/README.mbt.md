# api — 编译/执行门面 + JsonAccessor 抽象薄层（INV-J8~J9）

`entropy-cloud/nop-jpath/api` 是消费入口：表达式编译为可复用产物、执行入口、`JsonAccessor` 读写点分离声明。组合 `segment` + `exec`。

## 职责

- **compile**（INV-J8，对齐 `JsonPathCompiler.doCompile` 两步）：`compile(expr) -> CompiledPath raise JPathError`——`@segment.parse` → `ParseIssue` 映射（`PSyntax` → `Syntax(msg, pos)`、`PUnsupported` → `UnsupportedFeature(msg)`）→ `@segment.optimize` 融合。**本期无编译缓存**（绑定约束⑤：上游 `LocalCache` 面降级，每次 compile 重解析，Deferred 注入式）。
- **CompiledPath**（对齐 `NopCompiledJsonPath`）：`expr`（getPathString）+ `segments`（getSegments），可复用于多 root。
- **执行入口**：`execute(cp, root)` → 全部匹配集（上游 `eval` + executeAll 面）；`eval_one`（上游 evalOne：列表取首、空 → None）；`eval_raw`（上游 execute 本体面：列表结果保留为 `VList`）；`query(expr, root)` 一步式（`NopJsonPath` 门面实态）。
- **JsonAccessor trait**（INV-J9，对齐 `JsonAccessor.java` 九方法面）：读面（get_property/has_property/property_names/is_map/is_array/size_of/get_array_item/get_type_name——缺属性 None = 上游 null 契约）+ **写面两写点声明**（set_property/set_array_item = 上游写路径 confined 点，本期交付实现降级拒绝，宿主后续 WI 经 trait 注入——Deferred 注入式）。`ValueAccessor` 单变体枚举零状态交付实现（上游 `NopJsonAccessor.INSTANCE` 面：VMap = map-like、VList = array-like、VNull 值 ≡ 不存在）。
- **严格访问错误面**：`require_array`/`require_object`/`item_at`——`TypeMismatch` 重指向 `ERR_JQ_NOT_ARRAY`/`NOT_OBJECT`/`INDEX_OUT_OF_BOUNDS`；`value_type_name` = 上游 `getTypeName`。
- 执行器（exec 包）直接遍历 Value；trait 是 parity 缝（上游 `JsonPathExecutor` 持 `JsonAccessor` 的架构面在单态 Value 域退化为直接遍历），读写点分离声明即在此。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 编译缓存 | `LocalCache` 1000 | 无（绑定约束⑤） | ⬇ 降级声明 |
| 写路径 | `set`/`remove` + 两写点 | trait 声明 + 交付实现 `UnsupportedFeature` | ⬇ 降级声明 |
| evalOne/eval/executeAll | `NopCompiledJsonPath` | `eval_one`/`eval_raw`/`execute` | ✅ 保真 |
| 错误映射 | `NopJqException` param 面 | `JPathError` 三变体 | ✅ 重指向 |

契约来源：plan Draft Review Record ②⑤；上游逐文件见 module README。
