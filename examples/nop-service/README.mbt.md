# nop-service-example — 数据服务竖切片样例（M2-WI12）

数据服务家族的单样例集成：**BizModel CRUD/查询 + 权限 + DAO 事务 → nop-postgres**
——nop-biz `CrudBiz`（注入 store + driver，mutation 经 nop-dao `with_tx`）挂
SQL-backed `BizStore`（写路径经 `Driver::execute(SqlDesc)` 事件面）、nop-auth
三层判定挂接（`is_action_permitted_sc` 于 invoke 入口前 + `apply_data_auth_sc`
于查询路径）、nop-query 结构化查询（`QueryBean → split → SqlDesc → runner`），
nop-postgres live 桥（`NOP_PG_LIVE_TESTS` 门控）。

## 模块形态（standalone，嵌套 moon.work）

本目录是**独立嵌套 moon module**（`entropy-cloud/nop-service-example`），**不入
根 moon.work**——根 `moon` 命令跳过它（与 examples/nop-kernel、
examples/nop-ai-toolchain 同形隔离），全树四后端测试计数零变化（根树
1326/1287=1283+4/1289/1331=1329+2 基线不变）；验证走成员级门禁，在本目录执行：

```bash
export PATH="$HOME/.moon/bin:$PATH"
cd examples/nop-service
moon check --deny-warn && moon test --target all
```

嵌套 `moon.work` 9 members（`.` + up-tree `../../modules/` 8 个兄弟 module：
nop-core / nop-eql / nop-dao / nop-orm-model / nop-query / nop-biz / nop-auth /
nop-postgres——交付评审钉定清单，闭包完整）。`moonbit-community/postgres` 走
mooncakes registry 缓存。

## 组装图（裁决①：src/{store,auth,query}.mbt + pg/live.mbt）

```
                    ServiceContext
                          │
        ┌─────────────────▼──────────────────┐
        │ auth.mbt gate_invoke               │
        │  is_action_permitted_sc（入口前）  │  ← ResourceRoles（内存登记）
        │  deny → SliceError::AuthDenied     │
        └─────────────────┬──────────────────┘
                          │ BizModel::invoke
        ┌─────────────────▼──────────────────┐
        │ nop-biz CrudBiz（store= + driver=） │
        │  mutation ×3 经 nop-dao with_tx     │  ← Driver 事件：TxBegin→Exec→TxCommit
        └───────┬───────────────────┬────────┘
     写路径│                   │读路径
        ┌───▼────────┐   ┌──────▼─────────────────┐
        │ store.mbt  │   │ store.mbt Select 形     │
        │ PgStore    │   │  → SelectRunner.run     │
        │ BizStore   │   │  离线：MemoryRunner     │
        │ Driver::   │   │  （gen_sql 记录 + 行回）│
        │ execute(   │   │  live：pg/run_select_   │
        │ SqlDesc)   │   │  bridge（异步面）       │
        └────────────┘   └────────────────────────┘
        ┌──────────────────────────────────────┐
        │ query.mbt 查询链                     │
        │  QueryBean → execute（nop-query）    │
        │  ModelResolver = OrmResolver         │
        │   （OrmEntityModel 投影）            │
        │  QueryRunner = RecordingRunner（离线）│
        └──────────────────────────────────────┘
        ┌──────────────────────────────────────┐
        │ pg/live.mbt live 桥（native+wasm）   │
        │  gen_sql(Select, Postgres)           │
        │  → rewrite_placeholders（?→$n）      │
        │  → client query + unbox_row          │
        │  门：NOP_PG_LIVE_TESTS 恰为 "1"      │
        └──────────────────────────────────────┘
```

数据权限面：`authed_select(sel, ctx, obj_auths)` = nop-auth
`apply_data_auth_sc`（谓词 AND 叠加 Select.where_cond）——挂查询路径，
Select 进入执行链前过门。

## 降级表（样例面 vs 上游宿主面）

| 上游/宿主面 | 本样例降级 | 载体 |
| --- | --- | --- |
| HTTP 传输 / GraphQL 通道 | 宿主 Non-Goal：`gate_invoke`/`run_query` 为进程内函数面，无传输层 | Non-Goal（计划） |
| live PostgreSQL | `NOP_PG_LIVE_TESTS` 恰为 `"1"` 门控（pg_crud db.mbt 逐字形），缺省 skip 不开 socket；本环境 registered-only——真库实跑留待有端点环境（`NOP_SERVICE_PG_URL` 覆盖缺省 URL） | pg/live.mbt + live_wbtest |
| live QueryRunner 同步面 | nop-query `QueryRunner` trait 为同步面而 nop-postgres 客户端 I/O 为 async——live 桥以异步函数承载，冒烟直接驱动桥函数（不走 trait 注入） | pg/live.mbt 注记 |
| 读路径全量计数 | `PgStore::query` total = 当页行数（`SelectRunner` 单形只回当页）；全量 COUNT = 宿主面 | store.mbt INV 注记 |
| join 子查询 / 聚合查询链 | `OrmResolver::relation` 恒 None（单表切片）；聚合 SQL 合成面属 nop-query 本包（不进示例） | query.mbt INV-Q1 |
| CRUD 错误映射（Error→BizError→HTTP 403/5xx） | BizError 构造子跨包只读 + typed-raise 非协变（WI9 披露）：handler 内捕获投影；deny → 本地 `SliceError::AuthDenied` | auth.mbt / 测试注记 |
| ORM session / 逻辑删除 | ISS-0009 外（moonorm 载体），样例零触碰 | 计划 Non-Goal |
| ISS-0048 CI 覆盖 | 第三实例：本样例（嵌套 workspace）不在根 CI 覆盖内，成员级门禁由交付 WI 手动跑覆盖；登记不扩面 | docs/issues/ISS-0048 |

## 目标矩阵（裁决④）

- `src/slice/`（store/auth/query + 离线测试）：零 postgres import——**四后端全跑**。
- `src/pg/`（live 门 + 桥 + gated 冒烟）：`supported_targets = "native+wasm"`
  （与 nop-postgres 后端矩阵一致）；wasm-gc/js 不编译。
- 根树四后端门与本样例无交集（不入根 moon.work）。

## 脆性声明（nop-ai-toolchain 先例同形）

嵌套 `moon.work` 以 `../../modules/` up-tree 路径列成员——modules/ 目录改名/移动
会静默破坏解析；CI 当前仅跑根 workspace（ISS-0048 第三实例）。live 冒烟门内
代码仅在有 PostgreSQL 端点的环境下可证（registered-only）。
