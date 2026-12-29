/// INV-F1 fork/fork-n/parallel + 步骤包装面（WI3 闭裁决 (c) 切片 1；上游
/// 只读探针锚，path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-task/nop-task-core/src/main/java/io/nop/task/step/
///     AbstractForkTaskStep.java——varName/indexName/aggregator/
///     autoCancelUnfinished/stepJoinType；executeFork（分支 runtime 注入
///     var/index）；buildAggResult——**挂起传播**（任一已完成分支 SUSPEND
///     向上传播，聚合结果无意义）+ MultiStepResultBean 键为 String.valueOf
///     (index)（1..n），未完成分支补 ERR_TASK_CANCELLED 占位（plan 349
///     Phase 5）。
///     ForkTaskStep.java——producer 求值为分支集合；空集合 → 空 fork
///     no-op（promise=success(null)）；stateBean itemCount 为 resume 去重
///     标记（items 进程内持有，W-07 裁定 D——不持久化面）。
///     ForkNTaskStep.java——countExpr 运行期求值（stateBean 缓存）；count
///     > CFG_TASK_STEP_MAX_FORK_COUNT（默认 1000，TaskConfigs.java:42-44）
///     → ERR_TASK_STEP_CONFIG_INVALID（校验在 setStateBean 之前：拒绝即无
///     分支执行）；count<=0 → 空 fork no-op（对齐 ForkTaskStep 空集语义）。
///     ParallelTaskStep.java——子步骤同时执行；聚合键为 stepName（非
///     index）；未完成分支补 ERR_TASK_CANCELLED 占位（对齐 plan 349）。
///     AsyncJoinType.java（nop-commons）——anySuccess/anyFailure/
///     allComplete/allSuccess 四值闭集。
///     TimeoutTaskStepWrapper.java——timeout 经 scheduled executor 换入
///     cancellable 驱动内层步骤；结束后**恢复外层 cancel token**（plan 349
///     Phase 4 复位模式）；TaskConstants.java:111 TIMEOUT=EXPIRED 别名。
///     RateLimitTaskStepWrapper.java——key = keyExpr 求值（空→stepPath 兜
///     底）；tryAcquire(1, maxWait) 失败 → ERR_TASK_REQUEST_RATE_EXCEED_
///     LIMIT（携 key）。
///     ThrottleTaskStepWrapper.java——semaphore tryAcquire 失败 →
///     ERR_TASK_THROTTLE_TIMEOUT；held 键集检测（先获取后检测）：重入同
///     key 确定性硬失败，本层不登记 held、permit 成对归还（W-04/W-06：
///     全路径 release 不泄漏）。
///     TryTaskStepWrapper.java——catchAction/finallyAction；cancel 异常在
///     catchInternalException=false 时**不被 catch 吞掉**（rethrow）；
///     finally 全路径执行（同步面）。
///
/// 投影裁决：真实并发/调度线程/超时执行器/限流器/信号量 = 宿主——本投影
/// 以注入闭包承载（分支执行闭包、时钟、tryAcquire/release、held 键集），
/// 分支顺序化执行（闭裁决 (d)：并发属宿主）；聚合/join/守卫/成对释放语义
/// 为本文件纯逻辑面。

///|
/// INV-F1 join 语义闭集（AsyncJoinType.java 四值投影）。
#derive(Eq)
#derive(Debug)
pub(all) enum ForkJoinType {
  /// anySuccess：任一分支成功即可返回（未完成分支 = 取消占位）
  JoinAnySuccess
  /// anyFailure：任一分支失败即返回（未完成分支 = 取消占位）
  JoinAnyFailure
  /// allComplete：等待所有分支完成（无论成败，错误不抛）
  JoinAllComplete
  /// allSuccess：等待全部分支且全部成功，否则抛聚合异常
  JoinAllSuccess
}

///|
/// INV-F1 分支返回投影（TaskStepReturn 投影子集：done/suspend/error）；
/// BrRunning = 未完成（join 提前返回的分支在聚合前不可观测——超时包装
/// 面承载）。
#derive(Eq)
#derive(Debug)
pub(all) enum BranchReturn {
  BrDone
  BrSuspend
  BrErr(String)
  BrRunning
}

