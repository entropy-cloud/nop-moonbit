---
status: active
mission: standalone
work-item: local:audit-fix-09
verify: [age-docs, plan-check]
---

# 2026-12-26-1620-records-hygiene-plan Records Hygiene: Debt Registry, Path-Abbreviation Promotion, S-08 Residue

> Source: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md §3 (6), §4.6 G-12 (garbled-guard part), §4.7 S-05/S-07/S-08, §9; carriers docs/issues/ISS-0037, docs/issues/ISS-0039, docs/issues/ISS-0040 (S-08 residue only).
> Related: docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md (owns garbled-guard blocking wiring, references-guard retired-list fixes, ISS-0031 guard-side work — referenced, not duplicated here).

## Current Baseline

- `docs/debt-register.md` and `docs/registered-exemptions.md` contain only their instructional preamble; no registered item exists (audit finding S-05, carrier ISS-0037).
- The garbled-check the U+03A3 mark false positive was re-litigated at least three times without a registry entry: `docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md` (m-6), `docs/logs/2026/12-23-porting-difficulties.md` (minor m-6), `docs/logs/2026/12-26.md` (both the reflection and comment-metadata entries re-state "U+03A3 false-positive filing"). Each new session re-explains the same red instead of inheriting a registered exemption.
- `docs/logs/2026/12-23-porting-difficulties.md` line 208 and other porting entries legitimately use U+03A3 debit / U+03A3 credit as mathematical notation; `node tools/check-docs-garbled.mjs` heuristically marks U+03A3 as unexpected-letter.
- The "`.../` path abbreviation breaks `tools/check-doc-references.mjs`" error pattern recurred across `docs/logs/2026/12-22-moonbit-guide.md` (Repeat entry, 5+ occurrences), `docs/audits/2026/2026-12-22-moonbit-guide-audit.md` (round 1 major item 4, round 2 new P2 ③, round 3 minor), with no `docs/lessons/` entry and no reusable prompt — Hard Rule 9's promotion chain is broken (audit finding S-07, carrier ISS-0039). `docs/lessons/` currently ends at `03-mooncakes-coordinate-upgrade-api-break-check.md`, so the next number is 04.
- `docs/plans/onboarding/` is an empty directory (verified 2026-12-26: zero entries, created 12-21, no file ever landed) — violates the created-only-when-content rule in `docs/age-guides/doc-organization.md` (audit finding S-08 part 2).
- Plan receipt actors throughout `docs/plans/` are logical names (`lead`, `guide-auditor-7`, executor session ids), declared inside each plan (audit finding S-08 part 1). `AGENTS.md` Hard Rule 4 states these ids are portable evidence, not authentication. No adjudication of this state exists yet.
- Garbled-guard blocking wiring and the references-guard retired-list fixes belong to `docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` / ISS-0031; ISS-0040's other residues (G-12 nit list, L-10, garbled blocking decision) are not in this plan.

## Goals

- `docs/debt-register.md` and `docs/registered-exemptions.md` carry real registered items: the the U+03A3 mark false-positive class that the guards plan does not adjudicate (the ~14 U+03A3-flagged files outside the 5 garbled candidates), plus any other currently-known unfixed red items surfaced by the survey, so agents inherit exemptions instead of re-litigating them.
- The path-abbreviation error pattern is promoted per Hard Rule 9: a numbered durable lesson exists in `docs/lessons/`, registered in `docs/lessons/README.md`; the need (or non-need) for a reusable prompt in `docs/skills/common/` is assessed honestly and the Decision recorded; guard-side detection stays referenced to ISS-0031.
- S-08 residue is adjudicated: the empty `docs/plans/onboarding/` directory is removed after re-verifying emptiness, and the receipt-actor logical-names observation is recorded with an explicit adjudication (record-only, no behavior change).
- ISS-0037 and ISS-0039 are flipped to `exited` per `docs/age-guides/issue-writing.md`.

## Non-Goals

