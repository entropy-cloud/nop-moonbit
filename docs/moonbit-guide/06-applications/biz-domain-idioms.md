# 业务域惯用法：把 Nop 业务域映射到 MoonBit

> 何时读我：要把 ERP/IoT 的一个业务域（实体、服务、状态机、审批、凭证、成本、规则）移植或重新设计成 MoonBit kernel 时。
> 证据：`~/app/nop-app-erp/{README.md,docs/architecture/*}`、`~/app/nop-app-iot/docs/architecture/system-overview.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/{service-layer,orm-model-design}.md`。`[S]` 官方文档/源码。

## 1. 一个 Nop 业务域由什么组成

以 ERP 的采购域为例，一个域通常有：

```
model/*.orm.xml            # 实体模型（唯一真相源）
<domain>-dao               # 生成的实体 + DAO
<domain>-meta              # xmeta 元数据（字段、显示、权限）
<domain>-service           # BizModel / I*Biz / Processor
<domain>-web               # 页面、view.xml、action-auth.xml
<domain>-app               # 装配
deploy/                    # 部署资源
```

跨域协作通过 `I*Biz` 接口（不是数据库外键），并有审批、状态机、凭证过账、成本计算、权限、i18n 等横切关注点。

## 2. 映射总表

| Nop 构件 | MoonBit 设计 |
| --- | --- |
| ORM 实体（Entity） | `struct`（字段默认不可变，需要赋值处声明 `mut`）；ID 用 `String`/`Int64` |
| 枚举/字典字段 | `enum`（构造器 UpperCamel），配 `from_code`/`to_code` |
| xmeta 元数据 | `struct FieldMeta { name; label; dict; visible; ... }` + `Array[FieldMeta]` |
| BizModel / `I*Biz` | `trait PurchaseBiz { ... }` + `struct PurchaseBizImpl` |
| `@BizQuery/@BizMutation` | `enum Action { Query; Mutation }` + 显式注册表 `Map[String, Handler]` |
| `IServiceContext` | `struct ServiceContext { user; tenant; txn; cache }` 显式传参 |
| 审批流 | 状态机 + 角色检查（见 §3） |
| 凭证过账 | 模板规则 → `Array[Posting]` + 借贷平衡断言 |
| 成本引擎 | `trait CostMethod { fn cost(Self, layer) -> Cost }` + `enum CostKind` |
| 库存三层模型 | 不可变 `Movement` 日志 + 余额投影函数 |
| 规则引擎 | 决策树/矩阵 `enum RuleNode` + `eval` |
| 数据权限 | `fn apply_data_filter(ctx, query) -> Query` |
| 错误 | `suberror DomainError { Code(...); ... }` + `raise` |
| 事务 | 宿主边界；kernel 返回“效果”列表，由宿主提交 |

## 3. 核心构件设计

### 3.1 实体与值对象

```moonbit
///|
pub(all) struct PurchaseOrder {
  id : String
  supplier_id : String
  status : OrderStatus
  mut total_amount : Double
  lines : Array[OrderLine]
}

///|
pub(all) enum OrderStatus {
  Draft
  Approved
  Received
  Invoiced
  Closed
}
```

- 实体是数据；行为放在 `fn PurchaseOrder::submit(self, ctx) -> ... raise` 这类方法里。
- 状态字段可 `mut`，集合内容本身可变。
- 不要用字符串当状态；用 enum + 字典码转换。

### 3.2 状态机

```moonbit
///|
pub(all) enum OrderEvent {
  Submit
  Approve
  Receive
  Invoice
  Close
}

///|
pub fn transition(state : OrderStatus, event : OrderEvent) -> OrderStatus raise DomainError {
  match (state, event) {
    (Draft, Submit) => Draft          // 提交后进入审批，状态由审批结果驱动
    (Draft, Approve) => Approved
    (Approved, Receive) => Received
    (Received, Invoice) => Invoiced
    (Invoiced, Close) => Closed
    _ => raise DomainError::InvalidTransition(state, event)
  }
}
```

- 状态 × 事件是一个二维表 → `match` 元组，编译器保证穷尽。
- 守卫（余额、数量、权限）单独成函数，返回 `Result` 或 `raise`。
- 用属性测试验证不可达状态与幂等性。

