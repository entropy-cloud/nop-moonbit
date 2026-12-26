# Registered Exemptions

Existing (grandfathered) red items are exempt: they are registered below and
do not block delivery. Only NEW red items introduced by a change must be fixed
in the same change that introduces them.

Maintenance: register new red items here (with id, one-line description, date,
reason) instead of hiding them; do not re-fix registered debt unprompted.
What each item means lives in `docs/debt-register.md`.

| id | item | registered | reason |
| --- | --- | --- | --- |
| DEBT-001 | garbled-check Σ(U+03A3) heuristic false positive on files outside the 5 adjudicated candidates (see `docs/debt-register.md`) | 2026-12-26 | U+03A3 (capital sigma) is legitimate mathematical notation in log/plan records; guard-side whitelisting, if any, belongs to the guards plan / ISS-0031 |
| DEBT-002 | garbled-check U+00E9 (e-acute) needs-review mark in `docs/moonbit-guide/07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md` | 2026-12-26 | U+00E9 is part of the upstream generator name (gén, quoted without the glyph here) in ported-domain prose; same heuristic class as DEBT-001 |
