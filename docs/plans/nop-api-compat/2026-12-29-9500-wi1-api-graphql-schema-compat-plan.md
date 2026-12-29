---
status: active
mission: nop-api-compat
work-item: WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-9500-wi1-api-graphql-schema-compat-plan GraphQL schema 与 introspection 外部契约兼容

> Source: `docs/roadmaps/nop-api-compat-roadmap.md` WI1；Owner: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`
> Related: deps 全部已交付（first-batch WI9 nop-graphql-schema ✓ + WI16 nop-graphql-exec ✓ + service-runtime WI2 ✓ + parity WI1 ✓）；Deliverable：GraphQL schema/introspection 外部契约 + suite 证据。评审须对账已交付 modules/nop-graphql-schema（SDL 子集 lexer/parser）与 nop-graphql-exec（query/mutation parser）并锚上游 nop-graphql-core 实名文件。

## Current Baseline

- moon.work 64 members；first-batch WI9 ✓（GraphQL SDL 子集 lexer/parser）+WI16 ✓（通用 query/mutation parser/exec）；service-runtime WI2 ✓（BizModel 执行语义+operationName 体系）；runner driver 契约 graphql:Query 8 case（GraphQLToApiModel 语义层）。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：nop-graphql-core schema 构建/introspection（可见类型/字段/参数/枚举/非空/列表修饰、`__schema`/`__type` introspection 与配置门禁、schema 可见性裁剪、白名单外 schema 构造显式拒绝——union/interface/`input` 定义/自定义 scalar/directive 定义/显式 `schema{}` 根、builtin 类型边界——`__typename` 非 Nop 系统对象、`unknown-builtin-type`）。评审者逐文件实名锚定（见下表，上游实际为 `ReflectionBizModelBuilder`/`ObjMetaToGraphQLDefinition`/`BuiltinSchemaLoader`/`introspection.__*` 族，无 GraphQLSchemaBuilder 类）。

### 上游逐族实名锚定（评审探针，pin `5b0e96ca2489`，路径前缀 `nop-service-framework/nop-graphql/nop-graphql-core/src/main/java/io/nop/graphql/core/`）

| 语义族 | 上游实名锚点（逐文件） |
| --- | --- |
| schema 构建（biz/xmeta → schema） | `reflection/GraphQLBizModel.java`（365 行）、`reflection/ReflectionBizModelBuilder.java`（544 行）、`schema/meta/ObjMetaToGraphQLDefinition.java`（`toObjectDefinition(IObjMeta, objName, TypeRegistry)`，271 行）、`schema/TypeRegistry.java`（153 行）、`schema/GraphQLSchema.java`（100 行） |
| 内置/introspection schema 装载 | `schema/BuiltinSchemaLoader.java`（510 行）：L73-85 依次装载 `/nop/graphql/default.graphql`（introspection 开关条件装载 `introspection.graphql`）与 `base.graphql` + `CFG_GRAPHQL_BUILTIN_SCHEMA_PATHS`；L94 `GraphQLInterfaceValidator.INSTANCE.validate(schema)`；L116-137 `Query.__schema` fetcher 注册 + `__Schema` 上 `types/queryType/mutationType/subscriptionType/directives` fetcher；L313/350 `GraphQLSourcePrinter` 打印默认值 |
| introspection 类型面 | `schema/introspection/`：`__Schema.java`、`__Type.java`、`__Field.java`、`__InputValue.java`、`__EnumValue.java`、`__Directive.java`、`__DirectiveLocation.java`、`__TypeKind.java`、`__QueryIntrospectionMeta.java`；资源 `_vfs/nop/graphql/introspection.graphql` |
| introspection 配置门禁 | `GraphQLConfigs.java` L52 `CFG_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED`（`nop.graphql.schema.introspection-enabled`）；消费点：`engine/GraphQLEngine.java` L252（init 装载日志）、L366-371（`__` 前缀 operation：关→`ERR_GRAPHQL_INTROSPECTION_NOT_ENABLED`=`nop.err.graphql.introspection-not-enabled`（GraphQLErrors.java:293），开但未知→`ERR_GRAPHQL_UNKNOWN_BUILTIN_TYPE`=`nop.err.graphql.unknown-builtin-type`（GraphQLErrors.java:296，`不支持的系统对象类型：{typeName}`））、L276（`isIntrospection` 判 `IntrospectionQuery` + 全 `__` 选择 → maxDepth 10） |
| builtin 类型边界 | `GraphQLConstants.java` L95 `PROP___TYPENAME="__typename"`；`engine/GraphQLSelectionResolver.java` L381-388：`__typename` 合成为 `String` 标量字段 + `FixedValueFetcher(typeDef.getName())`——不是 Nop 系统对象字段；`__` 前缀其余名走 GraphQLEngine L366-371 门禁分支（unknown-builtin-type） |
| 拒绝错误族 | `GraphQLErrors.java`：`ERR_GRAPHQL_UNSUPPORTED_AST`（L170 `nop.err.graphql.unsupported-ast`，消费点 `engine/GraphQLSelectionResolver.java` L216/L249）、`ERR_GRAPHQL_DUPLICATE_OBJ_DEF`（L193，消费点 `parse/GraphQLDocumentHelper.java` L39：非 extend 重复对象定义拒绝）、`ERR_GRAPHQL_UNDEFINED_TYPE`（BuiltinSchemaLoader L109/L173）、`ERR_GRAPHQL_SUB_TYPE_OF_UNION_MUST_BE_OBJ_TYPE`（L254，`ObjMetaToGraphQLDefinition` 消费） |

### DELIVERED vs DELTA 对账（评审实测 test-block 计数）

| 面 | 状态 | 证据 |
| --- | --- | --- |
| SDL 子集文法（type/enum/field/类型包装/默认值；白名单外顶层定义解析拒绝） | DELIVERED | `modules/nop-graphql-schema` 共 20 test block：`contract.mbt` 6 正例 + `errors.mbt` 8（含 union/interface/`schema{}`/directive/scalar/input/subscription 同路径顶层拒绝、`@`/`|` 词法面 IllegalToken、implements、description 块串）+ `roundtrip.mbt` 6；文法白名单声明源=`docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md` §4（§2.2/§2.3 对应） |
| query/mutation parser/exec 第一批 | DELIVERED | `modules/nop-graphql-exec` `gql_exec_wbtest.mbt` 7 test block（含 `validate.mbt` builtin scalar 面）；resolver 固定 `@pgpool.GenericClient` |
| service-runtime WI2 wire 面 | DELIVERED | `modules/nop-biz/src/bizsem/bizsem.mbt` + `bizsem_wbtest.mbt`（BizModel 执行语义 + `{bizObj}__{action}` operationName 体系） |
| **residue = 本 WI DELTA** | DELTA | ① BizModel/xmeta → 可见 schema 构建投影（类型/字段/参数/枚举/非空/列表修饰）；② `__schema`/`__type` 响应投影 + introspection 配置门禁；③ schema 可见性裁剪（上游无独立 trim 面——BuiltinSchemaLoader 的 introspection 条件装载即上游可见性控制；MoonBit 侧裁剪按 09 文档排除清单投影，逐分支登记）；④ 拒绝分族登记（见下）；⑤ builtin 类型边界（`__typename` 合成面、unknown `__` 前缀）。lexer/parser 既有面零重做 |

### 白名单外 schema 构造拒绝分族枚举（lesson-15 逐分支，不写全称句）

| 构造 | 分支裁决 |
| --- | --- |
| `union` 顶层定义 | 已 DELIVERED：`errors.mbt` 顶层非 type/enum 定义 → `UnexpectedToken`（8 排除例之一） |
| `interface` 顶层定义 | 同上同路径 DELIVERED；`implements` 关键字同例拒绝 |
| `input` 定义 | 同上同路径 DELIVERED |
| 自定义 scalar 定义 | 同上同路径 DELIVERED |
| 自定义 directive 定义 | 同上同路径 DELIVERED（`@` 词法面 `IllegalToken`） |
| 显式 `schema{}` 根 | 同上同路径 DELIVERED |
| `subscription` 操作 | 同路径 DELIVERED（按 09 文档同路径覆盖登记，无独立用例） |
| 未知 `__` 前缀 builtin 引用 | **DELTA**：投影 `nop.err.graphql.unknown-builtin-type`（gate 开）/ `nop.err.graphql.introspection-not-enabled`（gate 关） |
| `__typename` 选择 | **DELTA**：合成 `String` 常量面（返回所属类型名），不注册为 Nop 系统对象字段 |
| 重复对象定义（非 extend） | **DELTA**：投影 `nop.err.graphql.duplicate-obj-def` 分族语义 |
| union subtype 非对象类型 | **DELTA**：`ObjMetaToGraphQLDefinition` 族校验语义登记（投影或排除声明，执行期裁决随 WI2） |

### 落位模块裁决

- **扩展 `modules/nop-graphql-schema`**：schema 模型/构建投影、introspection 响应投影、配置门禁、可见性裁剪、拒绝分族登记全部落该包——它已持有 SDL AST/printer/contract 契约面，schema 面与文法面同包闭合。
- `modules/nop-graphql-exec` 本 WI **不改动**：请求解析/校验/执行是 api WI2 的面（roadmap WI1 Deliverable 写「`nop-graphql-exec` 扩展」系承接性表述——introspection 响应进入请求执行路径的接线随 WI2 落位，本 WI 只交付 schema 面投影函数与契约测试向量；此处为对 roadmap Deliverable 的显式偏差裁决）。

### 证据形态对齐（suite graphql:Query 8 case 实读）

8 个 `nop-compat/suite/cases/graphql/Query/*/case.json` 全为 `json-pointer-equals`/`http-status`/`array-length`/`exists`/`absent` 形状断言（无逐字段快照）：`introspection-authed`（`/body/data/__schema/queryType/name == "Query"`）、`introspection-auth-gate`（anonymous 401 + `data:null` + `extensions/nop-error-code=nop.err.auth.not-authorized` + `nop-status=401` + `nop-msg` exists）、`orm-user-type-introspection`（`/body/data/__type/name == "NopAuthUser"`）、`orm-user-findpage`/`find-page-selection`/`xbiz-active-findpage`（`data.{obj}__{action}.total/items` 投影）、`undefined-field-error`（`nop.err.graphql.undefined-field` + `errors` 长度 1）、`undefined-field-arg-error`（`nop.err.graphql.undefined-field-arg`）。本 WI 证据向量沿用该形状：`__schema`/`__type` 投影、gate 401/error-code 分支、rejection 分族向量（形状断言 + extensions 错误码），不发明新断言类型。

## Goals

- 增量落位（评审对账后定 DELTA——lexer/parser 既有面零重做）：
  - schema 构建契约投影：从 BizModel/xmeta 投影面（wire service-runtime WI2 + model 面）构建可见 schema（类型/字段/参数/枚举/非空/列表修饰）。
  - introspection 面：`__schema`/`__type` 响应投影 + 配置门禁。
  - schema 可见性裁剪；白名单外构造显式拒绝（fail-closed 分族登记）；builtin 类型边界。
  - 证据：契约测试向量（8 个 graphql:Query case 契约形对齐+扩展向量）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- GraphQL 请求解析/校验/执行语义（api WI2）；鉴权/订阅（api WI3）；传输层（宿主）。
- request 执行路径接线（introspection 响应进入 `/graphql` 请求管线的挂接随 api WI2）；union/interface subtype 校验的执行期语义扩展（本 WI 只做登记/排除声明）。
- 上游 schema dump（`nop.graphql.dump-schema-enabled`）、subscription/maker-checker/page-size 等其余 `GraphQLConfigs` 配置面（随其归属 WI）。

## Task Route

- Type: `implementation`（GraphQL schema/introspection 契约）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-graphql-schema && moon test --target all` |
| `moon-info` | `cd modules/nop-graphql-schema && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-api-compat/2026-12-29-9500-wi1-api-graphql-schema-compat-plan.md` |

## Phase 1 — schema/introspection 契约 + 证据 + 全树验证

Targets: `modules/nop-graphql-schema`, owner doc 状态同步, 本计划

- [x] Add: schema 构建/introspection/裁剪/拒绝面投影 + 证据测试族 + README/INV 更新。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-napi1-1-1 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass moon-check-all exec-napi1-1-2 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass moon-fmt exec-napi1-1-3 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass moon-test-all exec-napi1-1-4 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass moon-test-member exec-napi1-1-5 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass moon-info exec-napi1-1-6 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass age-docs exec-napi1-1-7 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass plan-check exec-napi1-1-8 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass check-plan-receipt-format exec-napi1-1-9 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass check-test-counts exec-napi1-1-10 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e
- pass check-log-order exec-napi1-1-11 exit=0 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e

RAW 尾行（`moon test --target all`，对基线 2305/2266=2262+4/2268/2310=2308+2 均匀 +14 = 子包 vectors 14 test 块，零回退零失败）：wasm `Total tests: 2319, passed: 2319, failed: 0.` · wasm-gc `Total tests: 2280, passed: 2276, failed: 0, unsupported: 4.` · js `Total tests: 2282, passed: 2282, failed: 0.` · native `Total tests: 2324, passed: 2322, failed: 0, unsupported: 2.`

- payload be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e base=13a696a38f8b483b25375000566cbd5bc862ee2f paths=["docs/logs/2026/12-29.md","docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md","docs/plans/nop-api-compat/2026-12-29-9500-wi1-api-graphql-schema-compat-plan.md","modules/nop-graphql-schema/README.mbt.md","modules/nop-graphql-schema/src/schema/build.mbt","modules/nop-graphql-schema/src/schema/introspect.mbt","modules/nop-graphql-schema/src/schema/model.mbt","modules/nop-graphql-schema/src/schema/moon.pkg","modules/nop-graphql-schema/src/schema/pointer.mbt","modules/nop-graphql-schema/src/schema/reject.mbt","modules/nop-graphql-schema/src/schema/trim.mbt","modules/nop-graphql-schema/src/schema/vectors.mbt"]

## Independence Record

- Plan author: lead · Plan review: napi1-plan-reviewer · Executor: napi1-executor · 复审: napi1-reverifier · Closure audit: napi1-closure-auditor（互异、冷启动；与 nmod5/nmod4/nmod3/nmod2/nmod1/neng5/neng4/nsr2/nsr1/ndb4/norm5/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-9500-wi1-api-graphql-schema-compat-plan-1-6139862a to napi1-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-9500-wi1-api-graphql-schema-compat-plan-1-6139862a
  - 冷启动评审实测：上游 pin `5b0e96ca2489` 祖先已验；逐族实名锚定（ReflectionBizModelBuilder/ObjMetaToGraphQLDefinition/BuiltinSchemaLoader/introspection `__*`/GraphQLConfigs 门禁/GraphQLSelectionResolver `__typename`）；DELIVERED 20+7 test block 实数；拒绝分族 lesson-15 逐分支枚举；落位裁决扩展 `modules/nop-graphql-schema`（exec 不动，偏差已声明）；证据形态对齐 8 个 graphql:Query case.json 实读；`<评审定模块>`/`9400` 占位已修复。verdict：pass。

## Execution

- Executor: napi1-executor

2026-12-29（napi1-executor，冷启动执行）：

- **落位**：新子包 `modules/nop-graphql-schema/src/schema/`（9 文件，闭裁决「扩展 nop-graphql-schema；nop-graphql-exec 本 WI 不动」逐字执行，lexer/parser 既有面零重做）：①`model.mbt`——可见 schema observable（`SchemaModel{objects,enums,query,mutation,subscription}` + `TypeKind` 八字面名 SCALAR/OBJECT/INTERFACE/UNION/ENUM/INPUT_OBJECT/LIST/NON_NULL，上游 `__TypeKind.java` 逐字）；②`build.mbt`——BizModel-ish fixture（镜像 WI2 bizsem `{bizObj}__{action}` operationName 面）→ schema 构建投影，`ObjMetaToGraphQLDefinition.toObjectDefinition` 语义逐支：未 published 跳过（L61-64）、复合点分名跳过（L66-68）、无类型面跳过（L70-73 ignore-field-without-type）、mandatory→NonNull / list→List 包装、操作投影根字段；拒绝分支 duplicate-obj-def（DocumentHelper L39 同路径）与 sub-type-of-union（L254：子类型非对象引用 → 拒绝，全对象引用 → union 定义排除声明，白名单外不产出）；③`introspect.mbt`——`__schema`/`__type` 响应投影（`__Schema` 五 fetcher 键 types/queryType/mutationType/subscriptionType/directives per BuiltinSchemaLoader L116-137；`__Type/__Field/__InputValue/__EnumValue` 面 + defaultValue 字面量形 L313/350 源打印语义）、CFG_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED 门禁（Engine L366-371 分支序：gate 关→`nop.err.graphql.introspection-not-enabled`，开但未知 `__` 名→`nop.err.graphql.unknown-builtin-type`，先 gate 后具名负例钉定）、深度守卫 `MAX_INTROSPECTION_DEPTH = 10`（Engine L276）、`__typename` 合成 FixedValueFetcher 常量面（Resolver L381-388 + GraphQLConstants L95——返回所属类型名，types 集合无 `__typename` 条目负例钉定，非 Nop 系统对象字段）；④`reject.mbt`——五错误字 literal 类型化面（GraphQLErrors L170/193/254/293/296 逐字）+ nop-status 400/500 面；⑤`trim.mbt`——可见性裁剪分支声明面（lesson-15 逐分支表：①published ②点分名 ③无类型面在 build 面承载、④gate 条件装载在 introspect 面承载、⑤本面只承载显式 `excluded_types`/`excluded_fields` 规则剔除，空规则恒等负例钉定，无发明执行强制）；⑥`pointer.mbt`——RFC 6901 最小子集 JSON pointer 遍历；⑦`vectors.mbt`——14 test 块契约证据向量（8 case 形：`introspection-authed` `/data/__schema/queryType/name=="Query"`、gate 关分支 `data:null + extensions/nop-error-code + nop-status 400 + nop-msg exists`（鉴权 gate 本体归 api WI3，此处配置门投影）、`__type/name=="NopAuthUser"` 形、unknown-builtin、`__typename` 边界、类型包装 `[T]`/`String!` ofType 链 + 默认值 `"10"`、enum `__EnumValue` 面 + TypeKind 八名全集、`__Schema` 五键 + mutation/subscription null——全部 json-pointer 形状断言，不发明新断言类型）。根包 20 test 块零触碰。
- **发布要件**：module README 包布局/契约来源/保真降级分歧表（lesson-15 逐分支定性：已投影 8 分支 + 排除声明 3 分支 + 投影缺省 1 分支 + 宿主 3 分支，无全称句）+ 测试计数（20+14）同步；`src/schema/pkg.generated.mbti` 经 `moon info` 再生幂等；owner doc 同步按 Deferred 裁决落 `docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md` §8（既有声明源补状态注记，network-and-protocols 无 GraphQL 章节不另立）。
- **门禁 RAW**：`moon check --deny-warn` / `--deny-warn --target all` / `moon fmt --check` exit 0；全树 `moon test --target all` exit 0——wasm **2319** / wasm-gc **2280（2276+4）** / js **2282** / native **2324（2322+2）** 对基线均匀 +14 零回退；`check-test-counts(2319,2280,2282,2324)` / 成员级四后端 / `moon info` 幂等 / age-docs 三检 / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 预期）/ `check-log-order` 全 exit 0。payload = `commit-plan --snapshot` 固定点（回执行豁免面）。Nop 侧/nop-graphql-exec/根包 20 块/其它 module 零触碰；moon.work 64 members 不动；未 commit（指令约束）。
- **偏差登记**：①`introspection-not-enabled` 消息模板 + `nop-status 400`（API_STATUS_BAD_REQUEST 绑定）与 unknown-builtin-type 缺省 500 按 GraphQLErrors define 实测逐字登记；②suite 8 case 中 `orm-user-findpage` 等执行期投影形不在本 WI 面（api WI2），证据向量仅覆盖 schema/introspection/gate/rejection 五族声明面；③Phase 2 复审不自签——归 napi1-reverifier。


- 2026-12-29：复审 pass #reverify-napi1-reverifier-1-e6deef4b（napi1-reverifier 冷启动独立，零编辑）：adjudication 5 faces 逐支对上游 pin 实测锚定（build 逐支对齐 ObjMetaToGraphQLDefinition L61-73——published skip/点分跳过/无类型面跳过/mandatory→TNonNull/list→TList/ops→Query 根；introspection 五 fetcher 键 types/queryType/mutationType/subscriptionType/directives 对 BuiltinSchemaLoader initSchemaFetcher+gate 分支序 Engine L366-371 逐字——off→INTROSPECTION_NOT_ENABLED/on+unknown→UNKNOWN_BUILTIN_TYPE/gate 先于具名解析负例钉定+depth 10=L276；裁剪 branch-declared 恒等负例无发明强制；拒绝族 5 literal 逐字实测（含中文模板「对象定义已存在:」等）+L293 API_STATUS_BAD_REQUEST→400 绑定正确其余缺省 500+__typename 合成 face（FixedValueFetcher(typeDef.getName())+Constants L95）+types 集无 __typename 负例）；lexer/parser 零触碰 git 实证+顶层拒绝交付保留；证据向量全 json-pointer 形无新断言类型；偏差①-④ sound；substance 抽查 pass（gate-off 响应形/unknown-builtin/duplicate-obj-def/__typename 负例/build 分支跳过 meta.lang·secret 被裁字段数==2）；门禁复跑全 exit 0（2319/2280=2276+4/2282/2324=2322+2 逐位、成员四后端、info 幂等、counts/log-order）；snapshot 逐字复现 payload=e6deef4bbb4567acc0e0c4843d64f3ba0ca928818d975f200f6da6698d747fa0 base=13a696a（声明集 12 paths 以计划 payload 行为准）
## Closure
- dispatch audit #audit-napi1-closure-auditor-1-be0e0d05 to napi1-closure-auditor
- accepted #audit-napi1-closure-auditor-1-be0e0d05: 2026-12-29 WI1 GraphQL schema 与 introspection 外部契约兼容 冷启动独立收口审计 pass（napi1-closure-auditor 冷启动零编辑，五方互异，HEAD 13a696a）：snapshot 声明 12 路径逐位复现 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e base=13a696a（与 coordinator 快照 bit-identical；e6deef4b 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行随之重锚=本编辑）；实质抽检全 pass（build.mbt 三跳过支 verbatim 位——unpublished L61-64/点分 L66-68/无类型 L70-73+mandatory→TNonNull/list→TList+duplicate-obj-def DocumentHelper L39+sub-type-of-union L254 含 union 排除声明；introspect gate 先于具名解析 off→introspection-not-enabled/on+unknown→unknown-builtin-type+depth 10=Engine L276；reject 五 literal 逐字含中文模板+nop_status 400 仅绑 IntrospectionNotEnabled 其余缺省 500=偏差①；__typename 合成 typename_fixed_value+types 集无 __typename 负例 vectors:5；lexer/parser 零触碰 git status 仅新子包+声明文档）；回执面 pass（11 pass 行语法/落位、复审回执 #reverify-napi1-reverifier-1-e6deef4b、Draft pair 6139862a canonical、Executor 行、Independence 五方+29 前缀互异、log WI1 节、plan-check exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(247 tasks)/scoped fmt(nop-graphql-schema)/age-docs 三检/check-log-order exit 0、nop-graphql-schema js 2282/2282（含 schema +14）。roadmap WI1 勾选 post-commit（payload 外）。 payload=be0e0d05986f0a1da72b2709df1501d1a0b7d0e0281f81f2f63230ed698cf54e ownership=whole-files



## Deferred But Adjudicated

（请求解析/执行 → api WI2；鉴权/订阅 → api WI3；传输层 → 宿主）

- Owner doc 注记：`docs/moonbit-guide/05-nop-platform/network-and-protocols.md` 无 GraphQL schema 专节（评审实测 grep 无 graphql 命中）；文法白名单/排除清单声明口径在 `docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md` §4（roadmap Cross-Cutting 已授权复用），本 WI 据此为支持子集声明源，network-and-protocols 仍为 roadmap WI1 owner。Phase 1 owner doc 同步仅在既有注记处补状态链接，不另立 GraphQL 章节。
- 工作项边界：本计划 = api WI1 单一工作项（2 phase、单结果面 `modules/nop-graphql-schema`），未摊薄 WI2/WI3 面；WI2 边界 = 请求解析/校验/执行/introspection 接线，WI3 边界 = 鉴权/订阅/事务。
