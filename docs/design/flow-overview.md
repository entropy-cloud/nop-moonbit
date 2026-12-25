# Flow Overview

## Purpose

This file is the project's global flow overview, organized in three layers:

- L1 macro page/flow navigation: how users move between surfaces
- L2 state machines: the core business object state machines
- L3 cross-domain common rules: eligibility, snapshot, and recovery semantics that span domains

Per-domain detail lives in its own owner doc. This file gives the global view and cross-domain mapping only; it does not repeat in-domain rules.

## When To Use This File

Use it when the project has multiple business domains and cross-domain flows, so a reader needs one global view instead of assembling it from many domain docs. `nop-moonbit` has no business domain, so the only real flow is the AGE development loop; it is recorded here because it spans several owner docs.

## Boundaries

- This file owns global flow sequencing, the state/domain/doc/page mapping, and cross-domain common rules.
- Full business rules for each state/action are owned by the relevant domain doc.
- Persisted status-code dictionaries are owned by the project's contract/model source of truth.
- Technical implementation (scheduling, integration protocol) is owned by `docs/architecture/`.

## Document Map

| Domain | Owner Doc |
| --- | --- |
| AGE 交付循环 | `docs/age-guides/roadmap-goal-execution.md` |
| 计划格式与 receipt 语法 | `docs/age-guides/plan-authoring-and-execution.md` |
| MoonBit 开发实践 | `docs/architecture/moonbit-dev-guide.md` |

---

## L1 — Macro Flow

```mermaid
flowchart LR
    A["用户目标"] --> B["roadmap work items"]
    B --> C["plan (draft)"]
    C --> D["独立 draft review"]
    D --> E["执行 + 验证"]
    E --> F["独立 closure audit"]
    F --> G["勾选 roadmap + 日志"]
    G --> B
```

---

## L2 — State Machines

Plan 生命周期（`docs/age-guides/plan-authoring-and-execution.md`）：

```mermaid
stateDiagram-v2
    [*] --> draft: "写计划"
    draft --> active: "独立 draft review 接受"
    active --> held: "等待决策/依赖"
    held --> active: "解除"
    active --> [*]: "closure audit 接受（完成是推导出来的）"
    draft --> cancelled: "取消"
    active --> superseded: "被新计划取代"
```

Roadmap work item 状态只有复选框：未勾选 = 未完成；勾选的前提是 delivering plan 的闭包审计通过。

### State-Domain-Doc-Page Mapping

| State | Owning domain | Owner Doc | Related page |
| --- | --- | --- | --- |
| roadmap unchecked | AGE 交付循环 | `docs/age-guides/roadmap-goal-execution.md` | `docs/roadmaps/moonbit-foundation-roadmap.md` |
| plan draft/active | 计划格式 | `docs/age-guides/plan-authoring-and-execution.md` | `docs/plans/moonbit-foundation/` |
| audit accepted | 审计 | `docs/age-guides/audit-execution.md` | `docs/audits/` |

---

## L3 — Cross-Domain Common Rules

### Eligibility

- [Rule] 只有 `docs/context/project-context.md` 的验证命令是真实命令时，才能报告任何 green。
- [Rule] 只有 closure audit 接受后，才允许勾选 roadmap 复选框。

### Price / inventory / real-time data

- [Rule] 不适用（无交易/库存/实时数据）。

### Snapshot semantics

- [Rule] 计划执行期间冻结 in-flight scope；新发现的工作写成 successor 或 roadmap 新 WI，不静默扩 scope。
- [Rule] 依赖是 `--depth 1` 快照；升级需显式 `moon update` / `moon upgrade`。

### Recovery semantics

- [Rule] 中断后用文件恢复状态：roadmap 复选框、plan 的 phase 复选框、`docs/logs/`，而不是回忆对话。
- [Rule] 仓库损坏/丢失时从 `~/ai/moonbit` 的语料与 mooncakes 注册表重新获取依赖。

## References

| Doc | Path | Notes |
| --- | --- | --- |
| Roadmap authoring | `docs/age-guides/roadmap-authoring.md` | roadmap 格式 |
| Roadmap execution | `docs/age-guides/roadmap-goal-execution.md` | 交付循环 |
| Plan authoring | `docs/age-guides/plan-authoring-and-execution.md` | plan/receipt 格式 |
| Audit execution | `docs/age-guides/audit-execution.md` | 审计规则 |
