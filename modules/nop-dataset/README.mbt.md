# nop-dataset

`entropy-cloud/nop-dataset` 是 nop 平台 MoonBit 移植的数据集底座 module：DataSet/DataTable 行列类型（meta 列元 + 行契约）+ eager 内存数据集与变换算子 + 聚合/排序（**MoonBit 侧扩展**）。

## 包布局（`source = "src"`）

- `meta`（`entropy-cloud/nop-dataset/meta`）：`StdType` 类型标签（上游 StdDataType 名空间子集 boolean/int/long/double/decimal/string，其余显式 `UnsupportedFieldType` 降级）+ `FieldMeta`/`DataSetMeta`（列名/列序/大小写不敏感名索引——首注册胜）+ `project`/`rename` 变换 + `DataSetError` 域 suberror。
- `row`（`entropy-cloud/nop-dataset/row`）：`Row` trait 契约（按列序取值 → nop-core `Value`、列数、值数组、detached 标志）+ `get_by_name`/`to_map` 自由函数 + `ArrayRow`/`SingleColumnRow` 实现。
- `dataset`（`entropy-cloud/nop-dataset/dataset`）：`DataSet` trait（meta + 行数 + 按索引取行）+ `ArrayDataSet` eager 实现 + `limit`/`transform`/`cache_to_array` 变换算子 + `to_arrays` 物化面。
- `agg`（`entropy-cloud/nop-dataset/agg`）：**MoonBit 侧扩展**——count/sum/min/max/avg/group_by + 多列 asc/desc 排序（`SortSpec`）。

依赖方向：`meta` → nop-core/value；`row` → meta；`dataset` → row/meta；`agg` → row/meta（测试另依赖 dataset）。无外部 I/O 依赖，四后端可用。

## 上游契约来源（只读探针）

