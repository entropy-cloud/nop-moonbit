# App Overview

## Purpose

Describe the current supported app-level baseline.

## Baseline

- Main surfaces or pages: 没有页面。表面共六种：① CLI（`moon run cmd/main`）；② `src/lib` 库 API；③ AI 开发指南（`docs/architecture/moonbit-dev-guide.md`）；④ `examples/`（原型 `examples/prototypes/`、web 框架样例 `examples/web/`、指南样例）；⑤ `nop-compat/`（跨实现兼容性套件孵化：recorder/runner/suite）；⑥ `docs/moonbit-guide/`（移植与框架知识面）。
- Primary navigation model: `docs/index.md` 路由文档；`docs/context/` 是 AI 入口；`moon ide` 用于代码导航。
- Main user roles: 无产品用户角色。使用者是 AI 编码代理与人类操作者（见 `roles-and-permissions.md`）。
- Core workflows: ① 读指南 → 建包/改代码 → `moon check --deny-warn` → `moon test --target all` → `moon fmt`/`moon info`；② 需求 → roadmap → plan → 执行 → 独立审计 → 日志（AGE 循环）；③ 调研 → 研究记录 → 指南规则 → 样例验证；④ 兼容声明 → `nop-compat` 套件 record/verify → active cases 通过。
- Key domain objects: MoonBit module、package、nop module（module map 承载的 Nop 参考实现模块）、nop-compat case、roadmap、work item、plan、audit receipt、guide rule（G1–G30）。
- Integration points: mooncakes.io 生态依赖（moonback/postgres/rabbita/async/bundle/x）、PostgreSQL 17（`examples/web` 集成测试，需本地实例，见 `docs/context/project-context.md`）、GitHub Actions（CI）、cli.moonbitlang.com（工具链安装）。

## Rule

Keep this file current. If a feature changes the supported app baseline, update this file or a narrower owner doc in the same change.

This file owns current app behavior, surfaces, roles, and workflows.

Do not duplicate long-term product vision from `docs/architecture/project-vision.md` or current milestone scope from `docs/requirements/product-scope.md`.
