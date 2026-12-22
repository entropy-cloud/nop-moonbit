# MVP Scope

## Purpose

Define the smallest credible product scope.

## Baseline

- Must-have features: MoonBit 模块骨架（库 + CLI）；AI 开发指南；规则样例；项目基线文档；roadmap/plan/审计/日志工作流。
- Deferred features: 注册表依赖、发布、async 之外的宿主 I/O、完整 FFI 矩阵。
- Manual operations allowed in MVP: 安装 MoonBit 工具链（`~/.moon`）；设置 `PATH`。
- Mocked or simulated integrations allowed in MVP: 无；mooncakes.io 只做只读查询。
- Exit criteria for MVP completion: `moon check --deny-warn`、`moon build`、`moon test --target all`、`moon fmt --check`、AGE doc guards 全绿；独立闭包审计接受。

## Rule

This file owns the current MVP boundary only.

Do not duplicate long-term product vision from `docs/architecture/project-vision.md` or current app behavior from `docs/design/app-overview.md`.
