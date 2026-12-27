# row

`entropy-cloud/nop-dataset/row`：行契约包——`Row` trait（`pub(open)`；按列序取值 → nop-core `Value`、列数、字段值数组、detached 标志，对齐探针 `IDataRow.java` 最小面）+ `get_by_name`/`to_map` 自由函数（trait 对象面；`to_map` 对齐 `IDataRow.toMap` 默认方法——同名键后写胜为 MoonBit Map 无序下的本地裁决）+ `ArrayRow`（数组行，越界返回 VNull）+ `SingleColumnRow`（对齐 `impl/SingleColumnRow.java`：fieldCount=1、index≠0 → VNull、detached=true、不可变即只读）。

只读契约声明：上游 `IDataRow` 的 isReadonly/setReadonly + `IDataParameters` 写面属 JDBC binder 交互面 = 宿主降级；本包行不可变（构造即定只读），无写入 API、无静默写降级。eager 全 detached 降级声明（裁决③）在 module README 降级表。
