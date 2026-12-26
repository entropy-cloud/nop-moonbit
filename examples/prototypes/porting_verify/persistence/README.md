# porting_verify/persistence

`docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 全量形状（Driver trait + MockDriver + 实体状态机 + Session[D] flush/snapshot/with_tx）；`...` 省略体按 §6 测试清单逐条实现。
- 缺口：文档历史计数 9 个测试，入库包为 10 个（补「未 flush 场景的 New 态恢复」独立测试钉快照语义）；restore 实现为原地回写（对象身份不变），文档未指明语义，按 `IOrmSession.reset` 的回滚语义面取舍。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/persistence`；`moon test --target all -p …`（2026-12-26 实测 10/10 × 四后端，exit 0）。
