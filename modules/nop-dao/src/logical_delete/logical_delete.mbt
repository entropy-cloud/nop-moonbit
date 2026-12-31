/// nop-dao/logical_delete：WI5 DELTA ②——逻辑删除语义投影（onSave 自动
/// 初始化/删除转 UPDATE/查询过滤/实体状态交互/绕过位）。
///
/// 上游锚（@ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，逐文件实名 cite，
/// 闭裁决 (a)）：
/// - `nop-persistence/nop-orm-model/.../OrmEntityModel.java` L82-83/L322/
///   L357：`deleteVersionPropId`/`deleteFlagPropId`/`isUseLogicalDelete`
///   —— 本面消费 WI1 已交付 `nop-orm-model` `OrmEntityModel`
///   `use_logical_delete`/`delete_flag_prop`/`delete_version_prop`
///   （wire-not-rebuild，零重建）。
/// - `nop-persistence/nop-dao/.../DaoConstants.java`：`NO_VALUE`(0)/
///   `YES_VALUE`(1) —— `DELETE_FLAG_NO`/`DELETE_FLAG_YES`。
/// - `nop-persistence/nop-orm/.../persister/LogicalDeleteHelper.java`：
///   onSave——flag 空初始化 NO_VALUE、version 空初始化 0（`on_save_init`）；
///   onDelete——flag/version 同列时写 `env.newDeleteVersion()`、异列时
///   flag=YES_VALUE + version=newDeleteVersion（`on_delete_convert`）。
/// - `nop-persistence/nop-orm/.../persister/EntityPersisterImpl.java`：
///   L308（persist 前 onSave 位）/L338-339（`isUseLogicalDelete &&
///   !disableLogicalDelete` → delete 按 UPDATE（dirty 写集）而非 DELETE
///   派发）/L838-839（Example 查询自动补 flag 过滤）；delete → UPDATE 转
///   判定承载于 `on_delete_convert` + `DeleteWritePlan`。
/// - `nop-persistence/nop-orm/.../sql/GenSqlHelper.java` L495：集合加载 SQL
///   deleteFlag 过滤（`delete_flag_filter`）。
/// - `nop-persistence/nop-orm/.../support/OrmEntity.java` L737-743 +
///   `IOrmEntity.java` L307-309：`orm_disableLogicalDelete` 绕过位
///   （`DISABLE_LOGICAL_DELETE_PROP`/`entity_disable_logical_delete`）。
/// - `IOrmSessionFactory.compileSql(..., disableLogicalDelete, ...)`：
///   编译期默认过滤入口投影 = `compile_sql`（disable 位随计划承载，注入
///   与否可观察）。**勘误（WI13 OA-1）**：旧表述「`EqlTransformVisitor
///   .collectDefaultEntityFilter()` 归 WI6/WI7 载体（Non-Goal (f)）」路由
///   目标不存在（audit 实证）——上游编译期默认过滤本体在 nop-orm-eql 模型
///   感知编译层 `EqlTransformVisitor.collectDefaultEntityFilter()`（checkout
///   实 HEAD `c8bee6e4…` L454-470：逻辑删除过滤 + 租户 eq + 固定 filter 注入；
///   L517-520 join 主表 where 注入位）；port 对应面 = 本包 `compile_sql`
///   编译缝（WI13 最小交付：租户 eq + flag 过滤注入）。一般 EQL AST 注入
///   （join/子查询 where 形）+ `ShardMarkerInjector` 表标记改写 + fanout
///   归并引擎资格面 → ISS-0059 登记。
/// - `CrudBizModel.findLogicalDeleted()`：service 层复用形，Non-Goal (f)。
///
/// 实体状态交互（闭裁决 (c)，对齐 WI2 已交付状态机）：session
/// `internalDelete` MANAGED→DELETING（`orm_session.mbt` INV-OS5，已交付
/// 零重做）；flush 派发时 persister 判 `use_logical_delete &&
/// !disable_logical_delete` → `on_delete_convert` 置 flag/version 后按
/// UPDATE（dirty 写集）派发，终态仍 DELETED；`TRANSIENT|SAVING` 无行可删
/// 与 `MISSING` 不动路径不改变；本面对已删除（DELETED 终态）实体零再派发
/// （状态机守卫，转换面不触碰实体状态）。
///
/// 投影边界：`env.newDeleteVersion()` = 注入 trait `DeleteVersionGenerator`
/// （闭裁决 (e)；单调版本由宿主/测试 mock 承载）；真实 SQL 执行 = 宿主。

