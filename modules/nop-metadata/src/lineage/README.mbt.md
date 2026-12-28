# lineage 包

SQL 血缘抽取闭面投影包：scoped SQL-subset AST（INV-ML1）+ 列→源表列映射
（INV-ML2）+ transformType 三值分类（INV-ML3）+ CTE 递归穿透与环路守卫
（INV-ML4）+ 显式错误面（INV-ML5）+ 边集投影 NopMetaLineageEdge（INV-ML6）+
标签传播闭包（INV-ML7）。契约来源：
`nop-metadata/nop-metadata-service/src/main/java/io/nop/metadata/service/lineage/`
下 SqlColumnLineageExtractor.java（604 行）+ SqlSourceEntityExtractor.java +
SqlTableReference.java + ColumnLineageCandidate.java；
`nop-metadata-dao/.../entity/_gen/_NopMetaLineageEdge.java`；
LineageTagPropagationProcessor（探针
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。

- AST 闭集（INV-ML1）：`Expr{Column/Lit/Func/BinOp/Star}` +
  `SelectStmt{distinct/select_items/from_tables/where_cond/ctes}`——镜像上游
  io.nop.orm.eql 形状（SqlSelect/SqlExprProjection/SqlColumnName/
  SqlAggregateFunction/SqlSingleTableSource/SqlSelectWithCte）；FROM 子查询
  派生表/GROUP BY/ORDER BY/HAVING/LIMIT/OFFSET/UNION = 闭集外显式
  EUnparseable。
- 列→源映射（INV-ML2）：手建 alias|表名(lower)→simpleTableName 作用域
  （上游禁用 getTableSource()/getResolvedOwner()——parse 后为 null）；未限定
  名单表回落、多表 → unresolved（不猜测，闭裁决 (a)③）。
- transformType 三值（INV-ML3）：direct=Column / aggregated=COUNT·SUM·AVG·
  MIN·MAX 内 / derived=其余表达式；表达式列 walk 出 N 列产 N 边；
  置信度 direct=1.0 / aggregated=0.8 / derived=0.6（本项目投影）。
- CTE 穿透（INV-ML4）：NamedSourceMap（cte 名(lower)→输出列→源引用列表）
  递归穿透（含嵌套/兄弟 CTE），resolving 名集合环路守卫；WITH RECURSIVE
  整体 EWithRecursiveUnsupported。
- 错误面（INV-ML5）：`LineageError` 五变体——空 SQL/多语句/非 SELECT/
  不可解析/WITH RECURSIVE，全显式抛。
- 边集投影（INV-ML6）：`LineageEdge` 九字段闭面（source/target Entity/Column、
  transformType/Expr、lineageSource、confidence、pipelineId）——上游无内存图
  结构，图=边集合投影；SELECT * / 纯字面量 → unresolved 显式清单不伪造。
- 标签传播闭包（INV-ML7）：`tag_propagation` 沿边定点迭代扩散至传递闭包
  （LineageTagPropagationProcessor 语义投影）。

零 import（闭裁决 (e)：上游血缘解析来自 nop-orm-eql 非 nop-eql，本包自建
镜像 AST；moon.mod 按 owner 行声明 nop-core+nop-eql，两包实测零消费——
按 WI11 口径登记「声明未消费」）。
