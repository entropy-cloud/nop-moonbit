/// porting_verify/state_machine_auth — 07-porting-difficulties/nop-app-erp/03-state-machine-and-auth.md §5
/// [V] 验证包：数据驱动状态表 + 谓词注册表 + 权限表 + fail-closed 纯转移函数（最小实现）。

///|
/// 数据驱动状态表：fin-voucher.fsm.xml 投影
pub(all) struct Transition {
  id : String
  event : String
  target : String
  guards : Array[String] // when = 谓词名合取，空数组 = 无条件
}

///|
pub(all) struct StateSpec {
  id : String
  is_final : Bool
  transitions : Array[Transition]
}

///|
pub(all) struct StateTable {
  initial : String
  states : Map[String, StateSpec]
}

///|
pub fn fin_voucher_table() -> StateTable {
  let draft : StateSpec = {
    id: "DRAFT",
    is_final: false,
    transitions: [
      {
        id: "post_POSTED",
        event: "post",
        target: "POSTED",
        guards: ["fin.balance_ok", "fin.period_open"],
      },
    ],
  }
  let posted : StateSpec = { id: "POSTED", is_final: true, transitions: [], }
  { initial: "DRAFT", states: Map([("DRAFT", draft), ("POSTED", posted)]), }
}

///|
pub fn sal_approval_table() -> StateTable {
  let unsubmitted : StateSpec = {
    id: "UNSUBMITTED",
    is_final: false,
    transitions: [
      { id: "submit", event: "submit", target: "SUBMITTED", guards: [], },
    ],
  }
  let submitted : StateSpec = {
    id: "SUBMITTED",
    is_final: false,
    transitions: [
      {
        id: "approve",
        event: "approve",
        target: "APPROVED",
        guards: ["sod.approver_not_creator"],
      },
      {
        id: "reject",
        event: "reject",
        target: "REJECTED",
        guards: ["sod.approver_not_creator"],
      },
    ],
  }
  let approved : StateSpec = {
    id: "APPROVED",
    is_final: false,
    transitions: [
      {
        id: "reverseApprove",
        event: "reverseApprove",
        target: "REJECTED",
        guards: [],
      },
    ],
  }
  let rejected : StateSpec = {
    id: "REJECTED",
    is_final: false,
    transitions: [
      { id: "resubmit", event: "resubmit", target: "SUBMITTED", guards: [], },
    ],
  }
  {
    initial: "UNSUBMITTED",
    states: Map([
      ("UNSUBMITTED", unsubmitted),
      ("SUBMITTED", submitted),
      ("APPROVED", approved),
      ("REJECTED", rejected),
    ]),
  }
}

///|
/// FSM 上下文与实体快照
#derive(Eq, Debug)
pub(all) struct FsmContext {
  debit_total : Double
  credit_total : Double
  period_status : String
  approver : String
}

///|
#derive(Eq, Debug)
pub(all) struct EntitySnapshot {
  created_by : String
}

///|
/// 谓词注册表：算法层谓词依赖注入（validate_balance 即 fin.balance_ok 的注册实现）
pub type PredicateFn = (FsmContext, EntitySnapshot) -> Bool

///|
pub(all) struct PredicateRegistry {
  preds : Map[String, PredicateFn]
}

///|
pub fn PredicateRegistry::of(
  entries : Array[(String, PredicateFn)],
) -> PredicateRegistry {
  let m : Map[String, PredicateFn] = Map([])
  for e in entries {
    let (k, v) = e
    m[k] = v
  }
  { preds: m, }
}

///|
pub fn PredicateRegistry::lookup(
  self : PredicateRegistry,
  name : String,
) -> PredicateFn? {
  self.preds.get(name)
}

///|
/// 谓词：借贷平衡（validate_balance 投影）
pub fn balance_ok(ctx : FsmContext, _entity : EntitySnapshot) -> Bool {
  ctx.debit_total == ctx.credit_total
}

///|
/// 谓词：期间开放
pub fn period_open(ctx : FsmContext, _entity : EntitySnapshot) -> Bool {
  ctx.period_status != "CLOSED" && ctx.period_status != "CLOSED_FINAL"
}

///|
/// 谓词：SoD 审批人非创建人
pub fn sod_approver_not_creator(
  ctx : FsmContext,
  entity : EntitySnapshot,
) -> Bool {
  ctx.approver != entity.created_by
}

