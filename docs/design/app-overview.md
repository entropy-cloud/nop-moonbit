# App Overview

## Purpose

Describe the current supported app-level baseline.

## Baseline

- Main surfaces or pages: 没有页面。表面只有四种：CLI（`moon run cmd/main`）、`src/lib` 的库 API、`docs/architecture/moonbit-dev-guide.md`（AI 知识面）、`examples/`（可执行证据）。
- Primary navigation model: `docs/index.md` 路由文档；`docs/context/` 是 AI 入口；`moon ide` 用于代码导航。
- Main user roles: 无产品用户角色。使用者是 AI 编码代理与人类操作者（见 `roles-and-permissions.md`）。
- Core workflows: ① 读指南 → 建包/改代码 → `moon check --deny-warn` → `moon test --target all` → `moon fmt`/`moon info`；② 需求 → roadmap → plan → 执行 → 独立审计 → 日志（AGE 循环）；③ 调研 → 研究记录 → 指南规则 → 样例验证。
- Key domain objects: MoonBit module、package、roadmap、work item、plan、audit receipt、guide rule（G1–G30）。
- Integration points: mooncakes.io（依赖/发布）、GitHub Actions（CI）、cli.moonbitlang.com（工具链安装）。

## Rule

Keep this file current. If a feature changes the supported app baseline, update this file or a narrower owner doc in the same change.

This file owns current app behavior, surfaces, roles, and workflows.

Do not duplicate long-term product vision from `docs/architecture/project-vision.md` or current milestone scope from `docs/requirements/product-scope.md`.
