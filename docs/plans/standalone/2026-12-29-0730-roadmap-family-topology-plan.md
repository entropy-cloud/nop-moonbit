---
status: active
mission: standalone
work-item: local:roadmap-family-topology
verify: [age-docs, plan-check]
---

# 2026-12-29-0730 Roadmap Family Topology And Continuous Reference Acceptance

> Source: user instruction of 2026-12-29: there is no first/second-version split; roadmaps run continuously. The user authorized improving roadmaps, adding roadmaps, and adding design docs while keeping every existing roadmap name unchanged because other agents are executing against them.
> Related: read-only roadmap review completed before this plan: the compatibility family has three dependency cycles, one checked ORM item depends on an open item, product-level reference acceptance has no owner, and host binding surfaces are explicitly excluded from the module family.

## Current Baseline

- `docs/roadmaps/README.md` lists 18 roadmaps in priority-table order. They have no stable identifiers, and cross-roadmap relationships are only implicit in work-item `deps:` text.
- The family has three dependency cycles: `nop-parity-acceptance WI4 → nop-dsl-compat WI8 → nop-dsl-compat WI6 → nop-parity-acceptance WI4`; the same path via `nop-model-compat WI7`; and `nop-parity-acceptance WI6 → nop-engine-compat WI9 → nop-parity-acceptance WI6`.
- `nop-parity-acceptance WI4`, `WI5`, and `WI6` author Nop-side driver contracts and active cases. Before this change they also depend on MoonBit capability delivery, so the Nop oracle waits for the port even though the oracle is an input to port verification.
- `nop-orm-compat WI3` is `[x]` while its `deps:` includes unchecked `WI2`. The accepted WI3 plan records that its delivered scope excluded the session state machine and left that narrowing for roadmap-side reconciliation.
- The goal-level acceptance surface is only the compatibility suite plus module tests. There is no owner for executable end-to-end reference journeys, and `docs/roadmaps/README.md` says host binding surfaces get no roadmap work item.
- `docs/roadmaps/README.md` still calls `nop-first-batch` and `nop-compat-suite` the current priority roots even though their module/suite delivery checkboxes are complete.
- `node tools/plan-status.mjs --roadmap <file>` checks checkbox structure, not dependency cycles, declared-dependency completion, or coverage ownership.
- An unrelated in-progress edit exists at `docs/plans/nop-model-compat/2026-12-29-7800-wi1-model-inventory-harness-plan.md`; it is not part of this plan's payload and must not be edited or staged.

## Goals

- Give the roadmap family a stable identity and explicit relationship model without renaming any roadmap file, slug, milestone, or work-item id.
- Break every cycle by making Nop-side oracle authoring independent of MoonBit capability delivery, and reconcile the checked ORM WI3 with its delivered, narrowed scope.
- Add an owner document for continuous reference implementation acceptance and one new roadmap that owns product-level reference journeys, host capability, and otherwise-unowned boundary surfaces.
- Register the new roadmap and the stable identifiers in the roadmap index, and route the new owner docs from the top-level and agent indexes.
- Keep the model explicitly continuous: identifiers are identities, not release numbers; there is no version-generation or final-stage gate.

## Non-Goals

- No rename, delete, or directory move of any existing roadmap file; no existing work-item id changes; no rewrites of completed work-item scopes beyond the recorded ORM WI3 correction.
- No implementation of a reference application, host adapter, new compatibility case, or test harness. Those become future work items in the new roadmap.
- No change to tools, pre-commit hooks, `nop-compat` suite/expected files, modules, or test baselines.
- No claim that any open roadmap item is complete and no reopening of a completed item merely to make the graph look green.
- No first/second-version or release-train nomenclature and no global serial ordering of the whole roadmap family.
- No git commit or push by the executor; delivery belongs to the coordinator after independent closure audit.

## Task Route

