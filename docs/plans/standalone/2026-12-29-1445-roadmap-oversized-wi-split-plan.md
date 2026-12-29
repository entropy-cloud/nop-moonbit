---
status: active
mission: standalone
work-item: local:roadmap-oversized-wi-split
verify: [age-docs, plan-check, runner-tests]
---

# 2026-12-29-1445 Roadmap Oversized Work-Item Split

> Source: user instruction of 2026-12-29, "修复本项目的roadmap", the user-selected option "拆未完成的大 WI（推荐）", and the follow-up steering: each roadmap work item corresponds to one plan; the plan breaks the work into phases; detailed design belongs in a dedicated design document; the roadmap only references that design document; where no design document exists, schedule the design step first to obtain it and then implement through the work item.
> Related: `docs/plans/standalone/2026-12-29-0730-roadmap-family-topology-plan.md`; `docs/age-guides/roadmap-authoring.md` §Work-Item Sizing And The Work-Item ↔ Plan Mapping; `docs/architecture/nop-roadmap-topology.md`.

## Current Baseline

- `docs/age-guides/roadmap-authoring.md` requires one work item to map to one plan with 2–6 phases and explicitly allows an oversized pending work item to be split in the roadmap. Work-item identifiers are file-global identities: a split keeps the existing identifier on one narrowed slice, adds new work items with the file's next unused numbers, and never renumbers or reuses an identifier.
- Read-only dependency parse (`node _tmp/roadmap-deps-parse.mjs`) over the 19 roadmap files: 370 work items, 286 checked, 84 unchecked, 0 unresolved deps, 0 cycles, 0 checked items with an open direct or transitive dependency.
- There is no dedicated design document for splitting the remaining oversized compatibility work items; their detailed scope is currently written inline in the roadmap lines. The roadmap-authoring guide describes the sizing rule, and domain owner docs (`docs/architecture/nop-compatibility-scope.md` §4.2/§4.5 and the per-domain guides) own compatibility semantics, but no design document owns the slice boundaries and each slice's plan-phase design.
- Three unchecked work items remain clearly oversized because each mixes several independent closure-criteria sets (one WI would need more than one 2–6-phase plan):
  - `nop-model-compat` WI6 remains the only unchecked per-family coverage work item and its ownership text spans 36 families / 8259 items (4 core XML models, 6 resource/config families, 8 template/script families, 4 unresolved families, amis-page, and the asset resource group) plus support-subset adjudication, out-of-scope registration and 49-family carrier accounting. The same 36 families carry owner `nop-model-compat WI6` in `nop-compat/runner/model_inventory_data.mbt` (single family-disposition carrier).
  - `nop-db-schema-compat` WI6 bundles two independent result surfaces over the fixed 162 ORM inventory: schema/DDL equivalence and gen-migration/migrate observable results, per declared dialect.
  - `nop-engine-compat` WI7 bundles three independent format groups: Excel/OOXML, PDF/SVG/Markdown plus missing-module boundaries, and binary record codec/format conversion.
