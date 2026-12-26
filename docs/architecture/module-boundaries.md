# Module Boundaries

## Purpose

Define the main code ownership boundaries for `nop-moonbit`.

## Recommended Sections

- Application shells
- Domain modules
- Shared UI/components
- Data/service layer
- State layer
- Test ownership

## Package Ownership Map

For each module or package family, capture:

| Package family | Responsibility | Allowed dependencies | Forbidden dependencies | Owner docs that govern it |
| --- | --- | --- | --- | --- |
| `src/lib` | reusable, I/O-free MoonBit utilities | `moonbitlang/core/*` packages declared in its `moon.pkg` | `cmd/`, `examples/`, any host-specific I/O package | `docs/architecture/system-baseline.md` |
| `cmd/main` | thin executable shell (`fn main`) | `src/lib` | business logic, duplicated helpers | `docs/design/app-overview.md` |
| `examples/<topic>` | executable evidence for guide rules and prototypes | `src/lib`, `moonbitlang/core/*`, mooncakes packages declared in the root `moon.mod`（moonback / postgres / rabbita / async / bundle / x）, same-module `examples/prototypes/*` and `modules/nop-graphql-schema` | being imported by `src/lib` | `docs/references/moonbit-guide-verification.md` |
| `docs/` | normative documentation and AI context | none (text only) | compiled code | `docs/index.md` |
| `tools/` | AGE workflow tooling (Node ESM) | Node.js >= 18, vendored `js-yaml` | MoonBit packages | `docs/age-guides/plan-authoring-and-execution.md` |
| `.githooks/` | commit-time doc guards | `tools/*.mjs`, Node.js | network access | `docs/context/project-context.md` |

Application shells: five executable packages (`pkgtype(kind: "executable")`): `cmd/main`, `examples/web/minimal_http`, `examples/web/pg_crud`, `examples/web/fullstack_notes/server`, `examples/web/fullstack_notes/browser`. The `examples/web/` packages `graphql_exec`, `http_router_wasm_probe` are web library packages (no `pkgtype(kind: "executable")`, no `pub fn main`) that also import mooncakes packages. (`graphql_schema` is promoted to `modules/nop-graphql-schema`; the example copy is deleted.)
Domain modules: no business-domain module in the root module; the modules of the Nop reference implementation are owned by `docs/architecture/nop-moonbit-module-map.md` and become their own modules under `modules/` once materialized. `src/lib` is the shared utility layer.
Shared UI/components: none (no UI).
Data/service layer: PostgreSQL integration-test surface only (`examples/web/pg_crud`, `examples/web/graphql_exec`; env-gated live tests, see `docs/context/project-context.md`); no production data/service layer.
State layer: none.
Test ownership: tests live next to their package (`*_test.mbt` blackbox, `*_wbtest.mbt` whitebox, inline `test` blocks); cross-package evidence lives in `examples/`.

## Rule

If a recurring design argument depends on module ownership, write the answer here instead of re-litigating it in chat.