///|
/// DaoConstants.NO_VALUE（删除标志未删位）
pub const DELETE_FLAG_NO : Int64 = 0

///|
/// DaoConstants.YES_VALUE（删除标志已删位）
pub const DELETE_FLAG_YES : Int64 = 1

///|
/// `orm_disableLogicalDelete` 扩展属性位（IOrmEntity L307-309 逐字面）
pub const DISABLE_LOGICAL_DELETE_PROP : String = "orm_disableLogicalDelete"

///|
/// `env.newDeleteVersion()` 注入 trait（闭裁决 (e)：注入闭包承载边界）
pub(open) trait DeleteVersionGenerator {
  fn new_delete_version(self : Self) -> Int64
}

///|
/// mock 版本源：从 1 起单调递增（事件序断言载体）
pub struct MockDeleteVersions {
  mut next : Int64
}

///|
pub fn MockDeleteVersions::new() -> MockDeleteVersions {
  { next: 1, }
}

///|
pub impl DeleteVersionGenerator for MockDeleteVersions with fn new_delete_version(
  self,
) -> Int64 {
  let v = self.next
  self.next = self.next + 1
  v
}

///|
/// `isUseLogicalDelete`（OrmEntityModel L322 投影；模型未声明 = 零逻辑删除）
pub fn use_logical_delete(model : @mdl.OrmEntityModel) -> Bool {
  model.use_logical_delete &&
  model.delete_flag_prop != "" &&
  model.delete_version_prop != ""
}

///|
/// `orm_disableLogicalDelete` 绕过位读取（OrmEntity L737-743 投影：
/// 扩展属性 VBool(true) = 绕过）
pub fn entity_disable_logical_delete(e : @session.SessionEntity) -> Bool {
  e.props.get(DISABLE_LOGICAL_DELETE_PROP) is Some(@vae.Value::VBool(true))
}

///|
/// onSave 自动初始化（LogicalDeleteHelper onSave 位；EntityPersisterImpl
/// L308 persist 前调用位）：flag 空初始化 DELETE_FLAG_NO、version 空
/// 初始化 0；已有值不覆盖；非逻辑删除模型零操作。
pub fn on_save_init(
  model : @mdl.OrmEntityModel,
  e : @session.SessionEntity,
) -> Unit {
  if !use_logical_delete(model) {
    return
  }
  if e.props.get(model.delete_flag_prop) is None {
    e.props[model.delete_flag_prop] = @vae.Value::VInt(DELETE_FLAG_NO)
  }
  if e.props.get(model.delete_version_prop) is None {
    e.props[model.delete_version_prop] = @vae.Value::VInt(0L)
  }
}

///|
/// 删除写集（delete → UPDATE 的 dirty 写集；k/v 对 = UPDATE 列面）
pub(all) struct DeleteWritePlan {
  /// true = 逻辑删除（按 UPDATE 派发，EntityPersisterImpl L338-339）；
  /// false = 物理 DELETE
  logical : Bool
  writes : Array[(String, @vae.Value)]
}