- The frozen inventory has 13 `asset-*` families (1450 items), not 14 as the current `nop-model-compat` WI6 text says: `asset-css=4, asset-csv=10, asset-graphql=6, asset-html=12, asset-java=394, asset-js=97, asset-md=74, asset-other=648, asset-properties=2, asset-sql=16, asset-ts=14, asset-txt=28, asset-xlsx=145`. The split records the corrected count; item totals stay 11008 / 49 families.
- The same 49-row owner carrier has 11 more WI6 references outside those 36 owner prefixes: ten carrier rows still carry a stale registration suffix (`（WI6 登记）` on action-auth, data-auth, dialect, migration, rule, stream, task, xwf; `（WI6 登记唯一 carrier）` on record-mappings and sql-lib) that must become `WI16 登记` while keeping their carrier prefix; the `orm` row carries `db-schema 全量验收 nop-db-schema-compat WI6`, which must become `WI6/WI13`. The split must therefore remap all 49 rows, not only the 36 direct `nop-model-compat WI6` owners.
- Existing concrete references that must move with the split: `nop-model-compat` WI2 (its `nop-db-schema-compat` WI6 consumption pointer), WI8 audit deps (`WI6`, `WI13`), `nop-db-schema-compat` WI8 audit deps (`WI6`), `nop-parity-acceptance` WI13 (`nop-db-schema-compat WI6`), `nop-engine-compat` WI8/WI10 deps (`WI7`) and its Current Baseline pointer to WI7, `nop-reference-acceptance` WI1/WI7 (WI1 line, the M1 carrier bullet and the Current Baseline line carry three literal `nop-model-compat` WI6 pointers), `docs/architecture/nop-reference-acceptance.md` (model WI6 owner), `docs/roadmaps/nop-dsl-compat-roadmap.md` (model WI6/WI7 ownership line), and `docs/roadmaps/README.md` (db WI6 hard-threshold line).
- Ticked work items model WI1–WI5, db WI1–WI5 and engine WI1–WI6 are out of scope. No checked state changes in this plan.
- At draft time `docs/logs/2026/12-29.md` has uncommitted entries from another plan. This plan must not claim or stage that unrelated content; its log append is made only when the shared file is clean, otherwise the coordinator records the blocker in `## Verification` instead of sweeping another plan's work.

## Goals

- Write one dedicated design document for the split that states the slice boundaries, original obligations, unique-carrier boundaries, deps and a 2–6-phase plan skeleton for every slice, so each roadmap work item can point to it and correspond to one plan whose phases carry the work.
- Split `nop-model-compat` WI6 into five single-result slices: WI6 (core XML models) plus new WI14–WI17 (resource/config models, template/script/generation models, pending-family adjudication plus 49-family carrier accounting, asset resource family), and move their owner labels in the single family-disposition carrier.
- Split `nop-db-schema-compat` WI6 into WI6 (schema/DDL acceptance) plus new WI13 (gen-migration/migrate observable acceptance).
- Split `nop-engine-compat` WI7 into WI7 (Excel/OOXML) plus new WI15 (PDF/SVG/Markdown and missing-module boundaries) and WI16 (binary record codec/format conversion).
- Make the roadmap lines short references to the design document (result surface only, no detailed design in the roadmap), update every live dependency and ownership pointer, and validate the graph mechanically.

## Non-Goals

- No change to checked state, delivered scope or acceptance claims of any completed work item; cross-reference token edits are allowed only to keep pointers truthful.
- No implementation of the split work items; their evidence, suite cases, models and modules remain open work.
- No new compatibility requirement: the semantics thresholds stay in `docs/architecture/nop-compatibility-scope.md` §4.2/§4.5 and the per-domain owner docs. The new design document owns only slice boundaries and per-slice plan-phase design.
- No change to `docs/age-guides/roadmap-authoring.md`, suite pins, `nop-compat/suite` mirror, tools or test baselines.
- No rename, delete, renumber or reorder of roadmaps, milestones, work-item ids or family ids; no new roadmap; no change to completed milestone or WI text other than cross-reference tokens.
- No change to `docs/plans/standalone/2026-12-29-0730-roadmap-family-topology-plan.md` or any other historical plan/audit/log entry.
- No git commit or push by the executor; the coordinator delivers after the independent closure audit and respects the shared-log ownership rule.

## Task Route

- Type: `architecture change`
- Owner Docs: `docs/architecture/nop-compatibility-work-slicing.md` (new), `docs/age-guides/roadmap-authoring.md`, `docs/architecture/nop-roadmap-topology.md`, `docs/architecture/nop-reference-acceptance.md`, `docs/roadmaps/README.md`
- Skill Selection Basis: `Skill: none` for the document edit method; the method comes from the roadmap-authoring guide and the topology owner doc. The coordinator loads `nop-git` for delivery only.

## Infrastructure And Config Prereqs

- No runtime infrastructure or data migration is required.
- Verification bindings:
  - `age-docs` = `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`
  - `plan-check` = `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-29-1445-roadmap-oversized-wi-split-plan.md`
  - `runner-tests` = `moon test -p entropy-cloud/nop-moonbit/nop-compat/runner --target all`
