# schema — 声明式校验 schema + 驱动执行器（INV-V3 数据化第二步）

`entropy-cloud/nop-validate/schema` 是「先硬编码后数据化」的第二步：字段 → 规则列表的
声明模型 + schema 驱动校验执行器（对 nop-core Value/结构体字段面，嵌套对象点分路径）。
组合 `nop-core/value` + `nop-validate/error` + `nop-validate/rules`。

## 职责

- **声明模型**：`FieldSchema::of(name, rules)` 字段声明 + `ObjectSchema::of(fields)`
  对象声明 + `with_nested(name, child)` 嵌套对象 schema **不可变挂载**（返回新 schema，
  原对象不变）。
- **执行器**：`validate_object(schema, obj, prefix~, collector~)`——VMap 字段表逐字段
  取值执行声明规则（context = 本对象字段表，`When` 条件的兄弟字段面）；嵌套对象递归
  执行并推进路径前缀（`customer.name` 点分路径）。**嵌套缺失/非对象以空字段表承载**
  （显式声明：嵌套 required/length 规则在嵌套路径上报缺失错误，非静默跳过）。
  `validate_root(schema, root, collector~)` 顶层门面——非 VMap 根以空字段表承载。
  fail_fast collector 下首错经 nop-validate/error 桥接 raise；collect-all 下全部错误
  收集后返回。
- **路径面**：`join_path(prefix, name)` 点分拼接（error 包 `full_path` 的执行器侧对偶）。

## 保真 / 降级

| 面 | 上游职责 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| xmeta/record-mapping schema 校验本体 | 声明式 schema 全量（XML/XDEF 承载） | struct 声明模型（MoonBit 数据化形态） | ✅ 数据化第二步；XDEF 承载 → nop-xlang/nop-xdefs（Deferred） |
| 嵌套对象校验 | 嵌套 schema 递归 | `with_nested` + 递归执行 + 点分路径 | ✅ 语义保真；嵌套缺失 = 空字段表显式承载 |
| 条件必填 | `field.when + mandatory` | `When` 规则 + record context | ✅ 语义通用化 |
