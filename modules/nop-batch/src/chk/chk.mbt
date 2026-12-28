/// INV-C1~C6 chunk 循环 / checkpoint 状态机 / 断点续传投影（上游只读探针锚，
/// path@commit 全形钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
///   nop-batch/nop-batch-dao/src/main/java/io/nop/batch/dao/
///     _NopBatchDaoConstants.java：状态闭集 int 常量梯 **CREATED=0
///     RUNNING=10 SUSPENDED=20 COMPLETED=30 FAILED=40 CANCELLED=50
///     KILLED=60**（INV-C1）
///   nop-batch-core/src/main/java/io/nop/batch/core/
///     processor/BatchChunkProcessor.java（104 行）：
///     :42-67 process——adjustBatchSize（jitterRatio 随机抖动）→
///       loader.load(batchSize, ctx) → **空集返回 STOP、非空调
///       consumer.consume 后 CONTINUE**（INV-C2 循环形状）
///     :94-103 adjustBatchSize——batchSize≤0 钳位 1（一次性 warn）
///     :69-92 loadItems + fireLoadBegin/End + metrics
///   impl/BatchTask.java：
///     :404-466 processChunk——fireChunkBegin → process → incCount
///       （completeItemCount += completedItemCount − historyItemCount
///       :468-472）→ **stateStore.saveTaskState(false,null) 每 chunk
///       checkpoint**（:438-440）→ chunkContext.complete/fireChunkEnd；
///       失败路径补 incCount + saveTaskState(false,e)（:456-459）+
///       **rethrow 退出循环（fail-fast）**
///   consumer/SkipConsumeHelper.java :17-45——skip=
///       BatchSkipPolicy.shouldSkip(e, skipItemCount, ctx) 命中则
///       incSkipItemCount（INV-C2 skip 面）
///   AbstractRetryBatchConsumer/RetryOneByOne/RetryAll——快照重放，
///       retryItemCount 计数（INV-C2 retry 面）
///   store/DaoBatchStateStore.java：
///     :360-376 getTaskStatus——err==null→COMPLETED；BatchCancelException
///       按 cancelReason suspend→SUSPENDED / skip→CANCELLED / 缺省→
///       KILLED；其余 err→FAILED（INV-C3 派生）
///     :133-194 startExistingTask——KILLED 拒启（allowRestartIfKilled
///       旁路）；COMPLETED 拒启除非 allowStartIfComplete；RUNNING+活
///       租约（isLiveLease :226-231 restartTime>staleCutoff）拒双实例
///       （INV-C4 门）
///     :221-257 tryMarkTaskRunning——条件 UPDATE rowsAffected==1 单飞
///     :300-358 saveTaskState——条件 UPDATE WHERE sid AND execCount
///       （僵尸写者 rowsAffected=0 丢弃，:349-356）；每次刷新
///       restartTime 续租（:337）
///     :386 newTask——completedIndex 初始 **−1**
///   core/IBatchStateStore.java（17 行）——注入面仅两方法
///       loadTaskState / saveTaskState（INV-C5）
///     恢复语义（闭裁决 (d)）：loadTaskState0 重载行回填计数 +
///       recoverMode=true；loader 从 completedIndex 续读；压实只越过
///       成功 chunk（失败 chunk 不前推 completedIndex，at-least-once）；
///       completedIndex>0 时输出截断/重建（INV-C6）
/// INV-C1~C6 chk 包测试：状态梯 7 值码序 + 派生矩阵、门矩阵（KILLED/
/// live-lease/allowStartIfComplete/allowRestartIfKilled）、chunk 循环
/// happy path（每 chunk checkpoint 断言 store 调用数）、skip/retry 计数、
/// 断点恢复续读 + at-least-once（失败 chunk 不前推 completed_index）、
/// 僵尸写丢弃（条件 save 返回 false）、batchSize 钳位。

///|
/// checkpoint 状态闭集：int 常量梯（_NopBatchDaoConstants.java，
/// 非 enum 类的上游 int 常量 → MoonBit 类型化枚举投影）。

///|
#derive(Eq, Debug)
pub(all) enum BatchState {
  Created
  Running
  Suspended
  Completed
  Failed
  Cancelled
  Killed
}

