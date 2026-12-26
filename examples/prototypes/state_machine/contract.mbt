/// WI30 契约验收测试（WI20 §6 A-1…A-10 中 WI30 落地子集，逐条对应口径）：
/// A-1 的 sal_approval 6 边表部分经 Non-Goals 披露排除（仅 SoD 谓词落地）、
/// A-8（scratch 独立包全绿）属 WI20 交付物——本包承接其余可执行项：
/// ① 全转移正反例（A-2）② SoD 正反例（A-3）③ 权限正反例 + A-4 顺序断言
/// ④ 注册表 fail-closed（A-5）+ A-6 Dec 投影复验 ⑤ 未知状态/事件 ⑥ A-7 抽样登记于日志。

///|
fn open_ctx() -> FsmContext {
  FsmContext::{
    debit_total: Some(@vae.Dec::{ unscaled: 10010L, scale: 2, }),
    credit_total: Some(@vae.Dec::{ unscaled: 10010L, scale: 2, }),
    period_status: "OPEN",
    approver: "alice",
    predicate_evals: 0,
  }
}

///|
fn run_post(
  ctx : FsmContext,
  perms : PermissionTable,
  reg : PredicateRegistry,
  state : String,
  event : String,
  user_perms : Set[String],
) -> Result[String, FsmError] {
  transition(
    fin_voucher_table(),
    perms,
    reg,
    state,
    event,
    ctx,
    EntitySnapshot::{ created_by: "bob", },
    user_perms,
  )
}

///|
/// ① 结构对账（A-1 fin-voucher 半边）：initial=DRAFT、唯一 post 边两谓词、POSTED final 零出边
test "① structure: fin-voucher table reconciles DRAFT/post/POSTED-final corpus shape" {
  let t = fin_voucher_table()
  assert_eq(t.initial, "DRAFT")
  assert_eq(t.states.length(), 2)
  let draft = match t.states.get("DRAFT") {
    Some(s) => s
    None => fail("DRAFT missing")
  }
  assert_false(draft.is_final)
  assert_eq(draft.transitions.length(), 1)
  let edge = draft.transitions[0]
  assert_eq(edge.id, "post_POSTED")
  assert_eq(edge.event, "post")
  assert_eq(edge.target, "POSTED")
  assert_eq(edge.guards, ["fin.balance_ok", "fin.period_open"])
  // 语料实态：POSTED final="true" 零出边（无反审边，冲销=新反向凭证）
  let posted = match t.states.get("POSTED") {
    Some(s) => s
    None => fail("POSTED missing")
  }
  assert_true(posted.is_final)
  assert_eq(posted.transitions.length(), 0)
}

///|
/// ① 正例（A-2）：DRAFT + post + 平衡 + 期间开放 → POSTED
test "① positive: DRAFT + post balanced + period open -> POSTED" {
  let res = run_post(
    open_ctx(),
    fin_voucher_perms(),
    default_registry(),
    "DRAFT",
    "post",
    Set(["ErpFinVoucher:post"]),
  )
  assert_eq(res, Ok("POSTED"))
}

///|
/// ① 反例（A-2）：不平衡 → when 拒绝携带谓词名；计数器证明谓词确被求值
test "① negative: unbalanced -> GuardRejected(fin.balance_ok), predicate evaluated" {
  let ctx = open_ctx()
  ctx.credit_total = Some(@vae.Dec::{ unscaled: 9900L, scale: 2, })
  let res = run_post(
    ctx,
    fin_voucher_perms(),
    default_registry(),
    "DRAFT",
    "post",
    Set(["ErpFinVoucher:post"]),
  )
  assert_eq(res, Err(FsmError::GuardRejected("fin.balance_ok")))
  assert_eq(ctx.predicate_evals, 1)
}

///|
/// ① 反例（A-2）：期间关闭两值 → when 期间谓词拒绝（平衡通过后短路至此）
test "① negative: period CLOSED / CLOSED_FINAL -> GuardRejected(fin.period_open)" {
  let closed = open_ctx()
  closed.period_status = "CLOSED"
  let res = run_post(
    closed,
    fin_voucher_perms(),
    default_registry(),
    "DRAFT",
    "post",
    Set(["ErpFinVoucher:post"]),
  )
  assert_eq(res, Err(FsmError::GuardRejected("fin.period_open")))
  let closed_final = open_ctx()
  closed_final.period_status = "CLOSED_FINAL"
  let res2 = run_post(
    closed_final,
    fin_voucher_perms(),
    default_registry(),
    "DRAFT",
    "post",
    Set(["ErpFinVoucher:post"]),
  )
  assert_eq(res2, Err(FsmError::GuardRejected("fin.period_open")))
}

