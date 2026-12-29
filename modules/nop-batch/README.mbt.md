# nop-batch

`entropy-cloud/nop-batch` 是 nop 平台 MoonBit 移植的批处理纯逻辑 core
module（分片切分 + chunk 循环 + checkpoint 状态机 + 断点续传投影）：
range 切分闭面（Int64 数值 / radix-128 ASCII 字符串两种，`doBigIntegerSplit`
确定性语义——n<1 报错、left==right 退化、自动交换、step=gap/n 余数 +1 给
前 remainder 个边界、step==0→n=remainder；**无 list-shard 切分器**——
`ListBatchLoader` 是列表数据源 loader，闭裁决 (a)）、chunk 读-处理-写循环
（loader.load 空 = STOP 否则 consume = CONTINUE；batchSize 注入 jitter 后
≤0 钳位 1；skip 策略命中计数、retry 信号计数 + 单条重试；**每 chunk
checkpoint**、失败 fail-fast 且失败 chunk 不前推 completed_index——
at-least-once）、checkpoint 状态闭集（**int 常量梯** CREATED=0/RUNNING=10/
SUSPENDED=20/COMPLETED=30/FAILED=40/CANCELLED=50/KILLED=60 + 按
错误类型/cancelReason 的纯派生）、启动闸（KILLED 拒启、live-lease 双实例
拒、allowStartIfComplete/allowRestartIfKilled 旁路、条件 UPDATE 单飞）、
注入状态存储（execCount fencing 条件写——僵尸写丢弃；completedIndex 初始
−1 + 七计数 + workerId 行形状）与断点恢复（reload → 计数回填 +
recoverMode，loader 从 completed_index 续读，completedIndex>0 输出截断/
重建）。

**deps 裁决（闭裁决 (e)）**：`nop-state-machine` 不复用——上游 nop-batch
全子模块 pom 零消费 StateTable；任务状态为 int 常量梯 +
`DaoBatchStateStore.getTaskStatus` 派生函数，非数据驱动状态机。MoonBit 侧
自建状态枚举 + 纯派生，module 不 import nop-state-machine（WI2/WI3 先例，
registered deviation；module map §6.5 行交付时已订正）。

## 契约来源（上游只读探针锚，path@commit 钉定，ISS-0045）

- 锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  下 `nop-batch/`（15 Maven 子模块、341 java 文件；core 111/dsl 71/exp 43/
  dao 30/gen 17/biz 19/jdbc 14/api 12/orm 10/service 8/sys 2/web 2/app 1/
  codegen 1/meta 0——评审实测订正，原 262 计数作废）。pin `5b0e96c` 为
  上游 HEAD `2d1848fd` 祖先（ISS-0045 形）。
- 逐文件核实（plan Closed Adjudication (a)–(f) 逐文件引用）：
  - `nop-batch-core/.../utils/RangeSplitUtils.java`（224 行；DataX 衍生）：
    :33-45 doAsciiStringSplit（radix 128、端点原样保留）、:47-55
    doLongSplit、:57-101 doBigIntegerSplit（n<1 抛错/退化/自动交换/
    余数 +1 边界分配/step==0 收缩）、:132-167 stringToBigInteger（仅
    ASCII）、:172-199 bigIntegerToString、:207-220 getMinAndMaxCharacter。
  - `nop-batch-core/.../processor/BatchChunkProcessor.java`（104 行）：
    :42-67 process（jitter 调 batchSize → load → 空 = STOP / consume =
    CONTINUE）、:94-103 adjustBatchSize（≤0 钳 1）、:69-92 loadItems +
    metrics。
  - `nop-batch-core/.../impl/BatchTask.java`：:404-466 processChunk
    （incCount → **每 chunk saveTaskState** :438-440 → fireChunkEnd；
    失败路径 saveTaskState(false,e) :456-459 + rethrow fail-fast）、
    :468-472 incCount。
  - `nop-batch-core/.../consumer/SkipConsumeHelper.java`（:17-45 shouldSkip
    命中 incSkipItemCount）+ `RetryOneByOneBatchConsumer`/
    `RetryAllBatchConsumer`（快照重放，retryItemCount 计数）。
  - `nop-batch-dao/.../_NopBatchDaoConstants.java`（状态梯 7 值 int 常量）+
    `store/DaoBatchStateStore.java`（:360-376 getTaskStatus 派生、:133-194
    startExistingTask 门、:221-257 tryMarkTaskRunning 条件 UPDATE 单飞、
    :300-358 saveTaskState 条件写 + 僵尸写丢弃、:226-231 isLiveLease、
    :386 newTask completedIndex=−1）。
  - `nop-batch-core/.../IBatchStateStore.java`（17 行，仅 loadTaskState/
    saveTaskState 两方法）+ 恢复语义（loadTaskState0 重载回填 +
    recoverMode=true；loader 从 completedIndex 续读；压实只越过成功
    chunk——失败 chunk 不前推；completedIndex>0 输出截断/重建）。

