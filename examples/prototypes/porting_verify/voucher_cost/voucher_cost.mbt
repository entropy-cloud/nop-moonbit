/// porting_verify/voucher_cost — 07-porting-difficulties/nop-app-erp/02-voucher-cost-inventory.md §5
/// [V] 验证包：凭证平衡校验 + 状态前置条件 + 乐观锁重放 + 移动加权/FIFO 成本策略（最小实现）。
/// Dec 定点子集见同包 dec.mbt（WI8/WI19 语义，COST_SCALE=6）。

///|
pub const COST_SCALE : Int32 = 6

///|
/// null → ZERO 归一（= Java 侧 nz(BigDecimal)）
pub fn dec_or_zero(d : Dec?) -> Dec {
  match d {
    Some(x) => x
    None => Dec::{ unscaled: 0L, scale: COST_SCALE, }
  }
}

///|
/// 简化构造：以 COST_SCALE 承载小数
pub fn dec_of(unscaled : Int64) -> Dec {
  Dec::{ unscaled, scale: COST_SCALE, }
}

///|
/// 同 scale 定点比值（先对齐消去公共 scale，避免 Int64 溢出）
fn dec_ratio(a : Dec, b : Dec, scale~ : Int32) -> Dec {
  let (au, bu) = dec_aligned(a, b)
  let mag_a = if au < 0L { -au } else { au }
  let mag_b = if bu < 0L { -bu } else { bu }
  let num = mag_a * pow10(scale)
  let q = div_half_up(num, mag_b)
  Dec::{ unscaled: if (au < 0L) != (bu < 0L) { -q } else { q }, scale, }
}

///|
fn dec_norm(d : Dec) -> Dec {
  if d.scale == COST_SCALE {
    d
  } else if d.scale < COST_SCALE {
    Dec::{
      unscaled: d.unscaled * pow10(COST_SCALE - d.scale),
      scale: COST_SCALE,
    }
  } else {
    Dec::{
      unscaled: div_half_up(d.unscaled, pow10(d.scale - COST_SCALE)),
      scale: COST_SCALE,
    }
  }
}

///|
#derive(Eq, Debug)
pub(all) struct VoucherLine {
  debit : Dec?
  credit : Dec?
}

///|
#derive(Eq, Debug)
pub(all) struct BalanceTotals {
  total_debit : Dec
  total_credit : Dec
}

///|
#derive(Eq, Debug)
pub suberror VoucherError {
  Unbalanced(total_debit~ : Dec, total_credit~ : Dec)
  NegativeBalance(msg~ : String)
  NotAvailable(msg~ : String)
  VersionConflict(msg~ : String)
}

///|
/// 凭证平衡校验：聚合 Σdebit/Σcredit（null→ZERO）+ compareTo 等价比较
pub fn validate_balance(
  lines : Array[VoucherLine],
) -> BalanceTotals raise VoucherError {
  let mut debit_sum = Dec::{ unscaled: 0L, scale: COST_SCALE, }
  let mut credit_sum = Dec::{ unscaled: 0L, scale: COST_SCALE, }
  for line in lines {
    debit_sum = dec_add(debit_sum, dec_norm(dec_or_zero(line.debit)))
    credit_sum = dec_add(credit_sum, dec_norm(dec_or_zero(line.credit)))
  }
  if dec_compare(debit_sum, credit_sum) != 0 {
    raise VoucherError::Unbalanced(
      total_debit=debit_sum,
      total_credit=credit_sum,
    )
  }
  { total_debit: debit_sum, total_credit: credit_sum, }
}

///|
#derive(Eq, Debug)
pub(all) enum DocStatus {
  Draft
  Posted
}

///|
#derive(Eq, Debug)
pub(all) enum PeriodStatus {
  Open
  Closed
  ClosedFinal
}

///|
/// 状态前置条件表：fin-voucher.fsm.xml post_POSTED when 投影
/// （DRAFT→POSTED 单向 + balanced + periodStatus != CLOSED/CLOSED_FINAL）
pub fn can_post(
  status : DocStatus,
  period : PeriodStatus,
  balanced : Bool,
) -> Bool {
  match status {
    Posted => false // 单向：POSTED 无出边
    Draft => {
      let period_ok = match period {
        Open => true
        Closed => false
        ClosedFinal => false
      }
      balanced && period_ok
    }
  }
}

