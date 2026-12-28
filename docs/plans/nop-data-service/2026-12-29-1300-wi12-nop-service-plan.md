---
status: active
mission: nop-data-service
work-item: M2-WI12
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-example, moon-info, age-docs, plan-check]
---

# 2026-12-29-1300-wi12-nop-service-plan 数据服务竖切片（BizModel CRUD/查询 + 权限 + DAO 事务 → nop-postgres 的集成示例）

> Source: `docs/roadmaps/nop-data-service-roadmap.md` M2-WI12；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.3–§6.4；Deliverable: `examples/nop-service/`（嵌套独立 module，不入根 moon.work——先例）；deps: WI1（nop-dao）✓、WI2（nop-query）✓、WI9（nop-biz）✓、WI10（nop-auth）✓、nop-first-batch WI17（nop-postgres）✓
> Note: examples/ 下嵌套独立 moon module（ISS-0048 两实例先例面：CI 未覆盖——登记不扩面）；集成测试走 nop-postgres live 门（NOP_PG_LIVE_TESTS）+离线 fallback

## Current Baseline

- moon.work 40 members；M1 四 module + WI9/10/11 交付；nop-postgres（nop-first-batch WI17）交付（native+classic wasm 双目标）。
- 组装面（无新上游探针——本 WI 为已交付面竖切片集成；探针仅当需回读上游行为时逐文件钉定 ISS-0045 形）。

## Goals

- `examples/nop-service/`：嵌套独立 moon module（moon.mod 独立，不入 moon.work）：
  - 组装：nop-biz BizModel/CrudBiz（stub→nop-dao+postgres store 适配）+ nop-auth 三层判定挂接 + nop-dao with_tx 事务 + nop-query 结构化查询 + nop-eql SqlDesc → nop-postgres 执行。
  - 离线单测面：stub store/驱动模拟全链路（CRUD/查询/权限判定/事务事件）不触网；live 面：NOP_PG_LIVE_TESTS 下真 postgres 冒烟（登记 gate，缺省 skip——ISS-0049 形标注）。
- 发布要件：INV ×2、README（组装图+降级表：HTTP 传输=宿主、live DB=门控）、`moon info`；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；根 moon.work 不动（40 members）。

## Non-Goals

- HTTP 传输/GraphQL 通道（宿主）；迁移 CLI（宿主）；生产部署编排（宿主）；新 module 面（全部复用已交付）；ISS-0048 CI 覆盖扩面（登记域）。

## Task Route