///|
/// 权限表 + 显式检查点（xbiz <auth permissions=...> 投影）
pub(all) struct PermissionTable {
  by_event : Map[String, String]
}

///|
pub fn PermissionTable::of(
  entries : Array[(String, String)],
) -> PermissionTable {
  let m : Map[String, String] = Map([])
  for e in entries {
    let (k, v) = e
    m[k] = v
  }
  { by_event: m, }
}

///|
#derive(Eq, Debug)
pub(all) enum PermissionError {
  PermissionDenied(event~ : String, required~ : String)
}

///|
/// 显式权限检查：Set[String] 为用户权限集（显式注入替代注解拦截）
pub fn check_permission(
  table : PermissionTable,
  event : String,
  user_permissions : Set[String],
) -> Result[Unit, PermissionError] {
  match table.by_event.get(event) {
    Some(required) =>
      if user_permissions.contains(required) {
        Ok(())
      } else {
        Err(PermissionError::PermissionDenied(event~, required~))
      }
    None => Ok(()) // 未登记权限点 = 不设限
  }
}

///|
#derive(Eq, Debug)
pub(all) enum FsmError {
  NoTransition(state~ : String, event~ : String)
  PermissionDenied(event~ : String, required~ : String)
  GuardRejected(reason~ : String)
}

///|
/// 纯转移函数：未知状态 → 无边（含终态）→ 权限检查点 → when 合取（fail-closed）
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
  let spec = match table.states.get(state) {
    Some(s) => s
    None => return Err(FsmError::NoTransition(state~, event~))
  }
  let mut chosen : Transition? = None
  for t in spec.transitions {
    if t.event == event {
      chosen = Some(t)
    }
  }
  let t = match chosen {
    Some(t) => t
    None => return Err(FsmError::NoTransition(state~, event~))
  }
  match check_permission(perms, event, user_permissions) {
    Err(PermissionError::PermissionDenied(event~, required~)) =>
      return Err(FsmError::PermissionDenied(event~, required~))
    Ok(_) => ()
  }
  // when 合取：fail-closed——未注册谓词按拒绝处理
  for g in t.guards {
    match registry.lookup(g) {
      Some(pred) =>
        if !pred(ctx, entity) {
          return Err(FsmError::GuardRejected(reason=g))
        }
      None => return Err(FsmError::GuardRejected(reason="unregistered:\{g}"))
    }
  }
  Ok(t.target)
}

///|
let fin_perms : PermissionTable = PermissionTable::of([
  ("post", "ErpFinVoucher:post"),
])

///|
let sal_perms : PermissionTable = PermissionTable::of([
  ("approve", "ErpSalApproval:approve"),
  ("reject", "ErpSalApproval:approve"),
])

///|
let full_perms : Set[String] = Set::from_array([
  "ErpFinVoucher:post", "ErpSalApproval:approve",
])

///|
let balanced_ctx : FsmContext = {
  debit_total: 100.0,
  credit_total: 100.0,
  period_status: "OPEN",
  approver: "u2",
}

///|
let unbalanced_ctx : FsmContext = {
  debit_total: 100.0,
  credit_total: 90.0,
  period_status: "OPEN",
  approver: "u2",
}

///|
let entity_u1 : EntitySnapshot = { created_by: "u1", }

///|
let default_registry : PredicateRegistry = PredicateRegistry::of([
  ("fin.balance_ok", balance_ok),
  ("fin.period_open", period_open),
  ("sod.approver_not_creator", sod_approver_not_creator),
])

///|
test "fin-voucher 合法过账（平衡 + 期间开放 → POSTED）" {
  let r = transition(
    fin_voucher_table(),
    fin_perms,
    default_registry,
    "DRAFT",
    "post",
    balanced_ctx,
    entity_u1,
    full_perms,
  )
  let t0 : String = match r {
    Ok(t) => t
    Err(_) => abort("unexpected post failure")
  }
  assert_eq(t0, "POSTED")
}

///|
test "when 拒绝两分支（不平衡 / CLOSED_FINAL）" {
  let r1 = transition(
    fin_voucher_table(),
    fin_perms,
    default_registry,
    "DRAFT",
    "post",
    unbalanced_ctx,
    entity_u1,
    full_perms,
  )
  match r1 {
    Err(FsmError::GuardRejected(reason~)) => assert_eq(reason, "fin.balance_ok")
    _ => fail("expected GuardRejected(balance)")
  }
  let closed_ctx : FsmContext = {
    ..balanced_ctx,
    period_status: "CLOSED_FINAL",
  }
  let r2 = transition(
    fin_voucher_table(),
    fin_perms,
    default_registry,
    "DRAFT",
    "post",
    closed_ctx,
    entity_u1,
    full_perms,
  )
  match r2 {
    Err(FsmError::GuardRejected(reason~)) =>
      assert_eq(reason, "fin.period_open")
    _ => fail("expected GuardRejected(period)")
  }
}