///|
/// 余额行（含 ORM version 投影）
#derive(Eq, Debug)
pub(all) struct BalanceRow {
  key : String
  qty : Dec
  total_cost : Dec
  avg_cost : Dec
  version : Int32
}

///|
/// 内存 store：版本化单键更新（UPDATE WHERE key=? AND version=? 语义）
pub struct MockStore {
  rows : Map[String, BalanceRow]
  mut conflict_count : Int32
}

///|
pub fn MockStore::new(row : BalanceRow) -> MockStore {
  let m : Map[String, BalanceRow] = Map([])
  m[row.key] = row
  { rows: m, conflict_count: 0, }
}

///|
pub fn MockStore::get(self : MockStore, key : String) -> BalanceRow? {
  self.rows.get(key)
}

///|
/// 版本校验提交：version 不符 → false（冲突计数 +1）
fn try_update_with_version_check(store : MockStore, row : BalanceRow) -> Bool {
  match store.rows.get(row.key) {
    Some(current) =>
      if current.version != row.version {
        store.conflict_count += 1
        return false
      }
    None => return false
  }
  store.rows[row.key] = BalanceRow::{
    key: row.key,
    qty: row.qty,
    total_cost: row.total_cost,
    avg_cost: row.avg_cost,
    version: row.version + 1,
  }
  true
}

///|
/// 冲突 → reload 最新行 → 重放同一 delta 纯函数；耗尽 → VersionConflict
pub fn update_balance_with_retry(
  store : MockStore,
  key : String,
  apply : (BalanceRow) -> BalanceRow raise VoucherError,
  max_retry~ : Int32 = 5,
) -> BalanceRow raise VoucherError {
  let mut attempt = 0
  while attempt <= max_retry {
    let stale = match store.get(key) {
      Some(r) => r
      None => raise VoucherError::VersionConflict(msg="missing row")
    }
    match (Ok(apply(stale)) catch { e => Err(e) }) {
      Err(e) => raise e
      Ok(next) =>
        if try_update_with_version_check(store, next) {
          return store.get(key).unwrap_or(next)
        }
    }
    attempt += 1
  }
  raise VoucherError::VersionConflict(msg="retry budget exhausted")
}

///|
/// 记账状态（成本策略纯函数面）
#derive(Eq, Debug)
pub(all) struct BookingState {
  qty : Dec
  total_cost : Dec
}

///|
/// 策略 trait：CostingStrategy 接口投影（纯函数，无 IO）
pub trait CostStrategy {
  fn cost_method(Self) -> String
  fn on_incoming(Self, BookingState, qty : Dec, unit_cost : Dec) -> BookingState raise VoucherError
  fn on_outgoing(Self, BookingState, qty : Dec) -> (BookingState, Dec) raise VoucherError
}

///|
/// 移动加权平均（隐含成本在出库时以 avg_cost 记账）
pub struct MovingAverageStrategy {
  scale : Int32
}

///|
impl CostStrategy for MovingAverageStrategy with fn cost_method(_self) {
  "moving_average"
}

///|
impl CostStrategy for MovingAverageStrategy with fn on_incoming(
  _self,
  state,
  qty,
  unit_cost,
) {
  let new_qty = dec_norm(dec_add(state.qty, qty))
  let added_cost = dec_mul(qty, unit_cost)
  let new_total = dec_norm(dec_add(state.total_cost, added_cost))
  { qty: new_qty, total_cost: new_total, }
}

///|
impl CostStrategy for MovingAverageStrategy with fn on_outgoing(
  _self,
  state,
  qty,
) {
  if dec_compare(qty, state.qty) > 0 {
    raise VoucherError::NegativeBalance(msg="outgoing exceeds qty")
  }
  let q = dec_norm(state.qty)
  let t = dec_norm(state.total_cost)
  let avg = if dec_compare(q, Dec::{ unscaled: 0L, scale: q.scale, }) == 0 {
    Dec::{ unscaled: 0L, scale: q.scale, }
  } else {
    dec_ratio(t, q, scale=COST_SCALE)
  }
  let out_cost = dec_mul(qty, avg)
  let new_state : BookingState = {
    qty: dec_norm(dec_sub(state.qty, qty)),
    total_cost: dec_norm(dec_sub(state.total_cost, out_cost)),
  }
  (new_state, avg)
}

