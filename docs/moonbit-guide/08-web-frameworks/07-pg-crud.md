# 示例：postgres CRUD（真实 PostgreSQL 实证）（W7 / M2-WI7）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` W7（W5 裁决落地示例）
> Related: [03-data-access.md](03-data-access.md)（§1–§4 API 事实 + §6 缺口清单）、[05-recommended-architecture.md](05-recommended-architecture.md)（§4/§6/§7.2 裁决）、[06-minimal-http.md](06-minimal-http.md)（W6 先例：包形态/wbtest 形/module 级测试口径）、`docs/plans/web-frameworks/2026-12-24-1400-w7-pg-crud-plan.md`
> Status: ✅ 已交付（验收以 roadmap 勾选为准）
> 方法纪律：示例代码为本文的一手事实；postgres.mbt API 以 `moon add` 实际解析版本（`moonbit-community/postgres@0.1.4`，2026-12-24 mooncakes registry，与 W3 记录的语料 HEAD 一致）为准并实测编译/运行通过；后端矩阵全部为 `moon test` per-target 实测结果，非推断。**本 WI 是 porting-difficulties WI10 mock-only 缺口登记后的首个真库实证交付——全部测试断言真实 PostgreSQL 状态，无 mock。**

## 1. 交付物与目录结构

```
examples/web/pg_crud/
├── moon.pkg            # pkgtype executable；supported_targets = "native+wasm"；
│                       # import postgres client/pgpool/protocol + core buffer/utf8/env
│                       # + standalone async（§8.1，任务组必须用 postgres 同源调度器）
│                       # + 本仓库 @vae（Value/Dec）与 @eql（Select/SqlDesc）
├── db.mbt              # PG_CRUD_URL 解析（缺省 postgres://abc@127.0.0.1:5432/web_frameworks_w7）、
│                       # pool/client Config（ssl_mode = Disable）、with_pool/with_client 生命周期模板
├── users.mbt           # ensure_schema / insert($1..$4 参数化 + returning id::int8) /
│                       # get_by_id / list_paged($1::int8 offset $2::int8) / update / delete / count
├── sqldesc_demo.mbt    # SqlDesc 读路径演示：Select(`?`) → gen_sql → `?`→`$n` 重写 →
│                       # Value 装箱 &ToSql → 真库执行 → FromSql 解箱回 Value；
│                       # DecText（VDec 写侧 Text codec）+ NumericDec（numeric 读侧自定义 FromSql）
├── tx_demo.mbt         # 事务三分支：pgpool with_transaction Ok 提交 / Err 回滚；
│                       # client 端回调 raise → rollback；client 端 CommitRolledBack（§4.3 路线）
├── main.mbt            # async main：建表 + 插入 + 分页读 + SqlDesc 链 live smoke
└── pg_crud_wbtest.mbt  # 9 个 async test（真库集成，逐操作 ≥2 断言 + 边界 + 隔离策略）
```

根 `moon.mod` import 块（`moon add moonbit-community/postgres` 的全部变更，另补 §8.1 的 async import）：

```moonbit
import {
  "moonbitlang/moonback@0.10.0",
  "moonbit-community/postgres@0.1.4",
  "moonbitlang/async@0.22.5",
}
```

**依赖坐标**：`moon add moonbit-community/postgres` 实际解析 **0.1.4**（2026-12-24 registry，与 W3 语料取证版本一致，无漂移）。0.1.4 自身依赖 standalone `moonbitlang/async@0.22.5`（其 `moon.mod` import 块）。

## 2. 连接配置与运行命令

- 连接串经环境变量 `PG_CRUD_URL` 注入，代码缺省 `postgres://abc@127.0.0.1:5432/web_frameworks_w7`（`@env.get_env_var`，core/env）；解析器只收 `postgres://user@host:port/db` 形（示例面最小化，其余形状拒绝）。
- **`ssl_mode = Disable` 是硬要求**：`Config::Config` 默认 `ssl_mode = VerifyFull`（`client/config.mbt`），对非 TLS 本地服务器在 `ready()` 即失败（W3 §1.2）。本地 trust 集群必须显式 Disable——本示例在 `pool_config`/`client_config` 两处均显式设置。
- 生命周期模板（承袭 W3 §8 / upstream README quick start）：`create → group.spawn(no_wait=true, () => executor.run()) → ready() → 业务 → pool.close()/client.shutdown() + task.wait()`；`client.close()` 同步幂等放 `defer`。
- 运行与验证（全部实测，2026-12-24）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
cd examples/web/pg_crud
moon run --target native .                                 # live smoke
moon check --deny-warn                                     # exit 0
moon test --target native -p entropy-cloud/nop-moonbit/examples/web/pg_crud   # 9/9 全绿
moon test --target wasm   -p entropy-cloud/nop-moonbit/examples/web/pg_crud   # 9/9 全绿（moonrun）
```

- **真库环境登记**：PostgreSQL 17.9（Homebrew postgresql@17）监听 127.0.0.1:5432，本地 trust 连接（用户 abc 无密码），专用库 `web_frameworks_w7`（owner abc）。测试直连该库。
- **psql 独立复核（防「测试绿但没写进库」）**：proof 测试向专表 `pg_crud_proof` 写入 marker 行后，psql 侧独立查询实测输出：

```
 id |     name     | age | active | balance