- Type: `implementation`（examples/ 集成示例：已交付面竖切片组装）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-example` | `cd examples/nop-service && moon test --target all` |
| `moon-info` | `cd examples/nop-service && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-data-service/2026-12-29-1300-wi12-nop-service-plan.md` |

## Phase 1 — 竖切片组装 + 全树验证

Targets: `examples/nop-service/**`, 本计划

- [x] Add: 嵌套 module 脚手架 + store 适配（nop-biz BizStore→nop-dao/postgres）+ 权限挂接（nop-auth 判定入 biz 入口）+ 查询链（nop-query→nop-eql SqlDesc→nop-postgres）+ 离线全链路测试 + live 门控冒烟 + ISS-0048 第三实例追记 + INV/README/mbti。
- [x] Proof: 全树 `moon test --target all` 不回退且示例全绿（RAW 尾行）；`moon-check/age-docs/plan-check` exit 0；根 moon.work 不动；Nop 侧零触碰。

Exit Criteria:

- [x] 示例就位、离线全链路绿、live 门登记、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（组装面逐项+门禁复跑+示例独立运行）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi12ds-1-1 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- pass moon-check-all exec-wi12ds-1-2 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- pass moon-fmt exec-wi12ds-1-3 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- pass moon-test-all exec-wi12ds-1-4 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- pass moon-test-example exec-wi12ds-1-5 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- pass moon-info exec-wi12ds-1-6 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- pass age-docs exec-wi12ds-1-7 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- pass plan-check exec-wi12ds-1-8 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- pass check-plan-receipt-format exec-wi12ds-1-9 exit=0 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d
- payload c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d base=1fc5f19ec73924efaa722eae4a32df96e07d14fb paths=["docs/issues/ISS-0048-example-slice-ci-coverage.md","docs/logs/2026/12-28.md","docs/plans/nop-data-service/2026-12-29-1300-wi12-nop-service-plan.md","examples/nop-service/README.mbt.md","examples/nop-service/moon.mod","examples/nop-service/moon.work","examples/nop-service/src/moon.pkg","examples/nop-service/src/pg/live.mbt","examples/nop-service/src/pg/live_wbtest.mbt","examples/nop-service/src/pg/moon.pkg","examples/nop-service/src/slice/auth.mbt","examples/nop-service/src/slice/moon.pkg","examples/nop-service/src/slice/query.mbt","examples/nop-service/src/slice/slice_wbtest.mbt","examples/nop-service/src/slice/store.mbt"]

RAW 尾行（`moon test --target <t> | tail -1`）：

- 全树：wasm `Total tests: 1326, passed: 1326, failed: 0.` · wasm-gc `Total tests: 1287, passed: 1283, failed: 0, unsupported: 4.` · js `Total tests: 1289, passed: 1289, failed: 0.` · native `Total tests: 1331, passed: 1329, failed: 0, unsupported: 2.`（= 基线 1326/1287=1283+4/1289/1331=1329+2，零变化）
- 示例（嵌套 workspace）：wasm/native `Total tests: 150, passed: 150, failed: 0.` · wasm-gc/js `Total tests: 135, passed: 135, failed: 0.`（uniform 绿；live 冒烟门缺省 skip 路径绿）

## Execution

- Executor: wi12ds-executor

2026-12-29（wi12ds-executor，冷启动执行）：

- **脚手架**：`examples/nop-service/`（moon.mod §4.4 形：`entropy-cloud/nop-service-example`，imports = 八 entropy-cloud module@0.1.0 + `moonbit-community/postgres@0.1.4` + `moonbitlang/async@0.22.5`，repository=""，source="src"，preferred_target="wasm"）；嵌套 `moon.work` 9 members（`.` + up-tree `../../modules/` 八成员：core/eql/dao/orm-model/query/biz/auth/postgres——裁决④钉定清单，闭包完整；根 moon.work 40 members 不动）。README.mbt.md（组装图 + 降级表 8 行 + 目标矩阵 + ISS-0048 第三实例披露）+ `moon info` mbti ×2（gitignored 生成面，幂等无 diff）。
- **裁决落实**：①`src/slice/store.mbt`：`PgStore : BizStore`——写路径 `Driver::execute(SqlDesc)`（insert/update/delete SQL 形 + 值序经 Postgres 方言 `quote_ident` + `?` 占位符），tx 仅经 `CrudBiz::new(driver~)` 复用 nop-dao `with_tx`（store 零 begin/commit/rollback，直调反证测试）；读路径 `SelectRunner` 注入面（离线 `MemoryRunner` 内存行 + gen_sql(SqlDesc) 记录；live 桥在 pg 包）。`src/slice/auth.mbt`：`gate_invoke`（`is_action_permitted_sc` 先于 `BizModel::invoke`；deny → 本地 `SliceError::AuthDenied`——BizError 构造子跨包只读，工具链限制披露）+ `authed_select`（`apply_data_auth_sc` 挂查询路径）。`src/slice/query.mbt`：`OrmResolver`（OrmEntityModel 投影：primary_entity_name=table_name / pk_columns=db_pk_name / relation 恒 None 单表切片）+ `RecordingRunner`（SqlDesc 记录 + 预置行回）+ `run_query`/`assemble_query`（nop-query `execute(dialect=Postgres)` 整链）。②离线 6 test（裁决②四链全覆盖，命名对 proof point）：CRUD 往返（Exec 事件 SQL 形逐字 + 值序 + 读路径 FETCH FIRST 分页族 SQL 形 + 行回）、tx 事件（TxBegin→Exec→TxCommit / FailingStore TxRollback + 错误上行 / 零自管反证）、查询链（SqlDesc 断言 + stub 行回）、权限判定（allow/deny 短路/admin-skip）、数据权限（And 叠加 + obj 缺放行）、组装端到端（gate_invoke → find_page）。③`src/pg/live.mbt`：`NOP_PG_LIVE_TESTS` 恰为 `"1"` 门（pg_crud db.mbt L32-37 逐字形）+ `NOP_SERVICE_PG_URL` 覆盖缺省 URL + `run_select_bridge` 三步桥链逐字落形（gen_sql → rewrite_placeholders → client query + unbox_row，全经 nop-postgres 已交付面）；gated async 冒烟（建表→exec_values→桥往返→清理）缺省 skip 直 return。④目标矩阵：slice 包零 postgres import 四后端全跑；pg 包 `supported_targets = "native+wasm"`。⑤ISS-0048 第三实例追记已落 issue 文件（登记不扩面）。
- **工具链事实（本 WI 新增）**：nop-query QueryRunner 同步 trait vs nop-postgres async 客户端——live 桥以异步函数承载（trait 注入不可跨 sync/async）；Postgres 方言分页 = `OFFSET n ROWS FETCH FIRST m ROWS ONLY`、引述双引号；`CrudBiz::save` 按**数据主键在场性**（非 store 存在性）insert-or-update（首轮测试误解为 store 存在性，实测修正）；数组下标返回 T 非 Option；跨包 trait impl 须在非测试主代码面被消费（`assemble_crud`/`assemble_query` 组装函数承载，否则 unused trait implementation）；suberror 跨包只读（BizError 复现）→ 示例本地 SliceError；labeled call `f(label=value)`（`label:` parse error）；typed raise 闭包以双参箭头 lambda 承载。
- **门禁 RAW**：示例（嵌套 moon.work 内）——wasm **150**/150、wasm-gc **135**/135、js **135**/135、native **150**/150 uniform 绿（slice 四后端 135 + pg 包 native/wasm +15；live 冒烟缺省 skip 路径绿）；根树——wasm **1326** / wasm-gc **1287（1283+4 unsupported）** / js **1289** / native **1331（1329+2 unsupported）** 逐位合基线（嵌套 module 零影响）；`moon check --deny-warn`（示例 + 根）/ `--deny-warn --target all`（示例 + 根）/ `moon fmt --check`（示例 + 根）/ `moon info`（幂等）/ age-docs 三连 / `check-test-counts(1326,1287,1289,1331)` / `check-plan-receipt-format` / `plan-status --check`（pending-reverify 形）全 exit 0。`node tools/commit-plan.mjs --snapshot` payload 见 Verification pass 行。Nop 侧/原型/其它 module/其它 examples 零触碰；moon.work 40 members 不动。未 commit（指令约束）。
- **偏差登记**：①live QueryRunner 桥 = 异步函数面（同步 trait 不可承载 async I/O，README 降级表）；②`PgStore::query` total = 当页行数（SelectRunner 单形；全量 COUNT = 宿主面）；③`OrmResolver::relation` 恒 None（join 子查询链不进切片）；④deny 信号本地 SliceError::AuthDenied（BizError 只读）；⑤Phase 2 复审不自签——复审回执留 wi12ds-reverifier。



