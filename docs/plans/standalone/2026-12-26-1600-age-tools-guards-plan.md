---
status: active
mission: standalone
work-item: local:audit-fix-07
verify: [age-docs, plan-check, plan-roadmap]
---

# 2026-12-26-1600-age-tools-guards-plan AGE Tools And Guards Alignment (ISS-0015/0018/0024/0030/0031/0040)

> Source: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md §3 (5), §4.1 V-06, §4.6 G-02/G-05/G-07/G-08/G-12, §6 item 7, §8, §9; carriers docs/issues/ISS-0015, ISS-0018, ISS-0024, ISS-0030, ISS-0031, ISS-0040.
> Related: docs/issues/ISS-0016 (standalone-plan ledger repair — separate plan, not here).

## Current Baseline

- `tools/plan-status.mjs` `--roadmap` is fence-aware counting only: no duplicate work-item rejection, no milestone/WI structure validation, no error on column-0 checkboxes outside milestone blocks. `docs/age-guides/roadmap-authoring.md` (lines 7, 73, 76) promises all three as the structural check. `docs/context/project-context.md` Lint row points at the completed `moonbit-foundation-roadmap.md` (prints "8/8 ALL COMPLETE").
- `tools/age-drift.mjs` `readOrigin` rejects any `origin.schema !== 1` ("Invalid AGE origin metadata"), but `.age-origin.json` is `"schema": 2` / `ageVersion 0.2.0`; `node tools/age-drift.mjs` exits 2 today. `docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md` claims origin schema 2 compatibility. No method doc mentions `age-drift`, `AGE_VERSION`, or `.age-origin.json`.
- `.github/workflows/check.yml` `setup-moonbit` step has no version input; project baseline is `moon 0.1.20261207` (six doc sites). `git remote -v` is empty, so CI has never run.
- `docs/analysis/README.md` links two nonexistent files (`2026-11-17-0230-goal-roadmap-capability-boundaries.md`, `2026-11-17-0100-age-v2-refactor-effectiveness-review.md`) and omits the existing `2026-12-22-moonbit-porting-candidates.md`. `tools/check-doc-references.mjs` `DOC_ROOTS` excludes `docs/analysis`.
- `tools/check-doc-references.mjs` `RETIRED_BASELINE_DOCS` lists three live docs of THIS repo (`docs/context/project-context.md`, `docs/context/codebase-map.md`, `docs/architecture/module-boundaries.md`) plus entries for files that do not exist here (`dsh-*` and other template-repo leftovers); its first-party root-relative prefix table omits `examples/`, so real `examples/...` backtick paths fail or are silently masked as `retired`.
- `.githooks/pre-commit` silently skips non-ledger plan files under `docs/plans/`; `check-docs-garbled.mjs` runs diagnostic-only everywhere (5 likely-garbled candidates currently unadjudicated); `tools/consumer-ledger.mjs` accepts the undocumented `models=` suffix and combined work-item forms and does not validate `hold` against `status: held`; AGENTS.md Hard Rule 5's directory list and `tools/check-doc-timeliness.mjs` actual scan scope disagree; nit drift in `docs/context/project-context.md` ("replaces the old … gate" narration), `docs/age-guides/application-development-workflow.md` Stage 0 (duplicate `doc-organization.md` entry), `.agents/skills/nop-grillme/SKILL.md` (`name: grillme`, no `nop-` prefix), `docs/skills/common/plan-audit-prompt.md` (two severity scales), `docs/skills/README.md` (registry row with 5 cells in a 4-column table), and `START-HERE-after-copy.md` (references a nonexistent `install-age.sh` plus mvn/dotnet/npm examples foreign to this repo).
- Note: a concurrent session modified AGENTS.md — the executor re-reads it live before touching anything related to Hard Rule 5.

## Goals

