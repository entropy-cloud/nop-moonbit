# Analysis Index

Use this directory for research, design tradeoffs, comparisons, and conclusions that are useful but not part of the active architecture contract.

## Good Fits

- compare two candidate architectures
- capture rejected options and why they lost
- summarize external article takeaways before converting them into owner docs
- analyze why source input was insufficient or misleading before implementation

## Reviews

- [nop-entropy / nop-chaos-flux → MoonBit 移植候选分析](2026-12-22-moonbit-porting-candidates.md) — 对两个候选仓库的结构化评估（模块布局、规模、MoonBit 适配度排序），供移植排期参考。
- [Nop 平台移植到 MoonBit 的价值分析](2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md) — 对 MoonBit 生态与 Nop 平台本身的双向收益、代价、硬约束与阶段路径。
- [文档与设计深度审计：内在矛盾、缺口与实验验证](2026-12-26-1400-docs-design-deep-audit.md) — 5 个分区审查 + 41 条可复跑实验探针（`examples/audit_probes/`）；P0 × 3 / P1 × 20 / P2 × 26，carrier 为 `docs/issues/ISS-0001`–`ISS-0040`。

## Filename Guidance

Prefer dated filenames:

- `docs/analysis/YYYY-MM-DD-HHmm-topic.md`
