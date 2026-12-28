# Nop 平台 MoonBit 移植：目标模块与包清单（模块地图 v2）

> 配套规范：[nop-moonbit-naming-and-packaging.md](nop-moonbit-naming-and-packaging.md)（命名 / 包管理 / 仓库 / 发布规则）、[nop-compatibility-scope.md](nop-compatibility-scope.md)（外部兼容范围）、[nop-compatibility-and-parity-testing.md](nop-compatibility-and-parity-testing.md)（外部边界的双仓对照测试）；本文只回答**有哪些 module/package 要实现、谁依赖谁**。
> 依据：本仓库源码 import 实测（`examples/prototypes/*/moon.pkg`、`examples/web/{graphql_schema,graphql_exec,pg_crud}/moon.pkg`）、`docs/moonbit-guide/07-porting-difficulties/`（WI6–WI12 方案 + 7 原型）、`docs/moonbit-guide/08-web-frameworks/`（W6–W10 示例）。证据等级沿用 `[S]`/`[V]`/`[U]`。
> 变更：v1（2026-12-25）修订首批命名与依赖（旧草案 `entropy-cloud/value` 等见 §5 纠偏表）；v2（2026-12-25）补全平台目标模块版图（§6：首批 10 个只是已验证的第一批，不是 nop 平台全部功能）。

## 1. 命名与发布结论（先看）

- **module 名统一 `entropy-cloud/nop-<component>`**：`nop-` 是**产品前缀**（Nop 平台/MoonBit 移植族），不是重复的账号段。账号 `entropy-cloud` 只是注册用户名，不带产品信息；根 module 已叫 `nop-moonbit`，全部发布 module 沿用 `nop-` 前缀。
- **package 目录 `lower_snake_case`**（module 内的包段不再带 `nop-` 前缀，例如 `entropy-cloud/nop-core/value`）。
- 仓库目录：`modules/<module 名最后一段>/`，即 `modules/nop-<component>/`；发布 tag `<module-short>-v<version>` 的 `module-short` 即该目录名（如 `nop-core-v0.1.0`）。
- 一个 module = 一个发布/依赖/版本单位；**依赖图禁止环**；无外部 I/O 的纯算法 module 只允许依赖其他 nop 纯算法 module（`moon.mod` 里必须声明——`moon.pkg` import 不算 module 依赖）。
- 根参考 module `entropy-cloud/nop-moonbit` **不发布**（`examples/` 的原型/示例留在其中；它们不是发布包）。

## 2. 首批实现/发布 module 清单（10 个，定稿）

| # | module | 包布局（`source = "src"` 下） | 职责与主要导出 | nop 依赖 | 外部依赖 | 后端 | 来源（已有验证） |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `entropy-cloud/nop-core` | `value`、`error` 两个子包 | 基础值/数值：`Value` enum、`Dec` 定点与 `dec_*`/`value_*`；错误模型：`ErrCtx`/`ErrorKind`/`ErrorCodeRegistry`/`FailureBean`/`SourceLoc`、`DaoError`/`EqlError`、`classify`/`should_rollback` | — | 无（仅 stdlib `core/json`） | 四后端 | **已提升为正式 module** `modules/nop-core`（value 10 + error 7 测试，四后端绿；来源原型 `examples/prototypes/value_and_errors` 保留不动，原型 import 切换归 WI18/证据快照）；WI6 + WI8 契约 |
| 2 | `entropy-cloud/nop-eql` | 根包（`src/`，单包） | EQL 子集 lexer/parser/AST + `SqlDesc` + `gen_sql`（MySQL/Postgres 方言）；驱动契约面（`Driver`/`MockDriver`/`with_tx`）已迁出至 `nop-dao`（§2 注） | `nop-core`（`ast.mbt` 的 `Lit/In/SqlDesc.values` 用 `Value`） | — | 四后端 | **已提升为正式 module** `modules/nop-eql`（迁出后 10 测试，四后端绿；迁出前 13；来源原型 `examples/prototypes/eql_subset` 保留不动，示例 import 切换归 WI18）；WI10 W-1..W-4 |
| 3 | `entropy-cloud/nop-xlang` | 根包（`src/`，单包） | XLang 语言前端：enum AST → 指令编译/VM 执行/树遍历对拍求值（lexer/parser 待补） | `nop-core`（INV-L6 绑定值经 `Value`；§4 方案①已登记） | — | 四后端 | WI11 `06-language-frontend.md` 方案；`examples/prototypes/enum_vm`（10 测试）按 §4 方案①（已登记）作来源与基线，测试向量按 §4 收敛映射表改写为 nop 语义 |
| 4 | `entropy-cloud/nop-delta` | 根包（`src/`，单包） | schema 感知 Delta 合并：`ModelTable`/`FieldDef`、`DeltaLayer`、`merge_delta`/`merge_with_report`、`check_write` | — | — | 四后端 | **已提升为正式 module** `modules/nop-delta`（8 测试，四后端绿；来源原型 `examples/prototypes/delta_merge` 保留不动，示例 import 切换归 WI18）；WI29 |
| 5 | `entropy-cloud/nop-state-machine` | 根包（`src/`，单包） | 数据驱动 `StateTable` + `PredicateRegistry` + `PermissionTable`，业务转移/权限检查 | `nop-core`（只用 `value` 子包：`@vae.Dec` 13 处、`@vae.dec_compare` 1 处；不依赖 `error` 子包） | — | 四后端 | **已提升为正式 module** `modules/nop-state-machine`（11 测试，四后端绿；来源原型 `examples/prototypes/state_machine` 保留不动，示例 import 切换归 WI18）；WI30 |
| 6 | `entropy-cloud/nop-timeseries-query` | 根包（`src/`，单包） | IoT 时序查询模型：分桶聚合、最新值 `rn=1`、PG/TDengine 下推 `SqlDesc`、有界写队列背压 | `nop-core`、`nop-eql`（已统一：`SqlDesc` 复用 `nop-eql` 正式定义，绑定值为 `nop-core` 的 `Value`，`SqlValue` 已删；含 Tdengine 的 `Dialect` 保留为本包内部类型，见 §2 注） | — | 四后端 | **已提升为正式 module** `modules/nop-timeseries-query`（9 测试，四后端绿；来源原型 `examples/prototypes/ts_query` 保留不动，示例 import 切换归 WI18）；WI32 |
| 7 | `entropy-cloud/nop-mqtt-codec` | 根包（`src/`，单包） | MQTT v3.1.1：varint/fixed header/帧编解码、PUBLISH 负载校验、topic 合法性/匹配/订阅 ACL | — | 无（仅 stdlib `core/json`、`core/encoding/utf8`） | 四后端 | **已提升为正式 module** `modules/nop-mqtt-codec`（10 测试，四后端绿；来源原型 `examples/prototypes/mqtt_codec` 保留不动，示例 import 切换归 WI18）；WI31 |
| 8 | `entropy-cloud/nop-graphql-schema` | 根包（`src/`，单包） | GraphQL SDL 子集 lexer/parser/AST/printer + `ParseError`；文法白名单/排除面见 W9 | — | — | 四后端 | **已提升为正式 module** `modules/nop-graphql-schema`（20 测试，四后端绿；来源 `examples/web/graphql_schema`（7 文件逐字节同）已整包删除——WI18，module 拥有同源 20 测试）；W9 |
| 9 | `entropy-cloud/nop-graphql-exec` | 根包（`src/`，单包） | GraphQL query/mutation 最小 parser、schema 校验器（带路径错误）、`ResolverRegistry`（`"Type.field"` 键、duplicate-reject）、executor（每 mutation 文档一次 `with_transaction`） | `nop-core`、`nop-graphql-schema` | `moonbit-community/postgres`（`pgpool.GenericClient` 会话面 + `with_transaction`；传递 async） | native + classic wasm | **已提升为正式 module** `modules/nop-graphql-exec`（7 离线测试，native+wasm 绿；来源 `examples/web/graphql_exec` 的 `querydoc`/`validate`/`registry`/`exec`（逐字节同）已删除——WI18 示例 import 切换至发布面，4 个离线测试由 module 拥有，3 个 live 测试留示例；`adapter.mbt`/`db.mbt` → WI17）；W10（提升 WI16） |
| 10 | `entropy-cloud/nop-postgres` | 根包（`src/`，单包） | SqlDesc→PostgreSQL 适配：`?`→`$n` 重写、`Value` 装箱/解箱、`DecText`/`NumericDec` 双向 codec、连接配置（`ssl_mode=Disable`）/`with_pool`/`with_client` 助手；统一适配错误类型 | `nop-core`、`nop-eql` | `moonbit-community/postgres`（client/pgpool/protocol）、`moonbitlang/async` | native + classic wasm | **已提升为正式 module** `modules/nop-postgres`（14 离线测试，native+wasm 绿；来源 `graphql_exec/{adapter,db}.mbt` + `pg_crud/{sqldesc_demo 通用部分,db.mbt}` 三源合并去重（抽取清单见 §2 注，已落地），示例 import 切换已落地（WI18，live 测试留示例改调发布面））；W7/W10（提升 WI17） |

补充说明：

- **`nop-graphql-exec` 不收 `users.mbt`**：`examples/web/graphql_exec/users.mbt` 与 `examples/web/pg_crud/users.mbt` 是应用级 users 表演示 resolver/CRUD，不属于通用库；留在参考 module/示例，不发布。因此 `nop-graphql-exec` 不需要依赖 `nop-eql`（只有 users resolver 才用 EQL/SqlDesc）；其 resolver 契约直接以 `@pgpool.GenericClient` 为会话面。
- **`nop-postgres` 精确抽取清单（已落地，WI17 提升 `modules/nop-postgres`；与 §7 表一致）**：
  - 适配函数（来自 `examples/web/graphql_exec/adapter.mbt` 的通用部分）：`DecText`、`NumericDec`、`numeric_binary_to_dec`、`box_value`、`box_args`、`rewrite_placeholders`、`query_sqldesc`、`unbox_row`、`exec_values`、`double_to_dec2`；与 `examples/web/pg_crud/sqldesc_demo.mbt` 同名函数去重；后者的 `build_select`、`sqldesc_read_demo` 等演示代码**不进发布 module**，留示例。
  - 连接助手（`examples/web/graphql_exec/db.mbt` + `examples/web/pg_crud/db.mbt` 公共部分合并）：`parse_pg_url`、`PgTarget`、`pool_config`、`client_config`、`with_pool`、`with_client`（env 版 `pg_url` 不进发布面，WI17 已落地注记）。**通用化配置**：去掉演示常量 `DEFAULT_PG_URL`、`PG_EXEC_URL`/`PG_CRUD_URL` 与 `web_frameworks_w7` 库名，改为调用方传入 URL/Config（或保留可覆盖 env 名但文档说明）。
  - **错误类型**：示例 `adapter.mbt` raise `GqlExecError::Invalid`（定义在 `graphql_exec/db.mbt`），`sqldesc_demo.mbt` raise `PgCrudError::Invalid`（定义在 `pg_crud/db.mbt`）——两套示例错误类型不进发布 API；`nop-postgres` 自有统一 `pub suberror PgAdapterError { Invalid(String) }`。**`PgAdapterError` 是只读（`pub` 非 `pub(all)`）suberror，module 外不可 raise**（编译实测 `Cannot create values of the read-only type: Invalid`），因此示例调用点**保留各自示例错误类型**（`GqlExecError`/`PgCrudError`）而非转为 `PgAdapterError`——`PgAdapterError` 的价值面是消费者匹配/检查发布面适配函数 raise 出的错误（WI18 已落地此口径）。示例的 `adapter.mbt`/`sqldesc_demo.mbt`/`users.mbt`/`main.mbt`/测试保留在参考 module，改 import `entropy-cloud/nop-postgres` 的适配函数。
