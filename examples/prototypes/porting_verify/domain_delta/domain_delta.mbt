/// porting_verify/domain_delta — 07-porting-difficulties/nop-app-erp/01-domain-model-and-delta.md §5
/// [V] 验证包：模型表 + delta 覆盖合并 + 生成式按名读取（最小实现）。

///|
/// 字段元数据：= xmeta <prop> 的 name/schema type/mandatory/updatable 最小面
#derive(Eq, Debug)
pub enum FieldType {
  Str
  Amount
  Bool
  Ref
}

///|
#derive(Eq, Debug)
pub struct FieldMeta {
  name : String
  ftype : FieldType
  mandatory : Bool
  updatable : Bool
}

///|
/// 模型表：= xmeta <props>/<actions> 数据面（INV-1，WI7 registry 同范式）
#derive(Eq, Debug)
pub struct ModelTable {
  model_name : String
  primary_key : String
  fields : Array[FieldMeta]
  actions : Array[String]
}

///|
/// 覆盖声明（= delta 节点重写的抽象）
#derive(Eq, Debug)
pub enum FieldOverride {
  Add(FieldMeta)
  Rewrite(String, Bool, Bool)
  Remove(String)
}

///|
/// Delta 覆盖层（= _delta/default/ 一个整文件 x:extends="super" 覆盖）
#derive(Eq, Debug)
pub struct DeltaLayer {
  base_model : String
  field_overrides : Array[FieldOverride]
  add_actions : Array[String]
}

///|
#derive(Eq, Debug)
pub suberror ModelError {
  UnknownField(String)
  MissingMandatory(String)
  ReadOnlyField(String)
  DuplicateField(String)
}

///|
fn index_of_field(fields : Array[FieldMeta], name : String) -> Int32? {
  for i, f in fields {
    if f.name == name {
      return Some(i)
    }
  }
  None
}

///|
/// Delta 合并：base + delta → 合成模型表（覆盖优先；不修改基线，INV-3/4）
pub fn merge_delta(
  base : ModelTable,
  delta : DeltaLayer,
) -> ModelTable raise ModelError {
  if delta.base_model != base.model_name {
    raise ModelError::UnknownField(delta.base_model)
  }
  let fields : Array[FieldMeta] = []
  for f in base.fields {
    fields.push(f)
  }
  let actions : Array[String] = []
  for a in base.actions {
    actions.push(a)
  }
  for ov in delta.field_overrides {
    match ov {
      Add(meta) =>
        match index_of_field(fields, meta.name) {
          Some(_) => raise ModelError::DuplicateField(meta.name)
          None => fields.push(meta)
        }
      Rewrite(name, mandatory, updatable) =>
        match index_of_field(fields, name) {
          Some(idx) => {
            let f = fields[idx]
            fields[idx] = {
              name: f.name,
              ftype: f.ftype,
              mandatory,
              updatable,
            }
          }
          None => raise ModelError::UnknownField(name)
        }
      Remove(name) =>
        match index_of_field(fields, name) {
          Some(idx) => {
            let _ = fields.remove(idx)
          }
          None => raise ModelError::UnknownField(name)
        }
    }
  }
  for a in delta.add_actions {
    actions.push(a)
  }
  {
    model_name: base.model_name,
    primary_key: base.primary_key,
    fields,
    actions,
  }
}

///|
/// 基础模型表：手写对照 _ErpFinVoucher.xmeta 的 8 字段 + biz-gen 注入的 8 标准动作
pub fn voucher_base_table() -> ModelTable {
  {
    model_name: "ErpFinVoucher",
    primary_key: "id",
    fields: [
      { name: "id", ftype: Str, mandatory: true, updatable: false, },
      { name: "code", ftype: Str, mandatory: true, updatable: true, },
      { name: "voucher_type", ftype: Str, mandatory: true, updatable: true, },
      { name: "voucher_date", ftype: Str, mandatory: true, updatable: true, },
      { name: "org_id", ftype: Ref, mandatory: true, updatable: true, },
      { name: "total_debit", ftype: Amount, mandatory: false, updatable: true, },
      {
        name: "total_credit",
        ftype: Amount,
        mandatory: false,
        updatable: true,
      },
      { name: "doc_status", ftype: Str, mandatory: true, updatable: true, },
    ],
    actions: [
      "findPage", "findList", "findFirst", "get", "batchGet", "delete", "save", "update",
    ],
  }
}