----+--------------+-----+--------+---------
 13 | w7-proof-row |   7 | t      |   99.00
 12 | w7-proof-row |   7 | t      |   99.00
 11 | w7-proof-row |   7 | t      |   99.00
(3 rows)
```

- live smoke（`moon run --target native .`）：`inserted id=1` / `paged rows=1` / `sqldesc demo values=4`。

## 3. 表结构与操作清单

users 形表（测试各自唯一表名落地同构 schema；列型刻意覆盖 SqlDesc 演示的类型面）：

```sql
create table if not exists <table> (
  id serial primary key,
  name text not null,
  age int8 not null,
  active boolean not null default true,
  balance numeric(12,2) not null
)
```

| 操作 | SQL 形态 | 断言（真库状态） |
| --- | --- | --- |
| ensure_schema | `create table if not exists`（幂等） | 插入/查询正常返回即证 |
| insert | `insert ... values ($1,$2,$3,$4) returning id::int8 as id` | 字段 roundtrip 相等；id > 0 |
| get_by_id | `select id::int8, name, age, active, balance::text where id = $1::int8` | 字段相等；**不存在的 id → None** |
| list_paged | `order by id limit $1::int8 offset $2::int8` | 首页/中页行序；**offset 越界 → 空页** |
| update | `update ... set name=$1, age=$2 where id=$3::int8` | affected=1 + 读回相等；**不存在 id → 0 行** |
| delete | `delete from ... where id = $1::int8` | affected=1 → count=0；**重复 delete → 0 行** |
| 事务 Ok | pool `with_transaction` 回调 `Ok` | 提交后跨 checkout 可见 + count=1 |
| 事务 Err | pool `with_transaction` 回调 `Err` | **回滚后数据未变**（count=0） |
| client raise | `with_transaction` 回调 raise | 回滚 + 原错误到达调用方 + 数据未变 |
| CommitRolledBack | 手动 commit over aborted tx（§4.3） | 命中 `ClientError::CommitRolledBack` + 数据未变 |

测试隔离策略：**每测试唯一表名**（`wb_users_<场景>`，先 drop 后 create），避免 W6 登记的 module 级并跑互相污染；跨测试持久数据只进专表 `pg_crud_proof`（供 psql 复核）。

## 4. 事务三分支实测

### 4.1 pgpool `with_transaction`（`Result[T,E]` 形）

Ok 分支回调返回 `Ok(id)` → 自动 COMMIT；Err 分支回调返回 `Err(msg)` → 自动 ROLLBACK。两分支均断言真库终态（提交可见 / 回滚无痕），与 W3 §2.3 语义一致。

### 4.2 client 端回调 raise → rollback

`Client::with_transaction` 回调内 raise（示例自定义 `PgCrudError`，见 §8.4）→ scope errdefer 回滚、原错误原样到达调用方；断言 `count = 0`（数据未变）。W3 §3.2 errdefer 语义实测成立。

### 4.3 `CommitRolledBack` 分支的可观测路线（本文实测要点）

W3 §3.2 规则 4：commit 请求收到 tag=`"ROLLBACK"` → `CommitRolledBack`。实测确定**可达路线**：事务内用 `Transaction::execute`（portal 执行、不留 RowStream）触发 SQL 错误使服务端 abort 事务，**吞掉该错误**后显式 `tx.commit()`——服务端对 aborted 事务的 COMMIT 应答 ROLLBACK tag，驱动报 `CommitRolledBack`，数据未变。

两条**不可达/歧义路线**实测否决（upstream `client/transactions.mbt` finish() 源码级定位）：

1. **经 `tx.query(...)` 流触发错误再 commit**：即使 `collect()`/`finish()` 已吞错，`finish()` 的 `cleanup_child()` 仍以 `cleanup_error` 记账 → commit 请求**静默降级为 rollback** 且末尾重抛原 Database 错误——永远到不了 tag 检查（`must_rollback = cleanup_error || unfinished_child` 分支，transactions.mbt L700-704/L777-782）。这正是 W3 §3.2 规则 3「降级裁决」的实测体现。
2. **事务内先 `tx.execute("commit")` 再 `tx.commit()`**：driver 把内层 COMMIT tag 视为事务收口，外层 commit() 静默正常返回（无 CommitRolledBack）——歧义路线，否决。

W3 §3.2 规则 4 原注释「server 自行回滚，如 DEFERRABLE 等待中被杀」的场景需要外部 kill，非本示例可确定性复现；aborted-transaction 路线即规则 4 的确定性等价路径。

## 5. SqlDesc 读路径绑定演示（W5 §7.2 裁决落地）

演示链（`sqldesc_demo.mbt`，真库闭环）：

```
eql_subset Select（`?` 占位符，values : @vae.Value，INV-S6）
  → gen_sql(sel, Dialect::Postgres) → SqlDesc{ sql, values }
  → qmarks_to_dollars：`?` → $1..$n 逐位重写（单引号字符串字面量跳过）
  → box_value：VNull→T? None / VBool→Bool / VInt→Int64 / VStr→String /
               VDec→DecText（自定义 Text codec）/ VList|VMap→raise（W3 §6.3 ②③）
  → pool.query_all（真实库）
  → unbox_to_value：按列型期望从 Row 解箱回 @vae.Value（VDec 经 NumericDec）
