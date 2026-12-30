/// nop-dao/dynamic：WI8 DELTA ①——`DynamicOrmEntity` 动态实体面 + 计算/component/
/// view/domain 四类支持边界（逐类进/不进边界表）。
///
/// 上游锚（@ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，逐文件实名）：
/// - `nop-persistence/nop-orm/src/main/java/io/nop/orm/support/DynamicOrmEntity.java`：
///   map 承载属性存取（`MapOfInt values` + `refProps`）/prop_get 分派（column/
///   toOne/toMany/alias/component/compute/id ~L219-259）/prop_set 门禁（toMany
///   与不可写 prop → ERR_ORM_ENTITY_PROP_NOT_ALLOW_SET ~L261-277）/
///   orm_entityName 缺模型 → ERR_ORM_ENTITY_NO_ENTITY_NAME（OrmErrors L176）。
/// - `nop-persistence/nop-orm-model/src/main/java/io/nop/orm/model/IEntityComponentModel.java`：
///   `getColumnPropIdMap()` 组件属性名→实体列 propId 映射位（嵌套列映射进主表）。
/// - `.../IComputePropModel.java`：`getValue/setValue` 计算位（IEvalAction）。
/// - `.../IEntityPropModel.java`：`isComponentModel/isComputeModel/isColumnModel`
///   分派谓词位（L58-83）。
/// - view/domain 模型位：`OrmViewEntityModel`/`OrmDomainModel` 族（WI1 模型面
///   显式排除；本面以声明式 view 字段表 + WI1 `OrmDomainModel`/`sync_column_domain`
///   wire 消费承载支持边界，不重建模型清单）。
///
/// 四类支持边界表（INV-DY1，逐类进/不进；test 族逐类直证）：
/// | 类      | 可读 | 可写 | 进 flush 写集（主表 INSERT/UPDATE 列） | 进 session 级联 |
/// | compute | yes  | no   | no（只读投影，不落写集）               | no              |
/// | component | yes | yes（嵌套面） | yes（嵌套列映射进主表 SQL）    | yes             |
/// | view    | yes  | no   | no（只读，排除出 INSERT/UPDATE）       | no              |
/// | domain  | —    | —    | 经 WI1 stdSqlType↔stdDataType 映射扩列 | —               |
///
/// INV-DY2（同一 session 面接线）：动态实体经 `to_session_entity` 投影为 WI2
/// `SessionEntity`（TRANSIENT 起步），save/flush/事件派发全走既有 session 面，
/// 零第二套会话语义。
/// INV-DY3（domain 扩展零重建）：`apply_domain` 只调用 WI1 `sync_column_domain`
/// + `resolve_sql_type`/`default_data_type_name`（stdSqlType↔stdDataType 28 对
/// 映射消费），未知 sql 类型响亮错误（fail-loud，无静默猜测）。
/// INV-DY4（WI9 carrier）：二级缓存/失效/事件投影/批量一致性归 WI9，本面触
/// session 一级缓存（identity map）即止（slice 包同名声明位）。

///|
/// 动态实体错误面（上游 OrmErrors 码位投影；additive 谱系）
#derive(Eq, Debug)
pub suberror DynError {
  /// nop.err.orm.entity.no-entity-name（OrmErrors L176；DynamicOrmEntity
  /// orm_entityName 缺模型名位）
  ENoEntityName
  /// nop.err.orm.entity-prop-not-allow-set（ORM L224；prop 不可写——
  /// compute/view/toMany 关系等只读面）
  EPropNotAllowSet(String, String)
  /// 模型无此属性（requireEntityModel().getProp null 位投影）
  EUnknownProp(String, String)
  /// 组件无此嵌套属性（IEntityComponentModel.getProp null 位投影）
  EComponentPropUnknown(String, String, String)
  /// 主键列缺值（orm_id 无法构建位投影）
  EPkMissing(String)
}