- Additional evidence (not substitutes): `node tools/check-plan-receipt-format.mjs`; `node tools/plan-status.mjs --roadmap <each touched roadmap>`; `node --test nop-compat/tools/model-family-guards.test.mjs`; `node tools/check-log-order.mjs`; the read-only `node _tmp/roadmap-deps-parse.mjs` helper (never committed). The baseline runner run is 141 tests per backend, all passing.

## Phase 1 — Design the Split in a Dedicated Design Document

Targets: `docs/architecture/nop-compatibility-work-slicing.md`, `docs/architecture/README.md`, `docs/index.md`
Skill: none

- [x] Proof: before writing, re-read all three source WI lines and parse `nop-compat/runner/model_inventory_data.mbt` as JSON to confirm 49 families / 11008 items, 36 families / 8259 items owned by `nop-model-compat WI6`, and the 4 / 6 / 8 / 5 / 13 family grouping with totals 2915 / 1323 / 1350 / 1221 / 1450. Read `docs/age-guides/roadmap-authoring.md` §Work-Item Sizing and `docs/architecture/nop-compatibility-scope.md` §4.2/§4.5.
- [x] Add: create `docs/architecture/nop-compatibility-work-slicing.md` as the dedicated detailed design for this split. Required sections: §1 design rules; §2 model slices (§2.1–§2.5); §3 database slices (§3.1–§3.2); §4 engine format slices (§4.1–§4.3); §5 cross-roadmap pointer and dependency closure; §6 slice design checks.
- [x] Add: §1 states that one work item corresponds to one plan with 2–6 phases; the plan breaks the work into phases and the roadmap line only references this design document; work-item ids never renumber or reuse; existing compatibility-scope/owner docs remain the semantics authority; where a slice lacks enough design detail when its plan starts, the plan's first phase is a design step that lands the missing detail before implementation (and a human decision goes to an issue rather than being guessed).
- [x] Add: every slice section in §2–§4 records its single result surface, the complete original obligation set and family lists with counts, its deliverable/acceptance evidence and carrier boundary, its deps, and a 2–6-phase plan skeleton (design/baseline confirmation → implementation or evidence → independent audit/fix → closure). The skeletons are the planned breakdown; the implementing plan may refine names within the same boundaries.
- [x] Add: §2 carries every old model WI6 obligation: the 49-family matrix placed family by family with no omission; carrier map rule/xwf/task/stream → `nop-engine-compat WI1–WI4`, action-auth/data-auth → `nop-service-runtime-compat WI4`, dialect/migration → `nop-db-schema-compat WI1/WI3`, sql-lib → `nop-orm-compat WI7`, record-mappings → `nop-dsl-compat WI8`, xjs/xrun evaluation → `nop-dsl-compat WI8`, beans/IoC configuration loading → `nop-service-runtime-compat WI1`; support-subset adjudication and one unique carrier for mapper/register-model/xdoc/xpt; amis-page out-of-scope under scope §6; asset resource-family grouping; after the owning module lands accept full load/validate/eval/generate; register each unsupported item with a unique carrier and let unknown families fail closed. §2 must also record that the pinned inventory has 13 asset families / 1450 items (not 14) and that 36 families / 8259 items make up the old WI6-owned set.
- [x] Add: §3 keeps both database slices on the fixed-pin inventory hash reconciliation, referenced-resource closure, digest-consistency guard and no-sampling rule: WI6 owns per-declared-dialect load/validate/DDL observable results; WI13 owns per-declared-dialect gen-migration/migrate observable results (schema, migration history, order, failure behavior). §4 keeps byte encoding, round-trip loss rules and explicit refusal of unsupported formats across the three engine slices: WI7 Excel/OOXML; WI15 PDF/SVG/Markdown plus the Word document model/mermaid/converter/tablesaw boundary (contract extension or explicit `not-run(missing-capability)`, never silent cutting); WI16 binary record codec and format conversion.
- [x] Add: §2–§4 record the agreed deps: model WI6 and WI14–WI17 → WI1; db WI6 keeps WI2, WI3, WI5, nop-model-compat WI2, nop-parity-acceptance WI3 and db WI13 → WI6, WI5, nop-model-compat WI2, nop-parity-acceptance WI3; engine WI7 → nop-engines-formats WI25, WI26, nop-parity-acceptance WI1; engine WI15 → nop-engines-formats WI27–WI29, nop-parity-acceptance WI1; engine WI16 → nop-engines-formats WI24, nop-parity-acceptance WI1. §5 lists the pointer/dependency updates: model WI2, model WI8, db WI8, parity WI13, engine WI8/WI10/Current Baseline, reference WI1/WI7/Current Baseline, `docs/architecture/nop-reference-acceptance.md`, `docs/roadmaps/nop-dsl-compat-roadmap.md`, `docs/roadmaps/README.md`, and the family owner labels in `nop-compat/runner/model_inventory_data.mbt`.
- [x] Add: §5 records the complete owner-label remap for all 49 rows, including the rows outside the 36 direct owners: action-auth, data-auth, dialect, migration, rule, stream, task, xwf change `（WI6 登记）` to `（WI16 登记）`; record-mappings and sql-lib change `（WI6 登记唯一 carrier）` to `（WI16 登记唯一 carrier）`, keeping each carrier prefix unchanged; the `orm` row's `db-schema 全量验收 nop-db-schema-compat WI6` pointer becomes `nop-db-schema-compat WI6/WI13`. After these edits no owner label may retain a bare `WI6 登记` suffix.
- [x] Add: list the new design doc in `docs/architecture/README.md` (Technical Standards table) and in the `docs/index.md` task-routing table so both cold-start routers reach it.
- [x] Decision: the design document owns only slice boundaries and plan-phase design; it adds no compatibility claim and does not change the scope authority. Record this and the 14→13 asset-count correction there and here.
- [x] Proof: run `node tools/check-doc-references.mjs`; check the design contains 10 slice sections whose family totals and deps match the source lines, and that no roadmap or code has been edited yet; parse the carrier and classify all 49 rows so the 36 direct owners, the 10 registration suffixes and the 1 `orm` pointer are all covered by §5.

