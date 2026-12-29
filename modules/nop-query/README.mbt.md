# nop-query

`entropy-cloud/nop-query` 是 nop 平台 MoonBit 移植的结构化查询 module：QueryBean 模型面（`nop-api-core` beans/query 逐字投影）、主子表拆分（MdxQuerySplitter 算法移植）、维度对齐与内存 Hash-Join 合并（MdxQueryExecutor 算法移植）——纯逻辑面；SQL 执行经注入 `QueryRunner` trait（测试 stub 行集），真实执行 = 宿主。

## Derivation

- 算法来源：上游 `nop-persistence/nop-orm/src/main/java/io/nop/orm/mdx/MdxQuerySplitter.java` 与 `MdxQueryExecutor.java`（探针 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，实测为 worktree HEAD `43705cac` 祖先，ISS-0045 形钉定于 plan Current Baseline）——split/合并/dimValue 归一/IN 分片/空主表跳过算法同形移植，零 Java 转写。
- 模型来源：`nop-kernel/nop-api-core/src/main/java/io/nop/api/core/beans/query/{QueryBean,QueryFieldBean,QuerySourceBean,OrderFieldBean,GroupFieldBean}.java`（同 pin）逐字段投影。
- 上游 `nop-query` 直挂包不存在（Evidence 锚 = `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md` §2/§3，ISS-0045 形）。

## 包布局（`source = "src"`）

- `model/`（INV-QM1~QM5 见 `model.mbt` 头注）：QueryBean 族结构投影、透传清单封闭常量（11 项）、校验序封闭（aggregates→expression→formula→label 唯一）、label 派生（alias ?? aggFunc(name) ?? name）、主查询维度推断三规则、`QueryModelError` 错误面。
- `exec/`（INV-QX1~QX4/QX5/QE1~QE4/QS1/QC1 见头注）：`ModelResolver` 注入面（主键列 + 一对多关联投影）、split（主查询 + N 子查询）、dimValue 字符串归一（NULL 保留）、单维度 IN 分片 1000 + isNull 分支、多维度 OR-of-AND、空主表跳过、`QueryRunner` 注入执行驱动、SQL 生成分派（非聚合 = nop-eql Select 面；聚合主查询 = 本包合成）、count 优化面（`query_to_count_sql`，DaoQueryHelper.queryToCountSql 同形）、`exists_by_query` 只判主查询边界（OrmEntityDao.existsByQuery 同形，子查询不构造不执行）。
- `sqllib/`（INV-SL1~SL4 见 `sqllib.mbt` 头注）：sql-lib 兼容面——`<query>`/`<sql>`/`<eql>` 三类 item、注册表路由（全名最后一个 '.' 拆分 + `/…/<classPath>.sql.lib` 路径形，SqlLibManager 同形）、`buildQueryBean` 模板闭包（scope 注入）、方法缺省路由（range 有值=findPage 否则 findAll；findPage offset/limit 回写，range 缺省 0/10）、`SqlFiledRowMapper` 行映射（'.' 列名嵌套 + compute 计算字段 + as）、结果形态投影（RMap/RColumn/REntity 实体闭包）、exists 分支走主查询边界。

## 保真/降级表

| 面 | 形态 |
| --- | --- |
| QueryBean 族字段面 / split / 合并 / 维度推断 / 校验序 | 保真（上游同形移植；偏差见下注记） |
| JDBC/真实 SQL 执行（上游 `IOrmTemplate`） | 注入 `QueryRunner` trait + 宿主适配（测试 stub 行集） |
| ORM 关联配置真实解析（上游 `IEntityModel.getRelation`） | 注入 `ModelResolver` trait（主键列/关联投影） |
| GraphQL/REST 查询通道 | 宿主（后续 WI） |
| sql-lib.xml `<query>`/`<sql>`/`<eql>` 解析（xpl 模板渲染） | 注入模板闭包（`query_source`/`text_source`）+ 注册表路由投影；真实资源装载 = 宿主 |
| `existsByQuery` 面 | 已交付：只判主查询边界（子表字段是投影不是行过滤；子查询不构造不执行） |
| Filter TreeBean 操作族 → Cond | 可直映集合（比较六操作/in/like/contains/startsWith/endsWith/isNull/notNull/and/or）投影；非直映集合（not/between 族/blank 族/regex/sql/alwaysTrue/alwaysFalse）显式报错，不静默丢弃 |
| count 优化面 | `query_to_count_sql`（fields/orderBy/groupBy/limit/offset/distinct/timeout 不进 count 形） |
| `filter` TreeBean 载荷 | nop-eql `Cond` 承载（⑥裁决：维度过滤直接复用 Cond/Expr 面） |
| `QueryFieldBean.expression`（上游 TreeBean）/ `QueryBean.aggregates`（上游 List） | 存在性 Bool 承载（validate 即报 query-unsupported-field-attr，无载荷语义；上游 checkFieldAttr/split 同判） |
| 工具链保留字偏差 | `alias` 为保留字：`QueryFieldBean.alias→alias_name`、`QuerySourceBean.alias→join_alias`、局部变量/形参改 `owner_alias`（JSON 键面不变） |
| `timeout` | 模型字段保留；split 产物无字段位（透传清单明确排除） |

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-query && moon test --target all  # 成员级四后端
```

包级 41 test 块（model 14 + exec 19 + sqllib 8），四后端绿；`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
