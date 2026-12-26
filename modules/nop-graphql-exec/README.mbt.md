# nop-graphql-exec

`entropy-cloud/nop-graphql-exec` 是 nop 平台 MoonBit 移植的 GraphQL 执行 kernel module：操作文档最小 parser、schema 校验器（带点分路径错误）、resolver 显式注册表（duplicate-reject）与 resolver 驱动的执行循环（mutation 事务粒度 = 每操作文档一次 `with_transaction`）。

## 职责

- 查询文档 parser（`parse_query_doc`）：`query`/`mutation` 心形（字段/参数/子选择集），复用 `entropy-cloud/nop-graphql-schema` 导出的 `lex`；fragment/变量/别名/操作名/负数与列表字面量 → `DocErr` 显式拒绝。
- schema 校验器（`validate`）：GDocument（SDL AST）+ QOperation → `VOperation`；规则 = 字段存在 / argument 名与必填匹配 / 字面量类型匹配（Int→Float 协变）/ 对象类型必须带选择集 / 叶子不得带选择集；错误带点分路径（如 `user.notes.title`）。
- resolver 注册表（`ResolverRegistry`）：`"<Type>.<field>"` 字符串键 register/lookup + duplicate-reject（重复注册 → Err，不静默覆盖）；`check_root_resolvers` 在执行前 fail-closed 反查根字段（子对象字段投影豁免）。
- executor（`execute_query` / `execute_mutation_tx`）：校验 → 注册表优先求值（miss 时 VMap 投影 / fail-closed 报错）→ 装配 `Value` 树；字段级错误进响应 `errors` 数组（带 path）、数据位 `VNull`；非空声明字段取到 VNull → 同路径非空违规；mutation 文档内全部根字段同一事务，任一根字段错误 → 整文档回滚。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-graphql-exec`），单包 4 文件：

- `querydoc.mbt`：操作文档 parser（`OpKind`/`QField`/`QOperation`/`DocOutcome`）。
- `validate.mbt`：schema 校验器（`VField`/`VOperation`/`ValError`）。
- `registry.mbt`：resolver 显式注册表与 `ResolverFn` 契约。
- `exec.mbt`：执行循环（`GqlError`/`GqlResponse`/`execute_query`/`execute_mutation_tx`/`check_root_resolvers`）。

依赖：`entropy-cloud/nop-core`（`value` 子包统一 `Value`/`Dec`，import 别名 `@vae`）、`entropy-cloud/nop-graphql-schema`（SDL 子集，别名 `@gql`）、`moonbit-community/postgres`（仅 `pgpool` 子包，别名 `@pgpool`）。不依赖 `nop-eql`（EQL/SqlDesc 面属应用级 resolver，见 module map §2 注）。

## ResolverFn 契约

```
pub type ResolverFn = async (&@pgpool.GenericClient, Map[String, @gql.GValue]) -> Result[@vae.Value, String]
```

- 首参 = 当前 postgres 会话面：query = pool 会话面，mutation = 文档级统一 Transaction 面（每个操作文档一次 `with_transaction`，文档内全部根 mutation 字段同一事务）。
- 二参 = schema 校验后的具名参数包（含默认值回填）。
- 返回 `Result[Value, String]`：`Err` = 字段级错误，进响应 errors 数组。
- 装配时机 = 编译期宿主显式构造注册表并逐键 register（`"Type.field"` 键，duplicate-reject）。

## 后端矩阵

native + classic wasm（wasmrun/moonrun 宿主 socket/TLS）。wasm-gc/js 不编译本 module（`moon.pkg` `supported_targets = "native+wasm"` 上游声明）——`pgpool.GenericClient`/`Pool` I/O 链在这两个后端无编译面，见 `docs/moonbit-guide/08-web-frameworks/10-graphql-exec.md` 后端矩阵。

## 覆盖边界（live 面）

`ResolverFn` 会话面为 `pgpool.GenericClient` 对象类型，离线无法构造实例：executor 会话路径（`execute_query`/`execute_mutation_tx` 的真库求值）与本 module 的离线单测不覆盖，属示例级 live 面——由 `examples/web/graphql_exec` 的 3 个 live 测试（`NOP_PG_LIVE_TESTS=1` 门控，真库）承担。离线单测覆盖纯函数与错误路径面：parser 正/负例、校验器正/负例（含点分路径）、注册表 register/lookup/duplicate-reject、`check_root_resolvers` 反查（均为可离线构造面）。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树（native+wasm 目标本 module）
cd modules/nop-graphql-exec && moon test --target all  # 成员级
```

包内白盒测试（`src/*_wbtest.mbt`）：parser 1 + 校验器 1 + registry 1 + root 反查 1（原样/fixture 化迁移）+ 新增离线补强用例。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