///|
test "权限拒绝（无 ErpFinVoucher:post）" {
  let nobody : Set[String] = Set::from_array([])
  let r = transition(
    fin_voucher_table(),
    fin_perms,
    default_registry,
    "DRAFT",
    "post",
    balanced_ctx,
    entity_u1,
    nobody,
  )
  match r {
    Err(FsmError::PermissionDenied(required~, ..)) =>
      assert_eq(required, "ErpFinVoucher:post")
    _ => fail("expected PermissionDenied")
  }
}

///|
test "终态无边（POSTED 上 post → NoTransition）" {
  let r = transition(
    fin_voucher_table(),
    fin_perms,
    default_registry,
    "POSTED",
    "post",
    balanced_ctx,
    entity_u1,
    full_perms,
  )
  match r {
    Err(FsmError::NoTransition(state~, ..)) => assert_eq(state, "POSTED")
    _ => fail("expected NoTransition")
  }
}

///|
test "SoD 违反（审批人 == 创建人 → GuardRejected）" {
  let sod_ctx : FsmContext = { ..balanced_ctx, approver: "u1", }
  let r = transition(
    sal_approval_table(),
    sal_perms,
    default_registry,
    "SUBMITTED",
    "approve",
    sod_ctx,
    entity_u1,
    full_perms,
  )
  match r {
    Err(FsmError::GuardRejected(reason~)) =>
      assert_eq(reason, "sod.approver_not_creator")
    _ => fail("expected GuardRejected(sod)")
  }
}

///|
test "SoD 通过 + 反审链（approve→APPROVED→reverseApprove→REJECTED）" {
  let table = sal_approval_table()
  let r1 = transition(
    table, sal_perms, default_registry, "SUBMITTED", "approve", balanced_ctx, entity_u1,
    full_perms,
  )
  let t1 : String = match r1 {
    Ok(t) => t
    Err(_) => abort("unexpected approve failure")
  }
  assert_eq(t1, "APPROVED")
  let r2 = transition(
    table, sal_perms, default_registry, "APPROVED", "reverseApprove", balanced_ctx,
    entity_u1, full_perms,
  )
  let t2 : String = match r2 {
    Ok(t) => t
    Err(_) => abort("unexpected reverseApprove failure")
  }
  assert_eq(t2, "REJECTED")
}

///|
test "审批循环（REJECTED→resubmit→SUBMITTED）" {
  let r = transition(
    sal_approval_table(),
    sal_perms,
    default_registry,
    "REJECTED",
    "resubmit",
    balanced_ctx,
    entity_u1,
    full_perms,
  )
  let target : String = match r {
    Ok(t) => t
    Err(_) => abort("unexpected transition failure")
  }
  assert_eq(target, "SUBMITTED")
}

///|
test "fail-closed（未注册谓词 → GuardRejected(unregistered:...)）" {
  let empty_registry : PredicateRegistry = PredicateRegistry::of([])
  let r = transition(
    fin_voucher_table(),
    fin_perms,
    empty_registry,
    "DRAFT",
    "post",
    balanced_ctx,
    entity_u1,
    full_perms,
  )
  match r {
    Err(FsmError::GuardRejected(reason~)) =>
      assert_eq(reason, "unregistered:fin.balance_ok")
    _ => fail("expected fail-closed GuardRejected")
  }
}

///|
test "初始状态投影（initState 写 stateProp）" {
  assert_eq(fin_voucher_table().initial, "DRAFT")
  assert_eq(sal_approval_table().initial, "UNSUBMITTED")
}

///|
test "未知状态无转移边" {
  let r = transition(
    fin_voucher_table(),
    fin_perms,
    default_registry,
    "GHOST",
    "post",
    balanced_ctx,
    entity_u1,
    full_perms,
  )
  match r {
    Err(FsmError::NoTransition(state~, ..)) => assert_eq(state, "GHOST")
    _ => fail("expected NoTransition")
  }
}
