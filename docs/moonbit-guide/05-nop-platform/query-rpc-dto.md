# 查询（DQL）、RPC 与 DTO/JSON

> 何时读我：要移植 Nop 的查询模型（主子表对齐）、跨进程 RPC 契约，或设计 MoonBit 的 DTO/JSON 序列化时。
> 证据：`~/app/nop-entropy/docs-for-ai/02-core-guides/dql-query.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/rpc-and-distributed-rpc.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/dto-json-and-message-beans.md`。`[S]` 官方文档。

## 1. 三层查询体系

| 方式 | SQL 类型 | 描述 | 执行器 |
| --- | --- | --- | --- |
| `<sql>` 原生 SQL | `sql` | 原生 SQL 文本，透传 JDBC | `IJdbcTemplate` |
| `<eql>` 实体查询 | `eql` | EQL 文本，实体/属性名映射 + JOIN 展开 | `IOrmSession` |
| `<query>` DQL | `query` | `QueryBean` 结构化查询，支持主子表维度对齐 | `MdxQueryExecutor` |

DQL 是最高层抽象：用 `QueryBean` 描述“查什么、怎么聚合、按什么维度对齐”，框架自动拆成多个子查询、执行后内存合并。

## 2. QueryBean 模型

```java
public class QueryBean {
    String sourceName;          // 主实体 (FROM)
    List<QueryFieldBean> fields;
    List<QuerySourceBean> joins;
    TreeBean filter;            // WHERE 条件树
    List<OrderFieldBean> orderBy;
    List<GroupFieldBean> groupBy;
    List<String> dimFields;     // 维度对齐字段
    long offset, int limit;
    boolean distinct;
    Integer timeout;
    boolean disableLogicalDelete;
}
```

`QueryFieldBean`：`name`（字段）、`owner`（空=主表，非空=子表别名/关联属性）、`aggFunc`（count/sum/avg/min/max）、`alias`、`label`。

三种使用方式：Java API 编程构建、`sql-lib.xml` 的 `<query>` 标签、GraphQL/REST 经 `CrudBizModel`。

## 3. 主子表维度对齐（DQL 核心算法）

当字段设置了 `owner`，它属于子表。`MdxQueryExecutor` 的流程 `[S]`：

```
QueryBean（含 owner 字段）
  → MdxQuerySplitter.split() → 主查询 + N 个子查询
      主查询: sourceName + 无 owner 字段 → SQL → JDBC
      子查询: owner=关联属性 → 取 ORM 关联配置 → SQL → JDBC
  → 内存 Hash Join：按 dimFields 对齐
      主表每行建 Map<dimValue, Map<String,Object>>
      子表按 dimValue 匹配后合并字段
```

必须记住的坑（全部来自 owner doc）：

- **主查询属性透传**：`MdxQuerySplitter.getMainQuery` 复制 `QueryBean`，只有显式复制的属性才会到 SQL。清单：`name`、`sourceName`、`filter`、`cursor`、`groupBy`、`orderBy`、`limit`、`offset`、`distinct`、`leftJoinProps`、`disableLogicalDelete`。漏抄会静默丢语义（如漏 `distinct` 产生重复行）。新增属性必须同步补进 `getMainQuery`。
- **`groupBy` 是复制不是透传**：`addGroupField` 会就地追加，直接传引用会改写调用方集合。
- **结果字段名必须唯一**：主表/子表字段写进同一个 `Map<String, Object>`，`getLabel()` 不含 owner。冲突会静默互相覆盖；现在 `MdxQuerySplitter` 直接抛 `nop.err.orm.query-duplicate-field-label`，给其中一个字段设 `alias` 即可。
- **不支持的字段属性**：`QueryFieldBean.expression` / `formula` / `QueryBean.aggregates` 在 MDX 通道没有消费方，设置即抛 `nop.err.orm.query-unsupported-field-attr`。
- **分页优化**：主表先分页，子表只查当前页维度值。维度过滤的三条约束：SQL NULL 保留为 `null`（不归一成 `""`）；`IN` 列表按 `nop.core.sql.in-list-max-size`（默认 1000）分片；主表结果为空时跳过全部子查询。
- **维度字段自动推断**：主表无显式 `dimFields` 且无聚合 → 主键；有 `GROUP BY` → GROUP BY 字段；全聚合且无 GROUP BY/dimFields → 全局聚合，不推断维度（此时声明子表字段会抛 `nop.err.orm.query-no-dim-fields`）。
- **`existsByQuery` 只判定主查询**：子表字段是投影，不是行过滤；要按子表条件排除主表行，把条件写进主查询 filter，或用 `findListByQuery` 后自行判断。

## 4. RPC 三层调用模型

`rpc-and-distributed-rpc.md` `[S]`：

1. **基本 HTTP（进程内）**：普通的 REST/HTTP 调用。
2. **类型化 RPC（跨进程）**：`IRpcService` / `IRpcServiceInvoker`，接口契约明确。
3. **分布式 RPC 代理（HTTP 网关）**：`/px/` 组合路径，`serviceName` + `opName`。

要点：`/px/` 的 serviceName/opName 组合规则、合法性校验、配置步骤、HTTP 异步架构、RPC token 转发。

## 5. DTO、JSON 与 Message Bean

`dto-json-and-message-beans.md` 的默认规则 `[S]`：

