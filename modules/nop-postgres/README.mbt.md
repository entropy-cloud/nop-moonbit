# nop-postgres

`entropy-cloud/nop-postgres` 是 nop 平台 MoonBit 移植的 SqlDesc→PostgreSQL 适配 module：通用 `?`→`$n` 占位符重写、统一值模型 `Value` 装箱/解箱、`DecText`/`NumericDec` 双向 numeric codec、统一适配错误类型 `PgAdapterError`，以及去重合并的 pool/client 连接助手（承 W7 `pg_crud` 与 W10 `graphql_exec` 两份示例实现）。

## 职责

- 占位符重写（`rewrite_placeholders`）：通用 `?`→`$n`（W3 §6.3 缺口①），单引号 SQL 字符串字面量内跳过；SqlDesc `gen_sql` 恒产出 `?`、值永不进文本（INV-S6）。
- Value 装箱/解箱（`box_value`/`box_args`/`unbox_row`）：VNull/VBool/VInt/VStr/VDec ↔ `&@client.ToSql` 装箱；按 shape（每列期望变体）逐列解箱回 `Value`；VList/VMap 显式拒绝（W3 §6.3 缺口②③裁决）。
- numeric codec（`DecText`/`NumericDec`）：postgres.mbt 无 numeric(oid 1700) 内建 codec——出口侧 VDec 走 Text codec（`DecText`，ToSql），入口侧 numeric 走 FromSql（Text 文本解析 + Binary base-10000 位组解码，wire 布局 ndigits(u16)+weight(i16)+sign(u16)+dscale(u16)+digits(u16*n)）。`double_to_dec2` 做 Double→scale 2 定点收窄。
- SqlDesc 执行链（`query_sqldesc`/`exec_values`）：Select → `gen_sql(Postgres)` → `?`→`$n` → 装箱 → 真库查询 → 按 shape 解箱；参数化写路径（原生 SQL 文本 + Value 绑定，值永不进文本）。
- 连接助手（`parse_pg_url`/`PgTarget`/`pool_config`/`client_config`/`with_pool`/`with_client`）：`postgres://user@host:port/db` 最小解析（无 password/options 面）；`ssl_mode=Disable` REQUIRED（W3 §1.2：`Config` 默认 VerifyFull 对明文服务器 `ready()` 立即失败）；pool/client 必须跑 standalone async 调度器（`moonbitlang/async`，W7 §8.1）。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-postgres`），单包 3 文件（按功能拆分）：

- `codec.mbt`：numeric/Dec codec 面（`DecText`/`NumericDec`/`double_to_dec2` 与私有 `numeric_binary_to_dec`）。
- `adapter.mbt`：Value 装箱/解箱与 SqlDesc 执行链（`box_value`/`box_args`/`rewrite_placeholders`/`query_sqldesc`/`unbox_row`/`exec_values`）。
- `connection.mbt`：统一错误类型与连接助手（`PgAdapterError`/`PgTarget`/`parse_pg_url`/`pool_config`/`client_config`/`with_pool`/`with_client`）。

依赖：`entropy-cloud/nop-core`（`value` 子包统一 `Value`/`Dec`，别名 `@value`）、`entropy-cloud/nop-eql`（SqlDesc `gen_sql`/`Dialect`/`Select`，别名 `@eql`）、`moonbit-community/postgres`（client/pgpool/protocol 子包）、`moonbitlang/async`（standalone 任务组）。

## PgAdapterError

```
pub suberror PgAdapterError {
  Invalid(String)
}
```

- 统一承接原两套示例错误类型（`GqlExecError::Invalid`、`PgCrudError::Invalid`）的全部 raise 点：URL 解析、numeric codec、装箱/解箱拒绝。
- 连接/协议失败不经本类型：postgres.mbt 的 `ClientError`（suberror）由 driver 直接透传，适配层不包一层。

## 配置面

无演示常量与 env 键（原 `DEFAULT_PG_URL`/`PG_EXEC_URL`/`PG_CRUD_URL` 不进发布面）：调用方显式传 URL。示例级 live 测试的 `NOP_PG_LIVE_TESTS` env 门控属 examples 测试管线（WI18 归口），模块自身无 env 面。

## 后端矩阵

native + classic wasm（wasmrun/moonrun 宿主 socket/TLS）。wasm-gc/js 不编译本 module（`moon.pkg` `supported_targets = "native+wasm"` 上游声明）——postgres 驱动 I/O 链在这两个后端无编译面。

## 覆盖边界（live 面）

`@client.Row` 与 `@pgpool.GenericClient`/`Pool` 无法离线构造：`query_sqldesc`/`unbox_row`/`exec_values`/`with_pool`/`with_client` 的会话/行对象路径不在离线单测覆盖内，属示例级 live 面——由 `examples/web/pg_crud`（9）与 `examples/web/graphql_exec`（3）的 live 测试（`NOP_PG_LIVE_TESTS=1` 门控，真库）承担。离线单测覆盖纯函数面：`rewrite_placeholders`（含字面量内 `?` 不重写）、`DecText` ToSql（format/accepts/Text 编码）、`NumericDec` FromSql（Text 解析 + Binary 手工构造 wire 字节解码）、`box_value`/`box_args`（装箱变体与 VList/VMap 拒绝）、`double_to_dec2`、URL 解析与 pool/client config 纯面。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树（native+wasm 目标本 module）
cd modules/nop-postgres && moon test --target all      # 成员级
```

包内白盒测试（`src/adapter_wbtest.mbt`、`src/connection_wbtest.mbt`）。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。