///|
/// 属性类别分派（上游 IEntityPropModel 谓词族投影；边界表行键）
#derive(Eq, Debug)
pub(all) enum DynPropKind {
  /// 单列主键（id prop）
  KId
  /// 普通列（isColumnModel）
  KColumn
  /// 计算属性（isComputeModel；只读投影）
  KCompute
  /// 嵌入组件（isComponentModel；嵌套列映射进主表）
  KComponent
  /// view 字段（OrmViewEntityModel 族投影；只读，排除出写集）
  KView
  /// 关系属性（toOne/toMany；refProps 缓存位）
  KRelation
  /// 模型未声明
  KUnknown
}

///|
/// 边界表行（INV-DY1 单元；readable/writable/in_flush_write_set/in_cascade）
#derive(Eq, Debug)
pub(all) struct BoundaryEntry {
  readable : Bool
  writable : Bool
  in_flush_write_set : Bool
  in_cascade : Bool
}

///|
/// 四类边界表（逐类进/不进；含 column/id/relation 基线行）。
/// compute = 只读投影 NOT in flush write set；component = 嵌套列映射进主表 SQL
/// + session 级联；view = 只读，排除出 INSERT/UPDATE；domain 经 `apply_domain`
/// 扩列（非属性类，不经本表）。
pub fn boundary_of(kind : DynPropKind) -> BoundaryEntry {
  match kind {
    KId | KColumn =>
      BoundaryEntry::{
        readable: true,
        writable: true,
        in_flush_write_set: true,
        in_cascade: true,
      }
    KCompute =>
      BoundaryEntry::{
        readable: true,
        writable: false,
        in_flush_write_set: false,
        in_cascade: false,
      }
    KComponent =>
      BoundaryEntry::{
        readable: true,
        writable: true,
        in_flush_write_set: true,
        in_cascade: true,
      }
    KView =>
      BoundaryEntry::{
        readable: true,
        writable: false,
        in_flush_write_set: false,
        in_cascade: false,
      }
    // 关系属性：toMany 写拒绝（上游 prop_set toMany → NOT_ALLOW_SET 位）
    KRelation | KUnknown =>
      BoundaryEntry::{
        readable: true,
        writable: false,
        in_flush_write_set: false,
        in_cascade: false,
      }
  }
}

///|
/// 计算属性 getter 注入面（上游 IComputePropModel.getGetter/getValue 的
/// IEvalAction 注入投影；本面零表达式求值引擎，宿主闭包承载）
pub(open) trait ComputeGetter {
  fn compute(Self) -> @vae.Value raise Error
}

///|
/// 动态实体（DynamicOrmEntity 投影：map 承载属性存储）
pub struct DynamicOrmEntity {
  model : @mdl.OrmEntityModel
  /// 列属性存储（上游 MapOfInt values 的名键投影面）
  values : Map[String, @vae.Value]
  /// 关系/组件缓存位（上游 refProps）
  refs : Map[String, @vae.Value]
  /// 组件模型声明（上游 entityModel components 位；WI1 模型面排除，本面声明式承载）
  components : Array[@mdl.OrmComponentModel]
  /// view 字段名表（只读声明；OrmViewEntityModel/ViewField 投影）
  view_fields : Array[String]
  /// 计算属性注入位（prop 名 → getter）
  compute_getters : Map[String, &ComputeGetter]
}

///|
pub fn DynamicOrmEntity::new(model : @mdl.OrmEntityModel) -> DynamicOrmEntity {
  {
    model,
    values: Map([]),
    refs: Map([]),
    components: [],
    view_fields: [],
    compute_getters: Map([]),
  }
}

///|
/// 实体名（orm_entityName 位：缺名 = ENoEntityName）
pub fn DynamicOrmEntity::entity_name(
  self : DynamicOrmEntity,
) -> String raise DynError {
  if self.model.name == "" {
    raise DynError::ENoEntityName
  }
  self.model.name
}

