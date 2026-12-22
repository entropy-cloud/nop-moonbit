# Registry dependency example

This directory is a **nested MoonBit module** (`moon.mod` here, separate from the root
module) that demonstrates a real mooncakes.io dependency.

```bash
cd examples/registry
moon update          # fetch the registry index and dependencies into .mooncakes/
moon test            # runs registry.mbt
```

The dependency is declared in `moon.mod` by `moon add moonbitlang/x@0.5.10`; never
hand-edit the version. `.mooncakes/` is git-ignored.
