# nop-graphql-exec

`entropy-cloud/nop-graphql-exec` 是 nop 平台 MoonBit 移植的 GraphQL 执行 kernel module：操作文档最小 parser、schema 校验器（带点分路径错误）、resolver 显式注册表（duplicate-reject）与 resolver 驱动的执行循环（mutation 事务粒度 = 每操作文档一次 `with_transaction`）。

## 职责

- 查询文档 parser（`parse_query_doc`）：`query`/`mutation` 心形（字段/参数/子选择集），复用 `entropy-cloud/nop-graphql-schema` 导出的 `lex`；fragment/变量/别名/操作名/负数与列表字面量 → `DocErr` 显式拒绝。
- schema 校验器（`validate`）：GDocument（SDL AST）+ QOperation → `VOperation`；规则 = 字段存在 / argument 名与必填匹配 / 字面量类型匹配（Int→Float 协变）/ 对象类型必须带选择集 / 叶子不得带选择集；错误带点分路径（如 `user.notes.title`）。
- resolver 注册表（`ResolverRegistry`）：`"<Type>.<field>"` 字符串键 register/lookup + duplicate-reject（重复注册 → Err，不静默覆盖）；`check_root_resolvers` 在执行前 fail-closed 反查根字段（子对象字段投影豁免）。
- executor（`execute_query` / `execute_mutation_tx`）：校验 → 注册表优先求值（miss 时 VMap 投影 / fail-closed 报错）→ 装配 `Value` 树；字段级错误进响应 `errors` 数组（带 path）、数据位 `VNull`；非空声明字段取到 VNull → 同路径非空违规；mutation 文档内全部根字段同一事务，任一根字段错误 → 整文档回滚。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-graphql-exec`），单包 8 文件：

- `querydoc.mbt`：请求文档 parser（`OpKind`/`QVal`/`QDirective`/`QVarDef`/`QFragment`/`QField`/`QOperation`/`DocOutcome`）。
- `doclex.mbt`：请求文档 lexer（schema lexer 超集：`$var`/`@`/`...`/`!` token）。
- `errors.mbt`：错误码常量面（上游实名锚，见头注）。
- `request.mbt`：请求信封解析（`GqlRequest`/`RequestOutcome`/`parse_request`/`line_col`）。
- `pointer.mbt`：RFC 6901 JSON pointer 子集遍历（`value_pointer`，出口 `Value` 树断言面）。
- `validate.mbt`：schema 校验器（`VField`/`VOperation`/`ValError`）。
- `registry.mbt`：resolver 显式注册表与 `ResolverFn` 契约。
- `exec.mbt`：执行循环（`GqlError`/`GqlResponse`/`execute_query`/`execute_mutation_tx`/`check_root_resolvers`）。

依赖：`entropy-cloud/nop-core`（`value` 子包统一 `Value`/`Dec`，import 别名 `@vae`）、`entropy-cloud/nop-graphql-schema`（SDL 子集，别名 `@gql`）、`moonbit-community/postgres`（仅 `pgpool` 子包，别名 `@pgpool`）、`moonbitlang/async`（仅供 wbtest async test 块，`for "wbtest"` 声明）。不依赖 `nop-eql`（EQL/SqlDesc 面属应用级 resolver，见 module map §2 注）。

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

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树（native+wasm 目标本 module）
cd modules/nop-graphql-exec && moon test --target all  # 成员级
```

包内白盒测试（`src/*_wbtest.mbt`）共 25 块：gql_exec_wbtest 7（parser/拒绝面/校验器×2/registry×2/root 反查，变量/别名/fragment 面已按 WI2 翻转）+ request_compat_wbtest 18（WI2 契约证据向量，8 语义族覆盖 + graphql:Query json-pointer case-shape 端到端向量）。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。

## WI2 请求语义契约（api WI2 增量）

上游锚（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）：`GraphQLRequestBean.java:22-24`、`GraphQLEngine.java:264-297/:455`、`GraphQLDocumentParser.java:748-757/:728-736`、`GraphQLDocument.java:81-101`、`GraphQLSelectionResolver.java:69-84/:119-147/:320/:522`、`GraphQLArgumentValidator.java:29-110`、`GraphQLExecutor.java:385-440`、`GraphQLConstants.java:80/:132-133`、`SelectionBeanBuilder.java:121-134`、`GraphQLResponseBean.java:38/:58`、`GraphQLErrorBean.java:23`、`ApiConstants.java:289`。

- **请求信封**（`request.mbt`）：`parse_request(schema, GqlRequest)`；单 operation 文档强制 `ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE`（上游单-op 语义钉定，spec 多 operation 选择器不实现、无 defer 载体）；operationName 未知 → `ERR_GRAPHQL_UNKNOWN_OPERATION`。
- **querydoc 扩展**（评审 F3 翻转，additive）：变量定义（`$x: T = default`）与变量引用求值（请求 variables 优先 → 定义默认值 → 未提供）、别名（响应键 = alias or name）、命名 fragment（展开 + `ERR_GRAPHQL_FRAGMENT_CYCLE` 防护 + 链深/嵌套深 ≤ `DEFAULT_MAX_DEPTH`=7，上游 `CFG_GRAPHQL_QUERY_MAX_DEPTH` 缺省 7）、doc 级校验 `ERR_GRAPHQL_UNKNOWN_FRAGMENT/UNKNOWN_VAR/UNKNOWN_DIRECTIVE`。WI16 的变量/别名/操作名/fragment 显式拒翻转为支持——显式保留的拒绝面：inline fragment（`ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT`）、负数字面量、列表字面量、块字符串。
- **指令消费投影**：`@skip(if)`/`@include(if)`/`@Exclude`（SelectionBeanBuilder 语义，`if` 布尔投影缺省 true）→ 被排除字段不进求值面（字段包含性可观察）。
- **执行面**：mutation 顶层串行链（`eval_fields_serial`，完成序 = 文档序，`Fetcher` 会话边界离线可构造）；query 并行发起声明不变（`eval_fields` 无完成序记录）。`Fetcher = async ("Type.field", args) -> Result[FVal|FMiss, String]` 为 registry+client 的函数化投影。
- **参数强制**：非空缺失/未提供变量/null-on-non-null → `ERR_GRAPHQL_FIELD_NULL_ARG`；mandatory 空串 → `ERR_GRAPHQL_FIELD_EMPTY_ARG`；错误带点分路径。
- **响应信封**：`GqlResponse.extensions` 承载 `nop-status`/`nop-error-code`（错误时 status=500、code 取首个带码错误否则 `ERR_GRAPHQL_EXEC`）；`GqlError` 增 `code` + `locations`（1-based line/col，`line_col` 源偏移投影；求值期错误 locations 为空 = 声明边界）。
- **保真降级**：①fragment `on Type` 类型相容校验（上游 `isTypeCompatibleWithFragment`）不做——schema 不在 parse 期；②fragment 定义级指令 parse 期仅名单校验不投影语义；③operation 级指令与变量默认值为变量引用不在子集；④cycle 上游执行期 StackOverflow（resolve 期静默），本仓 parse 期响亮拒绝（增强，不弱化）；⑤`mandatory` 投影 = 非空声明、`empty` 投影 = 空字符串（上游 `isEmptyObject` 全谱归宿主 schema validator）。
