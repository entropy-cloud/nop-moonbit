/// nop-dao/ext：WI8 DELTA ②——自定义实体/DAO/方言三扩展点注册/替换面。
///
/// 上游锚（@ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，逐文件实名）：
/// - 实体扩展点：`nop-persistence/nop-orm/src/main/java/io/nop/orm/dao/OrmDaoProvider.java`
///   + `support/DynamicOrmEntity.java`（动态实体实现装配位）——实体实现注册/
///   替换投影为「实体名 → EntityFactory」注册表。
/// - DAO 扩展点：`nop-persistence/nop-dao/src/main/java/io/nop/dao/api/IEntityDao.java`
///   （getEntityName/getTableName/isUseLogicalDelete/isUseTenant 元数据族 L37+）
///   + `nop-orm/src/main/java/io/nop/orm/dao/IOrmEntityDao.java`/`OrmEntityDao.java`
///   （每实体 DAO 装配位）——DAO 实现「实体名 → CustomDao」注册/替换投影。
/// - 方言扩展点：`nop-persistence/nop-dao/src/main/resources/_vfs/nop/dao/dialect/*.dialect.xml`
///   方言声明族（WI6 实名锚 GenSqlHelper 分页投影消费）——方言扩展 wire 消费
///   WI6 `@eql.SqlDialect`/`@eql.Capability`：扩展只做能力位输入变换
///   （Capability → Capability），SQL 生成器（gen_sem_sql）零重建零改动。
///
/// INV-EX1（注册/替换语义）：register 同名已注册 = 替换并返回 true（替换可
/// 观察）；未注册 = 新增返回 false。
/// INV-EX2（缺省回退）：解析未注册实体名 = 缺省实现（动态实体缺省工厂 /
/// DefaultDao 模型投影），响亮语义仅对显式 require 面。
/// INV-EX3（方言零重建）：扩展链按注册序叠加于 `Capability::of(base)` 之上，
/// SQL 生成面零触碰——能力位是 WI6 SQL 生成的唯一输入旋钮。

///|
/// 扩展点错误面
#derive(Eq, Debug)
pub suberror ExtError {
  /// 显式 require 未注册实体（UnknownEntityException 位投影）
  EEntityNotRegistered(String)
  /// 显式 require 未注册 DAO
  EDaoNotRegistered(String)
}

///|
/// ── 扩展点 1：自定义实体 ─────────────────────────────────────────────
/// 实体实现工厂（上游 OrmDaoProvider 实体装配 + DynamicOrmEntity 动态实现位）
pub(open) trait EntityFactory {
  fn entity_name(Self) -> String
  fn new_entity(Self, @mdl.OrmEntityModel) -> @dynamic.DynamicOrmEntity raise Error
}

///|
/// 缺省动态实体工厂（DynamicOrmEntity 动态实现装配投影）
pub struct DefaultEntityFactory {
  name : String
}

///|
pub impl EntityFactory for DefaultEntityFactory with fn entity_name(self) -> String {
  self.name
}

///|
pub impl EntityFactory for DefaultEntityFactory with fn new_entity(
  _self,
  model : @mdl.OrmEntityModel,
) -> @dynamic.DynamicOrmEntity raise Error {
  @dynamic.DynamicOrmEntity::new(model)
}

///|
/// 自定义实体扩展注册表（INV-EX1/EX2）
pub struct EntityRegistry {
  factories : Map[String, &EntityFactory]
}

///|
pub fn EntityRegistry::new() -> EntityRegistry {
  { factories: Map([]), }
}

///|
/// 注册/替换（INV-EX1：同名替换返回 true，可观察）
pub fn EntityRegistry::register(
  self : EntityRegistry,
  f : &EntityFactory,
) -> Bool {
  let replaced = self.factories.get(EntityFactory::entity_name(f)) is Some(_)
  self.factories[EntityFactory::entity_name(f)] = f
  replaced
}

///|
/// 解析（INV-EX2：未注册回退缺省动态实体工厂）
pub fn EntityRegistry::resolve(
  self : EntityRegistry,
  name : String,
  model : @mdl.OrmEntityModel,
) -> @dynamic.DynamicOrmEntity raise Error {
  match self.factories.get(name) {
    Some(f) => EntityFactory::new_entity(f, model)
    None => EntityFactory::new_entity(DefaultEntityFactory::{ name, }, model)
  }
}