Exit Criteria:

- [x] The design document exists, is reachable from the architecture index, contains all 10 slices with obligations, deps and a per-slice 2–6-phase plan skeleton, and states the design-first rule.
- [x] All original model/db/engine obligations are traceable in the design; the scope authority is unchanged.
- [x] No roadmap, carrier or log change happens in this phase.

## Phase 2 — Apply the Model-Family Split from the Design

Targets: `docs/roadmaps/nop-model-compat-roadmap.md`, `nop-compat/runner/model_inventory_data.mbt`
Skill: none

- [x] Fix: replace the long `nop-model-compat` WI6 line with the concise core XML slice: `WI6 核心 XML 模型族全量兼容覆盖（设计见 docs/architecture/nop-compatibility-work-slicing.md §2.1）`, Owner `docs/architecture/nop-compatibility-work-slicing.md` §2.1, Deliverable `核心模型族兼容证据链`, `deps: WI1`. The roadmap line carries no detailed scope or family counts.
- [x] Add: after WI13 and inside M2, add concise WI14–WI17 lines that only name the result surface and reference design §2.2–§2.5, each with Owner the corresponding design §, Deliverable (resource/config, template/script, adjudication/carrier reconciliation, asset resource family) and `deps: WI1`: WI14 resource/config model families; WI15 template/generation/script model families; WI16 pending-family support-subset adjudication plus 49-family carrier reconciliation; WI17 `asset-*` resource family batch classification and load/validate.
- [x] Fix: change `nop-model-compat` WI8 deps to append `WI14, WI15, WI16, WI17` after `WI13`; leave the rest of WI8 unchanged.
- [x] Fix: in `nop-compat/runner/model_inventory_data.mbt` update only the `owner` string of each affected family per design §2: `nop-model-compat WI6` for view/xdef/xmeta/xml-model; `nop-model-compat WI14` for dict/i18n/beans/json-config/yaml-config/yml-config; `nop-model-compat WI15` for xgen/xpl/xlib/xjs/xrun/xtask/flux/prompt; `nop-model-compat WI16` for mapper/register-model/xdoc/xpt/amis-page; `nop-model-compat WI17` for the 13 asset families. Preserve any existing parenthesis suffix (for example the IoC, template or out-of-scope explanations) except where it names the old WI; change no family, count, class, carrier or schema field; re-emit the same one-line JSON literal form.
- [x] Fix: in the same carrier rewrite the ten non-WI6 carrier rows that still register through the old WI: action-auth, data-auth, dialect, migration, rule, stream, task, xwf change `（WI6 登记）` to `（WI16 登记）`; record-mappings and sql-lib change `（WI6 登记唯一 carrier）` to `（WI16 登记唯一 carrier）`. Keep each carrier prefix and all other text unchanged. The `orm` row's `nop-db-schema-compat WI6` pointer is changed in Phase 3, not here.
- [x] Proof: after editing, re-parse the carrier and assert group-family counts 4 / 6 / 8 / 5 / 13 (amis-page in WI16), group totals 2915 / 1323 / 1350 / 1221 / 1450, overall 49 families / 11008 items, and owner groups exactly those labels; assert no `（WI6 登记` suffix remains; run `node --test nop-compat/tools/model-family-guards.test.mjs`.