- **`nop-timeseries-query` 的 SqlDesc 统一（已落地）**：提升采用选项一——`SqlDesc` 复用 `nop-eql` 的正式定义（import 别名 `@eql`），绑定值统一为 `nop-core` 的 `Value`（import 别名 `@value`），本包 `SqlValue` 已删除；Tdengine 是否下推的判定保留为本包内部类型 `Dialect{Postgres,Tdengine}`（不扩展 `nop-eql.Dialect`）。**依赖**为 `nop-core` + `nop-eql`（§3 边表已计入）。
- **`nop-graphql-exec` 只收通用执行器**：examples 里的 `users.mbt`、`db.mbt`、测试中的示例 live 场景不进发布 module（见 §7 基线可移植列）。
- **`nop-xlang` 来源条件**：§4 方案①（收敛到 `nop-core` `Value`）已登记（见下裁决行），`enum_vm` 作为 `nop-xlang` 的源码/测试基线；`nop-xlang` 的 lexer/parser 属后续 WI（§2 表行 3「待补」）。
- **`nop-eql` 的 `Driver`/`MockDriver`（已迁出，首例跨模块抽取先例）**：五面（`Driver`/`DriverEvent`/`MockDriver`/`MockDriver::new`/`with_tx`）已迁至 `entropy-cloud/nop-dao`（M1-WI1 nop-data-service，2026-12-29，评审裁决=方案 b 所有权移转）。委托 shim 结构不可行：nop-dao 依赖 nop-eql 复用 `SqlDesc`、模块依赖无环、trait 无 re-export/别名 → **nop-eql pub face 移除为文档化破坏性变更**（本行即裁决登记面）；nop-eql 余下测试不变全绿（13→10，-3 为两 W-3 测试随迁 + driver 内联测试随文件迁移）。
- 单包 module 主包放在 `src/` 本身（包 id = `entropy-cloud/nop-<component>`）。因为 module 名末段含 `-`，导入方必须写显式别名（如 `import { "entropy-cloud/nop-eql" @eql }`）；`nop-core` 的子包末段合法，可默认 `@value`/`@error`。
- 所有 `entropy-cloud/nop-<x>` 都归属 Nop 产品族；不采用 `entropy-cloud/value`、`entropy-cloud/delta` 这类无产品前缀的泛名（旧草案已废）。

## 3. 依赖图（module 级，无环）

```text
依赖方向：A ◄── B 表示 B 依赖 A

nop-core ◄── nop-eql ◄── nop-postgres        [native+wasm]
nop-core ◄── nop-eql ◄── nop-timeseries-query
nop-core ◄── nop-xlang
nop-core ◄── nop-state-machine
nop-core ◄── nop-graphql-exec                [native+wasm]
nop-graphql-schema ◄── nop-graphql-exec
零 nop 依赖（四后端）：nop-delta、nop-mqtt-codec、nop-graphql-schema
外部依赖：nop-postgres ← moonbit-community/postgres、moonbitlang/async；
          nop-graphql-exec ← moonbit-community/postgres（传递 async）
```

边清单（A → B 表示 A 依赖 B）：

| 依赖方 | 被依赖方 | 说明 |
| --- | --- | --- |
| `nop-eql` | `nop-core` | `SqlDesc.values: Array[Value]`、AST 字面量用 `nop-core/value.Value` |
| `nop-xlang` | `nop-core` | 目标态 INV-L6；现值谱系说明见 §4 |
| `nop-state-machine` | `nop-core` | 仅用 `value` 子包：`Dec`/`dec_compare`（`@vae.Dec` 13 处、`@vae.dec_compare` 1 处） |
| `nop-timeseries-query` | `nop-core`、`nop-eql` | **目标态**（原型零依赖）：统一 SqlDesc 与 Value（§2 注） |
| `nop-postgres` | `nop-core`、`nop-eql` | Value 装箱/解箱 + SqlDesc 重写 |
| `nop-graphql-exec` | `nop-core`、`nop-graphql-schema` | `GValue`/`Value`、schema AST、执行器/注册表 |
| 零 nop 依赖（4 个）：`nop-core`、`nop-delta`、`nop-mqtt-codec`、`nop-graphql-schema` | — | 无 nop 依赖（`nop-core` 是基础；其余 3 个独立） |

非 core 外部依赖（仅这 2 个发布 module 有；其余只用 stdlib）：

| module | 外部依赖（mooncakes 坐标） | 后端限制 |
| --- | --- | --- |
| `nop-postgres` | `moonbit-community/postgres@0.1.4`、`moonbitlang/async@0.22.5` | `native` + classic `wasm` |
| `nop-graphql-exec` | `moonbit-community/postgres@0.1.4`（传递 async@0.22.5） | `native` + classic `wasm` |

**判读规则**：上表是 module 依赖（`moon.mod` 的 `import`）；同 module 内 package 之间用 `moon.pkg` import，不单独发布。上表外部依赖按本仓库 2026-12-24 已验证版本记录，提升时按当时 registry 最新重核（见 `docs/lessons/03-mooncakes-coordinate-upgrade-api-break-check.md`）。

## 4. `nop-xlang` 值谱系说明（重要）

- `06-language-frontend.md` 的 INV-L6 要求「求值环境绑定值/运算结果经 `nop-core` 的 `Value`」；因此**目标态** `nop-xlang` 依赖 `nop-core`。
- 现有 `examples/prototypes/enum_vm` 是一个**零 import** 的 JS 语义投影（自带 `VUndef`/`VNum(Double)`/`VList`/`VObj`），这是深审计登记的双 `Value` 谱系之一（`docs/audits/2026/2026-12-24-porting-difficulties-deep-audit.md` m-2：终态是否收敛推迟，原型期不合并）。
- **裁决（已登记）：采纳方案①**——`nop-xlang` 绑定值/运算结果按 INV-L6 收敛到 `entropy-cloud/nop-core/value` 的 `Value`，`nop-xlang` 依赖 `nop-core`；方案②（JS 语义投影不纳入 `nop-xlang`）不采纳。原型 `examples/prototypes/enum_vm` 保留为 JS 语义投影对照资产（示例 import 切换归 WI18）。
- **收敛映射表**（JS 投影 → nop-core `Value`）：
  | JS 投影 | nop-core `Value` | 说明 |
  | --- | --- | --- |
  | `VNull` | `VNull` | 直接映射 |
  | `VUndef` | `VNull` | **undefined/null 合一**：JS 的 undefined/null 区分是 JS 语义投影细节，nop 平台语义合为 `VNull`，不进 nop 投影 |
  | `VBool(b)` | `VBool(b)` | 直接映射 |
  | `VStr(s)` | `VStr(s)` | 直接映射 |
  | `VNum(Double)` | `VInt(Int64)` / `VDec(Dec)` | **数值面收敛**：字面量按 `dec_parse` 解析——无小数点入 `VInt`，带小数点入 `VDec`；JS double 语义 → nop Int/Dec 精确算术语义（NaN/Infinity 不可表示） |
  | `VList` | `VList` | 直接映射 |
  | `VObj(assoc-list)` | `VMap(Map[String, Value])` | 关联表 → 哈希表 |
- **算术收敛语义声明**（OpAdd/OpSub/OpMul/OpDiv/OpMod 在收敛值域上的确定语义）：
  - **OpAdd / OpConcat**：任一操作数为 `VStr` → **拼接分支本地实现**（非 `value_add`）：两操作数各按字符串投影（`null`→`"null"`、`true/false`→`"true"/"false"`、`VInt`/`VDec`→定点文本、`VStr`→原文、`VList`/`VMap`→`"[object]"`）拼接为 `VStr`；两侧均非 `VStr` → 数值分支走 `value_add`，返回 `None`（任一侧非数值）→ **求值错误 `EBadOperand`**（**不做 JS `Number()` 强转**——`null+1`、`"3"*"4"`、`true+1` 这类 JS 强转结果在 nop 语义下不存在）。
  - **OpSub / OpMul**：纯数值指令——两侧均数值（`VInt`/`VDec`）时经 `to_dec` 提升后走 `dec_sub`/`dec_mul`（结果 scale=0 时投影回 `VInt`）；任一侧非数值 → 求值错误 `EBadOperand`。
  - **OpDiv / OpMod**：除法/取模收敛语义——**除零 → 求值错误（专用 `EDivZero`），Infinity 不可表示**（JS 的 `1/0=Infinity` 值语义不进 nop 投影）。OpDiv：两侧 `VInt` → `VInt` 截断除；任一侧 `VDec` → `to_dec` 提升后 `dec_div`（scale=12）；任一侧非数值 → `EBadOperand`。OpMod：两侧 `VInt` → `VInt` 截断取余；含 `VDec` 或非数值 → `EBadOperand`（保留指令完整性，WI16 文法差分向量 0 条）。
  - **一元 `-`/`+`**：仅数值操作数——`VInt` 取负/原样，`VDec` 经 `dec` 取负/原样；非数值 → `EBadOperand`。
  - **比较/相等**：`< <= > >=` 走 `value_compare`（string-string 字典序分支为 `value_compare` 自身语义）；`None` → `EBadOperand`。`==/!=` 走 `value_eq`；`VUndef` 合一后 `null == undefined → true` 自然成立（无需特殊处置）。
- **truthiness 保留声明**：JS truthiness 规则（`false`、数值零、空串、`null` 为假；列表/映射为真）在收敛后的 `Value` 上**原样保留**——收敛的是值的表示与运算结果类型，不是分支判定语义；`&&`/`||`/`?:`/`??`/`IF` 的值返回与短路语义不变，`??`/`JumpIfNotNullish` 的「nullish」在收敛值域上即 `VNull`。
- **测试向量处置**：原型正向/错误向量按上表逐条改写为 nop 语义（数值期望按 Int/Dec 精确语义重算、依赖 JS 强转的向量改为错误向量、`?.` 成员结果 `VUndef`→`VNull`）；被删除的向量在测试注释与本表登记删除理由；无理由静默删除禁止。

## 5. 旧草案纠偏表（本次核查）

