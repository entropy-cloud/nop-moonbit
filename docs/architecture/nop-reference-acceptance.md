# Nop Reference Acceptance

## Purpose

This owner doc defines product-level continuous reference acceptance for the Nop MoonBit reference implementation. It distinguishes four claims, fixes the initial declared host matrix and reference journeys, and states how failed or unrun acceptance work returns to an owning roadmap.

It does not own compatibility scope or exclusions (that is [nop-compatibility-scope.md](nop-compatibility-scope.md)), suite format and pinned cases ([nop-compat-suite.md](nop-compat-suite.md)), suite contribution/audit ([nop-compatibility-and-parity-testing.md](nop-compatibility-and-parity-testing.md)), module scope ([nop-moonbit-module-map.md](nop-moonbit-module-map.md)), roadmap identity and dependency rules ([nop-roadmap-topology.md](nop-roadmap-topology.md)), or the product goal itself ([project-vision.md](project-vision.md)). The open acceptance work items live in `docs/roadmaps/nop-reference-acceptance-roadmap.md` (R19).

## Four Distinct Claims

These claims are cumulative but not interchangeable. Each has its own evidence and may be true while a stronger one is false.

| Claim | Meaning | Evidence | Does not follow from it |
| --- | --- | --- | --- |
| **Capability delivered** | A module or package implements its declared scope and passes the repository's quality gates (compile/format/tests as applicable, release readiness) | The owning work item's closure record, module README/owner doc, real test runs | Boundary compatibility; reference usability; goal achieved |
| **Boundary compatible** | For a declared support subset, the fixed-version `nop-compat` suite's applicable active cases pass, with suite version/digest, per-case results, declared backend/host matrix and explicit `not-run` reasons/carriers | The pinned suite report per [nop-compatibility-scope.md](nop-compatibility-scope.md) §7 and [nop-compatibility-and-parity-testing.md](nop-compatibility-and-parity-testing.md) | Reference usability; goal achieved |
| **Reference usable** | A declared reference journey passes end to end on a declared host matrix entry: externally callable entry, observable persisted or returned result, and a repeatable run record with every required step passing | The journey's run record described below | Goal achieved across undeclared journeys/hosts; permanent validity |
| **Goal achieved** | The product goal in [project-vision.md](project-vision.md) holds as a current, scoped claim: every currently declared reference journey is reference usable on the declared host matrix, and the declared compatibility subset is boundary compatible | The current reference-acceptance evidence set plus the current compatibility report | A terminal completion state; validity for undeclared surfaces; a one-time pass |

Module completion and a narrow compatibility subset do not prove reference usability: a working library subset can still lack an end-to-end executable path, a host provider, a declared journey or a persisted observable result. A passing reference journey does not turn an unverified compatibility case into a compatibility claim, and neither claim is a terminal all-done gate.

## Continuous Acceptance Surface

The continuous acceptance surface is exactly the declared reference journeys plus the declared host matrix, evidenced by run records. It is not a count of completed checkboxes, delivered modules or passing suite cases.

The surface grows continuously: adding a journey, a host matrix entry or a provider appends to the declarations in this doc and is carried by a new or existing open R19 work item. There is no first/second-version gate, no version number, no fixed release train and no global final completion gate. A passing run is a current claim with evidence; later failures, new gaps or a changed host matrix reopen owner work through the gap-return rule below.

## Declared Host Matrix

The initial declared host matrix is the MoonBit native server plus live PostgreSQL for the reference path. The required provider categories are HTTP server, live database driver, filesystem/clock/process, and rendering. Provider assignment is owned by the open R19 work item WI2, which must name an exact provider and work item; the table declares the accepted surface and required categories, not delivered providers.

| Host provider category | Initial declaration | Provider and carrier |
| --- | --- | --- |
| HTTP server | MoonBit native HTTP server on the reference path | R19 WI2 assigns the exact provider and carrier; nothing is claimed delivered |
| Live database | live PostgreSQL through the declared database driver | R19 WI2 assigns the exact provider and carrier; nothing is claimed delivered |
| Filesystem / clock / process | host providers used by run records, file outputs and process execution | R19 WI2 assigns the exact provider and carrier; nothing is claimed delivered |
| Rendering | rendering provider consumed by J4 report/exchange output | R19 WI2 assigns the exact provider and carrier; nothing is claimed delivered |