- No change to `tools/check-docs-garbled.mjs` or `tools/check-doc-references.mjs` — garbled blocking wiring, whitelisting, and `.../` abbreviation detection in guards are owned by the guards plan / ISS-0031.
- No change to `tools/consumer-ledger.mjs`, `tools/plan-status.mjs`, or receipt-pairing mechanics — the receipt-actor finding is record-only adjudication here.
- No touching `src/doc_lexer/`, `src/doc_ast/`, `docs/plans/porting-difficulties/2026-12-26-1430-*`.
- No rewriting of `docs/logs/` or `docs/audits/` history — those records are append-only and stay as written; the new lesson links to them rather than correcting them.
- No git commit or push.

## Task Route

- Type: `verification or audit work`
- Owner Docs: `docs/debt-register.md`, `docs/registered-exemptions.md`, `docs/lessons/README.md`, `docs/skills/README.md`, `docs/age-guides/doc-organization.md`, `docs/age-guides/lesson-writing.md`, `docs/age-guides/issue-writing.md`
- Skill Selection Basis: `Skill: none` — no shelf skill matches registry-population or lesson-writing; method comes from `docs/age-guides/lesson-writing.md`, `docs/age-guides/doc-organization.md`, and `docs/age-guides/issue-writing.md` directly.

## Infrastructure And Config Prereqs

- No infra prereqs beyond existing baseline. Verification uses Node (`node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking`) and `node tools/plan-status.mjs --check`.
- `check-docs-garbled --blocking` currently reports known U+03A3-class heuristic marks on existing files; these are expected reds until registered — the phase treats the registry entry, not a guard change, as the fix surface.

## Phase 1 — Populate Debt Register And Registered Exemptions (ISS-0037)

Targets: `docs/debt-register.md`, `docs/registered-exemptions.md`
Skill: `none`