- 实体能表达的数据优先用实体；多字段返回用 `@DataBean` DTO；不要用 `Map<String, Object>` 当复杂返回值。
- DTO 放置：`*-api/` 只放**外部 RPC 接口**；局部 DTO 放 `*-dao` 的 `dto/` 子目录或 `*-service/`。
- Message Bean 风格（带 `@PropMeta` 的不可变消息对象）用于跨进程消息/事件。
- JSON/YAML 的默认入口与 `@json` 一致；`@PropMeta` 与 Jackson 注解的用法见 owner doc。
- 常见坑：字段可见性、默认值、Option/Null 的区分、循环引用。

## 6. MoonBit 映射

| Nop/Java | MoonBit |
| --- | --- |
| `QueryBean` | `struct QueryBean { source : String; fields : Array[QueryField]; filter : Expr?; dim_fields : Array[String]; ... }` |
| `QueryFieldBean` | `struct QueryField { name : String; owner : String?; agg : AggFunc?; alias : String? }` |
| `MdxQuerySplitter.split` | 纯函数 `fn split(q : QueryBean) -> (QueryBean, Array[QueryBean])` |
| 内存 Hash Join | `Map[DimValue, Map[String, Value]]` 合并 |
| `dimFilter` 生成 | 纯函数 + `IN` 分片 |
| `IRpcService` | `trait RpcService { fn call(Self, op : String, req : Bytes) -> Bytes raise }` |
| DTO | `struct XxxDto { ... }` + `#derive(ToJson, FromJson)` 或手写 |
| Message Bean | 不可变 struct + 显式构造器 |
| HTTP/网关/服务发现 | 宿主 |

DQL 的 split/merge 是**完全可离线测试**的算法：给一个 `QueryBean`，断言拆分出的主/子查询与合并结果。这应是移植的第一优先级。

### 6a. MoonBit 交付对照（nop-query）

`modules/nop-query/` 承载本节 DQL 面 + sql-lib 面（model/exec/sqllib 三包）：

| Nop | MoonBit |
| --- | --- |
| `MdxQuerySplitter.split`/主子表拆分/维度推断 | `exec` 包 `split`/`infer_main_dims`（INV-QM5 三规则） |
| `MdxQueryExecutor` 内存 Hash Join 合并 | `exec` 包 `execute`（dimIndex 对齐、IN 分片 1000、NULL 保留） |
| `DaoQueryHelper.queryToCountSql` | `exec` 包 `query_to_count_sql`（fields/orderBy/limit/distinct/timeout 不进 count 形） |
| `OrmEntityDao.existsByQuery` | `exec` 包 `exists_by_query`（只判主查询——子表字段是投影不是行过滤，子查询不构造不执行） |
| `SqlLibManager.getSqlItemModel`/双段 invoke | `sqllib` 包 `get_sql_item`/`get_sql_item_at`（全名最后一个 '.' 拆分 + `/…/<classPath>.sql.lib` 路径形） |
| `SqlLibManager.buildQueryBean`/`QuerySqlItemModel.invoke` | `sqllib` 包 `invoke`（`<query>` 模板闭包出 QueryBean；method 缺省 range 有值=findPage 否则 findAll；findPage offset/limit 回写，range 缺省 0/10） |
| `SqlFiledRowMapper.mapRow` | `sqllib` 包 `map_row`（'.' 列名嵌套 + compute 计算字段 + as）+ 结果形态 `RMap`/`RColumn`/`REntity` |
| `FilterBeans` FILTER_OP_* → TreeBean | `model` 包 `filter_to_cond`（可直映集合投影 Cond；非直映集合显式报错） |
| `QueryBean.timeout` | 模型字段保留；split/count/exists SQL 无承载位（sql-lib 执行链不消费） |
| `CrudBizModel` biz 方法面 | 不在本 module（service-runtime 面单独交付）；本 module 仅 query/store 面 |

模板渲染（xpl）与真实 JDBC/ORM 会话执行 = 宿主；执行经注入 `QueryRunner`/`ModelResolver` 闭包离线测试（stub 行集）。

## 7. 移植优先级

1. `QueryBean` 模型 + `split` + 维度推断 + 维度过滤（纯算法）。
2. 内存 Hash Join 合并 + 字段名冲突检测。
3. DTO/JSON 编解码与 `@PropMeta` 等价物。
4. RPC 契约模型（trait + 消息结构）。
5. EQL/SQL 生成（见 `persistence-and-orm.md`）。
6. HTTP/网关/服务发现（不移植）。

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 拆分后忘记复制查询属性 | 按透传清单逐项核对 |
| 直接共享 `groupBy` 引用 | 复制列表 |
| 忽略 label 冲突 | 唯一字段名或 alias |
| 维度 NULL 归一成空串 | 保留 NULL |
| `IN` 列表一次塞入 | 按上限分片 |
| 主表为空仍查子表 | 提前返回 |
| 用 `existsByQuery` 过滤子表 | 条件写主查询 |
| DTO 放错模块 | `*-api` 只放外部 RPC 接口 |

## 9. 证据

- `~/app/nop-entropy/docs-for-ai/02-core-guides/dql-query.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/rpc-and-distributed-rpc.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/dto-json-and-message-beans.md`
- 持久化与 EQL：`persistence-and-orm.md`
- 服务框架：`service-framework.md`

> MoonBit 交付对照：QueryBean 主子表对齐=`modules/nop-query`；RPC 契约+/px/ 规则+headers 载体=`modules/nop-rpc`；HTTP/网关=宿主。
