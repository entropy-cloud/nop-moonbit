/// nop-dao/shard：WI5 DELTA ③——分片运行时投影（缺分片键 fail-fast/缺省
/// 分片/fanout 归并/强制选择器；DDL 展开面 wire-not-rebuild，闭裁决 (d)）。
///
/// 上游锚（@ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，逐文件实名 cite，
/// 闭裁决 (a)）：
/// - `nop-persistence/nop-dao/.../shard/IShardSelector.java`：分片选择面
///   （`ShardSelector` 注入 trait，延续 WI2/WI4 注入闭包先例形，闭裁决 (e)）。
/// - 同目录 `MissingShardPolicy.java`：NONE/FAIL/DEFAULT_SHARD/FANOUT 四值
///   闭集（`ShardMissingPolicy`）；FAIL 缺分片键抛
///   `ERR_ORM_SHARD_CONDITION_MISSING` fail-fast（`EShardConditionMissing`，
///   错误码字面 `SHARD_CONDITION_MISSING`）。
/// - 同目录 `ShardSelection.java`：单 querySpace 约束（`ShardSelection`
///   单 `query_space` 字段承载——结构即约束）。
/// - `nop-persistence/nop-orm/.../loader/FanoutQueryPlan.java` + `ForcedShardSelector.java`：
///   fanout 归并投影（`FanoutQueryPlan`）/强制分片投影（`ForcedShardSelector`）。
///   FANOUT 展开按分片全集执行：全集空 = 资格越界 fail-closed（WI13 OA-2；
///   上游 MissingShardPolicy.java FANOUT 位「空分片全集归
///   ERR_ORM_SHARD_FANOUT_NOT_SUPPORT」；本面锚实读 checkout 实 HEAD
///   `c8bee6e4…`，OrmErrors.java L358 错误码字面
///   `nop.err.orm.shard.fanout-not-support`）。
/// - `nop-persistence/nop-orm/.../ddl/ShardDdlHelper.java`（N 表展开）：
///   **已由 WI2 交付**（`nop-orm-model` `@ddl.shard_table_names`，
///   `shardTableName ?? tableName` 回退 + INV-DE3 fail-closed）——本 WI 只
///   wire 消费（`fanout_plan` 直调 WI2 面），零重建。
/// - `EqlMarkerInjector/ShardMarkerInjector.java`（EQL 分片标记）：归 WI6
///   载体（Non-Goal (f)）。
/// - 事务一致性（闭裁决 (d)）：分片事务边界复用 WI4 `TxTemplate` 面，本包
///   零重做事务。
///
/// 投影边界：真实多数据源/分片中间件 = 宿主（Non-Goals）；实体模型面消费
/// WI1 已交付 `OrmEntityModel.shard_prop`（wire-not-rebuild）。

///|
/// 错误码字面（`ERR_ORM_SHARD_CONDITION_MISSING` 主码后缀；MissingShardPolicy
/// FAIL fail-fast 位）
pub const SHARD_CONDITION_MISSING : String = "ERR_ORM_SHARD_CONDITION_MISSING"

///|
/// `ERR_ORM_SHARD_FANOUT_NOT_SUPPORT` 主码后缀（WI13 OA-2；上游 OrmErrors
/// L358 define 字面 `nop.err.orm.shard.fanout-not-support`——fanout 资格
/// 越界 fail-closed 名面投影）
pub const SHARD_FANOUT_NOT_SUPPORT : String = "ERR_ORM_SHARD_FANOUT_NOT_SUPPORT"

///|
/// 缺分片键策略闭集（MissingShardPolicy NONE/FAIL/DEFAULT_SHARD/FANOUT 逐值）
#derive(Eq, Debug)
pub(all) enum ShardMissingPolicy {
  /// NONE：无分片语义（按逻辑表执行）
  PolicyNone
  /// FAIL：缺分片键 fail-fast（ERR_ORM_SHARD_CONDITION_MISSING）
  Fail
  /// DEFAULT_SHARD：回落缺省分片（逻辑表名位）
  DefaultShard
  /// FANOUT：全分片归并（FanoutQueryPlan 位）
  Fanout
}

