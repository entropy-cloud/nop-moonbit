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
| `examples/<topic>` | executable evidence for guide rules | `src/lib`, `moonbitlang/core/*` | being imported by `src/lib` | `docs/references/moonbit-guide-verification.md` |
| `docs/` | normative documentation and AI context | none (text only) | compiled code | `docs/index.md` |
| `tools/` | AGE workflow tooling (Node ESM) | Node.js >= 18, vendored `js-yaml` | MoonBit packages | `docs/age-guides/plan-authoring-and-execution.md` |
| `.githooks/` | commit-time doc guards | `tools/*.mjs`, Node.js | network access | `docs/context/project-context.md` |

Application shells: `cmd/main` is the only executable package.
Domain modules: none yet — this project has no business domain; `src/lib` is the shared utility layer.
Shared UI/components: none (no UI).
Data/service layer: none (no persistence or services).
State layer: none.
Test ownership: tests live next to their package (`*_test.mbt` blackbox, `*_wbtest.mbt` whitebox, inline `test` blocks); cross-package evidence lives in `examples/`.

## Rule

If a recurring design argument depends on module ownership, write the answer here instead of re-litigating it in chat.