Exit Criteria:

- [x] The model split is complete: the five WIs each name one result surface and point at their design section, WI8's deps include the four new items, and the family owner labels agree.
- [x] No checked state, completed WI scope, family count, class or carrier changes beyond the recorded correction of the asset count from 14 to 13.
- [x] No `docs/logs/` entry yet; Phase 5 records the aggregate decision and verification.

## Phase 3 — Apply the Database-Layer Split and Consumer Pointers

Targets: `docs/roadmaps/nop-db-schema-compat-roadmap.md`, `docs/roadmaps/nop-parity-acceptance-roadmap.md`, `docs/roadmaps/README.md`, `docs/roadmaps/nop-model-compat-roadmap.md`, `nop-compat/runner/model_inventory_data.mbt`
Skill: none

- [x] Fix: in `docs/roadmaps/nop-db-schema-compat-roadmap.md` replace the long WI6 line with the concise schema/DDL slice: `WI6 162 个内置 ORM 全量数据库层 schema/DDL 验收（设计见 docs/architecture/nop-compatibility-work-slicing.md §3.1）`, Owner design §3.1, Deliverable `162 ORM 全量 schema/DDL 证据链 + 套件报告`, keep its current deps `WI2, WI3, WI5, nop-model-compat WI2, nop-parity-acceptance WI3`.
- [x] Add: in M2 after WI7 add concise new row `WI13` for `162 个内置 ORM 全量 gen-migration/migrate 可观察验收（设计见 ... §3.2）`, Owner design §3.2, Deliverable `162 ORM 全量迁移可观察证据链 + 套件报告`, `deps: WI6, WI5, nop-model-compat WI2, nop-parity-acceptance WI3`.
- [x] Fix: change `nop-db-schema-compat` WI8 deps to append `WI13`; change `nop-parity-acceptance` WI13 deps to append `nop-db-schema-compat WI13` next to the existing `nop-db-schema-compat WI6`.
- [x] Fix: in `docs/roadmaps/README.md` change the database hard-threshold attribution to `nop-model-compat` WI2 + `nop-db-schema-compat` WI6/WI13; in `nop-model-compat` WI2 change the existing "`nop-db-schema-compat` WI6 全量数据库层验收" pointer to WI6/WI13. No other prose changes.
- [x] Fix: in `nop-compat/runner/model_inventory_data.mbt` change only the `orm` row's owner pointer `db-schema 全量验收 nop-db-schema-compat WI6` to `db-schema 全量验收 nop-db-schema-compat WI6/WI13`; leave its model projection text unchanged.
- [x] Proof: run `node tools/plan-status.mjs --roadmap` for `nop-db-schema-compat`, `nop-parity-acceptance` and `nop-model-compat`; grep that no live `nop-db-schema-compat WI6` reference still claims the bundled migration surface, and assert the `orm` owner now reads `nop-db-schema-compat WI6/WI13`.

