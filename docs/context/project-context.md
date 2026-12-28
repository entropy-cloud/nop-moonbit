# Project Context

## Purpose

The shortest static baseline an AI agent needs before doing useful work: identity, documentation freshness, technical stack, and verification commands.

Update it in place. Do not create dated copies.

This file intentionally does **not** track "what is being worked on right now". That is found by scanning unfinished plans in `docs/plans/`. Keeping high-churn active-work state here makes the file hard to maintain and prone to staleness.

## Companion Context Files

This file is the AI entry point. The following `docs/context/` companions are read on demand — any coordinating session loads this file first, then routes to them:

| File | When to read |
|---|---|
| `ai-autonomy-policy.md` | Before any task that changes code, model, or product behavior — autonomy levels, Protected Areas, reviewer availability |
| `codebase-map.md` | When locating code, making cross-module changes, or entering an unfamiliar area — entry points, common change routes, fragile files |

When facts conflict or it is unclear which doc is authoritative, read `docs/age-guides/doc-organization.md` (Source-Of-Truth Precedence + Legacy Or Stale-Docs Mode).

## Project Identity

- Project name: nop-moonbit
- Product type: MoonBit development workspace + AI-oriented development knowledge base
- Primary users: AI coding agents (and the human operator steering them)
- Documentation freshness: `fresh`

**Freshness gating:**

- If freshness is `stale` or `unknown`, agents may research, audit, and draft alignment docs, but must not implement product behavior until the baseline is re-established or a human confirms intended behavior.
- If freshness is `partially stale`, agents may implement only slices whose requirement, owner doc, codebase-map route, and touched code area have been verified fresh; otherwise treat the slice as `plan-first` or `research-only`.
- AI may not mark stale docs fresh without human confirmation or human-approved owner-doc evidence.

## Current Technical Baseline

- Frontend stack: none (no web UI); MoonBit CLI/library packages only
- Backend stack: MoonBit toolchain (`moon` 0.1.20261207, `moonc` v1.0.0-rc2), multi-backend output (wasm / wasm-gc / js / native)
- Database/model source: live PostgreSQL only via the env-gated example tests (see prerequisite below); no production database layer

## Verification Commands

All commands run from the project root. The toolchain is not on `PATH` by default in this machine's shell, so prefix with `export PATH="$HOME/.moon/bin:$PATH"` (or add it to the shell profile).

| Purpose                   | Command |
| ------------------------- | ------- |
| Install dependencies      | 工具链：`curl -fsSL https://cli.moonbitlang.com/install/unix.sh \| bash`；MoonBit 依赖：`moon add <pkg>` |
| Run app locally           | `moon run cmd/main` |
| Typecheck / compile check | `moon check --deny-warn` |
| Full-backend typecheck    | `moon check --deny-warn --target all` |
| Build                     | `moon build` |
| Lint / static check       | `moon check --deny-warn` + `moon fmt --check` + `node tools/plan-status.mjs --roadmap docs/roadmaps/nop-first-batch-roadmap.md` + `node tools/plan-status.mjs --list` |
| Unit tests                | `moon test --target all` — passes with no PostgreSQL when `NOP_PG_LIVE_TESTS` is unset; set `NOP_PG_LIVE_TESTS=1` with the PostgreSQL prerequisite below to run the 12 live-database tests (pg_crud 9 + graphql_exec 3) |
| E2E / integration tests   | 真库集成测试：`examples/web/pg_crud`（9）+ `examples/web/graphql_exec`（3），native target，需本地 PostgreSQL（见下方前置条件）；当前 `moon test --target all` / `moon fmt --check` 门禁状态由 ISS-0001 carrier 承接 |

### PostgreSQL prerequisite (live-database tests only)

The live tests in `examples/web/pg_crud` (9), `examples/web/graphql_exec` (3) and `examples/nop-service` (live smoke, registered-only) run only when `NOP_PG_LIVE_TESTS` is exactly `1`; otherwise they return before opening any connection, so the default `moon test --target all` needs no database and never hangs. When the gate is on they require a local PostgreSQL on host `127.0.0.1:5432`, database `web_frameworks_w7`, user `abc`, trust auth (no password). Connection URLs can be overridden via `PG_CRUD_URL` / `PG_EXEC_URL`. TLS is explicitly disabled (`ssl_mode=Disable`) because the local server is plaintext; against the default `VerifyFull` mode the driver fails `ready()` immediately. Residual risk: with the gate on and a non-PostgreSQL listener on 5432, `pgpool` blocks on connect (upstream has no bounded connect timeout) — the gate guarantees the default run only.

## Optional Layers Currently In Use

Mark only the optional layers this project actually maintains.

- [ ] `docs/discussions/`
- [x] `docs/audits/`
- [ ] `docs/testing/`
- [x] `docs/skills/`
- [x] `docs/analysis/` (on-demand directory, in active use: 2026-12-24 value analysis, 2026-12-26 docs/design deep audit as normative inputs)
- [ ] `docs/retrospectives/`
- [x] `docs/lessons/`
- [x] `docs/references/` (on-demand directory, created for MoonBit research notes)
- [x] `docs/input/` (on-demand directory, created for the project scan)

## AI Block Conditions

AI MUST stop and wait for human input before proceeding when:

- verification commands are all placeholders and cannot be inferred from the project
- any change touches payment or data-deletion paths with no existing test coverage and no owner doc describing expected behavior
- no requirement or owner doc describes the intended behavior of the change — do not implement into a vacuum (whether a requirement/owner doc exists is checked against `docs/requirements/` and `docs/design/`, not a field here)

These are project-specific hard stops in addition to `AGENTS.md`, `docs/context/ai-autonomy-policy.md`, source-of-truth conflict rules, and required plan/closure audit rules.

For ambiguity that does not affect user-visible behavior, contracts, protected areas, or closure evidence, resolve by writing assumptions into the relevant doc and proceed according to the autonomy policy. Mark uncertain assumptions explicitly so humans can review later.

## Notes For AI Agents

- If this file is empty or stale, ask for or create a context update before large implementation work.
- **Current work in progress**: inspect unfinished plans in `docs/plans/`, not this file.
- AI autonomy defaults to `implement`; it is gated by freshness (above) and Protected Areas (`ai-autonomy-policy.md`). No per-slice autonomy value is maintained here — autonomy labels are written as inline `autonomy: <label>` annotations at the end of roadmap work-item lines (same slot as `deps:`; no annotation means `implement`), per `docs/context/ai-autonomy-policy.md`.
- AI may correct factual context from live repo evidence, but must not mark stale docs fresh or downgrade protected areas without human confirmation.
- Do not report verification success while the verification command table still holds placeholders.