| 旧名（draft） | 新名（定稿） | 旧表中的依赖问题 / 说明 |
| --- | --- | --- |
| `entropy-cloud/value` | `entropy-cloud/nop-core` | 内容含 Value+Dec+**错误模型**，`value` 名字漏了 `error` 半壁；改 `nop-core` 两子包 `value`/`error` |
| `entropy-cloud/eql` | `entropy-cloud/nop-eql` | 加 `nop-` 产品前缀；依赖 `nop-core` 实证一致（`ast.mbt` `@vae.Value`） |
| `entropy-cloud/xlang` | `entropy-cloud/nop-xlang` | 旧表写依赖 `value` 是**目标态**而非原型现状：`enum_vm` 当前零 import、自持 JS `Value`；§4 已裁决采纳方案①（收敛映射表 + 算术收敛语义已登记），`enum_vm` 作为来源/基线、测试向量按收敛语义改写 |
| `entropy-cloud/delta` | `entropy-cloud/nop-delta` | 旧表错误写依赖 `value`：`delta_merge/moon.pkg` 无任何外部/nop import（零依赖）；名字只保留概念 nop-delta |
| `entropy-cloud/state-machine` | `entropy-cloud/nop-state-machine` | 依赖 `nop-core` 实证一致（`@vae` 14 处） |
| `entropy-cloud/ts-query` | `entropy-cloud/nop-timeseries-query` | 旧表写依赖 `value`+`eql` 与原型实际（`ts_query/moon.pkg` 零 import）不符；但作为**目标态**与本次统一 SqlDesc 的决定一致（提升时接 `nop-core`+`nop-eql`，见 §2 注）；名字 `ts` 有歧义（TypeScript/time-series），改全称 |
| `entropy-cloud/mqtt` | `entropy-cloud/nop-mqtt-codec` | 旧表错误写依赖 `value`：`mqtt_codec/moon.pkg` 只 import `moonbitlang/core/json`、`core/encoding/utf8`；且实现只是 v3.1.1 codec 子集，`-codec` 名实相符（非完整 MQTT client/broker） |
| `entropy-cloud/graphql` | `entropy-cloud/nop-graphql-schema` | 实现是 SDL schema 子集 parser/printer（无执行器）；`graphql` 名易被误解为完整框架，改 `-schema` |
| `entropy-cloud/graphql-exec` | `entropy-cloud/nop-graphql-exec` | 旧表写依赖 `value`+`eql`+`graphql`+postgres+async；剔除应用级 `users.mbt`/`db.mbt` 后，模块本体依赖实为 `nop-core`+`nop-graphql-schema`+`moonbit-community/postgres`（exec/registry 的 `@pgpool.GenericClient`）；`nop-eql` 只在未发布的 users resolver 示例里用 |
| `entropy-cloud/pg` | `entropy-cloud/nop-postgres` | 旧名 `pg` 太泛；`-postgres` 标明适配目标；依赖 `nop-core`+`nop-eql`+postgres+async 实证（`adapter.mbt`/`sqldesc_demo` 合并） |

旧草案的 `首批发布 module 建议（草案）` 表作废，以本文 §2 为准。

## 6. 全平台目标模块版图（首批之后的后续波次；未立项/规划名）

**§2 的 10 个 module 只是“已有验证原型/示例、可首批发布”的部分，不是 nop 平台的全部功能。** 本表是按 MoonBit 侧目标能力归并的规划版图（不是 Java 模块 1:1 镜像；宿主绑定/低相关子模块按 §6.8 处理）。规划名尽量沿用/贴近 Java 子模块名（`nop-orm-model` 只含模型/DDL 生成、不含 Java `nop-orm` 的运行时；`nop-markdown-ext`、`nop-xdefs` 同）。按 `docs/moonbit-guide/05-nop-platform/` 的模块地图，完整 nop 平台还包含元模型/代码生成、IoC/配置/插件、ORM/DAO、BizModel/权限、规则/工作流/任务/批处理、流处理、文档格式、AI/工具链等能力。下方是这些能力在 MoonBit 侧对应的**目标 module 规划名**（`entropy-cloud/nop-<capability>`，未立项者不发布、名称可随立项复核）；状态：`方案+scratch` = 已有难点方案与最小验证，`已提升为正式 module modules/nop-xdefs（WI13）` = 05 文档`modules/nop-xdefs` 已提升为正式 module（kernel-runtime WI13）可移植核心、尚无方案/原型；依赖列为规划依赖（未验证）。

deps 列口径（WI26 对账裁决）：deps 列 = moon.mod 声明边；包级零消费的边行内标「声明未消费（理由）」；各 module README 的披露句以本表行为权威对账点（单点引用）。


### 6.1 内核/语言/模型层

| 规划 module | 职责（可移植核心） | 规划依赖（nop module） | 依据/状态 |
| --- | --- | --- | --- |
| `nop-xdefs` | xdef/xmeta/XDSL 元模型定义、解析与校验 | `nop-core`、`nop-serialization`、`nop-validate` | `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`；**已提升为正式 module** `modules/nop-xdefs`（model/parse/check 三包 36 测试，四后端绿；探针钉上游 worktree HEAD；xmeta 实体映射/XDefMergeLoader 合并 = Deferred；WI17 审核 F-2 补提升与 deps） |
| `nop-serialization` | `Value`↔JSON/XML/YAML/记录编解码，Jackson 多态语义、保真/降级 | `nop-core` | WI12 `07-serialization-and-resources.md`；**已提升为正式 module** `modules/nop-serialization`（json/poly/xml/yaml/record 五包 35 测试，四后端绿；codec 谱系=包装扩展 nop-core `value` codec；来源原型 `examples/prototypes/porting_verify/serialization` 保留不动）；M1-WI1 |
| `nop-vfs` | 分层 VFS（Tenant→Delta 层→Base）、资源解析顺序、delta 资源覆盖 | `nop-core（声明未消费——本期五包零消费其面）` | WI12 `07-serialization-and-resources.md`；**已提升为正式 module** `modules/nop-vfs`（path/store/delta/tenant/vfs 五包 24 测试，四后端绿；INV-R1 路径归一化、INV-R2 delta first-hit-wins、INV-R3 显式租户前缀包裹 delta+base；namespace handler/classpath/缓存监听=宿主面降级声明；来源原型 VFS 雏形保留不动）；M1-WI2 |
| `nop-cache` | 缓存契约（putIfAbsent/computeIfAbsent 原子性、两/多级缓存、失效/穿透/雪崩防护）与本地缓存算法 | `nop-core` | `docs/moonbit-guide/05-nop-platform/resources-and-cache.md`；**已提升为正式 module** `modules/nop-cache`（contract/local/tiered 三包 26 测试，四后端绿；INV-C1 契约原子语义 + trait 单态化工具链裁决、INV-L1 LRU/LFU/TTL 本地算法（时钟/抖动注入）、INV-T1 TieredCache 近层优先 + miss-promotion + write-through；Redis/Hazelcast/Ehcache/热刷新=宿主面降级 + 5 族映射表；无 noop 族——裁决③）；M1-WI3 |
| `nop-codegen` | 模型驱动代码生成（模型→代码，输出目标可插拔） | `nop-core`、`nop-serialization`、`nop-xdefs`、`nop-validate` | `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md`；**已提升为正式 module** `modules/nop-codegen`（task/render/gen 三包 39 测试，四后端绿；INV-T1 OutputTarget/TemplateLoader/编排（targetRootPath/cache/forceOverride，锚点=XCodeGenerator extends TemplateFileGenerator，CodeGenTask 薄包装不映射）、INV-R1/R2 TemplateRenderer 注入契约 + 内置最小渲染器语义钉定（WI15 XPL 到来前降级缺省）、INV-E1 实体骨架生成器经 nop-xdefs 校验接线；Pom/GenJava/GenJs/AOP/GraalVM/ClassRenamer=宿主降级，AbstractGenCode=Deferred，增量生成/保留层=Deferred）；M3-WI14 |
| `nop-graph` | 图算法（BFS/PageRank/Tarjan SCC 等） | — | `docs/moonbit-guide/05-nop-platform/platform-landscape.md`；盘点；**已提升为正式 module** `modules/nop-graph`（core/algo/path 三包 24 测试，四后端绿；INV-G1/G2 图契约 + InMemoryGraph + GraphError 保留族错误面（裁决④）、INV-G3 BFS -1 深度语义、INV-G4 PageRank damping=0.85 固定迭代无收敛检查 + 悬挂重分配 + 出度一次预计算（裁决①）、INV-G5 迭代式 Tarjan SCC、INV-G6 Kahn 拓扑 + CycleDetected（裁决②）、INV-G7 PathQuery hop≤16 过滤遍历（minor 裁决）；社区检测/介数/Impact/Differ/Exporter 与 k 最短路径 = Deferred）；M1-WI5 |
| `nop-dataset` | 数据集模型（DataSet/DataTable、行列类型/聚合/排序） | `nop-core` | `docs/moonbit-guide/05-nop-platform/platform-landscape.md`（kernel groups）；**已提升为正式 module** `modules/nop-dataset`（meta/row/dataset/agg 四包 41 测试，四后端绿；INV-M1 类型标签子集降级 + 首注册胜索引 + rename 源序本地裁决、INV-R1 行契约 + SingleColumnRow 保真、INV-D1 eager 全 detached 降级 + limit/transform/cache 算子、INV-A1 agg/sort MoonBit 侧扩展（非上游保真——裁决①④钉定语义）；binder=host、record input/output=Deferred、流式游标=宿主降级）；M1-WI4 |
| `nop-jpath` | JPath 路径查询/属性访问（JSON/对象树） | `nop-core`、`nop-serialization（声明未消费——伴生依赖，包级零消费）` | `docs/moonbit-guide/05-nop-platform/platform-landscape.md`；**已提升为正式 module** `modules/nop-jpath`（segment/exec/api 三包 36 测试，四后端绿；INV-J1~J3 钉定语法面 + 递归下降解析 + 连续 Property 融合、INV-J4~J7 列表传播执行器（Property 展平/非 Property 直用/null 短路/单段快速路径）+ JPathError 三分类、INV-J8~J9 编译门面（无缓存——绑定约束⑤）+ JsonAccessor 读写点分离（写面降级）；正则子集/写路径/Jq/编译缓存=降级或 Deferred；`..*`/`.[]`/裸 `[a]`/`[:-n]` 钉定偏差声明）；M1-WI6 |
| `nop-validate` | 分层校验模型（API/元数据/DSL/record-mapping）、collect-all 错误、可执行不变式门禁（baseline 对账） | `nop-core` | `docs/moonbit-guide/05-nop-platform/validation-and-invariants.md`；**已提升为正式 module** `modules/nop-validate`（error/rules/schema 三包 27 测试，四后端绿；INV-V1 结构化错误 `ValidationError{code,message,path}`、INV-V2 collect-all 缺省/fail_fast 显式开关 + ErrCtx 同形桥接（ErrCtx 字段私有→同形 suberror 承载 + classify 归 Other 互通）、INV-V3 rules 内置规则库 + and/or/not + when 条件数据化 + schema 声明式执行器（嵌套点分路径）；pattern 子集 regex 元字符字面匹配降级；xmeta/xdef/record-mapping/Biz/AMIS 各层 owner 对接降级、不变式门禁不落运行时框架（脚本面指引承载，baseline 对账 Deferred）；M1-WI7 |
| `nop-xpl` | XPL/XLib/XGen 模板 AST、求值/渲染、表达式求值接入（`nop-xlang` 的后续语言面） | `nop-core`、`nop-xlang`、`nop-serialization`、`nop-codegen` | `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`；**已提升为正式 module** `modules/nop-xpl`（ast/parse/exec 三包 45 测试，四后端绿；INV-A1 XplModel 节点四面 + 内置标签面钉定（c:unit/c:for/c:if/c:choose·when·otherwise/c:var/c:out/c:print/c:break/c:continue，未知标签显式 XplError；c:foreach 上游不存在）、INV-P1~P4 XNode→AST + 插值扫描（`${'$'}` 决策表）+ `XplError` 四分类 + 表达式子集解析（解析属本包、求值属 nop-xlang）+ xlib 声明面、INV-E1/E2 注入 `ExprEvaluator` 缺省 `nop-xlang::eval` + c: 族执行 + 循环子作用域遮蔽 + 命名 slot 最小面 + 孤儿 `impl TemplateRenderer for XplRenderer`（codegen `generate` 注入换装，WI14 MinimalRenderer 降级缺省可替换）；AST=本 module 重建模（语义对齐 XplCompiler 标签/槽位/属性面，XplModelParser 产物形态不映射）；c:script/macro:*/c:import/include/try/return/throw 等编译器专属面=显式不支持，slot extends 合并/宏标签/xlib 实现注入=Deferred）；M3-WI15 |
| `nop-xpath` | XPath 子集求值 + XT 树转换（XSLT-like） | `nop-core`、`nop-serialization`、`nop-xlang` | `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`；**已提升为正式 module** `modules/nop-xpath`（path/xt 两包 38 测试，四后端绿；INV-P1/P2 XPath 子集 AST+解析+求值（边界清单钉定：根/子/`*`/`.`/`..`/`//` cascade/[i]/[@attr] 存在与相等/[expr] 委托 nop-xlang::Expr/`|` union + 终端算子 @attr/text()/value/tag；轴语法与 `$name` 命名算子显式 fail-loud；上游谓词任意 xlang 表达式更宽=边界声明、全轴/函数库=Deferred）、INV-X1 XT 规则引擎（规则表 `Array[(pattern, transform)]` first-match-wins + 递归重写 + 落地 8 指令 If/Choose/Each/Value/ValueOutput/CopyNode/CopyBody/Script（Script 经 nop-xlang::eval 直通），Deferred 5=ApplyMapping/ApplyTemplate/CustomTag/Gen/Composite；XSLT 兼容=明确非目标）；xt.xdef 校验面对接=Deferred）；M3-WI16 |