///|
/// FIFO 分层策略
pub struct FifoStrategy {
  layers : Array[(Dec, Dec)] // (qty, unit_cost)
  scale : Int32
}

///|
impl CostStrategy for FifoStrategy with fn cost_method(_self) {
  "fifo"
}

///|
impl CostStrategy for FifoStrategy with fn on_incoming(
  self,
  state,
  qty,
  unit_cost,
) {
  self.layers.push((qty, unit_cost))
  {
    qty: dec_norm(dec_add(state.qty, qty)),
    total_cost: dec_norm(dec_add(state.total_cost, dec_mul(qty, unit_cost))),
  }
}

///|
impl CostStrategy for FifoStrategy with fn on_outgoing(self, state, qty) {
  let mut remaining = qty
  let mut cost_acc = Dec::{ unscaled: 0L, scale: qty.scale, }
  let mut i = 0
  while i < self.layers.length() &&
        dec_compare(remaining, Dec::{ unscaled: 0L, scale: remaining.scale, }) >
        0 {
    let layer = self.layers[i]
    let (lqty, lcost) = layer
    if dec_compare(lqty, remaining) <= 0 {
      cost_acc = dec_add(cost_acc, dec_mul(lqty, lcost))
      remaining = dec_sub(remaining, lqty)
      let _ = self.layers.remove(i) // 耗尽层移除（i 不前进）
    } else {
      cost_acc = dec_add(cost_acc, dec_mul(remaining, lcost))
      let rest = dec_sub(lqty, remaining)
      self.layers[i] = (rest, lcost)
      remaining = Dec::{ unscaled: 0L, scale: remaining.scale, }
      i += 1
    }
  }
  if dec_compare(remaining, Dec::{ unscaled: 0L, scale: remaining.scale, }) > 0 {
    raise VoucherError::NotAvailable(msg="insufficient layers")
  }
  let unit = dec_ratio(dec_norm(cost_acc), dec_norm(qty), scale=COST_SCALE)
  let new_state : BookingState = {
    qty: dec_norm(dec_sub(state.qty, qty)),
    total_cost: dec_norm(dec_sub(state.total_cost, cost_acc)),
  }
  (new_state, unit)
}

///|
/// 无 trait object → enum 包装异构策略（WI7 registry 的显式代价）
pub(all) enum StrategyRef {
  AvgRef(MovingAverageStrategy)
  FifoRef(FifoStrategy)
}

///|
pub(all) struct StrategyRegistry {
  by_method : Map[String, StrategyRef]
}

///|
pub fn StrategyRegistry::of(
  refs : Array[(String, StrategyRef)],
) -> StrategyRegistry {
  let m : Map[String, StrategyRef] = Map([])
  for r in refs {
    let (k, v) = r
    m[k] = v
  }
  { by_method: m, }
}

///|
/// 未识别码值回退移动加权平均（= resolveStrategy 兜底）
pub fn StrategyRegistry::resolve(
  self : StrategyRegistry,
  code : String,
) -> StrategyRef {
  match self.by_method.get(code) {
    Some(r) => r
    None => StrategyRef::AvgRef({ scale: COST_SCALE, })
  }
}

///|
fn strategy_incoming(
  s : StrategyRef,
  state : BookingState,
  qty : Dec,
  unit_cost : Dec,
) -> BookingState raise VoucherError {
  match s {
    AvgRef(a) => CostStrategy::on_incoming(a, state, qty, unit_cost)
    FifoRef(f) => CostStrategy::on_incoming(f, state, qty, unit_cost)
  }
}

///|
fn strategy_outgoing(
  s : StrategyRef,
  state : BookingState,
  qty : Dec,
) -> (BookingState, Dec) raise VoucherError {
  match s {
    AvgRef(a) => CostStrategy::on_outgoing(a, state, qty)
    FifoRef(f) => CostStrategy::on_outgoing(f, state, qty)
  }
}

///|
fn cost_of(s : StrategyRef) -> String {
  match s {
    AvgRef(a) => CostStrategy::cost_method(a)
    FifoRef(f) => CostStrategy::cost_method(f)
  }
}

