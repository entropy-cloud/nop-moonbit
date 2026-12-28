# Project Vision

## Purpose

Describe the long-term product and engineering attractor for `nop-moonbit`.

## Baseline

- Product goal: 「Nop 的 MoonBit 参考实现 + 生态种子」——以可编译、可测试的 MoonBit 形态重建 Nop 平台的企业应用构造体系（模型驱动 + IoC + ORM/EQL + 工作流/规则/报表 + Delta 定制），作为 MoonBit 生态的参考实现；并以首批离线内核组件与工具链（module map §2 的 10 个 first-batch module、`nop-compat` 兼容性套件、AGE 治理流程）充当生态种子。依据 owner 裁决与 `docs/analysis/2026-12-24-2045-nop-platform-on-moonbit-value-analysis.md`。
- Primary users: AI 编码代理（主要使用者）；人类操作者（设定范围、审批受保护区、验收）；MoonBit 生态中的 Nop 平台使用者与移植评估者。
- Constraints that must stay true: 文档是唯一事实来源；每条规范性结论有证据（官方文档/本地语料/本仓库实测）；验证必须真跑；包/模块遵循 MoonBit 的 `moon.mod` + `moon.pkg` 布局；四个后端（wasm/wasm-gc/js/native）保持可测试。
- Explicit non-goals: 重写 MoonBit 工具链；覆盖完整语言规范；移植 `docs/architecture/nop-moonbit-module-map.md` §6.9 的 `nop-chaos-flux` / `nop-app-erp` / `nop-app-iot`（独立立项时另行 charter）；对外发布到 mooncakes.io（ask-first 受保护区，本产品止于发布就绪，见 `docs/context/ai-autonomy-policy.md`）。
- Success criteria for the first production milestone: 一个冷启动的 AI 会话只读 `docs/architecture/moonbit-dev-guide.md` 就能完成“建包 → 写代码 → 测试 → 修错 → 交付”；`moon check --deny-warn` / `moon test --target all` / `moon fmt --check` 全绿；指南规则要么有样例验证，要么显式标为未验证。
- Family-level workstream definition（「Nop 参考实现」家族交付）: `docs/architecture/nop-moonbit-module-map.md` §2（10 个 first-batch module）与 §6.1–§6.7（51 个规划 module）中每个 module 恰由一个 work item 承接，且全部到达发布就绪——`moon publish --dry-run` 通过，check/fmt/受支持后端测试矩阵全绿，且其对外兼容面（`docs/architecture/nop-compatibility-scope.md` 口径）通过 pinned `nop-compat` suite 版本的 active cases。该交付是 workstream 完成事实，证明可发布 module 与已声明兼容子集，不证明产品目标层面的 reference usability；目标层面的 reference usability 还要求当前 R19 验收面（声明宿主矩阵与 J1–J4 参考旅程，见 `docs/architecture/nop-reference-acceptance.md`）持续通过，roadmap 身份、依赖方向与完成语义见 `docs/architecture/nop-roadmap-topology.md`。
- Required human decision points that AI should not silently invent: 许可证选择、对外发布（mooncakes.io）、MoonBit 工具链升级、产品定位变更。

## Notes

- Keep this document stable and high level.
- Do not turn it into a backlog.
- Do not duplicate current milestone scope from `docs/requirements/product-scope.md`.
- Do not duplicate current app surfaces from `docs/design/app-overview.md`.
- Move implementation sequencing into `docs/plans/` or `docs/requirements/`.
