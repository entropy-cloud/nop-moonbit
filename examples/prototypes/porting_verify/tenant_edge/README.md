# porting_verify/tenant_edge

`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/04-tenant-edge-throughput.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。
- 重建依据：文档 §5 的常量（WINDOW_MS/BUCKET_KEEP/BATCH_CHUNK）、限流三路裁决、过期桶清扫、水位状态机、管线预算联动 L1–L5。
- 缺口：原 scratch 为独立 moon 模块，入库后统一为根模块包（Phase 5 Decision）；run_pipeline 的批切片以计数器投影承载（不构造真实 SQL 批）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/tenant_edge`；`moon test --target all -p …`（2026-12-26 实测 9/9 × 四后端，exit 0）。
