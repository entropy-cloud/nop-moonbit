/// INV-J2 任务模型闭面 + 触发就绪谓词 + 注入 Clock/JobRunner 触发循环
/// 投影（上游只读探针锚，path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-job/nop-job-api/src/main/java/io/nop/job/api/spec/
///     JobSpec.java:16-40（jobName/jobVersion/jobGroup/displayName/
///       description/jobInvoker/jobParams/triggerSpec/onceTask——闭裁决 (c)）
///     TriggerSpec.java（cronExpr/repeatInterval/repeatFixedDelay/
///       maxExecutionCount/minScheduleTime/maxScheduleTime/
///       misfireThreshold/useDefaultCalendar/maxFailedCount/
///       pauseCalendars/repeatAnchorEvery/repeatAnchorUnit/
///       repeatAnchorDate——闭裁决 (c)）
///     CalendarSpec.java:23-30（@JsonSubTypes 六种：annual/monthly/
///       weekly/daily/holiday/cron；annual=yearDays+excludes MonthDay、
///       monthly=excludes int[]、weekly=excludes int[]、daily=start/end
///       LocalTime、holiday=excludes MonthDay、cron=expr）
///   api/JobDetail.java（jobSpec + instanceState = 运行实例面，闭裁决 (c)）
///   nop-job-core/.../trigger/（触发就绪谓词族——**上游无 job→job 依赖
///     DAG**，260 java 文件无 dependsOn/依赖边字段，闭裁决 (d)）：
///     HandleMisfireTrigger.java:41-64——超过 misfireThreshold 的迟到
///       一次性任务丢弃（return −1）而非补跑； startTime 回退至
///       afterTime−misfireThreshold 重算
///     PauseCalendarTrigger.java:33-52——触发时刻不在日历内则推进
///       calendar.getNextIncludedTime 后重算（MAX_TRY_COUNT=10000 上限）
///     LimitCountTrigger.java / LimitTimeTrigger.java——maxExecutionCount/
///       maxFailedCount 上限与 min/maxScheduleTime 窗口
///     OnceTrigger.java——单发触发面（onceTask）
///     CronTrigger.java / PeriodicTrigger.java / AnchorRepeatTrigger.java
///       ——cron/周期/锚定周期触发计算
///   nop-cluster/nop-cluster-core/.../elector/AbstractPollingLeaderElector
///     ——选主落 nop-cluster 宿主边界，非 nop-job 内（闭裁决 (e)）
///
/// 投影裁决：触发循环 = 注入 Clock/JobRunner traits 的纯投影（无 job→job
/// 排序——任何 job→job 依赖序均为 registered deviation，闭裁决 (d)）；
/// 调度线程/本地执行/集群协调/持久化/治理 = 宿主/排除（闭裁决 (e)/(g)）；
/// nop-ioc 零 import（零容器注入点，registered deviation，闭裁决 (f)）。

///|
/// cron 包错误透传面（ECron 包裹 CronError）+ 无触发面配置。
#derive(Eq)
#derive(Debug)
pub(all) suberror JobError {
  /// cron 解析/求值错误透传（年份穷尽/日面溢出等）
  ECron(@cron.CronError)
  /// 无 cronExpr 且 repeat_interval≤0 且无 once 调度时刻
  ENoTrigger(String)
}

///|
/// 日历闭面（CalendarSpec.java 六种 @JsonSubTypes 投影，闭裁决 (c)）。
/// Annual 的 yearDays（Map<String,String> 日期名）折并入 excludes
/// (month,day) 列表（纯数据面键匹配，无反序列化面）。
#derive(Eq)
#derive(Debug)
pub(all) enum CalendarSpec {
  /// annual：排除 (month 1..12, day)
  AnnualCalendar(Array[(Int32, Int32)])
  /// monthly：排除月内日 1..31
  MonthlyCalendar(Array[Int32])
  /// weekly：排除周内日 1=SUN..7=SAT（java.util.Calendar 口径）
  WeeklyCalendar(Array[Int32])
  /// daily：[start_h, start_m, end_h, end_m)——含 start 不含 end
  DailyCalendar(Int32, Int32, Int32, Int32)
  /// holiday：排除 (month, day)
  HolidayCalendar(Array[(Int32, Int32)])
  /// cron：表达式匹配时刻即排除（CronCalendar.isTimeIncluded 投影）
  CronCalendar(String)
}

