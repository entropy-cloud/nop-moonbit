# nop-orm-model/ddl

DDL 生成 + 迁移 diff 包（**私有发射**，裁决③；上游真源 `DdlSqlCreator.java` +
方言 `ddl.xlib` 模板在 ISS-0009 范围外 module，不可移植复用）。上游探针钉
（path@commit 存在且为 HEAD 祖先形，ISS-0045）：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
下 `nop-persistence/nop-orm/src/main/java/io/nop/orm/ddl/DdlSqlCreator.java` +
`_vfs/nop/orm/xlib/ddl/ddl_*.xlib` + `nop-persistence/nop-db-migration/.../diff/
DefaultSchemaDiffProvider.java`。

## 投影面（INV-D1~D5 见 `ddl.mbt`/`diff.mbt` 头注）

- `create_table(model, entity, dialect)` → `[CREATE TABLE ..., CREATE [UNIQUE]
  INDEX ...]` 语句数组；`drop_table`/`drop_index` 辅助。
- `diff_models(before, after)` → 封闭八操作 `DiffOp` 数组；表 rename/列类型
  变更/PK 变更/删唯一键/删外键 = 响亮 `OrmModelError::EUnsupportedOp`（裁决④；
  上游 `ERR_DB_MIGRATION_SCHEMA_DIFF_TABLE_RENAME` 绝不 drop+create 同构）。
- `apply_diff(ops, dialect)` → 稳定档序文本数组（drop table < create table <
  列 < unique/FK < 索引；INV-D4）。

## 差异登记

- 方言矩阵 = MySql/Postgres 先行（nop-eql `Dialect` 现有两方言），标识符引用
  复用 `Dialect::quote_ident`；WI9b 两 LOCAL_TIME_ZONE 与 ARRAY/OTHER/ANY 无
  方言形态 → 响亮 EUnsupportedOp，绝不渲染猜测 SQL（INV-D2）。
- `SqlDesc{sql, values}` 零参载体可选面本版不落（DDL 无绑定参数，module README
  登记）；`gen_sql` pub face 不扩。
- 新表 `AddTable` 载荷自含全量结构（PK/UNIQUE 进表语句，索引由 AddIndex 档
  统一发，FK 恒由 AddForeignKey 操作承载——INV-D3 单点面）。

测试：11 test 块（双方言形状/方言类型点位/无猜测发射/八操作矩阵/DropIndex/
五响亮位/apply 档序/加表载荷/FK 未知实体）。