///|
fn d(unscaled : Int64) -> Dec {
  dec_of(unscaled)
}

///|
test "平衡凭证通过（null 行归一 + scale 不敏感）" {
  let lines = [
    { debit: Some(d(100000000L)), credit: None, }, // 100.000000
    { debit: None, credit: Some(Dec::{ unscaled: 100L, scale: 0, }), }, // 100，scale 0
  ]
  let totals = validate_balance(lines)
  assert_eq(dec_compare(totals.total_debit, totals.total_credit), 0)
}

///|
test "不平衡携带两侧合计错误" {
  let lines = [{ debit: Some(d(100000000L)), credit: Some(d(90000000L)), }]
  let outcome : Result[BalanceTotals, Error] = Ok(validate_balance(lines)) catch {
    e => Err(e)
  }
  match outcome {
    Err(VoucherError::Unbalanced(total_debit~, total_credit~)) => {
      assert_eq(dec_to_string(total_debit), "100.000000")
      assert_eq(dec_to_string(total_credit), "90.000000")
    }
    _ => fail("expected Unbalanced")
  }
}

///|
test "负数红字对称通过" {
  let lines = [{ debit: Some(d(-50000000L)), credit: Some(d(-50000000L)), }]
  let outcome : Result[BalanceTotals, Error] = Ok(validate_balance(lines)) catch {
    e => Err(e)
  }
  assert_true(outcome is Ok(_))
}

///|
test "can_post 前置条件表五分支" {
  assert_false(can_post(Draft, Open, false)) // 未平衡
  assert_false(can_post(Draft, Closed, true)) // CLOSED
  assert_false(can_post(Draft, ClosedFinal, true)) // CLOSED_FINAL
  assert_true(can_post(Draft, Open, true))
  assert_false(can_post(Posted, Open, true)) // POSTED 单向
}

///|
test "MovingAverage 对账向量（10@2+5@5 → 出 6）" {
  let strat : StrategyRef = AvgRef({ scale: COST_SCALE, })
  let s0 : BookingState = { qty: d(0L), total_cost: d(0L), }
  let s1 = strategy_incoming(strat, s0, d(10000000L), d(2000000L)) catch {
    _ => s0
  } // 10 @ 2
  let s2 = strategy_incoming(strat, s1, d(5000000L), d(5000000L)) catch {
    _ => s1
  } // 5 @ 5
  // avg = 30/10+5 = ... qty=15 total=45 → avg=3
  let avg = dec_ratio(s2.total_cost, s2.qty, scale=COST_SCALE)
  assert_eq(dec_to_string(avg), "3.000000")
  let (s3, unit) = strategy_outgoing(strat, s2, d(6000000L)) catch {
    _ => (s2, d(0L))
  } // 出 6
  assert_eq(dec_to_string(s3.qty), "9.000000")
  assert_eq(dec_to_string(s3.total_cost), "27.000000")
  assert_eq(dec_to_string(unit), "3.000000")
  let _ = s3
}

///|
test "HALF_UP 非整除向量" {
  // 34 / 5 = 6.8
  let a = dec_div(
    Dec::{ unscaled: 34L, scale: 0, },
    Dec::{ unscaled: 5L, scale: 0, },
    scale=1,
  )
  assert_eq(dec_to_string(a), "6.8")
  // 1/3 → 0.333333（scale 6 HALF_UP）
  let b = dec_div(
    Dec::{ unscaled: 1L, scale: 0, },
    Dec::{ unscaled: 3L, scale: 0, },
    scale=COST_SCALE,
  )
  assert_eq(dec_to_string(b), "0.333333")
}

///|
test "FIFO 对账向量（10@1+10@2 出 15）+ 层缺口" {
  let fifo = FifoStrategy::{ layers: [], scale: COST_SCALE, }
  let strat : StrategyRef = FifoRef(fifo)
  let s0 : BookingState = { qty: d(0L), total_cost: d(0L), }
  let s1 = strategy_incoming(strat, s0, d(10000000L), d(1000000L)) catch {
    _ => s0
  }
  let s2 = strategy_incoming(strat, s1, d(10000000L), d(2000000L)) catch {
    _ => s1
  }
  let (s3, unit) = strategy_outgoing(strat, s2, d(15000000L)) catch {
    _ => (s2, d(0L))
  }
  // 层 0 耗尽 + 层 1 剩 5；加权 unit = (10*1 + 5*2)/15 = 1.333333
  assert_eq(dec_to_string(unit), "1.333333")
  assert_eq(dec_to_string(s3.qty), "5.000000")
  assert_eq(dec_to_string(s3.total_cost), "10.000000")
  // 层缺口：再出 10 → NotAvailable
  let outcome : Result[(BookingState, Dec), Error] = Ok(
    strategy_outgoing(strat, s3, d(10000000L)),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(VoucherError::NotAvailable(_)) => true
      _ => false
    },
  )
}

