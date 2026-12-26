/// WI29 原型：模型表数据面（= xmeta <prop> 的最小面：name/schema type/mandatory/updatable/defaultValue）。
/// 字段命名采用语料驼峰真值（voucherType/orgId/totalDebit...），对账基准 = 语料真值（plan Decision）。
/// 基线字段集从 erp-fin-meta 的 `_ErpFinVoucher.xmeta` <prop> 节点取样（xbiz 为 gen-extends
/// 外壳无字段声明）；xmeta 全量 32 个 <prop> 含 internal/to-one/子表/路径 prop，均不在
/// 标量字段集内，不取。基线取 plan 枚举的 18 个标量字段：id..remark（16）+ version + delVersion
///（语料 xmeta 中 propId 13 的 reversalOfVoucherId 为关系外键，plan 枚举未含，不取）。

///|
/// xmeta <schema type> 的最小投影（java.lang.String/BigDecimal/Boolean/LocalDate/Timestamp/Integer/Long）
#derive(Eq, Debug)
pub enum FieldType {
  Str
  Amount
  Bool
  Date
  Timestamp
  Int
  Long
}

///|
/// xmeta defaultValue 属性的最小投影（语料现值："0"/"false"）
#derive(Eq, Debug)
pub enum FieldDefault {
  NoDefault
  DefInt(Int32)
  DefBool(Bool)
}

///|
/// 字段定义：type/required/默认 + updatable（A-5/INV-6 受控写入面）
#derive(Eq, Debug)
pub struct FieldDef {
  ftype : FieldType
  required : Bool
  updatable : Bool
  default_value : FieldDefault
}

///|
/// 模型表：= xmeta/xbiz 数据面（INV-1 模型即数据，WI7 registry 同范式）。
/// 字段即语料驼峰名；动作集 = biz-gen 注入的 8 个标准动作 + 薄覆盖/delta 重写后的结果集。
pub struct ModelTable {
  entity : String
  fields : Map[String, FieldDef]
  actions : Set[String]
}

///|
/// 受控写入错误（A-5/INV-6：readonly 字段写入拒绝，ReadOnlyField 语义保留）
#derive(Eq, Debug)
pub enum WriteError {
  ReadOnlyField(String)
  UnknownWriteField(String)
}

///|
/// 受控写入检查：非 updatable 字段拒绝写入（正反例供清单 ⑥ 断言）
pub fn check_write(
  table : ModelTable,
  field : String,
) -> Result[Unit, WriteError] {
  match table.fields.get(field) {
    Some(fd) =>
      if fd.updatable {
        Ok(())
      } else {
        Err(WriteError::ReadOnlyField(field))
      }
    None => Err(WriteError::UnknownWriteField(field))
  }
}

///|
/// 基线字段集取样登记（语料锚点：`module-finance/erp-fin-meta/src/main/resources/_vfs/erp/fin/model/ErpFinVoucher/_ErpFinVoucher.xmeta`，plan 枚举 18 标量字段 + xmeta 旗标/类型/默认值逐项对齐）
fn baseline_field_entries() -> Array[(String, FieldDef)] {
  [
    (
      "id",
      {
        ftype: Str,
        required: true,
        updatable: false,
        default_value: NoDefault,
      },
    ),
    (
      "code",
      { ftype: Str, required: true, updatable: true, default_value: NoDefault, },
    ),
    (
      "voucherType",
      { ftype: Str, required: true, updatable: true, default_value: NoDefault, },
    ),
    (
      "postingType",
      {
        ftype: Str,
        required: false,
        updatable: true,
        default_value: NoDefault,
      },
    ),
    (
      "voucherDate",
      {
        ftype: Date,
        required: true,
        updatable: true,
        default_value: NoDefault,
      },
    ),
    (
      "voucherNo",
      {
        ftype: Str,
        required: false,
        updatable: true,
        default_value: NoDefault,
      },
    ),
    (
      "orgId",
      { ftype: Str, required: true, updatable: true, default_value: NoDefault, },
    ),
    (
      "acctSchemaId",
      { ftype: Str, required: true, updatable: true, default_value: NoDefault, },
    ),
    (
      "periodId",
      { ftype: Str, required: true, updatable: true, default_value: NoDefault, },
    ),
    (
      "totalDebit",
      {
        ftype: Amount,
        required: false,
        updatable: true,
        default_value: DefInt(0),
      },
    ),
    (
      "totalCredit",
      {
        ftype: Amount,
        required: false,
        updatable: true,
        default_value: DefInt(0),
      },
    ),
    (
      "isReversed",
      {
        ftype: Bool,
        required: false,
        updatable: true,
        default_value: DefBool(false),
      },
    ),
    (
      "docStatus",
      { ftype: Str, required: true, updatable: true, default_value: NoDefault, },
    ),
    (
      "postedBy",
      {
        ftype: Str,
        required: false,
        updatable: false,
        default_value: NoDefault,
      },
    ),
    (
      "postedAt",
      {
        ftype: Timestamp,
        required: false,
        updatable: false,
        default_value: NoDefault,
      },
    ),
    (
      "remark",
      {
        ftype: Str,
        required: false,
        updatable: true,
        default_value: NoDefault,
      },
    ),
    (
      "version",
      {
        ftype: Int,
        required: true,
        updatable: false,
        default_value: DefInt(0),
      },
    ),
    (
      "delVersion",
      {
        ftype: Long,
        required: true,
        updatable: false,
        default_value: DefInt(0),
      },
    ),
  ]
}

///|
/// biz-gen 注入的 8 个标准动作（`biz-gen.xlib` GenAbstractCrudMethods，owner 文档 §8 锚点；
/// `_ErpFinVoucher.xbiz` 本体仅空 `<actions/>` 外壳，动作集全部来自运行期注入）
pub fn biz_gen_actions() -> Array[String] {
  [
    "findPage", "findList", "findFirst", "get", "batchGet", "delete", "save", "update",
  ]
}

///|
/// 凭证头基线模型表（entity 命名随语料目录 ErpFinVoucher）
pub fn voucher_base_table() -> ModelTable {
  let fields : Map[String, FieldDef] = Map([])
  for entry in baseline_field_entries() {
    let (name, fd) = entry
    fields.set(name, fd)
  }
  let actions : Set[String] = Set([])
  for a in biz_gen_actions() {
    ignore(actions.insert(a))
  }
  { entity: "ErpFinVoucher", fields, actions, }
}

///|
/// 模型表逐字段相等（ModelTable 持 Map/Set 无 derive Eq，全量对账走显式逐字段比较）
pub fn table_field_eq(a : ModelTable, b : ModelTable) -> Bool {
  if a.entity != b.entity || a.fields.length() != b.fields.length() {
    return false
  }
  for name, fd in a.fields {
    match b.fields.get(name) {
      Some(other) => if fd != other { return false }
      None => return false
    }
  }
  for act in a.actions {
    if !b.actions.contains(act) {
      return false
    }
  }
  true
}
