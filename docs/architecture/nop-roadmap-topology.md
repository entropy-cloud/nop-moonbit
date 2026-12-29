# Nop Roadmap Family Topology

## Purpose

This owner doc defines the stable identity, relationship model and dependency rules of the `docs/roadmaps/` family. It answers which roadmap is which, which output a consuming work item may depend on, and what a `deps:` edge means. Roadmap-local scope, milestones and work items stay owned by each roadmap file. Compatibility scope is owned by [nop-compatibility-scope.md](nop-compatibility-scope.md); product-level reference usability is owned by [nop-reference-acceptance.md](nop-reference-acceptance.md).

## Stable Identity

- A roadmap's executable identity is its file name/slug, its milestone ids and its work-item ids (`<roadmap-slug> WI<n>`, or the legacy `W<n>` of `moonbit-web-framework-roadmap.md`). These are the identifiers other agents, plans and cross-roadmap `deps:` already execute against, so existing names are never renamed, moved or renumbered.
- Each roadmap also has a stable family identifier `R01`–`R19`, assigned once in the table below. An `R` identifier is navigation identity only: it is not a priority, not a version, not a release train and not a serial execution order. Identifiers are never reused.
- Dependency tokens name the concrete roadmap slug and work item (`<roadmap-slug> WI<n>`, or a same-roadmap `WI<n>`), never an `R` identifier. A new roadmap appends the next unused `R` identifier.
- A work item's checkbox is its only status. Completing all work items of a roadmap is a workstream fact, not a compatibility or product claim (see the dependency contract below).

## Family Map

All 19 roadmaps are listed in the order they appear in `docs/roadmaps/README.md`. The path in each row is the current roadmap path; the plans directory is the roadmap's isolated plan home.

| ID | Roadmap | Role | Plans directory |
| --- | --- | --- | --- |
| R01 | `moonbit-foundation-roadmap.md` | MoonBit toolchain, skeleton, development knowledge base and first green baseline | `docs/plans/moonbit-foundation/` |
| R02 | `porting-difficulties-roadmap.md` | porting difficulty documents and prototype validation for the four source projects | `docs/plans/porting-difficulties/` |
| R03 | `moonbit-guide-roadmap.md` | parser ecosystem/XLang research, categorized MoonBit idiom guide and deep audits | `docs/plans/moonbit-guide/` |
| R04 | `moonbit-web-framework-roadmap.md` | MoonBit HTTP/web/database/service framework ecosystem research, recommendation and examples | `docs/plans/web-frameworks/` |
| R05 | `nop-first-batch-roadmap.md` | Nop release baseline and formalization/release readiness of the first 10 verified modules | `docs/plans/nop-first-batch/` |
| R06 | `nop-kernel-runtime-roadmap.md` | Nop kernel/language/model core runtime modules (module map §6.1–§6.2) | `docs/plans/nop-kernel-runtime/` |
| R07 | `nop-data-service-roadmap.md` | Nop persistence/ORM and service/query/permission/RPC modules (module map §6.3–§6.4) | `docs/plans/nop-data-service/` |
| R08 | `nop-engines-formats-roadmap.md` | Nop business/reuse engines and document formats (module map §6.5–§6.6) | `docs/plans/nop-engines-formats/` |
| R09 | `nop-ai-toolchain-roadmap.md` | Nop AI/toolchain/protocol modules (module map §6.7) | `docs/plans/nop-ai-toolchain/` |
| R10 | `nop-compat-suite-roadmap.md` | cross-implementation `nop-compat` suite: schema, runner, corpus and record flow | `docs/plans/nop-compat-suite/` |
| R11 | `nop-dsl-compat-roadmap.md` | Nop external DSL/config/VFS/metamodel/language/template/CLI channel compatibility | `docs/plans/nop-dsl-compat/` |
| R12 | `nop-model-compat-roadmap.md` | pinned built-in models/resources loading, validation and external contract compatibility | `docs/plans/nop-model-compat/` |
| R13 | `nop-engine-compat-roadmap.md` | Nop business engine DSL runtime semantics and exchange/document/report compatibility | `docs/plans/nop-engine-compat/` |
| R14 | `nop-orm-compat-roadmap.md` | Nop ORM runtime/session/transaction/tenant/logical delete/shard and EQL/DQL compatibility | `docs/plans/nop-orm-compat/` |
| R15 | `nop-db-schema-compat-roadmap.md` | Nop database dialect/DDL/migration/real drivers and full 162 ORM database-layer acceptance | `docs/plans/nop-db-schema-compat/` |
| R16 | `nop-service-runtime-compat-roadmap.md` | Nop runtime assembly/BizModel/permissions/tenant/error/transaction side-effect compatibility | `docs/plans/nop-service-runtime-compat/` |
| R17 | `nop-api-compat-roadmap.md` | Nop GraphQL/REST/RPC/HTTP host and process-isolated end-to-end compatibility | `docs/plans/nop-api-compat/` |
| R18 | `nop-parity-acceptance-roadmap.md` | MoonBit compatibility acceptance adapter/report/coverage matrix, live carrier and full-boundary parity acceptance | `docs/plans/nop-parity-acceptance/` |
| R19 | `nop-reference-acceptance-roadmap.md` | continuous product-level reference acceptance: declared host matrix, reference journeys, unassigned boundary surface ownership and gap return | `docs/plans/nop-reference-acceptance/` |

