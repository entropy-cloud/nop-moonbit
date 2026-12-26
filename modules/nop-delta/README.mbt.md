# nop-delta

`entropy-cloud/nop-delta` 是 nop 平台 MoonBit 移植的 schema 感知 Delta 合并 module：在 `ModelTable`（`FieldDef`/`ActionDef`）模型上叠加 `DeltaLayer`，提供 `merge_delta`/`merge_with_report` 合并与 `check_write` 写入契约检查。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-delta`），单包 3 文件：

- `model.mbt`：`ModelTable`/`FieldDef`/`ActionDef` 模型与内置样例表。
- `delta.mbt`：`DeltaLayer` 构造（`make_layer`/`thin_override_layer` 等）与字段等价判定。
- `contract.mbt`：合并引擎（`merge_delta`/`merge_with_report`）、写入契约（`check_write`、`WriteError`）与动作报告面。

依赖：零 nop 依赖、零外部依赖（无任何 import），纯算法，四后端可用。

## 契约来源

- 原型 `examples/prototypes/delta_merge/`（INV/契约注释随文件逐字沿用）。
- module 定位与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 4；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-delta && moon test --target all  # 成员级四后端
```

包级 8 个 test 块（全在 `contract.mbt`），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
