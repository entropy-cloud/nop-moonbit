# Domain Design Guidelines

## Purpose

This file defines project-level domain-design ownership rules: which domain area is owned by which design doc, and how cross-domain concerns are attributed. Generic product-design rules belong in the relevant requirement and design docs; this file records only the project-specific ownership map and local interpretation.

## When To Use This File

Use it when the project has more than a few business domains and a reader needs a single map from "a concept changed" to "which design doc owns it". `nop-moonbit` has no business domains; the map below covers the technical knowledge areas instead.

## Domain Ownership Map

| Domain area | Owner Doc | Owns |
| --- | --- | --- |
| MoonBit 语言实践 | `docs/architecture/moonbit-dev-guide.md` | 规则 G1–G30、工作流、常见错误 |
| MoonBit 证据 | `docs/references/moonbit-research.md`、`docs/references/moonbit-guide-verification.md` | 研究问题、证据等级、规则验证结果 |
| 项目身份与验证命令 | `docs/context/project-context.md` | 项目名、技术基线、真实命令 |
| 代码路由 | `docs/context/codebase-map.md` | 入口、常见变更路径、脆弱文件 |
| 自主性边界 | `docs/context/ai-autonomy-policy.md` | autonomy 等级、受保护区 |
| 技术基线 | `docs/architecture/system-baseline.md` | 运行时形状、依赖方向、稳定规则 |
| 应用表面 | `docs/design/app-overview.md` | CLI/库/文档/样例四种表面 |
| 工作流 | `docs/age-guides/roadmap-authoring.md`、`roadmap-goal-execution.md`、`plan-authoring-and-execution.md` | roadmap/plan/审计的格式与流程 |

## Cross-Domain Attribution

- 指南（`moonbit-dev-guide.md`）拥有“怎么写 MoonBit”的规范性规则；研究记录只提供证据，不复制规则全文。
- 验证记录拥有“哪条规则被哪个样例证明”；指南只引用编号，不复制结果表。
- 项目基线与架构文档拥有“这个仓库是什么”；roadmap/plan 拥有“下一步做什么”。
- 共享概念（例如“后端差异”“包边界”）由架构基线拥有，指南引用它。

## Writing Rules

- Keep the distinction between end-user actions, admin actions, and system-automatic actions clear. 本项目没有 end-user；角色见 `docs/design/roles-and-permissions.md`。
- Even when implementation advances in small slices, keep behavior definitions formal, not throwaway demo semantics.
- Persisted field sets, status codes, and dictionary values are owned by the project's contract/model source of truth, not restated as prose here.
- Implementation order belongs in `docs/roadmaps/` or `docs/plans/`, not in domain design docs.

## Update Rule

Update this file only when domain ownership mapping or local interpretation changes. If only a single feature's supported behavior changes, update the owning design doc instead.