- 探针根：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-kernel/nop-dataset/src/main/java/io/nop/dataset/`（只读，零触碰）。
- 逐项出处：`IDataSet.java`（getMeta/isDetached/detach/toMapInput 面）、`IDataSetMeta.java`（isCaseInsensitive/getFieldCount/getFieldIndex/hasField/project/rename 面）、`IDataFieldMeta.java`（fieldName/stdDataType 最小面）、`IDataRow.java`（getObject/getFieldCount/isDetached/getFieldValues/toMap 面）、`record/IRecordInput.java`（limit/map/readAll 流式面）、`impl/LimitDataSet.java`、`impl/TransformedDataSet.java`、`impl/DataSetCacheData.java`、`impl/SingleColumnRow.java`、`impl/ProjectDataSetMeta.java`、`impl/RenameDataFieldMeta.java`、`impl/BaseDataSetMeta.java`（putIfAbsent 首注册胜名索引）、`nop-commons` `StdDataType.java`（类型标签名空间）。
- Draft Review Record 裁决①–④：`docs/plans/nop-kernel-runtime/2026-12-28-0500-wi4-nop-dataset-plan.md`。
- 包命名与发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §3/§4/§6；module 职责行：`docs/architecture/nop-moonbit-module-map.md` §6.1 `nop-dataset`。

## 扩展 vs 上游保真声明（裁决①）

**聚合与排序（src/agg 全部）是 MoonBit 侧本地设计扩展，不是上游保真**：上游 `nop-dataset` 65 个 Java 文件 grep 零聚合/排序契约（上游实态 = 流式 JDBC ResultSet 包装的 IRecordInput 族，聚合属查询/ORM 上层面）。本包语义钉定见 INV-A1 与 plan Draft Review Record 裁决④。下游任何文档不得将 agg/sort 标注为「上游保真」。

本地设计决策（README 在案）：`rename` 列序钉定源列序原位改名（上游 LinkedHashMap 宿主 Map 迭代序不可移植，`Array[(String,String)]` 传参消解 nondeterminism）；`to_map` 同名键后写胜（MoonBit Map 无序，键集保真）；group_by 组序 = 首现序（线性扫描，O(n·g)，避免宿主 hash 序）；`sort_rows` 插入排序稳定（同键保输入序）；avg 固定 `AVG_SCALE=4`；ArrayRow 越界返回 VNull。

## 契约保真/降级表

| 上游面 | Java 形态 | MoonBit 本 module 面 | 判定 |
| --- | --- | --- | --- |
| `IDataSetMeta`/`IDataFieldMeta`/`BaseDataSetMeta` | 列元 + putIfAbsent 名索引 + project/rename | `meta` 包：`StdType` 子集标签（其余 `UnsupportedFieldType` 降级）、首注册胜索引、`project`（投影内下标 + hasField 不委托源）、`rename`（源序原位改名——本地裁决） | ✅ 契约面保真（类型标签子集化降级在案） |
| `StdDataType`（nop-commons 30+ 枚举值） | 全名空间 + Java Class 映射 | 子集 boolean/int/long/double/decimal/string；其余标签构造即 `UnsupportedFieldType`（裁决②） | ⚠️ 子集降级（显式，不静默） |
| `IDataRow`/`BaseDataRow`/`MapDataRow` | 可写行（IDataParameters 写面 + isReadonly） | `row` 包：不可变行（构造即定只读，无写入 API）；值域 nop-core `Value` | ✅ 只读契约保真；写面 = 宿主降级 |
| `SingleColumnRow` | fieldCount=1、越界 null、readonly | `row.SingleColumnRow`：同语义（index≠0 → VNull、不可变即只读） | ✅ 保真 |
| `IDataSet`/`IRecordInput` | 流式游标（Iterator/hasNext/next/skip/setFetchSize） | `dataset.DataSet` trait：meta + 行数 + 索引取行（eager 投影）；流式/懒加载游标 = 宿主降级 | ⚠️ eager 全 detached 降级（裁决③） |
| `detach`/`isDetached` | 惰性脱离（`toDetachedDataRow` 逐行物化） | 所有实现行即建即 detached（内存行恒 true）；`cache_to_array` = 显式物化入口 | ⚠️ eager 全 detached 降级（裁决③） |
| `LimitDataSet` | maxCount 上限 + limit 收窄折叠 | `dataset.limit` + `LimitDataSet::limit` 单调折叠 | ✅ 语义保真（eager 形态） |
| `TransformedDataSet` | 行级 Function + meta 换面 | `dataset.transform`（transformer + 可选 meta） | ✅ 语义保真 |
| `DataSetCacheData` | meta + sql/range + records 持久化缓存 | `dataset.cache_to_array`：meta + records 物化；sql/range = JDBC 宿主面降级 | ⚠️ 核心面保真（宿主字段降级） |
| `ProjectDataSetMeta`/`RenameDataFieldMeta` | 投影/改名视图 | `meta.project`/`meta.rename` | ✅ 保真（rename 列序本地钉定） |
| binder（DataParameterBinder 族）/`IDataParameters` | JDBC 参数读写交互面 | 宿主降级（本 module 无写入 API） | ❌ 宿主（binder family = host） |
| record input/output（IRecordInput 泛型族/IRecordResourceMeta/header/trailer 元） | record-mapping 交互面 | Deferred 到 nop-record-mapping 对接 WI | ⏩ Deferred |
| `IComplexDataSet` + `IRowMapper`/rowmapper 子族 | 复合数据集 + 行映射 | Deferred（裁决③） | ⏩ Deferred |
| 聚合/排序 | 上游无此契约面（65 文件 grep 零命中） | `agg` 包全量——**MoonBit 侧扩展，非上游保真**（裁决①④） | ✨ 本地扩展（声明在案） |

依赖边：`meta` → `entropy-cloud/nop-core/value`（`Value`/`Dec`/算子出口）；其余如包布局。四后端可用，无宿主 I/O。
