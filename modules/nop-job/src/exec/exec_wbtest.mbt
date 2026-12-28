/// INV-J2 exec 包测试：触发就绪谓词矩阵（窗口/计数上限/once/pause 日历/
/// misfire 阈值/到期）、触发循环投影 over 注入 StubClock/StubRunner
/// （next_fire 触发、计数器推进、onceTask 停摆、pause 阻塞、失败计数）、
/// cron 年份穷尽经 ECron 透传、ENoTrigger 错误路径。

///|
fn ep2(
  year : Int32,
  month : Int32,
  day : Int32,
  hour~ : Int32 = 0,
  min~ : Int32 = 0,
  sec~ : Int32 = 0,
) -> Int64 {
  let mut days = 0
  let mut y = 1970
  while y < year {
    days += if y % 4 == 0 && (y % 100 != 0 || y % 400 == 0) { 366 } else { 365 }
    y += 1
  }
  let dim = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
  for m in 1..<month {
    days += if m == 2 && year % 4 == 0 && (year % 100 != 0 || year % 400 == 0) {
      29
    } else {
      dim[m - 1]
    }
  }
  ((days + day - 1) * 86400 + hour * 3600 + min * 60 + sec).to_int64()
}

///|
fn default_trigger() -> TriggerSpec {
  {
    cron_expr: Some("*/10 * * * * *"),
    repeat_interval: 0L,
    repeat_fixed_delay: false,
    max_execution_count: 0L,
    min_schedule_time: 0L,
    max_schedule_time: 0L,
    misfire_threshold: 0L,
    use_default_calendar: true,
    max_failed_count: 0,
    pause_calendars: [],
    repeat_anchor_every: 0,
    repeat_anchor_unit: "",
    repeat_anchor_date: "",
  }
}

///|
fn spec_of(trigger : TriggerSpec, once~ : Bool = false) -> JobSpec {
  {
    job_name: "j1",
    job_version: 1L,
    job_group: "g",
    display_name: "J1",
    description: "",
    job_invoker: "jobInvoker_j1",
    job_params: { "k": "v" },
    trigger_spec: trigger,
    once_task: once,
  }
}

///|
fn detail_of(
  trigger : TriggerSpec,
  state : JobState,
  once~ : Bool = false,
) -> JobDetail {
  { spec: spec_of(trigger, once~), state, }
}

///|
fn fresh_state(next_fire : Int64) -> JobState {
  {
    last_fire: 0L,
    next_fire,
    run_count: 0L,
    fail_count: 0L,
    once_fired: false,
  }
}

///|
struct StubClock {
  mut t : Int64
}

///|
impl Clock for StubClock with fn now(self) -> Int64 {
  self.t
}

///|
struct StubRunner {
  /// 每次 run_job 记录 job_name
  calls : Array[String]
  /// 返回值（true=成功）
  ok : Bool
}

///|
impl JobRunner for StubRunner with fn run_job(self, spec : JobSpec) -> Bool {
  self.calls.push(spec.job_name)
  self.ok
}

///|

///|
fn job_err_tag2(e : Error) -> String {
  match e {
    ECron(EExhausted(_)) => "cron-exhausted"
    ECron(_) => "cron-other"
    ENoTrigger(_) => "no-trigger"
    _ => "other"
  }
}

///|
fn expect_job_err(
  f : () -> Unit raise JobError,
  want : String,
) -> Unit raise Error {
  try {
    f()
    assert_true(false)
  } catch {
    e => assert_eq(job_err_tag2(e), want)
  }
}

