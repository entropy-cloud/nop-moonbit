# val 包

动态实体校验投影包（闭裁决 (c) 六条源点）+ 真/虚表读写投影形状
（闭裁决 (d)）。契约来源：`nop-dyn/nop-dyn-dao/.../model/DynEntityMetaToOrmModel.java`
（:190-194/:381-385/:415-418/:429/:441-490/:492-514/:553-558；
transformEntityModel :185-212；buildVirtualEntityModel :359-419）
+ 逆向 `OrmModelToDynEntityMeta.java` :52-99 + nop-commons `StdSqlType.java`
（allowPrecision/allowScale 矩阵 + fromStdName 别名集）。探针
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`。

- INV-DV1 `StdSqlType` 自建小闭集（28 成员，闭裁决 (e)：类型名投影，不带
  nop-commons）：`allow_precision`/`allow_scale` 矩阵（仅 DECIMAL 双允许；
  DECIMAL/CHAR/VARCHAR/BINARY/VARBINARY 允许精度）、`std_data_type` 投影、
  `from_std_name`（全名精确匹配 + INT/TEXT/NUMBER/BOOL 四别名，大小写敏感）、
  `resolve_std_sql_type` 未知名显式抛 `EUnknownStdSqlType`（:553-558）。
- INV-DV1 `default_precision`：DECIMAL=38 其余=100（:486-490，源注释「避免
  VARCHAR(1) 截断」）；`is_valid_sql_name` 白名单（:492-502：非空；首位
  [a-zA-Z]；后续 [a-zA-Z0-9_]）；`check_default_value` 五禁符（:504-514：
  \n \r `;` `--` `/*`，空值放行）。
- INV-DV2 `project_column`：命名白名单 → 默认值 → 类型解析 → precision/scale
  缺省 → domain 覆盖（:456-480：domain 有值时以 domain.stdSqlType 重置
  类型+精度，stdDomainName 覆盖 stdDomain）。`camel_to_underscore` 列 code
  投影。
- INV-DV3 `project_entity`/`EntityProjection`：真表=列集 + 六标准列 +
  propId 顺序重排（normalizePropIds :218-223）；虚表=共享表 + nopObjType
  过滤 + dynPropMapping 校验（:381-385 不存在列显式抛）+ 别名映射后
  sysTag（:388-392「列声明为内部字段，对外暴露只有 alias」）+ STD_PROPS
  跳过（:394-396）+ extFields EAV 别名（propPath=`extFields.<name>.<stdDataType>`
  :412-419）。sid 强制主键（:199-201）。
- INV-DV4 `backfill_m2m_relations`：mappingTable→m2m 关系对回填（逆向
  :70-97 投影，槽位按实体名字典序）。

**枚举校验边界**：上游无字段级枚举校验——dictName 仅作列标注投影
（:435 同层），枚举值运行时校验=宿主 dict 层（闭裁决 (c)）。
**读写运行时=宿主**：本包投影为纯 struct 形状；ORM 持久化/租户缓存/DCL
装载=宿主或 ISS-0009 域（闭裁决 (d)/(f)）。零 import（闭裁决 (e)）。
