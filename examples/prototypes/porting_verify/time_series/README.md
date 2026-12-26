# porting_verify/time_series

`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/02-time-series.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。
- 重建依据：文档 §5 的分桶降采样、行号选择（stable 平手）、BoundedWriteQueue 背压、PG/TDengine 双轨 SqlDesc 下推、event_to_row 投影。
- 缺口：文档历史计数 5 个测试，入库包为 4 个（降采样确定性 + 分桶边界合并为一个测试，覆盖点一一保留）；SqlDesc 为文档文本的等价投影（列名简化）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/time_series`；`moon test --target all -p …`（2026-12-26 实测 4/4 × 四后端，exit 0）。
