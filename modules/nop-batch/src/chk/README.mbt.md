# nop-batch/chk

chunk 处理模型 + checkpoint 状态机 + 断点续传投影。契约来源：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（逐行引用见包内 INV-C1~C6 注）：
`nop-batch-dao/.../_NopBatchDaoConstants.java`（状态闭集 int 常量梯）、
`nop-batch-core/.../processor/BatchChunkProcessor.java`（104 行）、
`nop-batch-core/.../impl/BatchTask.java`（processChunk :404-466）、
`consumer/SkipConsumeHelper.java`、`store/DaoBatchStateStore.java`、
`core/IBatchStateStore.java`（17 行注入面）。

## 面

- `BatchState` 七值梯 CREATED=0/RUNNING=10/SUSPENDED=20/COMPLETED=30/
  FAILED=40/CANCELLED=50/KILLED=60 + `state_code`/`state_from_code`（严格
  反查，非梯值 None）。
- `derive_status(TaskError)`（INV-C3）：ENone→COMPLETED；EFail→FAILED；
  ECancel(cancelReason)：suspend→SUSPENDED / skip→CANCELLED / 缺省→KILLED。
- `TaskState` 持久行形状（INV-C5）：completed_index 初始 **−1**（newTask
  :386）+ complete/skip/process/write/retry/loadRetry/loadSkip 七计数 +
  execCount fencing token + workerId + 租约/恢复旗。
- `start_gate`（INV-C4）：KILLED 拒启（allowRestartIfKilled 旁路）→
  COMPLETED 拒启除非 allowStartIfComplete → RUNNING+另一 worker 活租约
  （`is_live_lease`，restartTime>staleCutoff）拒双实例。
- `BatchStateStore` trait（IBatchStateStore 17 行投影，仅两方法）+
  `InMemoryStateStore`：save = 条件写（持久行 execCount == 携带−1 才接受；
  **僵尸写 dropped → false**，:349-356）；DB 适配 = 宿主（闭裁决 (d)）。
- `chunk_loop`（INV-C2）：reader(from_index) 空 = STOP 否则逐 record
  process/consume；should_skip 命中 → skip 计数（不进 complete）；ERetrySignal
  → retry 计数 + 一次重试（RetryOneByOne 投影）；每完成 chunk →
  completed_index 前推 → **checkpoint（execCount 推进 + 条件保存）**；
  失败 → FAILED checkpoint + fail-fast 重抛，**completed_index 不前推**
  （at-least-once）。
- `resume_task`（INV-C6）：重载 → 计数回填 + recoverMode=true + 启动闸；
  loader 从 completed_index+1 续读；`should_rebuild_output`（completed_index>0
  时输出截断/重建，ResourceRecordConsumerProvider :156-161 投影）。
- `adjust_batch_size`：注入 jitter 后 ≤0 钳位 1（BatchChunkProcessor :94-103）。

测试 21：状态梯/派生矩阵、门矩阵（killed/lease/allow-complete/旁路）、
僵尸写丢弃矩阵、每 chunk checkpoint（store 调用数断言）、skip/retry 计数、
retry 耗尽 fail-fast、断点恢复续读 + at-least-once、resume 门、空跑终局。
