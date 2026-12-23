# nop-app-erp 移植难点

> `nop-app-erp`（凭证 / 成本 / 库存 / 审批流等业务域）移植到 MoonBit 的难点文档集。每个难点一篇文档，结构见 [`../template.md`](../template.md)；状态由 `../index.md` 全量聚合。

## WI 清单（M1 盘点 + M4 ERP 难点）

| WI id | 文档 | 状态 |
| --- | --- | --- |
| WI4 | [00-inventory.md](00-inventory.md)（盘点：6 项难点） | 🚧 调研（清单已落盘，验收中） |
| WI18 | [01-domain-model-and-delta.md](01-domain-model-and-delta.md) | 📐 方案（样例已验证） |
| WI19 | [02-voucher-cost-inventory.md](02-voucher-cost-inventory.md) | 📐 方案（样例已验证） |
| WI20 | [03-state-machine-and-auth.md](03-state-machine-and-auth.md) | 📐 方案（样例已验证） |
| WI21 | [04-data-scale-and-performance.md](04-data-scale-and-performance.md) | 📐 方案（样例已验证） |

> WI4 盘点文档已落盘（见上表实链）；WI18–WI21 的文档名与 `docs/roadmaps/porting-difficulties-roadmap.md` Owner 列一致，落盘前以代码路径占位。

> 状态口径：本表状态列为**交付态**（📐 = 方案已落盘且 scratch 样例实测通过；🚧 调研 = 盘点已落盘待验收），`../index.md` §3 为**验收态**（🚧 验收中 = 等 coordinator 验收/roadmap 勾选）——两者为有意分工，勾选状态以 roadmap 为准。

## 待立项候选

WI4 盘点新发现的难点（roadmap 未单列，暂不入 WI 清单）：

| # | 难点 | 严重度 | 说明 |
| --- | --- | --- | --- |
| N1 | 报表与批量导出跨模块 Report BizModel | 中 | 各模块报表服务依赖 ORM 聚合查询 + 格式化输出，MoonBit 侧无对应宿主设施（详见 [00-inventory.md](00-inventory.md) §N1） |
| N2 | 多语言 i18n 资源横切 | 低 | 每模块双语 `*.i18n.yaml` 资源 + xmeta 内联 `i18n-en:` 属性，机械替换但量大（详见 [00-inventory.md](00-inventory.md) §N2） |
