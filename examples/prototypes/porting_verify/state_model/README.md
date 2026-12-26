# porting_verify/state_model

`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/02-state-model.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的 StateTree 分域不可变快照、apply 纯变换（同值短路 INV-S2）、StoreWriteObserver 宿主注入；域以字符串标识（form/page/surface/scope）。
- 缺口：Action 子集只含 Set（原文档样例同面）；ObserverSet 以 trait-object 数组承载 per-instance 注入。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/state_model`；`moon test --target all -p …`（2026-12-26 实测 4/4 × 四后端，exit 0）。