- [x] Proof: survey existing unfixed reds — run `node tools/check-docs-garbled.mjs` (diagnostic mode) and re-read `docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md` (m-6), `docs/logs/2026/12-23-porting-difficulties.md`, `docs/logs/2026/12-26.md` — and enumerate every red item that is (a) known, (b) not assigned a carrier in §9 of the audit, and (c) not owned by the guards plan. Items owned elsewhere are referenced, not registered here.
- [x] Add: `docs/debt-register.md` section `## DEBT-001 — garbled-check the U+03A3 mark heuristic false positive outside the 5 adjudicated candidates` stating what is red (U+03A3 in mathematical notation such as U+03A3 debit / U+03A3 credit in `docs/logs/2026/2026-*` entries is heuristically flagged as unexpected-letter; scope covers only U+03A3-flagged marks on files outside the 5 likely-garbled candidates, which are owned by the guards plan / ISS-0040), why it is known debt (legitimate mathematical semantics, evidenced by `docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md` m-6 and the 12-23/12-26 log entries), and the impact of leaving it (every session re-explains the mark instead of inheriting the exemption). The 5 candidate files (`docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md`, `docs/logs/2026/12-23-porting-difficulties.md`, and the 3 `docs/moonbit-guide/07-porting-difficulties/` files) are referenced to ISS-0040 / `docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` Phase 5, not registered — one fact, one fix surface.
- [x] Add: one `docs/registered-exemptions.md` table row for DEBT-001 with id, one-line item, registered date 2026-12-26, and reason ("U+03A3" is legitimate mathematical notation in log records; guard-side whitelisting, if any, belongs to the guards plan / ISS-0031).
- [x] Add: sections/rows for any additional surveyed items meeting the (a)(b)(c) test above, numbered DEBT-002…; each with the same what/why/impact structure. If the survey finds none beyond DEBT-001, record that finding as a `Decision` item outcome in the phase exit note — the survey still happened and its negative result is stated in `docs/logs/2026/12-26.md`.
- [x] Decision: registry scope boundary — register only guard-reported reds with no carrier and not owned by the guards plan; the 5 garbled candidates are carried by ISS-0040 / the guards plan Phase 5 (real defects fixed there, false positives recorded in its Verification), so they stay out of this registry; audit nit list items that already have carriers (§9 of the audit report) stay out of the registry to keep one-fact-one-surface. Alternatives rejected: registering the 5 candidates here (two fix surfaces for one fact, colliding with the guards plan's same-change adjudication); registering only the U+03A3 mark and skipping the survey (leaves unknown reds unregistered). Residual risk: a surveyed red's carrier may land while this plan runs; the executor re-checks §9 and the guards plan's live candidate list immediately before writing rows.
- [x] Fix: flip `docs/issues/ISS-0037-debt-register-empty.md` status to `exited` per `docs/age-guides/issue-writing.md` (partial exit with recorded rationale is allowed if only DEBT-001 lands and the survey defers others with named owners).

Exit Criteria:

- [x] `docs/debt-register.md` and `docs/registered-exemptions.md` contain DEBT-001 (at minimum) in the formats their preambles prescribe; every registered item is evidenced by a linked log/audit artifact; no item duplicates a §9-carried finding.
- [x] Owner-doc update: the registers themselves are the owner docs and are updated in this phase; `docs/age-guides/doc-organization.md` requires no change — registry content, not structure, changed. State recorded as "No owner-doc update beyond the registers themselves".
- [x] `docs/logs/2026/12-26.md` gains an entry covering the registry population and the ISS-0037 exit decision.

## Phase 2 — Promote Path-Abbreviation Pattern To Lesson (ISS-0039)

Targets: `docs/lessons/04-doc-paths-are-written-in-full.md`, `docs/lessons/README.md`, `docs/skills/common/`, `docs/issues/ISS-0039-path-abbreviation-recurrence.md`
Skill: `none`

- [x] Add: `docs/lessons/04-doc-paths-are-written-in-full.md` per `docs/age-guides/lesson-writing.md` — detailed register (the wrong judgment is instructive: writers abbreviate long corpus paths with `.../` for readability, which looks plausible because prose tolerates ellipses). Sections: Problem Context (doc-authoring sessions citing repo paths, 12-21→12-22), Initial Judgment (ellipsis-abbreviated path is fine in prose), Why It Looked Plausible (human prose convention), Why It Was Wrong (`tools/check-doc-references.mjs` resolves backtick paths literally; `.../` matches no file, so the guard fails per occurrence), Decisive Evidence (`docs/logs/2026/12-22-moonbit-guide.md` Repeat entry — 5+ failures; `docs/audits/2026/2026-12-22-moonbit-guide-audit.md` round 1 major 4, round 2 P2 ③, round 3 minor list), Correct Decision Rule (any path written in a checked doc is written in full from repo root; abbreviations live outside docs or in prose that is not a backtick path), Preventive Checklist (grep the draft for `` `.../ `` and `…/` before finishing a doc-bearing slice; run `node tools/check-doc-references.mjs` before declaring a doc slice done; name the promotion trigger — guard-side detection is ISS-0031's surface).
- [x] Add: index row `04` in `docs/lessons/README.md` with link, one-line rule statement, date 2026-12-26.
- [x] Decision: promotion-ladder assessment for a reusable prompt in `docs/skills/common/`. Assessment basis per `docs/age-guides/lesson-writing.md`: the rule is a mechanical authoring/inspection discipline already enforced by an existing gate (`check-doc-references`), not a reusable multi-step work method; a prompt would restate what the lesson plus the guard already carry. Record the Decision in the lesson's Preventive Checklist and in `docs/logs/2026/12-26.md`: no `docs/skills/common/` prompt is added at this rung; the next rung (check script) is owned by ISS-0031's guard-side detection. Alternatives rejected: writing a doc-writing prompt (duplicates the lesson + existing gate with no new method); skipping the assessment (Hard Rule 9 requires the chain to be evaluated, not assumed). Residual risk: if `.../` abbreviations recur after ISS-0031's detection lands, the recurrence itself re-triggers the ladder from the lesson.
- [x] Fix: flip `docs/issues/ISS-0039-path-abbreviation-recurrence.md` status to `exited` per `docs/age-guides/issue-writing.md`, recording that the lesson+rung-assessment part is exited here and the guard-detection part remains carried by ISS-0031 (reference, not duplicate).

Exit Criteria:

- [x] `docs/lessons/04-…` exists with the full detailed register per `docs/age-guides/lesson-writing.md` — sections 1–7 as itemized in the Phase 2 Add item plus `## Related Files / Docs` (written as a short links list; no merge note needed since the section carries content here) — evidence-linked, rule stated as a check; `docs/lessons/README.md` indexes it; no guard or `tools/` file changed in this phase.
- [x] Owner-doc update: `docs/lessons/README.md` is the owner index and is updated; `docs/skills/README.md` requires no change because no skill is added — "No owner-doc update beyond the lesson index".
- [x] `docs/logs/2026/12-26.md` gains the promotion-ladder Decision entry (lesson written, prompt rung rejected with rationale, check rung delegated to ISS-0031) and the ISS-0039 exit decision.

## Phase 3 — S-08 Residue: Empty Directory And Receipt-Actor Observation

Targets: `docs/plans/onboarding/`, `docs/logs/2026/12-26.md`
Skill: `none`

- [x] Proof: re-verify `docs/plans/onboarding/` is empty at execution time (`ls -A docs/plans/onboarding/` returns zero entries, no hidden files). If any file appeared since the audit snapshot, the removal is adjudicated against that file instead — do not delete non-empty content.
- [x] Fix: remove the empty directory `docs/plans/onboarding/` (allowed by the created-only-when-content rule in `docs/age-guides/doc-organization.md`; `docs/plans/README.md` is checked for an onboarding reference first and, if referenced, that one line is updated in the same step).
- [x] Decision: receipt-actor logical-names adjudication (record-only). The observation: all receipt actors in `docs/plans/` are logical session names declared inside each plan; `AGENTS.md` Hard Rule 4 already states ids are portable evidence, not authentication, and `tools/plan-status.mjs --check` verifies pairing/declared independence, not identity. Adjudication: this is the designed behavior — record-only, no tooling or guide change in this plan; any identity-authentication upgrade would be a new issue with its own carrier. Alternatives rejected: switching to authenticated identity now (out of scope, protected-area tooling change); leaving it wholly unrecorded (the audit found it; silence would repeat the S-05 pattern of findings re-litigated without a written adjudication). Residual risk: logical names could be spoofed by a misbehaving session; accepted because the workflow's verification is real-command-based, not identity-based.
- [x] Follow-up: if a future audit rejects the record-only adjudication of receipt actors, the reopening event is the next docs deep audit raising the actor-identity point again; promotion trigger is a named `docs/issues/` record at that discovery, not an unprompted tooling change.

Exit Criteria:

- [x] `docs/plans/onboarding/` no longer exists and `docs/plans/` contains no dangling reference to it.
- [x] Owner-doc update: no owner doc describes the onboarding plans directory after removal — "No owner-doc update required"; the adjudications live in `docs/logs/2026/12-26.md`.
- [x] `docs/logs/2026/12-26.md` gains the S-08 entry: directory removal evidence and the receipt-actor adjudication with rationale.

## Execution

- Executor: exec-s02

## Draft Review Record
- dispatch review #review-20261226-2026-12-26-1620-records-hygiene-plan-1-c1224da0 to review-s02
- 2026-12-26：iteration 2，共识 pass #review-20261226-2026-12-26-1620-records-hygiene-plan-1-c1224da0
  - iteration 1 blocking finding resolved: DEBT-001 re-scoped to U+03A3-flagged marks outside the 5 likely-garbled candidates; the 5 candidate files are explicitly referenced to ISS-0040 / the 1600 guards plan Phase 5 (one fact, one fix surface), the rejected alternative is recorded in the scope Decision, and the executor re-checks the guards plan's live candidate list before writing rows.
  - Detail (audit-s02, 2026-12-26): every acceptance item re-verified live by the closure auditor; guards run refs=0 / timeliness=0 / garbled --blocking=0 (281 docs, 22 heuristic candidates, 0 likely-garbled, 5 recorded-allowlist false positives owned by the 1600 guards plan); only residual is a P3 nit — duplicated word "the" in Goals line 25 ("the the U+03A3 mark false-positive class"), cosmetic, no carrier required.
  - Phase 2 exit criterion now requires the full detailed register including `## Related Files / Docs` per docs/age-guides/lesson-writing.md.
  - Anchors verified live and unchanged: registers preamble-only, lessons end at 03, docs/plans/onboarding/ empty, ISS-0037/ISS-0039 still open, sibling plans 1600/1610 still draft.

## Verification

- pass age-docs 20261226-1620-p1-refs exit=0
- pass age-docs 20261226-1620-p1-timeliness exit=0
- fail age-docs 20261226-1620-p1-garbled exit=1
- pass plan-check 20261226-1620-p3-planstatus exit=0

Run detail (recorded 2026-12-26, exec-s02):

- `20261226-1620-p1-refs` = `node tools/check-doc-references.mjs` after Phases 1-3 (160 active docs, 0 dangling).
- `20261226-1620-p1-timeliness` = `node tools/check-doc-timeliness.mjs` after Phases 1-3 (64 docs, no findings).
- `20261226-1620-p1-garbled` = `node tools/check-docs-garbled.mjs --blocking` after Phases 1-3; exit=1 is the expected red per plan Infrastructure: the 5 pre-existing likely-garbled candidates owned by ISS-0040 / `2026-12-26-1600-age-tools-guards-plan.md` Phase 5, whose set is unchanged by this plan. DEBT-001/DEBT-002 register the out-of-candidate heuristic marks instead. Mid-run correction: an earlier garbled run (exit=1, 9 candidates) showed my own Phase 1 edits had pushed `docs/debt-register.md`, `docs/registered-exemptions.md`, `docs/issues/ISS-0037-*.md`, `docs/logs/2026/12-26.md` over the score>=6 likely-garbled threshold by repeating the sigma glyph; fixed in the same change by code-point form (`U+03A3`/`U+00E9`), re-run restored the original 5-candidate set with all four files back to `needs-review`.
- `20261226-1620-p3-planstatus` = `node tools/plan-status.mjs --check docs/plans/standalone/2026-12-26-1620-records-hygiene-plan.md`: receipt integrity PASS; outstanding items are closure/auditor-only (closure acceptance, verify-key latest pass, executor identity surface), not execution defects.

## Closure
- dispatch audit #audit-20261226-2026-12-26-1620-records-hygiene-pla-1-0db81005 to audit-s02
- accepted #audit-20261226-2026-12-26-1620-records-hygiene-pla-1-0db81005 independent closure audit PASS: DEBT-001/DEBT-002 re-scoped exactly to out-of-candidate U+03A3/U+00E9 marks with candidates referenced to ISS-0040/guards Phase 5; exemption rows match AGENTS.md wording; lesson 04 carries the full 8-section register + README index + promotion-ladder Decision; docs/plans/onboarding/ removed with no dangling references; receipt-actor record-only adjudication in 12-26 log; ISS-0037/ISS-0039 exited with honest partial-exit rationales; plan de-glyphing is wording-only (no semantic change) and the garbled gate exits 0 (5 adjudicated allowlist false positives); refs/timeliness/garbled --blocking all exit 0; log-history diffs on 12-21/22/23 attributable only to the audits-relocation plan and the 1520 correction note, none to this plan

## Deferred But Adjudicated

### Guard-side `.../` abbreviation detection

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: the detection belongs to `tools/check-doc-references.mjs` / `tools/check-docs-garbled.mjs`, owned by the guards plan and ISS-0031; this plan's lesson already names the promotion trigger.
- Successor Required: `no`

### Garbled-guard U+03A3 whitelisting or blocking change

- Classification: `out-of-scope improvement`
- Why Not Blocking Closure: guard wiring changes are owned by `docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md`; DEBT-001 registration makes the known red inherited in the meantime.
- Successor Required: `no`

### Receipt-actor identity authentication

- Classification: `watch-only residual`
- Why Not Blocking Closure: record-only adjudication in Phase 3; the designed evidence model (declared ids, real-command verification) holds today.
- Successor Required: `no` — reopening event: a future docs deep audit re-raises actor-identity; then a `docs/issues/` record is minted at discovery.
