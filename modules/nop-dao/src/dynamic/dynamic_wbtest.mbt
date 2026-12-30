/// WI8 测试族：DynamicOrmEntity 动态实体面 + 四类支持边界。
/// 上游实名锚：support/DynamicOrmEntity.java（prop_get/prop_set 分派与写门禁）、
/// IEntityComponentModel.getColumnPropIdMap、IComputePropModel.getValue、
/// IEntityPropModel 谓词族、OrmDomainModel/syncDomains（WI1 wire）。

///|
/// 测试模型：User（id/name/tenant 列）+ 组件 + view 字段 + 计算属性
fn dyn_model() -> @mdl.OrmEntityModel raise Error {
  let m = @mdl.OrmEntityModel::new("User", "t_user")
  let id = @mdl.OrmColumnModel::new("id", "INTEGER")
  id.primary = true
  let name = @mdl.OrmColumnModel::new("name", "VARCHAR")
  let tenant = @mdl.OrmColumnModel::new("tenant", "VARCHAR")
  m.add_column(id)
  m.add_column(name)
  m.add_column(tenant)
  m
}

///|
/// 计算属性注入桩（ComputeGetter 注入面）
priv struct LabelGetter {
  label : String
}

///|
impl ComputeGetter for LabelGetter with fn compute(self) -> @vae.Value raise Error {
  @vae.Value::VStr(self.label)
}

