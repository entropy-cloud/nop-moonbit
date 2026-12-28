/// nop-dao/session/cascade：WI3 DELTA ③④⑤——version 乐观锁冲突错误投影、
/// 级联保存/删除派发顺序与孤儿处理、dirty check 最小更新集（纯逻辑派发投影）。
///
/// 上游探针（READ-ONLY `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`
/// @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，已验 HEAD 祖先；逐文件锚）：
/// - version 乐观锁：`nop-orm/.../OrmErrors.java` L310
///   `ERR_ORM_ENTITY_VERSION_CHANGED`（nop.err.orm.entity-version-changed，
///   args: entityName/entityId/oldVersion/version）；消费点 `OrmSessionImpl.java`
///   L77 import / L414-426（flush 时 versionProp 值与装载版本不等 → 抛错）。
/// - 级联派发：`session/CascadeFlusher.java` L81 execute（先 forEachDirty 级联
///   标记 → processWaitDeletes → 逐脏实体 internalFlush）；L311-334 cascadeEntity：
///   **按 relations 声明序**逐关系——to-many 仅在 cascade-delete 或 extDirty 时级联
///   集合，to-one 已装载时：deleteProp → cascadeDeleteEntity（L323-324「cascadeDelete
///   的语义是删除关联对象，而不是 owner 自身」），否则 transient ref 先存；
///   L386 autoCascadeDelete 位；L165-186 cascadeDeleteEntity：未装载 → waitDeletes
///   入队（不递归），已装载且非 gone → internalDelete + 递归级联。
/// - 孤儿处理：cascadeCollection removed 循环——仅 `isOrphan(entity, coll)` 成立
///   才级联删除被移除子元素（owner==parent 绑定位，解绑后不删）。
/// - dirty check 最小更新集：`OrmSessionImpl.java` L106 dirty 标志、L199-233
///   flush 门禁与失败后 dirty 保持、L582 internalMarkDirty、L659 flush 窗口重放；
///   `SessionBatchActionQueue`「批执行时按实体最终脏属性构建 SQL」——UPDATE 只含
///   变更列。
///
/// 投影边界（闭裁决 (e)：WI2 重叠面不落）：identity map/实体状态机/代理装载/
/// flush 重放窗口本体 = WI2；本文件为**注入闭包上的纯派发序投影**——图遍历经
/// `CascadeGraph` trait 注入（关系模型/子元素装载/孤儿判定 = 宿主），本包零
/// 具体图实现。
///
/// INV-CA1：version 冲突投影 `check_version`：新旧版本均已知且不等 → 抛
///   `EVersionChanged(entity, id, old, new)`（OrmErrors L310 逐参对应）；相等或
///   版本面缺省不抛。
/// INV-CA2：`cascade_save_order`：owner 先于其级联保存对象（上游 cascadeEntity：
///   internalSave 先于 relations 遍历）；to-many 仅 transient 子元素派生 SaveOp、
///   gone 子元素跳过；to-one 仅已装载且 transient 的 ref 派生；关系遍历 =
///   relations 声明序（L319 起逐关系同序）。
/// INV-CA3：`cascade_delete_order`：cascade_delete 关系的已装载非 gone 子元素
///   **先于 owner** 派生 DeleteOp（递归同构）；未装载子元素（宿主返回 None/
///   空 = waitDeletes 入队位）不入派发序（宿主队列域）；非 cascade_delete 关系
///   不派生删除；owner 自身 DeleteOp 最后一位 = 调用方删除意图（L323-324：
///   级联删除的是关联对象，owner 不由级联派生）。
/// INV-CA4：`delete_orphans`：仅 `is_orphan` 成立的被移除子元素派生 DeleteOp
///   （cascadeCollection removed + isOrphan 逐位；owner==parent 绑定缺失不删）。
/// INV-CA5：`diff_fields`：仅输出 current 相对 baseline **值不同**的字段
///   （baseline 缺席的字段 = 变更；current 缺席的字段不输出——删除列集 = 后续
///   面）；值相等（@vae.Value 结构 Eq）不输出 → UPDATE 仅变更列。
/// INV-CA6：`Session::update_with_baseline`：diff 为空 → 不登记脏、返回 false
///   （no-op UPDATE 消除）；非空 → 逐变更字段经既有 `set` 语义合并登记、返回
///   true（既有 INV-SE1~SE3 语义零改动）。