///|
/// 组件模型注册（声明式；重复名响亮）
pub fn DynamicOrmEntity::add_component(
  self : DynamicOrmEntity,
  comp : @mdl.OrmComponentModel,
) -> Unit raise DynError {
  for c in self.components {
    if c.name == comp.name {
      raise DynError::EComponentPropUnknown(
        self.model.name,
        comp.name,
        comp.name,
      )
    }
  }
  self.components.push(comp)
}

///|
/// view 字段注册（只读声明）
pub fn DynamicOrmEntity::add_view_field(
  self : DynamicOrmEntity,
  name : String,
) -> Unit {
  self.view_fields.push(name)
}

///|
/// 计算属性注册
pub fn DynamicOrmEntity::add_compute(
  self : DynamicOrmEntity,
  name : String,
  getter : &ComputeGetter,
) -> Unit {
  self.compute_getters[name] = getter
}

///|
/// 属性类别分派（prop_get/prop_set 共用谓词序；view/compute 声明优先于列匹配）
pub fn DynamicOrmEntity::prop_kind(
  self : DynamicOrmEntity,
  name : String,
) -> DynPropKind {
  if self.compute_getters.get(name) is Some(_) {
    return KCompute
  }
  for v in self.view_fields {
    if v == name {
      return KView
    }
  }
  for c in self.components {
    if c.name == name {
      return KComponent
    }
  }
  for col in self.model.columns {
    if col.name == name {
      if col.primary {
        return KId
      }
      return KColumn
    }
  }
  if self.model.relations.length() > 0 {
    for r in self.model.relations {
      if r.name() == name {
        return KRelation
      }
    }
  }
  KUnknown
}

///|
/// 单列主键名（无主键列 = ""）
fn DynamicOrmEntity::pk_column(self : DynamicOrmEntity) -> String {
  for col in self.model.columns {
    if col.primary {
      return col.name
    }
  }
  ""
}

///|
/// prop_get（上游 prop_get 分派序投影）：列→存储位取值（缺失 = None/null 投影）；
/// id→主键值；compute→getter 求值（只读投影）；component→嵌套 VMap（经列映射
/// 反查）；view→列值只读返回；relation→refs 缓存位。
pub fn DynamicOrmEntity::prop_get(
  self : DynamicOrmEntity,
  name : String,
) -> @vae.Value? raise Error {
  ignore(DynamicOrmEntity::entity_name(self))
  match DynamicOrmEntity::prop_kind(self, name) {
    KId =>
      match self.values.get(DynamicOrmEntity::pk_column(self)) {
        Some(v) => Some(v)
        None => None
      }
    KColumn | KView => self.values.get(name)
    KCompute =>
      match self.compute_getters.get(name) {
        Some(g) => {
          let v = ComputeGetter::compute(g)
          Some(v)
        }
        None => None
      }
    KComponent => {
      for c in self.components {
        if c.name == name {
          let m : Map[String, @vae.Value] = Map([])
          for p in c.props {
            match self.values.get(p.column) {
              Some(v) => m[p.name] = v
              None => m[p.name] = @vae.Value::VNull
            }
          }
          return Some(@vae.Value::VMap(m))
        }
      }
      None
    }
    KRelation => self.refs.get(name)
    KUnknown => raise DynError::EUnknownProp(self.model.name, name)
  }
}

///|
/// prop_set（上游 prop_set 门禁投影）：列/主键→存储位写入；component/view/
/// compute/relation → EPropNotAllowSet（嵌套组件写走 `component_set`）；
/// 未知属性响亮。
pub fn DynamicOrmEntity::prop_set(
  self : DynamicOrmEntity,
  name : String,
  value : @vae.Value,
) -> Unit raise DynError {
  ignore(DynamicOrmEntity::entity_name(self))
  match DynamicOrmEntity::prop_kind(self, name) {
    KId | KColumn => self.values[name] = value
    KComponent | KView | KCompute | KRelation =>
      raise DynError::EPropNotAllowSet(self.model.name, name)
    KUnknown => raise DynError::EUnknownProp(self.model.name, name)
  }
}

