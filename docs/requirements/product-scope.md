# Product Scope

## Baseline

- Product summary: Nop 平台的 MoonBit 参考实现 + 生态种子——以可编译、可测试的 MoonBit 形态重建 Nop 企业应用构造体系（模型驱动 + IoC + ORM/EQL + 工作流/规则/报表 + Delta 定制），并以首批离线内核组件、`nop-compat` 兼容套件与 AI 开发知识面充当 MoonBit 生态种子。
- Users: AI 编码代理（主要）、人类操作者、MoonBit 生态中的 Nop 平台使用者与移植评估者。
- MVP scope: `nop-first-batch` 路线图的发布基线 + 离线核心（`docs/roadmaps/nop-first-batch-roadmap.md` 为当前 milestone scope 的载体）；`moon check --deny-warn` / `moon test --target all` 全绿的 MoonBit module；`moonbit-dev-guide.md`（G 规则）；`examples/` 原型与兼容证据；`nop-compat/` 套件孵化；context/architecture/design 基线；roadmap/plan/审计记录。
- Deferred scope: 对外发布流程（`moon publish` 为 ask-first，本产品止于发布就绪）、完整语言规范、module map §6.9 业务应用（`nop-chaos-flux` / `nop-app-erp` / `nop-app-iot`，独立立项另行 charter）。
- Success metrics: 冷启动 AI 只读指南即可完成建包→写码→测试→修错；每条指南规则有样例或标注未验证；`nop-compat` 套件 active cases 通过是兼容声明的唯一验收。
- Constraints: 文档是事实来源；验证必须真跑；多后端差异必须显式记录。

## Rule

This file owns current milestone scope.

Do not duplicate stable app surfaces and workflows here. Put current supported behavior in `docs/design/app-overview.md`.

Put implementation sequencing into plans, not here.