///|
/// INV-F1 单分支聚合条目（MultiStepResultBean 条目投影）：key 为 fork 的
/// String.valueOf(index)（"1"..n）或 parallel 的 stepName；done=false =
/// 未完成分支的 ERR_TASK_CANCELLED 占位（plan 349 Phase 5）。
#derive(Eq)
#derive(Debug)
pub(all) struct ForkBranchEntry {
  key : String
  done : Bool
  ok : Bool
  suspend : Bool
  err : String?
}

///|
/// INV-F1 聚合结果（MultiStepResultBean + 挂起传播投影）：suspended=true
/// 即任一已完成分支 SUSPEND——聚合结果无意义，向上传播挂起。
#derive(Eq)
#derive(Debug)
pub(all) struct ForkAggregate {
  suspended : Bool
  entries : Array[ForkBranchEntry]
}

///|
/// INV-F2 fork/包装错误面（上游错误码族投影：ERR_TASK_STEP_CONFIG_INVALID
/// / ERR_TASK_REQUEST_RATE_EXCEED_LIMIT / ERR_TASK_THROTTLE_TIMEOUT /
/// ERR_TASK_CANCELLED）。
#derive(Eq)
#derive(Debug)
pub(all) suberror ForkError {
  /// forkN count 超运行期上限（CFG_TASK_STEP_MAX_FORK_COUNT）
  EMaxForkCount(String)
  /// allSuccess 聚合发现失败分支
  EJoinFailed(String)
  /// 限流令牌获取失败（ERR_TASK_REQUEST_RATE_EXCEED_LIMIT，携 key）
  ERateExceeded(String)
  /// 节流信号量获取失败（ERR_TASK_THROTTLE_TIMEOUT，携 key）
  EThrottleTimeout(String)
  /// 同 key 重入硬失败（W-04 检测时点契约①）
  EThrottleReentry(String)
  /// 取消（ERR_TASK_CANCELLED 投影：超时/外层取消 token 触发）
  ECancelled(String)
  /// 普通步骤失败承载（TryTaskStepWrapper catch 面）
  EStepFailed(String)
}

///|
fn fork_err_msg(e : ForkError) -> String {
  match e {
    EMaxForkCount(m) => "max_fork(\{m})"
    EJoinFailed(m) => "join(\{m})"
    ERateExceeded(m) => "rate(\{m})"
    EThrottleTimeout(m) => "throttle_timeout(\{m})"
    EThrottleReentry(m) => "throttle_reentry(\{m})"
    ECancelled(m) => "cancelled(\{m})"
    EStepFailed(m) => "step(\{m})"
  }
}

///|
/// INV-F3 fork/parallel 聚合核心（AbstractForkTaskStep.buildAggResult +
/// AsyncHelper.waitAsync(join) 投影，分支顺序化——并发属宿主）：
/// - 逐分支注入闭包执行；闭包异常折为 BrErr 分支结果（上游 reject
///   promise 投影）；
/// - join 提前返回：anySuccess 首个 BrDone 即停 / anyFailure 首个
///   BrErr 即停——余下分支记 **未完成占位**（done=false，对齐 plan 349
///   Phase 5「补占位，聚合结果口径完整」）；
/// - 挂起传播：任一已完成分支 BrSuspend → aggregate.suspended=true
///   （buildAggResult 首段检测，聚合结果无意义）；
/// - allSuccess：存在 BrErr → EJoinFailed（「要求所有步骤都成功，否则
///   抛出异常」）；allComplete/anyFailure：错误只记账不抛。
pub fn fork_join_core(
  join : ForkJoinType,
  keys : Array[String],
  branch~ : (Int32, String) -> BranchReturn raise ForkError,
) -> ForkAggregate raise ForkError {
  let entries : Array[ForkBranchEntry] = []
  let mut suspended = false
  let mut stopped = false
  for i, key in keys {
    if stopped {
      entries.push({ key, done: false, ok: false, suspend: false, err: None, })
      continue
    }
    let ret = branch(i, key) catch { e => BrErr(fork_err_msg(e)) }
    let entry : ForkBranchEntry = match ret {
      BrDone => { key, done: true, ok: true, suspend: false, err: None, }
      BrSuspend => {
        suspended = true
        { key, done: true, ok: false, suspend: true, err: None, }
      }
      BrErr(m) => { key, done: true, ok: false, suspend: false, err: Some(m), }
      BrRunning => { key, done: false, ok: false, suspend: false, err: None, }
    }
    entries.push(entry)
    match (join, ret) {
      (JoinAnySuccess, BrDone) => stopped = true
      (JoinAnyFailure, BrErr(_)) => stopped = true
      _ => ()
    }
  }
  // allSuccess：全部分支须完成且成功（「否则抛出异常」）
  if join is JoinAllSuccess {
    for entry in entries {
      match entry.err {
        Some(m) => raise EJoinFailed("\{entry.key}:\{m}")
        None => ()
      }
      if !entry.done {
        raise EJoinFailed("\{entry.key}:cancelled")
      }
    }
  }
  { suspended, entries, }
}

