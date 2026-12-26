# porting_verify/ts_types

`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/03-ts-types.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的七类映射（literal union / discriminated union / open union / optional / 工具类型 / trait 约束 / Value 叶子）。
- 缺口：开放 union 枚举变体取 Prop/Region/Action 三已知 + Other（原文 `..` 为省略号示意，非语法）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/ts_types`；`moon test --target all -p …`（2026-12-26 实测 7/7 × 四后端，exit 0）。
