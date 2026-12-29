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

子包 `src/schema/`（包 id `entropy-cloud/nop-graphql-schema/schema`，nop-api-compat WI1）：

- `model.mbt`：可见 schema observable（对象/enum 类型 + Query/mutation/subscription 根）与 `__TypeKind` 八字面名面。
- `build.mbt`：BizModel-ish fixture → schema 构建投影（`ObjMetaToGraphQLDefinition.toObjectDefinition` 语义：published/点分名/无类型面过滤，mandatory→NonNull、list→List 包装，操作投影 `{bizObj}__{action}`）+ duplicate-obj-def / sub-type-of-union 拒绝分支。
- `introspect.mbt`：`__schema`/`__type` 响应投影（`__Schema/__Type/__Field/__InputValue/__EnumValue/__Directive` 形）+ `CFG_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED` 门禁（关→`introspection-not-enabled`，开但未知 `__` 名→`unknown-builtin-type`，分支序先 gate 后具名）+ 深度守卫 `MAX_INTROSPECTION_DEPTH = 10` + `__typename` 合成 FixedValueFetcher 常量面（非系统对象字段）。
- `reject.mbt`：五个上游 `GraphQLErrors` 错误字 literal 的类型化拒绝面。
- `trim.mbt`：可见性裁剪分支声明面（lesson-15 逐分支：published/点分名/无类型面/gate 条件装载在 build/introspect 面承载；本面只承载显式 excluded_types/excluded_fields 规则剔除，无发明执行强制）。
- `pointer.mbt`：RFC 6901 最小子集 JSON pointer 遍历（证据向量消费面）。
- `vectors.mbt`：契约证据向量（suite graphql:Query 8 case 形：`introspection-authed` `queryType/name`、gate 分支、`__type/name`、unknown-builtin、`__typename` 边界、类型包装链、enum 面、`__Schema` 五 fetcher 键 + 拒绝分族/门禁分支序/深度守卫/裁剪分支/默认值字面量）。

依赖：根包零依赖（仅 moonbitlang/core，无 I/O）；子包 import 根包 AST（类型包装面复用，lexer/parser 零重做）+ `moonbitlang/core/json`，无 I/O、无 mooncakes 依赖，四后端可用。

## 契约来源

- 原型 `examples/web/graphql_schema/`（已随 WI18 删除，源文件逐字并入本 module；W9 文法白名单注释逐字沿用）。
- 子包上游锚（pin `5b0e96ca2489`，nop-graphql-core）：`ObjMetaToGraphQLDefinition.toObjectDefinition`、`BuiltinSchemaLoader`（条件装载 + `__schema` fetcher 注册）、`schema/introspection/__*` 族、`GraphQLEngine`（introspection 门禁 + maxDepth 10）、`GraphQLSelectionResolver` `__typename` 合成、`GraphQLErrors` 错误字。
- module 定位与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 8；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。
- 文法白名单/排除清单声明源：`docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md` §4。

## 保真/降级分歧表（lesson-15 逐分支定性）

- 分支「已投影」：`__schema`/`__type`/`__typename`/五错误字/深度守卫 10/门禁分支序/duplicate-obj-def/sub-type-of-union —— 测试见 `src/schema/vectors.mbt` 14 test 块。
- 分支「排除声明」：union 定义不产出（子类型全为对象引用时校验通过但定义被排除，白名单外）；directives 恒 `[]`（自定义 directive 定义白名单外）；subscription 根恒 None（文法面同路径排除）。
- 分支「投影缺省」：未注册具名引用按 `SCALAR` kind 投影（build 面已过滤不可解析字段，命中即声明面缺口，README 登记）。
- 分支「宿主」：introspection 进入 `/graphql` 请求执行管线（api WI2）、鉴权 gate（api WI3）、union subtype 执行期裁决（api WI2）——本 WI 只交付 schema 面投影函数与契约向量。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树四后端
cd modules/nop-graphql-schema && moon test --target all  # 成员级四后端
```

根包 20 个 test 块（contract 6 + errors 8 + roundtrip 6）+ 子包 14 个 test 块（vectors.mbt），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
