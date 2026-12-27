# agg

`entropy-cloud/nop-dataset/agg`：聚合与排序包——**MoonBit 侧扩展，非上游保真**（Draft Review 裁决①：上游 65 文件 grep 零聚合/排序契约，上游实态 = 流式 JDBC ResultSet 包装 IRecordInput 族；本地设计决策在 module README 与 INV-A1 在案，任何下游文档不得标注「上游保真」）。

算子与钉定语义（裁决④）：

- `count`：非空计数（SQL COUNT(col) 面）。
- `sum`：VNull 跳过；全 Int → VInt；混合 Int/Dec 经 `promote`/`to_dec` 升 VDec；空集/全空 None；非数值非空值显式 `NonNumericAggregate`（本地裁决：不静默跳过）。
- `min`/`max`：VNull 跳过；同型比较（Int/Dec/Str，value_compare）；空集 None；跨型 raise `IncomparableColumns`。
- `avg`：分母 = 非空计数；恒 `dec_div` 固定 scale（`AVG_SCALE=4`，HALF_UP；Int 列同走 to_dec 升 Dec）；空组 None。
- `group_by`：键相等走 `value_eq`（数值感知、scale 不敏感——VInt(1) 与 VDec(1.0) 同组，跨型数值归组注记在案）；组序 = 首现序。
- `sort_rows`：多列 asc/desc（`SortSpec`）；同型可比（Int/Dec/Str），跨型（含 Int vs Dec）显式 `IncomparableColumnsError`（裁决④）；VNull 位序 = asc 首位/desc 末位（nulls-first-asc，本地裁决）；插入排序稳定。
