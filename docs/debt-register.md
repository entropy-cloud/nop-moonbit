# Debt Register

Known red items already present in this project. Each entry states what the
debt is and that it is inherited/deferred, so an agent reading it does not
treat it as a new defect. Registered items (see
`docs/registered-exemptions.md`) are exempt from fix-on-touch.

Add one section per item:

## DEBT-<n> — <one-line title>

What is red, why it is known debt, and the impact of leaving it.

## DEBT-001 — garbled-check Σ(U+03A3) heuristic false positive outside the 5 adjudicated candidates

What is red: `node tools/check-docs-garbled.mjs` heuristically flags the U+03A3 capital-sigma character as
`unexpected-letter` on files that use it as legitimate mathematical notation
(sigma-debit / sigma-credit totals in voucher/accounting records). The scope of this entry is only
U+03A3-flagged marks on files outside the 5 likely-garbled candidates, which are owned
by ISS-0040 / `docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md`
Phase 5 (`docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md`,
`docs/logs/2026/12-23-porting-difficulties.md`, and the three
`docs/moonbit-guide/07-porting-difficulties/` files). As of the 2026-12-26 survey
the out-of-scope U+03A3-flagged files are: `docs/analysis/2026-12-26-1400-docs-design-deep-audit.md`,
`docs/issues/ISS-0037-debt-register-empty.md`, `docs/logs/2026/12-26.md`,
`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md`,
and the nine 2026-12-23/24 `docs/plans/porting-difficulties/` plan files flagged
`needs-review`.

Why it is known debt: U+03A3 is legitimate mathematical semantics in those records,
evidenced by `docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md` m-6 and
the 12-23 / 12-26 log entries that each re-explain the mark. Guard-side
whitelisting, if any, belongs to the guards plan / ISS-0031 — this register
changes no guard.

Impact of leaving it: every session that hits the mark re-litigates and
re-explains the same red instead of inheriting a registered exemption. It is
inherited/deferred and exempt from fix-on-touch; do not "fix" these U+03A3 characters
and do not re-argue the heuristic unprompted.

## DEBT-002 — garbled-check U+00E9 (e-acute) needs-review mark in nop-app-erp domain inventory

What is red: `node tools/check-docs-garbled.mjs` flags the single U+00E9 e-acute character in
`docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md`
(line 121, the accented character inside the upstream generator name quoted there) as
`unexpected-letter`, placing the file in the `needs-review` candidate class.

Why it is known debt: U+00E9 is a legitimate character of the upstream tool name in
ported-domain prose, same heuristic false-positive class as DEBT-001 but a
different code point and file; the file is not among the 5 likely-garbled
candidates carried by ISS-0040.

Impact of leaving it: a future session reviewing garbled candidates re-explains
the mark instead of inheriting the exemption. Inherited/deferred; exempt from
fix-on-touch. Reclassification belongs to the guards plan's candidate
adjudication if it ever touches this file.
