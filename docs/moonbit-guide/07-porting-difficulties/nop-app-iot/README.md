# nop-app-iot 移植难点

> `nop-app-iot`（协议接入 / 时序存储 / 规则引擎 / 边缘同步）移植到 MoonBit 的难点文档集。每个难点一篇文档，结构见 [`../template.md`](../template.md)；状态由 `../index.md` 全量聚合。

## WI 清单（M1 盘点 + M5 IoT 难点）

| WI id | 文档 | 状态 |
| --- | --- | --- |
| WI5 | [00-inventory.md](00-inventory.md) | 🚧 调研（清单已落盘，验收中） |
| WI22 | [01-protocol-parsing.md](01-protocol-parsing.md) | 📐 方案（样例已验证）（切分线方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI23 | [02-time-series.md](02-time-series.md) | 📐 方案（样例已验证）（分桶降采样/背压/SqlDesc 方案已落盘，scratch 样例四后端实测通过；状态以 roadmap 验收为准） |
| WI24 | [03-cep-rule-shadow.md](03-cep-rule-shadow.md) | 📐 方案（样例已验证）（三模式窗口纯函数/动作声明化/影子版本冲突方案已落盘，scratch 样例独立模块四后端实测通过；状态以 roadmap 验收为准） |
| WI25 | [04-tenant-edge-throughput.md](04-tenant-edge-throughput.md) | 📐 方案（样例已验证）（滑动窗口限流裁决枚举/水位单调状态机/管线预算联动断言方案已落盘，scratch 样例独立模块四后端实测通过；状态以 roadmap 验收为准） |

> WI22–WI25 的文档名与 `docs/roadmaps/porting-difficulties-roadmap.md` Owner 列一致。

> 状态口径：本表状态列为**交付态**（📐 = 方案已落盘且 scratch 样例实测通过；🚧 调研 = 盘点已落盘待验收），`../index.md` §3 为**验收态**（🚧 验收中 = 等 coordinator 验收/roadmap 勾选）——两者为有意分工，勾选状态以 roadmap 为准；WI22–WI25 行内括注为各方案落地细节，不改变交付态语义。

### 待立项候选（WI5 盘点新发现，不改 roadmap）

| # | 难点 | 严重度 | 详见 |
| --- | --- | --- | --- |
| N1 | 视频/GB28181 SIP 信令与流媒体集成 | 中 | [00-inventory.md](00-inventory.md) §N1 |
| N2 | OTA 固件分发与灰度升级 | 中 | [00-inventory.md](00-inventory.md) §N2 |
| N3 | 数据导出与第三方云桥（Kafka/AWS IoT/Azure IoT Hub/Webhook/MQTT 多区域桥） | 中 | [00-inventory.md](00-inventory.md) §N3 |
| N4 | 告警通知渠道横切与告警状态机 | 低 | [00-inventory.md](00-inventory.md) §N4 |
| N5 | 数字孪生投影与资产拓扑 | 低 | [00-inventory.md](00-inventory.md) §N5 |