Exit Criteria:

- [x] The db split has two concise slices with valid deps and the audit/dependent pointers cover both.
- [x] No checked state or completed WI scope changes; no owner-doc text beyond the README line needs an update.
- [x] No log entry yet; Phase 5 records it.

## Phase 4 — Apply the Engine Format Split and Close Ownership Pointers

Targets: `docs/roadmaps/nop-engine-compat-roadmap.md`, `docs/roadmaps/nop-reference-acceptance-roadmap.md`, `docs/architecture/nop-reference-acceptance.md`, `docs/roadmaps/nop-dsl-compat-roadmap.md`
Skill: none

- [x] Fix: in `docs/roadmaps/nop-engine-compat-roadmap.md` replace the long WI7 line with the concise Excel/OOXML slice `WI7 Excel/OOXML 文档格式外部契约兼容（设计见 ... §4.1）`, Owner design §4.1, Deliverable `Excel/OOXML 文档格式兼容证据 + 可复用夹具`, deps `nop-engines-formats WI25, nop-engines-formats WI26, nop-parity-acceptance WI1`.
- [x] Add: at the end of M2 after WI8 add concise WI15 (PDF/SVG/Markdown plus the missing-module boundary; design §4.2) and WI16 (binary record codec plus format conversion; design §4.3), each with Owner the design section and the deps from Phase 1 (WI15: nop-engines-formats WI27–WI29 + parity WI1; WI16: nop-engines-formats WI24 + parity WI1). Execution placement note: the live roadmap places WI9 in M3, so WI15/WI16 were added after WI8 to stay in the exchange-format M2 milestone.
- [x] Fix: append `WI15, WI16` to engine WI8 deps and WI10 deps; change the Current Baseline sentence "其外部契约按 WI7 的显式降级/拒绝口径处理" to point at WI15. Keep every other WI untouched.
- [x] Fix: in `docs/roadmaps/nop-reference-acceptance-roadmap.md` change the three literal `nop-model-compat` WI6 ownership pointers (WI1 line, the M1 carrier bullet, the Current Baseline line) to WI16; append `nop-engine-compat WI15, nop-engine-compat WI16` to WI7's deps. In `docs/architecture/nop-reference-acceptance.md` change the Surface Ownership WI from WI6 to WI16. In `docs/roadmaps/nop-dsl-compat-roadmap.md` change the model sibling-ownership line to cover `nop-model-compat` WI6、WI7、WI14–WI17.
- [x] Proof: grep all live (non-plan, non-audit, non-log) docs and code for `nop-model-compat` WI6, `nop-db-schema-compat` WI6 and `nop-engine-compat` WI7 and confirm every remaining mention refers only to the narrowed slice (for example db WI6 on the schema/DDL surface); run `node tools/plan-status.mjs --roadmap` on the four touched roadmaps.

Exit Criteria:

- [x] The engine split has three concise slices, the missing-module boundary obligation survives in the design (WI15), and all live deps/pointers reference the split items.
- [x] The three reference-roadmap model-WI6 pointers, the architecture owner-doc pointer and the DSL sibling line point at the right split items; no stale ownership label remains.
- [x] No checked state or completed WI scope changes; no log entry yet.

## Phase 5 — Verification, Decision Log, and Closure Evidence

Targets: `docs/logs/2026/12-29.md`
Skill: none