///|
/// INV-F3 fork 聚合（ForkTaskStep/AbstractForkTaskStep 投影）：聚合键 =
/// String.valueOf(index+1)（MultiStepResultBean String.valueOf(index)，
/// 1 起计）。
pub fn fork_execute(
  join : ForkJoinType,
  branch_count : Int32,
  branch~ : (Int32) -> BranchReturn raise ForkError,
) -> ForkAggregate raise ForkError {
  let keys : Array[String] = []
  for i in 0..<branch_count {
    keys.push((i + 1).to_string())
  }
  fork_join_core(join, keys, branch=fn(
    i : Int32,
    _key : String,
  ) raise ForkError {
    branch(i)
  })
}

///|
/// INV-F3 parallel 聚合（ParallelTaskStep 投影）：聚合键 = 子步骤名
/// （非 index；result.getStepName()==null 时回退 stepName 投影）。
pub fn parallel_execute(
  join : ForkJoinType,
  step_names : Array[String],
  step~ : (Int32, String) -> BranchReturn raise ForkError,
) -> ForkAggregate raise ForkError {
  fork_join_core(join, step_names, branch=fn(
    i : Int32,
    name : String,
  ) raise ForkError {
    step(i, name)
  })
}

///|
/// INV-F4 forkN count 守卫（ForkNTaskStep.execute 投影）：count 为运行期
/// 表达式，超上界（CFG_TASK_STEP_MAX_FORK_COUNT 默认 1000）显式拒绝
/// EMaxForkCount——校验先于分支执行/状态写入（拒绝即无分支执行、无状态
/// 残留）；count<=0 维持空 fork no-op 语义不拒绝。
pub fn fork_n_count(
  count : Int32,
  max_fork_count~ : Int32 = 1000,
) -> Int32 raise ForkError {
  if count > max_fork_count {
    raise EMaxForkCount(
      "fork count is a runtime expression; \{count} exceeds nop.task.step.max-fork-count=\{max_fork_count}",
    )
  }
  count
}

///|
/// INV-F5 超时步骤包装（TimeoutTaskStepWrapper 投影）：换入 cancellable
/// ——内层步骤经注入闭包取得 `expired()` 探测闭包（deadline = start +
/// timeout_ms）；内层未完成（BrRunning，deadline 触发被中断）→ 取消终
/// 途 ECancelled（ERR_TASK_CANCELLED 投影；任务级 TIMEOUT=EXPIRED 别名，
/// TaskConstants.java:111——不另立状态）；完成后恢复外层 cancel token =
/// 投影无操作（plan 349 Phase 4 复位模式，注释承载）。
pub fn timeout_wrap(
  timeout_ms : Int64,
  now_ms~ : () -> Int64,
  body~ : (() -> Bool) -> BranchReturn,
) -> BranchReturn raise ForkError {
  let start = now_ms()
  let deadline = start + timeout_ms
  let expired = fn() -> Bool { now_ms() > deadline }
  match body(expired) {
    BrRunning =>
      // 超时中断：cancel token 触发，分支未完成 → 取消占位终途
      raise ECancelled("timeout \{timeout_ms}ms exceeded")
    ret => {
      // 恢复外层 cancel token（复位模式）——投影无操作
      let _ = start
      ret
    }
  }
}

