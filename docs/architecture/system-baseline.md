# System Baseline

## Purpose

Record the current supported implementation baseline for `nop-moonbit`.

## Baseline

- Runtime shape: MoonBit module `entropy-cloud/nop-moonbit` compiled by `moonc` to four backends (wasm, wasm-gc, js, native); a library package `src/lib`, a CLI package `cmd/main`, and verified example packages under `examples/`.
- Frontend stack: none (no browser UI; `js` backend exists for portability, not for a web app).
- Backend stack: MoonBit toolchain `moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d` / `moonrun 0.1.20261207` installed at `~/.moon`; Node.js >= 18 only for the AGE documentation tooling under `tools/`.
- State management approach: not applicable (no application state layer; MoonBit values are GC-managed and mutable through references where the type allows it).
- Data access approach: none (no database, no persistence).
- Testing stack: `moon test` (inline tests, blackbox `*_test.mbt`, whitebox `*_wbtest.mbt`), snapshot tests (`inspect` / `debug_inspect` / `json_inspect`), property tests via `moonbitlang/core/quickcheck`, `--target all` across four backends.
- Build and package tools: `moon check/build/test/fmt/info/package`; dependencies through `moon add`; registry `mooncakes.io`.
- Deployment shape: source workspace + reusable library/CLI; no deployed service.
- External platforms or enterprise systems this app must integrate with: GitHub (Actions CI), mooncakes.io (package registry), cli.moonbitlang.com (toolchain distribution).

## Stable Rules

- Dependency directions: `docs/` is normative text and depends on nothing at build time; `examples/*` may import `src/lib`; `src/lib` must not import `examples/` or `cmd/`; `cmd/main` may import `src/lib`.
- Reusable layer rules: code shared by more than one package lives in `src/lib`; executable-only wiring stays in `cmd/main`.
- Toolchain rules: never hand-edit generated `pkg.generated.mbti`; prefer `moon add` over editing the `moon.mod` import block; every backend claim is verified with `moon test --target all`.
- Forbidden shortcuts / known anti-patterns: file-name-based pseudo-namespaces; blackbox tests calling unqualified package items; `impl` without `extend` when dot syntax is intended; claiming green without running the command.

## Update Rule

When the supported baseline changes, update this file in the same change.
