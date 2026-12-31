---
id: ISS-0059
title: EQL 编译期注入残余三面零落点——一般 EQL AST 默认过滤注入（join/子查询 where 形）、ShardMarkerInjector 表标记改写、fanout 归并执行引擎资格面（SELECT-only/ROW_LIMIT）；OA-1 混合路线裁定（roadmap 权威面 + nop-dao compile_sql 编译缝最小交付）后唯一登记面 = 本 issue
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/audits/2026/2026-12-31-orm-compat-wi12-open-audit.md
  captured_at: 2026-12-31T08:00:00+08:00
observed: 开放式审核 OA-1（P1）实证：port 侧编译期默认过滤（租户 eq + 逻辑删除 flag + 固定 filter + ShardMarkerInjector 表标记）零注入；旧「归 WI6/WI7 载体」路由目标不存在（audit 实证 nop-eql 零模型依赖、WI6/WI7 计划零交付零登记）。WI13 混合路线（roadmap 裁定锚行）：权威面裁定已落 roadmap；port 对应面 = nop-dao `compile_sql` 编译缝最小交付（租户 eq 注入 + flag 过滤注入已交付）；三处残余面仍零实现零登记，需本 issue 逐面承载。
expected: 每一未实现子面有唯一已登记 carrier 与逐面重开条件；范围宣称权威面 = 已交付面 ∪ 本 issue 登记，零环形/零提及短语。
evidence: |
  上游实读（checkout 实 HEAD c8bee6e433a89db4aa13e84ff5880ac623b9d40e）：
  - 编译期默认过滤本体：nop-orm-eql `EqlTransformVisitor.collectDefaultEntityFilter()` L454-470（逻辑删除过滤 + 租户 eq + 固定 filter）+ join 主表 where 注入位 L517-520；`EqlCompiler` L106 `ShardMarkerInjector.inject`；持久 driver 层 `GenSqlHelper.addFixedFilter` L109/L233/L699（load/lock/delete/update SQL）。
  - port：nop-dao `compile_sql` 编译缝已交付租户 eq（TENANT_PARAM 参数槽）+ flag 过滤（WI13 OA-1/OA-2）；nop-eql 零模型依赖（仅 import nop-core/value）→ 模型感知编译缝归属 nop-dao。
  - fanout 资格面：`ShardFanoutEngine` ROW_LIMIT 面（`ERR_ORM_SHARD_FANOUT_ROW_LIMIT_EXCEEDED` 逐分片增量计数）+ OrmErrors L352-358 资格收口（多实体/带值实体混用/非 SELECT/空分片全集）——port 零归并引擎，仅 `resolve_shard` fail-closed 面（WI13 OA-2）。
links:
  - docs/audits/2026/2026-12-31-orm-compat-wi12-open-audit.md
  - docs/roadmaps/nop-orm-compat-roadmap.md
  - docs/issues/ISS-0058-eql-syntax-residual-gap.md
  - docs/issues/ISS-0054-nop-reference-channel-extensions-human-approval.md
---

## 处置与重开条件

唯一 carrier = 本 issue（三面逐节登记；roadmap OA-1 裁定锚行为权威面投影；冻结审计报告零字节）。零 ISS-0054 channel-gap 行（本 issue 三面均为实现缺口登记，非参考通道审批面）。已交付面（不入本 issue 登记）：租户 eq 编译缝注入 + flag 过滤注入（nop-dao `compile_sql`，WI13）+ fanout 空全集 fail-closed（nop-dao `resolve_shard`，WI13）。

### (a) 一般 EQL AST 默认过滤注入（join/子查询 where 形）

上游 `EqlTransformVisitor.collectDefaultEntityFilter()` 对一般 EQL AST（非 compile_sql 单表直译形）的注入分布：join 主表过滤写 where 段（L517-520 isMainSource 位）、子查询表源逐表注入、`filterAlreadyAdded` 幂等位。port 当前仅在 `compile_sql` 单表 where 缝注入。
重开条件：EQL join/子查询 parity 语料或 active case 需要编译期默认过滤在 join/子查询 where 形可观察（含 left/right join 主表 where 段归位）时，另立 WI 承载 nop-eql AST 层注入缝（届时 nop-eql 需引入模型感知输入面）。

### (b) `ShardMarkerInjector` 表标记改写

上游 `EqlCompiler` L106 编译期 `ShardMarkerInjector.inject`——EQL genSql 面注入分片表标记（物理表名改写/标记承载）。port 零对应面（`ShardMarkerInjector` 归属勘误随 roadmap OA-1 锚行：旧「归 WI6」指向不存在）。
重开条件：分片实体 EQL 编译 parity 需要表标记/物理表名改写可观察（如 `@ddl.shard_table_names` 实体经 EQL 编译产出分片表 SQL）时，另立 WI 承载。

### (c) fanout 归并执行引擎资格面（SELECT-only / ROW_LIMIT）

上游 `MissingShardPolicy` FANOUT「仅 SELECT 且满足引擎资格收口；非 SELECT 或越界形态归 ERR_ORM_SHARD_FANOUT_NOT_SUPPORT（多实体/与带值实体混用/空分片全集，OrmErrors L352-358）」+ `ShardFanoutEngine` 逐分片增量计数 ROW_LIMIT 面（`nop.orm.shard.fanout-max-rows`，达限中断、无部分结果）+ `nop.orm.shard.fanout-enabled` 全局开关（关闭时运行期退化为 fail 不静默降级）。port 当前仅 `resolve_shard` 空全集 fail-closed + `fanout_plan` 展开 wire 面，零归并执行引擎、零资格判定、零 ROW_LIMIT。
重开条件：分片 fanout 执行 parity（跨分片归并结果序/聚合下推/行数上限语义）进入验收面或 active case 出现非 SELECT fanout 输入需精确错误投影时，另立 WI 承载归并引擎资格门与计数面。