- [x] Proof: run the three declared verification bindings and record their real results: `age-docs`, `plan-check`, and `runner-tests`; also run `node tools/check-plan-receipt-format.mjs`, `node tools/plan-status.mjs --roadmap` for each touched roadmap, `node --test nop-compat/tools/model-family-guards.test.mjs`, `node tools/check-log-order.mjs`, and the read-only dependency parse. Expected post-edit parse: 377 work items, 286 checked, 91 unchecked, 0 unresolved deps, 0 cycles, 0 checked items with an open dependency.
- [x] Proof: verify mechanically that only 7 new work-item ids were added (model WI14–WI17, db WI13, engine WI15–WI16), all unchecked with deps, no existing id was removed or renumbered, and the family carrier still has 49 rows / 11008 items with the expected owner groups.
- [x] Decision: append one concise entry at the top of `docs/logs/2026/12-29.md` under the existing date heading: record the user authorization ("拆未完成的大 WI（推荐）"), the dedicated design document created first, the three source work items and their new slices, the corrected `asset-*` count (13 families), and the verification result. State record-note evaluation: no bug note (no runtime defect) and no new lesson (the rule already exists in `docs/age-guides/roadmap-authoring.md`). Do not treat another plan's pending log entry as this plan's content; if the shared log is still dirty from an unrelated plan, the executor leaves the append to the coordinator and reports the blocker instead of staging the mixed file.
- [x] Decision: record in `## Verification` the read-only parse numbers, touched roadmap checks and the log-order check; do not tick any roadmap checkbox and do not claim compatibility progress.
- [x] Proof: tick all Phase checkboxes and Exit Criteria only after their evidence lands; leave the final `## Verification` pass lines and `## Closure` receipt to the coordinator's snapshot/audit step.

Exit Criteria:

- [x] All three declared verification keys have real passing evidence and the extra gates are recorded with their real exit codes.
- [x] The decision log entry is present exactly once and no unrelated concurrently modified file is staged or attributed to this plan.
- [x] The split roadmap graph is acyclic with no unresolved deps and no newly checked item depending on an open item.

## Execution

- Executor: executor-oversize-wi

## Draft Review Record
- dispatch review #review-20261229-2026-12-29-1445-roadmap-oversized-wi-split-plan-2-cf957c1d to reviewer-oversize-wi
- dispatch review #review-20261229-2026-12-29-1445-roadmap-oversized-wi-split-plan-3-954ce27b to reviewer-oversize-wi
- 2026-12-29：iteration 3，共识 pass #review-20261229-2026-12-29-1445-roadmap-oversized-wi-split-plan-3-954ce27b

## Closure Findings

- [x] Fix: closure audit round 1 P1 — `docs/roadmaps/nop-dsl-compat-roadmap.md` Current Baseline still attributed the 173 `cli:db-migration` gen-migration cases to `nop-db-schema-compat` WI3/WI6 after WI6 was narrowed to schema/DDL. Change that attribution to WI3/WI13, add this pointer to design §5.1's update table, and rerun the doc/snapshot gates.

## Verification

- Coordinator note: the shared log's unrelated pending WI4 append was preserved verbatim in isolated commit `2b34f72` before this plan's Phase 5 log append; this plan's payload owns only its own new log entry on top of that committed baseline.
- Coordinator note: Phase 4's execution placement was corrected from the impossible "after WI9 in M2" to the end of M2 after WI8, because the live roadmap places WI9 in M3; the scope and deps are unchanged.
- Executor evidence (executor-oversize-wi, 2026-12-29; informational, not a receipt):
  - age-docs exit 0: check-doc-references (172 active docs), check-doc-timeliness (68 docs), check-docs-garbled --blocking (517 files, 0 likely garbled).
  - plan-check (`node tools/plan-status.mjs --check docs/plans/standalone/2026-12-29-1445-roadmap-oversized-wi-split-plan.md`) exit 0.
  - runner-tests: `moon test -p entropy-cloud/nop-moonbit/nop-compat/runner --target all` exit 0 — 141/141 on wasm, wasm-gc, js, native.
  - `node tools/check-plan-receipt-format.mjs` exit 0 (204 plans scanned; 0 malformed review conclusion lines).
  - `node tools/plan-status.mjs --roadmap` exit 0 for six touched roadmaps: nop-model-compat, nop-db-schema-compat, nop-parity-acceptance, nop-engine-compat, nop-reference-acceptance, nop-dsl-compat.
  - `node --test nop-compat/tools/model-family-guards.test.mjs` exit 0 (13 pass, 0 fail).
  - `node tools/check-log-order.mjs` exit 0 after the Phase 5 log append.
  - read-only dependency parse exit 0: roadmaps=19, work_items=377, checked=286, unchecked=91, unresolved_deps=0, cycles=0, cyclic_sccs=0, checked_open_direct=0, checked_open_transitive=0.
