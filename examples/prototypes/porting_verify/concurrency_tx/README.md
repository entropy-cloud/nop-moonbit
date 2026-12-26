# porting_verify/concurrency_tx

`docs/moonbit-guide/07-porting-difficulties/nop-platform/04-concurrency-and-transactions.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的 withTx 三分支骨架、传播六分支语义表、task group 汇合与 protect_from_cancel 收尾；`...` 省略的分支按 §2 INV-T1/T2/T3 描述补全。
- 缺口：async 版 commit/rollback 分支为同步版同构的简化（省略挂起/恢复配对）；「短任务失败取消长任务同伴」的取消传播路径未入测（文档 §5 摘要中该覆盖点以 task group 汇合 + nocancel 收尾两点承载）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/concurrency_tx`；`moon test --target all -p …`（2026-12-26 实测 wasm/js/native 各 10/10、wasm-gc 7/7 + unsupported 3，exit 0；wasm-gc async unsupported 与 guide §6 记载一致）。