### 6.2 核心运行时（IoC/配置/插件/安全）

| 规划 module | 职责（可移植核心） | 规划依赖（nop module） | 依据/状态 |
| --- | --- | --- | --- |
| `nop-ioc` | 显式注册表 DI/bean 容器、作用域/生命周期、meta 表（无运行期反射） | `nop-core`、`nop-xdefs（声明未消费——bean XML 模型族对接 WI 的 xdef 校验前置）` | WI7 `02-no-reflection.md`；**已提升为正式 module** `modules/nop-ioc`（meta/registry/dyn 三包 20 测试，四后端绿；INV-1 按名查找缺 bean 显式 `BeanError::UnknownBean`、INV-2 类型谓词 findAutowireCandidate NoCandidate/AmbiguousCandidate 消歧、INV-3 `assemble` 依赖序纯函数 + MissingDependency/CycleDetected、INV-4 非泛型 `pub(open) trait BeanOps` + `fn[T : BeanOps]` 泛型自由函数（跨包 impl 需 `pub impl`——工具链事实）、INV-5/6 注解信息结构体字段 + AnnotationKind 闭合枚举查询、INV-7 `DynBean` 运行期描述符→模型对象→nop-core Value 解释存取与静态 registry 端到端协同；BeanRef closed enum Static/Dyn；降级行 containsBean/getBeanScope/injectTo/prototype 逐次新建/init-method/start-stop/task scope；bean XML 模型族/loader=对接 WI、AOP=显式包装器组合范式声明、GraalVM reflect-config=范式消失、宿主容器适配=退役、xmeta 完整面=nop-xdefs 对接）；M5-WI21 |
| `nop-config` | 配置源/组合覆盖/profile/动态配置及变更应用 | `nop-core`、`nop-serialization` | `docs/moonbit-guide/05-nop-platform/kernel-core.md`；**已提升为正式 module** `modules/nop-config`（source/dyn/enhance 三包 33 测试，四后端绿；约束①Composite 覆盖序列表序优先级高→低先列者胜（逆序 putAll + getConfigVar 前向首中双证）、约束②ProfileConfigSource %profile.key 前缀键解析（后列 profile 胜、无前缀透传、每 source 独立解析再合并；目录约定 = starter 面降级）、约束③dirty-flag 合并（requestUpdate 置位排程→executor→applyChange 清位重跑）+ 变更集 = 新旧快照 diff 的 Map<name, oldValue>（旧值、removed included）+ pattern 匹配 ChangeSubscription（登记序触发）、约束④值增强子集 = ${prop[:default]} 占位符 + 平凡类型转换（Int/Bool/String/Double→VDec）+ @switch: Deferred 显式报错 + @sec: 注入 TextCipher 契约；文件 IO = 注入 loader stub 可测试、JsonPropsLoader 经 nop-serialization json 值域解析；OS watch = 宿主、expr/router/starter/initialize 面 = 降级声明、YAML 合并键/1.1 布尔 = watch-only）；M5-WI22 |
| `nop-plugin` | 插件定义、六态状态机、coeffect、热更新边界 | `nop-core`、`nop-ioc`、`nop-serialization`、`nop-state-machine（声明未消费——六态为专用单层机非数据驱动 StateTable；无对接前景，立项复核候选删除）` | `docs/moonbit-guide/05-nop-platform/kernel-core.md`；**已提升为正式 module** `modules/nop-plugin`（sm/eff/defn 三包 20 测试，四后端绿；sm = PluginState 六枚举 + transition 纯函数穷尽矩阵（含 DeactivateFailed→FAILED + unload/activate 类型化守卫拒绝）+ 门控 activate 四分支 + AUTO_ACTIVATION_FAILURE_THRESHOLD=5 暂停标志位（非第七态，仅显式成功 activate 清除）+ CoeffectEvaluator 回引契约（is_requires_satisfied/is_global_config_matched）+ reconcile 最小面、eff = EffectScope LIFO disposer 栈 + 失败聚合 refs 保留 + 聚合→FAILED、defn = *.plugin.xml XNode 声明解析（plugin.xdef 属性投影）+ 注入 Hasher 契约（教义：唯一哈希落地零内置摘要；SHA256 = uber-jar 轨实态、VFS 轨零哈希；jar 轨下载/解压 = 宿主 Deferred）+ nop-ioc registry 激活钩子查守 + run_lifecycle 端到端；HMR/文件监听 = 宿主 FFI（上游 HMR=reconcile/配置订阅驱动非文件监听本体）、AOP = 非目标、分布式插件仓库 = Deferred、bean 装配管线 = 对接 WI）；M5-WI23 |
| `nop-boot` | 启动/模块装配/生命周期 | `nop-core`、`nop-ioc`、`nop-config`、`nop-plugin` | `docs/moonbit-guide/05-nop-platform/kernel-core.md`；**已提升为正式 module** `modules/nop-boot`（app/lifecycle 两包 17 测试，四后端绿；app = AppConfig 显式配置面（nop-config StaticConfigSource/ConfigProvider 入口）+ App 组装 struct + 显式 initializer 序列（order 升序稳定排序，优先级常量 CONFIG=2840/VFS=2850/IOC=4900 逐值钉定 CoreConstants L198-221）+ startup_sequence 换范式偏序 config→registry→plugins→app（插件激活非上游 CoreInitialization 阶段——上游经 IoC bean 驱动）+ banner/命令分支（首参 `nop-exec` 逐字 + 开关）/run-success 文本投影、lifecycle = 阶段化编排（startup 四阶段 + disposer 栈；shutdown 真逆序 LIFO）+ 失败已完成前缀部分回退 + initialize-fail/destroy 投影 + StartupInfoLogger 文本投影（时钟 Int 毫秒注入，pid/uptime/classpath = 宿主降级）；ServiceLoader = 显式 initializer 列表范式换形、注解扫描/类路径发现 = 显式构造范式消灭、NopBanner = 可选文本投影、_gen bean 元数据 = 显式 BeanMeta 注册表（谨慎）、命令行完整解析 = 最小子集降级、Web/HTTP 启动横切 = 宿主、GraalVM 面 = 自然消失）；M5-WI24 |
| `nop-security` | 密钥/证书/签名校验纯算法（加密宿主边界） | `nop-core（声明未消费——本期三包零消费其面）` | `docs/moonbit-guide/05-nop-platform/kernel-core.md`；**已提升为正式 module** `modules/nop-security`（keys/cert/sig 三包 19 测试，四后端绿；keys 包 KeyBean/KeySetBean 线性查找 + KeyManager trait（certId→CertInfo 解析、getPublicKey default=注入 provider 派生）+ DefaultKeyManager keystore passthrough + CompositeKeyManager first-match-wins + duplicate-ID 告警 + KeySetHelper JWKS 派生（RFC 7518 minimal-octet base64url，两处正确性注释随迁；无 padding 偏差声明）+ SecurityHelper key-prefix 约定、cert 包 CertInfo 描述模型（八字段保真 + beyond-fidelity labeled 增列 key_alg_name/serial）+ toX500Name 装配 + 注入时钟 expiry/白名单规则 + CertLoader stub、sig 包 SignatureVerifier 注入原语 + 编排归一（未知 key_ref/过期/白名单/验证失败）；**教义红线：零自有密码学**——RSA/EC/哈希/DER-PEM/KMS/TLS/链完整验证 = 宿主 FFI/宿主降级）；M1-WI8 |

> WI9 的并发/事务模式（结构化并发+显式 ctx/取消+事务边界）按 `04-concurrency-and-transactions.md` 的结论内嵌到各使用模块（`nop-dao`/`nop-job`/…），不单独立 module。

### 6.3 持久化/ORM

| 规划 module | 职责（可移植核心） | 规划依赖（nop module） | 依据/状态 |
| --- | --- | --- | --- |
| `nop-dao` | Driver trait/Session/事务边界（`with_tx`、`DriverEvent`、驱动适配契约） | `nop-core`、`nop-eql` | **已提升为正式 module** `modules/nop-dao`（driver/session 两包 12 测试，四后端绿；五面自 nop-eql 迁出（§2 注，方案 b 所有权移转）+ Session INV-S2 投影扩展；Evidence=05-persistence-boundary.md 候选 C，上游 nop-dao 直挂包不存在，契约锚=文档）；WI10 候选 C + M1-WI1 nop-data-service |
| `nop-orm-model` | ORM 模型（Entity/Column/Relation）、`stdSqlType`↔`stdDataType` 映射、DDL/迁移 SQL 生成（不含 Java `nop-orm` 运行时） | `nop-core`、`nop-eql`、`nop-dao（预留边未声明——WI8 先例口径更正：WI3 裁决⑤未声明亦未消费）` | **已提升为正式 module** `modules/nop-orm-model`（model/ddl 两包 20 测试，四后端绿；结构封闭清单 Column 23/Entity 29=裁决 28 项+labelProp/UK/Index/Relation 族、stdSqlType↔stdDataType 28 对逐字、DDL 私有发射双方言+diff 八算子+五响亮 EUnsupportedOp；Entity 17 xmeta-only 字段降级+View/Component/Compute/Domain 族排除；ISS-0009 投影层范围纯计算）；deps 偏差：nop-dao 预留边未声明（WI3 裁决⑤）；M1-WI3 | `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`、`model-first-and-codegen.md`；盘点 |
| `nop-dbtool` | 数据库元信息探测、表结构比较/同步、迁移 SQL 文本生成（JDBC 连接属宿主） | `nop-core`、`nop-eql`、`nop-orm-model`（`nop-dao` 预留边未声明——Driver trait 不承载元数据探测，WI13 对账口径更正：未声明亦未消费） | `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`、WI10 `docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md`；盘点；**已提升为正式 module** `modules/nop-dbtool`（meta/sync 两包 12 测试=meta 4+sync 8，四后端绿；DataBaseMeta 封闭 wrapper+WI3 diff_models 比较核+OrmDbDiffer 档序覆写 sync_ddl+useless-diff 上游保真过滤器、type-change 响亮；JDBC 探测=私有 DbProbe trait 宿主）；M1-WI4 |

