# Analysis Index

Use this directory for research, design tradeoffs, comparisons, and conclusions that are useful but not part of the active architecture contract.

## Good Fits

- compare two candidate architectures
- capture rejected options and why they lost
- summarize external article takeaways before converting them into owner docs
- analyze why source input was insufficient or misleading before implementation

## Reviews

- [Goal、Roadmap 动态更新与交付资格的能力边界](2026-11-17-0230-goal-roadmap-capability-boundaries.md) — 区分宿主续轮、旧引擎调度、独立验收及消费者交付守卫。
- [AGE v2 重构成效与跨项目实践评估](2026-11-17-0100-age-v2-refactor-effectiveness-review.md) — 四仓实践、独立安装/守卫探针与优化优先级。
- [Nop 平台移植到 MoonBit 的价值分析](2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md) — 对 MoonBit 生态与 Nop 平台本身的双向收益、代价、硬约束与阶段路径。
- [文档与设计深度审计：内在矛盾、缺口与实验验证](2026-12-26-1400-docs-design-deep-audit.md) — 5 个分区审查 + 41 条可复跑实验探针（`examples/audit_probes/`）；P0 × 3 / P1 × 20 / P2 × 26，carrier 为 `docs/issues/ISS-0001`–`ISS-0040`。

## Filename Guidance

Prefer dated filenames:

- `docs/analysis/YYYY-MM-DD-HHmm-topic.md`
