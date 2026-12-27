# record — 最小记录编解码

`entropy-cloud/nop-serialization/record` 是记录（record）字段的行式编解码骨架，供后端持久化/交换面后续复用。

## 职责

- **有序字段行**：`RecordRow { names, values }`——字段名序与值序一一对应（记录字段序语义）；`RecordRow::of` / `get`。
- **定界行编码**：`RecordCodec { delimiter }`（默认 `|`）——`name1=value1<delim>name2=value2…` 单行 / `\n` 分隔多行。
- **值面复用 json codec**：字段值经 `Value::to_json`（repr 保真 + 字符串转义）编码——不另起数值谱系；解析面走 `@cjson.parse(preserve_number_repr=true)` + `@value.value_from_json`。
- **引号感知切分**：定界符在双引号串内（含 `\"` 转义）不切分。
- **错误域**：`RecordError` suberror（`RecordArityMismatch` / `RecordNonScalarValue` / `RecordBadValue`）；对象/数组值不可进行式记录（显式拒绝）。

## 契约来源

- 本计划 Phase 2 record 行（最小 API + 测试）；NOP 记录交换面语义留后端消费 WI 扩展。
