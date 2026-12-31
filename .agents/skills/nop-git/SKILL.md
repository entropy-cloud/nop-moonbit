---
name: nop-git
description: Daily git discipline for this repository. Use for all git operations — commits, branching, rebase, history search, merge conflicts, worktrees, sparse-checkout, partial clone, and related build/verification discipline. Load before running any git command.
---

# Git Discipline

## Committing

1. **Review what you actually staged** — `git diff --cached` before every commit. Never commit from assumption; the diff is the truth.
2. **Small, honest slices**: one accepted plan = one local delivery commit, issued by the coordinator via `tools/commit-plan.mjs` as specified in `docs/age-guides/roadmap-goal-execution.md`. A no-plan low-risk fix remains one coherent small commit. Never mix unrelated work; see **Shared files** below for the only legal handling.
3. **Message format**: conventional-commit style, imperative mood, first line ≤ 72 chars; scope carries the roadmap context when one exists. Body: what changed and why, then boundaries/limitations. When the change's verification suite ran green, append a `Verification:` line citing the real commands and exit codes from `docs/context/project-context.md` — future debugging relies on these known-good baselines. Never write a verification line for a run you did not execute.
4. **Never stage**: `.env`, secrets, keys, crash logs, generated data files, `_tmp/` content. Evidence lives in the plan directory or `docs/testing/`. When one of these was staged by accident, unstage it **and fix the root cause**: add the pattern to `.gitignore` (or move the file) in the same commit, so the next `git add .` cannot repeat the mistake.
5. Pre-commit hooks may run document checks — read their output; do not `--no-verify` past a failure without understanding it.

## Shared files

- A commit carries **only its declared delivery paths**. `tools/commit-plan.mjs` stages only the explicit paths given to it and rejects mixed ownership — there is no "admit and declare" path.
- If a commit sweeps in unrelated content (e.g. a shared `docs/logs/` append from another plan), isolate it into its own commit or hold the delivery. Never hand-split a shared file by editing it back to a previous state — that silently destroys another plan's hunks.
- A shared owner doc accumulating several plans' hunks is normal (one surface by design); what matters is that each commit's whole-file ownership is acceptable at audit time. If a shared file also contains unrelated human pending work, do not approve its whole-file ownership — isolate it explicitly or hold delivery.

## Branching And Worktrees

- Each active roadmap executes in its own dedicated worktree cut from its roadmap branch: `../worktrees/<repo>-<roadmap-slug>` (per-plan suffix under fast mode). One directory, one branch — never switch branches inside an existing directory; a new branch means a new worktree.
- **The main checkout stays untouched** by roadmap execution: it hosts `main` only, and carries shared-surface maintenance (roadmap ticks, `docs/logs/` appends) per `docs/age-guides/roadmap-goal-execution.md`. It must never sit on a temporary branch or detached HEAD.
- The `worktrees/` directory sits **next to** the repository, never inside it; it must never be committed.
- Worktree + branch share one lifecycle: split together, and when the roadmap (or plan, in fast mode) closes, `git worktree remove` the tree and `git branch -d` the branch — do not accumulate stale worktrees or orphan branches.
- Fast/parallel execution amends these rules; the authority is `docs/age-guides/parallel-roadmap-execution.md` — read it there, do not restate it here.

## Verification Before Commit

- **Narrow filters are not a green.** Running a single test case proves only what it named. Use narrow runs for the fast inner loop, then run the real suite gate (`docs/context/project-context.md`) before recording a passing verification line.
- **A run that selected zero tests is a failure**, not a pass — check the reported run count is > 0.
- **Never kill a suite you intend to cite.** A killed run's result is worthless and must be discarded, not explained away.
- A stale build cache can fake a failure: reproduce in isolation before declaring a defect.
- **Dirty worktrees with uncommitted deliverables are not reset material.** Auditors and reviewers re-running gates in a worktree that holds uncommitted plan deliverables must never run working-tree-destructive git commands (`git checkout -- .`, `git reset --hard`, `git clean`) — these silently destroy whole-plan delivery states that have no committed copy. Before any gate re-run in a dirty worktree, snapshot `git status --porcelain -uall` so the pre-run working-tree state is reconstructible; if a destructive command has already fired, stop and treat recovery as an incident (restore from captured diffs, then prove restoration byte-identical via the plan payload fixed point double-run — see lesson 10), never by re-deriving content from memory.
- Record the command and its real totals in the plan's `## Verification`; the commit body's `Verification:` line cites the same run.