- The roadmap structural checks promised by `roadmap-authoring.md` exist and run against a live roadmap; the Lint row exercises them.
- `age-drift.mjs` runs green against the current `.age-origin.json` (schema 2) and the tool is described in an owner doc.
- CI toolchain is pinned to the documented baseline and CI activation is recorded as a human decision with a reopening event.
- `docs/analysis/` links all resolve, the index is complete, and the reference guard scans `docs/analysis`, trusts live docs fully, and resolves `examples/` paths.
- Guard wiring and rule text agree: non-ledger plan files are rejected by pre-commit, garbled detection blocks at its call sites, `consumer-ledger.mjs` validates `hold`, Hard Rule 5 vs timeliness scope is adjudicated, and the listed nit drift is fixed.
- Each fixed issue is flipped to `exited` per `docs/age-guides/issue-writing.md`.

## Non-Goals

- The standalone-plan ledger repair (ISS-0016) and its two non-conforming plan files — separate carrier, separate plan.
- Configuring a git remote or any other CI activation step (human decision; see Deferred But Adjudicated).
- Any change under `src/doc_lexer/`, `src/doc_ast/`, `docs/plans/porting-difficulties/2026-12-26-1430-*`.
- Rewriting the AGE guides beyond the single-sentence touchpoints named in scope.
- No git commit/push in this plan; delivery is working-tree only for this standalone slice.

## Task Route

- Type: `implementation-only change`
- Owner Docs: `docs/age-guides/roadmap-authoring.md`, `docs/age-guides/doc-organization.md`, `docs/age-guides/issue-writing.md`, `docs/context/project-context.md`, `docs/analysis/README.md`
- Skill Selection Basis: `Skill: none` for tool edits (mechanical, locally verified); `docs/skills/common/document-audit-prompt.md` mindset for the doc-text fixes in Phase 5.

## Infrastructure And Config Prereqs

- Node.js available locally (guards are zero-dependency `.mjs` scripts).
- Bound verification keys (exact commands):
  - `age-docs` = `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`
  - `plan-check` = `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md`
  - `plan-roadmap` = `node tools/plan-status.mjs --roadmap docs/roadmaps/nop-first-batch-roadmap.md`
- No ports, secrets, or data migrations. Rollback = revert the touched files; every `.mjs` change stays behavior-preserving for previously-green inputs except where an issue explicitly requires stricter rejection.

## Phase 1 — Roadmap Structural Checks (ISS-0015)

Targets: `tools/plan-status.mjs`, `tools/plan-status.test.mjs` (new, only if a self-test is added), `docs/context/project-context.md`
Skill: `none`

- [x] Fix: implement in the `cmdRoadmap` branch of `tools/plan-status.mjs` the three checks promised by `docs/age-guides/roadmap-authoring.md`: (a) duplicate work-item ids (first token after the checkbox) are rejected; (b) column-0 checkboxes outside `### M<n>` milestone blocks are structural errors (code fences and indented lines still never count); (c) milestone/WI structure validation (`### M<n>` headers parse, every work item sits inside a milestone). Keep the existing fence-aware counting output and exit codes 0/2 semantics; structural violations exit nonzero with a per-line message. Preserve current output format for valid roadmaps.
- [x] Add: a self-test file `tools/plan-status.test.mjs` following the `tools/commit-plan.test.mjs` pattern, covering duplicate rejection, outside-milestone checkbox rejection, fence immunity, and the count output on a valid fixture. If a bug in the new checks is found during test writing, fix it in the same change.
- [x] Proof: `node tools/plan-status.test.mjs` exits 0; `node tools/plan-status.mjs --roadmap docs/roadmaps/nop-first-batch-roadmap.md` exits 0 on the live roadmap and prints the counting output; a hand-made temp fixture with a duplicate WI id and one with an outside-milestone checkbox each exit nonzero (fixture under a temp dir, removed after the run; commands and exit codes recorded in `## Verification`).
- [x] Decision: update the Lint/static-check row in `docs/context/project-context.md` from the completed foundation roadmap to the active `docs/roadmaps/nop-first-batch-roadmap.md`, keeping `moon check --deny-warn` + `moon fmt --check` in the row. Rationale recorded here: the row must exercise a roadmap that still has open items so the structural check does real work; making the command arg-configurable was rejected as over-engineering for a context row. Alternatives: iterate all roadmaps in the row (noisy) or a wrapper script (new surface). Residual risk: the row goes stale again when this roadmap completes — accepted; the next roadmap swap is a one-line edit.