## 探针钉定（逐文件 pin）

| MoonBit 包 | 上游文件（path@`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`） | 行数 |
| --- | --- | --- |
| `src/shard` | `nop-batch/nop-batch-core/src/main/java/io/nop/batch/core/utils/RangeSplitUtils.java` | 224 |
| `src/chk` | `nop-batch/nop-batch-dao/src/main/java/io/nop/batch/dao/_NopBatchDaoConstants.java` | 状态梯 |
| `src/chk` | `nop-batch/nop-batch-core/src/main/java/io/nop/batch/core/processor/BatchChunkProcessor.java` | 104 |
| `src/chk` | `nop-batch/nop-batch-core/src/main/java/io/nop/batch/core/impl/BatchTask.java`（processChunk :404-466） | 编排 |
| `src/chk` | `nop-batch/nop-batch-core/src/main/java/io/nop/batch/core/consumer/SkipConsumeHelper.java` | :17-45 |
| `src/chk` | `nop-batch/nop-batch-dao/src/main/java/io/nop/batch/dao/store/DaoBatchStateStore.java` | 派生/门/条件写 |
| `src/chk` | `nop-batch/nop-batch-core/src/main/java/io/nop/batch/core/IBatchStateStore.java` | 17 |

## 降级表（宿主边界，闭裁决 (f)/Non-Goals 一致）

| 上游面 | 裁定 |
| --- | --- |
| 调度线程（本地/集群执行器） | 宿主（Non-Goals） |
| checkpoint 持久化存储适配（dao/orm 实体 + DB） | 注入 `BatchStateStore` trait；**可降级 InMemoryStateStore 内存实现**（闭裁决 (d) README 条目）；DB 适配 = 宿主 |
| 集群分片协调/选主 | 宿主 |
| Excel/DSL 任务源解析（nop-batch-dsl 71 java） | 宿主或后续 |
| 治理界面（web/service/app/sys） | 宿主 |
| jdbc 分区 loader / exp/biz/gen/api/codegen/deploy/model | 宿主或后续 |
| 上游 jitterRatio 随机抖动 | 纯投影：`(Int) -> Int` 注入 jitter 函数（测试面恒等/倍乘 stub） |
| restartTime 租约时钟 | `is_live_lease` 纯谓词（时间入参注入；真实时钟 = 宿主） |
| fireChunkBegin/End 事件 + metrics | 循环计数面承载；事件总线/metrics = 宿主 |
| RetryAll 快照整体重放 | 单条重试投影（RetryOneByOne 同形）；快照 builder = 宿主 |
| nop-state-machine | 不复用（零 pom 消费，闭裁决 (e)，registered deviation） |

## 包

- `src/shard`：range 切分两种（INV-S1）。
- `src/chk`：chunk 循环/checkpoint 状态机/断点续传投影（INV-C1~C6）。
- `src/chk/resume_wbtest.mbt`（WI3 切片 3，INV-C6 断言补强，4 块）：失败后 resume 计数回填 + 失败 chunk at-least-once 重放（重跑累计计数断言）、resume 启动闸三拒绝（KILLED/COMPLETED/RUNNING+活租约 start_gate 直驱）与旁路放行、无持久行 fail-loud + worker 换乘、should_rebuild_output 严格 >0 边界。