///|
/// 生成 struct：手工展开 biz-gen 注入后的实体承载（金额 Double 占位，Decimal 归 WI8/WI19）
#derive(Eq, Debug)
pub struct VoucherHeader {
  id : String
  code : String
  voucher_type : String
  voucher_date : String
  org_id : String
  total_debit : Double
  total_credit : Double
  doc_status : String
}

///|
/// 生成式按名读取（= 生成 trait impl 的 match 分派，WI7 BeanOps 同形状）
pub fn VoucherHeader::field_str(
  self : VoucherHeader,
  name : String,
) -> String raise ModelError {
  match name {
    "id" => self.id
    "code" => self.code
    "voucher_type" => self.voucher_type
    "voucher_date" => self.voucher_date
    "org_id" => self.org_id
    "doc_status" => self.doc_status
    _ => raise ModelError::UnknownField(name)
  }
}

///|
/// 标准行为骨架 1：mandatory 校验（= xmeta 旗标驱动的校验注入）
pub fn validate(
  self : VoucherHeader,
  table : ModelTable,
) -> Unit raise ModelError {
  for f in table.fields {
    if f.mandatory && f.ftype != Amount {
      if self.field_str(f.name) == "" {
        raise ModelError::MissingMandatory(f.name)
      }
    }
  }
}

///|
test "delta 合并：Rewrite 生效且不改基线（INV-3/4）" {
  let base = voucher_base_table()
  let base_snapshot = base.fields.length()
  let delta : DeltaLayer = {
    base_model: "ErpFinVoucher",
    field_overrides: [Rewrite("code", true, false)],
    add_actions: ["export"],
  }
  let merged : ModelTable = merge_delta(base, delta) catch {
    _ => abort("unexpected merge failure")
  }
  // Rewrite：code 变只读
  match index_of_field(merged.fields, "code") {
    Some(idx) => assert_false(merged.fields[idx].updatable)
    None => fail("code missing")
  }
  assert_eq(merged.actions.length(), 9) // +export
  assert_eq(base_snapshot, 8) // 基线未被修改
  match index_of_field(base.fields, "code") {
    Some(idx) => assert_true(base.fields[idx].updatable) // 基线仍可更新
    None => fail("base code missing")
  }
}

///|
test "delta 合并：Add 新字段" {
  let base = voucher_base_table()
  let delta : DeltaLayer = {
    base_model: "ErpFinVoucher",
    field_overrides: [
      Add({ name: "ext_flag", ftype: Bool, mandatory: false, updatable: true, }),
    ],
    add_actions: [],
  }
  let merged : ModelTable = merge_delta(base, delta) catch {
    _ => abort("unexpected merge failure")
  }
  assert_eq(merged.fields.length(), 9)
  match index_of_field(merged.fields, "ext_flag") {
    Some(idx) => assert_eq(merged.fields[idx].ftype, Bool)
    None => fail("ext_flag missing")
  }
}

///|
test "delta 合并：Remove 字段" {
  let base = voucher_base_table()
  let delta : DeltaLayer = {
    base_model: "ErpFinVoucher",
    field_overrides: [Remove("total_credit")],
    add_actions: [],
  }
  let merged : ModelTable = merge_delta(base, delta) catch {
    _ => abort("unexpected merge failure")
  }
  assert_eq(merged.fields.length(), 7)
  assert_true(index_of_field(merged.fields, "total_credit") is None)
}

