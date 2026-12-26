# Codebase Map

## Purpose

This file gives AI agents a compact map of the live repository so they do not rediscover the structure by repeatedly searching imports and directories.

Keep it current enough to route common work. Do not turn it into a full architecture document.

## Entry Points

| Area | Path | Notes | Last Verified | Confidence |
| --- | --- | --- | --- | --- |
| MoonBit module manifest | `moon.mod` | module `entropy-cloud/nop-moonbit`, `preferred_target = "wasm"`, dependencies live in its `import` block | 2026-12-21 | high |
| Library package | `src/lib/` | `backoff.mbt` + blackbox `backoff_test.mbt` + whitebox `backoff_wbtest.mbt` | 2026-12-21 | high |
| Executable package | `cmd/main/` | imports `entropy-cloud/nop-moonbit/src/lib`; `pkgtype(kind: "executable")` | 2026-12-21 | high |
| Verified examples | `examples/<topic>/` | `basics`, `traits`, `errors`, `testing`, `concurrency`, `js_interop`, `c_ffi`, `packages/{lib,app}` + 嵌套 module `registry`（`find examples -name moon.pkg` 为准）；每个都是带内联测试的包 | 2026-12-21 | high |
| Web-framework packages | `examples/web/` | 5 包（minimal_http、pg_crud、graphql_exec、http_router_wasm_probe、fullstack_notes/{server,browser,notes}）；真 PostgreSQL 集成测试（env 门控）+ wasm/js 探针；注意各 `moon.pkg` 的 `supported_targets` 声明。graphql_schema 不在此列：实现已提升为 `modules/nop-graphql-schema`，示例副本已删除（WI18） | 2026-12-27 | high |
| Prototype packages | `examples/prototypes/` | 8+ 包（delta_merge、doc_meta、enum_vm、eql_subset、mqtt_codec、porting_verify、state_machine、ts_query、value_and_errors）；first-batch 提升源 | 2026-12-26 | high |
| Parser walkthrough | `examples/parser_walkthrough/` | 分阶段解析器教学样例 | 2026-12-26 | high |
| Compatibility suite | `nop-compat/` | 孵化 canonical/非发布 module——跨实现 Nop 兼容套件测试资产（测试资产，不加入 `nop-*` 发布 module 清单）；suite 下 schema/drivers/cases/templates/case 目录已落位；owner doc `docs/architecture/nop-compat-suite.md` | 2026-12-27 | high |
| Audit probes | `examples/audit_probes/` | nested module (root `moon` commands skip it); 41 probes backing the docs/design deep audit, several intentionally broken; rerun with `../../examples/audit_probes/run-all.sh`; never `moon fmt` the whole module | 2026-12-26 | high |
| AI development guide | `docs/architecture/moonbit-dev-guide.md` | normative MoonBit practice; rule ids G1–G30 | 2026-12-21 | high |
| Guide verification | `docs/references/moonbit-guide-verification.md` | rule → example → command mapping | 2026-12-21 | high |
| MoonBit research | `docs/references/moonbit-research.md` | evidence-graded research questions RQ1–RQ7 | 2026-12-21 | high |
| Project scan | `docs/input/project-scan.md` | real toolchain versions and command results | 2026-12-21 | high |
| AGE workflow tooling | `tools/*.mjs` | doc guards, plan status, commit plan, drift check | 2026-12-21 | high |
| Git hook | `.githooks/pre-commit` | runs timeliness/garbled/plan checks; wired via `core.hooksPath` | 2026-12-21 | high |
| CI | `.github/workflows/check.yml` | `moonbit` job (check/fmt/test) + `age-docs` job | 2026-12-21 | high |

## Common Change Routes

| Task Type | Start Here | Then Check | Verification | Last Verified | Confidence |
| --- | --- | --- | --- | --- | --- |
| Add a MoonBit package | new directory with `moon.pkg` | `moon.mod` (no change needed), importers | `moon check --deny-warn` | 2026-12-21 | high |
| Add or change a guide rule | `docs/architecture/moonbit-dev-guide.md` | rule id table, `examples/`, verification doc | `moon test --target all` + `node tools/check-doc-references.mjs` | 2026-12-21 | high |
| Add a verified example | `examples/<topic>/moon.pkg` + `.mbt` | guide rule id it backs | `moon test examples/<topic>` | 2026-12-21 | high |
| Add a dependency | `moon add owner/pkg` | `moon.mod` import block | `moon check --deny-warn` | 2026-12-21 | high |
| Change toolchain/backend assumptions | `moon.mod` (`preferred_target`) | `docs/context/project-context.md`, guide §7 | `moon test --target all` | 2026-12-21 | high |
| Change AGE doc guards | `tools/*.mjs` | pre-commit hook, CI `age-docs` job | `node tools/check-doc-references.mjs` etc. | 2026-12-21 | high |
| Add or change a nop-compat case | `nop-compat/suite/`（资源；目录骨架已落位，suite.json/case 模板由 roadmap WI2 冻结）+ `nop-compat/runner/`（消费） | owner doc `docs/architecture/nop-compat-suite.md`、`docs/roadmaps/nop-compat-suite-roadmap.md` | suite runner 实跑 + `node tools/check-doc-references.mjs` | 2026-12-27 | high |
| Update roadmap/plan status | `docs/roadmaps/`, `docs/plans/` | `docs/age-guides/roadmap-authoring.md` | `node tools/plan-status.mjs --roadmap <file>` | 2026-12-21 | high |

## Large Or Fragile Files

| Path | Risk | Preferred Approach |
| --- | --- | --- |
| `docs/architecture/moonbit-dev-guide.md` | normative; rule ids are referenced by the verification doc | change the rule and its evidence together; never renumber silently |
| `docs/references/moonbit-guide-verification.md` | claims must match runnable examples | re-run `moon test --target all` before editing results |
| `tools/plan-status.mjs`, `tools/consumer-ledger.mjs` | vendored AGE engine logic | do not edit; treat as upstream |
| `tools/vendor/js-yaml.mjs` | vendored dependency | do not edit |
| `.githooks/pre-commit` | runs the doc guards on every commit | keep fail-open behavior (no Node → skip) |
| `moon.mod` | module identity and dependency block | edit through `moon add`/`moon remove` where possible |

## Project-Specific Search Hints

- Consumer plan inventory: `node tools/plan-status.mjs --list`; unfinished query: `--unfinished`. Use built-in Read tools for actual plan content. Delivery workflow: `docs/age-guides/roadmap-goal-execution.md`.
- MoonBit API discovery: `moon ide doc "<query>"` (better than grep), `moon ide outline .`, `moon ide peek-def <sym>`.
- Guide rule anchors: `grep -n 'G[0-9]\\+' docs/architecture/moonbit-dev-guide.md`.
- Example inventory: `find examples -name 'moon.pkg'`.
- Avoid editing generated files: `*.mbti` (`pkg.generated.mbti`), `_build/`.

## Update Rule

Update this file when a change creates a new major entry point, moves common code, adds a new test location, or repeatedly causes agents to rediscover the same path.

If a listed path is missing, placeholders remain, or live imports contradict this map, do not treat the map as authority. Verify with the live repo, then update the map or mark the row low confidence before implementation.
