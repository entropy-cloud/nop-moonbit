# Product Scope

## Baseline

- Product summary: MoonBit 开发工作台与 AI 知识库：真实工具链、可验证的骨架、面向 AI 的开发指南与样例、AGE 交付流程。
- Users: AI 编码代理（主要）、人类操作者。
- MVP scope: `moon check --deny-warn` / `moon test --target all` 全绿的 MoonBit 模块；`moonbit-dev-guide.md`（G1–G30）；`examples/` 样例；context/architecture/design 基线；roadmap/plan/审计记录。
- Deferred scope: 注册表依赖示例（G21）、发布流程、完整语言规范、业务应用功能。
- Success metrics: 冷启动 AI 只读指南即可完成建包→写码→测试→修错；每条指南规则有样例或标注未验证。
- Constraints: 文档是事实来源；验证必须真跑；多后端差异必须显式记录。

## Rule

This file owns current milestone scope.

Do not duplicate stable app surfaces and workflows here. Put current supported behavior in `docs/design/app-overview.md`.

Put implementation sequencing into plans, not here.
