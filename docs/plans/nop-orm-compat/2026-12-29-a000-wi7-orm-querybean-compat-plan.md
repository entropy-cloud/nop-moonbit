---
status: active
mission: nop-orm-compat
work-item: M2-WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-9900-wi7-orm-querybean-compat-plan DQL/QueryBean 兼容

> Source: `docs/roadmaps/nop-orm-compat-roadmap.md` WI7；Owner: `docs/moonbit-guide/05-nop-platform/query-rpc-dto.md`
> Related: deps WI6 ✓（EQL 九族语义面已交付——LATERAL/分页形执行衔接）+ data-service WI2 ✓（nop-query WI1 已提升）+ parity WI1 ✓；Deliverable：QueryBean/DQL 兼容证据 + `nop-query` 扩展。评审须对账已交付 modules/nop-query（data-service WI2：DQL/QueryBean 结构化查询、主子表对齐、内存合并执行）与 nop-eql WI6 语义面（wire）并锚上游 QueryBean/store 实名文件。

## Current Baseline

- moon.work 64 members；runner adapter ✓。
- **上游 pin 实验验证（2026-12-29）**：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` HEAD=`b735923c6ca663bb735c57cddaff0197fcc6aba0`，pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（`git cat-file -t`=commit，`git merge-base --is-ancestor` 通过）——祖先关系成立。
- **DELIVERED（modules/nop-query，data-service WI2 ✓，`grep -c '^test '` 实测 28 块：model_wbtest 12 + exec_wbtest 16）**：
  - QueryBean/QueryFieldBean 逐字投影（偏差声明：`filter` 以 @eql.Cond 承载、`expression` 以存在性 Bool 承载——`model.mbt:8-36`）。
  - 透传精确清单 11 项封闭常量（`pass_through_fields`，`model.mbt:105-110`，INV-QM2；timeout 明确排除）。
  - 结构化查询错误面 `validate_query`：duplicate-field-label / unsupported-field-attr / no-dim-fields / dim-fields-mismatch / invalid-join（`model.mbt:129`；上游同形 `OrmErrors`）。
  - 维度自动推断 `infer_main_dims`（`model.mbt:196`）。
  - 主子表拆分 `split`（`split.mbt:350`；join 子查询 `split.mbt:217`、relation 子查询 `split.mbt:257`）。
  - 内存合并执行 `execute`（`exec.mbt:367`）：dim_index Hash Join 对齐、主查询先执行（分页优化面）+ `filter_sub` 维度过滤（`exec.mbt:405`）、IN 分片 `chunk_values`（`exec.mbt:70`）、NULL 保留（`exec.mbt:102-113`）。
- **DELTA residue（本 WI 交付；上游实名锚）**：
  - sql-lib `<query>`/`<sql>`/`<eql>` 参数绑定与结果映射（实体/列投影/Map 返回）：上游 `SqlLibManager.invoke`（`SqlLibManager.java:113,163`）、`buildQueryBean:87`、`QuerySqlItemModel.java:83`、`SqlFiledRowMapper.java`——nop-query 现零 sql-lib 面（grep 无命中）。
  - count 优化面：上游 `DaoQueryHelper.queryToCountSql`（`DaoQueryHelper.java:274`）——nop-query 无 count 面。
  - `existsByQuery` 只判主查询边界：上游 `OrmEntityDao.java:591`——未交付。
  - `timeout`/`distinct`/`disableLogicalDelete` 边界测试族（distinct 已在透传清单；timeout 上游 `MdxQueryExecutor.java:69` 默认 0）——边界断言未成族。
  - Filter TreeBean 操作族 → @eql.Cond 映射覆盖测试族：上游 `FilterBeans.java`（FILTER_OP_* 常量族）+ `TreeBean.java`；当前 `emit_cond` 仅子集（`exec.mbt:201`）。
- **WI6 P3 承接项裁定（两案均非本 WI 触面，carry again）**：① MySql RowConstructor 外层括号形——`sqlgen.mbt` `emit_values_table`（RowConstructor→`ROW(`，否则 `(`）；② `semantic.mbt:41` 注释措辞（NullsOrderRewriter 改写描述）。均属 nop-eql 面；carrier=WI10 深度审核 / 下次 nop-eql 维护触面，本 WI 不修、不复测。
- **CrudBizModel 边界（裁定）**：上游 `CrudBizModel.java` `findPage:348`/`findFirst:534` 仅消费 QueryBean→`IEntityDao`（`OrmEntityDao.java:591` 等）；biz 运行时执行语义已由 service-runtime WI2 交付。本 WI 只交付 **query/store 面**（QueryBean 模型 + sql-lib 绑定/映射 + DQL 语义证据），不交付 CrudBizModel biz 方法面。

## Goals

- DELTA 增量落位（上方 residue 清单逐项；nop-query 既有 28 测试块零重做）：
  - sql-lib `<query>`/`<sql>`/`<eql>` 参数绑定与结果映射面（实体/列投影/Map 返回）+ QuerySqlItemModel 路由形（含 existsByQuery 分支）。
  - count 优化面（主查询 strip 分页后 count 形，锚 `DaoQueryHelper.queryToCountSql`）。
  - `existsByQuery` 只判主查询边界证据；`timeout`/`distinct`/`disableLogicalDelete` 边界测试族。
  - Filter TreeBean 操作族 → @eql.Cond 映射覆盖测试族（补齐 `emit_cond` 子集缺口）。
  - 证据：契约测试族（注入闭包先例形），新增测试逐族对应 DELTA 行。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。
- **Effort bounds**：单一 work item（M2-WI7），本计划 2 phase 一次收口；不跨计划拆分。以上 DELTA 清单即全量范围；超出项进 Deferred。

## Non-Goals

- 真实 DB（宿主）；GraphQL/REST 传输（api）；完整 EQL 语法（WI6 已交付）。
- CrudBizModel biz 方法面/服务运行时（service-runtime WI2 已交付执行语义；本 WI 仅 query/store 面）。
- nop-eql WI6 两项 P3（RowConstructor 外层括号形、`semantic.mbt:41` 注释措辞）——carry again，carrier 见 Current Baseline。
- nop-query 既有 28 测试块及其已交付语义的重做/重构。

## Task Route

- Type: `implementation`（QueryBean/DQL 契约扩展）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-query && moon test --target all` |
| `moon-info` | `cd modules/nop-query && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-29-a000-wi7-orm-querybean-compat-plan.md` |

## Phase 1 — 契约扩展 + 证据 + 全树验证

Targets: `modules/nop-query/**`（评审定）, owner doc 状态同步, 本计划
Skill: none

- [x] Add: sql-lib `<query>`/`<sql>`/`<eql>` 参数绑定与结果映射面（实体/列投影/Map 返回；锚 SqlLibManager.java:113/163、SqlFiledRowMapper.java）。
- [x] Add: QuerySqlItemModel 路由形（含 existsByQuery 分支，锚 QuerySqlItemModel.java:83）+ count 优化面（锚 DaoQueryHelper.java:274）。
- [x] Add: `existsByQuery` 只判主查询 + `timeout`/`distinct`/`disableLogicalDelete` 边界测试族（锚 OrmEntityDao.java:591、MdxQueryExecutor.java:69）。
- [x] Add: Filter TreeBean 操作族 → @eql.Cond 映射覆盖测试族（锚 FilterBeans.java FILTER_OP_* 常量族）。
- [x] Add: README/INV/mbti 更新（新面入 INV；偏差声明沿用 model.mbt 形）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] DELTA 五族契约就位（逐族对应上游实名锚）、全树四后端绿。
- [x] owner doc（query-rpc-dto.md）MoonBit 交付对照节同步，或显式记录无需更新。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification
- pass moon-check exec-norm7-1-1 exit=0 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b
- pass moon-check-all exec-norm7-1-2 exit=0 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b
- pass moon-fmt exec-norm7-1-3 exit=0 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b
- pass moon-test-all exec-norm7-1-4 exit=0 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b
- pass moon-test-member exec-norm7-1-5 exit=0 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b
- pass moon-info exec-norm7-1-6 exit=0 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b
- pass age-docs exec-norm7-1-7 exit=0 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b
- pass plan-check exec-norm7-1-8 exit=0 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b
- payload 9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b base=36aa928e579d0ce28852d97d97d17bf1bdaeab5f paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-29.md","docs/moonbit-guide/05-nop-platform/query-rpc-dto.md","docs/plans/nop-orm-compat/2026-12-29-a000-wi7-orm-querybean-compat-plan.md","modules/nop-query/README.mbt.md","modules/nop-query/src/exec/count.mbt","modules/nop-query/src/exec/exec_wbtest.mbt","modules/nop-query/src/model/filter.mbt","modules/nop-query/src/model/model.mbt","modules/nop-query/src/model/model_wbtest.mbt","modules/nop-query/src/model/moon.pkg","modules/nop-query/src/sqllib/README.mbt.md","modules/nop-query/src/sqllib/invoke.mbt","modules/nop-query/src/sqllib/moon.pkg","modules/nop-query/src/sqllib/sqllib.mbt","modules/nop-query/src/sqllib/sqllib_wbtest.mbt"]

## Independence Record

- Plan author: lead · Plan review: norm7-plan-reviewer · Executor: norm7-executor · 复审: norm7-reverifier · Closure audit: norm7-closure-auditor（互异、冷启动；与 norm6/neng6/napi1/nmod5/nmod4/nmod3/nmod2/nmod1/neng5/neng4/nsr2/nsr1/ndb4/norm5/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-r1-2026-12-29-a000-wi7-orm-querybean-compat-plan-1-862008d7 to norm7-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-r1-2026-12-29-a000-wi7-orm-querybean-compat-plan-1-862008d7
  评审人独立冷启动逐文件实名核对（上游 pin 祖先验证 + DELIVERED/DELTA 实测对账 + CrudBizModel 边界 + WI6 P3 承接裁定），裁定已全部钉入 Current Baseline/Goals/Non-Goals/Phase 1；keys/phases/Non-Goals/independence 五向互异成立；Normative 备注保持于正文，非回执。

## Execution

- Executor: norm7-executor
- 2026-12-29 执行叙事（norm7-executor 冷启动独立执行）：DELTA 五族落位 modules/nop-query——
  - ①sql-lib 面：新包 `src/sqllib/`（sqllib.mbt + invoke.mbt + 8 测试块）。注册表路由 `split_sql_name`/`sql_lib_path_from_class`/`get_sql_item`/`get_sql_item_at`（SqlLibManager.java:113 全名最后一个 '.' 拆 className.itemName → `/…/<classPath>.sql.lib`；无 '.' → `EInvalidSqlName`；缺 item → `ESqlItemNotFound`；:163 双段直取同形）；`SqlItem`（KQuery/KSql/KEql + `query_source`/`text_source` 注入模板闭包 + `SqlMethod` + `ResultShape{RMap,RColumn,REntity}` + `SqlFieldModel{name,as_name,compute}`）；`invoke` 路由（QuerySqlItemModel.java:83——method 缺省 range 有值=findPage 否则 findAll、findPage offset/limit 回写 range 缺省 0/10、exists 分支、findFirst 单值）；行映射 `map_row`（SqlFiledRowMapper.java 同形：'.' 列名逐级嵌套 VMap + compute 后置求值 as 缺省=name）+ `shape_row` 形态投影。
  - ②count 优化面：`exec/count.mbt` `query_to_count_sql`（DaoQueryHelper.java:274 queryToCountSql 同形：`select count(1) from <entity>` + left_join_props ` left join o.<prop>`（prop path 白名单校验，非法 → `EInvalidPropPath`）+ where filter 值序绑定；fields/orderBy/groupBy/limit/offset/distinct/timeout 不进 count 形，测试逐字钉定 count 形与列表形解耦）。
  - ③existsByQuery 边界：`exec/count.mbt` `exists_by_query`（OrmEntityDao.java:591——split 产物仅消费主查询，子查询不构造不执行、子表条件不进 exists 形、单次 runner 调用可观测；配套 sqllib invoke exists 分支 + 边界族测试断言 SQL 只含主实体）。
  - ④边界族：timeout（split 产物无字段位 + 执行 SQL 与 timeout=None 逐字一致 + 透传清单不含 timeout）/ distinct（进主查询 SELECT DISTINCT 文本）/ disableLogicalDelete（透传复制到主查询模型位 + SQL 文本无承载位 = 宿主 session 语义，有/无逐字一致）——exec 边界族测试块。
  - ⑤Filter TreeBean → Cond：`model/filter.mbt` `FilterNode`（TreeBean 降级投影 op/name/value/values/children）+ `filter_to_cond`（FilterBeans.java FILTER_OP_* 直映集合：eq/ne/gt/ge/lt/le→Compare 六操作、in→In、like/contains/startsWith/endsWith→Like % 包位、isNull/notNull、and/or 左折叠；非直映集合 not/between 族/blank 族/regex/sql/alwaysTrue/alwaysFalse/notIn/length 及 and/or 空子节点/like 派生非字符串值显式 `EUnsupportedFilterOp`，不静默丢弃）——emit_cond 全 Cond 变体既有承载补齐映射入口。
  - 发布要件：module README（包布局 sqllib 行 + 保真/降级表 4 行换形 + 计数 28→41）+ INV 头注（INV-QF1/QC1/QX5/SL1~SL4）+ `moon info` mbti 再生（mbti 为 ignored 生成物，tracked 零 diff）+ module-map nop-query 行同步 + owner doc query-rpc-dto.md §6a MoonBit 交付对照节新增 + CrudBizModel 边界（裁定）照办——仅 query/store 面，biz 方法面零触碰；nop-eql/nop 侧零触碰；既有 28 测试块零重做。新基线 wasm 2354/wasm-gc 2315=2311+4/js 2317/native 2359=2357+2（均匀 +13：model 2+exec 3+sqllib 8）。
- 偏差登记：①invoke 路由错误面单一化——MoonBit 本工具链（moon 0.1.20261207）不收 `raise (A | B)` 错误联合形，`EKindMismatch` 落位 `model.QueryModelError`（invoke raise 单一 QueryModelError；SqlLibError 保留注册表面），偏差声明；②sql-lib 注册表 `SqlLibStore` 为注入 trait（真实资源装载 = 宿主），`<sql>`/`<eql>` 文本路由列名序由 TextTemplate 闭包声明（JDBC meta 投影降级）；③Phase 2 复审未自签——归 norm7-reverifier。


- 2026-12-29：复审 pass #reverify-norm7-reverifier-1-b0dce6d5（norm7-reverifier 冷启动独立，零编辑）：五族 DELTA 源码逐文件对上游实读锚全 pass（①sql-lib split_sql_name 最后一'.'拆分+EInvalidSqlName/ESqlItemNotFound 对 SqlLibManager:113/163；path_from_class；buildQueryBean query_source 注入 :87；resolve_method 缺省 range→findPage 否则 findAll+findPage offset/limit 回写 0/10+exists+findFirst invoke:120-155；map_row '.' 嵌套 set_complex+compute 后置+as 缺省=name 对 SqlFiledRowMapper；RMap/RColumn/REntity 三形；②count query_to_count_sql `select count(1) from`+left_join_props 白名单+fields/orderBy/distinct/timeout 不进 count 形对 DaoQueryHelper:274 解耦形逐字；③exists_by_query split 后仅 queries[0]+单次 runner 调用 SQL 只含主实体 sqllib_wbtest:311 对 OrmEntityDao:591；④timeout/distinct/disableLogicalDelete 边界族 exec_wbtest:621；⑤Filter 直映 14 操作左折叠+非直映（not/between/blank/regex/alwaysTrue/False/notIn+空子节点+like 非字符串）EUnsupportedFilterOp 对 FilterBeanConstants FILTER_OP_* 封闭集）；CrudBizModel biz 零触碰+WI6 P3 ×2 carry 声明+nop-eql 零触碰 git 实证+DELIVERED 28 零重做（model 14+exec 19+sqllib 8=41 均匀 +13）；偏差①-④成立；substance 抽测全命中；门禁复跑全 exit 0（2354/2315=2311+4/2317/2359=2357+2 逐位、成员、info 幂等、counts/log-order）；snapshot 零漂移 payload=b0dce6d571ed7858bad6caad5dc87ffd00233f8360603dc4dba9c2e1dd87fe6e base=36aa928
## Closure
- dispatch audit #audit-norm7-closure-auditor-1-9c81954f to norm7-closure-auditor
- accepted #audit-norm7-closure-auditor-1-9c81954f: 2026-12-29 WI7 DQL/QueryBean 兼容 冷启动独立收口审计 pass（norm7-closure-auditor 冷启动零编辑，五方互异，HEAD 36aa928）：snapshot 16 声明路径逐位复现 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b base=36aa928（与 coordinator 快照 bit-identical；b0dce6d5 为执行/复审时点历史值——lesson-10 renewal 链在案，proof 行续期=本编辑 write-back 不位移由审计者确认）；实质抽检全 pass（split_sql_name EInvalidSqlName/ESqlItemNotFound sqllib.mbt:89/95/129；invoke 缺省 range findPage/findAll+offset=0/limit=10 回写+exists/findFirst invoke.mbt:113-135；query_to_count_sql 解耦 count 形+EInvalidPropPath 白名单 count.mbt:36-67；exists_by_query 单次 runner 调用仅主查询 count.mbt:85-95；filter_to_cond 14 直映操作+EUnsupportedFilterOp 拒（含空子节点/like 非字符串）filter.mbt:81-120；CrudBizModel/nop-eql 零触碰 diff 实证；DELIVERED 28 零重做 14/19/8=41 +13 一致；WI6 P3 ×2 carry 声明）；回执面 pass（8 pass 行+payload 行语法/落位、复审回执 #reverify-norm7-reverifier-1-b0dce6d5、Draft pair #review-r1-…-862008d7 canonical、Executor 行前导 dash、Independence 五方互异、log WI7 节、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn(248 tasks)/scoped fmt(nop-query)/age-docs 三检 exit 0、nop-query js 2317/2317（含 +13）。roadmap WI7 勾选 post-commit（payload 外）。 payload=9c81954f0603375ebeea22650ca46f1fb2032aae25164eb9be8bccef1f259d4b ownership=whole-files



## Deferred But Adjudicated

（真实 DB → 宿主；传输层 → api；EQL 语法 → WI6）

### WI6 P3 两项（RowConstructor 外层括号形；semantic.mbt:41 注释措辞）

- Classification: `watch-only residual`
- Why Not Blocking Closure: 属 nop-eql 面，非本 WI 触面；语义已正确（外层括号按方言能力位分支），仅声明/措辞 nit。
- Successor Required: `yes`（carrier：WI10 深度审核或下次 nop-eql 维护触面）。