///|
test "delta 合并：错误路径（Duplicate/Unknown base/Unknown field）" {
  let base = voucher_base_table()
  // base_model 不匹配
  let wrong_base : DeltaLayer = {
    base_model: "Nope",
    field_overrides: [],
    add_actions: [],
  }
  let e1 : Result[ModelTable, ModelError] = Ok(merge_delta(base, wrong_base)) catch {
    err => Err(err)
  }
  assert_true(e1 is Err(ModelError::UnknownField(_)))
  // Add 已存在字段
  let dup : DeltaLayer = {
    base_model: "ErpFinVoucher",
    field_overrides: [
      Add({ name: "code", ftype: Str, mandatory: true, updatable: true, }),
    ],
    add_actions: [],
  }
  let e2 : Result[ModelTable, ModelError] = Ok(merge_delta(base, dup)) catch {
    err => Err(err)
  }
  assert_true(e2 is Err(ModelError::DuplicateField(_)))
  // Rewrite/Remove 不存在的字段
  let ghost : DeltaLayer = {
    base_model: "ErpFinVoucher",
    field_overrides: [Rewrite("ghost", false, true)],
    add_actions: [],
  }
  let e3 : Result[ModelTable, ModelError] = Ok(merge_delta(base, ghost)) catch {
    err => Err(err)
  }
  assert_true(e3 is Err(ModelError::UnknownField(_)))
}

///|
test "按名读取：命中与 UnknownField" {
  let v : VoucherHeader = {
    id: "V001",
    code: "C001",
    voucher_type: "pay",
    voucher_date: "2026-01-01",
    org_id: "o1",
    total_debit: 100.0,
    total_credit: 100.0,
    doc_status: "DRAFT",
  }
  assert_eq(v.field_str("code") catch { _ => "" }, "C001")
  let outcome : Result[String, ModelError] = Ok(v.field_str("ghost")) catch {
    err => Err(err)
  }
  assert_true(outcome is Err(ModelError::UnknownField(_)))
}

///|
test "mandatory 校验：缺失报错、Amount 豁免" {
  let table = voucher_base_table()
  let ok : VoucherHeader = {
    id: "V1",
    code: "C1",
    voucher_type: "pay",
    voucher_date: "2026-01-01",
    org_id: "o1",
    total_debit: 0.0,
    total_credit: 0.0,
    doc_status: "DRAFT",
  }
  validate(ok, table) catch {
    _ => fail("expected valid")
  }
  // code 缺失 → MissingMandatory
  let bad : VoucherHeader = { ..ok, code: "", }
  let outcome : Result[Unit, ModelError] = Ok(validate(bad, table)) catch {
    err => Err(err)
  }
  match outcome {
    Err(ModelError::MissingMandatory(name)) => assert_eq(name, "code")
    _ => fail("expected MissingMandatory")
  }
}

///|
/// 标准行为骨架 2：更新前只读校验（= updatable 旗标驱动的写入守卫）
pub fn check_updatable(
  table : ModelTable,
  name : String,
) -> Unit raise ModelError {
  match index_of_field(table.fields, name) {
    Some(idx) =>
      if !table.fields[idx].updatable {
        raise ModelError::ReadOnlyField(name)
      }
    None => raise ModelError::UnknownField(name)
  }
}

///|
test "readonly 字段保护语义（id 不可更新）" {
  let base = voucher_base_table()
  match index_of_field(base.fields, "id") {
    Some(idx) => assert_false(base.fields[idx].updatable)
    None => fail("id missing")
  }
  check_updatable(base, "code") catch {
    _ => fail("code must be updatable")
  }
  let outcome : Result[Unit, ModelError] = Ok(check_updatable(base, "id")) catch {
    err => Err(err)
  }
  assert_true(outcome is Err(ModelError::ReadOnlyField(_)))
}