///|
/// ① 反例（A-2 + 语料实态取证）：POSTED 上 post/reverse → 无边拒绝
///（语料无反审边：fsm 头注释「冲销=新反向凭证不改原单」、POSTED final 零出边；
/// action-auth 层存在 ErpFinVoucher:reverse 权限但 fsm 层无边，故统一 NoTransition）
test "① negative: POSTED has zero out-edges -> NoTransition (post / reverse)" {
  let res = run_post(
    open_ctx(),
    fin_voucher_perms(),
    default_registry(),
    "POSTED",
    "post",
    Set(["ErpFinVoucher:post"]),
  )
  assert_eq(res, Err(FsmError::NoTransition("POSTED", "post")))
  let res2 = run_post(
    open_ctx(),
    fin_voucher_perms(),
    default_registry(),
    "POSTED",
    "reverse",
    Set(["ErpFinVoucher:post", "ErpFinVoucher:reverse"]),
  )
  assert_eq(res2, Err(FsmError::NoTransition("POSTED", "reverse")))
}

///|
/// ② SoD 谓词正反例（A-3/INV-S4）：approver != created_by 放行、相等拒绝
test "② SoD: approver_not_creator positive/negative" {
  let reg = default_registry()
  let sod = match reg.lookup("sod.approver_not_creator") {
    Some(p) => p
    None => fail("sod predicate missing")
  }
  let entity = EntitySnapshot::{ created_by: "bob", }
  // 正例：审批人 != 创建人
  assert_true(
    sod(
      FsmContext::{
        debit_total: None,
        credit_total: None,
        period_status: "OPEN",
        approver: "alice",
        predicate_evals: 0,
      },
      entity,
    ),
  )
  // 反例：审批人 == 创建人（SoD 违反）
  assert_false(
    sod(
      FsmContext::{
        debit_total: None,
        credit_total: None,
        period_status: "OPEN",
        approver: "bob",
        predicate_evals: 0,
      },
      entity,
    ),
  )
  // 经引擎全链路：合成 sal 形态边（guards=[sod.approver_not_creator]）正反例
  let table = StateTable::{
    initial: "SUBMITTED",
    states: Map([
      (
        "SUBMITTED",
        StateSpec::{
          id: "SUBMITTED",
          is_final: false,
          transitions: [
            Transition::{
              id: "approve_APPROVED",
              event: "approve",
              target: "APPROVED",
              guards: ["sod.approver_not_creator"],
            },
          ],
        },
      ),
      (
        "APPROVED",
        StateSpec::{ id: "APPROVED", is_final: true, transitions: [], },
      ),
    ]),
  }
  let perms = PermissionTable::new()
  perms.put("approve", "ErpSalOrder:approve")
  let ctx = open_ctx()
  ctx.approver = "carol"
  assert_eq(
    transition(
      table,
      perms,
      reg,
      "SUBMITTED",
      "approve",
      ctx,
      entity,
      Set(["ErpSalOrder:approve"]),
    ),
    Ok("APPROVED"),
  )
  ctx.approver = "bob"
  assert_eq(
    transition(
      table,
      perms,
      reg,
      "SUBMITTED",
      "approve",
      ctx,
      entity,
      Set(["ErpSalOrder:approve"]),
    ),
    Err(FsmError::GuardRejected("sod.approver_not_creator")),
  )
}

///|
/// ③ 权限检查点正反例 + fail-closed：有权限放行、无权限 PermissionDenied、表缺事件 fail-closed
test "③ permission: grant / deny / fail-closed missing table entry" {
  let reg = default_registry()
  // 有权限放行
  assert_eq(
    run_post(
      open_ctx(),
      fin_voucher_perms(),
      reg,
      "DRAFT",
      "post",
      Set(["ErpFinVoucher:post"]),
    ),
    Ok("POSTED"),
  )
  // 无权限拒绝：携带 event 与 required permission
  assert_eq(
    run_post(open_ctx(), fin_voucher_perms(), reg, "DRAFT", "post", Set([])),
    Err(FsmError::PermissionDenied("post", "ErpFinVoucher:post")),
  )
  // fail-closed：权限表缺事件（装配不完整）→ 拒绝而非静默放行
  let empty_perms = PermissionTable::new()
  assert_eq(
    run_post(
      open_ctx(),
      empty_perms,
      reg,
      "DRAFT",
      "post",
      Set(["ErpFinVoucher:post"]),
    ),
    Err(FsmError::PermissionDenied("post", "unregistered:post")),
  )
}