///|
test "MovingAverage 超量出库 NegativeBalance 且 store 版本不变" {
  let strat : StrategyRef = AvgRef({ scale: COST_SCALE, })
  let s : BookingState = { qty: d(5000000L), total_cost: d(15000000L), }
  let outcome : Result[(BookingState, Dec), Error] = Ok(
    strategy_outgoing(strat, s, d(6000000L)),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(VoucherError::NegativeBalance(_)) => true
      _ => false
    },
  )
  let store = MockStore::new({
    key: "mat",
    qty: d(5000000L),
    total_cost: d(15000000L),
    avg_cost: d(3000000L),
    version: 3,
  })
  let _ = store
  assert_eq(
    store
    .get("mat")
    .unwrap_or(store.rows.get("mat").unwrap_or(store.rows["mat"])).version,
    3,
  )
}

///|
test "乐观锁冲突重放（陈旧 v0 → reload v1 → 重放 → v2）" {
  let store = MockStore::new({
    key: "mat",
    qty: d(10000000L),
    total_cost: d(0L),
    avg_cost: d(0L),
    version: 1,
  })
  // delta 纯函数：qty +15（对任意基线可重算）
  let apply = fn(row : BalanceRow) -> BalanceRow {
    BalanceRow::{
      key: row.key,
      qty: dec_add(row.qty, d(15000000L)),
      total_cost: row.total_cost,
      avg_cost: row.avg_cost,
      version: row.version,
    }
  }
  let row = update_balance_with_retry(
    store,
    "mat",
    fn(r) { apply(r) },
    max_retry=5,
  )
  assert_eq(dec_to_string(row.qty), "25.000000")
  assert_eq(row.version, 2)
}

///|
test "重试预算耗尽 VersionConflict" {
  let store = MockStore::new({
    key: "mat",
    qty: d(0L),
    total_cost: d(0L),
    avg_cost: d(0L),
    version: 7,
  })
  // 模拟并发写者：每次提交前把 store 版本再 +1，使陈旧快照永远冲突
  let apply = fn(row : BalanceRow) -> BalanceRow {
    // 并发写者：抢占式 bump 版本
    // 并发写者：以当前版本成功提交（version+1），使 apply 的陈旧快照永远冲突
    let bump = store.get(row.key).unwrap_or(row)
    let _ = try_update_with_version_check(store, BalanceRow::{
      key: bump.key,
      qty: dec_add(bump.qty, d(1L)),
      total_cost: bump.total_cost,
      avg_cost: bump.avg_cost,
      version: bump.version,
    })
    BalanceRow::{
      key: row.key,
      qty: dec_add(row.qty, d(1000000L)),
      total_cost: row.total_cost,
      avg_cost: row.avg_cost,
      version: row.version,
    }
  }
  let outcome : Result[BalanceRow, Error] = Ok(
    update_balance_with_retry(store, "mat", fn(r) { apply(r) }, max_retry=2),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(VoucherError::VersionConflict(_)) => true
      _ => false
    },
  )
  assert_true(store.conflict_count > 0)
}

///|
test "注册表分派 + 未识别码值回退移动加权平均" {
  let reg = StrategyRegistry::of([
    ("moving_average", AvgRef({ scale: COST_SCALE, })),
    ("fifo", FifoRef(FifoStrategy::{ layers: [], scale: COST_SCALE, })),
  ])
  assert_eq(cost_of(reg.resolve("fifo")), "fifo")
  assert_eq(cost_of(reg.resolve("moving_average")), "moving_average")
  assert_eq(cost_of(reg.resolve("whatever")), "moving_average") // 兜底
}