///|
/// 组件嵌套写（上游 component.bindToEntity(propToColPropIds) + flushToEntity
/// 位投影）：嵌套属性名→主表列名映射写入列存储（进 flush 写集）。
pub fn DynamicOrmEntity::component_set(
  self : DynamicOrmEntity,
  comp_name : String,
  prop_name : String,
  value : @vae.Value,
) -> Unit raise DynError {
  ignore(DynamicOrmEntity::entity_name(self))
  for c in self.components {
    if c.name == comp_name {
      for p in c.props {
        if p.name == prop_name {
          self.values[p.column] = value
          return
        }
      }
      raise DynError::EComponentPropUnknown(
        self.model.name,
        comp_name,
        prop_name,
      )
    }
  }
  raise DynError::EComponentPropUnknown(self.model.name, comp_name, prop_name)
}

///|
/// flush 写集投影（边界表执行位）：列声明序过滤出「在值表且 in_flush_write_set」
/// 的属性——compute/view 恒排除（INV-DY1），component 嵌套列已随列存储进入。
/// 这是动态实体进入 INSERT/UPDATE 的唯一列来源。
pub fn DynamicOrmEntity::write_columns(
  self : DynamicOrmEntity,
) -> Array[(String, @vae.Value)] {
  let out : Array[(String, @vae.Value)] = []
  for col in self.model.columns {
    if boundary_of(DynamicOrmEntity::prop_kind(self, col.name)).in_flush_write_set {
      match self.values.get(col.name) {
        Some(v) => out.push((col.name, v))
        None => ()
      }
    }
  }
  out
}

///|
/// 值→主键字符串投影（id 字符串化，session 键面）
fn value_id(v : @vae.Value) -> String {
  match v {
    @vae.Value::VStr(s) => s
    @vae.Value::VInt(n) => n.to_string()
    @vae.Value::VBool(b) => b.to_string()
    _ => ""
  }
}

///|
/// 同一 session 面接线（INV-DY2）：投影为 WI2 `SessionEntity`（TRANSIENT 起步，
/// props = 写集快照），save/flush/派发序全走既有 `OrmSession` 语义。
pub fn DynamicOrmEntity::to_session_entity(
  self : DynamicOrmEntity,
) -> @session.SessionEntity raise DynError {
  let pk = DynamicOrmEntity::pk_column(self)
  let id = match self.values.get(pk) {
    Some(v) => value_id(v)
    None => raise DynError::EPkMissing(self.model.name)
  }
  let props : Map[String, @vae.Value] = Map([])
  for pair in DynamicOrmEntity::write_columns(self) {
    props[pair.0] = pair.1
  }
  let inited : Map[String, Bool] = Map([])
  for pair in DynamicOrmEntity::write_columns(self) {
    inited[pair.0] = true
  }
  {
    entity_name: self.model.name,
    id,
    state: Transient,
    props,
    inited,
    dirty: false,
  }
}

///|
/// domain 扩列（INV-DY3；上游 OrmDomainModel→列 stdSqlType/stdDataType 同步
/// wire 消费 WI1 `sync_column_domain`，零映射重建）：返回带同步列的新模型；
/// 列不存在响亮 EUnknownProp。
pub fn DynamicOrmEntity::apply_domain(
  self : DynamicOrmEntity,
  col_name : String,
  domain : @mdl.OrmDomainModel,
) -> @mdl.OrmEntityModel raise Error {
  let col = match self.model.find_column(col_name) {
    Some(c) => c
    None => raise DynError::EUnknownProp(self.model.name, col_name)
  }
  let synced = @mdl.sync_column_domain(col, domain)
  let out = self.model
  for i in 0..<out.columns.length() {
    if out.columns[i].name == col_name {
      out.columns[i] = synced
      return out
    }
  }
  raise DynError::EUnknownProp(self.model.name, col_name)
}