///|
test "readiness predicate matrix" {
  let t100 = 100L
  // 到期即就绪（无其他谓词命中）
  assert_true(ready(detail_of(default_trigger(), fresh_state(100L)), t100))
  // 未到期
  assert_false(ready(detail_of(default_trigger(), fresh_state(110L)), t100))
  // next_fire=0（无调度）
  assert_false(ready(detail_of(default_trigger(), fresh_state(0L)), t100))
  // 窗口下界：now < minScheduleTime
  let trig_min = { ..default_trigger(), min_schedule_time: 200L, }
  assert_false(ready(detail_of(trig_min, fresh_state(100L)), t100))
  assert_true(ready(detail_of(trig_min, fresh_state(100L)), 200L))
  // 窗口上界：now > maxScheduleTime
  let trig_max = { ..default_trigger(), max_schedule_time: 90L, }
  assert_false(ready(detail_of(trig_max, fresh_state(100L)), t100))
  assert_true(ready(detail_of(trig_max, fresh_state(90L)), 90L))
  // maxExecutionCount 上限
  let trig_runs = { ..default_trigger(), max_execution_count: 3L, }
  let st = { ..fresh_state(100L), run_count: 3L, }
  assert_false(ready(detail_of(trig_runs, st), t100))
  let st2 = { ..fresh_state(100L), run_count: 2L, }
  assert_true(ready(detail_of(trig_runs, st2), t100))
  // maxFailedCount 上限
  let trig_fails = { ..default_trigger(), max_failed_count: 1, }
  let stf = { ..fresh_state(100L), fail_count: 1L, }
  assert_false(ready(detail_of(trig_fails, stf), t100))
  // onceTask 已触发
  let sto = { ..fresh_state(100L), once_fired: true, }
  assert_false(ready(detail_of(default_trigger(), sto, once=true), t100))
  // pause 日历命中阻塞：monthly 排除月内 1 日（2026-01-01）
  let trig_pause = {
    ..default_trigger(),
    pause_calendars: [MonthlyCalendar([1])],
  }
  let jan1 = ep2(2026, 1, 1)
  assert_false(ready(detail_of(trig_pause, fresh_state(jan1)), jan1))
  assert_true(ready(detail_of(trig_pause, fresh_state(jan1)), jan1 + 86400L))
  // misfire 阈值：迟到超阈值丢弃（HandleMisfireTrigger）
  let trig_misfire = { ..default_trigger(), misfire_threshold: 10L, }
  assert_false(ready(detail_of(trig_misfire, fresh_state(100L)), 200L))
  assert_true(ready(detail_of(trig_misfire, fresh_state(100L)), 105L))
  // 无阈值时迟到仍就绪
  assert_true(ready(detail_of(default_trigger(), fresh_state(100L)), 200L))
}

///|
test "calendar excluded predicates" {
  let jan1 = ep2(2026, 1, 1)
  // monthly：排除月内 1 日
  assert_true(calendar_excluded(MonthlyCalendar([1, 15]), jan1))
  assert_false(calendar_excluded(MonthlyCalendar([2]), jan1))
  // weekly：2026-01-01 = 周四 = java dow 5
  assert_true(calendar_excluded(WeeklyCalendar([5]), jan1))
  assert_false(calendar_excluded(WeeklyCalendar([1]), jan1))
  // daily：[08:00, 09:00) 含 start 不含 end
  assert_true(
    calendar_excluded(DailyCalendar(8, 0, 9, 0), ep2(2026, 1, 1, hour=8)),
  )
  assert_true(
    calendar_excluded(
      DailyCalendar(8, 0, 9, 0),
      ep2(2026, 1, 1, hour=8, min=59),
    ),
  )
  assert_false(
    calendar_excluded(DailyCalendar(8, 0, 9, 0), ep2(2026, 1, 1, hour=9)),
  )
  // holiday / annual：(month, day) 排除
  assert_true(calendar_excluded(HolidayCalendar([(1, 1)]), jan1))
  assert_true(calendar_excluded(AnnualCalendar([(1, 1)]), jan1))
  // cron：表达式匹配即排除
  assert_true(calendar_excluded(CronCalendar("0 0 0 * * *"), ep2(2026, 1, 1)))
  assert_false(calendar_excluded(CronCalendar("0 0 1 * * *"), ep2(2026, 1, 1)))
}

