# porting_verify/state_machine_auth

`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。
- 重建依据：文档 §5 的 fin-voucher/sal-approval 状态表、谓词注册表、权限表、fail-closed 纯转移函数。
- 缺口：无（文档 10 个覆盖点全部入测，含未知状态补充边）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/state_machine_auth`；`moon test --target all -p …`（2026-12-26 实测 10/10 × 四后端，exit 0）。
