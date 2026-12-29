# Architecture Docs Index

## Purpose

`docs/architecture/` defines the stable cross-cutting technical baseline for `nop-moonbit`.

Use `docs/design/` for app-layer feature and business design. Use `docs/architecture/` for technical structure that spans multiple features.

## Suggested Reading Order

1. `project-vision.md`
2. `system-baseline.md`
3. `module-boundaries.md`
4. `coding-conventions.md` / `moonbit-dev-guide.md` when writing code
5. more specific owner docs as the project grows

## Owner-Doc Rules

- keep one document responsible for one stable topic
- explain current rationale and constraints, not step-by-step history
- when implementation changes supported architecture, update the owner doc in the same change
- move rejected options and exploration notes to `docs/analysis/`
- cite the relevant app-layer owner doc under `docs/design/` when the technical rule exists to support a concrete product behavior

## Precedence Boundary

- `docs/design/` owns app behavior and feature semantics
- `docs/architecture/` owns technical structure and cross-cutting implementation rules
- if a question is about persistence or schema truth, the model/schema files themselves are authoritative

## Initial Owner Docs

- `project-vision.md` - product and system intent
- `system-baseline.md` - current stack and runtime baseline
- `module-boundaries.md` - package/module/domain ownership boundaries
- `nop-moonbit-module-map.md` - target modules/packages and dependency graph for the nop MoonBit port (first batch + full-platform plan)
- `nop-roadmap-topology.md` - stable roadmap family identity (`R01`–`R19`), dependency direction and eligibility invariants
- `nop-reference-acceptance.md` - product-level reference usability: claim levels, declared host matrix, J1–J4 reference journeys and gap return

## Technical Standards

Cross-cutting implementation rules for this project (owner docs; keep them current rather than restating them in guides):

| Document | Owns |
| --- | --- |
| `coding-conventions.md` | day-to-day coding conventions for AI and humans |
| `moonbit-dev-guide.md` | MoonBit language/toolchain rules for AI agents (verified compiler baseline G1–G30) |
| `nop-moonbit-naming-and-packaging.md` | module/package naming, repo organisation, mooncakes publishing & CI rules for the nop MoonBit port |
| `nop-compatibility-scope.md` | Nop compatibility boundary: external REST/GraphQL/RPC calls, loaded DSL/model/config files, persistence/exchange formats; internal class/method APIs such as XNode are not compatibility contracts |
| `nop-compatibility-work-slicing.md` | slice boundaries, obligations, deps and per-slice plan-phase skeletons for split oversized compatibility work items; compatibility semantics stay with `nop-compatibility-scope.md` |
| `nop-compat-suite.md` | Nop compatibility test suite (`nop-compat`) design: reusable input/expected fixtures, case format, runner/driver split, subdirectories, versioning and migration to nop-entropy |
| `nop-compatibility-and-parity-testing.md` | using/contributing/auditing the `nop-compat` suite for external-boundary compatibility (scope owned by [nop-compatibility-scope.md](nop-compatibility-scope.md); suite design owned by [nop-compat-suite.md](nop-compat-suite.md)) |
