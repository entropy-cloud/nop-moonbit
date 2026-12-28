/// WI1 ORM 模型语义扩展兼容契约测试族（计划 Closed Adjudication (c)：仅模型级
/// 契约测试——构造模型对象→断言语义结果/错误投影；禁 DDL 生成、禁真实连接/DB）。
/// 覆盖 DELTA ① alias propPath / ② enc 辅助列 / ③ masked+ext:dict / ④ JSON 组件
/// 字段位 / ⑤ 主键策略 / ⑥ domain 同步 warn-vs-throw / ⑦ fail-closed 边界。

///|
/// 夹具：两实体（user/dept）+ 主外键形状；返回 (model, ext)
fn compat_fixture() -> (OrmModel, OrmModelExt) raise OrmModelError {
  let model = OrmModel::new()
  let dept = OrmEntityModel::new("Dept", "sys_dept")
  let dept_id = OrmColumnModel::new("id", "BIGINT")
  dept_id.primary = true
  dept.add_column(dept_id)
  let user = OrmEntityModel::new("User", "sys_user")
  let id = OrmColumnModel::new("id", "BIGINT")
  id.primary = true
  let name = OrmColumnModel::new("name", "VARCHAR")
  let amount = OrmColumnModel::new("amount", "DECIMAL")
  let dept_id2 = OrmColumnModel::new("dept_id", "BIGINT")
  user.add_column(id)
  user.add_column(name)
  user.add_column(amount)
  user.add_column(dept_id2)
  model.add_entity(user)
  model.add_entity(dept)
  let ext = OrmModelExt::new()
  ext.add_entity_ext(OrmEntityExtModel::new("User"))
  ext.add_entity_ext(OrmEntityExtModel::new("Dept"))
  (model, ext)
}

///|
/// 列构造 + domain/stdDomain 名位（domain/std_domain 为不可变位，复制落位）
fn col_domain(
  name : String,
  sql : String,
  domain : String,
  std_domain : String,
) -> OrmColumnModel raise OrmModelError {
  { ..OrmColumnModel::new(name, sql), domain, std_domain, }
}

///|
/// 列构造 + ext 位覆盖（std_sql_type 为不可变位，复制落位）
fn col_sql(name : String, sql : String) -> OrmColumnModel raise OrmModelError {
  { ..OrmColumnModel::new(name, sql), std_sql_type: sql, }
}

///|
/// DELTA ①：alias propPath 显式路径解析 + fail-closed 校验（INV-C1）
test "compat: alias prop path resolves column and relation" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  let user_ext = ext.find_entity_ext("User").unwrap()
  // 指向列名（首段截取：prop_path "name.display" 首段 = "name"）
  user_ext.add_alias(user, {
    name: "aliasName",
    prop_path: "name.display",
    display_name: "",
    comment: "",
  })
  chk(user_ext.aliases.length() == 1)
  chk(user_ext.aliases[0].prop_path == "name.display")
}

