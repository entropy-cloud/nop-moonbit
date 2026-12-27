# meta

`entropy-cloud/nop-dataset/meta`：数据集元数据包——`StdType` 类型标签（上游 StdDataType 名空间子集 boolean/int/long/double/decimal/string，其余标签构造即 `UnsupportedFieldType` 显式降级，裁决②）+ `FieldMeta`/`DataSetMeta`（列名/列序/类型标签）+ 大小写不敏感名索引（**首注册胜**，对齐探针 `impl/BaseDataSetMeta.java` putIfAbsent）+ `project`/`rename` 变换（对齐 `impl/ProjectDataSetMeta.java`/`impl/RenameDataFieldMeta.java`；`rename` 源序原位改名 = **MoonBit 侧扩展本地裁决**，非上游保真）+ `DataSetError` 域 suberror（上游 `DataSetErrors.java` 分类面投影）。

上游探针出处（只读）：`IDataSetMeta.java`/`IDataFieldMeta.java`/`impl/BaseDataSetMeta.java`/`impl/ProjectDataSetMeta.java`/`impl/RenameDataFieldMeta.java`（`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-kernel/nop-dataset/src/main/java/io/nop/dataset/`）+ `nop-commons/type/StdDataType.java`。裁决出处：plan Draft Review Record ②③。