> 数据库驱动按厂商立 module：`nop-postgres` 为首批；后续按需 `nop-sqlite`/`nop-mysql` 等（依赖 `nop-core`/`nop-eql`/`nop-dao` 同族）。JDBC/连接传输属宿主（postgres.mbt 等）。
>
> ORM 规划口径（ISS-0009 取代链）：本表已交付的 `nop-dao`/`nop-orm-model` 是投影层与模型层基础（SqlDesc + DDL 生成），**不构成完整 Nop ORM 兼容**。在 Nop 兼容范围内（`docs/architecture/nop-compatibility-scope.md` §4.5），全功能 ORM 运行时、全量内置 ORM 加载与各声明方言的 schema/DDL/迁移属于强制兼容面，该面的分阶段落地以 `docs/architecture/nop-compatibility-scope.md` 为唯一口径锚，兼容 roadmap 见 `docs/roadmaps/README.md` 的 Nop Compatibility Roadmap Family（`nop-model-compat`/`nop-orm-compat`/`nop-db-schema-compat` 等，ISS-0052 后由用户显式授权建立）。

### 6.4 服务框架/查询/权限

| 规划 module | 职责（可移植核心） | 规划依赖（nop module） | 依据/状态 |
| --- | --- | --- | --- |
| `nop-biz` | BizModel/CrudBiz、service context、拦截器链、action 调度 | `nop-core`、`nop-dao`、`nop-orm-model`（`nop-ioc` 预留边未声明——WI13 对账实测：moon.mod 未声明、包级零消费；纯逻辑注册表即 struct face 显式注入无容器，WI8 先例形偏离登记，M2-WI9） | `docs/moonbit-guide/05-nop-platform/service-framework.md`；盘点；**已提升为正式 module** `modules/nop-biz`（src/core 单包 15 测试，四后端绿；ServiceContext 最小投影+BizObjectImpl.method_invoke 解析序投影（无 BizDispatchManager）+重名 fail-fast 投影偏离+order 装饰链短路/透传+CrudBiz 五方法经注入 BizStore+mutation with_tx 复用）；M2-WI9 |
| `nop-auth` | 用户/角色/三层权限（操作/数据/路径）模型与判定 | `nop-core`、`nop-biz`、`nop-eql`（⑥真实消费：aauth/dataauth 入口取 `ServiceContext` 经 `extract_user_ctx` 提取 `UserCtx`——user/tenant 直取 + attrs `roles` 键，不降级；pathauth 纯函数无 ctx） | `docs/moonbit-guide/05-nop-platform/service-framework.md`；盘点；**已提升为正式 module** `modules/nop-auth`（src/pathauth + src/acauth 两包 26 测试，四后端绿；isPublicPath 判定序+matchSimplePattern 五形态通配（含 `*a*` 跨 `/`）+∩ 判定含隐式 ROLE_USER+admin-skip 参数投影偏离+apply_data_auth 注入投影落 nop-eql Cond（priority 升序首中，obj 缺→allow、无 roleAuth→ENoDataAuth））；M2-WI10 |
| `nop-query` | DQL/QueryBean 结构化查询、主子表对齐、内存合并执行 | `nop-core`、`nop-eql` | `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`；已提升为正式 module（M1-WI2，`modules/nop-query/`；model/exec 两包 28 测试=model 12+exec 16，四后端绿；11 项透传清单+维度推断三规则+Hash Join 对齐合并 IN 分片 1000+聚合主查询私有合成） |
| `nop-rpc` | RPC 契约/DTO 消息编解码/服务代理模型（传输宿主） | `nop-core`（初版单依赖——WI13 对账实测：moon.mod 声明边仅 `nop-core`，包级实际零 import 声明未消费（纯逻辑自足）；`nop-serialization`/`nop-biz` 未声明未消费（裁决④：api-core 契约面无 ServiceContext 接触点，WI8/WI9 先例形偏离登记）） | `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`、`network-and-protocols.md`；盘点；**已提升为正式 module** `modules/nop-rpc`（src/core 单包 16 测试，四后端绿；RpcService/RpcInvoker typed-raise 契约（IRpcService/IRpcServiceInvoker 投影，异步=宿主）+split_pxy_path `/px/` 组合规则+isAllowedService 白名单语义（空=deny-all/`*`=all/精确无通配）+`{bizObj}__{method}` op 形校验+RpcHeaders 捕获过滤/传播头常量）；M2-WI11 |

### 6.5 业务/可复用引擎

