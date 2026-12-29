# nop-moonbit Docs Index

## Purpose

This `docs/` tree is the durable memory and routing surface for `nop-moonbit`.

- start here before making workflow, requirement, design, or implementation changes
- prefer the smallest file that answers the current question
- keep durable conclusions in files, not only in chat

## Routing Authority

- `docs/index.md` (this file) owns navigation and directory responsibilities
- `AGENTS.md` owns agent workflow rules and task routing
- `docs/design/` and `docs/architecture/` own the stable project attractor

## Read This First

| If you need to... | Read |
| --- | --- |
| Understand mandatory AI context | `docs/context/README.md` → `project-context.md`, `ai-autonomy-policy.md`, `codebase-map.md` |
| Record a requirement clarification discussion | `docs/age-guides/discussion-writing.md` |
| Distill a durable lesson | `docs/age-guides/lesson-writing.md` |
| Process raw external input | `docs/age-guides/input-processing.md` |
| Record manual/exploratory testing | `docs/age-guides/testing-writing.md` |
| Look up coding conventions | `docs/architecture/coding-conventions.md` |
| Design reflection-metadata registration / codegen for dynamic binding surfaces (expression engine, IoC, serialization) | `docs/architecture/reflection-metadata-codegen.md` |
| Design comment-metadata extraction (doc tags, custom extensions, declaration-AST tooling) | `docs/architecture/comment-metadata-extraction.md` |
| Name modules/packages, organise GitHub/mooncakes for the nop MoonBit port | `docs/architecture/nop-moonbit-naming-and-packaging.md` |
| Decide target modules/packages and dependency graph for the nop MoonBit port | `docs/architecture/nop-moonbit-module-map.md` |
| Decide the Nop compatibility scope (external REST/GraphQL/DSL/config/data boundaries, not internal classes or methods) | `docs/architecture/nop-compatibility-scope.md` |
| Split or plan oversized Nop compatibility work items (slice boundaries, obligations, deps, per-slice plan-phase skeletons) | `docs/architecture/nop-compatibility-work-slicing.md` |
| Design or extend the Nop compatibility test suite (`nop-compat`) / decide case format, runner and submodules | `docs/architecture/nop-compat-suite.md` |
| Contribute or run compatibility tests / audit the `nop-compat` suite | `docs/architecture/nop-compatibility-and-parity-testing.md` |
| Write MoonBit code (AI-oriented rules) | `docs/architecture/moonbit-dev-guide.md` |
| Learn MoonBit deeply / port nop code | `docs/moonbit-guide/index.md` |
| Check which guide rules are verified | `docs/references/moonbit-guide-verification.md` |
| Deep-dive MoonBit evidence | `docs/references/moonbit-research.md` |
| Follow the default development workflow | `docs/age-guides/application-development-workflow.md` |
| Run the roadmap → goal-directed → accepted-plan delivery loop | `docs/age-guides/roadmap-goal-execution.md` |
| Know where a document belongs / how to name it | `docs/age-guides/doc-organization.md` |
| Choose the next work item | the roadmap in `docs/roadmaps/` + `docs/age-guides/roadmap-authoring.md` |
| Identify roadmap family identity / dependency direction / eligibility invariants | `docs/architecture/nop-roadmap-topology.md` + `docs/roadmaps/README.md` |
| Decide product/reference usability (reference journeys, declared host matrix, claim levels) | `docs/architecture/nop-reference-acceptance.md` |
| Understand the project goal and product shape | `docs/architecture/project-vision.md` → `docs/design/app-overview.md` |
| Understand the current app-layer baseline | `docs/design/app-overview.md` |
| Understand the current technical baseline | `docs/architecture/system-baseline.md`, `module-boundaries.md` |
| Route a task before coding | `AGENTS.md` Task Routing → `docs/skills/README.md` + the owner doc |
| Start or review a non-trivial implementation | `docs/age-guides/plan-authoring-and-execution.md` + the active plan |
| Review audit workflows | `docs/age-guides/audit-execution.md` + the relevant prompt in `docs/skills/common/` |
| Pre-flight a non-trivial change hand-off | `docs/age-guides/change-handoff-checklist.md` |
| Clarify a fuzzy requirement | `.agents/skills/nop-grillme/SKILL.md` |
| Read raw external inputs (on demand) | create `docs/input/` per `docs/age-guides/doc-organization.md` |
| Review tradeoffs or open investigations | `docs/analysis/README.md` |
| Review recent implementation history | `docs/logs/index.md` |
| Look up a past subtle regression | `docs/bugs/` (guide: `docs/age-guides/bug-fix-writing.md`) |
| Review durable lessons | `docs/lessons/README.md` |
| Read implementation-ready requirements | `docs/requirements/README.md` |

## Recommended Default Path

1. `docs/context/`
2. `docs/roadmaps/` when choosing work
3. `docs/requirements/` → `docs/design/` / `docs/architecture/`
4. route the task and select candidate skills
5. `docs/plans/<roadmap-slug>/` when planning triggers apply
6. independent execution → independent closure audit
7. `docs/logs/`, and `docs/bugs/` when needed

## Directory Roles

Default skeleton:

- `docs/context/` - mandatory AI context and autonomy rules
- `docs/age-guides/` - AGE workflow and record-format guides (normative method; project-independent)
- `docs/roadmaps/` - roadmaps: milestone/work-item status surfaces
- `docs/plans/<roadmap-slug>/` - execution plans with closure criteria
- `docs/requirements/` - synthesized implementation-ready requirements
- `docs/design/` - stable app-layer owner docs
- `docs/architecture/` - stable technical owner docs + cross-cutting technical standards (coding / MoonBit / package naming / Nop compatibility & parity testing)
- `docs/handbook/` - project-authored operational handbook/runbooks/tutorials (created on demand)
- `docs/references/` - reference material collected from outside (created on demand)
- `docs/audits/` - stored audit records
- `docs/analysis/` - investigations and tradeoffs
- `docs/lessons/` - durable engineering lessons
- `docs/bugs/` - regression history and root-cause notes
- `docs/issues/` - unresolved-issue intake, one `ISS-NNNN-<slug>.md` per problem (`docs/age-guides/issue-writing.md`; on demand)
- `docs/registries/` - manually maintained machine-readable authoritative registries with schema + validator (on demand)
- `docs/generated/` - derived read-only indexes/reports, regenerable, never hand-edited (on demand)
- `docs/logs/` - dated implementation memory
- `docs/skills/common/` (+ your shelf) - reusable prompts and playbooks
- `docs/moonbit-guide/` - 分门别类的 MoonBit 惯用法文档（入口 `docs/moonbit-guide/index.md`）

On-demand (see `docs/age-guides/doc-organization.md`): `docs/discussions/`, `docs/input/`, `docs/testing/`, `docs/references/`, `docs/retrospectives/`, `docs/examples/`, `docs/archive/`.

## Core Principle

Use files for durable truth: requirements capture what to build; design and architecture capture what must stay true; roadmaps capture what remains; plans capture how a slice closes; audits capture how claims were challenged; logs, tests, and bug notes preserve proof and memory.

## Naming Rule

Stable owner docs keep stable names; time-sensitive records use dated names — see `docs/age-guides/doc-organization.md`.