## Rebase & History

1. Rebase local unpushed commits freely (`git rebase -i @{u}`) to clean up before sharing. Without an upstream, rebase against the merge-base: `git rebase -i $(git merge-base main HEAD)`. Sessions without an interactive editor drive `-i` non-interactively via the sequence editor — squash the last two commits: `GIT_SEQUENCE_EDITOR="sed -i '2s/^pick/squash/'" git rebase -i HEAD~2`.
2. **Never rewrite pushed/shared history** (`push --force`, `rebase` over shared commits) without an explicit human decision — and then prefer `--force-with-lease`.
3. Resolve conflicts on the branch that is being rebased/merged; understand both sides (`git log -p <file>`, `git blame`) before picking hunks — never resolve by "take mine".

## History Search Recipes

```bash
git log --oneline -- <path>            # what happened to a file
git log -S "<string>" --oneline        # when a string appeared/disappeared
git log -p --follow -- <file> | head   # inspect a file's evolution
git blame -L <a>,<b> -- <file>         # who/which commit owns these lines
git show <sha> --stat                  # what a commit touched
```

## Hygiene

- `git status` before and after any non-trivial operation; no orphan files left behind.
- Stash with a message (`git stash push -m "wip: <what>"`); drop stashes you cannot name the purpose of.
- If the repo feels wrong, `git fsck` + `git status` before any repair command; never run destructive repairs (`reset --hard`, `clean -fd`) without listing what would be lost first.

## Large Repos: Slim Worktrees (plain git facts)

1. `git worktree add` never duplicates the object store — each worktree only pays for its checkout. Minimize the *checkout*, not the repo.
2. Sparse recipe (order matters — `--no-checkout` first, then set the cone, then checkout):
   ```bash
   git worktree add --no-checkout ../worktrees/<repo>-<topic> -b <branch>
   cd ../worktrees/<repo>-<topic>
   git sparse-checkout init --cone
   git sparse-checkout set <dir-a> <dir-b>   # cone includes ancestor paths, so root files stay
   git checkout
   ```
   Sparse index (Git 2.32+) is on by default under cone mode; `index.sparse` stays unset.
3. Cone mode **silently tolerates nonexistent directory names** — it lists them but materializes nothing. Verify with `find . -type f | wc -l` or `du -sh` after checkout, not by the exit code of `sparse-checkout set`.
4. Partial clone (`--filter=blob:none`) works for fresh clones of a large repo when a worktree-per-task would otherwise pay full checkout cost. Two traps:
   - **Local-path clones silently ignore `--filter`** (and `file://` clones fail with "filtering not recognized by server") unless the *source* repo sets `uploadpack.allowFilter=true` (set → clone → unset). Hosted remotes generally support the filter already.
   - After a partial clone, always check the filter took: `git config remote.origin.partialclonefilter` must print `blob:none` (and `remote.origin.promisor` = `true`).
5. `git clone --filter=tree:0` (treeless) is browse/review-only — never build from it.
6. Git 2.52+ ships `git backfill` (experimental) to bulk-complete a partial clone after the fact; prefer it over accumulating one-off lazy fetches.
7. A fresh slim worktree is build-cold: warm/build per this repo's real toolchain (`docs/context/project-context.md`) before any build-gate claim.

## Cross-Repo Fixes (upstream/downstream)

When a defect found in a downstream repo roots in upstream code:

- Register the defect in the discovering repo's ledger with an explicit unlock condition ("upstream fix + repin + retest") — never silent.
- Fix in the **upstream repo**, in a dedicated worktree branch (`wt/<topic>`); never patch upstream code inside the downstream repo.
- The fix commit carries anchor tests — that is the evidence downstream consumes when repinning.
- Downstream repin = minimal known-good baseline + cherry-pick of the fix commit; never blindly follow upstream HEAD (it carries unrelated in-flight work).
- The fix must be **published on an upstream branch the downstream can fetch** — main, or your long-lived dev branch/fork when you lack main rights. Worktree-only state never rides along; worktree + branch go after publication/merge (one lifecycle, as above).
- Repin timing is downstream's own verification call; the published fix commit hash (later its merge hash) anchors the blocked entries' unlock condition — clear them one by one by retest.
