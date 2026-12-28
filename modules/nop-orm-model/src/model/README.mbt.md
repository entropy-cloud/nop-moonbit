# nop-orm-model/model

ORM 模型封闭 struct 面包。上游探针钉（path@commit 存在且为 HEAD 祖先形，
ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master
@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下
`nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/`（_gen 字段集 =
逐字段上位源，裁决①）。

## 投影面（INV-M1~M9 见 `sqltype.mbt`/`model.mbt` 头注）

- 私有枚举 `SqlType`/`DataType`（不进 mbti）：28 对 verbatim 正向
  （`default_data_type_name`，INV-M1）+ 反向回退首对（`default_sql_type_name`，
  INV-M2；FLOAT/REAL 非对称 README 登记）；WI9a 别名折叠（`resolve_sql_type`，
  INV-M3）；精度/标度位（`allow_precision`/`allow_scale`，INV-M4）；未知名响亮
  `EUnknownType`（INV-M5）。
- 封闭 struct 族：`OrmColumnModel`（23 字段）、`OrmEntityModel`（30 core 字段）、
  `OrmUniqueKeyModel`（6）、`OrmIndexModel`（6）/`OrmIndexColumnModel`（2）、
  `OrmJoinOnModel`（4）、`OrmToOneRelationModel`（13+2）/`OrmToManyRelationModel`
  （13+3）经 `OrmRelation` enum 求和、`OrmModel` 容器（entities+relations）。
- 重复检测（INV-M7）：`add_entity`/`add_column`/`add_index`/`add_unique_key`/
  `add_relation` 重复名响亮 `EDuplicate*`；`OrmColumnModel::new` 类型双位同步
  （INV-M8）。
- 错误面 `OrmModelError` suberror（含 `EUnsupportedOp` 单谱系构造位
  `OrmModelError::unsupported` 与 `require_entity` 的 `EUnknownEntity` 位）。

## 差异登记

- `lazy` xml 位因保留字落 `lazy_load` 字段名（xml name: lazy 语义不变）。
- defaultValue/fixedValue 载体 = `@vae.Value`（nop-core 真消费，裁决⑤）。

测试：9 test 块（双向矩阵/别名/未知路径/精度标度/列构造/实体容器/重复检测/
关系族/错误面构造完备性）。