///|
/// 梯值（上游 CREATED=0/RUNNING=10/SUSPENDED=20/COMPLETED=30/FAILED=40/
/// CANCELLED=50/KILLED=60）。
pub fn state_code(s : BatchState) -> Int32 {
  match s {
    Created => 0
    Running => 10
    Suspended => 20
    Completed => 30
    Failed => 40
    Cancelled => 50
    Killed => 60
  }
}

///|
/// 梯值严格反查：仅接受闭集码（0/10/20/30/40/50/60），其余 None。
pub fn state_from_code(code : Int32) -> BatchState? {
  match code {
    0 => Some(Created)
    10 => Some(Running)
    20 => Some(Suspended)
    30 => Some(Completed)
    40 => Some(Failed)
    50 => Some(Cancelled)
    60 => Some(Killed)
    _ => None
  }
}

///|
/// 任务错误面：getTaskStatus（DaoBatchStateStore.java:360-376）的输入投影
/// ——无错 / 普通失败 / 取消（携 cancelReason；上游 suspend/skip 语义串）。
pub(all) enum TaskError {
  ENone
  EFail(String)
  ECancel(String?)
}

///|
/// 终态派生（INV-C3）：err==null→COMPLETED；取消按 cancelReason——
/// suspend→SUSPENDED、skip→CANCELLED、缺省→KILLED；其余→FAILED。
pub fn derive_status(e : TaskError) -> BatchState {
  match e {
    ENone => Completed
    EFail(_) => Failed
    ECancel(reason) =>
      match reason {
        Some("suspend") => Suspended
        Some("skip") => Cancelled
        _ => Killed
      }
  }
}

///|
/// 活租约谓词（isLiveLease，DaoBatchStateStore.java:226-231 投影）：
/// now − restartTime < staleCutoff 视为另一 worker 活租约。
pub fn is_live_lease(
  restart_time : Int32,
  now : Int32,
  stale_cutoff~ : Int32 = 120_000,
) -> Bool {
  now - restart_time < stale_cutoff
}

///|
/// 持久化行形状（NopBatchTask 行投影，INV-C5）：completedIndex 初始 −1、
/// complete/skip/process/write/retry/loadRetry/loadSkip 七计数、execCount
/// fencing token、workerId、租约活旗、恢复模式旗。
pub(all) struct TaskState {
  sid : String
  completed_index : Int32
  complete_item_count : Int32
  skip_item_count : Int32
  process_item_count : Int32
  write_item_count : Int32
  retry_item_count : Int32
  load_retry_count : Int32
  load_skip_count : Int32
  exec_count : Int32
  worker_id : String
  status : BatchState
  lease_live : Bool
  recover_mode : Bool
}

///|
/// 新建行（newTask，DaoBatchStateStore.java:386 投影）：completedIndex
/// 初始 −1、计数清零、CREATED、execCount 从 0 起。
pub fn TaskState::new(
  sid~ : String = "task",
  worker_id~ : String = "worker-1",
) -> TaskState {
  {
    sid,
    completed_index: -1,
    complete_item_count: 0,
    skip_item_count: 0,
    process_item_count: 0,
    write_item_count: 0,
    retry_item_count: 0,
    load_retry_count: 0,
    load_skip_count: 0,
    exec_count: 0,
    worker_id,
    status: Created,
    lease_live: false,
    recover_mode: false,
  }
}

///|
/// 启动闸错误面（startExistingTask，DaoBatchStateStore.java:133-194）。
pub(all) suberror GateError {
  EKilledRestartForbidden(String)
  EAlreadyCompleted(String)
  ELiveLease(String)
}

///|
/// 启动闸（INV-C4）：KILLED 拒启（allowRestartIfKilled 旁路）→ COMPLETED
/// 拒启除非 allowStartIfComplete → RUNNING+另一 worker 活租约拒双实例。
pub fn start_gate(
  st : TaskState,
  allow_restart_if_killed~ : Bool = false,
  allow_start_if_complete~ : Bool = false,
  other_worker_lease_live~ : Bool = false,
) -> Unit raise GateError {
  if st.status == Killed && !allow_restart_if_killed {
    raise EKilledRestartForbidden(
      "killed task cannot restart (startExistingTask)",
    )
  }
  if st.status == Completed && !allow_start_if_complete {
    raise EAlreadyCompleted(
      "completed task cannot restart unless allowStartIfComplete",
    )
  }
  if st.status == Running && other_worker_lease_live {
    raise ELiveLease("running task held by live lease of another worker")
  }
}