Exit Criteria:

- [x] All three structural checks reject their negative fixtures and pass the live roadmap; counting behavior unchanged for valid input.
- [x] `docs/context/project-context.md` Lint row points at a live roadmap and matches the actual command.
- [x] `docs/logs/2026/12-26.md` carries a decision-bearing entry for the Lint row target choice (satisfied if the Phase 6 aggregate entry covers it).

## Phase 2 — age-drift Schema 2 And Owner Note (ISS-0018)

Targets: `tools/age-drift.mjs`, `docs/age-guides/doc-organization.md`
Skill: `none`

- [x] Fix: in `readOrigin` of `tools/age-drift.mjs`, accept `origin.schema === 2` (keep `schema === 1` accepted) so the shipped `.age-origin.json` validates; all other field validations (`sourceHash` hex, `options` shape, `files` map, per-file digests) stay unchanged and behavior-preserving for schema 1 inputs.
- [x] Proof: `node tools/age-drift.mjs` exits 0 or 1 (1 only if real drift is reported, with the drift JSON printed) — never 2 with "Invalid AGE origin metadata" — against the repo root; record actual exit code and output in `## Verification`.
- [x] Add: a brief owner-doc note in `docs/age-guides/doc-organization.md` (current-tense, no history narration) describing `tools/age-drift.mjs`, `AGE_VERSION`, and `.age-origin.json` provenance metadata in two to four sentences, so the tool has a describable home; cross-check that the note's file references resolve under the reference guard.
- [x] Decision: confirm `docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md`'s "origin schema 2 兼容" claim becomes true with this change; no edit to that report (it is a stored record). Rationale: fixing the tool makes the historical claim accurate; rewriting stored reports is out of scope.

Exit Criteria:

- [x] `node tools/age-drift.mjs` succeeds against the current `.age-origin.json`.
- [x] The owner-doc note lands in `docs/age-guides/doc-organization.md` and passes the reference guard.
- [x] No log entry beyond the Phase 6 aggregate (tool fix + doc note are one logical slice).

## Phase 3 — CI Toolchain Pin (ISS-0024)

Targets: `.github/workflows/check.yml`
Skill: `none`

