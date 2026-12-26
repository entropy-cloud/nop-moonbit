# nop-graphql-schema

`entropy-cloud/nop-graphql-schema` 是 nop 平台 MoonBit 移植的 GraphQL SDL 子集 module：手写递归下降 lexer/parser 产生 enum AST，配 printer 回打与 `ParseError` 错误面；文法白名单/排除面按 W9 文档口径执行。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-graphql-schema`），单包 7 文件：

- `ast.mbt`：SDL AST（schema/type/field/argument 等节点）。
- `lexer.mbt`：手写 tokenizer（标点/名字/字符串/数字等 token 流）。
- `parser.mbt`：递归下降 parser，白名单文法 → AST，越界文法报 `ParseError`。
- `errors.mbt`：`ParseError` 及位置/消息面。
- `printer.mbt`：AST 回打为 SDL 文本。
- `contract.mbt`：白名单/排除契约检查与端到端解析用例。
- `roundtrip.mbt`：parse → print → parse 往返一致性测试。

依赖：零 nop 依赖、零外部依赖（无任何 import），仅 moonbitlang/core，无 I/O、无 mooncakes 依赖，四后端可用。

## 契约来源

- 原型 `examples/web/graphql_schema/`（已随 WI18 删除，源文件逐字并入本 module；W9 文法白名单注释逐字沿用）。
- module 定位与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 8；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树四后端
cd modules/nop-graphql-schema && moon test --target all  # 成员级四后端
```

包级 20 个 test 块（contract 6 + errors 8 + roundtrip 6），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