- pass age-docs coord-oversize-wi-r2-1 exit=0 payload=72194100b8782440728ed4f0745da50a6e86981771ba6ebc5331b4689638fa0d
- pass plan-check coord-oversize-wi-r2-2 exit=0 payload=72194100b8782440728ed4f0745da50a6e86981771ba6ebc5331b4689638fa0d
- pass runner-tests coord-oversize-wi-r2-3 exit=0 payload=72194100b8782440728ed4f0745da50a6e86981771ba6ebc5331b4689638fa0d
- payload 72194100b8782440728ed4f0745da50a6e86981771ba6ebc5331b4689638fa0d base=2b34f72ccafe15359ff7f8ecb8334e1d5b8b4307 paths=["docs/architecture/README.md","docs/architecture/nop-compatibility-work-slicing.md","docs/architecture/nop-reference-acceptance.md","docs/index.md","docs/logs/2026/12-29.md","docs/plans/standalone/2026-12-29-1445-roadmap-oversized-wi-split-plan.md","docs/roadmaps/README.md","docs/roadmaps/nop-db-schema-compat-roadmap.md","docs/roadmaps/nop-dsl-compat-roadmap.md","docs/roadmaps/nop-engine-compat-roadmap.md","docs/roadmaps/nop-model-compat-roadmap.md","docs/roadmaps/nop-parity-acceptance-roadmap.md","docs/roadmaps/nop-reference-acceptance-roadmap.md","nop-compat/runner/model_inventory_data.mbt"]

## Closure
- dispatch audit #audit-20261229-2026-12-29-1445-roadmap-oversized-wi-split-plan-1-53042b38 to auditor-oversize-wi
  - round 1 needs revision: P1 — a live `nop-dsl-compat` Current Baseline pointer still attributed the 173 `cli:db-migration` gen-migration cases to db WI3/WI6 after WI6 narrowed to schema/DDL; repaired under `## Closure Findings`, design §5.1 updated, then re-dispatched round 2 on the re-snapshotted payload.
- dispatch audit #audit-20261229-2026-12-29-1445-roadmap-oversized-wi-split-plan-2-81f19dcd to auditor-oversize-wi
- accepted #audit-20261229-2026-12-29-1445-roadmap-oversized-wi-split-plan-2-81f19dcd: passes closure audit; round-1 P1 fixed (DSL Current Baseline cli:db-migration now nop-db-schema-compat WI3/WI13, design §5.1 updated); 14 declared files whole-file owned, no unrelated pending work payload=72194100b8782440728ed4f0745da50a6e86981771ba6ebc5331b4689638fa0d ownership=whole-files
  - Independence: auditor-oversize-wi is distinct from executor-oversize-wi and draft reviewer reviewer-oversize-wi. Re-ran: age-docs (refs/timeliness/garbled) exit 0; receipt-format exit 0; model-family-guards 13 pass; log-order exit 0; dependency parse 19/377/286/91 with 0 unresolved, 0 cycles, 0 checked-open; carrier 49 rows/11008 items, owner groups 4/6/8/5/13, no WI6登记 residue; runner tests 141/141 on four backends verified in round 1 and carrier unchanged in round 2. No residual findings.

## Deferred But Adjudicated

### Delivery of the split work items

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: this plan only writes the slice design and corrects the roadmap topology and ownership pointers; evidence, suite cases, models and modules for the split work items remain open work in their roadmaps.
- Successor Required: `yes` — the split work items themselves (model WI6/WI14–WI17, db WI6/WI13, engine WI7/WI15–WI16) are the successors.