- [x] Fix: pin the MoonBit toolchain in the `setup-moonbit` step of `.github/workflows/check.yml` to `0.1.20261207`, using the version input name that `moonbit-community/setup-moonbit` actually supports (executor reads the pinned action's `action.yml` at the pinned commit `04293a8a813bfd4b6c2fce22701b52ae1050d100` and uses its real input name — do not guess).
- [x] Proof: YAML stays valid (`node -e` yaml parse via the vendored `tools/vendor/js-yaml.mjs` or equivalent); the pinned version string matches the baseline in `docs/architecture/system-baseline.md`; recorded in `## Verification`.
- [x] Decision: record in this plan that CI activation (adding a git remote) is a human decision, carried in `## Deferred But Adjudicated` with reopening event `remote added`. Rationale: no AI may configure remotes (autonomy policy); the workflow file itself is now correct so CI runs green once activated. Alternative (annotating `system-baseline.md` "CI not enabled") rejected: the Deferred entry plus the issue record is the single surface for this state.

Exit Criteria:

- [x] `check.yml` pins `moon 0.1.20261207` with a real input name from the action.
- [x] The human-decision boundary is recorded in `## Deferred But Adjudicated` with its reopening event.
- [x] No owner-doc update required beyond what Phase 6 records (system-baseline already states the version).

## Phase 4 — Reference Guard Scope And Truth (ISS-0030 / ISS-0031)

Targets: `docs/analysis/README.md`, `tools/check-doc-references.mjs`
Skill: `none`

- [x] Fix: in `docs/analysis/README.md`, remove the two dead links (`2026-11-17-0230-goal-roadmap-capability-boundaries.md`, `2026-11-17-0100-age-v2-refactor-effectiveness-review.md`) and index the existing `2026-12-22-moonbit-porting-candidates.md` with a one-line description consistent with its content.
- [x] Fix: add `docs/analysis` to `DOC_ROOTS` in `tools/check-doc-references.mjs` (behavior-preserving otherwise).
- [x] Fix: in `RETIRED_BASELINE_DOCS`, remove the entries for THIS repo's live docs — `docs/context/project-context.md`, `docs/context/codebase-map.md`, `docs/architecture/module-boundaries.md` — and every entry whose target file does not exist in this repo (`docs/architecture/dsh-plugin-packaging.md`, `docs/design/dsh-plugin-integration.md`, `docs/design/dsh-routing-with-failover.md`, `docs/design/multi-plugin-dsh-architecture.md`, `docs/references/dsh-internals-guide.md`, `docs/references/dsh-plugin-development-guide.md`, `docs/requirements/mission-driver-convergence-and-cost-optimization.md`, `docs/design/age-autonomy/02-rule-law.md`, `docs/design/age-autonomy/03-supervisor.md`, `docs/design/age-autonomy/06-engine-retirement-checklist.md`, `docs/design/age-autonomy/*` leftovers — verify each against the live tree before removing; keep an entry only if its file exists here AND removing it surfaces unresolvable external-checkout references that are genuinely out of repo scope).
- [x] Fix: extend the first-party root-relative prefix table so `examples/` (and any other real top-level content roots present in this repo, e.g. verify with `ls`) resolve against the repo root instead of failing as document-relative.
- [x] Proof: run the full `age-docs` suite; every newly un-retired doc that surfaces `[local]` failures gets its broken references fixed in the same change (those fixes are in scope); the guard reports 0 failures and exits 0. Record the surfaced-reference count before/after in `## Verification`.
- [x] Decision: if a kept retired entry still exists after the audit above, its reason text must describe THIS repo's actual situation, not the template engine's. Rationale: the silent `retired` masking path must only apply to genuinely external references; residual risk is a doc that keeps lenient treatment — accepted only with the corrected reason text.

Exit Criteria:

- [x] `docs/analysis/README.md` links all resolve and the index is complete against `ls docs/analysis`.
- [x] `check-doc-references.mjs` scans `docs/analysis`, applies full strict checking to `project-context.md`/`codebase-map.md`/`module-boundaries.md`, and resolves `examples/` root-relative paths; suite exits 0.
- [x] `docs/logs/` entry via the Phase 6 aggregate; no separate owner-doc update needed (README index is its own surface).

## Phase 5 — Guards Vs Rule Text (ISS-0040 P3 Group)

Targets: `.githooks/pre-commit`, `.github/workflows/check.yml`, `tools/consumer-ledger.mjs`, `AGENTS.md` (minimal, recorded), `docs/context/project-context.md`, `docs/age-guides/application-development-workflow.md`, `.agents/skills/nop-grillme/SKILL.md`, `.agents/skills/README.md`, `docs/skills/common/plan-audit-prompt.md`, `docs/skills/README.md`, `START-HERE-after-copy.md`
Skill: `docs/skills/common/document-audit-prompt.md`

- [x] Decision + Fix: pre-commit must reject (exit nonzero, clear message) non-ledger plan files under `docs/plans/*.md` instead of silently skipping them. Rationale: silent skip is the bypass door flagged by audit G-03; legacy files are known (ISS-0016, separate plan) and a hard reject forces their repair rather than laundering them. Alternative (keep skip + warn) rejected: audit root-cause analysis names the skip as the escape hatch. Note the interaction: until ISS-0016's repair lands, commits touching those two legacy plan files will be blocked — that is the intended pressure, recorded here.
- [x] Fix: wire `check-docs-garbled.mjs --blocking` at its call sites — add the flag to the pre-commit invocation and add a garbled step to the `age-docs` CI job; adjudicate the 5 existing likely-garbled candidates in the same change (fix the text where the candidate is a real defect; where it is a false positive, record the file+reason in this plan's `## Verification` so the blocking gate starts from a clean baseline).
- [x] Fix: in `tools/consumer-ledger.mjs`, validate that a `hold` field is present exactly when `status: held` (mirroring the frontmatter table in `docs/age-guides/plan-authoring-and-execution.md`), keeping all currently-valid plans passing; keep accepting the `models=` dispatch suffix and combined work-item forms, and record in `docs/age-guides/plan-authoring-and-execution.md` receipt-notes (one sentence each) that these forms exist so the guide matches the tool. Behavior-preserving for all plans that pass `--check` today.
- [x] Decision: Hard Rule 5 directory list vs `tools/check-doc-timeliness.mjs` actual scope — re-read AGENTS.md live first (a concurrent session modified it). If the mismatch persists, make the minimal recorded edit aligning the rule text's directory list to the tool's real scan set (or vice versa if the tool is the wrong side); otherwise record here the live finding and leave AGENTS.md untouched with that rationale. AGENTS.md is protected: at most a minimal, recorded edit in this one spot.
- [x] Fix: `docs/context/project-context.md` — rewrite "this replaces the old … gate" narration to current tense (normative-doc rule).
- [x] Fix: `docs/age-guides/application-development-workflow.md` Stage 0 — merge the duplicate `doc-organization.md` entries into one line.
- [x] Fix: `.agents/skills/nop-grillme/SKILL.md` registered name gains the `nop-` prefix (`name: nop-grillme`), consistent with `.agents/skills/README.md` naming rules; update any routing references (`AGENTS.md` table, `docs/index.md`) that cite the old name.
- [x] Fix: `docs/skills/common/plan-audit-prompt.md` — collapse the dual severity scales to one (P0–P3, matching audit/issue practice); `docs/skills/README.md` — fix the `spec-conformance-coverage-audit-prompt.md` registry row that squeezes 5 cells into 4 columns.
- [x] Fix: `START-HERE-after-copy.md` — remove the reference to the nonexistent `install-age.sh` and the mvn/dotnet/npm examples; the manual-fallback text describes this repo's actual state (template installer is not vendored here) — state the real, currently-true setup path.
- [x] Proof: `age-docs` suite exits 0; `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` still passes (the hold-validation change must not break this plan's own parsing); `node tools/plan-status.mjs --list` shows no newly invalid plans versus the pre-change run; a temp fixture plan with `status: active` plus a `hold` field is rejected by the consumer ledger (fixture removed after the run).

Exit Criteria:

- [x] Every named file above is either fixed or carries its Decision with rationale in this plan; guard wiring blocks (no silent skip, no diagnostic-only garbled).
- [x] The guide receipt-notes for `models=`/combined work-item forms land in `docs/age-guides/plan-authoring-and-execution.md`.
- [x] `docs/logs/` entry via the Phase 6 aggregate; the AGENTS.md outcome (edited minimally or left as-is) is stated in the log entry.

## Phase 6 — Full Proof And Issue Closure

Targets: `docs/issues/ISS-0015`, `ISS-0018`, `ISS-0024`, `ISS-0030`, `ISS-0031`, `ISS-0040` (`.md` status flips), `docs/logs/2026/12-26.md`
Skill: `none`

- [x] Proof: run the complete bound suite and record each as a `## Verification` pass line: `age-docs`, `plan-check`, `plan-roadmap`, plus `node tools/plan-status.test.mjs`, `node tools/commit-plan.test.mjs`, `node tools/age-drift.mjs`, and `node tools/plan-status.mjs --list`. All exit 0 (age-drift 0 or 1-with-reported-drift per Phase 2).
- [x] Proof: re-run the two negative fixtures from Phase 1 to confirm the structural gate still rejects after all later phases; re-confirm the pre-commit reject path with a dry-run against a temp non-ledger plan file (no actual commit).
- [x] Fix: flip each fixed issue to `exited` per `docs/age-guides/issue-writing.md` — ISS-0015, ISS-0018, ISS-0024, ISS-0030, ISS-0031, ISS-0040 — with the exit grounded in this plan's verification.
- [x] Add: one aggregate log entry in `docs/logs/2026/12-26.md` covering the decisions of Phases 1–5 (Lint row target, schema-2 acceptance, CI activation deferral, retired-list adjudication, garbled-candidate adjudication, AGENTS.md outcome) per `docs/age-guides/log-writing.md`; plan progress and verification detail stay in this plan.

Exit Criteria:

- [x] Every bound `verify` key has a passing `## Verification` line with a real recorded run.
- [x] All six carrier issues are `exited` in `docs/issues/`.
- [x] `docs/logs/2026/12-26.md` carries the aggregate decision entry.

## Execution

- Executor: exec-g01

## Draft Review Record
- dispatch review #review-20261226-2026-12-26-1600-age-tools-guards-plan-1-dd1ac6dd to review-g01
- 2026-12-26：iteration 1，共识 pass #review-20261226-2026-12-26-1600-age-tools-guards-plan-1-dd1ac6dd
  - Phase 1 feasibility confirmed against live anchors: `cmdRoadmap` (tools/plan-status.mjs L219–250) is isolated from `--check`; adding duplicate-id / outside-milestone / milestone-structure checks preserves counting for valid input, and the pre-commit roadmap branch is informational (does not consume the exit code). Current corpus verified clean: zero column-0 checkboxes outside `### M<n>` blocks and zero duplicate WI ids across all 10 `docs/roadmaps/*-roadmap.md` (incl. moonbit-guide's M4–M7 under Deep Audit Record, which still parse as milestone blocks) — no migration step needed.
  - Phase 2: `.age-origin.json` is `schema: 2` and `node tools/age-drift.mjs` currently exits 2 with "Invalid AGE origin metadata"; accepting `schema === 2` in `readOrigin` is behavior-preserving for schema 1 and the Proof (exit 0/1 vs exit 2) distinguishes schema errors from real drift.
  - Phase 3: pinned commit `04293a8` `action.yml` fetched and confirms input `version` (required, default latest) — the read-the-pinned-action step is checkable.
  - Phase 4 bound verified empirically: emptying `RETIRED_BASELINE_DOCS` entirely over the live 160-doc scan yields 0 failures today; adding `docs/analysis` to `DOC_ROOTS` surfaces ~22 enumerated failures in 3 files (path-abbreviation/document-relative refs) — the fix-in-same-change step is bounded, not open-ended.
  - Phase 5: garbled-candidate adjudication is enumerated (5 candidates, fix-or-record in `## Verification`); `check-docs-garbled --blocking` exists (exit 1 only with the flag); Hard Rule 5 handling is minimal, live-reread-first, and recorded; the hard pre-commit reject affects only the two known ISS-0016 legacy files (all other standalone plans carry frontmatter).

## Verification

All runs executed 2026-12-26 by exec-g01 against the live working tree (no git commit, per Non-Goals).

Bound verify keys:

- pass age-docs 20261226-1645-p6 exit=0
  - full chained command per prerequisites: references + timeliness + garbled --blocking; references: 165 active docs, 0 failures (before: 160 docs, docs/analysis unscreened; after Phase 4: docs/analysis screened, 22 surfaced failures fixed in the same change, then 0). Garbled blocking: Likely garbled 0, 5 adjudicated false positives on the recorded allowlist.
- pass plan-check 20261226-1645-p6 exit=0
  - receipt integrity PASS on this file after all Phase edits.
- pass plan-roadmap 20261226-1645-p6 exit=0
  - counting output preserved (0/24 done), zero structural errors on the live roadmap; all 10 docs/roadmaps/*-roadmap.md also re-run post-change, all exit 0.

Additional real runs (supporting, not bound keys):

- pass plan-status-test 20261226-1640-p1 exit=0
  - node tools/plan-status.test.mjs: 6/6 (duplicate rejection, outside-milestone rejection, fence/indent immunity, malformed milestone heading, non-milestone heading closes block, valid-fixture counting output).
- pass commit-plan-test 20261226-1645-p6 exit=0
  - node tools/commit-plan.test.mjs unchanged-green after the consumer-ledger hold validation.
- pass age-drift 20261226-1645-p6 exit=1
  - real drift reported as JSON (modified/missing recorded files vs install-time digests); no longer exit 2 with "Invalid AGE origin metadata". Per Phase 2 Proof, exit 1-with-drift is a pass for this key.
- pass plan-status-list 20261226-1645-p6 exit=0
  - plan-status --list output byte-identical to the pre-change run (62 plans, active=58, superseded=1), confirming hold validation is behavior-preserving.

Scoped / negative-path runs (labeled scoped):

- scoped pass roadmap-dup-fixture 20261226-1648-p6 exit=2 — temp fixture with duplicate WI id under `_tmp/`, removed after run; per-line duplicate message on stderr.
- scoped pass roadmap-outside-fixture 20261226-1648-p6 exit=2 — temp fixture with a column-0 checkbox outside `### M<n>`, removed after run.
- scoped pass precommit-nonledger-dryrun 20261226-1648-p6 exit=1 — temp non-ledger plan file staged (no commit made), hook dry-run prints `[pre-commit][plans] DENY: non-ledger plan file (no frontmatter)` and exits nonzero; unstaged and removed after run.
- scoped pass hold-fixture 20261226-1638-p5 exit=1 — temp fixture plan with `status: active` plus `hold:` field rejected with `hold field present without status held`; removed after run.

Garbled-candidate adjudication (Phase 5; all 5 adjudicated false positives, frozen record faces left untouched, recorded on the tool's `ADJUDICATED_FALSE_POSITIVES` allowlist with per-file reasons):

- false-positive docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md — flagged chars are Greek Σ (U+03A3) summation notation (U+03A3 debit/credit sums); the doc itself documents the exception; stored audit record, not edited.
- false-positive docs/logs/2026/12-23-porting-difficulties.md — same Σ notation in a stored log record (m-6 备案); not edited.
- false-positive docs/moonbit-guide/07-porting-difficulties/index.md — the flagged lines are the m-6 heuristic-exception documentation itself; not edited.
- false-positive docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md — debit sum == credit sum balance assertions, intentional math semantics; not edited.
- false-positive docs/moonbit-guide/07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md — sum aggregation assertions incl. zero-row sum check, intentional math semantics; not edited.

AGENTS.md outcome (Phase 5 Decision): re-read live before editing; the Hard Rule 5 vs timeliness-scope mismatch persisted, so one minimal recorded edit landed — the rule text's directory list now names `AGENTS.md`, `docs/index.md`, and the `template/` counterparts the tool actually scans; the tool side was not changed.

## Closure
- dispatch audit #audit-20261226-2026-12-26-1600-age-tools-guards-pla-1-ef244b24 to audit-g01
- accepted #audit-20261226-2026-12-26-1600-age-tools-guards-pla-1-ef244b24：independent closure audit PASS 2026-12-26 by audit-g01 — all bound commands re-run live and green.
  - Behavior re-verified: `plan-status --roadmap docs/roadmaps/nop-first-batch-roadmap.md` exit 0 (0/24 counting output preserved); temp fixtures (removed after run): duplicate WI id → exit 2 with per-line message, column-0 checkbox outside `### M<n>` → exit 2, fenced checkbox → immune (exit 0); `plan-status.test.mjs` 6/6; `commit-plan.test.mjs` 17/17; `age-drift.mjs` exit 1 with drift JSON printed (no "Invalid AGE origin metadata" schema error); `check-doc-references.mjs` 165 docs exit 0; `check-docs-garbled.mjs --blocking` exit 0 (Likely garbled 0, 5 allowlisted false positives); `check-doc-timeliness.mjs` exit 0; pre-commit dry-run on a staged temp non-ledger plan file DENYs with `[pre-commit][plans] DENY` and exits 1 (no commit made); hold↔held validation confirmed both directions (active+hold → "hold field present without status held"; held+hold → no hold structural error); `plan-status --list` exit 0.
  - Deviation judged justified and safely scoped: `ADJUDICATED_FALSE_POSITIVES` in tools/check-docs-garbled.mjs contains exactly the 5 pre-existing candidates, each with a character-level reason (U+03A3 summation notation in frozen records); no broad loosening — the allowlist maps only those exact files to `adjudicated-false-positive`, blocking still fires on any other likely-garbled file, and the flagged Σ occurrences remain byte-intact (grep-verified; the working-tree edits touching those files are Phase-4 link fixes/concurrent-session content, not the adjudicated text).
  - Artifact checks: check.yml pins `setup-moonbit@04293a8a813bfd4b6c2fce22701b52ae1050d100` with `version: 0.1.20261207` and parses as valid YAML; garbled gate added to CI and pre-commit; analysis README dead links removed and 2026-12-22 index entry present; DOC_ROOTS includes docs/analysis, RETIRED_BASELINE_DOCS emptied with in-repo rationale comment, `examples/` in both root-relative prefix tables; Hard Rule 5 text minimally aligned to the timeliness tool's actual NORMATIVE_TARGETS; Lint row, age-drift owner note, grillme rename, plan-audit severity collapse, skills README row, START-HERE rewrite, Stage 0 dedup, guide receipt-notes all verified present.
  - Closure records: all six carrier issues (ISS-0015/0018/0024/0030/0031/0040) `status: exited` with grounded exit evidence citing this plan; aggregate log entry in docs/logs/2026/12-26.md present including the record-note assessment (no bug note, no new lesson).
  - Non-blocking nit: the recorded `--list` parenthetical (62 plans, superseded=1) does not match the live run at audit time (61 plans, active=58, superseded=3) — concurrent same-day sessions moved plan counts; the substantive claim (hold validation is behavior-preserving, exit 0, no plan newly invalid) holds.

## Deferred But Adjudicated

### CI activation (git remote configuration)

- Classification: `watch-only residual`
- Why Not Blocking Closure: adding a remote is a human decision per the autonomy policy; the workflow file is correct and pinned, so CI runs on the reopening event without further change.
- Successor Required: `no`
- Reopening event: `remote added` — once a remote exists, a human or a new plan confirms the first real CI run is green.

### Standalone-plan ledger repair (ISS-0016)

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: the two non-conforming standalone plans and their ledger repair belong to a separate carrier (ISS-0016) with its own plan; this plan only closes the pre-commit escape hatch (Phase 5), which deliberately increases pressure on that repair.
- Successor Required: `yes` — `Next plan:` the ISS-0016 fixing plan (to be authored by its own carrier).

### Garbled-detection false-positive tuning

- Classification: `optimization candidate`
- Why Not Blocking Closure: any false positives among the 5 existing candidates are adjudicated in Phase 5 (fixed or recorded), so the blocking gate starts clean; further heuristic refinement has no carrier need until a new false positive blocks a real commit.
- Successor Required: `no`
- Reopening event: a recorded false positive blocks an unrelated real commit.
