# nop/nop-moonbit

AGE-governed MoonBit development workspace.

- AI development guide: `docs/architecture/moonbit-dev-guide.md`
- MoonBit research notes: `docs/references/moonbit-research.md`
- Project roadmap: `docs/roadmaps/moonbit-foundation-roadmap.md`

## Quick start

```bash
export PATH="$HOME/.moon/bin:$PATH"
moon check --deny-warn
moon build
moon test
moon run cmd/main
```

## Layout

```
moon.mod            module manifest
moon.pkg            root package
src/lib/            reusable library package (+ blackbox/whitebox tests)
cmd/main/           executable package
examples/           verified guide examples
docs/               AGE workflow, research and the MoonBit dev guide
```
