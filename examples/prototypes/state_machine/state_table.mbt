/// WI30 原型：业务状态机 + 凭证平衡（fin-voucher 端到端）。
/// 数据驱动 StateTable + 纯转移函数 + 谓词注册表 + 显式权限检查点。
/// 对应 docs/moonbit-guide/07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md
/// §4/§5 已验证设计；fin-voucher 语料实态 = DRAFT -post-> POSTED(final) 单向，
/// **语料无反审边**（fsm 头注释：冲销=新反向凭证不改原单；POSTED final 零出边）。
/// sal_approval 仅落地 SoD 谓词（其 6 边表属 Non-Goals，差异登记于 WI30 日志条目）。
/// Dec 复用 value_and_errors 定点（@vae import，承 eql_subset 先例；不私定第二套值表示）。

///|
/// 转移边：when = 谓词名合取（声明序短路），空数组 = 无条件边。
/// fsm `<invoke>` 副作用面（INV-S7）不在本原型（fin-voucher post 边无 invoke）。
#derive(Eq, Debug)
pub(all) struct Transition {
  id : String
  event : String
  target : String
  guards : Array[String]
}

///|
#derive(Eq, Debug)
pub(all) struct StateSpec {
  id : String
  is_final : Bool
  transitions : Array[Transition]
}

///|
/// 模型即数据（INV-S6）：状态表为运行期数据结构，引擎与业务谓词零耦合。
#derive(Eq, Debug)
pub(all) struct StateTable {
  initial : String
  states : Map[String, StateSpec]
}

///|
/// fsm var 投影：ctx（PostingContext）+ entity（快照面）。
/// 金额为 Dec? 承载语料可空字段（null→ZERO 归一在谓词内部，承 WI19 nz() 语义）；
/// predicate_evals 为 A-4 顺序断言计数器（权限拒绝时 balance 谓词必须未被求值）。
#derive(Debug)
pub(all) struct FsmContext {
  mut debit_total : @vae.Dec?
  mut credit_total : @vae.Dec?
  mut period_status : String
  mut approver : String
  mut predicate_evals : Int32
}

///|
#derive(Eq, Debug)
pub(all) struct EntitySnapshot {
  created_by : String
}

///|
/// 异构谓词注入载体（无 trait object 场景下的函数类型别名，WI20 §5 实测面）
pub type PredicateFn = (FsmContext, EntitySnapshot) -> Bool

///|
/// 谓词注册表：状态表 guards 只存谓词名，实现在此注册（INV-S5 解耦）
pub(all) struct PredicateRegistry {
  preds : Map[String, PredicateFn]
}

///|
/// 装配：宿主装载时显式构造（WI13 INV-4，非全局单例）
pub fn PredicateRegistry::new() -> PredicateRegistry {
  PredicateRegistry::{ preds: Map([]), }
}

///|
pub fn PredicateRegistry::register(
  self : PredicateRegistry,
  name : String,
  fn_ : PredicateFn,
) -> Unit {
  self.preds.set(name, fn_)
}

///|
pub fn PredicateRegistry::lookup(
  self : PredicateRegistry,
  name : String,
) -> PredicateFn? {
  self.preds.get(name)
}

///|
/// 权限表：xbiz `<auth permissions="Obj:action"/>` 逐事件投影
pub(all) struct PermissionTable {
  by_event : Map[String, String]
}

///|
pub fn PermissionTable::new() -> PermissionTable {
  PermissionTable::{ by_event: Map([]), }
}

///|
pub fn PermissionTable::put(
  self : PermissionTable,
  event : String,
  permission : String,
) -> Unit {
  self.by_event.set(event, permission)
}

///|
/// 转移错误（普通 enum，Result 作为普通数据出口——WI29 工具链事实）
#derive(Eq, Debug)
pub(all) enum FsmError {
  NoTransition(String, String)
  PermissionDenied(String, String)
  GuardRejected(String)
}

///|
/// null → ZERO 归一（= WI19 dec_or_zero / Java 侧 nz() 的 Option 投影；@vae 无此入口，最小本地面）
fn dec_or_zero(d : @vae.Dec?) -> @vae.Dec {
  match d {
    Some(v) => v
    None => @vae.Dec::{ unscaled: 0L, scale: 0, }
  }
}

///|
/// fin.balance_ok：WI19 validate_balance 的 Dec 定点布尔投影
/// （Σdebit.compareTo(Σcredit) == 0，null→ZERO 归一后比较；A-6 复验向量见 contract.mbt）。
/// 求值计数供 A-4 顺序断言（权限拒绝时本谓词不得被求值）。
fn balance_ok(ctx : FsmContext, _entity : EntitySnapshot) -> Bool {
  ctx.predicate_evals = ctx.predicate_evals + 1
  @vae.dec_compare(dec_or_zero(ctx.debit_total), dec_or_zero(ctx.credit_total)) ==
  0
}

