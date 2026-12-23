# nop-chaos-flux 移植难点

> `nop-chaos-flux`（低代码渲染器：flux-core kernel + TS/React 渲染层）移植到 MoonBit 的难点文档集。每个难点一篇文档，结构见 [`../template.md`](../template.md)；状态由 `../index.md` 全量聚合。

## WI 清单（M1 盘点 + M3 flux 难点）

| WI id | 文档 | 状态 |
| --- | --- | --- |
| WI3 | [00-inventory.md](00-inventory.md)（盘点：7 项难点 + 2 项待立项） | 🚧 调研（清单已落盘，验收中） |
| WI13 | [01-kernel-ui-split.md](01-kernel-ui-split.md)（Kernel/UI 分层与 wasm 互操作） | 📐 方案（样例已验证） |
| WI14 | [02-state-model.md](02-state-model.md)（zustand → 纯 MoonBit 状态变换） | 📐 方案（样例已验证） |
| WI15 | [03-ts-types.md](03-ts-types.md)（TS 类型系统：unions/optionals/structural/generics） | 📐 方案（样例已验证） |
| WI16 | [04-expression-and-compiler.md](04-expression-and-compiler.md)（表达式/公式编译器移植与差分测试） | 📐 方案（样例已验证） |
| WI17 | [05-test-migration.md](05-test-migration.md)（测试迁移：Vitest 向量 → `moon test` golden） | 📐 方案（样例已验证） |

> WI13–WI17 的文档名与 `docs/roadmaps/porting-difficulties-roadmap.md` Owner 列一致。

> 状态口径：本表状态列为**交付态**（📐 = 方案已落盘且 scratch 样例实测通过；🚧 调研 = 盘点已落盘待验收），`../index.md` §3 为**验收态**（🚧 验收中 = 等 coordinator 验收/roadmap 勾选）——两者为有意分工，勾选状态以 roadmap 为准。

## 待立项候选

来自 [00-inventory.md](00-inventory.md) §5（roadmap 未单列，待立项后不改 roadmap）：

| # | 难点 | 严重度 | 交叉 WI |
| --- | --- | --- | --- |
| N1 | 动态值 `unknown`/`any` 万能值与 `ValueAdapter` | 中 | WI14/WI15/WI16 |
| N2 | `globalThis` 宿主全局注册表与模块级单例 | 中 | WI14 |
