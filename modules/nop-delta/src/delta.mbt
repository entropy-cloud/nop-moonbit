/// WI29 原型：DeltaLayer + merge_delta 纯函数。
/// 偏离登记（plan Decision，owner §7 R-2 许可）：DeltaLayer 采 field_rewrites/action_rewrites
/// 两个映射，不建 owner `FieldOverride{Add,Rewrite,Remove}` 的 Add/Remove 能力——语料 delta
/// 实存形态 = 整文件 `x:extends="super"` 继承 + 节点重写，无删字段/新增字段用法。
/// 动作重写建模为动作集内重命名（ActionDef{target}）：ModelTable 数据面仅承载动作名集，
/// 重写不扩集（无 Add），跨集动作拒绝（UnknownAction）。
/// 合并语义：层按 priority 升序应用（priority 低者先写、高者后写胜出 = delta 层 > 薄覆盖 > 基线），
/// 同字段跨层冲突以高优先级（后应用层）胜出并登记；未知字段/未知动作/受控写入放宽（readonly →
/// updatable）一律拒绝（A-5/INV-6）；合并只产新表不触基线（A-6 合并纯度）。

///|
/// 动作重写定义：动作集内重命名（保留动作数量，不新增动作）
#derive(Eq, Debug)
pub struct ActionDef {
  target : String
}

///|
/// delta 覆盖层（= `_delta/default/` 一个整文件 `x:extends="super"` 覆盖 或 薄 `x:extends` 覆盖；
/// extends_super 如实登记语料继承形态，合并语义不因该旗标分支——继承即整表承接后做重写）
pub struct DeltaLayer {
  priority : Int32
  extends_super : Bool
  field_rewrites : Map[String, FieldDef]
  action_rewrites : Map[String, ActionDef]
}

///|
/// 合并错误（清单 ③：未知字段/未知动作/受控写入放宽三类可区分）。
/// 普通 enum 而非 suberror：merge_delta 以 Result[_, _] 作为普通数据出口
/// （result_error_return lint 对 suberror 载荷要求 raise 风格，本原型按数据面返回）
#derive(Eq, Debug)
pub enum MergeError {
  UnknownField(String)
  UnknownAction(String)
  ControlledWrite(String)
}

///|
/// 合并登记报告：合成模型表 + 跨层同字段冲突清单（冲突以高优先级胜出，仅登记不报错）
pub struct MergeReport {
  table : ModelTable
  conflicts : Array[String]
}

///|
/// 层按 priority 升序稳定排序（低优先级先应用）
fn sort_layers_by_priority(layers : Array[DeltaLayer]) -> Array[DeltaLayer] {
  let out : Array[DeltaLayer] = []
  for layer in layers {
    let mut idx = out.length()
    while idx > 0 && out[idx - 1].priority > layer.priority {
      idx -= 1
    }
    ignore(out.insert(idx, layer))
  }
  out
}

///|
/// delta 合并纯函数：base + layers -> Result[ModelTable, MergeError]（不修改基线，INV-3/4）
pub fn merge_delta(
  base : ModelTable,
  layers : Array[DeltaLayer],
) -> Result[ModelTable, MergeError] {
  match merge_with_report(base, layers) {
    Ok(report) => Ok(report.table)
    Err(e) => Err(e)
  }
}

///|
/// 带冲突登记的合并（清单 ① 的三层层序断言与 ④ 幂等断言共用此路径）
pub fn merge_with_report(
  base : ModelTable,
  layers : Array[DeltaLayer],
) -> Result[MergeReport, MergeError] {
  let fields : Map[String, FieldDef] = Map([])
  for name, fd in base.fields {
    fields.set(name, fd)
  }
  let actions : Set[String] = Set([])
  for act in base.actions {
    ignore(actions.insert(act))
  }
  let conflicts : Array[String] = []
  let touched : Map[String, Int32] = Map([])
  let ordered = sort_layers_by_priority(layers)
  for i, layer in ordered {
    for name, fd in layer.field_rewrites {
      match fields.get(name) {
        Some(old) => {
          if fd.updatable && !old.updatable {
            return Err(MergeError::ControlledWrite(name))
          }
          if touched.get(name) is Some(_) {
            conflicts.push("\{name}@layer\{i}")
          }
          fields.set(name, fd)
          touched.set(name, i)
        }
        None => return Err(MergeError::UnknownField(name))
      }
    }
    for name, rewrite in layer.action_rewrites {
      if actions.contains(name) {
        if rewrite.target != name && actions.contains(rewrite.target) {
          return Err(MergeError::UnknownAction(rewrite.target))
        }
        ignore(actions.remove(name))
        ignore(actions.insert(rewrite.target))
      } else if !actions.contains(rewrite.target) {
        // 源动作既不在目标集、目标动作也不在：真未知动作，拒绝
        return Err(MergeError::UnknownAction(name))
      }
      // 源缺失而目标已在 = 同一重写已应用过（幂等重入），跳过
    }
  }
  Ok({ table: { entity: base.entity, fields, actions, }, conflicts, })
}

///|
/// 样例层构造辅助
pub fn make_layer(
  priority : Int32,
  extends_super : Bool,
  field_rewrites : Array[(String, FieldDef)],
  action_rewrites : Array[(String, ActionDef)],
) -> DeltaLayer {
  let fields : Map[String, FieldDef] = Map([])
  for entry in field_rewrites {
    let (name, fd) = entry
    fields.set(name, fd)
  }
  let actions : Map[String, ActionDef] = Map([])
  for entry in action_rewrites {
    let (name, ad) = entry
    actions.set(name, ad)
  }
  { priority, extends_super, field_rewrites: fields, action_rewrites: actions, }
}

///|
/// 薄覆盖样例层（= `ErpFinVoucher.xbiz` `x:extends="_ErpFinVoucher.xbiz"` 侧的重写投影；
/// priority 1 < delta 层）：改写 voucherNo 为必填
pub fn thin_override_layer() -> DeltaLayer {
  make_layer(
    1,
    false,
    [
      (
        "voucherNo",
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
}

///|
/// delta 层样例（= `_delta/default/` 整文件 `x:extends="super"` 覆盖投影；priority 2 高优先级）：
/// 重写与薄覆盖相同的字段 voucherNo（跨层冲突，高优先级胜出）+ 重命名 update → saveOrUpdate
pub fn voucher_delta_layer() -> DeltaLayer {
  make_layer(
    2,
    true,
    [
      (
        "voucherNo",
        {
          ftype: Str,
          required: true,
          updatable: false,
          default_value: NoDefault,
        },
      ),
    ],
    [("update", { target: "saveOrUpdate", })],
  )
}
