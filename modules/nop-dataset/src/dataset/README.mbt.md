# dataset

`entropy-cloud/nop-dataset/dataset`：数据集包——`DataSet` trait（`pub(open)`；meta + 行数 + 按索引取行 = 探针 `IDataSet.java` + `record/IRecordInput.java` 的 eager 投影）+ `ArrayDataSet`（eager 内存实现，行即建即 detached）+ 变换算子：`limit`（`impl/LimitDataSet.java` maxCount 上限 + `LimitDataSet::limit` 单调收窄折叠）、`transform`（`impl/TransformedDataSet.java` 行级变换 + 可换 meta）、`cache_to_array`（`impl/DataSetCacheData.java` meta+records 物化——sql/range 持久化字段 = JDBC 宿主面降级）+ `to_arrays` 物化面。

**detach 语义 = eager 全 detached 降级**（Draft Review 裁决③）：上游惰性流式 detach → 本包所有实现行即建即 detached（`Row::is_detached` 恒 true），`cache_to_array` 为显式物化入口。流式/懒加载游标（hasNext/next/setFetchSize/skip）= 宿主降级。`IComplexDataSet` + rowmapper 子族 = Deferred（record-mapping 对接 WI）。
