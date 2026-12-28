# Plan Payload Fixed-Point Prompt

Use this prompt whenever a session edits a plan file after execution started, or writes/renews execution/review receipt lines in a plan. It operationalizes lesson 10 (`docs/lessons/10-receipt-fixed-point-renewal-flow.md`), promoted after 5+ recurrences of receipt-drift (nop-engines-formats WI1/WI13/WI15/WI21/WI29 F-7② 形) plus the WI24 deviation-④ catch.

## Why

A receipt payload line carries a snapshot hash of the plan file and its delivered path set. Editing the plan after the hash is written breaks the fixed point — the hash lives inside the file it covers. Convergence without a fixed procedure produces drift loops.

## Procedure (converge-then-commit loop)

1. **Finish all content edits first.** Execution narrative, stage checkboxes, verification prose — everything outside the exempt receipt lines.
2. **Identify the exempt face.** `tools/commit-plan.mjs` snapshot exempts `- pass ...` / `- payload ...` lines and Closure `- dispatch audit ...` / `- accepted ...` lines. Receipt lines may only be written in these exempt locations.
3. **Compute the snapshot with the tool.** Use `tools/commit-plan.mjs --snapshot` output verbatim. Never hand-roll the hash (WI24 deviation-④: a hand-rolled hash used a different normalization and passed no real check).
4. **Write the hash into the exempt line only**, then re-run the snapshot: output must be identical (fixed point reached).
5. **Gate pair**: `node tools/plan-status.mjs --check <plan>` + `commit-plan` re-computation must both agree before declaring the receipt valid.
6. **Any post-hash edit outside the exempt face → restart from step 1.** Reviewers re-computing a snapshot apply the same exemption scope; on mismatch, first suspect out-of-exempt edits, then path-set deltas — not the hash algorithm.

## Inputs

- plan file path; delivered path set; tool availability (`tools/commit-plan.mjs`, `tools/plan-status.mjs`).

## Expected output

- receipt lines at the exempt locations whose snapshot is at fixed point, verified by the gate pair; no hand-computed hashes anywhere.
