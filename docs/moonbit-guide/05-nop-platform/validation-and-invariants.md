# 校验模型与不变式门禁

> 何时读我：要移植 Nop 的校验体系（schema/xmeta/record-mapping/API 校验），或要给 MoonBit 项目设计“校验 + 不变式门禁”时。
> 证据：`~/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/validate/`、`~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/validate/`、`~/app/nop-entropy/docs-for-ai/02-core-guides/invariant-guards.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/record-mapping.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/xdef-and-xdsl.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/error-handling.md`。`[S]` 源码/官方文档。

## 1. Nop 里的校验面

| 层 | 机制 | 位置 |
| --- | --- | --- |
| API 参数 | `IValidationErrorCollector` 等 | `~/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/validate/` |
| 元数据/实体 | xmeta validate（字段、字典、范围、必填） | `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/validate/` |
| XML/JSON DSL | xdef schema 校验 | `nop-xdefs/` + `xdef-and-xdsl.md` |
| 记录/消息映射 | `record-mapping` 的条件校验（`field.when + mandatory + schema`） | `record-mapping.md` |
| 业务服务 | BizModel 参数/返回值约定 | `service-layer.md` |
| 数据库 | unique-key 的 `constraint=`、外键、非空 | `orm-model-design.md` |
| 页面 | AMIS/Flux 表单校验 | `amis-rendering.md`、`flux-rendering.md` |
| **不变式门禁** | 可执行的 CI 检查（见下） | `invariant-guards.md` |

## 2. 不变式门禁（Nop 的“可执行不变式”）

`invariant-guards.md` 的核心思想：用**可执行不变式门禁**取代“修实例不修类别”的反应式审计，每个反复复发的失败模式族沉淀为一条 CI 门禁，命中即红。

`nop-metadata` 已沉淀的 5 条门禁 `[S]`：

| 门禁 | 不变式 | 形式 | 命中语义 |
| --- | --- | --- | --- |
| `check-silent-swallow.mjs` | INV-SILENT-SWALLOW | Node 静态扫描 | catch 块未 rethrow、未构造带 ErrorCode 的诊断、静默降级 |
| `check-orm-unique-key-constraint.mjs` | INV-UK | XML 感知扫描 | `<unique-key>` 缺 `constraint=`/`columns=`（DDL 会静默跳过唯一约束） |
| `check-sensitive-literal-leak.mjs` | INV-SENSITIVE | Node 扫描 | error/log 里出现 raw JDBC URL、SQL 原文、凭据 |
| `TestLimitNegativeValueInvariant` | INV-LIMIT | JUnit 参数化 | 接受 `limit` 的 public 方法未拒绝负值 |
| `check-silent-wrong-result.mjs` | INV-LOCALE / INV-NARROW / INV-CONTAINS-CLASSIFY / INV-DELIM-KEY / INV-BIGDEC | Node 扫描（1 扫描器 × 5 规则） | baseline 外新命中，或同键命中数超 baseline |

关键设计：**模式 b（baseline 快照对账）**——不是“零命中”，而是“不得比基线更差”。门禁聚合脚本 `run-nop-metadata-invariants.sh` 用 `set -e`，任一门禁非零即整体失败。

## 3. 为什么这对 MoonBit 重要

MoonBit 适合把校验写成**纯函数 + 类型驱动的数据**：

- schema/xmeta/record-mapping 都是树形数据 → MoonBit struct/enum。
- 校验结果可以收集成错误数组（collect-all）或 fail-fast。
- 不变式门禁可以用 MoonBit 自己的测试/脚本实现（或者保留 Node 脚本，因为门禁跑在 CI 上）。
- MoonBit 的类型系统可以消灭一大类“静默错误”（穷尽 match、无 null、显式错误），这正是 Nop 用门禁来弥补“省略静默化”的地方。

## 4. MoonBit 设计草图

```moonbit
///|
pub(all) struct ValidationError {
  code : String
  message : String
  path : String
}

///|
pub fn[T] validate_required(value : T?, path : String, errors : Array[ValidationError]) -> Unit {
  match value {
    Some(_) => ()
    None => errors.push({ code: "required", message: "missing value at \{path}", path })
  }
}

///|
pub fn validate_order(order : Order, errors : Array[ValidationError]) -> Unit {
  validate_required(order.customer_id, "order.customerId", errors)
  if order.total_amount < 0.0 {
    errors.push({ code: "negative-total", message: "total must be >= 0", path: "order.totalAmount" })
  }
}

///|
test "collects all errors" {
  let errors : Array[ValidationError] = []
  validate_order({ customer_id: None, total_amount: -1.0 }, errors)
  assert_eq(errors.length(), 2)
}
```

设计要点：

- 错误是**结构化数据**（code/message/path），不是字符串。
- 收集器是显式参数（MoonBit 没有注解切面），便于测试。
- 条件校验就是普通 `if`/`match`，不需要 DSL 解释器也可以先从硬编码开始，再数据化。

## 5. record-mapping 的校验面

`record-mapping` 是“字段变换 + 类型转换 + 条件校验”的统一入口（完整分析见 `data-formats-and-records.md` §2，此处不重复）。与校验相关的只有一条：`field.when + mandatory + schema` 表达“条件成立时才必填、才校验”；gateway 的 `bodyMapping` 同时承担转换和 route-specific 校验。

## 6. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 把校验错误拼成字符串 | 结构化 `ValidationError` |
| 校验里抛第一个错就停（除非有意 fail-fast） | 明确 collect-all 或 fail-fast |
| 用异常做普通校验失败 | 用错误数组或 `Result` |
| 只在 UI 校验 | 服务端/模型层也校验 |
| 把不变式写成一次性修复 | 沉淀成可执行门禁 |
| 门禁追求“零命中”而忽略 baseline | 用 baseline 快照对账 |
| 忽略 xdef/xmeta 的 schema 校验 | 模型层校验优先 |
| 条件校验散落在业务代码 | 数据化规则（when/mandatory/schema） |

## 7. 证据

- `~/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/validate/`
- `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/validate/`
- `~/app/nop-entropy/nop-utils/nop-table-validator/src/main/java/io/nop/table/validator/validate/`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/invariant-guards.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/record-mapping.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/xdef-and-xdsl.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/error-handling.md`
