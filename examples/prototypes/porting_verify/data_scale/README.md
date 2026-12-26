# porting_verify/data_scale

`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/04-data-scale-and-performance.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。
- 重建依据：文档 §5 的 PageSpec 双语义归一、LimitOffset/OffsetFetch 方言映射、批量参数化切片、batch_trace 单遍聚合 + visited 复杂度计数器。
- 缺口：无（文档 9 个覆盖点全部入测，批切片 SQL 以每行一组占位符的多值 INSERT 承载）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/data_scale`；`moon test --target all -p …`（2026-12-26 实测 10/10 × 四后端，exit 0）。