///|
/// onDelete 转换（LogicalDeleteHelper onDelete 位）：`use_logical_delete &&
/// !disable_logical_delete` → UPDATE 写集（flag/version 同列时仅写
/// newDeleteVersion，异列时 flag=YES_VALUE + version=newDeleteVersion）；
/// 绕过位/非逻辑删除模型 → 物理 DELETE（写集空）。转换面不触碰实体状态
/// （终态 DELETED 归 WI2 状态机 persisterPostDelete 位，闭裁决 (c)）。
pub fn on_delete_convert(
  model : @mdl.OrmEntityModel,
  e : @session.SessionEntity,
  gen : &DeleteVersionGenerator,
) -> DeleteWritePlan {
  if !use_logical_delete(model) || entity_disable_logical_delete(e) {
    return { logical: false, writes: [], }
  }
  let version = DeleteVersionGenerator::new_delete_version(gen)
  // flag/version 同列：仅写 newDeleteVersion（LogicalDeleteHelper 同列位）
  if model.delete_flag_prop == model.delete_version_prop {
    return {
      logical: true,
      writes: [(model.delete_version_prop, @vae.Value::VInt(version))],
    }
  }
  {
    logical: true,
    writes: [
      (model.delete_flag_prop, @vae.Value::VInt(DELETE_FLAG_YES)),
      (model.delete_version_prop, @vae.Value::VInt(version)),
    ],
  }
}

///|
/// 查询自动补 flag 过滤（EntityPersisterImpl L838-839 Example 位 +
/// GenSqlHelper L495 集合加载位）：`flag = 0` 条件尾插返回 true；模型非
/// 逻辑删除或 `disable`（compileSql disableLogicalDelete 位）→ 零注入
/// 返回 false（filter 注入与否可观察）。
pub fn delete_flag_filter(
  model : @mdl.OrmEntityModel,
  disable : Bool,
  conds : Array[String],
) -> Bool {
  if !use_logical_delete(model) || disable {
    return false
  }
  conds.push("\{model.delete_flag_prop} = \{DELETE_FLAG_NO}")
  true
}

///|
/// `compileSql(..., disableLogicalDelete, ...)` 计划投影：disable 位随计划
/// 承载并驱动 flag 过滤注入；租户 eq 注入（WI13 OA-1 编译缝最小交付）：模型
/// `tenant_prop` 活位且 `tenant_disable` 未置 → 经 `tenant_filter`
/// `TENANT_PARAM` 参数名槽注入（`table.column = :tenant`，参数值随计划
/// `tenant_param` 槽承载——诚实披露：条件文本为参数槽引用形，租户值不经
/// 常量插值进 SQL 文本；同包既有 `flag = 0` 过滤为常量插值形，INV-S6 并存
/// 口径，扩展注入面须走参数通道——ISS-0059 重开条件已载）；上下文无租户
/// fail-closed 与 `orm_disableTenantFilter` 跳过位随 `tenant_filter` 承载
/// （上游 GenSqlHelper L485-492 tenant eq 注入位）。注入序 = 上游
/// addFixedFilter 序（tenant 先于 logicalDelete）。
pub(all) struct CompiledSql {
  text : String
  disable_logical_delete : Bool
  /// 租户参数槽（param_name = `TENANT_PARAM`，param_value = 生效租户）；
  /// 零注入 = None
  tenant_param : (String, String)?
}

///|
pub fn compile_sql(
  model : @mdl.OrmEntityModel,
  base_where : Array[String],
  disable : Bool,
  tenant_disable : Bool,
  provider : &@tenant.TenantProvider,
) -> CompiledSql raise Error {
  let conds : Array[String] = []
  for c in base_where {
    conds.push(c)
  }
  let tenant_param : (String, String)? = match
    @tenant.tenant_filter(model, provider, tenant_disable) {
    Some(f) => {
      conds.push(@tenant.TenantFilter::sql(f))
      Some((f.param_name, f.param_value))
    }
    None => None
  }
  ignore(delete_flag_filter(model, disable, conds))
  let mut text = "SELECT * FROM \{model.table_name}"
  if conds.length() > 0 {
    text = "\{text} WHERE \{conds.join(" AND ")}"
  }
  { text, disable_logical_delete: disable, tenant_param, }
}