- Type: `architecture change`
- Owner Docs: `docs/roadmaps/README.md`, `docs/architecture/nop-roadmap-topology.md` (new), `docs/architecture/nop-reference-acceptance.md` (new), `docs/architecture/project-vision.md`
- Skill Selection Basis: `Skill: none` — this is project roadmap governance and requirement/owner-doc authoring; the method comes from `docs/age-guides/roadmap-authoring.md`, `docs/age-guides/plan-authoring-and-execution.md`, and `docs/age-guides/doc-organization.md`. No shelf skill owns roadmap topology.

## Infrastructure And Config Prereqs

- No runtime infrastructure is required.
- Verification uses the repository's real documentation gates: `age-docs` = `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`; `plan-check` = `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-29-0730-roadmap-family-topology-plan.md`.
- Run `node tools/check-plan-receipt-format.mjs` and `node tools/plan-status.mjs --roadmap` on every touched roadmap as additional evidence; these are not substituted for the two declared verify keys.
- Use an ad-hoc read-only dependency parse against the roadmap files before and after the edits and record its result in `## Verification`. Do not commit that parse helper; if it is written to disk, use `_tmp/`.

## Phase 1 — Repair the Dependency Graph and Scope Truth

Targets: `docs/roadmaps/nop-parity-acceptance-roadmap.md`, `docs/roadmaps/nop-orm-compat-roadmap.md`
Skill: `none`

- [ ] Proof: re-read the three parity expansion WIs, the DSL/model/engine WIs that form the reported cycles, and ORM WI2/WI3, and run a read-only dependency parse that reproduces the baseline cycles and the checked/open dependency before editing.
- [ ] Fix: in `docs/roadmaps/nop-parity-acceptance-roadmap.md`, remove MoonBit capability-work-item dependencies from the Nop-side expansion WIs only: WI4 keeps `deps: WI1, WI3`; WI5 keeps `deps: WI4`; WI6 keeps `deps: WI4`. Do not remove any implementation dependency from live-carrier WI7 or final-acceptance WIs, and do not change their deliverable scope. Rewrite WI5's `/px/` sentence so Nop-side record no longer waits for `nop-api-compat WI9`; the port's live observability remains owned by its capability WI.
- [ ] Fix: add a short dependency-direction note to the parity roadmap header: Nop-side cases/driver contracts are the independent oracle, depend only on the Nop reference and suite contract, and never wait for MoonBit implementation; MoonBit capability WIs consume those fixed cases for verification.
- [ ] Fix: in `docs/roadmaps/nop-orm-compat-roadmap.md`, change WI3's deps to `nop-parity-acceptance WI1` and state in the WI3 line that its accepted CRUD/interceptor scope excludes the WI2 session/state-machine and lazy-loading behavior, which remains WI2 and is consumed by later runtime WIs. Preserve the WI3 checkbox and all completed work.
- [ ] Decision: cycle-breaking rule — if authoring a Nop-side case needs a channel or capability that does not exist yet, create or reference a Nop-side authoring item; never add a MoonBit capability WIs to an oracle-authoring dependency list. Record this rule in the topology owner doc in Phase 2, not only in the plan.
- [ ] Proof: after the edits, rerun the dependency parse and record: zero cross-roadmap cycles; every checked work item has only checked dependencies; no roadmap name, slug, work-item id, or checkbox state changed. Do not tick any new roadmap item.

Exit Criteria:

- [ ] The three reported cycles are gone without removing an implementation-side prerequisite from a verification or live-carrier WI.
- [ ] WI4/WI5/WI6 still describe the same Nop-side expansion scope, and ORM WI3's checked state agrees with its narrowed delivered scope and declared deps.
- [ ] No owner-doc update is required beyond the two roadmap files in this phase; the normative rule lands in Phase 2.
- [ ] No log entry is required yet; Phase 4 records the aggregate decision and verification.

## Phase 2 — Define Topology and Continuous Reference Acceptance

Targets: `docs/architecture/nop-roadmap-topology.md`, `docs/architecture/nop-reference-acceptance.md`, `docs/architecture/project-vision.md`
Skill: `none`