///|
/// 注入状态存储面（IBatchStateStore.java 17 行投影，INV-C5）：仅两方法。
/// save = 条件写（execCount fencing）：持久行 execCount == 携带 execCount
/// −1 才接受（单飞推进一格）；僵尸写（陈旧 token）→ false 丢弃。
pub(open) trait BatchStateStore {
  fn load_task_state(Self, sid~ : String) -> TaskState?
  fn save_task_state(Self, row : TaskState) -> Bool
}

///|
/// 内存状态存储（IBatchStateStore 的可降级内存实现，闭裁决 (d)——
/// 持久化 DB 适配属宿主）：按 sid 保存单行；save 条件于 execCount 相邻
/// 单调（== stored+1），僵尸写返回 false。
pub(all) struct InMemoryStateStore {
  rows : Map[String, TaskState]
  mut save_calls : Int32
  mut load_calls : Int32
}

///|
pub fn InMemoryStateStore::new() -> InMemoryStateStore {
  { rows: Map([]), save_calls: 0, load_calls: 0, }
}

///|
pub impl BatchStateStore for InMemoryStateStore with fn load_task_state(
  self,
  sid~ : String,
) -> TaskState? {
  self.load_calls += 1
  self.rows.get(sid)
}

///|
pub impl BatchStateStore for InMemoryStateStore with fn save_task_state(
  self,
  row : TaskState,
) -> Bool {
  self.save_calls += 1
  match self.rows.get(row.sid) {
    None => {
      self.rows.set(row.sid, row)
      true
    }
    Some(cur) =>
      // 条件 UPDATE WHERE sid AND execCount（saveTaskState :349-356）：
      // 僵尸 token（≠ stored+1）→ rowsAffected=0 → false
      if row.exec_count == cur.exec_count + 1 {
        self.rows.set(row.sid, row)
        true
      } else {
        false
      }
  }
}

///|
/// chunk 循环错误面（BatchTask.processChunk 失败路径投影）。
pub(all) suberror BatchChkError {
  /// record 级重试信号（RetryOneByOne 消费者重投影）；重试耗尽 → fail-fast
  ERetrySignal(String)
  /// record/chunk 级失败——fail-fast：checkpoint 落 FAILED 后重抛
  ERecordFailed(String)
  /// 条件 save 返回 false——丢失单飞（execCount fencing 竞争）
  ELostFencing(String)
}

///|
/// batchSize 调整（adjustBatchSize，BatchChunkProcessor.java:94-103）：
/// 注入 jitter（上游 jitterRatio 随机抖动的纯投影）后 ≤0 钳位 1。
pub fn adjust_batch_size(
  requested : Int32,
  jitter~ : (Int32) -> Int32 = fn(x) { x },
) -> Int32 {
  let adj = jitter(requested)
  if adj <= 0 {
    1
  } else {
    adj
  }
}

///|
/// 单次消费尝试：None=成功 / Some=失败信号（含 retry 信号）。
fn[Item] attempt(
  consume : (Item) -> Unit raise BatchChkError,
  item : Item,
) -> BatchChkError? {
  consume(item) catch {
    e => return Some(e)
  }
  None
}

///|
/// 每 chunk checkpoint（BatchTask.processChunk :438-440 投影）：execCount
/// fencing 推进一格后条件保存；条件写失败 → 丢单飞（ELostFencing）。
fn checkpoint(
  st : TaskState,
  store : &BatchStateStore,
) -> TaskState raise BatchChkError {
  let bumped = { ..st, exec_count: st.exec_count + 1, lease_live: true, }
  if BatchStateStore::save_task_state(store, bumped) {
    bumped
  } else {
    raise ELostFencing(
      "conditional update lost single-flight (execCount fencing)",
    )
  }
}