### 3.3 凭证过账

```moonbit
///|
pub(all) struct Posting {
  account : String
  debit : Double
  credit : Double
}

///|
pub fn post_invoice(inv : Invoice) -> Array[Posting] raise DomainError {
  let postings = [
    { account: "AR", debit: inv.total, credit: 0.0 },
    { account: "REVENUE", debit: 0.0, credit: inv.net },
    { account: "TAX", debit: 0.0, credit: inv.tax },
  ]
  assert_balanced(postings)      // 借贷平衡是硬不变量
  postings
}
```

- 模板规则可以用数据表示（业务类型 → 科目组合）。
- **借贷平衡**、期间、币种、红字是硬不变量，用断言 + 测试。
- 过账的持久化与回链是宿主/DB。

### 3.4 成本引擎

```moonbit
///|
pub trait CostMethod {
  cost(Self, layer : CostLayer) -> Double
}

///|
/// ERP 已裁决的 5 种成本法；LIFO 与全月一次加权平均是 Non-Goal
/// （见 ~/app/nop-app-erp/docs/design/finance/costing-methods.md）。
pub(all) enum CostKind {
  MovingAverage
  Fifo
  Batch
  Standard
  Individual
}
```

5 种已裁决成本法共享同一接口，用 enum 或 trait object 分派；每种方法的差异用测试向量固定。LIFO、全月一次加权平均是明确的 Non-Goal，不要实现。

### 3.5 库存三层模型

- `Movement`（移动单）→ 不可变流水（`LedgerEntry`）→ 余额（`Balance` 投影）。
- 余额是流水的纯函数（可重算、可验证）；不要直接改余额。
- 追溯链（正向/反向/退货/批次）是图查询。

### 3.6 服务与权限

```moonbit
///|
pub trait PurchaseBiz {
  submit(Self, ctx : ServiceContext, id : String) -> Unit raise
  approve(Self, ctx : ServiceContext, id : String) -> Unit raise
}
```

- 每个 action 显式检查权限：`check_permission(ctx, "purchase:submit")`。
- 没有 AOP 代理，所以检查必须在函数里可见、可测。

## 4. 数据流与事务边界

```
Command → validate → state transition → compute effects（凭证/流水/通知）
        → 返回 Effects；宿主在一个事务里持久化
```

- kernel 不持有数据库连接；它接受输入实体、返回效果。
- 这样 kernel 可以完全用 `moon test` 验证（无 DB）。
- 宿主持有事务、重试、幂等键。

## 5. 测试策略

| 测试 | 目的 |
| --- | --- |
| 状态机转移表测试 | 每个合法/非法转移 |
| 属性测试 | 借贷平衡、余额 = 流水求和、成本非负 |
| Golden 用例 | 从 ERP 业务文档/测试数据来的场景 |
| 幂等测试 | 重复提交/重复过账 |
| 边界测试 | 零数量、负库存、跨期、红字 |

## 6. 移植优先级

1. 状态机 + 校验（最容易，价值高）。
2. 库存流水/余额投影。
3. 凭证模板与借贷平衡。
4. 成本引擎。
5. 规则引擎。
6. 审批 + 权限。
7. 查询/报表模型。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 用字符串表示状态 | enum + 字典码转换 |
| 在实体里做 I/O | 纯实体 + 效果 |
| 直接改余额 | 从流水重算 |
| 凭证不校验借贷平衡 | 断言 + 测试 |
| 把权限检查藏起来 | 显式 `check_permission` |
| 忽略红字/跨期/币种 | 业务不变量要建模 |
| 端口 JVM 的 Processor 注解 | 显式函数组合 |
| 只测 happy path | 非法转移、边界、幂等 |

## 8. 证据

- `~/app/nop-app-erp/README.md`、`~/app/nop-app-erp/docs/architecture/{state-machine-matrix,cross-domain-flow-orchestration,customization-capabilities}.md`
- `~/app/nop-app-iot/docs/architecture/system-overview.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/{service-layer,orm-model-design}.md`
- 应用项目共性：`app-project-common.md`
