# nop-query/sqllib

sql-lib 兼容面（上游 `nop-persistence/nop-orm/sql_lib` @ `5b0e96ca` 投影）：`<query>`/`<sql>`/`<eql>`
三类 item 的参数绑定（scope 注入闭包）、item 注册表路由（`SqlLibManager.getSqlItemModel` /
双段 `invoke` 同形）、`buildQueryBean` 模板闭包、`QuerySqlItemModel` 方法路由（缺省
range 有值=findPage、findPage offset/limit 回写、exists 分支）、`SqlFiledRowMapper` 行映射
（'.' 列名复杂属性嵌套 + compute 计算字段）与结果形态投影（Map 行 / 单列 / 实体闭包）。
模板渲染（xpl）与真实 JDBC/ORM 会话执行 = 宿主；本包执行经 `exec` 包注入 `QueryRunner` /
`ModelResolver`（测试 stub 行集）。

## 不变式

- INV-SL1：注册表路由——全名最后一个 '.' 拆 className.itemName，无 '.' 报
  `EInvalidSqlName`；className → `/…/<classPath>.sql.lib` 路径（`buildSqlLibPathFromClassName`
  同形）；item 缺失报 `ESqlItemNotFound`；双段直取 = `SqlLibManager.java:163` 面。
- INV-SL2：invoke 路由——`<query>` 闭包出 QueryBean；method 缺省 range 有值=findPage
  否则 findAll；findPage offset/limit 回写（range 缺省 0/10）；MExists 走
  `exec.exists_by_query` 主查询边界（INV-QX5）；行映射列名序 = field label 序投影。
- INV-SL3：行映射——'.' 列名逐级嵌套 VMap；compute 字段后置求值，as 缺省 = name；
  shape：RMap=VMap 行 / RColumn 取列（缺失=VNull）/ REntity 实体闭包。
- INV-SL4：timeout 不在本面透传（INV-QX2 排除钉定；上游 sql-lib 执行链不消费 query.timeout）。