///|
/// chunk 循环投影（BatchChunkProcessor.process :42-67 循环形状 +
/// BatchTask.processChunk :404-466 每 chunk 编排，INV-C2）：
/// reader(from_index) 返回下一 chunk（空 = STOP）；每 chunk 完成 →
/// incCount（process/write/complete 计数）→ completed_index 前推 →
/// checkpoint（execCount 推进 + 条件保存）；record 级 should_skip 命中 →
/// skip 计数（不进 complete）；ERetrySignal → retry 计数 + 一次重试
/// （RetryOneByOne 投影）；任何失败 → 状态落 FAILED + checkpoint（失败
/// chunk **不前推 completed_index**，at-least-once）+ fail-fast 重抛。
pub fn[Item] chunk_loop(
  state : TaskState,
  store : &BatchStateStore,
  reader~ : (Int32) -> Array[Item] raise BatchChkError,
  consume~ : (Item) -> Unit raise BatchChkError,
  process~ : (Item) -> Item raise BatchChkError = fn(x : Item) { x },
  should_skip~ : (Item) -> Bool = fn(_ : Item) { false },
  max_chunks~ : Int32 = 1_000_000,
) -> TaskState raise BatchChkError {
  let mut st = { ..state, status: Running, lease_live: true, }
  let mut chunk_index = st.completed_index + 1
  let mut ran = 0
  while ran < max_chunks {
    let items = reader(chunk_index)
    if items.is_empty() {
      // 空集 → STOP → 任务终态 COMPLETED（err==null 派生）
      st = { ..st, status: derive_status(ENone), lease_live: false, }
      return checkpoint(st, store)
    }
    let mut failed : BatchChkError? = None
    for item in items {
      if should_skip(item) {
        st = { ..st, skip_item_count: st.skip_item_count + 1, }
        continue
      }
      let out = process(item) catch {
        e => {
          failed = Some(e)
          item
        }
      }
      if failed is Some(_) {
        break
      }
      st = { ..st, process_item_count: st.process_item_count + 1, }
      match attempt(consume, out) {
        None => ()
        Some(ERetrySignal(_)) => {
          // retry 计数 + 一次重试（RetryOneByOne 投影）
          st = { ..st, retry_item_count: st.retry_item_count + 1, }
          match attempt(consume, out) {
            None => ()
            Some(e) => failed = Some(e)
          }
        }
        Some(e) => failed = Some(e)
      }
      if failed is Some(_) {
        break
      }
      st = {
        ..st,
        write_item_count: st.write_item_count + 1,
        complete_item_count: st.complete_item_count + 1,
      }
    }
    match failed {
      Some(e) => {
        // fail-fast：失败 chunk 不前推 completed_index（at-least-once）
        // 重试耗尽的重试信号同样落 FAILED
        let fail : TaskError = match e {
          ERetrySignal(msg) => EFail(msg)
          ERecordFailed(msg) => EFail(msg)
          ELostFencing(_) => EFail("chunk failed")
        }
        st = { ..st, status: derive_status(fail), lease_live: false, }
        st = checkpoint(st, store)
        raise e
      }
      None => {
        // chunk 完成：incCount + completed_index 前推 + 每 chunk checkpoint
        st = { ..st, completed_index: chunk_index, }
        st = checkpoint(st, store)
      }
    }
    chunk_index += 1
    ran += 1
  }
  st
}

///|
/// 断点恢复投影（loadTaskState0，闭裁决 (d)，INV-C6）：重载持久行 →
/// 计数原样回填（行即计数）→ recoverMode=true → 启动闸。加载失败
/// （无持久行）→ ERecordFailed。
pub fn resume_task(
  sid~ : String,
  store : &BatchStateStore,
  worker_id~ : String = "worker-1",
  allow_restart_if_killed~ : Bool = false,
  allow_start_if_complete~ : Bool = false,
) -> TaskState raise BatchChkError {
  let loaded = BatchStateStore::load_task_state(store, sid~)
  match loaded {
    None => raise ERecordFailed("resume: no persisted task state for sid")
    Some(row) => {
      start_gate(row, allow_restart_if_killed~, allow_start_if_complete~) catch {
        e => {
          let msg = match e {
            EKilledRestartForbidden(m) => m
            EAlreadyCompleted(m) => m
            ELiveLease(m) => m
          }
          raise ERecordFailed("resume gate: \{msg}")
        }
      }
      { ..row, recover_mode: true, worker_id, }
    }
  }
}

///|
/// 输出重建谓词（ResourceRecordConsumerProvider.java:156-161 投影）：
/// completedIndex>0 → 已有前缀输出，恢复时须截断/重建。
pub fn should_rebuild_output(completed_index : Int32) -> Bool {
  completed_index > 0
}
