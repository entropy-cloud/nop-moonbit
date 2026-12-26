# Doc Paths Are Written In Full

> Date: 2026-12-26
> Severity: recurring authoring defect (guard red, three separate sessions)

## Problem Context

Doc-authoring sessions cite repository paths inside checked documents — plans,
logs, audits, guides. Between 2026-12-21 and 2026-12-22, sessions writing the
MoonBit guide corpus repeatedly abbreviated long corpus paths with a leading
ellipsis (`.../docs/...` or `.../07-porting-difficulties/...`) for readability.

## Initial Judgment

"An ellipsis-abbreviated path is fine in prose: it points at an obvious corpus
location, reads shorter, and prose tolerates ellipses."

## Why It Looked Plausible

Human writing convention genuinely allows `.../` as a visual abbreviation, and
the sentence context made the target unambiguous to a human reader. Nothing in
the authoring flow at the time said paths are machine-resolved literals.

## Why It Was Wrong

`tools/check-doc-references.mjs` resolves backtick paths literally against the
repository. An abbreviation such as `` `.../docs/logs/2026/12-22-moonbit-guide.md` ``:

1. matches no file, so the guard reports the path as missing, once per occurrence;
2. turns a readability choice into a red verification gate;
3. recurs — every later writer who abbreviates re-breaks the same gate, which is
   why the same error pattern appeared in a log entry and three audit rounds
   before anyone promoted the rule.

## Decisive Evidence

- `docs/logs/2026/12-22-moonbit-guide.md` — Repeat entry documenting 5+
  `check-doc-references` failures caused by `.../`-abbreviated paths.
- `docs/audits/2026/2026-12-22-moonbit-guide-audit.md` — round 1 major item 4, round 2
  new P2 item ③, round 3 minor list, all naming the same abbreviation pattern.
- `docs/analysis/2026-12-26-1400-docs-design-deep-audit.md` §4.7 S-07 — the
  pattern recurred three times with no lesson and no check (carrier ISS-0039).

## Correct Decision Rule

Any path written inside a checked doc is written in full from the repository
root (`` `docs/logs/2026/12-22-moonbit-guide.md` ``, never `` `.../12-22-…` ``).
Abbreviations live outside documents, or in prose that is not a backtick path
the guard resolves.

## Preventive Checklist

- Grep the draft for `` `.../ `` and `…/` before finishing a doc-bearing slice;
  every hit is either expanded to the full path or un-ticked from backticks.
- Run `node tools/check-doc-references.mjs` before declaring a doc slice done;
  a green exit is the acceptance evidence.
- Promotion trigger: guard-side detection of `.../` abbreviations in
  `tools/check-doc-references.mjs` is owned by ISS-0031 /
  `docs/plans/standalone/2026-12-26-1600-age-tools-guards-plan.md` — reference,
  not duplicate, here.
- Promotion-ladder assessment (2026-12-26): **no `docs/skills/common/` prompt is
  added at this rung.** The rule is a mechanical authoring/inspection discipline
  already enforced by an existing gate (`check-doc-references`), not a reusable
  multi-step work method; a prompt would restate what this lesson plus the gate
  already carry. The next rung (check script) is likewise ISS-0031's surface.
  If `.../` abbreviations recur after ISS-0031's detection lands, the recurrence
  itself re-triggers the ladder from this lesson.

## Related Files / Docs

- `docs/logs/2026/12-22-moonbit-guide.md` — Repeat entry, first consolidated evidence.
- `docs/audits/2026/2026-12-22-moonbit-guide-audit.md` — audit rounds naming the pattern.
- `docs/analysis/2026-12-26-1400-docs-design-deep-audit.md` §4.7 S-07 — survey finding.
- `docs/issues/ISS-0039-path-abbreviation-recurrence.md` — carrier (exited here;
  guard-detection part carried by ISS-0031).
- `docs/age-guides/lesson-writing.md` — register format.
