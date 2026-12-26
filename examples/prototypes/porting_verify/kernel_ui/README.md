# porting_verify/kernel_ui

`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的 Value/KernelState/kernel_dispatch/kernel_render 四件套与 ABI 句柄表（Array 槽位、实例私有）。
- 缺口：`pkgtype(kind: "foreign_library")` + `#export_name` 导出属性未迁入根模块包（属宿主构建配置面）；ABI 函数以普通句柄表函数承载，语义一致。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/kernel_ui`；`moon test --target all -p …`（2026-12-26 实测 4/4 × 四后端，exit 0）。
