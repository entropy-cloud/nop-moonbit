# entropy-cloud/nop-moonbit

Nop platform reference implementation on MoonBit + ecosystem seed.

AGE-governed MoonBit development workspace.

- AI development guide: `docs/architecture/moonbit-dev-guide.md`
- MoonBit research notes: `docs/references/moonbit-research.md`
- Roadmaps: `docs/roadmaps/README.md`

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
examples/prototypes/  first-batch promotion-source prototypes
examples/web/       web-framework samples incl. live-PostgreSQL integration tests
nop-compat/         cross-implementation compatibility suite (recorder/runner/suite)
docs/               AGE workflow, research and the MoonBit dev guide
```