///|
/// INV-F5 限流步骤包装（RateLimitTaskStepWrapper 投影）：key = keyExpr
/// 求值（空/缺 → stepPath 兜底，getKey 投影）；tryAcquire(1, maxWait)
/// 失败 → ERateExceeded(key)；成功 → checkNotCancelled（宿主投影省略）
/// 后执行内层。
pub fn rate_limit_wrap(
  key_expr_key : String?,
  step_path : String,
  max_wait : Int32,
  try_acquire~ : (String, Int32) -> Bool,
  body~ : () -> BranchReturn,
) -> BranchReturn raise ForkError {
  let key = match key_expr_key {
    Some(k) => if k.is_empty() { step_path } else { k }
    None => step_path
  }
  if try_acquire(key, max_wait) {
    body()
  } else {
    raise ERateExceeded(key)
  }
}

///|
/// INV-F6 节流步骤包装（ThrottleTaskStepWrapper 投影，W-04/W-06 成对归还
/// 契约）：①semaphore tryAcquire(1, maxWait) 失败 → EThrottleTimeout
/// （permit 未获取，无释放）；②先获取后检测：held 键集命中同 key → 重入
/// 确定性硬失败 EThrottleReentry——本层未登记 held 键（外层注册保持不
/// 动），permit 成对归还；③成功登记 held → 执行内层 → 移除 held 与归还
/// permit 同点成对（成员资格严格镜像 permit 持有权）；④异常路径（含内
/// 层失败）同样成对归还，不泄漏（catch 收宽投影）。
pub fn throttle_wrap(
  key_expr_key : String?,
  step_path : String,
  max_concurrency : Int32,
  held_keys : Set[String],
  try_acquire~ : (String, Int32) -> Bool,
  release~ : (String) -> Unit,
  body~ : () -> BranchReturn raise ForkError,
) -> BranchReturn raise ForkError {
  let key = match key_expr_key {
    Some(k) => if k.is_empty() { step_path } else { k }
    None => step_path
  }
  if !try_acquire(key, max_concurrency) {
    raise EThrottleTimeout(key)
  }
  if held_keys.contains(key) {
    // 重入：本层未登记 held（acquire 在注册前抛出），permit 成对归还
    release(key)
    raise EThrottleReentry(key)
  }
  held_keys.insert(key)
  errdefer {
    // 全路径成对归还（W-06：Error 同样走归还，不泄漏 permit）
    held_keys.remove(key)
    release(key)
  }
  let out = body()
  // 移除点与 release 同点成对（检测时点契约②）
  held_keys.remove(key)
  release(key)
  out
}

///|
/// INV-F7 try 步骤包装（TryTaskStepWrapper 投影，同步面）：
/// - 内层成功 → 原样返回；finally 执行；
/// - 内层失败：catchInternalException=false 时**取消不被 catch 吞掉**
///   （isCancelledException → rethrow）；有 catchAction → 以错误驱动
///   catch（返回其结果）；无 catchAction → rethrow；
/// - finally 全路径执行（含 rethrow 路径，runStepCleanups + finallyAction
///   投影）。
pub fn try_wrap(
  body~ : () -> BranchReturn raise ForkError,
  catch_action~ : (ForkError) -> BranchReturn raise ForkError = fn(
    e : ForkError,
  ) raise ForkError {
    raise e
  },
  has_catch~ : Bool = true,
  finally_action~ : (ForkError?) -> Unit = fn(_ : ForkError?) { () },
  catch_internal_exception~ : Bool = false,
) -> BranchReturn raise ForkError {
  let wrapped : Result[BranchReturn, ForkError] = (fn() raise ForkError {
    Ok(body())
  })() catch {
    e => Err(e)
  }
  let out : Result[BranchReturn, ForkError] = match wrapped {
    Ok(v) => Ok(v)
    Err(e) =>
      if !catch_internal_exception && e is ECancelled(_) {
        // 取消不被 catch 吞掉（isCancelledException rethrow 投影）
        Err(e)
      } else if has_catch {
        (fn() raise ForkError { Ok(catch_action(e)) })() catch {
          e2 => Err(e2)
        }
      } else {
        Err(e)
      }
  }
  // finally 携带内层原始错误（err != null → finallyAction(err) 投影），
  // catch 已处理的路径同样传原始错误。
  let body_err : ForkError? = match wrapped {
    Err(e) => Some(e)
    Ok(_) => None
  }
  match out {
    Ok(v) => {
      finally_action(body_err)
      v
    }
    Err(e) => {
      finally_action(body_err)
      raise e
    }
  }
}