- [ ] Add: `docs/architecture/nop-roadmap-topology.md`, a normative owner doc for the roadmap family. It must define stable identifiers `R01`–`R19`, keep names/slugs as the immutable executable identity, state that an identifier is not a priority or release sequence, and list each identifier with its current roadmap path and role.
- [ ] Add: in that topology doc, the dependency contract: work-item `deps:` is authoritative for eligibility; an oracle-authoring WI never depends on the MoonBit implementation it will verify; reference-acceptance output cannot make a capability/compat item complete; host binding surfaces are carried by the reference-acceptance roadmap rather than denied a work item; no cycles; a checked item may not depend on an open item; and roadmap completion is a workstream fact, not a compatibility or product claim.
- [ ] Add: in that topology doc, the maintenance rules for new roadmaps and dependencies: append the next unused identifier, never renumber or rename existing roadmaps, register the roadmap and create its plans directory in the same change, and validate the graph after any cross-roadmap dependency edit. Explain that numeric ids do not impose serial execution and that the table order remains the only default-choice priority.
- [ ] Add: `docs/architecture/nop-reference-acceptance.md`, a normative owner doc defining four distinct claims — capability delivered, boundary compatible, reference usable, goal achieved. State that module completion and a narrow compatibility subset do not prove reference usability, and that the continuous acceptance surface is the declared reference journeys plus the declared host matrix, not a completed-checkbox total.
- [ ] Add: the initial declared host matrix (MoonBit native server plus live PostgreSQL for the reference path; other backends and database dialects only when explicitly listed with a provider/carrier). Define reference journeys J1 model-to-service CRUD, J2 Delta customization, J3 rule/workflow/task behavior, and J4 report/exchange output. Each journey must have an externally callable entry, an observable persisted or returned result, and a repeatable run record; missing or not-run required steps never count as pass. State that this set grows continuously and has no first/second-version gate.
- [ ] Add: the gap-return rule: a failed or not-run reference journey creates or points to a work item in the owning roadmap; the acceptance roadmap may own end-to-end/host gaps but cannot hide a capability gap in a generic carrier. State that there is no terminal "all done" gate: a passing run is a current claim with evidence, and later gaps reopen owner work.
- [ ] Fix: update `docs/architecture/project-vision.md` so the product goal and non-goals stay unchanged while module/workstream completion is no longer presented as the goal-level proof: family delivery proves publishable modules plus the declared compatibility subset; reference usability additionally requires the current R19 acceptance surface and host matrix. Remove the stale first-batch "current milestone" sentence (its roadmap is complete) and point to the two new owner docs instead.
- [ ] Decision: do not introduce a version number, fixed release train, or global final completion gate. Continuous acceptance is replayable evidence plus explicit gaps; a roadmap id is only an identity.

Exit Criteria:

- [ ] Both owner docs exist, are current-tense and undated, and are linked by both the roadmap index and the new roadmap.
- [ ] The topology doc names every existing roadmap exactly as it exists today and explains why ids are not renumbered; the reference-acceptance doc makes the four claim levels and four journeys unambiguous.
- [ ] No implementation promise is presented as delivered; future journeys and host capabilities are clearly acceptance requirements with open roadmap ownership.

## Phase 3 — Add the Reference Acceptance Roadmap and Register the Family

Targets: `docs/roadmaps/nop-reference-acceptance-roadmap.md`, `docs/roadmaps/README.md`, `docs/plans/nop-reference-acceptance/.gitkeep`
Skill: `none`