- 2026-12-28：复审 pass #reverify-wi12ds-reverifier-1-253906f0（wi12ds-reverifier 冷启动独立，零编辑，NOP_PG_LIVE_TESTS 确认 unset）：绑定①-⑤源检全成立（store 零自管事务 grep 证实/auth 挂接位/查询桥三步链逐字/离线 7 test 块四链覆盖/live 门逐字形+缺省 skip/pg 包 supported_targets/嵌套 moon.work 9 members+根 moon.work 40 members 未动/ISS-0048 第三实例在案）；偏差①-⑤合理（async 桥/当页 total/relation None/本地 AuthDenied/组装函数承载）；门禁复跑全 exit 0（示例 150/135/135/150 uniform、根树 1326/1287=1283+4/1289/1331=1329+2 逐位合基线、moon info 幂等、counts/age-docs/receipt-format/plan-status 全过）；快照 payload=253906f0… base=1fc5f19e…（与执行者 b9ce… 分歧=收口前文件追加自指面，closure 重跑定点）；P3 观察：离线测试实为 7 块（tx 链两块计一链），收口措辞按链计数口径注明
## Independence Record

- Plan author: lead · Plan review: wi12ds-plan-reviewer · Executor: wi12ds-executor · 复审: wi12ds-reverifier · Closure audit: wi12ds-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261229-1300-wi12-nop-service-plan-1-a58c31d9 to wi12ds-plan-reviewer

