# porting_verify/value_numeric

`docs/moonbit-guide/07-porting-difficulties/nop-platform/03-value-and-numeric-model.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的 Dec/Value/promote/双轨 equals/JSON 边界形状；实现以 WI26 原型 `examples/prototypes/value_and_errors/value_numeric.mbt`（本文档 §4 登记的设计落地产物）为基础，测试覆盖点对齐 §5「样例覆盖点」清单（round-trip、四则与对齐、HALF_UP 含负数、提升表、equals-with-scale 陷阱、JSON 往返、2^53+1 精度）。
- 缺口：文档历史计数为 8 个测试，入库包为 10 个（WI26 版覆盖点更全），已按 2026-12-26 实跑口径登记。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/value_numeric`；`moon test --target all -p …`（2026-12-26 实测 10/10 × 四后端，exit 0）。
