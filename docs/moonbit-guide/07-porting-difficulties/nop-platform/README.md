# nop-platform 移植难点

> `nop-platform`（Java 平台层：IoC / 表达式引擎 / ORM / 事务）移植到 MoonBit 的难点文档集。每个难点一篇文档，结构见 [`../template.md`](../template.md)；状态由 `../index.md` 全量聚合。

## WI 清单（M1 盘点 + M2 平台难点）

| WI id | 文档 | 状态 |
| --- | --- | --- |
| WI2 | [00-inventory.md](00-inventory.md) | 🚧 调研（盘点已落盘，待验收） |
| WI6 | [01-error-model.md](01-error-model.md) | 📐 方案（样例已验证） |
| WI7 | [02-no-reflection.md](02-no-reflection.md) | 📐 方案（样例已验证） |
| WI8 | [03-value-and-numeric-model.md](03-value-and-numeric-model.md) | 📐 方案（样例已验证） |
| WI9 | [04-concurrency-and-transactions.md](04-concurrency-and-transactions.md) | 📐 方案（样例已验证） |
| WI10 | [05-persistence-boundary.md](05-persistence-boundary.md) | 📐 方案（样例已验证） |
| WI11 | [06-language-frontend.md](06-language-frontend.md) | 📐 方案（样例已验证） |
| WI12 | [07-serialization-and-resources.md](07-serialization-and-resources.md) | 📐 方案（样例已验证） |

> WI2 盘点文档落盘前，上表 `00-inventory.md` 仅为占位；WI6–WI12 的文档名与 `docs/roadmaps/porting-difficulties-roadmap.md` Owner 列一致。

> 状态口径：本表状态列为**交付态**（📐 = 方案已落盘且 scratch 样例实测通过；🚧 调研 = 盘点已落盘待验收），`../index.md` §3 为**验收态**（🚧 验收中 = 等 coordinator 验收/roadmap 勾选）——两者为有意分工，勾选状态以 roadmap 为准。

## 待立项候选（WI2 盘点新发现，未入 roadmap）

以下难点在 WI2 盘点中发现但 roadmap 未单列 WI，登记于此备忘；立项与否由后续 roadmap 修订决定。

| 候选 | 说明 | 严重度 | 证据见 |
| --- | --- | --- | --- |
| XLang 增量编译与资源依赖缓存 | 资源组件缓存/依赖失效模型在 MoonBit 侧需等价物 | 中 | [00-inventory.md §5 N1](00-inventory.md) |
| Excel/Office 二进制格式栈 | `nop-format` 的 OOXML/Office/PDF 生态在 MoonBit 缺失 | 中 | [00-inventory.md §5 N2](00-inventory.md) |
| 多租户 ThreadLocal 上下文传播 | MoonBit 无线程局部存储，需显式上下文 | 低 | [00-inventory.md §5 N3](00-inventory.md) |