- 2026-12-29：iteration 1，共识 pass #review-20261229-1300-wi12-nop-service-plan-1-a58c31d9
  （评审者亲写封闭裁决 ①-⑤ 入计划 Draft Review Record 并就地修正计划（frontmatter verify：moon-test-member→moon-test-example+补 moon-info；Phase 1 Add 行加 ISS-0048 第三实例追记为在册编辑）：①组装=src/{store,auth,query}.mbt——PostgresStore: BizStore over nop-dao Driver（tx 经 CrudBiz::new(driver~) 复用 with_tx；store 永不自管事务）；postgres client 仅 live driver 内；auth=is_action_permitted_sc 于 BizModel::invoke 前+apply_data_auth_sc 于查询路径（两 _sc 变体直取 ServiceContext）；查询链=QueryRunner impl 桥 gen_sql(Select,Postgres)→rewrite_placeholders→query_sqldesc+ModelResolver over OrmEntityModel；②离线面=StubDriver+stub QueryRunner+内存 ResourceRoles/ObjDataAuth 须证 CRUD 往返（Exec(SqlDesc) 事件形）/查询链/auth allow-deny+Select 过滤/tx 事件（TxBegin→TxCommit/rollback）——四后端可跑；③live 门=NOP_PG_LIVE_TESTS 恰为 `1`（verbatim pg_crud db.mbt 形）缺省 skip；本环境登记-only（无保证 postgres 端点）——交付证明=skip 路径绿+门代码在位；真库运行=README 降级表；④目标=离线包（无 postgres import）跑全四后端门；触 postgres 包/测试声明 supported_targets="native+wasm"（nop-postgres 仅 native+classic wasm）；根树不受影响（嵌套 module 不入 moon.work 40 members，nop-ai-toolchain 先例）；示例门=cd examples/nop-service && moon test --target all 于嵌套 moon.work 含上溯 ../../modules/ 成员（core/eql/dao/orm-model/query/biz/auth/postgres）；⑤ISS-0048 措辞逐字钉定为第三实例追记（登记不扩面）。deps WI1/WI2/WI9/WI10+WI17 全已交付 ✓。）

### 2026-12-29 冷启动独立评审（wi12ds-plan-reviewer）——裁决：修正后通过（REQUIRED ①–⑤ 闭合，执行者按此实现）