///|
test "compat: alias unknown prop fails closed (ERR_ORM_UNKNOWN_PROP)" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  let user_ext = ext.find_entity_ext("User").unwrap()
  let caught = try {
    user_ext.add_alias(user, {
      name: "bad",
      prop_path: "nothere.x",
      display_name: "",
      comment: "",
    })
    false
  } catch {
    OrmModelError::EUnknownProp(prop) => {
      chk(prop == "nothere")
      true
    }
    _ => fail("wrong error")
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
test "compat: alias must ref column or relation (ERR_ORM_ALIAS_MUST_REF)" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  let user_ext = ext.find_entity_ext("User").unwrap()
  // 先注册一个别名，再让另一别名指向它（上游别名属其它属性类别 → 类别校验位）
  user_ext.add_alias(user, {
    name: "a1",
    prop_path: "name",
    display_name: "",
    comment: "",
  })
  let caught = try {
    user_ext.add_alias(user, {
      name: "a2",
      prop_path: "a1",
      display_name: "",
      comment: "",
    })
    false
  } catch {
    OrmModelError::EAliasMustRef(prop) => {
      chk(prop == "a1")
      true
    }
    _ => fail("wrong error")
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
/// DELTA ②：enc 加密辅助列契约（INV-C2）——合法形状通过
test "compat: enc assisted valid contract passes" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  let user_ext = ext.find_entity_ext("User").unwrap()
  // 主列 name（tagSet 含 enc）声明 ext:enc-assisted → 辅助列 name_cipher
  user.find_column("name").unwrap().tag_set.push("enc")
  let cipher = OrmColumnModel::new("name_cipher", "VARCHAR")
  cipher.tag_set.push("enc-assisted")
  user.add_column(cipher)
  user_ext.add_col_ext({
    col_name: "name",
    ext_dict: "",
    ext_enc_assisted: "name_cipher",
    ext_enc_like: "",
  })
  ext.validate(model)
  user_ext.validate_enc_assisted(user)
}

///|
test "compat: enc master without enc tag fails (enc-assisted-not-enc)" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  let user_ext = ext.find_entity_ext("User").unwrap()
  let cipher = OrmColumnModel::new("name_cipher", "VARCHAR")
  cipher.tag_set.push("enc-assisted")
  user.add_column(cipher)
  user_ext.add_col_ext({
    col_name: "name",
    ext_dict: "",
    ext_enc_assisted: "name_cipher",
    ext_enc_like: "",
  })
  let caught = try {
    user_ext.validate_enc_assisted(user)
    false
  } catch {
    OrmModelError::EEncAssistedNotEnc(col) => {
      chk(col == "name")
      true
    }
    _ => fail("wrong error")
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
test "compat: enc helper role/tag/pk/varchar/chained/duplicate/orphan rules" {
  // 角色标签缺失（tag-mismatch）
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  let user_ext = ext.find_entity_ext("User").unwrap()
  let cipher = OrmColumnModel::new("c1", "VARCHAR")
  cipher.tag_set.push("enc")
  let helper = OrmColumnModel::new("c2", "VARCHAR")
  user.add_column(cipher)
  user.add_column(helper)
  user_ext.add_col_ext({
    col_name: "c1",
    ext_dict: "",
    ext_enc_assisted: "c2",
    ext_enc_like: "",
  })
  let caught = try {
    user_ext.validate_enc_assisted(user)
    false
  } catch {
    OrmModelError::EEncHelperTagMismatch(col, tag) => {
      chk(col == "c2")
      chk(tag == "enc-assisted")
      true
    }
    _ => fail("wrong error 1")
  } noraise {
    _ => false
  }
  chk(caught)

  // 主键辅助列（primary-key）
  helper.tag_set.push("enc-assisted")
  helper.primary = true
  let caught = try {
    user_ext.validate_enc_assisted(user)
    false
  } catch {
    OrmModelError::EEncHelperPrimaryKey(col) => {
      chk(col == "c2")
      true
    }
    _ => fail("wrong error 2")
  } noraise {
    _ => false
  }
  chk(caught)
  helper.primary = false

  // 非 VARCHAR（not-varchar）：std_sql_type 不可变位，以 BIGINT 列替换
  user.columns[5] = col_sql("c2", "BIGINT")
    |> c => {
      c.tag_set.push("enc-assisted")
      c
    }
  let caught = try {
    user_ext.validate_enc_assisted(user)
    false
  } catch {
    OrmModelError::EEncHelperNotVarchar(col) => {
      chk(col == "c2")
      true
    }
    _ => fail("wrong error 3")
  } noraise {
    _ => false
  }
  chk(caught)

  // 先清 c1 的引用，使 c2 成为本轮唯一主列（c2 需 enc 标签）
  user_ext.col_ext[0] = {
    col_name: "c1",
    ext_dict: "",
    ext_enc_assisted: "",
    ext_enc_like: "",
  }
  user.columns[5].tag_set.push("enc")
  // 未知辅助列（unknown-column）：c2 追加引用不存在的 ghost
  user_ext.add_col_ext({
    col_name: "c2",
    ext_dict: "",
    ext_enc_assisted: "ghost",
    ext_enc_like: "",
  })
  let caught = try {
    user_ext.validate_enc_assisted(user)
    false
  } catch {
    OrmModelError::EEncHelperUnknownColumn(col) => {
      chk(col == "ghost")
      true
    }
    _ => fail("wrong error 4")
  } noraise {
    _ => false
  }
  chk(caught)
  // 移除引用（元素替换，ext 位字段不可变）+ 孤儿角色标签（tag-orphan）：
  // helper 带 enc-assisted 但无主列引用
  user_ext.col_ext[1] = {
    col_name: "c2",
    ext_dict: "",
    ext_enc_assisted: "",
    ext_enc_like: "",
  }
  let caught = try {
    user_ext.validate_enc_assisted(user)
    false
  } catch {
    OrmModelError::EEncHelperTagOrphan(col, tag) => {
      chk(col == "c2")
      chk(tag == "enc-assisted")
      true
    }
    _ => fail("wrong error 5")
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
test "compat: enc helper chained and duplicate references" {
  // 链式：辅助列自身声明引用（chained）
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  let user_ext = ext.find_entity_ext("User").unwrap()
  let c1 = OrmColumnModel::new("c1", "VARCHAR")
  c1.tag_set.push("enc")
  let c2 = OrmColumnModel::new("c2", "VARCHAR")
  c2.tag_set.push("enc-assisted")
  user.add_column(c1)
  user.add_column(c2)
  user_ext.add_col_ext({
    col_name: "c1",
    ext_dict: "",
    ext_enc_assisted: "c2",
    ext_enc_like: "",
  })
  user_ext.add_col_ext({
    col_name: "c2",
    ext_dict: "",
    ext_enc_assisted: "c1",
    ext_enc_like: "",
  })
  let caught = try {
    user_ext.validate_enc_assisted(user)
    false
  } catch {
    OrmModelError::EEncHelperChained(col) => {
      chk(col == "c2")
      true
    }
    _ => fail("wrong error chained")
  } noraise {
    _ => false
  }
  chk(caught)

  // 重复：两主列引用同一辅助列（duplicate）
  let (model2, ext2) = compat_fixture()
  let user2 = model2.require_entity("User")
  let user2_ext = ext2.find_entity_ext("User").unwrap()
  let m1 = OrmColumnModel::new("m1", "VARCHAR")
  m1.tag_set.push("enc")
  let m2 = OrmColumnModel::new("m2", "VARCHAR")
  m2.tag_set.push("enc")
  let h = OrmColumnModel::new("h", "VARCHAR")
  h.tag_set.push("enc-assisted")
  user2.add_column(m1)
  user2.add_column(m2)
  user2.add_column(h)
  user2_ext.add_col_ext({
    col_name: "m1",
    ext_dict: "",
    ext_enc_assisted: "h",
    ext_enc_like: "",
  })
  user2_ext.add_col_ext({
    col_name: "m2",
    ext_dict: "",
    ext_enc_assisted: "h",
    ext_enc_like: "",
  })
  let caught = try {
    user2_ext.validate_enc_assisted(user2)
    false
  } catch {
    OrmModelError::EEncHelperDuplicate(col) => {
      chk(col == "h")
      true
    }
    _ => fail("wrong error duplicate")
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
/// DELTA ③：masked + ext:dict 投影（INV-C3）
test "compat: masked and ext dict projection" {
  let (_, ext) = compat_fixture()
  let user_ext = ext.find_entity_ext("User").unwrap()
  let col = OrmColumnModel::new("phone", "VARCHAR")
  chk(!col.is_masked())
  col.tag_set.push("masked")
  chk(col.is_masked())
  chk(col.has_tag("masked"))
  chk(!col.has_tag("enc"))
  // dict 名位：未挂载 = 空；挂载后投影
  chk(user_ext.col_dict("phone") == "")
  user_ext.add_col_ext({
    col_name: "phone",
    ext_dict: "dict/phone",
    ext_enc_assisted: "",
    ext_enc_like: "",
  })
  chk(user_ext.col_dict("phone") == "dict/phone")
  chk(user_ext.col_dict("missing") == "")
}

///|
/// DELTA ④：JSON 组件字段位 + 重复检测（INV-C4）
test "compat: json component field face and duplicate prop" {
  let comp : OrmComponentModel = {
    name: "addr",
    display_name: "Address",
    props: [],
  }
  comp.add_prop({ name: "city", column: "city_col", })
  comp.add_prop({ name: "street", column: "street_col", })
  chk(comp.props.length() == 2)
  chk(comp.props[0].column == "city_col")
  let caught = try {
    comp.add_prop({ name: "city", column: "dup", })
    false
  } catch {
    OrmModelError::EDuplicateColumn(name) => {
      chk(name == "city")
      true
    }
    _ => fail("wrong error")
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
/// DELTA ⑤：主键策略三态（INV-C5）
test "compat: pk strategy none single composite" {
  let (model, _) = compat_fixture()
  let user = model.require_entity("User")
  let dept = model.require_entity("Dept")
  // 单键（buildPkNames 投影）
  match user.pk_strategy() {
    PkSingle(name) => chk(name == "id")
    _ => fail("expected single pk")
  }
  // 无主键
  let nopk = OrmEntityModel::new("T", "t")
  model.add_entity(nopk)
  match nopk.pk_strategy() {
    PkNone => chk(true)
    _ => fail("expected none")
  }
  // 复合键（声明序 = buildPkNames 投影）
  let a = OrmColumnModel::new("ka", "BIGINT")
  a.primary = true
  let b = OrmColumnModel::new("kb", "BIGINT")
  b.primary = true
  let c = OrmColumnModel::new("kc", "BIGINT")
  c.primary = true
  let comp_entity = OrmEntityModel::new("C", "sys_c")
  comp_entity.add_column(c)
  comp_entity.add_column(a)
  comp_entity.add_column(b)
  match comp_entity.pk_strategy() {
    PkComposite(pk) => {
      chk(pk.columns.length() == 3)
      chk(pk.columns[0] == "kc")
      chk(pk.columns[1] == "ka")
      chk(pk.columns[2] == "kb")
    }
    _ => fail("expected composite pk")
  }
  let _ = dept
}

///|
/// DELTA ⑥：domain 同步 warn-vs-throw（INV-C6）
test "compat: domain sync applies stdDomain/stdSqlType/stdDataType" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  user.columns[1] = col_domain("name", "VARCHAR", "String30", "")
  ext.add_domain({
    name: "String30",
    display_name: "",
    std_domain: "String",
    std_sql_type: "VARCHAR",
    std_data_type: "STRING",
    precision: Some(30),
    scale: None,
  })
  let warnings = ext.sync_entity_domains(user)
  chk(warnings.length() == 0)
  let synced = user.find_column("name").unwrap()
  chk(synced.std_domain == "String")
  chk(synced.std_sql_type == "VARCHAR")
  chk(synced.std_data_type == "STRING")
  chk(synced.precision == Some(30))
}

///|
test "compat: domain sync warn on stdDomain/stdSqlType conflict" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  user.columns[2] = col_domain("amount", "DECIMAL", "Money", "Amount")
  ext.add_domain({
    name: "Money",
    display_name: "",
    std_domain: "Decimal",
    std_sql_type: "DECIMAL",
    std_data_type: "DECIMAL",
    precision: None,
    scale: Some(2),
  })
  let warnings = ext.sync_entity_domains(user)
  chk(
    warnings.contains("nop.orm.col-std-domain-not-sync-with-domain-definition"),
  )
  chk(
    !warnings.contains(
      "nop.orm.col-std-sql-type-not-sync-with-domain-definition",
    ),
  )
  // scale 空位回填；precision 列已有时保留
  let synced = user.find_column("amount").unwrap()
  chk(synced.std_domain == "Decimal")
  chk(synced.scale == Some(2))
}

///|
test "compat: domain sync throws on stdDataType conflict and unknown domain" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  user.columns[1] = col_domain("name", "VARCHAR", "D1", "")
  ext.add_domain({
    name: "D1",
    display_name: "",
    std_domain: "",
    std_sql_type: "",
    std_data_type: "INT",
    precision: None,
    scale: None,
  })
  // stdDataType 冲突 = throw 位（col.std_data_type=STRING ≠ INT）
  let caught = try {
    ext.sync_entity_domains(user) |> ignore
    false
  } catch {
    OrmModelError::EDataTypeNotMatchDomain(col_name, domain_name) => {
      chk(col_name == "name")
      chk(domain_name == "D1")
      true
    }
    _ => fail("wrong error 1")
  } noraise {
    _ => false
  }
  chk(caught)

  // 未注册 domain = throw 位（invalid-column-domain）
  user.columns[1] = col_domain("name", "VARCHAR", "Ghost", "")
  let caught = try {
    ext.sync_entity_domains(user) |> ignore
    false
  } catch {
    OrmModelError::EUnknownDomain(col_name, domain_name) => {
      chk(col_name == "name")
      chk(domain_name == "Ghost")
      true
    }
    _ => fail("wrong error 2")
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
test "compat: domain sync no-std-sql-type throws and data-type fallback fills" {
  let (_, ext) = compat_fixture()
  // 无 domain 列：std_sql_type 为空 → EColNoStdSqlType（上游末尾位）
  let col : OrmColumnModel = {
    ..OrmColumnModel::new("weird", "BIGINT"),
    std_sql_type: "",
    std_data_type: "",
  }
  let caught = try {
    sync_column_domain(col, {
      name: "D",
      display_name: "",
      std_domain: "",
      std_sql_type: "",
      std_data_type: "",
      precision: None,
      scale: None,
    })
    |> ignore
    false
  } catch {
    OrmModelError::EColNoStdSqlType(name) => {
      chk(name == "weird")
      true
    }
    _ => fail("wrong error")
  } noraise {
    _ => false
  }
  chk(caught)
  // stdDataType 空位按正向映射回填（domain 只给 stdSqlType）
  let synced = sync_column_domain(OrmColumnModel::new("c2", "UUID"), {
    name: "UuidDomain",
    display_name: "",
    std_domain: "Uuid",
    std_sql_type: "",
    std_data_type: "",
    precision: None,
    scale: None,
  })
  chk(synced.std_domain == "Uuid")
  chk(synced.std_sql_type == "UUID")
  chk(synced.std_data_type == "STRING")
  let _ = ext
}

///|
/// DELTA ⑦：fail-closed 边界登记（INV-C7）——三边界各响亮 EUnsupportedOp
test "compat: fail-closed boundaries view tenant shard" {
  let (model, ext) = compat_fixture()
  let view_ext : OrmEntityExtModel = {
    entity_name: "Dept",
    aliases: [],
    col_ext: [],
    components: [],
    use_shard: false,
    use_tenant: false,
    view_entity: true,
  }
  ext.entity_ext[1] = view_ext
  let caught = try {
    ext.validate(model)
    false
  } catch {
    OrmModelError::EUnsupportedOp(msg) => {
      chk(msg.contains("view-entity-inheritance"))
      true
    }
    _ => fail("wrong error 1")
  } noraise {
    _ => false
  }
  chk(caught)
  ext.entity_ext[1] = {
    entity_name: "Dept",
    aliases: [],
    col_ext: [],
    components: [],
    use_shard: false,
    use_tenant: true,
    view_entity: false,
  }
  let caught = try {
    ext.validate(model)
    false
  } catch {
    OrmModelError::EUnsupportedOp(msg) => {
      chk(msg.contains("use-tenant-runtime-filter"))
      true
    }
    _ => fail("wrong error 2")
  } noraise {
    _ => false
  }
  chk(caught)
  ext.entity_ext[1] = {
    entity_name: "Dept",
    aliases: [],
    col_ext: [],
    components: [],
    use_shard: true,
    use_tenant: false,
    view_entity: false,
  }
  let caught = try {
    ext.validate(model)
    false
  } catch {
    OrmModelError::EUnsupportedOp(msg) => {
      chk(msg.contains("use-shard-routing"))
      true
    }
    _ => fail("wrong error 3")
  } noraise {
    _ => false
  }
  chk(caught)
  // 复位为干净面后通过（实体无 ext 位时同样跳过）
  ext.entity_ext[1] = {
    entity_name: "Dept",
    aliases: [],
    col_ext: [],
    components: [],
    use_shard: false,
    use_tenant: false,
    view_entity: false,
  }
  ext.validate(model)
  let bare = OrmModel::new()
  let bare_entity = OrmEntityModel::new("B", "sys_b")
  bare.add_entity(bare_entity)
  OrmModelExt::new().validate(bare)
}

///|
/// ext 注册表唯一键面（INV-M7 同构）：重复实体/列/domain 名响亮
test "compat: ext registry duplicate detection" {
  let (_, ext) = compat_fixture()
  let user_ext = ext.find_entity_ext("User").unwrap()
  let caught = try {
    ext.add_entity_ext(OrmEntityExtModel::new("User"))
    false
  } catch {
    OrmModelError::EDuplicateEntity(_) => true
    _ => fail("wrong error 1")
  } noraise {
    _ => false
  }
  chk(caught)
  let caught = try {
    user_ext.add_col_ext({
      col_name: "name",
      ext_dict: "",
      ext_enc_assisted: "",
      ext_enc_like: "",
    })
    user_ext.add_col_ext({
      col_name: "name",
      ext_dict: "",
      ext_enc_assisted: "",
      ext_enc_like: "",
    })
    false
  } catch {
    OrmModelError::EDuplicateColumn(_) => true
    _ => fail("wrong error 2")
  } noraise {
    _ => false
  }
  chk(caught)
  let caught = try {
    ext.add_domain({
      name: "D",
      display_name: "",
      std_domain: "",
      std_sql_type: "",
      std_data_type: "",
      precision: None,
      scale: None,
    })
    ext.add_domain({
      name: "D",
      display_name: "",
      std_domain: "",
      std_sql_type: "",
      std_data_type: "",
      precision: None,
      scale: None,
    })
    false
  } catch {
    OrmModelError::EDuplicateEntity(_) => true
    _ => fail("wrong error 3")
  } noraise {
    _ => false
  }
  chk(caught)
}

///|
/// 组件名亦可作别名目标（INV-C1 组件类别位；配合 DELTA ④ 字段位）
test "compat: alias may target component name" {
  let (model, ext) = compat_fixture()
  let user = model.require_entity("User")
  let user_ext = ext.find_entity_ext("User").unwrap()
  let comp : OrmComponentModel = { name: "addr", display_name: "", props: [], }
  user_ext.components.push(comp)
  user_ext.add_alias(user, {
    name: "a",
    prop_path: "addr.city",
    display_name: "",
    comment: "",
  })
  chk(user_ext.aliases.length() == 1)
}
