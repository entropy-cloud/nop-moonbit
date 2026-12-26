# Development Log - 2026-12-21

### 2026-12-21

- User decision: 在 `~/app/nop-moonbit` 适配 AGE 模板；先写 roadmap，再执行；深度调研 MoonBit，产出一份面向 AI 的 `moonbit-dev-guide`，不啰嗦 AI 已能写对的语法。（anchor: `docs/roadmaps/moonbit-foundation-roadmap.md`）
- AI decision: 调研采用“本地 800 仓库语料 + 官方文档 + mooncakes.io 热门包 API + GitHub 搜索”四路交叉，而不是只依赖单一清单。
- AI decision: 指南规则编号为 G1–G30，并与 `examples/` 一一对应；仅 G21 无法本地验证，显式标 `[U]`，不冒充已验证。
- AI decision: 计划拆成 Plan A（骨架/研究/指南/样例）与 Plan B（模板基线/审计/日志），roadmap 的 onboarding 工作项并入后者，避免双重状态面。
- Repeat: 计划评审连续两次 reject（多 WI 单 plan、executor 非独立、receipt 语法）→ 已修正客观错误并记录结构性偏离；未伪造 review pass，也未勾选 roadmap。独立闭包审计另行派发。
- Verification: `moon check --deny-warn` / `moon build` / `moon test --target all` / `moon fmt --check` / AGE doc guards full-green（30 tests，js 32；wasm-gc 1 个 async unsupported、native 2 个 panic 测试 unsupported）。细节：`docs/plans/moonbit-foundation/`、`docs/references/moonbit-guide-verification.md`。
- Bug/lesson assessment: lesson 候选——“receipt 语法必须用仓库自带工具校验后再写入，不能凭想象手写”。是否正式写入 `docs/lessons/` 等独立审计结论。
- Audit: 独立闭包审计 `#audit-2026-12-21-moonbit-foundation-1-3f9c2a7e` 给出 **reject**（4 blocking：指南事实错误 ×3、计划机械门）。已修复指南 §5/§14/§泛型/§external/空 trait，统一计数与规则编号，补 wbtest/mut/空 Map/本地 import 样例；roadmap 未勾选，plan 保持 open。记录：`docs/audits/2026/2026-12-21-closure-audit.md`，lesson：`docs/lessons/01-verify-normative-claims-with-the-compiler.md`。
- Audit round 2: `closure-auditor-2` 再次 reject，唯一 blocking 是 §5 测试配方 `partial_match`；已修复，并把 G18b 并入 G18、清理 Plan B 嵌入小节、修正计数/样例/`moon install` 等 minor。重要确认：G1–G30 断言逐条与编译器一致。计划状态面仍等待 draft review 接受，roadmap 仍未勾选。
- Coverage: 补上两个此前 `[U]` 的证据——`examples/c_ffi`（`extern "C"` + `native-stub` + `supported_targets="native"`，native 1 passed）与 `examples/registry`（嵌套 module，`moon add moonbitlang/x@0.5.10`，1 passed）。剩余 `[U]` 只有 `foreign_library` 与发布流程。
- Closure: 第三轮独立审计 `closure-auditor-3` 给出 **pass**（0 P0/P1；receipt 已写入两份计划的 `## Closure`）。roadmap 已勾选 WI1–WI7；WI8 的 delivery commit 待用户确认后执行。
- Delivery prep: 工作树共 67 个改动文件（`git status --porcelain`）：新增 MoonBit 模块骨架（`moon.mod`、`moon.pkg`、`src/lib/*`、`cmd/main/*`）、10 个 examples 包、指南/研究/验证文档、AGE 基线文档、roadmap 与两份计划、审计记录与 lesson；删除模板中的 `onboarding-roadmap.md` 与两个不适用骨架文件。
- Delivery commit message（待确认）:
  `feat(moonbit): bootstrap MoonBit workspace with AI-oriented dev guide`
  body: MoonBit module skeleton on moon 0.1.20261207; guide G1–G30 backed by verified examples; deep-research note; AGE baselines/roadmap/plans/audits; verification results in `docs/references/moonbit-guide-verification.md`.
- Delivery: 第三轮审计 pass、计划 delivery-ready 后，执行 WI8。由于两份计划共享同一工作树且 `commit-plan.mjs` 一次只接受一个 plan 的 payload，由 Plan B 的 delivery commit 承载全部改动；Plan A 的交付随同一 commit（见其 `## Deferred But Adjudicated`）。roadmap 达到 **8/8**。
- Roadmap completion summary（bugs/lessons）: 已记录 lesson `docs/lessons/01-verify-normative-claims-with-the-compiler.md`；没有需要单独建 bug note 的遗留产品缺陷——三篇审计发现的问题都是文档事实错误，已在同一交付中修复。