///|
/// 动态实体基线：列存取（map 承载存储）+ id 投影
test "DynamicOrmEntity 列属性 map 存取与 id 投影（DynamicOrmEntity.java orm_propValue 位）" {
  let e = DynamicOrmEntity::new(dyn_model())
  assert_eq(e.entity_name(), "User")
  DynamicOrmEntity::prop_set(e, "id", @vae.Value::VInt(7L))
  DynamicOrmEntity::prop_set(e, "name", @vae.Value::VStr("n1"))
  // 列读回
  assert_eq(DynamicOrmEntity::prop_get(e, "name"), Some(@vae.Value::VStr("n1")))
  // id 投影 = 主键列值
  assert_eq(DynamicOrmEntity::prop_get(e, "id"), Some(@vae.Value::VInt(7L)))
  // 未装载列 = null 位（None）
  assert_eq(DynamicOrmEntity::prop_get(e, "tenant"), None)
  // 未知属性响亮（requireEntityModel().getProp null 位）
  let raised = try {
    ignore(DynamicOrmEntity::prop_get(e, "nope"))
    false
  } catch {
    DynError::EUnknownProp(_, "nope") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
}

///|
/// 边界表：四类逐类进/不进（INV-DY1 直证）
test "四类边界表逐类进/不进（compute 不落写集/component 进主表 SQL+级联/view 排除写集）" {
  let compute = boundary_of(KCompute)
  assert_eq(compute.readable, true)
  assert_eq(compute.writable, false)
  assert_eq(compute.in_flush_write_set, false)
  assert_eq(compute.in_cascade, false)
  let comp = boundary_of(KComponent)
  assert_eq(comp.readable, true)
  assert_eq(comp.writable, true)
  assert_eq(comp.in_flush_write_set, true)
  assert_eq(comp.in_cascade, true)
  let view = boundary_of(KView)
  assert_eq(view.readable, true)
  assert_eq(view.writable, false)
  assert_eq(view.in_flush_write_set, false)
  assert_eq(view.in_cascade, false)
  // 列基线行
  let col = boundary_of(KColumn)
  assert_eq(col.in_flush_write_set, true)
}

///|
/// 计算属性类：只读投影（getter 可读；写拒绝；不落 flush 写集）
test "compute 类只读投影：getter 求值可读、prop_set 拒绝、写集排除（IComputePropModel.getValue 位）" {
  let e = DynamicOrmEntity::new(dyn_model())
  DynamicOrmEntity::add_compute(e, "label", LabelGetter::{ label: "L", })
  // 分派为 compute
  assert_eq(DynamicOrmEntity::prop_kind(e, "label"), KCompute)
  // 可读（getter 求值）
  assert_eq(DynamicOrmEntity::prop_get(e, "label"), Some(@vae.Value::VStr("L")))
  // 写拒绝（上游 NOT_ALLOW_SET 门禁位）
  let raised = try {
    DynamicOrmEntity::prop_set(e, "label", @vae.Value::VStr("x"))
    false
  } catch {
    DynError::EPropNotAllowSet(_, "label") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  // 不落 flush 写集
  DynamicOrmEntity::prop_set(e, "name", @vae.Value::VStr("n"))
  assert_eq(DynamicOrmEntity::write_columns(e).length(), 1)
  assert_eq(DynamicOrmEntity::write_columns(e)[0].0, "name")
}

///|
/// component 类：嵌套列映射进主表 SQL + session 级联
test "component 类嵌套列映射：component_set 落主表列、prop_get 嵌套 VMap、写集含组件列（getColumnPropIdMap 位）" {
  let e = DynamicOrmEntity::new(dyn_model())
  let comp = @mdl.OrmComponentModel::{
    name: "addr",
    display_name: "Address",
    props: [],
  }
  comp.add_prop(@mdl.OrmComponentPropModel::{ name: "city", column: "name", })
  DynamicOrmEntity::add_component(e, comp)
  // 分派为 component
  assert_eq(DynamicOrmEntity::prop_kind(e, "addr"), KComponent)
  // 顶层写拒绝（嵌套面才可写）
  let raised = try {
    DynamicOrmEntity::prop_set(e, "addr", @vae.Value::VStr("x"))
    false
  } catch {
    DynError::EPropNotAllowSet(_, "addr") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  // 嵌套写 → 主表列 name（getColumnPropIdMap 映射位）
  DynamicOrmEntity::component_set(e, "addr", "city", @vae.Value::VStr("NJ"))
  // 嵌套读 → VMap{city: NJ}
  assert_eq(
    DynamicOrmEntity::prop_get(e, "addr"),
    Some(@vae.Value::VMap(Map::from_array([("city", @vae.Value::VStr("NJ"))]))),
  )
  // 组件列进主表写集
  assert_eq(DynamicOrmEntity::write_columns(e).length(), 1)
  assert_eq(DynamicOrmEntity::write_columns(e)[0].0, "name")
  // 未知嵌套属性响亮
  let raised2 = try {
    DynamicOrmEntity::component_set(e, "addr", "nope", @vae.Value::VStr("x"))
    false
  } catch {
    DynError::EComponentPropUnknown(_, "addr", "nope") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised2, true)
}

///|
/// view 类：只读、排除出 INSERT/UPDATE（写集）
test "view 类只读：可读、prop_set 拒绝、写集排除（OrmViewEntityModel/ViewField 只读位）" {
  let e = DynamicOrmEntity::new(dyn_model())
  DynamicOrmEntity::prop_set(e, "name", @vae.Value::VStr("n1"))
  DynamicOrmEntity::add_view_field(e, "name")
  // 分派为 view（声明优先于列匹配）
  assert_eq(DynamicOrmEntity::prop_kind(e, "name"), KView)
  // 只读可读
  assert_eq(DynamicOrmEntity::prop_get(e, "name"), Some(@vae.Value::VStr("n1")))
  // 写拒绝
  let raised = try {
    DynamicOrmEntity::prop_set(e, "name", @vae.Value::VStr("x"))
    false
  } catch {
    DynError::EPropNotAllowSet(_, "name") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  // 排除出 INSERT/UPDATE 写集
  assert_eq(DynamicOrmEntity::write_columns(e).length(), 0)
}

///|
/// domain 类：WI1 stdSqlType↔stdDataType 映射 wire 消费扩列（零重建）
test "domain 类扩列：stdSqlType 规范化 + stdDataType 映射同步（sync_column_domain wire 消费）" {
  let e = DynamicOrmEntity::new(dyn_model())
  let domain = @mdl.OrmDomainModel::{
    name: "UserName",
    display_name: "User Name",
    precision: None,
    scale: None,
    std_data_type: "",
    std_domain: "UserName",
    std_sql_type: "VARCHAR",
  }
  let m = DynamicOrmEntity::apply_domain(e, "name", domain)
  let col = match m.find_column("name") {
    Some(c) => c
    None => fail("expected column")
  }
  // stdSqlType 规范化（WI1 resolve_sql_type 消费）
  assert_eq(col.std_sql_type, "VARCHAR")
  // stdDataType 同步（WI1 default_data_type_name 映射消费）
  let dt = @mdl.default_data_type_name("VARCHAR")
  assert_eq(col.std_data_type, dt)
  // std_domain 落位
  assert_eq(col.std_domain, "UserName")
  // 未知列响亮（fail-loud）
  let raised = try {
    ignore(DynamicOrmEntity::apply_domain(e, "nope", domain))
    false
  } catch {
    DynError::EUnknownProp(_, "nope") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
}

///|
/// 同一 session 面接线（INV-DY2）：动态实体 → SessionEntity → save/flush 派发序
test "动态实体经同一 session 面：to_session_entity + OrmSession save/flush 派发 SaveOp" {
  let e = DynamicOrmEntity::new(dyn_model())
  DynamicOrmEntity::prop_set(e, "id", @vae.Value::VInt(7L))
  DynamicOrmEntity::prop_set(e, "name", @vae.Value::VStr("n1"))
  // view 声明后不进 session props（写集投影位；声明前值已落列存储可读）
  DynamicOrmEntity::prop_set(e, "tenant", @vae.Value::VStr("t0"))
  DynamicOrmEntity::add_view_field(e, "tenant")
  let se = DynamicOrmEntity::to_session_entity(e)
  assert_eq(se.id, "7")
  assert_eq(se.state, @session.Transient)
  // view 列被排除（tenant 是 view 字段）
  assert_eq(se.props.get("tenant"), None)
  assert_eq(se.props.get("name"), Some(@vae.Value::VStr("n1")))
  let s = @session.OrmSession::new(
    NullRowLoaderImpl::{ stub: false, } as &@session.OrmRowLoader,
  )
  @session.OrmSession::save(s, se)
  assert_eq(se.state, Managed)
  assert_eq(s.ops.length(), 1)
  assert_eq(s.ops[0].kind, @session.SaveOp)
  assert_eq(s.ops[0].entity_name, "User")
  assert_eq(s.ops[0].id, "7")
}

///|
/// 缺模型名/缺主键响亮投影
test "ENoEntityName 与 EPkMissing 响亮投影（OrmErrors L176/L224 谱系）" {
  let e = DynamicOrmEntity::new(@mdl.OrmEntityModel::new("", "t_x"))
  let raised = try {
    ignore(DynamicOrmEntity::entity_name(e))
    false
  } catch {
    DynError::ENoEntityName => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised, true)
  let e2 = DynamicOrmEntity::new(dyn_model())
  DynamicOrmEntity::prop_set(e2, "name", @vae.Value::VStr("n"))
  let raised2 = try {
    ignore(DynamicOrmEntity::to_session_entity(e2))
    false
  } catch {
    DynError::EPkMissing("User") => true
    _ => false
  } noraise {
    _ => false
  }
  assert_eq(raised2, true)
}

///|
/// 空装载器（不返任何行的 OrmRowLoader 桩）
priv struct NullRowLoaderImpl {
  stub : Bool
}

///|
impl @session.OrmRowLoader for NullRowLoaderImpl with fn load_row(
  self,
  _entity_name : String,
  _id : String,
) -> Array[(String, @vae.Value)]? raise Error {
  ignore(self.stub)
  None
}

///|
