# nop-eql

`entropy-cloud/nop-eql` 是 nop 平台 MoonBit 移植的 EQL 子集引擎 module：把 EQL 条件表达式编译为 SQL WHERE 片段，供查询模块（如 nop-timeseries-query）消费。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-eql`），单包 5 文件：

- `lexer.mbt`：EQL 词法分析（标识符/字符串/数字/操作符/括号 token 流）。
- `parser.mbt`：递归下降解析为 `Expr` AST。
- `ast.mbt`：`Expr`/`SqlDesc` 定义；值绑定面挂 `@vae.Value`（`entropy-cloud/nop-core/value`）。
- `sqlgen.mbt`：AST → SQL WHERE 片段生成（含参数占位与 `SqlDesc.values` 值收集）。
- `contract.mbt`：对内契约不变量（INV/W-1/W-2/W-4 + 错误与注入防护），含错误与边界断言。

依赖：`entropy-cloud/nop-core/value`（`@vae`）；JSON 序列化经 value 包传递依赖 `moonbitlang/core/json`，本包不直接使用。

## 迁移注记（首例跨模块抽取先例）

`Driver` trait/`DriverEvent`/`MockDriver`/`MockDriver::new`/`with_tx` 五面已迁出至 `modules/nop-dao`（WI1 nop-data-service，2026-12-29，评审裁决①形态=方案 b 所有权移转）。nop-dao 依赖 nop-eql 复用 `SqlDesc` 且模块依赖无环、trait 无 re-export → 委托 shim 结构不可行，**本 module pub face 移除为文档化破坏性变更**（module map §2 行 2 + §2 注登记）；两 W-3 契约测试随迁（事件序列逐字节等价断言）。

## 契约来源

- 原型 `examples/prototypes/eql_subset/`（INV/W-1..W-4 注释头随文件逐字沿用）。
- module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 2、§3；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-eql && moon test --target all    # 成员级四后端
```

包级 10 test 块（contract 7 + parser 3），四后端绿（迁出前 13：contract 9 + driver 1 + parser 3）。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