- [ ] Add: `docs/roadmaps/nop-reference-acceptance-roadmap.md` as R19 with the standard frontmatter and WORK-ITEM structure. It owns continuous reference acceptance, the host/provider matrix, product-level journeys, and boundary surfaces that are still unassigned. Its work items must not duplicate existing capability/compat scope.
- [ ] Add: the roadmap's M1 items — WI1 close external-surface ownership for `nop-graphql-schema` SDL, the six AI/toolchain modules, and the unresolved model families (owner/carrier or explicit out-of-scope in the acceptance owner doc, never left as "待裁决" for a goal claim); WI2 inventory and assign the required HTTP server, database driver, filesystem/clock/process and rendering host providers with an exact provider and work item; WI3 define a repeatable reference-journey harness and result record that fails closed on missing/not-run steps.
- [ ] Add: M2 journey items WI4 (J1 model-to-service CRUD), WI5 (J2 Delta customization), WI6 (J3 rule/workflow/task), and WI7 (J4 report/exchange), each sized as one plan result and depending on WI3 plus only the capability WIs it actually consumes. Use current roadmap/work-item names for those dependency links; do not invent names.
- [ ] Add: M3 continuous-loop items WI8 (reconcile compatibility gaps and failed journey steps into owning WIs), WI9 (independent acceptance audit of the run evidence), and WI10 (fix accepted findings and rerun); each has explicit deliverable/owner/deps and does not make other roadmaps depend on it.
- [ ] Fix: update `docs/roadmaps/README.md` with a stable-ID column using this exact mapping in the existing table order: R01 `moonbit-foundation`, R02 `porting-difficulties`, R03 `moonbit-guide`, R04 `moonbit-web-framework`, R05 `nop-first-batch`, R06 `nop-kernel-runtime`, R07 `nop-data-service`, R08 `nop-engines-formats`, R09 `nop-ai-toolchain`, R10 `nop-compat-suite`, R11 `nop-dsl-compat`, R12 `nop-model-compat`, R13 `nop-engine-compat`, R14 `nop-orm-compat`, R15 `nop-db-schema-compat`, R16 `nop-service-runtime-compat`, R17 `nop-api-compat`, R18 `nop-parity-acceptance`, R19 `nop-reference-acceptance`. Add R19's row after R18. Do not reorder the existing rows.
- [ ] Fix: replace the stale priority claim that `nop-first-batch`/`nop-compat-suite` are current roots. Align with the existing Next-Work Selection Rule in `docs/context/ai-autonomy-policy.md`: the user-named roadmap or the scope-matching roadmap supplies the candidate; among candidates, Current Roadmaps row order is the priority order; completed roadmaps are skipped. State that no roadmap is serialized by number, an identifier is not a version, R19 is a continuous acceptance lane whose own WIs are eligible, and its failures return to owning roadmaps. Keep the existing hard `deps:` rule.
- [ ] Fix: change the host-binding-surface statement in the README from "no work item" to the new ownership: host binding is not part of the `nop-*` module delivery family, but R19 owns the required product/host carrier and provider accountability. Update the family description to link the topology and reference-acceptance owner docs.
- [ ] Add: `docs/plans/nop-reference-acceptance/.gitkeep` so the new roadmap has its plan directory in the same change.

Exit Criteria:

- [ ] R19 is the only new roadmap file; it has a unique ID, valid milestone/work-item structure, and no dependency on a not-yet-existing identifier.
- [ ] All original 18 roadmaps remain byte-path-identical in name/location and their existing work-item ids/check states are unchanged; only the parity and ORM dependency corrections from Phase 1 are semantic edits.
- [ ] The README names all 19 roadmaps, links both owner docs, retains table priority semantics, and no longer excludes host surfaces from ownership.
- [ ] The new roadmap's WIs remain unchecked; this plan does not pretend to implement them.

## Phase 4 — Route, Record, and Validate

Targets: `AGENTS.md`, `docs/index.md`, `docs/architecture/README.md`, `docs/logs/2026/12-29.md`
Skill: `none`