```

测试断言：解箱回的 `VStr("rich")/VInt(50)/VBool(true)/VDec(250000,2)` 与写入值全等；重写前文本含 `?` 且 values 长度 2（值不进 SQL 文本），重写后含 `$1`/`$2` 且无 `?`；VList/VMap 装箱按预期 raise（缺口现场演示而非静默）。

**完整通用 `?`→`$n` 适配器（PgDriver）仍留 W10**（W5 §7.2 优先于 §4.2 的裁决，Decision 已记录于计划）；本 WI 只交付「roadmap 验收原文：SqlDesc 绑定经 Value 出口」的最小读路径演示。

### 5.1 VDec 的 numeric 缺口现场解法（W3 §6.3 ①）

postgres.mbt 无 numeric（oid 1700）内建 codec。本示例双向自解：

- **写侧 `DecText`**：upstream `sqldata.mbt` L44-50 的自定义 Text codec 惯用法——`format` 返回 `WireFormat::Text`、`to_sql` 写 `dec_to_string` 的 UTF-8 字节、`accepts` 恒真（未类型化参数由服务端按上下文推断为 numeric）。
- **读侧 `NumericDec`**：`impl FromSql` `accepts` 查 `oid == 1700`；Text wire 直接 `dec_parse`；**Binary wire（驱动默认请求格式）按 base-10000 位组自解**——实测该 wire 载荷头为 **16 位窄化变体**：`ndigits(u16) + weight(i16 符号扩展) + sign(u16, 0x4000=负) + dscale(u16) + digits(u16×n)`（与标准 4 字节字段 numeric binary 头不同；已对 2500.00 与 99.00 两值交叉验证）。此为对 upstream 未文档化 wire 行为的实测登记，若上游后续补 numeric codec 应以官方实现为准重验。

## 6. 后端矩阵（per-target 实测，2026-12-24）

| 目标 | 结果 | 实测原文 |
| --- | --- | --- |
| native | ✅ 全绿 | 包级 `moon test --target native -p …pg_crud` → `Total tests: 9, passed: 9, failed: 0.`；module 级（W6 先例口径，从包目录运行）→ `Total tests: 126, passed: 124, failed: 0, unsupported: 2.`（2 unsupported 为仓库既有 examples/basics panic 用例，非本包） |
| classic wasm（moonrun 宿主） | ✅ 全绿 | 包级 → `Total tests: 9, passed: 9, failed: 0.`；module 级 → `Total tests: 125, passed: 125, failed: 0.`。socket/TLS 走 moonrun 宿主导入（W3 §4 第 2 条）实测成立——**真库连接在 wasm 后端跑通** |
| wasm-gc | ❌（未实测 live，按上游声明与 W3 §4 根因链） | postgres client/pgpool `supported_targets = "native+wasm"`，async 的 wasm 分文件仅 `["wasm"]`；本包 `moon.pkg` 同声明收窄，wasm-gc 不在编译面 |
| js | ❌（未声明） | 同上，矩阵行保持 W5 §6 原判 |

本包 `moon.pkg` 显式声明 `supported_targets = "native+wasm"`（消除 moon 对「依赖声明 targets 而本包未声明」的告警）。

## 7. 与 W3 §6 缺口清单的逐条对照（本 WI 实际踩到的）

| W3 缺口 | 本 WI 遭遇 | 处置 |
| --- | --- | --- |
| §6.1 ① `?`→`$n` 重写 | **踩到**：postgres 只认 `$1..$n` | 最小读路径演示落地（§5）；完整适配器留 W10（Decision） |
| §6.1 ③ 同步 Driver vs 全 async | 未踩（本 WI 未接 Driver trait） | 留 W10 |
| §6.1 ④ `execute` UInt64 窄化 | 遇（affected-row 全 UInt64） | 示例按原类型断言 `1UL`/`0UL`，窄化语义留 W10 |
| §6.3 ① numeric 无内建 codec | **踩到**（本 WI 核心演示） | 双向自解：写 Text codec（惯用法）+ 读 Binary/Text FromSql（§5.1）；正式 codec 留 W10 |
| §6.3 ② VList 异质数组 | **踩到**：装箱无同质 T 可选 | `box_value` 现场 raise 演示；W10 |
| §6.3 ③ VMap/结构化 | **踩到**：同上 | 同上 |
| §6.3 ④ 跨库 Bool 不对称 | 未踩（本 WI 单驱动 postgres） | 留 W10 类型矩阵 |
| §6.3 ⑤ 时间类型双端缺口 | 未踩（表无时间列） | 留 W10 |

## 8. 新发现登记（本文一手实测，供 W8/W10/W11 复用）

1. **standalone/core 双 async 混用是硬崩溃而非类型错**：postgres.mbt 0.1.4 绑 standalone `moonbitlang/async@0.22.5`；若任务组用 `moonbitlang/core/async` 的 `with_task_group`（W6 moonback 骨架同款），`pool.ready()` 在 `Completion::wait → Queue::get → current_coroutine()` 处 `PanicError`（unwrap None，SIGABRT）——standalone 调度器在 core/async 协程上下文里没有 current coroutine。修复：任务组改用 standalone async（包 import `"moonbitlang/async" @async`，module import 块补 `moonbitlang/async@0.22.5`）。W5 §3 N1「standalone async 混用是真实风险面」由类型级风险实测升级为运行时崩溃级证据；W8 fullstack（moonback=core/async + postgres=standalone async）装配时**同一进程内两套调度器并存**的边界必须在 notes 里显式裁决。
2. **参数类型按服务端推断做 accepts 检查**：`where id = $1`（serial→int4）绑 `Int64` 参数在 Bind 前本地 `WrongType`；未类型化参数的 `Int64` 只接受 int8。解法：显式 SQL cast（`$1::int8`、`limit $1::int8 offset $2::int8`）对齐 Value/Int64 的类型面。W10 适配器需把「Value 变体 → 列型 cast」纳入生成规则。
3. **`Row::get_text(_name)` 不能读 Binary 格式列**（`WrongType`）；读非常量文本列的可靠形是服务端 cast `balance::text` + `String` FromSql（`is_text_type` 接受 text/varchar）。
4. **`ClientError` 是 `pub suberror`**——包外只读、不能构造其变体；示例侧错误统一走本地 `PgCrudError`（`Invalid/ExpectedRow`）。
5. **工具口径复录（承袭 W6）**：`moon test` 从包目录运行是 module 级全量；包级结果以 `-p entropy-cloud/nop-moonbit/examples/web/pg_crud` 显式圈定。wasm 目标经 moonrun 宿主跑通（`moon test --target wasm` 全绿），无 module 级污染（126/125 行 total，0 failed）。

## 9. W5 §7.2 对应与移交

| W5 §7.2 要点 | 落地 |
| --- | --- |
| 连接模板 `Pool::create` + executor + readiness | §2 模板，`with_pool` 封装 |
| 业务访问走 `with_session`/`with_transaction` | 普通方法 = 自动 checkout（内部 `with_session`）；事务三分支显式走 `with_transaction`（§4） |
| 事务三分支（Ok/Err/CommitRolledBack） | 全部落库（§4.3 路线实测补全） |
| 读路径 SqlDesc 投影 + VDec Text codec | §5 双向落地；完整适配器留 W10 |
| 写路径原生 SQL 文本 + 参数绑定 | §3 ops 表（`$n` + 显式 cast） |
| IoC：池经 moonback TypedKey provide | **Deferred → W8**（Decision，见计划 `## Deferred But Adjudicated`；重开事件 = W8 fullstack 场景装配 moonback+db 时落地） |
| 并发演示：双 `with_session` 证 FIFO 不足 | **Deferred → W10**（Decision；重开事件 = W10 resolver 场景需要并发数据访问时落地） |

W5 §6 矩阵的 postgres 行（native ✅ / classic wasm ✅ moonrun 宿主 / wasm-gc ❌）在本示例全部实测回签（§6）。

## 10. Residual

- numeric Binary wire 16 位窄化头为两值交叉验证的实测结论，未读 upstream 解码源码逐字节对账（upstream 本就无 numeric codec 可对）；上游若补官方实现须重验（§5.1）。
- 并发 `with_session` 演示与 pool-TypedKey 装配 Deferred（§9，重开条件已登记计划）。
- `CommitOutcomeUnknown` 分支未演示（需传输层故障注入，超出示例面；W3 §3.2 规则 4 源码级结论维持）。