///|
/// SessionError 增量变体（WI3 DELTA ③）：上游 ERR_ORM_ENTITY_VERSION_CHANGED
/// （OrmErrors.java L310，args entityName/entityId/oldVersion/version）
/// 扩展自 session.mbt SessionError（additive）。

///|
/// 级联关系描述（注入面；上游 IEntityRelationModel 投影位）：
/// to_many / cascade_delete / auto_cascade_delete = CascadeFlusher L319-334 消费位
pub(all) struct CascadeRelation {
  name : String
  to_many : Bool
  cascade_delete : Bool
  auto_cascade_delete : Bool
}

///|
/// 级联图节点：表 + 行 id（identity = 宿主域，本面以 (table,id) 复合键承载）
#derive(Eq, Debug)
pub(all) struct CascadeNode {
  table : String
  id : String
}

///|
/// 级联派发操作：save/delete + 目标节点（派发序证据载体）
#derive(Eq, Debug)
pub(all) struct CascadeOp {
  kind : CascadeOpKind
  node : CascadeNode
}

///|
#derive(Eq, Debug)
pub(all) enum CascadeOpKind {
  SaveOp
  DeleteOp
}

///|
/// 级联图注入面（闭裁决 (d)：关系模型/装载/孤儿判定 = 宿主闭包）；
/// relations 返回序 = IEntityRelationModel 声明序（INV-CA2/CA3 遍历序基准）
pub(open) trait CascadeGraph {
  /// 实体的关系模型（声明序）
  fn relations(Self, String) -> Array[CascadeRelation] raise Error
  /// to-one 已装载 ref（未装载 = None → waitDeletes 入队位，不递归）
  fn to_one_ref(Self, String, String, String) -> CascadeNode? raise Error
  /// to-many 已装载集合子元素（未装载集合 = 空数组 → waitDeleteCollections 位）
  fn to_many_children(Self, String, String, String) -> Array[CascadeNode] raise Error
  /// 子元素是否 gone（deleting 含；CascadeFlusher isGone 检查位）
  fn is_gone(Self, String, String) -> Bool raise Error
  /// 子元素是否 transient（新建；cascadeEntity L327-329 分支位）
  fn is_transient(Self, String, String) -> Bool raise Error
  /// 孤儿判定（isOrphan：owner==parent 绑定位；cascadeCollection removed 循环）
  fn is_orphan(Self, String, String, String) -> Bool raise Error
}

///|
/// version 乐观锁冲突投影（INV-CA1，OrmSessionImpl L414-426 flushUpdate 检查位）：
/// old/new 版本不等 → EVersionChanged；调用方承载 entity/id（错误参数面）。
pub fn check_version(
  entity : String,
  id : String,
  old_version : Int64,
  new_version : Int64,
) -> Unit raise SessionError {
  if old_version != new_version {
    raise SessionError::EVersionChanged(entity, id, old_version, new_version)
  }
}

///|
/// 级联保存派发序（INV-CA2）：owner SaveOp 先行，再按关系声明序遍历——
/// to-many transient 子元素、to-one 已装载 transient ref 递归同构。
pub fn cascade_save_order(
  graph : &CascadeGraph,
  owner : CascadeNode,
) -> Array[CascadeOp] raise Error {
  let out : Array[CascadeOp] = []
  fn walk(node : CascadeNode) -> Unit raise Error {
    out.push(CascadeOp::{ kind: SaveOp, node, })
    for rel in CascadeGraph::relations(graph, node.table) {
      if rel.to_many {
        for
          c in CascadeGraph::to_many_children(
            graph,
            node.table,
            node.id,
            rel.name,
          ) {
          if CascadeGraph::is_transient(graph, c.table, c.id) {
            walk(c)
          }
        }
      } else {
        match CascadeGraph::to_one_ref(graph, node.table, node.id, rel.name) {
          Some(c) =>
            if CascadeGraph::is_transient(graph, c.table, c.id) {
              walk(c)
            }
          None => ()
        }
      }
    }
  }

  walk(owner)
  out
}

