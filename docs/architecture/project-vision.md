# Project Vision

## Purpose

Describe the long-term product and engineering attractor for `nop-moonbit`.

## Baseline

- Product goal: 一个由 AGE 工作流治理的 MoonBit 开发工作台，让 AI 代理在 MoonBit 上“第一次就写对”：真实工具链 + 深调研知识库 + 面向 AI 的开发指南 + 可运行样例 + 可审计的交付流程。
- Primary users: AI 编码代理（主要使用者）；人类操作者（设定范围、审批受保护区、验收）。
- Constraints that must stay true: 文档是唯一事实来源；每条规范性结论有证据（官方文档/本地语料/本仓库实测）；验证必须真跑；包/模块遵循 MoonBit 的 `moon.mod` + `moon.pkg` 布局；四个后端（wasm/wasm-gc/js/native）保持可测试。
- Explicit non-goals: 发布一个面向终端用户的应用；重写 MoonBit 工具链；覆盖完整语言规范；维护业务领域（无用户/权限/支付/数据删除面）。
- Success criteria for the first production milestone: 一个冷启动的 AI 会话只读 `docs/architecture/moonbit-dev-guide.md` 就能完成“建包 → 写代码 → 测试 → 修错 → 交付”；`moon check --deny-warn` / `moon test --target all` / `moon fmt --check` 全绿；指南规则要么有样例验证，要么显式标为未验证。
- Required human decision points that AI should not silently invent: 许可证选择、对外发布（mooncakes.io）、MoonBit 工具链升级、业务范围变化。

## Notes

- Keep this document stable and high level.
- Do not turn it into a backlog.
- Do not duplicate current milestone scope from `docs/requirements/product-scope.md`.
- Do not duplicate current app surfaces from `docs/design/app-overview.md`.
- Move implementation sequencing into `docs/plans/` or `docs/requirements/`.
