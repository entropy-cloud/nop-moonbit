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

## nop-compat suite canonical pointer

The nop-compat suite canonical corpus lives in the `nop-entropy` repo, branch `feat/nop-compat-migration` @ `1bcb9c91f6ae7d9adf2d07ead91e11ff2968d41a` (WI25 delivery-gate F5 inventory-regen commit; earlier anchors: WI24 F-3 docs sync `687ec179fcbf…`, corpus carrier `d9323957…`) (digest `bbd87ae8…` locked). `nop-compat/suite/` in this repo is a fixed-version (v1.0.0) read-only mirror consumed by the MoonBit adapter; see `docs/architecture/nop-compat-suite.md` §2 and `nop-compat/README.md`.