- [ ] Add: a task-routing row in `AGENTS.md` for roadmap family identity/dependency relationships and for deciding product/reference usability; link `docs/architecture/nop-roadmap-topology.md` and `docs/architecture/nop-reference-acceptance.md`.
- [ ] Add: matching rows in `docs/index.md` near the existing roadmap/owner-doc routes so a cold-start agent can find the topology and continuous acceptance contract.
- [ ] Add: register both new owner docs in `docs/architecture/README.md` under its owner-doc index so the architecture directory is not dependent on top-level routing alone.
- [ ] Add: one reverse-chronological aggregate log entry in `docs/logs/2026/12-29.md` recording the user ruling (continuous roadmaps, no version split, no renames), the cycle-breaking and ORM scope decisions, the new R19 ownership, and the exact verification results and residual `not-run`/coverage limits. Do not restate implementation detail.
- [ ] Proof: run the declared verification and record passing real-command lines under `## Verification`: all three `age-docs` commands and the plan-status check. Also run `node tools/check-plan-receipt-format.mjs` and `node tools/plan-status.mjs --roadmap` on the touched roadmaps/new roadmap. Record the dependency parse result (zero cycles; zero checked items with open deps) and note that no suite/module behavior changed.
- [ ] Decision: record-note evaluation — no bug note (no runtime defect) and no new lesson (this is a planning correction, not a novel recurring practice beyond the owner docs); state that assessment in the log.

Exit Criteria:

- [ ] The new owner docs are reachable from top-level routing and all local markdown links in the touched docs resolve.
- [ ] The declared verification has real passing lines; the plan has no unchecked in-scope item other than receipts/audit fields.
- [ ] The log's entry is present exactly once and the unrelated modified model plan is untouched and not staged.

## Execution

## Draft Review Record
- dispatch review #review-20261229-2026-12-29-0730-roadmap-family-topology-plan-1-f302a5ed to reviewer-roadmap-1
- 2026-12-29：iteration 1，共识 pass #review-20261229-2026-12-29-0730-roadmap-family-topology-plan-1-f302a5ed
  - Non-blocking note: R19 WI1 already has an owner for the unresolved model families (mapper/register-model/xdoc/xpt is owned inside `nop-model-compat` WI6); record the pointer/carrier instead of creating a second owner, and put any compatibility scope exclusion in `docs/architecture/nop-compatibility-scope.md` rather than a second scope authority. The six AI/toolchain modules should likewise resolve to an owner/carrier pointer or an explicit out-of-scope record.
  - Non-blocking note: Phase 2's "linked by ... the new roadmap" exit criterion can only close after Phase 3 creates R19 and the README links; tick it at that point. Consider listing the two new owner docs in `docs/architecture/README.md`, and clarify whether `docs/architecture/project-vision.md` is read-only context or gets a phase edit (its "current milestone (first-batch)" line is no longer current).
  - Non-blocking note: keep the initial host matrix explicit that the HTTP server and live PostgreSQL may need the already-accepted process-isolated carrier (`nop-api-compat` WI9; moonback/postgres.mbt scheduler exclusion) rather than implying one process; R19 WI4–WI7 must include R19 WI2 (or its assigned provider WI) wherever a host provider is consumed, and use only existing roadmap/WI names.
  - Non-blocking note: the new README default-order rule should be reconciled with the Next-Work Selection Rule in `docs/context/ai-autonomy-policy.md` (which still says to choose the roadmap whose scope best matches the request), or that owner should point to the README order, so a cold-start agent does not read two selection rules.
- dispatch review #review-20261229-2026-12-29-0730-roadmap-family-topology-plan-2-2fe9eed8 to reviewer-roadmap-1
- 2026-12-29：iteration 2，共识 pass #review-20261229-2026-12-29-0730-roadmap-family-topology-plan-2-2fe9eed8

## Verification

## Closure

## Deferred But Adjudicated

### Runtime delivery of new reference journeys and host adapters

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: this plan defines ownership and acceptance; execution is deliberately carried by open work items in `nop-reference-acceptance-roadmap.md`, not by a docs plan.
- Successor Required: `yes` — first eligible R19 item is WI1; all are tracked in the roadmap.

### Dependency-cycle validation tooling

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: this change validates the graph with a one-off read-only parse; changing `tools/` is a protected gate change and needs its own authorization/plan. The owner doc requires validation on every cross-roadmap dependency edit.
- Successor Required: `yes` — when a cross-roadmap dependency edit is proposed, the topology rule requires manual validation; a future tool item may be chartered without being implied here.