///|
/// fin.period_open：fsm when 的期间半边（!= 'CLOSED' && != 'CLOSED_FINAL'）
fn period_open(ctx : FsmContext, _entity : EntitySnapshot) -> Bool {
  ctx.period_status != "CLOSED" && ctx.period_status != "CLOSED_FINAL"
}

///|
/// sod.approver_not_creator：sal-approval.fsm.xml:17 SoD when `ctx.approver != entity.createdBy`
/// （INV-S4 规范化谓词，非引擎内置规则）
fn sod_approver_not_creator(ctx : FsmContext, entity : EntitySnapshot) -> Bool {
  ctx.approver != entity.created_by
}

///|
/// 生产注册表：三个命名谓词全量注册（fail-closed 测试用裁剪副本另行构造）
pub fn default_registry() -> PredicateRegistry {
  let reg = PredicateRegistry::new()
  reg.register("fin.balance_ok", balance_ok)
  reg.register("fin.period_open", period_open)
  reg.register("sod.approver_not_creator", sod_approver_not_creator)
  reg
}

///|
/// fin-voucher.fsm.xml 投影（state-machines/fin-voucher.fsm.xml 实态）：
/// initial=DRAFT；唯一边 post_POSTED（guards 两谓词：balance_ok + period_open，
/// 第 11 行 when 三合取的前两归约 + 期间双 CLOSED 值折叠）；POSTED final="true" 零出边
///（语料无反审边：冲销=新反向凭证不改原单，头注释实证）。
pub fn fin_voucher_table() -> StateTable {
  StateTable::{
    initial: "DRAFT",
    states: Map([
      (
        "DRAFT",
        StateSpec::{
          id: "DRAFT",
          is_final: false,
          transitions: [
            Transition::{
              id: "post_POSTED",
              event: "post",
              target: "POSTED",
              guards: ["fin.balance_ok", "fin.period_open"],
            },
          ],
        },
      ),
      ("POSTED", StateSpec::{ id: "POSTED", is_final: true, transitions: [], }),
    ]),
  }
}

///|
/// fin-voucher 权限表投影：ErpFinVoucher:post（action-auth.xml 第 25 行 FNPT 挂接）。
/// reverse 权限在语料 action 层存在但 fsm 无反审边，不入表（无边即拒绝，见 contract ⑤）。
pub fn fin_voucher_perms() -> PermissionTable {
  let t = PermissionTable::new()
  t.put("post", "ErpFinVoucher:post")
  t
}

///|
/// 显式权限检查点（WI13 INV-4 替代注解拦截）：先权限后 when（A-4 语义）。
/// fail-closed 双层：表缺事件 → PermissionDenied("unregistered:<event>")；
/// 权限集不含要求权限 → PermissionDenied(event, permission)。
pub fn check_permission(
  table : PermissionTable,
  event : String,
  user_permissions : Set[String],
) -> Result[Unit, FsmError] {
  match table.by_event.get(event) {
    Some(required) =>
      if user_permissions.contains(required) {
        Ok(())
      } else {
        Err(FsmError::PermissionDenied(event, required))
      }
    None => Err(FsmError::PermissionDenied(event, "unregistered:\{event}"))
  }
}

///|
/// 纯转移函数，固定序（WI20 §4）：未知状态 → 无边（含终态零出边）→ 权限检查点 →
/// when 合取（声明序短路；未注册谓词 fail-closed → GuardRejected("unregistered:<name>")，
/// 与谓词求值 false 同型错误通道，调用方无需区分即可安全拒绝）。
pub fn transition(
  table : StateTable,
  perms : PermissionTable,
  registry : PredicateRegistry,
  state : String,
  event : String,
  ctx : FsmContext,
  entity : EntitySnapshot,
  user_permissions : Set[String],
) -> Result[String, FsmError] {
  // ① 未知状态（含词表外值）→ 无边
  let spec = match table.states.get(state) {
    Some(s) => s
    None => return Err(FsmError::NoTransition(state, event))
  }
  // ② 事件无边（终态零出边 / 未知事件均归此通道，fail-loud 显式 NoTransition）
  let mut edge : Transition? = None
  for t in spec.transitions {
    if t.event == event {
      edge = Some(t)
    }
  }
  let edge = match edge {
    Some(t) => t
    None => return Err(FsmError::NoTransition(state, event))
  }
  // ③ 权限检查点：先于 when（无权限者不得探测业务条件）
  match check_permission(perms, event, user_permissions) {
    Ok(_) => ()
    Err(e) => return Err(e)
  }
  // ④ when 合取：声明序短路，fail-closed
  for g in edge.guards {
    let pred = match registry.lookup(g) {
      Some(p) => p
      None => return Err(FsmError::GuardRejected("unregistered:\{g}"))
    }
    if !pred(ctx, entity) {
      return Err(FsmError::GuardRejected(g))
    }
  }
  Ok(edge.target)
}