| 规划 module | 职责（可移植核心） | 规划依赖（nop module） | 依据/状态 |
| --- | --- | --- | --- |
| `nop-rule` | 决策树/决策矩阵确定性映射引擎、多输出与聚合 | `nop-core`、`nop-xlang`（谓词/输出表达式；WI1 实态：nop-xlang 为能力依赖由 src/tree 消费 valueExpr 面，nop-eql Cond 不复用——自建小谓词子集，闭裁决 (e)） | `docs/moonbit-guide/05-nop-platform/rule-engine.md`；盘点；**已提升为正式 module** `modules/nop-rule`（src/tree + src/matrix 两包 25 测试，四后端绿；first-match/multiMatch/结构性叶/ALWAYS_TRUE 兜底 + row→col/笛卡尔积/缺格 NULL_ACTION/AB 单元名/<500 维 + 8 聚合方法默认 last/权重数校验/mandatory 空；DSL/Excel 解析=宿主或后续，codegen=不移植，闭裁决 (a)–(f)）；nop-engines-formats M5-WI1 |
| `nop-wf` | 工作流/审批：会签/加签/投票/子流程/超时升级/状态生命周期 | `nop-core`、`nop-xlang`（表达式钩子；WI2 实态：nop-xlang 为能力依赖由 src/exec 消费 dueTimeExpr `eval(Expr, Env)` 面，**nop-state-machine 不复用**——已交付面为 fin-voucher 专用 StateTable，与 wf 14 态生命周期无同构，wf 自建 `StepStatus`+`transition` 单调终态守卫，闭裁决 (f)） | `docs/moonbit-guide/05-nop-platform/workflow-engine.md`；盘点；**已提升为正式 module** `modules/nop-wf`（src/model + src/exec 两包 28 测试，四后端绿；14 步骤状态常量含 EXECUTED=35 + history-bound 单调终态守卫 + 动作级守卫、WfExecGroupType 五值分组（上游无 SignPolicy enum）+ vote-group 双阈值/排除聚合 + seq 激活链、(stepId,actor,action) 幂等键 + 终态守卫双保险、backoff 源形 60s×2^(failures-1) 封顶 1h、子流程/信号最小投影；条带锁/DB 乐观锁/XML 解析/持久化账本/扫描器线程/治理 REST=宿主，闭裁决 (a)–(g)）；nop-engines-formats M5-WI2 |
| `nop-task` | 任务编排（DAG/状态机） | `nop-core`、`nop-xlang`（条件/循环 IEvalAction eval；WI13 对账口径：nop-state-machine 不复用——已交付面 fin-voucher 专属） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；**已提升为正式 module** `modules/nop-task`（dag/exec 两包 34 测试=dag 15+exec 19，四后端绿；GraphTaskStepModel 三通道边闭面+五守卫 fail-fast（_start 虚源环检测）+三通道就绪集+choose/if/selector 路由+8+9 态双守卫（TIMEOUT=EXPIRED 别名钉定）+终态不可回迁）；M2-WI3 |
| `nop-job` | 定时任务调度（cron/依赖/选主边界） | `nop-core`（声明未消费——纯逻辑 cron/就绪面无包级引用；nop-ioc 零消费——cron/exec 纯逻辑面锚 nop-job-core pom 无 nop-ioc，registered deviation） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；**已交付** `modules/nop-job`（cron/exec 两包，四后端绿；CronExpression.java 6/7 字段+Quartz 扩展 L/L-n/nW/LW/d#N/dL+dom∧dow AND+严格之后整秒 next-fire+isSatisfiedBy −1s；JobSpec/TriggerSpec/CalendarSpec 闭面+触发就绪谓词（上游无 job→job DAG）+Clock/Runner 触发投影；选主/持久化/调度线程=宿主）；M2-WI4 |
| `nop-batch` | 批处理分片/checkpoint/断点续传 | `nop-core`（声明未消费——分片/checkpoint 纯逻辑无包级引用；nop-state-machine 不复用——上游全子模块 pom 零消费 StateTable，状态为 int 常量梯+派生函数，registered deviation，闭裁决 (e)） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；**已交付** `modules/nop-batch`（shard/chk 两包 35 测试，四后端绿；RangeSplitUtils.java 224 行 range 切分闭面（doLongSplit+doAsciiStringSplit radix-128 端点保留 over doBigIntegerSplit 语义——退化/自动交换/余数 +1 边界分配/step==0 收缩，无 list-shard 切分器）+ chunk 循环（空=STOP、每 chunk checkpoint、fail-fast、skip/retry 计数）+ int 常量梯七值状态机+错误/cancelReason 派生+启动闸（KILLED/live-lease/allowStartIfComplete）+execCount fencing 条件写（僵尸写丢弃）+断点续传投影（completed_index 续读、at-least-once、输出截断/重建）；调度线程/持久化存储适配（可降级 InMemoryStateStore）/集群协调/Excel-DSL 源/治理=宿主）；nop-engines-formats WI5 |
| `nop-retry` | 重试策略/退避算法 | 无（WI6 实态：上游 nop-retry 全子模块 pom 零消费 nop-core——异常面来自 io.nop.api.core；MoonBit 侧纯逻辑零 import，registered deviation，闭裁决 (e)） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；盘点；**已交付** `modules/nop-retry`（policy/exec 两包 13 测试=policy 7+exec 6，四后端绿；_NopRetryPolicy PROP 梯字段闭集+backoff 常量梯 FIXED_INTERVAL=1/EXPONENTIAL_BACKOFF=2 默认+next_delay 逐行投影（calculateNextTriggerTime :988-1007——fixed=initial、exponential=initial*2^min(n-1,10) 硬编码移位无 multiplier 字段、clamp maxIntervalMs、jitter 均匀 ±ratio 注入 RNG）+即时相固定间隔（isImmediateRetryPhase :513-521）+deadline 总限（:490-495/:838-843）+同步 attempt 循环投影（Clock/Rng 注入；无 retryable 白名单任意失败计数；Exhausted=dead-letter 等价终态）；**async 账本引擎→sync 循环投影**：scanner/store/dao/dead-letter 存储/callback/管理面=宿主）；nop-engines-formats WI6 |
| `nop-tcc` | TCC 分布式事务/补偿状态机 | `nop-core`（声明未消费——TCC 编排纯逻辑无包级引用；WI7 实态：nop-state-machine 与 nop-dao 均 pom+import 双零消费——core pom 仅 nop-core/nop-commons/nop-tcc-api/nop-rpc-api/nop-codegen，状态面=自有 16 值 enum 非 StateTable，持久化=注入 ITccRecordStore，闭裁决 (e)） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；盘点；**已交付** `modules/nop-tcc`（model/exec 两包 27 测试=model 9+exec 18，四后端绿；16 值 TccStatus 单一 enum（CREATED=0…KILLED=15）+派生谓词（TIMEOUT_FAILED 不入 cancelled 可再补偿）+复合键记录（无 XID 值对象）+initiator/drivingEpoch 运行时包装+分支 begin/finish 相位守卫（TccBranchTransaction:51-167）+endAsync 方向优先路由（CONFIRMING 半区强推 confirm→CANCELLING 半区强推 cancel→timeout 未定向一律回滚 1.6-C6-015→rollbackOnly/exec-failure 决策；非朴素 all-confirm/any-cancel）+doCancel/doConfirm 互斥守卫+首跳方向写 ≤3 非 CAS 重试+TccRunner 保守聚合（未决⇒*_FAILED、confirm 遇 cancelled 抛、TIMEOUT_FAILED 映射 CANCEL_FAILED）+三层补偿幂等（方向/相位/存储 CAS）+null 脏分支跳过；资源锁定/网络传播/RPC 拦截/恢复扫描/持久化适配=宿主，TccTransactionRegistry=注入会话内投影）；nop-engines-formats WI7 |
| `nop-sys` | 序列号/数据字典/i18n/Maker-Checker 审批/分布式锁模型 | `nop-core`（声明未消费——序列号/字典/i18n/审批/锁纯逻辑面无包级引用） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；已交付（`modules/nop-sys/` serial+sysm 两包 32 测试：9 变量模板闭集+SeqItem 段推进（无重置周期——schema-only 不移植）、扁平字典校验、i18n 三元组分桶、Maker-Checker PENDING→APPROVED/REJECTED 投影+SoD、锁 lease/fencing 双条件）；nop-engines-formats WI12 |
| `nop-dyn` | 动态表单/实体运行时模型与校验 | `nop-core`、`nop-xdefs`（WI13 交付实态：两包实测零 import——上游 `grep -rl "io.nop.xdef"` 全 nop-dyn 零命中且全子模块 pom 无 nop-xdefs 依赖，纯逻辑面零上游依赖，WI11「声明未消费」口径登记，闭裁决 (e)） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；盘点；**已交付** `modules/nop-dyn`（src/model + src/val 两包 18 测试=model 6+val 12，四后端绿；三层闭面 DynEntityMeta 17 字段/DynPropMeta 标量闭面（上游 _gen 实测 25 标量 PROP，闭裁决「22 字段」区间计数偏差已订正登记）/DynDomain 8 字段 + 关系四型 + m2m 中间表两槽位冲突 ERR_DYN_MIDDLE_ENTITY_CONFLICT + NopDynPage 7 字段 pageContent 原文面 + uiShow/uiControl；校验六条源点投影（mandatory :429/未知 stdSqlType 显式抛 :553-558/精度缺省 DECIMAL=38 其余=100 :486-490/isValidSqlName 白名单 :492-502/checkDefaultValue 五禁符 :504-514/虚表 dynPropMapping :381-385）+ StdSqlType 28 成员自建闭集 + 真/虚表读写投影形状纯 struct + 逆向 m2m 回填；**上游无独立表单模型**（form=nop-form/nop-xui，闭裁决 (b)）、**无字段级枚举校验**（dictName 仅标注投影）；动态 ORM 运行时/租户缓存/页面渲染=宿主）；nop-engines-formats WI13 |
| `nop-metadata` | 元数据语义层/血缘/数据质量对账、SQL 血缘抽取 | `nop-core`、`nop-eql`（WI14 交付实态：两包实测零 import——上游血缘解析器来自 **nop-orm-eql**（io.nop.orm.eql，`grep io.nop.eql` 全 nop-metadata 零命中）非 nop-eql 模块，src/lineage 自建镜像上游 orm.eql 形状的 scoped SQL-subset AST；nop-eql 按 owner 行声明，WI11「声明未消费」口径登记，闭裁决 (e)） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；盘点；**已交付** `modules/nop-metadata`（src/lineage + src/quality 两包 32 测试，四后端绿；scoped SQL-subset AST（Expr 五形态+SelectStmt）+ alias 作用域列→源解析（未限定多表 unresolved 不猜测）+ transformType direct/aggregated/derived 三值 + CTE 递归穿透（嵌套+兄弟）带 resolving 环路守卫 + WITH RECURSIVE/空/多语句/非 SELECT/闭集外子句显式错误 + LineageEdge 九字段边集投影（无内存图）+ tag_propagation 定点迭代闭包 + NopMetaQualityRule 闭面 + judge 四态 PASS/FAIL/ERROR/SKIP（全携 actual/expected/message）+ reconcile 四态钉死规则（DEFAULT_CANDIDATE_LIMIT=50 截断）+ 语义层 Measure/Dimension/SemanticType 最小三面；元数据存储/血缘可视化/质量 DSL+调度告警评分/治理界面=宿主，闭裁决 (f)）；nop-engines-formats WI14 |
| `nop-stream` | 流处理：GraphIR/normalize/算子/CEP/流 SQL 前端（core 优先；runtime/checkpoint/rocksdb 属宿主） | `nop-core`（WI15 交付实态：四包实测零 import——指纹哈希为 src/model 包内手写 SHA-256+键序 canonical JSON（不依赖 @crypto），normalize 输入以原生 XNode 声明树投影承载（上游 XNode 来自 nop-serialization，**不声明**，WI11「声明未消费」口径登记），闭裁决 (f)） | `docs/moonbit-guide/05-nop-platform/stream-engine.md`；盘点；**已交付** `modules/nop-stream`（model/normalize/op/cep 四包 41 测试，四后端绿；GraphIR 17 文件模型族 structs + GraphIRFingerprint ir-fp-4 hashFace 结构投影（inputs 保边序/patterns 除 bean/requirements 排序）+ StructuralParamClassification v2 fail-closed + GraphIRRuntimeFace 确定性派生（六族 stateName）+ GraphIRContracts typed 校验 + GraphIRBuilder + JoinType/JoinMatch/JoinSideRecord；normalize 纯函数（keyBy 摊平扇出/命名流绑定/虚拟 window/端点合同/cep pattern registry/canonical 排序，上游唯一实现在 nop-stream-flow 非 core——计划口径订正）；5 纯算子 + 8 接口/标记形状 + TimeWindow/GlobalWindow；CEP 模式代数 + 9 条件类型 Cond 投影 + DeweyNumber 版本化 + SharedBuffer 纯内存投影 + NFA 单事件步 + AfterMatchSkipStrategy 族 + compile_nfa 链编译；流 SQL 前端整体 CUT（闭裁决 (e)），runtime/checkpoint/rocksdb/connectors/执行线程=宿主）；nop-engines-formats M5-WI15 |
| `nop-report` | 报表模型/表达式/布局（Excel/PDF/DOCX 渲染接 `nop-excel`/`nop-pdf`/`nop-ooxml`） | `nop-core`、`nop-record`、`nop-excel`、`nop-pdf`、`nop-ooxml`、`nop-xlang`（表达式） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；盘点 |
| `nop-datav` | Dashboard/Screen/AlertRule/ReportTask 配置模型与快照 | `nop-core`（WI16 交付实态：包级实测零 import——模型面无 XNode/serialization 消费，布局内容 JSON 解析为 src/model 包内手写最小解析器，WI11「声明未消费」口径登记，闭裁决 (g)） | `docs/moonbit-guide/05-nop-platform/remaining-modules.md`；盘点；**已交付** `modules/nop-datav`（src/model 单包 14 测试，四后端绿；四配置模型闭面（_templates 17 取 8：Dashboard/Screen/AlertRule/ReportTask + Panel/DashboardTab/DatasetRef/FilterState/ScreenWidget 复合 + 审计族；*Component 字段排除）+ adaptorMode 常量投影 0=HEIGHT_FIRST/10=FULL/20=KEEP + AlertThresholdComparator 纯语义（七算子大小写不敏感、Int64/Double 一致数值投影、between 闭区间、错误三元组显式失败）+ ScreenLayoutParser 显式失败校验（EInvalidScreenLayout/EWidgetUnknownComponent/EWidgetOutOfBounds，重叠不阻断，z 缺省 0）+ 快照投影（snapshotVersion 0=草稿、发布版本须正、publishedVersion↔snapshot 行可校验）+ 结构级校验 + DataError suberror；chart 渲染/评估调度聚合状态运行时/report 7 类+交付导出/主题解析/快照存储与资源版本服务=宿主或后续）；nop-engines-formats WI16 |
| `nop-file` | 文件去重哈希/元数据（上传下载宿主） | `nop-core`（WI17 交付实态：src/model 单包实测零 import——哈希为包内手写 SHA-256（nop-stream 先例移植），WI11「声明未消费」口径登记，闭裁决 (d)） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；盘点；**已交付** `modules/nop-file`（src/model 单包 12 测试，四后端绿；_NopFileRecord 17 字段闭面 PROP_ID 1-17 + prop_name_of_id 闭链 + SHA-256 `compute_file_hash` 小写 64hex 完整性元数据（**非去重查找键**——上游无 hash→fileId 索引）+ originFileId 引用共享去重投影（share_origin/shares_physical_file）+ PendingDedupCleanup 复验四态纯决策（grace 600_000ms、重试上限 3）+ date_dir_path 注入日期纯投影（/biz/yyyy/MM/dd/fileId[.ext]，newPath 守卫显式失败）+ 纯校验面（check_max_size/is_simple_var_name/is_valid_file_ext/octet-stream 缺省/TEMP_BIZ_OBJ_ID/is_hex_hash_64）+ FileErrors 7 码 suberror + FileConstants；上传/下载 IO/存储与清理调度/流式分块哈希/web/dao/app/codegen=宿主，闭裁决 (a)-(e)）；nop-engines-formats WI17 |
| `nop-credential` | 凭证模型/授权判定（OAuth 流程/存储宿主） | `nop-core`（WI18 交付实态：src/model 单包实测零 import——归属判定为注入参数纯函数（UserContext + admin-roles 注入，上游 CredentialConfigs CSV=宿主配置），WI11「声明未消费」口径登记，闭裁决 (d)） | `docs/moonbit-guide/05-nop-platform/reusable-modules.md`；盘点（低-中）；**已交付** `modules/nop-credential`（src/model 单包 22 测试，四后端绿；_NopCredential 15 字段闭面 PROP_ID 1-15（裁决闭集；上游 pin 实测另带 remark 16/scope 17/ownerId 18 超闭面，scope/ownerId 由判定面参数承载）+ _NopCredentialAuth/_NopCredentialUsage/_NopCredentialOauthState 字段面（oauth-state 仅字段面，生命周期=宿主）+ api POJO CredentialData/MaskedCredential/TestResult + CredentialOwnership 判定纯函数（isValidScope L36-38/isUserScope L43-44 NULL≡system/hasLoginUser/isAdmin/isOwner/canSee/writeDenialReason/normalizeEmptyToNull/parse_admin_roles CSV 投影）+ CredentialType 类型面（AUTH_TYPE_* 闭域/OAUTH_RESERVED_FIELD_NAMES 闭集/isOauth2Type/refreshWindowSeconds/CredentialField/OAuth2Metadata）+ saveCredential 纯校验五序（typeName fail-closed/name/fields/scope 归一+isValidScope/oauth2 保留字段拒绝）+ status 缺省 "enabled" + typeList 保留字段可见过滤 + 决策规则（grant scope≠system 拒绝 NopCredentialAuthBizModel L183-187；单条访问不可见→NOT_FOUND fail-closed NopCredentialBizModel L518+）+ CredentialError 十变体 suberror；OAuth 流程/令牌签发加密 KMS/存储 dao/注册表配置加载/web dao app service 编排=宿主，闭裁决 (a)-(e)）；nop-engines-formats WI18 |

### 6.6 文档/格式

