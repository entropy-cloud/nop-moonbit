# Product Baseline Requirements

## Purpose

Define the product baseline that guides implementation slices. This project may start from small complete loops, but each loop is implemented as formal product behavior rather than temporary or demo-only behavior.

## Product Capabilities

- 可复现的 MoonBit 工具链与模块骨架（`moon.mod`、`moon.pkg`、库/CLI/样例包）
- 面向 AI 的 MoonBit 开发指南（G1–G30）与可运行证据
- AGE 文档治理：context / architecture / design / roadmap / plan / audit / log
- 多后端验证（wasm、wasm-gc、js、native）与 unsupported 语义记录

## First Complete Loop

The first complete loop should prove the formal end-to-end path:

- 读 `docs/architecture/moonbit-dev-guide.md` → 建包 → 写代码 → `moon test` → 修错
- 读 `docs/roadmaps/moonbit-foundation-roadmap.md` → 选工作项 → plan → 执行 → 审计 → 日志

This first loop is not a disposable prototype. Unsupported capabilities remain product areas whose implementation order is tracked outside stable design docs.

## Manual Operations Allowed During Early Slices

- 安装 MoonBit 工具链并设置 `PATH`（没有自动 provisioning）
- 选择是否发布到 mooncakes.io（需要人工账号与批准）

## Development Or Local Integration Substitutes

- A local or simulated path for an external dependency may exist only as development/test support or as an explicitly documented non-production mode.
- 无；本仓库不依赖外部服务运行

## Completion Criteria For The First Loop

- All must-have features implemented and testable
- Application builds and runs without errors
- `docs/references/moonbit-guide-verification.md` 的规则表没有未标注的缺口

## Rule

This file owns the implementation-ready product baseline and first complete loop.

Do not duplicate long-term vision from `docs/architecture/project-vision.md` or stable app behavior from `docs/design/app-overview.md`. Put implementation sequencing into `docs/roadmaps/` or a roadmap, not into every design doc.