///|
/// 显式 require（未注册响亮）
pub fn EntityRegistry::require(
  self : EntityRegistry,
  name : String,
) -> &EntityFactory raise ExtError {
  match self.factories.get(name) {
    Some(f) => f
    None => raise ExtError::EEntityNotRegistered(name)
  }
}

///|
/// ── 扩展点 2：自定义 DAO ─────────────────────────────────────────────
/// DAO 元数据面（IEntityDao getEntityName/getTableName/isUseLogicalDelete/
/// isUseTenant 族投影；每实体 DAO 替换位）
pub(open) trait CustomDao {
  fn entity_name(Self) -> String
  fn table_name(Self) -> String
  fn use_logical_delete(Self) -> Bool
  fn use_tenant(Self) -> Bool
}

///|
/// 缺省 DAO（模型投影：IEntityDao 元数据族默认实现位）
pub struct DefaultDao {
  model : @mdl.OrmEntityModel
}

///|
pub impl CustomDao for DefaultDao with fn entity_name(self) -> String {
  self.model.name
}

///|
pub impl CustomDao for DefaultDao with fn table_name(self) -> String {
  self.model.table_name
}

///|
pub impl CustomDao for DefaultDao with fn use_logical_delete(self) -> Bool {
  self.model.use_logical_delete && self.model.delete_flag_prop != ""
}

///|
pub impl CustomDao for DefaultDao with fn use_tenant(self) -> Bool {
  self.model.tenant_prop != ""
}

///|
/// DAO 扩展注册表（INV-EX1/EX2）
pub struct DaoRegistry {
  daos : Map[String, &CustomDao]
}

///|
pub fn DaoRegistry::new() -> DaoRegistry {
  { daos: Map([]), }
}

///|
/// 注册/替换（INV-EX1）
pub fn DaoRegistry::register(self : DaoRegistry, d : &CustomDao) -> Bool {
  let replaced = self.daos.get(CustomDao::entity_name(d)) is Some(_)
  self.daos[CustomDao::entity_name(d)] = d
  replaced
}

///|
/// 解析（INV-EX2：未注册回退模型投影缺省 DAO）
pub fn DaoRegistry::resolve(
  self : DaoRegistry,
  name : String,
  model : @mdl.OrmEntityModel,
) -> &CustomDao {
  match self.daos.get(name) {
    Some(d) => d
    None => DefaultDao::{ model, }
  }
}

///|
/// 显式 require（未注册响亮）
pub fn DaoRegistry::require(
  self : DaoRegistry,
  name : String,
) -> &CustomDao raise ExtError {
  match self.daos.get(name) {
    Some(d) => d
    None => raise ExtError::EDaoNotRegistered(name)
  }
}

///|
/// ── 扩展点 3：自定义方言 ─────────────────────────────────────────────
/// 方言扩展（WI6 Capability 输入变换面；`.dialect.xml` 方言声明族投影——
/// 分页/标识符引用等能力声明经扩展注入，SQL 生成器零重建 INV-EX3）
pub(open) trait DialectExtension {
  fn name(Self) -> String
  fn apply(Self, base : @eql.Capability) -> @eql.Capability
}

///|
/// 方言扩展注册表（注册序叠加）
pub struct DialectRegistry {
  extensions : Array[&DialectExtension]
}

///|
pub fn DialectRegistry::new() -> DialectRegistry {
  { extensions: [], }
}

///|
/// 注册/替换（INV-EX1：同名扩展替换原位，返回 true）
pub fn DialectRegistry::register(
  self : DialectRegistry,
  e : &DialectExtension,
) -> Bool {
  let n = DialectExtension::name(e)
  for i in 0..<self.extensions.length() {
    if DialectExtension::name(self.extensions[i]) == n {
      self.extensions[i] = e
      return true
    }
  }
  self.extensions.push(e)
  false
}

///|
/// 解析方言最终能力位（INV-EX3：Capability::of(base) 后按注册序叠加扩展；
/// 输出即 WI6 SQL 生成面（gen_sem_sql 族）的能力输入，生成器零触碰）
pub fn DialectRegistry::resolve(
  self : DialectRegistry,
  base : @eql.SqlDialect,
) -> @eql.Capability {
  let mut cap = @eql.Capability::of(base)
  for e in self.extensions {
    cap = DialectExtension::apply(e, cap)
  }
  cap
}
