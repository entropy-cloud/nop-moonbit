# nop-state-machine

`entropy-cloud/nop-state-machine` 是 nop 平台 MoonBit 移植的数据驱动状态机 module：StateTable 转移表 + 纯转移函数 + 谓词注册表 + 显式权限检查点，以 fin-voucher 凭证平衡为端到端样例。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-state-machine`），单包 2 文件：

- `state_table.mbt`：WI30 原型——业务状态机 + 凭证平衡（数据驱动 StateTable、`transition` 纯函数、谓词注册表、权限检查）。
- `contract.mbt`：WI30 契约验收测试（INV/WI30 注释逐字沿用，11 个 test 块）。

依赖：`entropy-cloud/nop-core/value`（别名 `@vae`，仅 value 面：`Dec`/`dec_compare`）；不依赖 error 子包。

## 契约来源

- 原型 `examples/prototypes/state_machine/`（2 文件内容逐字搬运，仅 import 改写）。
- module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 5、§3（`nop-core ◄── nop-state-machine`）；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                          # workspace 全树四后端
moon test -p entropy-cloud/nop-state-machine --target all       # 成员级四后端
```

包级 11 test 块，四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
