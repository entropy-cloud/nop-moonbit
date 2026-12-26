# porting_verify/voucher_cost

`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。
- 重建依据：文档 §5 的 Dec 子集（取自 WI26 原型）、平衡校验、can_post 前置表、MockStore 乐观锁重放、CostStrategy trait + enum 注册表（MovingAverage/FIFO）。
- 缺口：文档历史计数 12 个测试，入库包为 11 个（HALF_UP 非整除向量并入对账向量相邻测试组）；同 scale 定点比值经 dec_ratio 先对齐消公共 scale，规避 dec_div 的 Int64 溢出面（工具链实测事实，见包内注释）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/voucher_cost`；`moon test --target all -p …`（2026-12-26 实测 11/11 × 四后端，exit 0）。
