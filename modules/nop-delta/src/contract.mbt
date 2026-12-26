/// WI29 原型：契约验收测试（plan Phase 2 清单 ①～⑦ 逐条对应）。
/// ① delta 合并三层层序；② 生成 struct 对账；③ 拒绝路径可区分；④ 幂等；
/// ⑤ 语料对齐（xmeta 取样抽查）；⑥ A-5/INV-6 强制验证 + 受控写入；⑦ A-6 合并纯度。

///|
/// 「生成 struct」字段清单（清单 ②）：手写展开 biz-gen 注入标准行为后的
/// VoucherHeader struct 存储位（与基线 18 标量字段一一对应，camelCase 语料真值）
fn generated_struct_fields() -> Array[(String, FieldType)] {
  [
    ("id", Str),
    ("code", Str),
    ("voucherType", Str),
    ("postingType", Str),
    ("voucherDate", Date),
    ("voucherNo", Str),
    ("orgId", Str),
    ("acctSchemaId", Str),
    ("periodId", Str),
    ("totalDebit", Amount),
    ("totalCredit", Amount),
    ("isReversed", Bool),
    ("docStatus", Str),
    ("postedBy", Str),
    ("postedAt", Timestamp),
    ("remark", Str),
    ("version", Int),
    ("delVersion", Long),
  ]
}

///|
/// ① delta 合并：薄覆盖 + delta 层重写同字段 voucherNo，三层（基线/薄覆盖/delta）
/// priority 升序应用，同字段冲突高优先级胜出，动作重写 update→saveOrUpdate 生效
test "① delta merge: three-layer priority, same-field conflict resolved by higher priority" {
  let base = voucher_base_table()
  let merged = merge_delta(base, [thin_override_layer(), voucher_delta_layer()])
  let table = match merged {
    Ok(t) => t
    Err(_) => fail("unexpected branch")
  }
  // 字段集规模不变（无 Add/Remove 能力，偏离登记）
  assert_eq(table.fields.length(), 18)
  // voucherNo 跨层冲突：delta 层（priority 2，后应用）胜出
  let vn = table.fields.get("voucherNo")
  assert_eq(
    vn,
    Some({
      ftype: Str,
      required: true,
      updatable: false,
      default_value: NoDefault,
    }),
  )
  // 冲突登记：voucherNo 被两层触达一次
  let report = match
    merge_with_report(base, [thin_override_layer(), voucher_delta_layer()]) {
    Ok(r) => r
    Err(_) => fail("unexpected branch")
  }
  assert_eq(report.conflicts.length(), 1)
  assert_true(report.conflicts[0].has_prefix("voucherNo@layer"))
  // 动作重写：update 重命名为 saveOrUpdate，动作数不变（无 Add 能力）
  assert_false(table.actions.contains("update"))
  assert_true(table.actions.contains("saveOrUpdate"))
  let mut count = 0
  for _act in table.actions {
    count += 1
  }
  assert_eq(count, 8)
}

///|
/// ② 对账：合并后模型表字段集与「生成 struct」字段清单逐字段（名字 + 类型）对账
test "② reconciliation: merged table vs generated struct field list" {
  let base = voucher_base_table()
  let table = match
    merge_delta(base, [thin_override_layer(), voucher_delta_layer()]) {
    Ok(t) => t
    Err(_) => fail("unexpected branch")
  }
  let struct_fields = generated_struct_fields()
  assert_eq(table.fields.length(), struct_fields.length())
  for entry in struct_fields {
    let (name, ftype) = entry
    match table.fields.get(name) {
      Some(fd) => assert_eq(fd.ftype, ftype)
      None => fail("unexpected branch")
    }
  }
}

///|
/// ③ 拒绝路径：未知字段与未知动作拒绝且错误可区分
test "③ rejection: unknown field vs unknown action distinguishable" {
  let base = voucher_base_table()
  let bad_field = make_layer(
    3,
    true,
    [
      (
        "memo",
        {
          ftype: Str,
          required: false,
          updatable: true,
          default_value: NoDefault,
        },
      ),
    ],
    [],
  )
  let bad_action = make_layer(3, true, [], [("void", { target: "void2", })])
  let err_field = match merge_delta(base, [bad_field]) {
    Err(e) => e
    Ok(_) => fail("unknown field not rejected")
  }
  let err_action = match merge_delta(voucher_base_table(), [bad_action]) {
    Err(e) => e
    Ok(_) => fail("unknown action not rejected")
  }
  match err_field {
    MergeError::UnknownField(name) => assert_eq(name, "memo")
    _ => fail("unexpected branch")
  }
  match err_action {
    MergeError::UnknownAction(name) => assert_eq(name, "void")
    _ => fail("unexpected branch")
  }
}

///|
/// ④ 幂等：同一层重复应用结果不变（逐字段相等断言）
test "④ idempotency: re-applying the same layer leaves result unchanged" {
  let base = voucher_base_table()
  let once = merge_with_report(base, [
    thin_override_layer(),
    voucher_delta_layer(),
  ])
  let twice = merge_with_report(base, [
    thin_override_layer(),
    voucher_delta_layer(),
    voucher_delta_layer(),
  ])
  let t1 = match once {
    Ok(r) => r.table
    Err(_) => fail("unexpected branch")
  }
  let t2 = match twice {
    Ok(r) => r.table
    Err(_) => fail("unexpected branch")
  }
  assert_true(table_field_eq(t1, t2))
}

