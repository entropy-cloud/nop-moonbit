# nop-dbtool/meta

数据库元信息封闭容器 + 私有探测契约（INV-B1~B4 见 `meta.mbt`/`probe.mbt` 头注）。
上游锚：`nop-entropy-master@5b0e96ca` `nop-dbtool-core/.../DataBaseMeta.java`（141L）+
`TableSchemaMeta.java`（32L）+ `discovery/jdbc/JdbcMetaDiscovery.java`（664L=宿主）。

## 投影面

- `DataBaseMeta`（INV-B1，Closed Adjudication ①）：上游 141L 逐字段——产品/驱动
  四文本位、schemas=TableSchemaMeta{catalog,schema} 列表、四能力旗、tables 按
  tableName 键控（add_table 覆盖 = 上游 put 语义）；`to_orm_model()` = 上游
  init() 聚合投影（插入序）。表/列/UK/Index struct = 复用 WI3 nop-orm-model 面，
  不建独立清单。上游无 InMemoryDbMeta/IDbMeta（grep 零）——内存构造即
  DataBaseMeta 直接装配。
- `DbProbe`（INV-B2，priv trait）：probe → DataBaseMeta raise DbToolError；
  JDBC 反向发现 = 宿主适配；测试 stub = 固定 catalog 装配。
- `normalize_table_name`/`normalize_col_name`（INV-B3）：固定小写投影（上游
  per-dialect 大小写配置面降级，module README 登记行）。
- `DbToolError`：EUnsupportedOp/EProbe/EModelFailed 单谱系。

测试：4 test 块（容器构造/覆盖语义、to_orm_model 聚合、归一双方言、probe stub
与空目录响亮）。