## Family Shape And Dependency Direction

The family shape is a direction of consumption, not a schedule:

- R01–R04 are method, research and ecosystem foundations that Nop module and compatibility roadmaps may consume.
- R05–R09 deliver modules; R10 owns the compatibility suite and its fixed cases; R11–R17 own boundary compatibility per external surface; R18 owns MoonBit-side acceptance adapter/report/live-carrier and parity acceptance; R19 owns product-level reference usability.
- A `deps:` edge points from a consumer work item to the prerequisite it needs. The family never treats the order of the table or the number in an identifier as a dependency.

## Dependency Contract And Invariants

- **Work-item `deps:` is authoritative for eligibility.** A milestone mermaid diagram is an overview only; where it conflicts with the Work Item Status lines, the work-item `deps:` lines win. A work item is eligible only after every dependency target is checked.
- **Oracle-first direction.** Nop-side cases and driver contracts are the independent oracle: they depend only on the fixed Nop reference and the suite contract, and never on the MoonBit implementation they will verify. MoonBit capability/compatibility work items may depend on a suite item because they consume fixed cases for verification. If authoring a Nop-side case needs a channel or capability that does not exist yet, create or point to a Nop-side authoring item (a work item in the suite family); never add a MoonBit capability work item to an oracle-authoring dependency list.
- **Acceptance output is not completion.** Reference-acceptance output cannot make a capability or compatibility work item complete; it emits evidence and gap-return pointers only. R19 is a consumer lane: no other roadmap depends on R19, and its failed or not-run journeys return to the owning roadmap's work item per [nop-reference-acceptance.md](nop-reference-acceptance.md).
- **Host binding surfaces are owned.** Host binding surfaces (module map §6.8) are not `nop-*` modules and get no module-delivery work item. R19 carries the product/host carrier and provider accountability for the reference path instead of denying those surfaces an owner.
- **No cycles.** The work-item dependency graph across all roadmaps is acyclic.
- **Checked items have checked dependencies.** A checked work item may not depend on an open work item. When an accepted delivered scope is narrower than an open dependency's scope, the `deps:` edge records the actually consumed item and the excluded scope remains owned by the open item; if the accepted delivery did include that scope, the state is inconsistent and is reconciled by the coordinator under the execution guide — never by ticking the open item to make the graph look green.
- **Roadmap completion is a workstream fact.** Every checked work item means that roadmap's own defined workstream is complete. It does not prove boundary compatibility, reference usability or the product goal; those claims follow [nop-reference-acceptance.md](nop-reference-acceptance.md) and [nop-compatibility-scope.md](nop-compatibility-scope.md).
- **Numbers do not serialize.** Numeric identifiers impose no global serial execution. The row order of `docs/roadmaps/README.md` remains the only default-choice priority, interpreted through the existing Next-Work Selection Rule in `docs/context/ai-autonomy-policy.md`: the user-named roadmap, or the scope-matching roadmap when none is named, supplies the candidate; among candidates the README row order is the priority; completed roadmaps are skipped; hard `deps:` edges still gate eligibility.

## Validation And Maintenance

- Any edit to a cross-roadmap dependency is followed by a read-only graph parse that verifies: every dependency reference resolves to an existing roadmap and work item; zero cycles; zero checked work items with open dependencies. `node tools/plan-status.mjs --roadmap <file>` validates local checkbox/milestone structure only and does not replace this graph check. No dedicated dependency validator is assumed to exist.
- A new roadmap appends the next unused `R` identifier after the existing rows in the table above and in `docs/roadmaps/README.md`, creates its `docs/plans/<roadmap-slug>/` directory in the same change, and registers the new owner docs in the top-level and architecture routers. Existing identifiers and rows are never renumbered or reordered to make room.
- Existing roadmap file names, slugs, milestone ids and work-item ids are immutable execution identity. Work is split by adding a new work item or a new roadmap, never by renaming or reusing an existing identifier. A scope narrowing that has already been delivered is recorded on the work-item line; it does not reopen unrelated completed work.
- The family has no version generation, release train or terminal all-done gate. Status changes never change an identifier.