| 规划 module | 职责（可移植核心） | 规划依赖（nop module） | 依据/状态 |
| --- | --- | --- | --- |
| `nop-record` | 记录/表格数据模型 + record-mapping 字段变换与条件校验 | `nop-core`、`nop-xlang`（WI23 交付实态：model/mapping 两包实测零 import——mapping 条件按闭裁决 (c) 以一阶闭包注入已交付 nop-xlang 求值器（上游 `when`/`computeExpr`/`valueExpr`/`itemFilterExpr` 均为 IEvalFunction），StdDataType 转换矩阵包内手写移植，WI11「声明未消费」口径登记，闭裁决 (d)） | `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；盘点；**已交付** `modules/nop-record`（model/mapping 两包 15 测试，四后端绿；概念面模型（上游无 IRecord/ITable 具名接口——model/_gen 14 meta 类闭字段集 structs + EvalHook 注入钩子 + RecordTypeMeta `*` 缺省 switch）+ 序列化端口形状 IModelBasedRecordInput/Output trait 投影 + RecordError 5 变体；关键发现：变换执行器 ModelBasedRecordMapping 上游实居 nop-kernel/nop-record-mapping 非 nop-record；mapping 条件=IEvalFunction→注入 nop-xlang 求值器、nop-record switchOnRule peek-match=自建限定谓词 DSL（GET(offset,length)==value + and/or/not 短路 + wildcard + `cond=>resultType` 首中分发，PeekMatchRuleParser 语法移植 + 文本 checker）；FieldMapping 闭面（from/name/alias/mapping/valueExpr/computeExpr/IGenericType/IValueMapper 行引用 `_RecordFieldMappingConfig.java` L26/45/94/108/136/143/186/193/221）+ apply_field 八步序（mapField0 投影，子映射遍历=宿主 ESubMappingHost fail-closed）+ StdDataType.convert 文本转换矩阵（ModelBasedTextRecordDeserializer.java L120-124 子集）；deps 行实消费坐实 RecordTemplateManager.java L11,59 XLang.newEvalScope——模板生成=宿主；XML/XDSL 解析=宿主、codec/=WI24、Excel=WI25、io=宿主，闭裁决 (a)-(e)）；nop-engines-formats WI23 |
| `nop-record-netty` | 二进制 record 编解码（可移植核心=字节编解码；Netty 传输属宿主） | `nop-core`、`nop-record`（WI24 交付实态：src/codec 单包实测零 import——record face 为局部闭面 schema/value 投影、type decider=注入闭包，WI11「声明未消费」口径登记，闭裁决 (e)） | `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；盘点（高）。命名注记（ISS-0022）：名称含实现细节（Netty 属宿主）——**已按命名原则 §3.2 裁决改名交付为 `nop-record-codec`**（上游 `nop-format/nop-record-netty` 9 main java 全为 Netty 传输面、无字节编解码面；真编解码面在上游 `nop-record` codec/serialization，WI24 闭裁决） |
| `nop-excel` | Excel 读写 | `nop-core`、`nop-record`（WI25 交付实态：src/excel 单包实测零 import——CellPosition/CellRange 包内 struct 投影、nop-record 上游 grep-proven 零消费，WI11「声明未消费」口径登记，闭裁决 (c)） | `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；盘点（高）；**已交付** `modules/nop-excel`（src/excel 单包 12 测试，四后端绿；A1 单元格引用 parse/format 面（ExcelCellRef.java L73-108：sheet!range/引号 sheet/$C$2 形/none 标记 + safeSheetName L40-52）+ bijective base-26 列号换算（CellReferenceHelper L38/L71：余 0→26 前插序）+ parsePositionABString L92 + CellPosition 构造器守卫投影（MAX_ROWS=1048576/MAX_COLS=65536）+ CellRange fromABString/toABString/changeSize + UnitsHelper 换算子集（L97/L107/L117 + DEFAULT_CHARACTER_WIDTH_IN_PT=6.5）+ ExcelFontWidth 查表投影（L22/L26）+ BuiltinFormats id↔格式串闭表 verbatim（L64/L68-79/L111/L125，TEXT→@ 别名）+ ExcelDateHelper 日期模式识别（L448-531 正则管线手写镜像 + isInternalDateFormat L538-561 闭域 0x0e-0x16/0x2d-0x2f；ptrn3b 闭集不含数字——`2017年2月7日` 不命中 POI bug 镜像）+ 序列日期↔民用日期（setCalendar L245-263 dayAdjust 1900 闰年 bug 兼容：序列 60→1900-03-01、value>=60→value++、1904 窗口 +1 起点；proleptic-Gregorian 日算术承载 lenient 归一化）+ ExcelErrorValue 8 值枚举面 + ExcelConstants 纯常量 + ExcelErrors ARG/错误码面 + ExcelFail typed 载荷；xlsx zip/XML、POI 运行时、imp/ chart/ renderer/ print/ resolver/ model/_gen、ExcelFormatHelper/DataValidation/ModelHelper/MultiLineConfigParser=宿主，闭裁决 (a)-(d)）；nop-engines-formats WI25 |
| `nop-ooxml` | OOXML 包（docx/xlsx/pptx）解析/生成 | `nop-core`（WI26 交付实态：src/ooxml 单包实测零 import——OPC 闭面常量/URI 面包内自承载，nop-core 上游闭面零触及，WI11「声明未消费」口径登记，闭裁决 (c)） | `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；盘点（高）；**已交付** `modules/nop-ooxml`（src/ooxml 单包 11 测试，四后端绿；OPC 纯逻辑有界闭面（zip/XML 无关，闭裁决 (a)）：PackageRelationshipTypes 关系类型 URI 闭表 verbatim（132 行 interface 常量，CORE_PROPERTIES L36 等）+ ContentTypes MIME 默认表/扩展映射（L34-86/L118-136）+ PackageNamespaces OPC namespace 闭表（L30-50）+ TargetMode 枚举（L11）+ OfficeXmlRelation type/rel/defaultName struct（L13-27，`type`→`rel_type` 关键字改名）+ OfficeConstants NS_*/前缀面（L11-28）+ OfficeErrors ARG/错误码面 verbatim（L34-51；ErrorCode.define 机制=宿主，OoxmlFail typed 投影）+ PackagePartName M1.1/M1.3-M1.10 校验与 case-insensitive 自然序 compare（L433/L449；BigInteger→Int64）+ PackagingURIHelper 语义面（getRelationshipPartName L541/L577 `_rels/.rels` 规则、resolvePartUri L388 相对 target→源 part 目录基 RFC 3986 解析、relativizeURI L257/L377 msCompatible 分支、combine L224/L237 双斜杠空串 quirk、createPartName L445/L460、encode L669/decodeURI L508 UTF-8 合成投影、getFilename 族 L171-199）+ internal/ContentType RFC 2616 media-type 纯解析核（252 行）；zip 容器 OPC 运行时、XNode 绑定 XML 面、docx/xlsx/pptx POI/docx4j 高层模型、markdown 转换器、gen/ Xpl=宿主，闭裁决 (b)/(d)）；nop-engines-formats WI26 |
| `nop-pdf` | PDF 解析/抽取/生成模型（渲染可宿主） | `nop-core`（WI27 交付实态：src/pdf 单包实测零 import——闭面仅 PdfErrors.java L3 + TextlineBlock.java L4（MutableString 投影内建 string 面）两个上游 nop 侧 import，包内只引 core/math（atan2/PI），nop-core 声明未消费 → WI11 口径登记，闭裁决 (c)） | `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`、`remaining-modules.md`；盘点（中-高）；**已交付** `modules/nop-pdf`（src/pdf 单包 19 测试，四后端绿；上游 pin `5b0e96ca…`（HEAD `7baf095f` 祖先亲验，ISS-0045）142 main java（21 个直接 PDFBox import）可移植面：TOC 目录行检测（TocLineDetector.java TOC_ENTRY_RE L19 手写镜像：lazy group1 + [ .]≥2 分隔 + 物理/逻辑 `3-1`/汇编卷 `附件一-1` 三形态 + NaN 守卫「V17」ref 丢弃；V17 作标题时 ref=9 为合法条目）+ TocKeys 键化/双向前缀/锚 RE 面 + v2 OutlineBackfiller backfill L40（整键相等 + 上一物理页窗口 + 原位替换 + depth clamp 1..6）与 v1 TocBackfiller backfill L55（isTocPage≥3/front-20%/maxGap=3 目录带/Figure-样例过滤/tocDepth 深度过滤（numDepth 依赖 raw 尾随空白，截断组退化 indent 判据）/pageOffset off 2..40 四重采纳/单调扫描 extra≤12/claimed-usedLines 去重/页顶兜底/BODY_H1 pass；命中全为插入非替换）+ BackfillOptions/Stats/RoutingDecision/ReconstructHook + outline 三纯模型 + cmp 四比较器（TL L15/YDiff/Line/VOverlap）+ Block 族（ResourcePage simplify L51 + 排序/重编号/find 族 + BaseTable→稠密网格投影）+ HorzLineDetector detect L85 五级排除链 + tabula 六几何基元（Rectangle ILL_DEFINED_ORDER L19/Ruling normalize+nearlyIntersects/PageDims/Pair/QuickSort L41/L48/L59/L79/CohenSutherlandClipping L21/L39 stale-region 语义——scratch 点旧 region 比较镜像，重算会死循环）+ DocumentStats/ImageCensusEntry 聚合 + PdfErrors ARG/8 码面 + PdfFail typed 载体；PDFBox 解析渲染、tabula 抽取运行时、JTS spatial index、snakeyaml writer、verify 金标、pdf 生成 IO=宿主，闭裁决 (b)/(d)）；nop-engines-formats WI27 |
| `nop-svg` | SVG 生成/解析 | `nop-core` | `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；盘点（高） |
| `nop-markdown-ext` | Markdown 扩展 | `nop-core` | `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；盘点（高） |

### 6.7 AI/工具链/协议

