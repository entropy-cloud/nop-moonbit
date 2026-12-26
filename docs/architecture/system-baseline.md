# System Baseline

## Purpose

Record the current supported implementation baseline for `nop-moonbit`.

## Baseline

- Runtime shape: MoonBit module `entropy-cloud/nop-moonbit` compiled by `moonc` to four backends (wasm, wasm-gc, js, native); a library package `src/lib`, a CLI package `cmd/main`, verified example packages under `examples/`, web-framework packages and live-PostgreSQL integration tests under `examples/web/`, promotion-source prototypes under `examples/prototypes/`, and the cross-implementation compatibility suite under `nop-compat/` (recorder/runner/suite).
- Frontend stack: none (no browser UI; `js` backend exists for portability, not for a web app).
- Backend stack: MoonBit toolchain `moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d` / `moonrun 0.1.20261207` installed at `~/.moon`; Node.js >= 18 only for the AGE documentation tooling under `tools/`.
- State management approach: not applicable (no application state layer; MoonBit values are GC-managed and mutable through references where the type allows it).
- Data access approach: PostgreSQL 17 via `moonbit-community/postgres@0.1.4`; only the integration tests in `examples/web/pg_crud` and `examples/web/graphql_exec` open real connections (local PostgreSQL required; the env-gated run/skip contract and its gating status are owned by `docs/context/project-context.md` and the ISS-0001 carrier).
- Testing stack: `moon test` (inline tests, blackbox `*_test.mbt`, whitebox `*_wbtest.mbt`), snapshot tests (`inspect` / `debug_inspect` / `json_inspect`), property tests via `moonbitlang/core/quickcheck`, `--target all` across four backends.
- Build and package tools: `moon check/build/test/fmt/info/package`; dependencies through `moon add`; registry `mooncakes.io`.
- Deployment shape: source workspace + reusable library/CLI; no deployed service.
- External platforms or enterprise systems this app must integrate with: PostgreSQL 17 (integration tests only), mooncakes.io ecosystem dependencies (`moonback@0.10.0`, `rabbita@0.20.0`, `async@0.22.5`, `bundle@0.1.0`, `moonbit-community/postgres@0.1.4`), GitHub (Actions CI), mooncakes.io (package registry), cli.moonbitlang.com (toolchain distribution).

## Stable Rules

- Dependency directions: `docs/` is normative text and depends on nothing at build time; `examples/*` may import `src/lib`; `src/lib` must not import `examples/` or `cmd/`; `cmd/main` may import `src/lib`.
- Reusable layer rules: code shared by more than one package lives in `src/lib`; executable-only wiring stays in `cmd/main`.
- Toolchain rules: never hand-edit generated `pkg.generated.mbti`; prefer `moon add` over editing the `moon.mod` import block; every backend claim is verified with `moon test --target all` — the default run passes with no PostgreSQL because the 12 live-database tests skip unless `NOP_PG_LIVE_TESTS=1` (live runs additionally require the documented PostgreSQL prerequisite in `docs/context/project-context.md`).
- Forbidden shortcuts / known anti-patterns: file-name-based pseudo-namespaces; blackbox tests calling unqualified package items; `impl` without `extend` when dot syntax is intended; claiming green without running the command.

## Update Rule

When the supported baseline changes, update this file in the same change.
