# nop-dbtool/sync

表结构比较 + 同步 SQL 文本生成（INV-SY1~SY8 见 `sync.mbt` 头注）。上游锚：
`nop-entropy-master@5b0e96ca` `diff/OrmModelDiffer.java`（151L）+
`diff/OrmDbDiffer.java`（665L；DdlSqlCreator=ISS-0009 范围外不可移植）。

## 投影面

- `compare(before, after)`（INV-SY1）：复用 WI3 `diff_models` 封闭八操作；
  rename/类型变更/PK 变更/删 UK/删 FK 响亮 `OrmModelError::EUnsupportedOp`。
- `sync_ddl(before, after, dialect)`（INV-SY2~SY7）：表 add → update → remove
  档序；update 表内 = add 列 → drop 索引 → drop 唯一键 → drop 列 →（列 modify
  响亮 EUnsupportedOp）→ add 唯一键 → add 索引；索引删除忽略（INV-SY3）；UK
  constraint 键 + 空 constraint 跳过 + update=drop+add（INV-SY4）；无用差过滤
  （INV-SY5：name/stdDataType 忽略、displayName/comment 空优先级互斥消解、
  UK/Index name/comment/unique-only 无 DDL）；defaultValue 函数名按名归一
  （INV-SY6）；语句发射复用 WI3 `apply_diff` 单操作面 + 私有 DROP CONSTRAINT
  （INV-SY7）；零 I/O，执行归宿主（INV-SY8）。

## 差异登记

- 列 modify（上游 modifyColumn）与列类型变更 = 响亮降级（README module 表行）；
  rename 配对（fork 增强 3 文件）与分片展开不移植（同表）。
- 实体键 = 归一表名（上游 entity key=tableName）；列键 = 归一列名（上游
  code 角色 → 本投影 name 承担，code/name 属性拆分不适用——列改名在键位
  投影下 = remove+add 列 DDL，与上游 code 键行为同形）。

测试：7 test 块（compare 八操作/响亮、档序精确序列、无用差矩阵、类型变更+
modify 响亮、UK drop+add/删除/空 constraint、索引删除忽略+update drop+add、
defaultValue 归一 + 表名归一匹配）。
