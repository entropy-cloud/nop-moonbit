# porting_verify/protocol_parsing

`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/01-protocol-parsing.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。
- 重建依据：文档 §5 全量形状（CRC16/Modbus、请求/响应构造解析、三级校验、TelemetryEvent 投影、错误质量位）。
- 缺口：无（文档 4 个覆盖点全部入测）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/protocol_parsing`；`moon test --target all -p …`（2026-12-26 实测 4/4 × 四后端，exit 0）。
