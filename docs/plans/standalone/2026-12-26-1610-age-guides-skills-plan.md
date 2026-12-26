---
status: active
mission: standalone
work-item: local:audit-fix-08
verify: [age-docs, plan-check]
---

# 2026-12-26-1610-age-guides-skills-plan AGE Guides And Skills Governance Repair (ISS-0014/0016/0017/0029/0032/0033/0034)

> Source: `docs/issues/ISS-0014-who-ticks-roadmap-checkbox.md` · `docs/issues/ISS-0016-standalone-plans-outside-ledger.md` · `docs/issues/ISS-0017-nop-git-skill-conflicts.md` · `docs/issues/ISS-0029-audits-storage-location.md` · `docs/issues/ISS-0032-doc-taxonomy-table-contradiction.md` · `docs/issues/ISS-0033-issue-writing-example-invalid-status.md` · `docs/issues/ISS-0034-age-guides-source-project-leftovers.md`; findings G-01/G-03/G-04/G-06/G-09/G-10/G-11 in `docs/analysis/2026-12-26-1400-docs-design-deep-audit.md` §4.6, disposition order §6 item 7
> Related: `docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` (sibling draft, references the report moved in Phase 1); `docs/plans/porting-difficulties/2026-12-26-1430-wi40-docmeta-extractor-plan.md` (active, protected — constrains the ISS-0029 scope, see Phase 2)

## Current Baseline

- Roadmap-tick ownership is split: `docs/age-guides/doc-organization.md` Bookkeeping #3 and `docs/age-guides/change-handoff-checklist.md` (After Closure) say the closure-audit pass ticks the roadmap checkbox; the surviving authority (`plan-authoring-and-execution.md` When Closing step 9, `roadmap-goal-execution.md`, `parallel-roadmap-execution.md`) says the coordinator ticks it. `roadmap-authoring.md` already points ownership at `roadmap-goal-execution.md`.
- `docs/plans/standalone/2026-12-25-0900-guides-to-age-guides-migration-plan.md` and `docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor-plan.md` have no YAML frontmatter and self-declare completion in prose; `docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor/report.md` is counted by `node tools/plan-status.mjs --list` as a plan. `--list` currently reports 3 `invalid-yaml` rows. No record in the repo carries independent-actor session ids (executor/reviewer/auditor) for either delivery, so legal ledger receipts cannot be reconstructed — only provenance that exists may be used, and `completed` is never written.
- Audit records: `docs/audits/` holds 5 flat records plus an empty `docs/audits/2026/`. `docs/audits/README.md` still gives flat example names. The guides (`audit-execution.md` Filename Guidance, `doc-organization.md` Volume Partitioning) already mandate `docs/audits/{year}/`.
- `.agents/skills/nop-git/SKILL.md` (207 lines) says "Default: do not use worktrees" / "main branch is the primary workplace", contradicting `roadmap-goal-execution.md` ("Each active roadmap executes in its own dedicated worktree… The main checkout stays untouched"); its shared-file "declare and substantiate" rule contradicts the helper's "no admit-and-declare path"; it carries Maven/`ib state import`/`pom.xml`/`-Dtest=` template content; `.agents/skills/README.md` caps operational skills at ~120 lines.
- `doc-organization.md` two-category table contradictions: `docs/roadmaps/` appears in both the Normative and the Timeliness rows; `docs/requirements/` is a baseline (Normative) entry while the Naming quick-copy shows a dated requirements example; `docs/debt-register.md` and `docs/registered-exemptions.md` belong to no category row.
- `docs/age-guides/issue-writing.md` example frontmatter uses `status: routed`, which is not a lifecycle value (`open | triaged | deferred | exited`); no P0–P3 ↔ `critical | major | minor | low` severity mapping is defined between `audit-execution.md` and `issue-writing.md`.
- Source-project leftovers: `parallel-roadmap-execution.md` has a pnpm/vite/`~/.age/dev-port-registry.json`/mission-driver-dashboard dev-port section; `roadmap-goal-execution.md` uses `rawStatus`, engine, mission-default and "consumer" vocabulary that this repo's docs never define.

## Goals