证据基面（已读实文件）：`modules/nop-postgres/README.mbt.md` + `src/pkg.generated.mbti`（Value 装箱 `box_value`/`box_args`/`unbox_row`、`rewrite_placeholders`、`query_sqldesc`/`exec_values`、`with_pool`/`with_client`、`PgAdapterError` 只读 suberror、supported_targets=`native+wasm`）；`modules/nop-dao/src/driver/pkg.generated.mbti`（`Driver` trait：begin/commit/rollback/execute(SqlDesc)→Int32/events、`MockDriver`+`DriverEvent`、`with_tx`）；`modules/nop-biz/src/core/pkg.generated.mbti`（`BizStore` pub(open) trait、`CrudBiz::new(entity~, store~, driver~)` 五方法、`ServiceContext`、`BizModel::invoke`）；`modules/nop-auth/src/acauth/pkg.generated.mbti`（`is_action_permitted_sc`/`apply_data_auth_sc`）；`modules/nop-query/src/{model,exec}/pkg.generated.mbti`（`QueryBean`、`execute(QueryBean, &ModelResolver, &QueryRunner, dialect?)`、两 pub(open) trait）；`modules/nop-eql`（`gen_sql(Select, Dialect)→SqlDesc`）；`examples/nop-ai-toolchain/{moon.mod,moon.work}`（嵌套独立 workspace 先例，up-tree `../../modules/` members）；`examples/web/pg_crud/db.mbt`（`NOP_PG_LIVE_TESTS` 恒等 `1` 门形）；`docs/issues/ISS-0048`（两实例追记形）/`ISS-0049`。

- **① 切片组装契约**：适配文件落 `examples/nop-service/src/`（示例私有，不进任何 modules/ 发布面）——(a) `store.mbt`：`PostgresStore : BizStore`，实现挂 `nop-dao` `Driver`（CRUD 经 `Driver::execute(SqlDesc)`，事务经 `CrudBiz::new(driver~)` 注入 `with_tx` 复用 nop-biz 既有面——store 不自管事务）；nop-postgres 面（`query_sqldesc`/`exec_values`/连接助手）只在 live 驱动实现内触碰，离线路径零 import 依赖 postgres client；(b) `auth.mbt`：`is_action_permitted_sc`（admin-skip 参数投影）挂 `BizModel::invoke` 入口前、`apply_data_auth_sc` 挂查询路径（注入 `ObjDataAuth` 后返回过滤后 `Select`）——两 `_sc` 变体直取 `ServiceContext`，不手工 `extract_user_ctx`；(c) `query.mbt`：`ModelResolver`（OrmEntityModel 投影）+ `QueryRunner`（`fn query(SqlDesc)`）两实现——QueryRunner 桥 = `gen_sql(Select, Postgres)` → `rewrite_placeholders` → `query_sqldesc`（live）；`BizModel`/`CrudBiz`/`ServiceContext`/权限模型/`QueryBean` 全部复用已交付 pub 面，零新上游探针。
- **② 离线测试面（stub 驱动模拟范围——必须离线证明）**：`StubDriver`（本地 impl `Driver`，事件入 log）+ stub QueryRunner（SqlDesc→预置行）+ 内存 `ResourceRoles`/`ObjDataAuth`——证明四链：CRUD 往返（save insert / pk 在场 update / get / delete / findPage 经 store→Driver `Exec(SqlDesc)` 事件断言 SQL 形）、查询链（QueryBean→split/execute→SqlDesc 断言→stub 行回）、权限判定（is_action_permitted_sc 允许/拒绝 + apply_data_auth_sc 过滤前后 Select）、事务事件（StubDriver log 断言 TxBegin→TxCommit 与失败 TxRollback，nop-biz WI9 ⑤形）。全离线、不触网、四后端可跑。
- **③ live 门形**：`NOP_PG_LIVE_TESTS` 恒等 `1` 门（逐字沿 `examples/web/pg_crud/db.mbt` L32-37 形），缺省 skip；门内冒烟证明 = `with_pool`→建表/insert/`query_sqldesc` 往返→清理。本环境**无 postgres 端点保证**——live 冒烟登记为 registered-only：交付证明只需 (a) 门控 skip 路径绿（`NOP_PG_LIVE_TESTS` 未设）+ (b) 门代码在位可读；真库实跑留待有端点环境（README 降级表注明），不作为本 WI 收口要件。
- **④ 目标矩阵裁决**：`nop-postgres` 仅 native+classic wasm（`supported_targets = "native+wasm"`）→ 示例包分层：纯离线包（store/auth/query 逻辑 + stub 测试）无 postgres client import，**四后端门全跑**；触碰 postgres 驱动面的包/测试（live 驱动实现 + live 冒烟）`supported_targets` 声明 `native+wasm`，仅这两后端跑。根树四后端门（moon-check-all/moon-test-all）与嵌套 module 无交集（不入根 moon.work，40 members 不动，全树计数语义不变，nop-ai-toolchain 先例同形）；示例级门 = `cd examples/nop-service && moon test --target all`（嵌套 moon.work 内，up-tree `../../modules/` members 覆盖 nop-core/nop-eql/nop-dao/nop-orm-model/nop-query/nop-biz/nop-auth/nop-postgres）。
- **⑤ ISS-0048 登记措辞**（第三实例追记，本 WI 同 change 内落 `docs/issues/ISS-0048-example-slice-ci-coverage.md`，登记不扩面）：「第三实例确认：examples/nop-service（嵌套 workspace，不入根 moon.work）同样不在根 CI 覆盖内，示例 README 已披露。本 issue 载体扩至三实例（nop-kernel、nop-ai-toolchain、nop-service）。」