///|
/// 触发面闭面（TriggerSpec.java 字段集逐字投影，闭裁决 (c)）。
#derive(Eq)
#derive(Debug)
pub(all) struct TriggerSpec {
  /// 非空 = cron 触发（优先于周期面）
  cron_expr : String?
  /// 周期间隔秒（PeriodicTrigger）
  repeat_interval : Int64
  /// fixedDelay（上一执行完成后计时）vs rate 投影旗标
  repeat_fixed_delay : Bool
  /// maxExecutionCount（LimitCountTrigger）
  max_execution_count : Int64
  /// 调度窗口下界（epoch 秒；0=不限）
  min_schedule_time : Int64
  /// 调度窗口上界（epoch 秒；0=不限）
  max_schedule_time : Int64
  /// 迟到丢弃阈值秒（HandleMisfireTrigger；0=不限）
  misfire_threshold : Int64
  use_default_calendar : Bool
  /// maxFailedCount（LimitCountTrigger 失败上限）
  max_failed_count : Int32
  /// 暂停日历（PauseCalendarTrigger）
  pause_calendars : Array[CalendarSpec]
  repeat_anchor_every : Int32
  repeat_anchor_unit : String
  repeat_anchor_date : String
}

///|
/// 任务定义闭面（JobSpec.java 字段集逐字投影，闭裁决 (c)）。
#derive(Eq)
#derive(Debug)
pub(all) struct JobSpec {
  job_name : String
  job_version : Int64
  job_group : String
  display_name : String
  description : String
  /// 对应宿主容器注册的 invoker 名（BeanContainer 面 = 宿主边界）
  job_invoker : String
  job_params : Map[String, String]
  trigger_spec : TriggerSpec
  /// 执行完毕后自动删除（OnceTrigger 单发面）
  once_task : Bool
}

///|
/// 运行实例状态（api/JobDetail.instanceState 投影）。
#derive(Eq)
#derive(Debug)
pub(all) struct JobState {
  /// 上次触发时刻（0=从未触发）
  last_fire : Int64
  /// 下一调度时刻（0=无调度/已完成）
  next_fire : Int64
  run_count : Int64
  fail_count : Int64
  /// onceTask 已触发
  once_fired : Bool
}

///|
/// JobDetail = spec + instance state（闭裁决 (c)）。state 可变：触发
/// 循环原地推进计数器。
#derive(Eq)
#derive(Debug)
pub(all) struct JobDetail {
  spec : JobSpec
  mut state : JobState
}

///|
/// 触发就绪判定（触发就绪谓词集投影，闭裁决 (d)——上游「依赖」闭面）。
/// 全部谓词为纯函数：窗口（min/maxScheduleTime）、计数上限
/// （maxExecutionCount/maxFailedCount）、onceTask 已触发、pause 日历
/// 排除当前时刻、到期（next_fire≤now）且未超 misfire 阈值。
pub fn ready(
  detail : JobDetail,
  now : Int64,
  tz_offset_min~ : Int32 = 0,
) -> Bool raise JobError {
  let ts = detail.spec.trigger_spec
  let st = detail.state
  // OnceTrigger：已触发即不再就绪
  if detail.spec.once_task && st.once_fired {
    return false
  }
  // LimitTimeTrigger：调度窗口
  if ts.min_schedule_time > 0 && now < ts.min_schedule_time {
    return false
  }
  if ts.max_schedule_time > 0 && now > ts.max_schedule_time {
    return false
  }
  // LimitCountTrigger：执行/失败上限
  if ts.max_execution_count > 0 && st.run_count >= ts.max_execution_count {
    return false
  }
  if ts.max_failed_count > 0 && st.fail_count >= ts.max_failed_count.to_int64() {
    return false
  }
  // PauseCalendarTrigger：暂停日历命中即阻塞（日历排除当前时刻）
  for cal in ts.pause_calendars {
    if calendar_excluded(cal, now, tz_offset_min~) {
      return false
    }
  }
  // 到期判定 + misfire 阈值（HandleMisfireTrigger：超阈值迟到丢弃）
  let nf = st.next_fire
  if nf <= 0 {
    return false
  }
  if now < nf {
    return false
  }
  if ts.misfire_threshold > 0 && now - nf > ts.misfire_threshold {
    return false
  }
  true
}