| 规划 module | 职责（可移植核心） | 规划依赖（nop module） | 依据/状态 |
| --- | --- | --- | --- |
| `nop-ai` | AI gateway failover/渠道选择/流式切换策略、agent DSL、tool/MCP 契约、RAG 数据模型（LLM HTTP 属宿主） | `nop-core`、`nop-serialization`、`nop-xlang`（**deps 偏差裁决登记**：实仅 import `nop-core`——契约 struct JSON Schema 以 `Value`/struct 承载、agent DSL 降级 struct 契约面，serialization/xlang 无消费需求，README 披露在案） | `docs/moonbit-guide/05-nop-platform/ai-and-tooling.md`、`remaining-modules.md`；盘点；**已提升为正式 module** `modules/nop-ai`（gateway/contract 两包 45 测试，四后端绿；gateway failover 纯逻辑全保真（错误分类 7 值映射矩阵+errorMappings 配置通道+fail-open、三态熔断惰性探活+CooldownEventType、声明序选择+权威 allowCall 复查+fail-loud、流式窗口 N=10/T=1000ms 先到者越窗、指标 12 counter+timer+property 键逐字文本投影）；contract=tool/MCP 契约 struct+RAG 数据模型（InMemory 测试替身）+agent DSL 声明式 struct 契约；LLM HTTP/凭据/扫码登录/MCP 服务端/XDef 文法引擎=宿主降级，上游 `nop-ai` 17 子模块仅结构参照零转写）；M2-WI6 |
| `nop-jq` | jq 查询引擎（纯计算） | `nop-core`、`nop-serialization` | `docs/moonbit-guide/05-nop-platform/ai-and-tooling.md`；盘点（高）；**已提升为正式 module** `modules/nop-jq`（syntax/eval 两包 45 测试，四后端绿；jq 1.7.1 封闭子集文法（评审钉定）+ 流式生成器求值器 + 封闭内建集 28 名 + 错误即值传播（`?`/`//`）+ 值域 nop-core `Value`；降级清单与 VInt/VDec 精度注记见 module README；上游 `nop-tools/nop-jq` 仅结构参照零转写）；M1-WI4 |
| `nop-code` | 多语言代码索引/执行流/图分析 | `nop-core`（**声明未消费**——预留边，README 披露在案）、`nop-graph`、`nop-xlang`、`nop-xpl` | `docs/moonbit-guide/05-nop-platform/ai-and-tooling.md`；盘点（高）；**已提升为正式 module** `modules/nop-code`（index/analysis 两包 15 测试，四后端绿；XLang 表达式级单元封闭索引模型 Unit/Symbol/Ref/CallEdge（适配器锚=nop-xpl parse_expr_text 复用 + 调用层回退适配器偏差面）、调用图 InMemoryGraph edge_type=calls + 显式入口 BFS 可达性 + 死代码补集 + SCC 环/拓扑序；上游 nop-code 仅索引模型结构参照零转写，lang-* 适配器/类函数字段级 kind/span/增量/流敏感/入口启发/CLI/字节码=降级清单见 module README）；M2-WI5 |
| `nop-codec` | 通用字节级编解码工具（长度前缀/varint/校验和等纯计算） | `nop-core（声明未消费——两包零消费其面，预留边；WI8 对账实测登记）` | `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`、`hosts-and-runtime.md`；盘点（高）；**已提升为正式 module** `modules/nop-codec`（prims/frames 两包 13 测试，四后端绿；varint 双形向量/CRC32 0xCBF43926/Adler 0x11E60398、长度前缀帧 UNDETERMINED_LENGTH(-1)/CORRUPTED_FRAME(-2) 契约投影；GZip/Deflate=宿主压缩库降级、ByteBufHelper=宿主 I/O 降级）；M1-WI1 |
| `nop-http` | HTTP 请求/响应协议模型、文件上传/断点续传协议语义（传输宿主 `moonback`/`async`） | `nop-core（声明未消费——预留边，README 披露在案）`、`nop-codec` | `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`；盘点（中） ；**已提升为正式 module** `modules/nop-http`（model/transfer 两包 22 测试，四后端绿；上传 BINARY/BASE64_FORM 双模式、续传决策表 a-g、五层校验链、C3-005/C6-013；deps 偏差 vs 原规划 nop-serialization→nop-codec 已裁决登记）；M1-WI2 |
| `nop-duckdb` | DuckDB 分析层可移植面：SQL 文本生成、CSV/Parquet 解析、结果集模型（引擎宿主） | `nop-core`、`nop-serialization`（**deps 偏差裁决登记**：实仅 import `nop-core`——CSV/结果集/SQL 文本纯逻辑面无序列化需求，README 披露在案） | `docs/moonbit-guide/05-nop-platform/remaining-modules.md`；盘点（中，部分可移植）；**已提升为正式 module** `modules/nop-duckdb`（sqlgen/tabular 两包 29 测试，四后端绿；上游锚定 SQL 语句信封 8 形逐字 + 综合构建器/CSV RFC4180 完整面 + 闭合集类型推断 + 结果集模型；Parquet=评审裁决显式降级归宿主引擎域；M1-WI3） |

> 协议编解码：`nop-mqtt-codec` 首批；后续 IoT 协议（Modbus/OPC-UA/CoAP 等）按各自需求另立 `nop-<proto>` 或并入协议域 module（尚未立项）。`nop-tools` 的 AST lint/refactor/tree-sitter 运行时仍在平台工具链候选，按优先级另行立项（上表 `nop-code` 已列规划行，不再"另行立项"表述）。

### 6.8 宿主绑定面（不单独立 MoonBit module）

Spring/Quarkus 宿主适配、HTTP server/gateway、Netty/Vert.x/socket、JDBC/SQL 传输、集群选主/服务发现/限流、消息（Kafka/Pulsar）、文件/OSS/SMS/email 集成、可观测导出器（Micrometer/OTel exporter）、ECharts/Canvas2D 渲染、AMIS/Flux UI 渲染等属**宿主绑定面**，由 MoonBit 宿主生态（`moonback`/`rabbita`/`warren`/`moonbitlang/async`/`postgres.mbt` 等）或既有 TS/JVM 侧承担，不映射为 `nop-*` module（可移植的协议/模型部分已列在上方相应 module 中）。

### 6.9 关联项目（不在 nop 平台 module 清单）

- `nop-chaos-flux`（TS/React 低代码渲染器）：UI 渲染保持 TS/React；纯内核（kernel/UI 分层、状态模型、表达式编译器、测试迁移）若移植属**独立 roadmap**，另行命名/立项，不混入 `nop-*` 平台 module 清单。
- `nop-app-erp` / `nop-app-iot`：应用项目，业务域模块（凭证、成本、库存、CEP、IoT 连接等）不在平台库清单；其可复用引擎（`nop-state-machine`、`nop-delta`、`nop-mqtt-codec`、`nop-timeseries-query`）已列入首批。
- 其余 `examples/{basics,c_ffi,concurrency,errors,js_interop,packages,parser_walkthrough,registry,testing,traits}` 是语言特性/工具链演示，不是 Nop 候选 module，留在根参考 module。

注：`nop-timeseries-query` 的 SqlDesc/Value 统一决定见 §2 注（目标依赖 `nop-core`+`nop-eql`）。

## 7. 依赖实测核对（源码证据）

按 `moon.pkg` 的 import 块逐包核对（2026-12-25）：

| 原型包（现位于参考 module） | 非 core import | 结论 |
| --- | --- | --- |
| `examples/prototypes/value_and_errors` | 无（仅 `moonbitlang/core/json`） | 零 nop 依赖 → `nop-core` 自立 |
| `examples/prototypes/eql_subset` | `@vae`（WI18 起 `entropy-cloud/nop-core/value`；此前为本地 `value_and_errors`） | → 依赖 `nop-core` |
| `examples/prototypes/enum_vm` | 无 | 现零依赖；目标 `nop-xlang` 按 §4 方案①收敛落地（依赖 `nop-core/value`） |
| `examples/prototypes/delta_merge` | 无 | → 零 nop 依赖 |
| `examples/prototypes/state_machine` | `@vae`（WI18 起 `entropy-cloud/nop-core/value`；此前为本地 `value_and_errors`） | → 依赖 `nop-core` |
| `examples/prototypes/ts_query` | 无 | → 零 nop 依赖（自持 SqlDesc/SqlValue/Dialect） |
| `examples/prototypes/mqtt_codec` | `moonbitlang/core/json`、`moonbitlang/core/encoding/utf8` | → 零 nop 依赖 |
| `examples/web/graphql_schema` | 无 | → `nop-graphql-schema` 自立；**WI18 已整包删除**（7 文件与 module 逐字节同，指南引用已改指 module） |
| `examples/web/graphql_exec`（WI18 切换后） | `@vae`、`@eql`、`@gql`、`@gqlx`（nop-graphql-exec）、`@pgx`（nop-postgres）、`moonbit-community/postgres/{client,pgpool}`、`moonbitlang/async`（wbtest）、`core/env` | 拆分后 `nop-graphql-exec` 取 `querydoc/validate/registry/exec`（用 `@vae`/`@gql`/`@pgpool`）；`adapter.mbt` + `db.mbt` → `nop-postgres`；`users.mbt` 留示例；测试拆分见下方基线表 |
| `examples/web/pg_crud`（WI18 切换后） | `@vae`、`@eql`、`@pgx`（nop-postgres）、`moonbit-community/postgres/{client,pgpool}`、`moonbitlang/async`（wbtest/main）、`core/env` | `sqldesc_demo` 通用适配函数 + `db.mbt` 连接助手 → `nop-postgres`（`graphql_exec/adapter.mbt` + `graphql_exec/db.mbt` 合并）；`sqldesc_demo` 的 demo 函数、`users.mbt`、`main` 留示例 |

可复跑命令（只读）：

```bash
cd /Volumes/data2/app/nop-moonbit
for d in examples/prototypes/*/ examples/web/graphql_exec/ examples/web/pg_crud/; do
  echo "== $d"; grep -E '^\s*"[^"]+"' "$d/moon.pkg" 2>/dev/null; done
grep -rn "@vae\.\|@eql\.\|@gql\." examples/prototypes examples/web | head
```

既有示例测试基线（2026-12-24 实测）与可移植性：

| 来源（示例包/原型） | 测试数（示例内） | 后端基线 | 可移植到发布 module 的测试 |
| --- | --- | --- | --- |
| `value_and_errors` | 17 | 四后端通过 | 17 个可迁入 `nop-core`（按 §2 拆到 `value`/`error` 子包） |
| `eql_subset` | 13 | 四后端通过 | 13 个可迁入 `nop-eql`（`@vae` import 改指 `nop-core`） |
| `enum_vm` | 10 | 四后端通过 | §4 方案①已登记：作为 `nop-xlang` 基线，测试向量按 §4 收敛映射表改写为 nop 语义 |
| `delta_merge` | 8 | 四后端通过 | 8 个可迁入 `nop-delta` |
| `state_machine` | 11 | 四后端通过 | 11 个可迁入 `nop-state-machine` |
| `ts_query` | 9 | 四后端通过 | 9 个可作 `nop-timeseries-query` 起点；按 §2 注统一 SqlDesc/Value 时更新断言类型 |
| `mqtt_codec` | 10 | 四后端通过 | 10 个可迁入 `nop-mqtt-codec` |
| `graphql_schema` | 20（示例副本已随 WI18 删除） | wasm/wasm-gc/js/native 20/20 | 20 个已迁入 `nop-graphql-schema`（同源测试由 module 拥有） |
| `graphql_exec` | 3（WI18 后；原 7 中 4 个离线测试随示例 import 切换移除，module 侧拥有同源离线覆盖 7 个） | native/wasm 真库 3/3 | **仅 2 个可原样迁入 `nop-graphql-exec`**：`querydoc parser`（L42）与 `registry`（L138）离线自包含；`validator`（L80）与 `check_root_resolvers`（L155）依赖 `users.mbt` 的 `users_schema_text` → 测试改自带 schema 文本 fixture 后可作离线单测；3 个 live 测试（L195/L313/L379）依赖 `users.mbt`（`make_users_registry`/`ensure_users_schema`）与 `db.mbt` `with_pool`，属示例级不随模块迁。**提升后须新写**校验器/执行器/注册表的离线单测，不能声称原 7 个测试通过即覆盖新 module |
| `pg_crud` | 9（WI18 后调用点切发布面，测试数不变） | native/wasm 真库 9/9 | **0 个可原样迁入 `nop-postgres`**：全部依赖 `db.mbt` 的 `with_pool`/`with_client`，其中 1–8 还依赖 `users.mbt`；`nop-postgres` 提升时须新写适配层单测（placeholder 重写、`DecText`/`NumericDec`、`box_value`/`unbox_row`、`exec_values`）并保留示例级真库集成验证 |

> 说明：上表数字是示例包内测试数（2026-12-24 实测）；`graphql_exec`/`pg_crud` 的既有测试大部分属于示例层（含 users/demo/真库接线），不能当作新发布 module 的现成测试基线（详见上表可移植列）。原型当前是参考 module 内的普通 package（无独立 `moon.mod`）；上表的 module 依赖是提升后的 `moon.mod` `import` 目标，不是现状 `moon.pkg` 的 import 写法；跨原型 import 需转换成 module 依赖声明（见规范 §4.3）。