///|
/// ⑤ 语料对齐：基线字段集与 xmeta 取样一致（抽查 ≥3 字段名与类型；
/// 源 = `erp-fin-meta/.../_ErpFinVoucher.xmeta` `<prop>` 节点，
/// schema type: java.lang.String→Str / java.math.BigDecimal→Amount /
/// java.lang.Boolean→Bool / java.sql.Timestamp→Timestamp；mandatory/defaultValue 旗标逐项）
test "⑤ corpus alignment: baseline fields sampled from xmeta props" {
  let base = voucher_base_table()
  assert_eq(base.fields.length(), 18)
  // voucherType: propId 3, schema type java.lang.String, mandatory="true"
  assert_eq(
    base.fields.get("voucherType"),
    Some({
      ftype: Str,
      required: true,
      updatable: true,
      default_value: NoDefault,
    }),
  )
  // orgId: propId 7, schema type java.lang.String, mandatory="true"
  assert_eq(
    base.fields.get("orgId"),
    Some({
      ftype: Str,
      required: true,
      updatable: true,
      default_value: NoDefault,
    }),
  )
  // totalDebit: propId 10, schema type java.math.BigDecimal (domain amount), defaultValue="0"
  assert_eq(
    base.fields.get("totalDebit"),
    Some({
      ftype: Amount,
      required: false,
      updatable: true,
      default_value: DefInt(0),
    }),
  )
  // isReversed: propId 12, schema type java.lang.Boolean, defaultValue="false"
  assert_eq(
    base.fields.get("isReversed"),
    Some({
      ftype: Bool,
      required: false,
      updatable: true,
      default_value: DefBool(false),
    }),
  )
  // postedAt: propId 16, schema type java.sql.Timestamp, updatable="false"
  assert_eq(
    base.fields.get("postedAt"),
    Some({
      ftype: Timestamp,
      required: false,
      updatable: false,
      default_value: NoDefault,
    }),
  )
  // delVersion/version 系统字段不可更新
  match base.fields.get("delVersion") {
    Some(fd) => assert_false(fd.updatable)
    None => fail("delVersion missing")
  }
  match base.fields.get("version") {
    Some(fd) => assert_false(fd.updatable)
    None => fail("version missing")
  }
  // biz-gen 注入 8 标准动作全在基线动作集
  for act in biz_gen_actions() {
    assert_true(base.actions.contains(act))
  }
}

///|
/// ⑥ A-5/INV-6 标志语义：强制验证（required）旗标经合并保留；受控写入拒绝——
/// 放宽 readonly 字段（id updatable false→true）的重写被拒（ReadOnlyField 类），
/// 正例 = 合法重写成功且合并后写入检查 readonly 拒绝、可更新字段放行
test "⑥ A-5/INV-6: mandatory flag preserved, controlled-write relaxation rejected" {
  let base = voucher_base_table()
  // 正例：合法重写（remark required 提升为 true）成功，required 旗标经合并保留
  let legal = make_layer(
    3,
    true,
    [
      (
        "remark",
        {
          ftype: Str,
          required: true,
          updatable: true,
          default_value: NoDefault,
        },
      ),
    ],
    [],
  )
  let merged = match merge_delta(base, [legal]) {
    Ok(t) => t
    Err(_) => fail("unexpected branch")
  }
  match merged.fields.get("remark") {
    Some(fd) => assert_true(fd.required)
    None => fail("remark missing")
  }
  // 反例：readonly 字段 id 放宽 updatable=false→true，合并拒绝（ControlledWrite）
  let relax_id = make_layer(
    3,
    true,
    [
      (
        "id",
        {
          ftype: Str,
          required: true,
          updatable: true,
          default_value: NoDefault,
        },
      ),
    ],
    [],
  )
  match merge_delta(voucher_base_table(), [relax_id]) {
    Err(MergeError::ControlledWrite(name)) => assert_eq(name, "id")
    Err(_) => fail("unexpected branch")
    Ok(_) => fail("readonly relaxation not rejected")
  }
  // 合并后受控写入检查：voucherNo 被 delta 层收窄为 readonly → 写入拒绝；
  // remark 可更新 → 放行；未知字段报 UnknownWriteField
  let table = match merge_delta(voucher_base_table(), [voucher_delta_layer()]) {
    Ok(t) => t
    Err(_) => fail("unexpected branch")
  }
  match check_write(table, "voucherNo") {
    Err(WriteError::ReadOnlyField(name)) => assert_eq(name, "voucherNo")
    _ => fail("expected ReadOnlyField on voucherNo")
  }
  assert_eq(check_write(table, "remark"), Ok(()))
  match check_write(table, "memo") {
    Err(WriteError::UnknownWriteField(name)) => assert_eq(name, "memo")
    _ => fail("expected UnknownWriteField on memo")
  }
}

///|
/// ⑦ A-6 合并纯度：merge_delta 调用前后基线模型表逐字段相等（未被原地修改）
test "⑦ A-6 merge purity: baseline unchanged field-by-field across merge" {
  let base = voucher_base_table()
  let snapshot_fields : Map[String, FieldDef] = Map([])
  for name, fd in base.fields {
    snapshot_fields.set(name, fd)
  }
  let snapshot_actions : Set[String] = Set([])
  for act in base.actions {
    ignore(snapshot_actions.insert(act))
  }
  let snapshot = {
    entity: base.entity,
    fields: snapshot_fields,
    actions: snapshot_actions,
  }
  let _ = merge_delta(base, [thin_override_layer(), voucher_delta_layer()])
  assert_true(table_field_eq(base, snapshot))
}

///|
/// 结构面：基线模型表形状（entity 名 / 18 字段 / 8 动作）+ 纯函数签名的 Result 出口
test "structure: baseline table shape and result-typed merge exit" {
  let base = voucher_base_table()
  assert_eq(base.entity, "ErpFinVoucher")
  assert_eq(base.fields.length(), 18)
  match merge_delta(base, []) {
    Ok(t) => assert_true(table_field_eq(t, base))
    Err(_) => fail("unexpected branch")
  }
}
