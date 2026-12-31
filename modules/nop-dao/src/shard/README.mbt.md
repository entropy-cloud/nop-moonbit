// nop-dao/shard
//
// WI5 DELTA ③——分片运行时投影（上游 @ pin
// `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 逐文件实名锚，cite 见
// `shard.mbt` 包头注）：
//
// - `ShardMissingPolicy` 闭集 = MissingShardPolicy NONE/FAIL/DEFAULT_SHARD/
//   FANOUT 逐值；缺分片键 + FAIL → `EShardConditionMissing` fail-fast
//   （错误码字面 `ERR_ORM_SHARD_CONDITION_MISSING`）。
// - `resolve_shard` FANOUT 位（WI13 OA-2）：分片全集（`physical` 入参）
//   真展开；**空全集 = fail-closed raise `EShardFanoutNotSupport`（错误码
//   字面 `ERR_ORM_SHARD_FANOUT_NOT_SUPPORT`；上游 MissingShardPolicy
//   「空分片全集归 ERR_ORM_SHARD_FANOUT_NOT_SUPPORT」+ OrmErrors L358
//   define 字面 `nop.err.orm.shard.fanout-not-support`）——勘误：本 README
//   及 `shard.mbt` 头注旧表述「空 physical 经 WI2 面回退逻辑表」（静默
//   降级单逻辑表）与上游 fail-closed 语义相悖，已随 WI13 删除，零残留。
//   一般 fanout 资格面（SELECT-only / ROW_LIMIT 归并引擎资格）归
//   ISS-0059 登记。
// - `ShardSelector` 注入 trait = IShardSelector；`ForcedShardSelector` 强制
//   分片投影；`ShardSelection` 单 querySpace 约束（结构单字段承载）。
// - `FanoutQueryPlan`/`fanout_plan`：fanout 归并投影——**wire 消费 WI2 已
//   交付 `nop-orm-model` `@ddl.shard_table_names` N 表展开面**
//   （`shardTableName ?? tableName` 回退 + INV-DE3 fail-closed，db-schema
//   WI2 裁决），零重建。
// - `ShardMarkerInjector`（EQL 分片标记）归 WI6 载体；事务一致性复用 WI4
//   `TxTemplate` 面零重做（闭裁决 (d)）。
//
// 投影边界：真实多数据源/分片中间件/物理路由 = 宿主（Non-Goals）；实体
// 模型面消费 WI1 已交付 `OrmEntityModel`（wire-not-rebuild）；选择边界 =
// 注入闭包（闭裁决 (e)），零真实连接。
