/// WI8 测试族：自定义实体/DAO/方言三扩展点。
/// 上游实名锚：OrmDaoProvider.java + DynamicOrmEntity.java（实体装配）、
/// IEntityDao.java（getEntityName/getTableName/isUseLogicalDelete/isUseTenant
/// 元数据族）+ IOrmEntityDao.java/OrmEntityDao.java（每实体 DAO）、
/// dialect/*.dialect.xml 方言声明族（WI6 Capability 消费）。

///|
fn ext_model() -> @mdl.OrmEntityModel {
  @mdl.OrmEntityModel::new("User", "t_user")
}

///|
/// 自定义实体工厂桩（实体扩展点：注册/替换可观察）
priv struct TaggedFactory {
  name : String
}

///|
impl EntityFactory for TaggedFactory with fn entity_name(self) -> String {
  self.name
}

///|
impl EntityFactory for TaggedFactory with fn new_entity(
  self,
  model : @mdl.OrmEntityModel,
) -> @dynamic.DynamicOrmEntity raise Error {
  let e = @dynamic.DynamicOrmEntity::new(model)
  // 自定义装配痕迹：以 view 字段登记名面承载（可观察位）
  e.add_view_field("custom:\{self.name}")
  e
}

///|
/// 自定义 DAO 桩（DAO 扩展点：元数据替换面）
priv struct ArchiveDao {
  name : String
}

///|
impl CustomDao for ArchiveDao with fn entity_name(self) -> String {
  self.name
}

///|
impl CustomDao for ArchiveDao with fn table_name(_self) -> String {
  "t_archive_user"
}

///|
impl CustomDao for ArchiveDao with fn use_logical_delete(_self) -> Bool {
  false
}

///|
impl CustomDao for ArchiveDao with fn use_tenant(_self) -> Bool {
  false
}

///|
/// 方言扩展桩：把 OFFSET..FETCH 能力位打开（WI6 Capability 输入变换）
priv struct FetchEnabledExt {
  tag : String
}

///|
impl DialectExtension for FetchEnabledExt with fn name(self) -> String {
  self.tag
}

///|
impl DialectExtension for FetchEnabledExt with fn apply(
  _self,
  base : @eql.Capability,
) -> @eql.Capability {
  {
    supports_fetch: true,
    rownum_paging: base.rownum_paging,
    supports_nulls_order: base.supports_nulls_order,
    values_form: base.values_form,
  }
}

///|
/// 方言扩展桩 2：保持全部位不变（叠加序/替换语义观察位）
priv struct NoopExt {
  tag : String
}

///|
impl DialectExtension for NoopExt with fn name(self) -> String {
  self.tag
}

///|
impl DialectExtension for NoopExt with fn apply(_self, base : @eql.Capability) -> @eql.Capability {
  base
}

///|
/// 扩展点 1：自定义实体注册/替换/缺省回退
test "实体扩展点：register 替换语义可观察、resolve 回退缺省动态实体工厂（OrmDaoProvider 装配位）" {
  let reg = EntityRegistry::new()
  // 未注册回退缺省工厂（INV-EX2）：resolve 产出 DynamicOrmEntity
  let e = reg.resolve("User", ext_model())
  assert_eq(e.entity_name(), "User")
  // 显式 require 未注册响亮
  let raised = try {
    ignore(reg.require("User"))
    false
  } catch {
    ExtError::EEntityNotRegistered("User") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  // 注册（首次 = false）
  assert_eq(reg.register(TaggedFactory::{ name: "User", }), false)
  let f = reg.require("User")
  assert_eq(EntityFactory::entity_name(f), "User")
  // 替换（同名 = true，INV-EX1）
  assert_eq(reg.register(TaggedFactory::{ name: "User", }), true)
  // 自定义工厂装配痕迹可观察
  let e2 = reg.resolve("User", ext_model())
  assert_eq(e2.prop_kind("custom:User"), @dynamic.KView)
}

///|
/// 扩展点 2：自定义 DAO 注册/替换/缺省模型投影
test "DAO 扩展点：register 替换语义、DefaultDao 模型投影、自定义 DAO 元数据替换（IEntityDao 元数据族）" {
  let reg = DaoRegistry::new()
  // 未注册回退缺省 DAO（IEntityDao 元数据默认实现位投影）
  let mut m = ext_model()
  let d = reg.resolve("User", m)
  assert_eq(CustomDao::table_name(d), "t_user")
  assert_eq(CustomDao::use_logical_delete(d), false)
  assert_eq(CustomDao::use_tenant(d), false)
  // 模型带逻辑删除/租户声明 → 缺省 DAO 投影翻转
  m = {
    ..m,
    use_logical_delete: true,
    delete_flag_prop: "deleted",
    tenant_prop: "tenant",
  }
  let d2 = reg.resolve("User", m)
  assert_eq(CustomDao::use_logical_delete(d2), true)
  assert_eq(CustomDao::use_tenant(d2), true)
  // 显式 require 未注册响亮
  let raised = try {
    ignore(reg.require("User"))
    false
  } catch {
    ExtError::EDaoNotRegistered("User") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  // 注册 + 替换语义
  assert_eq(reg.register(ArchiveDao::{ name: "User", }), false)
  assert_eq(reg.register(ArchiveDao::{ name: "User", }), true)
  let d3 = reg.resolve("User", m)
  assert_eq(CustomDao::table_name(d3), "t_archive_user")
  assert_eq(CustomDao::use_logical_delete(d3), false)
}

///|
/// 扩展点 3：方言扩展 wire 消费 WI6 Capability，零 SQL 生成重建
test "方言扩展点：Capability 输入变换叠加（MySql 基座开 fetch 位）+ 同名替换 + 注册序（dialect.xml 能力声明投影）" {
  let reg = DialectRegistry::new()
  // 基线：MySql 默认能力位（supports_fetch = false）
  let base = @eql.Capability::of(@eql.MySqlD)
  assert_eq(base.supports_fetch, false)
  assert_eq(base.values_form, @eql.RowConstructor)
  // 注册序：FetchEnabled 先、Noop 后
  assert_eq(reg.register(FetchEnabledExt::{ tag: "fetch", }), false)
  assert_eq(reg.register(NoopExt::{ tag: "noop", }), false)
  let cap = reg.resolve(@eql.MySqlD)
  // 扩展变换生效（INV-EX3：仅能力位旋钮，生成器零触碰）
  assert_eq(cap.supports_fetch, true)
  assert_eq(cap.values_form, @eql.RowConstructor)
  assert_eq(cap.supports_nulls_order, false)
  // 同名替换（INV-EX1）：再注册 fetch 名替换原位（仍 = true）
  assert_eq(reg.register(FetchEnabledExt::{ tag: "fetch", }), true)
  assert_eq(reg.resolve(@eql.MySqlD).supports_fetch, true)
  // 其他方言基座不受未注册扩展影响（Postgres 原生支持 fetch）
  assert_eq(@eql.Capability::of(@eql.PostgresD).supports_fetch, true)
}