///|
/// 级联删除派发序（INV-CA3）：cascade_delete 关系的已装载非 gone 子元素先删
/// （递归同构），owner DeleteOp 最后（级联不派生 owner，L323-324）；非级联关系
/// 零派生；子元素 gone（含 deleting）跳过（cascadeDeleteEntity isGone 分支）。
pub fn cascade_delete_order(
  graph : &CascadeGraph,
  owner : CascadeNode,
) -> Array[CascadeOp] raise Error {
  let out : Array[CascadeOp] = []
  fn walk(node : CascadeNode) -> Unit raise Error {
    for rel in CascadeGraph::relations(graph, node.table) {
      if rel.cascade_delete {
        if rel.to_many {
          for
            c in CascadeGraph::to_many_children(
              graph,
              node.table,
              node.id,
              rel.name,
            ) {
            if !CascadeGraph::is_gone(graph, c.table, c.id) {
              walk(c)
            }
          }
        } else {
          match CascadeGraph::to_one_ref(graph, node.table, node.id, rel.name) {
            Some(c) =>
              if !CascadeGraph::is_gone(graph, c.table, c.id) {
                walk(c)
              }
            None => ()
          }
        }
      }
    }
    out.push(CascadeOp::{ kind: DeleteOp, node, })
  }

  walk(owner)
  out
}

///|
/// 孤儿删除派发序（INV-CA4）：`removed` = 从集合移除的子元素；仅 is_orphan
/// 成立者派生 DeleteOp（上游 cascadeCollection removed 循环投影；auto_cascade_
/// delete 位仅透传宿主队列域，本面恒派生）。
pub fn delete_orphans(
  graph : &CascadeGraph,
  parent : CascadeNode,
  relation : String,
  removed : Array[CascadeNode],
) -> Array[CascadeOp] raise Error {
  let out : Array[CascadeOp] = []
  for c in removed {
    if CascadeGraph::is_orphan(graph, parent.table, relation, c.id) {
      out.push(CascadeOp::{ kind: DeleteOp, node: c, })
    }
  }
  out
}

///|
/// dirty check 最小更新集（INV-CA5）：current 相对 baseline 的值不同字段集
/// （@vae.Value 结构 Eq；baseline 缺席 = 新变更；current 缺席不输出）。
pub fn diff_fields(
  baseline : Array[(String, @vae.Value)],
  current : Array[(String, @vae.Value)],
) -> Array[(String, @vae.Value)] {
  let base : Map[String, @vae.Value] = Map([])
  for pair in baseline {
    base[pair.0] = pair.1
  }
  let out : Array[(String, @vae.Value)] = []
  for pair in current {
    match base.get(pair.0) {
      Some(v) => if v != pair.1 { out.push(pair) }
      None => out.push(pair)
    }
  }
  out
}

///|
/// 最小更新集登记（INV-CA6）：按 baseline/current 差集登记脏（复用既有
/// `Session::set` 合并语义）；无变更 → 零脏登记返回 false（no-op UPDATE 消除）。
pub fn Session::update_with_baseline(
  self : Session,
  table : String,
  baseline : Array[(String, @vae.Value)],
  current : Array[(String, @vae.Value)],
) -> Bool {
  let changed = diff_fields(baseline, current)
  if changed.length() == 0 {
    return false
  }
  for pair in changed {
    Session::set(self, table, pair.0, pair.1)
  }
  true
}