**Process-isolated carrier.** HTTP server and live PostgreSQL on the reference path may run in the already-accepted process-isolated form: an HTTP process plus a DB process bridged over IPC/HTTP while the `moonback`/`postgres.mbt` scheduler mutual exclusion persists. The carrier context is owned by `nop-api-compat` WI9 and `nop-data-service` WI19, consistent with the runtime-form note in [nop-compatibility-scope.md](nop-compatibility-scope.md). This does not imply a single-process assembly and process isolation is a runtime-form constraint, not a compatibility failure.

Other backends (for example wasm/wasm-gc/js as a server host) and other database dialects are outside the declared host matrix until they are explicitly listed here with a provider/carrier. Host binding surfaces are not `nop-*` modules (module map §6.8); R19 carries their product/host carrier and provider accountability.

## Reference Journeys

The initial declared reference journeys are J1–J4. Each is an acceptance requirement, not a delivered implementation; its open ownership is R19 WI4–WI7. No journey has a run record yet.

| ID | Journey | Externally callable entry | Observable persisted or returned result |
| --- | --- | --- | --- |
| **J1** | model-to-service CRUD | external call into a service backed by a Nop model | returned response plus the persisted PostgreSQL row/schema effect |
| **J2** | Delta customization | external call or declared model channel observing a Delta-customized model/resource | returned output or persisted state that shows the customization in effect |
| **J3** | rule/workflow/task behavior | external call that triggers a rule/workflow/task flow | returned result plus persisted state or history |
| **J4** | report/exchange output | external call that produces a report or exchange artifact | returned or persisted artifact bytes/content in the declared format |

Every journey must have all three properties: an externally callable entry, an observable persisted or returned result, and a repeatable run record. Missing or `not-run` required steps never count as pass; removing a required step from the journey definition does not create a pass. Where a support boundary or exclusion is claimed, it is owned by [nop-compatibility-scope.md](nop-compatibility-scope.md), not declared here.

### Run Record

A journey run record is the evidence for a reference-usability claim. Its schema and harness are owned by the open R19 WI3 work item, which must fail closed on missing or `not-run` steps. At minimum a record names: the journey id, the declared host matrix entry and actual provider/carrier, the external entry invoked, revision information, command(s)/time window, each required step's `pass`/`fail`/`not-run`/`error` status, the reason and unique carrier for any `not-run` step, the observable result pointer (returned payload or persisted row/file/bytes), and the evidence artifact location. A pass requires every required step to be present and `pass`.

## Gap-Return Rule

A failed or `not-run` reference journey creates or points to a work item in the owning roadmap; it is not absorbed silently:

- A capability or compatibility gap goes to the owning capability/compatibility roadmap work item (existing open item or a new item in that roadmap). R19 may own end-to-end and host gaps but cannot hide a capability gap in a generic carrier.
- A missing host provider or host capability gap goes to R19 WI2 (or the exact provider work item it assigns); a missing harness or record-validity gap goes to R19 WI3.
- Every `not-run` step carries a valid reason and exactly one carrier work item. A gap that is already owned is pointed to, not duplicated.
- There is no terminal all-done gate: a passing run is a current claim with evidence. Later gaps reopen the owning work item or add a new one in the owning roadmap; R19 does not close them by relabeling.

## Surface Ownership

- `nop-model-compat` WI16 owns the unresolved model families mapper, register-model, xdoc and xpt; no second owner is created here.
- `nop-graphql-schema` SDL and the six AI/toolchain modules (`nop-ai`, `nop-jq`, `nop-code`, `nop-codec`, `nop-http`, `nop-duckdb`) have no compatibility carrier yet. R19 WI1 closes each to an owner/carrier pointer in this doc, or records an explicit compatibility exclusion in [nop-compatibility-scope.md](nop-compatibility-scope.md). They are not left unresolved for a goal claim.
- Compatibility exclusions are owned only by [nop-compatibility-scope.md](nop-compatibility-scope.md); this owner doc never declares a second scope authority. Owner/carrier pointers and gap carriers are recorded here and on the owning roadmap work item.