**其余确认**：examples/ 布局先例成立（nop-ai-toolchain 嵌套 moon.work + 根树零触碰，ISS-0048 两实例在案）；评审修正一处——frontmatter `verify` 误列 `moon-test-member`（前例为 module 目录键）而 prereqs 表定义 `moon-test-example`，已订正为 `moon-test-example` 并补 `moon-info`（示例 `moon info` 在 Goals 发布要件内，原 verify 列漏列）；Non-Goals（HTTP/GraphQL/迁移 CLI/部署=宿主、CI 扩面=登记域）与 owner 行 deps（WI1/WI2/WI9/WI10 + nop-first-batch WI17 ✓ 全 delivered）一致；两阶段结构、Independence Record、effort 有界（单示例 module，适配三文件+测试+门）成立。

## Closure
- dispatch audit #audit-20261229-1300-wi12-nop-service-plan-1-5453cfdf to wi12ds-closure-auditor
- accepted #audit-20261229-1300-wi12-nop-service-plan-1-5453cfdf: 2026-12-29 closure audit pass（wi12ds-closure-auditor 冷启动独立，零编辑，NOP_PG_LIVE_TESTS unset，HEAD 1fc5f19e）——实质抽检全 pass（store 零自管事务+反证测/auth 挂接位/查询桥三步链逐字/pg 包 supported_targets/slice 零 postgres import/嵌套 moon.work 恰 9/根 moon.work 40 members 未动 git diff 空/ISS-0048 第三实例在案/roadmap 未勾=post-commit 正确）；回执面 pass（9 pass 行 grammar/复审回执 #reverify-wi12ds-reverifier-1-253906f0/Independence 五方互异/log WI12 节/plan-check exit 0/receipt-format exit 0）；snapshot 复算 payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d base=1fc5f19e… paths=[15] 与 coordinator 重锚 proof 行逐位一致（lesson-10 renewal 定点）；复跑示例 150/135/135/150 uniform 绿 live 缺省 skip、根 check exit 0、age-docs 三连 exit 0。P3 观察随本行注明：离线测试 7 块按链计数=四链（tx 链两块计一链），「6 test」为块计数口径笔误不再改 payload 面。roadmap WI12 勾选 post-commit（payload 外）。payload=c04a7e121787e8f9eeb7711ecc3194a9c89db25390eae1cf4c0e711abb0c803d ownership=whole-files



## Deferred But Adjudicated

（HTTP 传输/GraphQL → 宿主；迁移 CLI → 宿主；部署编排 → 宿主；ISS-0048 CI 覆盖 → 登记域不扩面（第三实例追记为本 WI 唯一登记动作）；live 冒烟门 → NOP_PG_LIVE_TESTS 缺省 skip、本环境 registered-only（真库实跑留待有端点环境）；postgres 触面包目标 → 仅 native+classic wasm，离线包四后端全跑）