///|
/// ③ A-4 顺序断言：权限先于 when——权限拒绝时 balance 谓词未被求值（计数器 = 0），
/// 且即使 ctx 不平衡也报权限错而非谓词错（无权限者不得探测业务条件）
test "③ A-4 ordering: permission denied -> balance predicate NOT evaluated (counter == 0)" {
  let ctx = open_ctx()
  ctx.credit_total = Some(@vae.Dec::{ unscaled: 1L, scale: 0, })
  let res = run_post(
    ctx,
    fin_voucher_perms(),
    default_registry(),
    "DRAFT",
    "post",
    Set([]),
  )
  assert_eq(res, Err(FsmError::PermissionDenied("post", "ErpFinVoucher:post")))
  assert_eq(ctx.predicate_evals, 0)
}

///|
/// ④ A-5 fail-closed：谓词缺失注册 → GuardRejected("unregistered:...")，依赖不可绕过
test "④ fail-closed: unregistered balance_ok -> GuardRejected(unregistered:...)" {
  let reg = PredicateRegistry::new()
  // 只注册期间谓词，故意漏 fin.balance_ok
  reg.register("fin.period_open", fn(ctx, _e) {
    ctx.period_status != "CLOSED" && ctx.period_status != "CLOSED_FINAL"
  })
  let res = run_post(
    open_ctx(),
    fin_voucher_perms(),
    reg,
    "DRAFT",
    "post",
    Set(["ErpFinVoucher:post"]),
  )
  assert_eq(res, Err(FsmError::GuardRejected("unregistered:fin.balance_ok")))
}

///|
/// ④ A-6 Dec 投影复验：balance_ok = WI19 validate_balance 的 Dec 定点布尔投影，
/// A-2 同款平衡/不平衡向量（金额换 Dec 表示，判定结论不变）+ null→ZERO 归一
test "④ A-6: Dec fixed-point projection of WI19 validate_balance (balance/unbalanced vectors)" {
  let reg = default_registry()
  let entity = EntitySnapshot::{ created_by: "bob", }
  let checks : Array[@vae.Dec?] = []
  // 向量 1：等值等 scale 平衡（100.10 == 100.10）
  checks.push(Some(@vae.Dec::{ unscaled: 10010L, scale: 2, }))
  // 向量 2：等值异 scale 平衡（100.1 scale1 == 100.10 scale2，compareTo 语义 scale 不敏感）
  checks.push(Some(@vae.Dec::{ unscaled: 1001L, scale: 1, }))
  // 向量 3：不平衡（99.99 vs 100.00）
  checks.push(Some(@vae.Dec::{ unscaled: 9999L, scale: 2, }))
  // 向量 4：双侧 null → ZERO 归一后平衡
  checks.push(None)
  for
    pair in [
      (checks[0], checks[0], true),
      (checks[1], checks[0], true),
      (checks[2], checks[0], false),
      (checks[3], checks[3], true),
    ] {
    let (debit, credit, expected) = pair
    let ctx = FsmContext::{
      debit_total: debit,
      credit_total: credit,
      period_status: "OPEN",
      approver: "alice",
      predicate_evals: 0,
    }
    let res = run_post(
      ctx,
      fin_voucher_perms(),
      reg,
      "DRAFT",
      "post",
      Set(["ErpFinVoucher:post"]),
    )
    if expected {
      assert_eq(res, Ok("POSTED"))
    } else {
      assert_eq(res, Err(FsmError::GuardRejected("fin.balance_ok")))
    }
    assert_eq(ctx.predicate_evals, 1)
  }
  let _ = entity
}

///|
/// ⑤ 未知状态/未知事件拒绝（fail-loud 显式 NoTransition，非平台 ignoreUnknownTransition 静默语义）
test "⑤ unknown state / unknown event -> NoTransition" {
  let reg = default_registry()
  let perms = fin_voucher_perms()
  let user = Set(["ErpFinVoucher:post"])
  // 未知状态（词表外值；xdef stateValueType="string"，词表漂移由运行期显式拒绝兜底）
  assert_eq(
    run_post(open_ctx(), perms, reg, "CANCELLED", "post", user),
    Err(FsmError::NoTransition("CANCELLED", "post")),
  )
  // 未知事件（DRAFT 上合法事件仅 post）
  assert_eq(
    run_post(open_ctx(), perms, reg, "DRAFT", "submit", user),
    Err(FsmError::NoTransition("DRAFT", "submit")),
  )
  // 初始状态投影：initial = DRAFT（= xdef initState 写 stateProp 的数据面）
  assert_eq(fin_voucher_table().initial, "DRAFT")
}