///|
/// 分片选择结果（ShardSelection.java 单 querySpace 约束：结构单字段承载）
pub(all) struct ShardSelection {
  shard_table : String
  query_space : String
}

///|
/// 分片选择面（IShardSelector 投影；shard_key None = 未命中）
pub(open) trait ShardSelector {
  fn select_shard(self : Self, entity_name : String, shard_key : @vae.Value?) -> ShardSelection raise Error
}

///|
/// 强制分片选择器（ForcedShardSelector 投影：恒选指定物理表）
pub struct ForcedShardSelector {
  forced : String
  query_space : String
}

///|
pub fn ForcedShardSelector::new(
  forced : String,
  query_space : String,
) -> ForcedShardSelector {
  { forced, query_space, }
}

///|
pub impl ShardSelector for ForcedShardSelector with fn select_shard(
  self,
  _entity_name : String,
  _shard_key : @vae.Value?,
) -> ShardSelection raise Error {
  { shard_table: self.forced, query_space: self.query_space, }
}

///|
/// fanout 归并计划（FanoutQueryPlan 投影：N 物理表归并执行域）
pub(all) struct FanoutQueryPlan {
  table_names : Array[String]
}

///|
/// fanout 计划构造——**wire 消费 WI2 已交付面**：`@ddl.shard_table_names`
/// （ShardDdlHelper `shardTableName ?? tableName` 回退 + INV-DE3 空数组
/// 回退逻辑表/重复·空串 fail-closed），零重建。
pub fn fanout_plan(
  model : @mdl.OrmEntityModel,
  physical : Array[String],
) -> FanoutQueryPlan raise @mdl.OrmModelError {
  { table_names: @ddl.shard_table_names(model, physical), }
}

///|
/// WI5 分片错误面（MissingShardPolicy FAIL fail-fast 投影）
#derive(Eq, Debug)
pub suberror ShardError {
  /// ERR_ORM_SHARD_CONDITION_MISSING：缺分片键且策略 FAIL
  EShardConditionMissing(String)
  /// ERR_ORM_SHARD_FANOUT_NOT_SUPPORT：fanout 资格越界（空分片全集，WI13 OA-2）
  EShardFanoutNotSupport(String)
}

///|
/// 路由结果闭集：单分片（命中键）/全分片归并（fanout）/逻辑表（无分片语义）
pub(all) enum ShardRoute {
  Single(ShardSelection)
  Fanout(FanoutQueryPlan)
  Logical(String)
}

///|
/// 分片路由判定：shard_key 命中 → selector 单分片选择（单 querySpace）；
/// 缺键按 `MissingShardPolicy`——FAIL fail-fast（错误码字面
/// `SHARD_CONDITION_MISSING`）/DEFAULT_SHARD 回落逻辑表名/FANOUT 分片全集
/// 真展开（`physical` 全集入参；**空全集 = fail-closed raise
/// EShardFanoutNotSupport，零静默回退/零单表降级**——上游
/// MissingShardPolicy FANOUT「空分片全集归 ERR_ORM_SHARD_FANOUT_NOT_SUPPORT」，
/// WI13 OA-2）/NONE 按逻辑表执行。`fanout_plan` 直调面保持 WI2 wire 语义
/// 零回归（直调不经过本 fail-closed 门）。
pub fn resolve_shard(
  model : @mdl.OrmEntityModel,
  policy : ShardMissingPolicy,
  selector : &ShardSelector,
  shard_key : @vae.Value?,
  physical : Array[String],
) -> ShardRoute raise Error {
  match shard_key {
    Some(_) =>
      ShardRoute::Single(
        ShardSelector::select_shard(selector, model.name, shard_key),
      )
    None =>
      match policy {
        Fail =>
          raise ShardError::EShardConditionMissing(SHARD_CONDITION_MISSING)
        DefaultShard =>
          ShardRoute::Single({
            shard_table: model.table_name,
            query_space: "default",
          })
        Fanout => {
          if physical.length() == 0 {
            raise ShardError::EShardFanoutNotSupport(SHARD_FANOUT_NOT_SUPPORT)
          }
          ShardRoute::Fanout(fanout_plan(model, physical))
        }
        PolicyNone => ShardRoute::Logical(model.table_name)
      }
  }
}
