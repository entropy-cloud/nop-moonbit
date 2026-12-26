# porting_verify/no_reflection

`docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 全量代码（trait BeanOps + 编译期 meta 表 + BeanRegistry）；文档中未展示的 4 个测试按 §6 验收表覆盖点重建（属性写回、meta 表、UnknownProp 报错、按类型查找）。
- 缺口：工具链演进后 trait impl 需经 `extend`（或泛型约束/显式 `Trait::method`）才能点语法调用——异构装箱 `impl BeanOps for BeanRef` 内部改用泛型分派与 `BeanOps::prop_meta(b)` 显式调用，语义与文档一致（PB5a 已登记为指南事实）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/no_reflection`；`moon test --target all -p …`（2026-12-26 实测 6/6 × 四后端，exit 0）。
