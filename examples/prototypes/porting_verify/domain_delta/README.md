# porting_verify/domain_delta

`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。
- 重建依据：文档 §5 全量代码（ModelTable/DeltaLayer/merge_delta/voucher_base_table/VoucherHeader/field_str/validate + readonly 守卫）。
- 缺口：金额字段以 Double 占位（文档原文同口径，Decimal 归 WI8/WI19）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/domain_delta`；`moon test --target all -p …`（2026-12-26 实测 7/7 × 四后端，exit 0）。
