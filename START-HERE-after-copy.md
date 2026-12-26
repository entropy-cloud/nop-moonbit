# Start Here After Copy

> This repo is a working project, not a template checkout: no installer script
> is vendored here, and there is nothing to copy further. Set up the toolchain
> for the stack this project actually uses (MoonBit) with the commands below.

Do this before asking AI to implement features.

## Required Before First AI Coding

0. **Bootstrap the real toolchain first — earlier than everything below.** These docs
   treat verification as real (AGENTS.md rule 8): no success may be claimed while
   `project-context.md` still holds placeholders. Install the MoonBit toolchain
   (`curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash`, then
   `export PATH="$HOME/.moon/bin:$PATH"`) and get one green check
   (`moon check --deny-warn`) before recording commands in step 1. Skipping this
   leaves the project stuck at step 1 with no legitimate way to report anything green.

1. **Fill `docs/context/project-context.md`** — project identity, stack, and the REAL verification commands. As long as these are placeholders, no verification claim may be made (AGENTS.md Verification Baseline).
2. **Fill `docs/context/codebase-map.md`** — entry points and change routing.
3. **Adjust `docs/context/ai-autonomy-policy.md`** — autonomy levels and protected areas for your project.
4. **Read `docs/age-guides/doc-organization.md`** — the directory map, naming rules, and the normative/timeliness separation. Everything else assumes it.
5. **Initialise git, then wire the pre-commit hook** — `git init && git add -A && git config core.hooksPath .githooks` (fail-open: no Node → skipped). The `git init`/`git add` part is not optional bookkeeping: the doc guards (`check-docs-garbled`, `code-stats`) measure git-tracked files only and exit non-zero with a setup message until the tree is tracked.
6. **Prune the skills shelves** (`docs/skills/`) to what you will actually use, and customize the remaining prompts' Project Customization Layer sections.

## Recommended Next

- Follow `docs/age-guides/roadmap-goal-execution.md` for requirement → roadmap → host/agent execution → independent acceptance → one local delivery commit per plan. It also covers research/audit work and pending edits while an agent runs.
- Write the first roadmap under `docs/roadmaps/` (guide: `docs/age-guides/roadmap-authoring.md`) and create its `docs/plans/<slug>/` directory.
- Skim `docs/age-guides/change-handoff-checklist.md` — it encodes the historical audit findings this workflow is designed to prevent.

## On-Demand Directories

`docs/discussions/`, `docs/input/`, `docs/testing/`, `docs/references/`, `docs/retrospectives/`, `docs/examples/`, `docs/archive/` are NOT created up front. Create them when the first real content exists (rules in `doc-organization.md`). Empty shells are the historical root of "template does not match my project".