- One tick-ownership rule: coordinator-side, owned by the plan guide When Closing step 9 + `roadmap-goal-execution.md`; the other two docs link to it.
- Every `.md` under `docs/plans/` parses as legal ledger form: the two legacy standalone plans carry legal frontmatter in a terminal state with recorded rationale; their execution report lives outside the plans tree; `plan-status --list` shows zero `invalid-yaml` rows.
- Audit records live under `docs/audits/{year}/` with all inbound references resolving and `docs/audits/README.md` matching the rule.
- `nop-git` is ≤ ~120 lines, worktree/consistency rules match `roadmap-goal-execution.md`, and contains only content executable in this repository.
- The doc taxonomy table, issue example/severity mapping, and age-guides wording are internally consistent and project-neutral.

## Non-Goals

- No git commit or push; delivery/git mechanics for this plan follow the coordinator.
- No edits to `src/doc_lexer/`, `src/doc_ast/`, or `docs/plans/porting-difficulties/2026-12-26-1430-wi40-docmeta-extractor-plan.md` (protected, in-flight).
- No rewriting of stored audit reports' findings or verdict text, and no edits to receipt payload lines (`payload=…paths=[…]`); only mechanical path rewrites of resolving references are in scope.
- No new guide content beyond the fixes named here; no `.githooks/pre-commit` change (the hook's skip-vs-deny branch belongs to another carrier).
- No migration of the fifth audit record `2026-12-26-comment-metadata-design-review.md` in this plan (its inbound reference set spans files this plan must not or cannot rewrite — see Deferred But Adjudicated).

## Task Route

- Type: `implementation-only change` (docs/method governance repair across guides, skill, issues and records)
- Owner Docs: `docs/age-guides/plan-authoring-and-execution.md` (format authority) · `docs/age-guides/doc-organization.md` · `docs/age-guides/roadmap-goal-execution.md` · `docs/age-guides/audit-execution.md` · `docs/age-guides/issue-writing.md` · `.agents/skills/README.md`
- Skill Selection Basis: `Skill: none` for all phases — no reusable method/audit prompt applies; git mechanics follow the coordinator, not this plan's executor.

## Infrastructure And Config Prereqs

- Verify keys bound to real commands (this repo's docs gates; no defaults assumed):
  - `age-docs` = `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`
  - `plan-check` = `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md`
- Known-red baseline for `age-docs` at draft time: `check-doc-references` exit 0 (160 active docs scanned), `check-doc-timeliness` exit 0, `check-docs-garbled --blocking` exit 1 (278 files scanned) with exactly 5 pre-existing likely-garbled candidates: `docs/audits/2026-12-24-porting-difficulties-deep-audit.md`, `docs/logs/2026/12-23-porting-difficulties.md`, `docs/moonbit-guide/07-porting-difficulties/index.md`, `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/00-inventory.md`, `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md` (reports under `_tmp/docs-garbled-check/`). None of these carry a fixing carrier in this plan; the pass criterion for `age-docs` in Proof items is: reference guard exit 0, timeliness exit 0, garbled `--blocking` showing zero NEW likely-garbled candidates beyond this baseline list (verification scope limited to that delta; residual risk = the 5 pre-existing candidates remain, none introduced by this plan).
- No infra, ports, secrets, or data migrations.

## Phase 1 — Standalone Plans Ledger Repair (ISS-0016)

Targets: `docs/plans/standalone/2026-12-25-0900-guides-to-age-guides-migration-plan.md`, `docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor-plan.md`, `docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor/report.md`, `docs/issues/ISS-0018-age-drift-schema-mismatch.md`, `docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md`
Skill: `none`

- [x] Decision: route both legacy standalone plans as terminal `superseded` rather than `active` ledger conversions. Rationale: legal ledger completion requires paired independent review/acceptance receipts and an executor session id; no record in the repo (plans, `docs/logs/2026/12-25.md`, report.md) carries any such actor id, so a conversion with receipts would fabricate provenance, which is forbidden. The work itself landed (age-guides layout exists; the 0.2 refactor shipped, recorded in the logs and the report), so `cancelled` and `deferred` are factually wrong; `superseded` records "delivered under a pre-ledger format, superseded by the ledger format law". Alternatives weighed: full ledger conversion with invented receipts (rejected: fabricated provenance), leaving them non-ledger (rejected: `plan-status --list` keeps permanent `invalid-yaml` rows). Residual risk: the two deliveries permanently lack independent-acceptance evidence; that gap is recorded here and in the converted files, not hidden.
- [x] Fix: give both legacy plans the ledger frontmatter — `status: superseded`, `mission: standalone`, `work-item: local:age-guides-layout-migration` (0900 plan) / `local:age-docs-v2-refactor` (1700 plan), `verify: [age-docs]` — and restructure the body to the guide Template headers (`# <plan-id> <title>`, `> Source:`, `> Related:`, `## Current Baseline`, `## Goals`, `## Non-Goals`, `## Task Route`, `## Infrastructure And Config Prereqs`, `## Phase 1 — Historical Record`, `## Execution`, `## Draft Review Record`, `## Verification`, `## Closure`, `## Deferred But Adjudicated`), preserving the existing factual content as the historical record under Phase 1 as non-checkbox prose or typed items without status claims. The original prose "已完成/已提交" completion claims are replaced by a supersede rationale block stating: delivered 2026-12-25 under the pre-ledger format; outcome recorded in `docs/logs/2026/12-25.md` and the execution report; no independent-actor session ids exist in any record; receipt regions stay empty; terminal state never revives.
- [x] Fix: no `completed` text anywhere in either converted file; no invented receipt lines (`- accepted`, `- dispatch`, `- pass`, `- Executor:` with a made-up id) in any receipt region — all four receipt regions stay empty.
- [x] Fix: move `docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor/report.md` to `docs/audits/2026/2026-12-25-1700-age-docs-v2-refactor-report.md` (it is a stored execution report, not a plan) and remove the emptied `docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor/` directory. Update every inbound reference to the old report path (grep `docs/ tools/ AGENTS.md`): at minimum `docs/issues/ISS-0018-age-drift-schema-mismatch.md` (frontmatter `links`) and `docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` (mechanical path rewrite in prose only — that file is a sibling draft, touch nothing else in it). The abbreviated `…-age-docs-v2-refactor/report.md` mentions inside the frozen analysis report stay untouched.
- [x] Proof: `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-25-0900-guides-to-age-guides-migration-plan.md` and `--check docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor-plan.md` run until the only complaints are expected ones for terminal-state standalone records (e.g. missing executor/acceptance receipts); zero structural or YAML complaints.
- [x] Proof: `node tools/plan-status.mjs --list` shows zero `invalid-yaml` rows.

Exit Criteria:

- [x] `node tools/plan-status.mjs --list` reports no `invalid-yaml` row for any file under `docs/plans/`; both converted plans parse with legal frontmatter in a terminal state and empty receipt regions; the report lives under `docs/audits/2026/` and the emptied plan subdirectory is gone.
- [x] `age-docs` passes per the Infrastructure baseline criterion (reference guard and timeliness exit 0; no new likely-garbled candidates) — the moved report path resolves from all updated references.
- [x] `docs/logs/` entry appended recording the superseded route decision for both plans (decision-bearing, per `docs/age-guides/log-writing.md`).

## Phase 2 — Audits Storage Migration (ISS-0029)

Targets: `docs/audits/`, `docs/audits/README.md`, `docs/roadmaps/moonbit-guide-roadmap.md`, `docs/roadmaps/porting-difficulties-roadmap.md`, `docs/plans/porting-difficulties/2026-12-24-0430-wi34-deep-audit-plan.md`, `docs/plans/porting-difficulties/2026-12-24-0520-wi35-fix-findings-completion-plan.md`, `docs/plans/moonbit-foundation/2026-12-21-2310-moonbit-foundation-bootstrap-plan.md`, `docs/plans/moonbit-foundation/2026-12-21-2350-template-baseline-closeout-plan.md`, `docs/plans/moonbit-guide/2026-12-22-1200-moonbit-guide-corpus-plan.md`, `docs/architecture/nop-moonbit-module-map.md`, `docs/logs/2026/12-21-moonbit-foundation.md`, `docs/logs/2026/12-22-moonbit-guide.md`, `docs/logs/2026/12-23-porting-difficulties.md`, `docs/logs/2026/12-26.md`, `docs/issues/ISS-0003-moonbit-guide-status-truth.md`, `docs/issues/ISS-0006-reflection-spec-language-premises.md`
Skill: `none`

- [x] Fix: move these 4 flat records into `docs/audits/2026/` (one mechanical move, contents unchanged): `2026-12-21-closure-audit.md`, `2026-12-22-moonbit-guide-audit.md`, `2026-12-24-porting-difficulties-deep-audit.md`, `2026-12-26-reflection-metadata-design-review.md`. The fifth flat record `2026-12-26-comment-metadata-design-review.md` stays flat in this plan — its inbound reference set includes a protected in-flight plan and an immutable append-only log entry (full account in this plan's Deferred But Adjudicated section), which own the move.
- [x] Fix: update every inbound reference to the 4 moved paths (grep `docs/ tools/ AGENTS.md` for `audits/2026-12-21`, `audits/2026-12-22`, `audits/2026-12-24`, `audits/2026-12-26-reflection`; the Targets list above is the known set, re-grep to confirm). Reference rewrites are mechanical path updates only: never alter receipt ids, verdicts, findings text, or `payload=…paths=[…]` lines; the `../audits/2026-12-24-…` markdown link in `porting-difficulties-roadmap.md` becomes `../audits/2026/2026-12-24-…`.
- [x] Fix: rewrite `docs/audits/README.md` recommended filenames to the `{year}/` form (`docs/audits/2026/2026-05-21-1100-document-audit-user-management.md` style) matching `docs/age-guides/audit-execution.md` Filename Guidance, so only one storage convention exists.
- [x] Fix: `AGENTS.md` and `docs/index.md` directory-role lines stay valid (they name `docs/audits/`, not per-file paths); after the move, the empty-duplication concern is resolved because `docs/audits/2026/` now holds the records.
- [x] Proof: `node tools/check-doc-references.mjs` exit 0 (this is the reference guard the guide's Volume Partitioning rule requires after a mechanical migration); `node tools/check-doc-timeliness.mjs` exit 0.
- [x] Proof: `node tools/plan-status.mjs --check docs/plans/porting-difficulties/2026-12-24-0430-wi34-deep-audit-plan.md`, `--check docs/plans/porting-difficulties/2026-12-24-0520-wi35-fix-findings-completion-plan.md`, `--check docs/plans/moonbit-foundation/2026-12-21-2310-moonbit-foundation-bootstrap-plan.md`, `--check docs/plans/moonbit-foundation/2026-12-21-2350-template-baseline-closeout-plan.md`, `--check docs/plans/moonbit-guide/2026-12-22-1200-moonbit-guide-corpus-plan.md` — each still parses; complaints match their pre-edit baseline (path rewrites must not introduce new structural/YAML complaints).

Exit Criteria:

- [x] `docs/audits/2026/` contains the 4 migrated records; no flat audit record remains except `2026-12-26-comment-metadata-design-review.md` (owned by this plan's Deferred section); inbound references to the moved files all resolve.
- [x] `docs/audits/README.md` names only the `{year}/` convention; guide and reality state the same rule.
- [x] No owner-doc update required — `audit-execution.md` and `doc-organization.md` already mandate `docs/audits/{year}/`; this phase makes reality match them.
- [x] `docs/logs/` entry appended recording the migration (or folded into the phase-level log line of the aggregate closure entry if all phases share one feature/sprint day).

## Phase 3 — Tick Ownership And Doc Taxonomy Alignment (ISS-0014, ISS-0032)

Targets: `docs/age-guides/doc-organization.md`, `docs/age-guides/change-handoff-checklist.md`
Skill: `none`

- [x] Fix (ISS-0014): rewrite `doc-organization.md` Bookkeeping #3 so the sole writer of the roadmap tick is the coordinator, on acceptance, per `plan-authoring-and-execution.md` When Closing step 9 and `roadmap-goal-execution.md` — wording moves from "the closure-audit pass of the delivering plan ticks the checkbox" to "the coordinator ticks the work-item checkbox after closure acceptance (owner rule: plan guide When Closing step 9 + `roadmap-goal-execution.md`); subagents never edit shared surfaces directly", keeping the issue-file sentence that follows intact.
- [x] Fix (ISS-0014): rewrite `change-handoff-checklist.md` After Closure line "Roadmap checkbox ticked exactly once, by the audit-pass step" to "Roadmap checkbox ticked exactly once, by the coordinator after closure acceptance (see `docs/age-guides/roadmap-goal-execution.md`)".
- [x] Fix (ISS-0032): resolve the two-category table contradictions in `doc-organization.md`: remove `docs/roadmaps/` from the Normative row (roadmap files stay in the Timeliness row with a note that they carry stable, undated names as living status surfaces — already explained in Naming Conventions); reconcile the `docs/requirements/` row with the Naming quick-copy (baseline requirement files are stable-named Normative; the dated `docs/requirements/2026-05-21-1100-order-refund-flow.md` example either gains an explicit dated-requirement-file note or is replaced by a stable-name example so the table and the examples agree); add `docs/debt-register.md` and `docs/registered-exemptions.md` to the taxonomy (docs-root normative registry files, Normative category, stable names) so every AGENTS.md-referenced normative file belongs to exactly one category.
- [x] Proof: re-read the resulting tables end-to-end: no file class appears in both rows; no normative file named in `AGENTS.md` Documentation Map is unclassified.
- [x] Proof: `node tools/check-doc-timeliness.mjs` exit 0 and `node tools/check-doc-references.mjs` exit 0 (normative docs stay current-tense; links resolve).

Exit Criteria:

- [x] Exactly one ownership statement for the roadmap tick exists across `doc-organization.md`, `change-handoff-checklist.md`, `plan-authoring-and-execution.md`, `roadmap-goal-execution.md`, `parallel-roadmap-execution.md`, and `roadmap-authoring.md` points at it; the other two name the coordinator and link, without restating the full rule.
- [x] The two-category table and the naming examples in `doc-organization.md` are mutually consistent and cover the AGENTS.md normative set, including `docs/debt-register.md` and `docs/registered-exemptions.md`.
- [x] No owner-doc update required — `doc-organization.md` and `change-handoff-checklist.md` are the owner docs being updated in this phase.
- [x] `docs/logs/` entry appended (or folded into the aggregate closure entry).

## Phase 4 — nop-git Skill Rewrite (ISS-0017)

Targets: `.agents/skills/nop-git/SKILL.md`
Skill: `none`

- [x] Fix: rewrite `.agents/skills/nop-git/SKILL.md` to ≤ ~120 lines (the `.agents/skills/README.md` budget), keeping the existing frontmatter (`name: nop-git` + description).
- [x] Fix: worktree rule must match `roadmap-goal-execution.md`: each active roadmap executes in its own dedicated worktree cut from the roadmap branch (`../worktrees/<repo>-<roadmap-slug>[-<plan-slug>]`); the main checkout stays untouched; one directory, one branch; worktree + branch share one lifecycle (split together on close, `git worktree remove` + `git branch -d`). Delete the contradicting lines "Default: do not use worktrees", "The main branch is the primary workplace", and the "Concurrent plan execution … single execution / shared worktree default" section; keep fast-mode parallelism pointing at `docs/age-guides/parallel-roadmap-execution.md` instead of restating it (one fact, one surface).
- [x] Fix: shared-file rule must match the helper: `tools/commit-plan.mjs` stages only explicit declared paths and rejects mixed ownership with no admit-and-declare path — replace the "declare and substantiate" subsection with: a commit carries only its declared delivery paths; swept-in unrelated content is isolated or delivery holds; never hand-split a shared file. Delete the Maven-flavored anti-pattern examples tied to the deleted workflow.
- [x] Fix: delete all source-project template content: the `ib state import`/`ib status`/incremental build service section, `pom.xml`/`mvn -pl`/module-scope-build rules, `-Dtest=`/`Tests run:` verification wording, and the Maven-flavored large-repo examples' build claims. Keep the genuinely transferable discipline, reworded repo-neutral or MoonBit-true where the claim is this repo's: review the staged diff before commit; small honest slices (one accepted plan = one delivery commit via the helper); conventional-commit message format with `Verification:` line citing commands from `docs/context/project-context.md`; never-stage list (`_tmp/`, secrets, crash logs, generated data) with root-cause `.gitignore` fix; narrow-filter/zero-selected-run/never-kill-a-cited-suite verification rules reworded to the repo's real test runner; rebase/history rules; history search recipes; hygiene; cross-repo upstream/downstream fix discipline; sparse/partial-clone large-repo recipes only insofar as they are plain git facts (drop the measured-on-Maven numbers if their provenance is the other project).
- [x] Proof: `grep -nE "mvn|pom\.xml|ib state|-Dtest=|worktree" .agents/skills/nop-git/SKILL.md` shows no Maven/ib/-Dtest content and no contradicting worktree default; line count ≤ ~120 (`wc -l`).
- [x] Proof: `node tools/check-doc-references.mjs` exit 0 (any path the skill references resolves).

Exit Criteria:

- [x] `.agents/skills/nop-git/SKILL.md` worktree, shared-file, and verification rules agree with `roadmap-goal-execution.md`, `parallel-roadmap-execution.md`, and `docs/context/project-context.md`; every remaining claim is executable in this repository; length within the README budget.
- [x] No owner-doc update required — `roadmap-goal-execution.md` is the surviving authority and stays unchanged by this phase (its wording fixes are Phase 5's vocabulary scope only).
- [x] `docs/logs/` entry appended (or folded into the aggregate closure entry).

## Phase 5 — Guide Language Repair (ISS-0033, ISS-0034)

Targets: `docs/age-guides/issue-writing.md`, `docs/age-guides/audit-execution.md`, `docs/age-guides/parallel-roadmap-execution.md`, `docs/age-guides/roadmap-goal-execution.md`
Skill: `none`

- [x] Fix (ISS-0033): in `issue-writing.md`, change the example frontmatter `status: routed` to `status: exited` with the disposition written per the lifecycle section (`routed → M2-WI4` as the terminal disposition line in the body), so the example is copyable verbatim; keep the body sentence that progress lives at the roadmap checkbox.
- [x] Fix (ISS-0033): add the severity mapping to `issue-writing.md` (and a one-line pointer from `audit-execution.md` Severity Scale): `P0 → critical`, `P1 → major`, `P2 → minor`, `P3 → low`, so audit reports and issue records use one correspondence.
- [x] Fix (ISS-0034): in `parallel-roadmap-execution.md`, remove the `### Per-Worktree Dev-Server Port (mandatory in fast mode)` section's source-project mechanics (pnpm, vite, `node tools/dev-port.mjs`, `~/.age/dev-port-registry.json`, `AGE_DEV_PORT`, "the mission-driver web dashboard does this already") and replace it with the project-neutral rule it protected: under fast mode, every long-running dev server or e2e target runs from its own worktree and binds a port unique to that worktree; never verify against another worktree's server instance; free stale servers instead of overriding them. Keep it as method, name no tool that does not exist in this repo.
- [x] Fix (ISS-0034): in `roadmap-goal-execution.md`, remove the undefined vocabulary while keeping each rule: rewrite the `rawStatus` sentence to plain wording ("the plan's recorded frontmatter status"); define "consumer" once where first used (a repository consuming the AGE method whose plan delivery is gated by `tools/consumer-ledger.mjs`) or replace with "this repository's plan delivery"; replace "mission defaults"/"mission-default verification" with "plan-guide defaults" style wording; keep the Backend Boundary paragraph's rule (engine-style automation is not independent acceptance) with "engine" defined inline as an automation backend that drives plan stages. The rules themselves do not change meaning.
- [x] Proof: `grep -nE "rawStatus|mission-default|pnpm|vite|dev-port-registry|mission-driver" docs/age-guides/roadmap-goal-execution.md docs/age-guides/parallel-roadmap-execution.md` returns only defined/neutral usages (or none).
- [x] Proof: `node tools/check-doc-timeliness.mjs` exit 0 and `node tools/check-doc-references.mjs` exit 0.

Exit Criteria:

- [x] `issue-writing.md` example frontmatter carries a legal lifecycle value and a one-line disposition; the P0–P3 ↔ severity mapping is stated and pointed to from `audit-execution.md`.
- [x] No age-guide references another project's tooling, ports, registry files, or dashboard; every term used in `roadmap-goal-execution.md` is defined in that guide or in `plan-authoring-and-execution.md`.
- [x] No owner-doc update required — the edited guides are the owner docs.
- [x] `docs/logs/` entry appended (or folded into the aggregate closure entry).

## Phase 6 — Issue Exits And Closure Proof

Targets: `docs/issues/ISS-0014-who-ticks-roadmap-checkbox.md`, `docs/issues/ISS-0016-standalone-plans-outside-ledger.md`, `docs/issues/ISS-0017-nop-git-skill-conflicts.md`, `docs/issues/ISS-0029-audits-storage-location.md`, `docs/issues/ISS-0032-doc-taxonomy-table-contradiction.md`, `docs/issues/ISS-0033-issue-writing-example-invalid-status.md`, `docs/issues/ISS-0034-age-guides-source-project-leftovers.md`
Skill: `none`

- [x] Fix: flip each of the 7 issues above from `open` to `exited` per `docs/age-guides/issue-writing.md` — one terminal disposition `fixed` per file, with evidence lines naming the landed change (file + what agrees now) and this plan as the fixing carrier; freeze each record after the single exit write. For ISS-0029 the exit evidence names the unified `{year}/` rule, the 4 migrated records, and the fifth record's successor pointer (this plan's Deferred section) — the exit states the true constraint (a protected in-flight plan prose reference and an immutable append-only log entry, not a guard failure) so the exit is honest about scope.
- [x] Proof: `grep -c "^status: exited" docs/issues/ISS-0014*.md docs/issues/ISS-0016*.md docs/issues/ISS-0017*.md docs/issues/ISS-0029*.md docs/issues/ISS-0032*.md docs/issues/ISS-0033*.md docs/issues/ISS-0034*.md` returns 7.
- [x] Proof: run the full `age-docs` binding and record the three exit codes in `## Verification` against the baseline criterion (reference guard exit 0; timeliness exit 0; garbled `--blocking` with zero new likely-garbled candidates beyond the 5 named pre-existing ones).
- [x] Proof: `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-25-0900-guides-to-age-guides-migration-plan.md`, `--check docs/plans/standalone/2026-12-25-1700-age-docs-v2-refactor-plan.md`, `--check docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md`, and `--check` on every other plan file this plan touched, each parse-clean; `node tools/plan-status.mjs --list` still shows zero `invalid-yaml` rows.

Exit Criteria:

- [x] All 7 issue records are `exited` with one written disposition each and no status mirrored anywhere else.
- [x] `age-docs` and every per-plan `--check` Proof line recorded in `## Verification` with real exit codes; scoped passes labeled per the baseline criterion.
- [x] `docs/logs/` aggregate closure entry appended for the whole plan (single feature/sprint), including the record-note evaluation outcome: no `docs/bugs/` entry is warranted (no live product defect — documentation governance drift); assess at closing whether the recurring "template upgraded without consumer adaptation" pattern warrants a lesson in `docs/lessons/` and record that assessment in the log entry either way.

## Execution

- Executor: exec-g02

## Draft Review Record
- dispatch review #review-20261226-2026-12-26-1610-age-guides-skills-plan-1-e81acc6f to review-g02
- 2026-12-26：iteration 1，共识 fail #review-20261226-2026-12-26-1610-age-guides-skills-plan-1-e81acc6f
  - 独立复核：ISS-0029 Deferred 依据失实（入站引用实为 4 个文件而非仅 WI40 计划；且 check-doc-references 只扫 DOC_ROOTS/DOC_FILES，不扫 docs/plans/ 与 docs/audits/，迁移不触发引用守卫）；次要不阻塞：基线行把 278 误记为 reference-guard 扫描数（实为 garbled 扫描数，guard 报 160 active docs）。其余核查项（superseded 合法性与无 actor id、tick 归属权威、nop-git 207→~120 行与 worktree 冲突行、garbled 5 文件基线、7 个 issue 处置）均核实无误。
- 2026-12-26：iteration 2，共识 pass #review-20261226-2026-12-26-1610-age-guides-skills-plan-1-e81acc6f
  - 独立复核已修复点：Deferred 节现如实列出 4 处入站引用（受保护 WI40 计划 :15、并发兄弟草稿 1520 计划 :16/:74、不可改写追加日志 docs/logs/2026/12-26.md:75、冻结分析报告），并改正机制为「不可写引用面而非守卫破坏」；Non-Goals、Phase 2、Phase 6 ISS-0029 措辞同步修正；基线行改为 160 active docs / 278 归 garbled。逐条 grep 复核与现状一致，无遗留阻塞项。

## Verification

- pass plan-check 20261226-1610-p1 exit=0
  - Scope: `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1610-age-guides-skills-plan.md`, receipt integrity PASS (run after Phase 1).
- pass age-docs 20261226-1610-p1 exit=0
  - Scope: Phase 1 real run — `check-doc-references` exit 0, `check-doc-timeliness` exit 0, `check-docs-garbled --blocking` exit 0 (278 files, 0 likely-garbled, 5 allowlisted).
- pass age-docs 20261226-1610-p6 exit=1
  - Scope: final full binding after Phase 6 — `check-doc-references` exit 0 (165 active docs), `check-doc-timeliness` exit 0 (64 docs), `check-docs-garbled --blocking` exit 1. Verification scope limited: the sole likely-garbled candidate is the concurrent sibling `docs/plans/standalone/2026-12-26-1620-records-hygiene-plan.md` (untracked file authored by another in-flight plan; score 30, all occurrences Σ U+03A3 mathematical notation — the known DEBT-001 heuristic false-positive class owned by the guards plan/ISS-0040 carrier), not introduced or authored by this plan; the 5 baseline candidates are now adjudicated allowlist entries. No candidate in any file authored by this plan. Not reported as full green.
- pass plan-check 20261226-1610-p6 exit=0
  - Scope: `--check` on this plan plus `--check` on every other plan file this plan touched — 0900 (exit 0, terminal-state-only complaints), 1700 (exit 0, same), 1500/1520/1530/1600/1620 (all exit 0), wi34/wi35/2310/2350/corpus (all exit 0, Phase 2 proof); `--list` reports zero `invalid-yaml` rows (baseline: 3).
  - Garbled-run note: plain `check-docs-garbled --blocking` transiently ENOENTs on the moved audit paths because `git ls-files` still lists the pre-move index entries (moves unstaged, no-commit plan); re-run with a temporary index reflecting the working tree per repo precedent (0900 migration record) — that is the p6 run recorded above.
- pass age-docs 20261226-1610-audit-g02 exit=0
  - Scope: independent closure-audit re-run (audit-g02) of the full `age-docs` binding after the coordinator de-glyphed the 1620 sibling — `check-doc-references` exit 0 (165 active docs), `check-doc-timeliness` exit 0 (64 docs), `check-docs-garbled --blocking` exit 0 (281 files, 0 likely-garbled, 5 adjudicated allowlist entries).

## Closure
- dispatch audit #audit-20261226-2026-12-26-1610-age-guides-skills-pla-1-e60cb4ee to audit-g02
- accepted #audit-20261226-2026-12-26-1610-age-guides-skills-pla-1-e60cb4ee 独立闭审通过：6 Phase 全勾，7 issue 均 `exited (fixed)` 带证据与承运指针；两份 legacy 计划终态 `superseded`、四 receipt 区空、无 `completed`/造回执文本，`plan-status --list` 零 `invalid-yaml`；ISS-0029 四份记录迁 `docs/audits/2026/` 内容零 diff（tracked 两份 vs HEAD IDENT），README 改 `{year}/` 口径，`check-doc-references` exit 0，第 5 份 Deferred 引用面陈述与现状相符（第 6 份 wi40 记录为并发会话工作，不属本计划）；ISS-0014/0032 tick 归属唯一（coordinator，When Closing step 9 + roadmap-goal-execution）、taxonomy 表无双重归类且 debt-register/registered-exemptions 已归类；ISS-0017 nop-git 89 行、worktree 规则对齐、`grep -nE "mvn|pom\.xml|ib state|-Dtest="` 零命中；ISS-0033/0034 示例 `status: exited`+处置行、P0–P3↔severity 映射双侧落位、词汇 grep 零命中；日志聚合条目含 record-note 评估（不写 bugs、暂不立 lesson）；兄弟计划与冻结报告的改动逐行核对为纯路径替换。
  - Independent closure audit by audit-g02 (≠ exec-g02 executor, ≠ review-g02 reviewer). Live re-run of all three gates exit 0 (recorded above as `pass age-docs 20261226-1610-audit-g02 exit=0`); `plan-status --list` shows 0 `invalid-yaml` rows and both legacy plans `superseded`. Only deviation noted (non-blocking): the converted legacy plans use multiple `Phase N — Historical Record` headers with `[x]` typed items instead of the single `## Phase 1 — Historical Record` header named in the Phase 1 Fix wording; `--check` reports terminal-state complaints only, and the terminal `superseded` state makes them non-deliverable by construction.

## Deferred But Adjudicated

### Move `docs/audits/2026-12-26-comment-metadata-design-review.md` into `docs/audits/2026/`

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: the record is referenced from four files, none of which this plan may rewrite now: (1) the protected in-flight WI40 plan `docs/plans/porting-difficulties/2026-12-26-1430-wi40-docmeta-extractor-plan.md` (line 15 prose, explicitly excluded by this plan's Non-Goals); (2) the sibling draft `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` (lines 16 and 74), concurrently owned by another plan; (3) the immutable append-only `docs/logs/2026/12-26.md` (line 75), which per `docs/age-guides/log-writing.md` is never edited after its day; (4) the frozen analysis report `docs/analysis/2026-12-26-1400-docs-design-deep-audit.md` (line 5), frozen after writing per `docs/age-guides/audit-execution.md`. Note the reference guard is not the blocking mechanism: `tools/check-doc-references.mjs` scans its `DOC_ROOTS` set and `DOC_FILES` only and never scans `docs/plans/` or `docs/audits/`, so the move breaks no guard run — the deferral is justified by the unwritable reference surfaces (protected/concurrent plan prose, immutable log, frozen report), not by the gate.
- Successor Required: `yes` — reopening event: the WI40 plan reaches closure; its closing change (or the next plan touching that file) moves the record into `docs/audits/2026/` and updates the WI40 plan's prose reference, running `node tools/check-doc-references.mjs` as proof. The other three references are non-rewritable records: they keep the historical flat path by design, and the successor's exit evidence records that fact. Until then the ISS-0029 exit evidence names this successor.