///|
/// 日历排除判定（ICalendar.isTimeIncluded 取反投影）。
pub fn calendar_excluded(
  spec : CalendarSpec,
  epoch : Int64,
  tz_offset_min~ : Int32 = 0,
) -> Bool raise JobError {
  let dt = @cron.to_local_time(epoch, tz_offset_min~)
  match spec {
    AnnualCalendar(excludes) => contains_monthday(excludes, dt.month, dt.day)
    HolidayCalendar(excludes) => contains_monthday(excludes, dt.month, dt.day)
    MonthlyCalendar(excludes) => contains_int(excludes, dt.day)
    // WeeklyCalendar 存 java 口径 1=SUN..7=SAT
    WeeklyCalendar(excludes) => contains_int(excludes, dt.dow + 1)
    DailyCalendar(sh, sm, eh, em) => {
      let tod = dt.hour * 3600 + dt.minute * 60 + dt.second
      let start = sh * 3600 + sm * 60
      let end = eh * 3600 + em * 60
      tod >= start && tod < end
    }
    CronCalendar(expr_src) => {
      let expr = wrap_cron(expr_src)
      @cron.matches(expr, epoch, tz_offset_min~)
    }
  }
}

///|
/// 下一调度时刻计算投影：cron → cron::next_fire（严格之后/整秒）；
/// 周期 → after + repeat_interval（PeriodicTrigger rate 投影；
/// repeat_fixed_delay 的「执行完成后计时」差异在触发循环以 last_fire
/// 锚定，纯投影内等价）；once 无 cron → 固定 minScheduleTime
/// （OnceTrigger 常量面）；无可触发面 → ENoTrigger。
pub fn next_fire_of(
  spec : JobSpec,
  after : Int64,
  tz_offset_min~ : Int32 = 0,
) -> Int64 raise JobError {
  let ts = spec.trigger_spec
  match ts.cron_expr {
    Some(src) => {
      let expr = wrap_cron(src)
      @cron.next_fire(expr, after, tz_offset_min~) catch {
        e => raise JobError::ECron(e)
      }
    }
    None =>
      if ts.repeat_interval > 0 {
        after + ts.repeat_interval
      } else if ts.min_schedule_time > 0 {
        // OnceTrigger：固定单发时刻（ready 的 once_fired 守卫单发语义）
        ts.min_schedule_time
      } else {
        raise JobError::ENoTrigger(
          "no cronExpr and no repeatInterval and no minScheduleTime for \{spec.job_name}",
        )
      }
  }
}

///|
/// 触发循环投影（注入 Clock+JobRunner traits）：单 tick 内遍历任务，
/// 就绪谓词通过即运行 runner、推进计数器并重算 next_fire（onceTask
/// 触发后停摆 next_fire=0 + once_fired）。**无 job→job 排序**——遍历
/// 顺序为入参声明序，非上游依赖语义（闭裁决 (d)）。cron 求值错误
/// （含年份穷尽）经 ECron 透传。
pub fn run_trigger_loop(
  clock : &Clock,
  runner : &JobRunner,
  jobs : Array[JobDetail],
  tz_offset_min~ : Int32 = 0,
) -> Array[JobDetail] raise JobError {
  let now = clock.now()
  for i, detail in jobs {
    if ready(detail, now, tz_offset_min~) {
      let ok = runner.run_job(detail.spec)
      let st = detail.state
      let nf = if detail.spec.once_task {
        0L
      } else {
        next_fire_of(detail.spec, now, tz_offset_min~)
      }
      detail.state = {
        last_fire: now,
        next_fire: nf,
        run_count: st.run_count + 1L,
        fail_count: if ok {
          st.fail_count
        } else {
          st.fail_count + 1L
        },
        once_fired: st.once_fired || detail.spec.once_task,
      }
    } else {
      let _ = i
    }
  }
  jobs
}

///|
/// 注入时钟 trait（宿主 wall clock 边界投影）。
pub(open) trait Clock {
  fn now(Self) -> Int64
}

///|
/// 注入任务运行器 trait（宿主执行面边界投影；返回 true=成功）。
pub(open) trait JobRunner {
  fn run_job(Self, spec : JobSpec) -> Bool
}

///|
fn wrap_cron(src : String) -> @cron.CronExpr raise JobError {
  @cron.parse_cron(src) catch {
    e => raise JobError::ECron(e)
  }
}

///|
fn contains_monthday(
  list : Array[(Int32, Int32)],
  month : Int32,
  day : Int32,
) -> Bool {
  for p in list {
    if p.0 == month && p.1 == day {
      return true
    }
  }
  false
}

///|
fn contains_int(list : Array[Int32], v : Int32) -> Bool {
  for x in list {
    if x == v {
      return true
    }
  }
  false
}