///|
test "trigger loop projection — fires at next_fire, counters increment" {
  let clock : StubClock = { t: 100L, }
  let runner : StubRunner = { calls: [], ok: true, }
  let jobs = [detail_of(default_trigger(), fresh_state(100L))]
  let _ = run_trigger_loop(clock, runner, jobs)
  assert_eq(runner.calls, ["j1"])
  let st = jobs[0].state
  assert_eq(st.last_fire, 100L)
  assert_eq(st.run_count, 1L)
  assert_eq(st.fail_count, 0L)
  // cron 严格之后：下一触发 = 110
  assert_eq(st.next_fire, 110L)
  // 未到期 tick：无动作
  clock.t = 105L
  let _ = run_trigger_loop(clock, runner, jobs)
  assert_eq(runner.calls.length(), 1)
  // 到期 tick：再次触发
  clock.t = 110L
  let _ = run_trigger_loop(clock, runner, jobs)
  assert_eq(runner.calls.length(), 2)
  assert_eq(jobs[0].state.next_fire, 120L)
}

///|
test "trigger loop — onceTask stops after single fire" {
  let clock : StubClock = { t: ep2(2026, 1, 1), }
  let runner : StubRunner = { calls: [], ok: true, }
  let trig = { ..default_trigger(), min_schedule_time: ep2(2026, 1, 1), }
  let jobs = [detail_of(trig, fresh_state(ep2(2026, 1, 1)), once=true)]
  let _ = run_trigger_loop(clock, runner, jobs)
  assert_eq(runner.calls, ["j1"])
  assert_eq(jobs[0].state.once_fired, true)
  assert_eq(jobs[0].state.next_fire, 0L)
  // 后续 tick 不再运行
  clock.t = ep2(2026, 1, 2)
  let _ = run_trigger_loop(clock, runner, jobs)
  assert_eq(runner.calls.length(), 1)
}

///|
test "trigger loop — pause calendar blocks tick" {
  let clock : StubClock = { t: ep2(2026, 1, 1), }
  let runner : StubRunner = { calls: [], ok: true, }
  let trig = { ..default_trigger(), pause_calendars: [MonthlyCalendar([1])], }
  let jobs = [detail_of(trig, fresh_state(ep2(2026, 1, 1)))]
  let _ = run_trigger_loop(clock, runner, jobs)
  assert_eq(runner.calls.length(), 0)
  // 次日解禁
  clock.t = ep2(2026, 1, 2)
  let _ = run_trigger_loop(clock, runner, jobs)
  assert_eq(runner.calls.length(), 1)
}

///|
test "trigger loop — failure increments fail_count" {
  let clock : StubClock = { t: 100L, }
  let runner : StubRunner = { calls: [], ok: false, }
  let jobs = [detail_of(default_trigger(), fresh_state(100L))]
  let _ = run_trigger_loop(clock, runner, jobs)
  assert_eq(jobs[0].state.fail_count, 1L)
  assert_eq(jobs[0].state.run_count, 1L)
}

///|
test "trigger loop — cron year exhaustion propagates ECron" {
  let clock : StubClock = { t: ep2(2026, 1, 1), }
  let runner : StubRunner = { calls: [], ok: true, }
  let trig = { ..default_trigger(), cron_expr: Some("0 0 0 1 1 ? 2026"), }
  let jobs = [detail_of(trig, fresh_state(ep2(2026, 1, 1)))]
  expect_job_err(
    fn() raise JobError {
      ignore(run_trigger_loop(clock, runner, jobs) |> ignore)
    },
    "cron-exhausted",
  )
  // 运行已发生（错误在重算 next_fire 时抛出）
  assert_eq(runner.calls.length(), 1)
}

///|
test "error paths — ENoTrigger and next_fire_of faces" {
  // 无 cron、无周期、无 once 时刻
  let trig = { ..default_trigger(), cron_expr: None, min_schedule_time: 0L, }
  expect_job_err(
    fn() raise JobError { ignore(next_fire_of(spec_of(trig), 100L)) },
    "no-trigger",
  )
  // 周期面：after + repeat_interval
  let periodic = { ..default_trigger(), cron_expr: None, repeat_interval: 30L, }
  assert_eq(next_fire_of(spec_of(periodic), 100L), 130L)
  // once 无 cron：固定 minScheduleTime（OnceTrigger 常量面）
  let once_trig = {
    ..default_trigger(),
    cron_expr: None,
    min_schedule_time: 500L,
  }
  assert_eq(next_fire_of(spec_of(once_trig, once=true), 100L), 500L)
}
