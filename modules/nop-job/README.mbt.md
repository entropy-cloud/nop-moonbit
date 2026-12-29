# nop-job

`entropy-cloud/nop-job` 是 nop 平台 MoonBit 移植的定时任务调度纯逻辑 core
module（cron 表达式 + 触发就绪谓词 + 触发循环投影）：cron 解析闭面（6/7
个空白分隔字段 = second minute hour day-of-month month day-of-week
[year 1970..2099]；特殊字符 `* - , / ?`；英文前三字母月/周名 ordinal）、
Quartz 兼容扩展（DOM 位单 token `L`/`L-n`/`nW` 不跨月界就近工作日/`LW`；
DOW 位 `d#N` N 1..5/`dL`/单 `L`=Saturday）、**dom∧dow AND 语义**（两者皆
须匹配）、永不匹配日面（如 `0 0 0 30 2 ?`）**构造期放行、求值期才溢出**、
严格「之后」整秒 next-fire 纯计算（排他边界；tz 以偏移分钟注入，默认
0=UTC）、isSatisfiedBy（−1s 回退等值）、任务模型闭面（JobSpec/
TriggerSpec 字段集逐字 + JobDetail = spec + instance state + 六种
CalendarSpec：annual/monthly/weekly/daily/holiday/cron）、触发就绪谓词
（min/maxScheduleTime 窗口、misfireThreshold 迟到丢弃、
maxExecutionCount/maxFailedCount 上限、pauseCalendars 暂停、onceTask
单发）与注入 Clock/JobRunner traits 的触发循环投影。**上游无 job→job
依赖 DAG**（260 java 文件无 dependsOn——「依赖」闭面裁定为触发就绪谓词
集，闭裁决 (d)）；任何 job→job 排序均为 registered deviation，不宣称
上游保真。零持久化、零调度线程、零选主、零分布式锁、零治理界面。

## 契约来源（上游只读探针锚，path@commit 钉定，ISS-0045）

- 锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  下 `nop-job/`（15 Maven 子模块、260 java 文件；执行者实测清点：
  api/core/local/coordinator/worker/dao/model/meta/web/service/app/
  codegen/retry-adapter/deploy/deploy 等）。pin `5b0e96c` 为上游 HEAD
  `2d1848fd` 祖先（ISS-0045 形）。
- 逐文件核实（plan Closed Adjudication (a)–(g) 逐文件引用）：
  - `nop-job-core/.../utils/CronExpression.java`（685 行；Spring
    CronExpression 衍生 + Quartz 兼容扩展）：`:84-86`
    DAY_DYNAMIC/WEEK_NTH/WEEK_LAST 单 token 锚；`:166` getTimeAfter
    严格之后/整秒；`:188-247` doNext 年→月→日→时→分→秒前进 + 年份
    穷尽/"Overflow in day" 求值期溢出；`:334-367` 6/7 字段闭面 + dow
    7→0 折叠；`:371-433` L/LW/L-n/nW、`L`/`d#N`/`dL` 动态面；`:441-458`
    L-n 静态边界（n≥31 拒绝；n≥29 且月集全 2 月拒绝）；`:460-523`
    dom∧dow AND + W 不跨月界；`:525-638` `* - , /` 闭集解析。
  - `nop-job-core/.../utils/ICronExpression.java`（95 行）：`:44-52`
    isSatisfiedBy = 毫秒清零、回退 1s 后 getTimeAfter 等值。
  - `nop-job-api/.../spec/JobSpec.java:16-40` + `spec/TriggerSpec.java`
    （字段集逐字，闭裁决 (c)）+ `spec/CalendarSpec.java:23-30`（六种
    @JsonSubTypes）+ `api/JobDetail.java`（spec + instanceState）。
  - `nop-job-core/.../trigger/`：HandleMisfireTrigger.java:41-64（超
    阈值迟到一次性任务丢弃而非补跑）、PauseCalendarTrigger.java:33-52
    （日历排除推进 + MAX_TRY_COUNT）、LimitCountTrigger/LimitTimeTrigger、
    OnceTrigger、CronTrigger/PeriodicTrigger/AnchorRepeatTrigger。
  - `nop-cluster/nop-cluster-core/.../elector/AbstractPollingLeaderElector`
    ——选主落 nop-cluster 宿主边界，非 nop-job 内（闭裁决 (e)）。

## 关键发现

- **上游 nop-job 无 job→job 依赖 DAG**：全模块 260 java 文件无
  dependsOn/依赖边字段；「依赖」（证据面「调度表达式/依赖」）闭面裁定为
  **触发就绪谓词集**（窗口/阈值/上限/暂停日历/once）。job→job 排序 =
  registered deviation（本 module 未实现）。
- **nop-ioc 零消费**：cron/exec 纯逻辑面锚 `nop-job-core`，其 pom 仅依赖
  nop-commons/nop-job-api/nop-cluster-core/nop-core；nop-ioc 仅宿主子模块
  （coordinator/retry-adapter/service）。本 module 零 import nop-ioc
  （registered deviation，WI2/WI3 (f)/(e) 同裁定；module map §6.5 owner
  行随交付订正）。

## 降级表（宿主边界，Non-Goals 一致）

| 能力 | 上游落点 | 本 module |
| --- | --- | --- |
| cron 实际调度线程 | `nop-job-local/LocalJobScheduler.java` | 宿主（触发循环 = 注入 Clock/Runner 纯投影） |
| 选主/分布式锁 | `nop-cluster-core/.../elector/AbstractPollingLeaderElector` | nop-cluster 宿主边界（registered，未实现） |
| 任务持久化 | nop-job-dao/model/meta | 宿主 |
| coordinator/worker 集群面 | nop-job-coordinator / nop-job-worker | 宿主 |
| REST/治理界面 | nop-job-web/service/app | 宿主 |

## 包结构

- [`src/cron/`](src/cron/README.mbt.md)：cron 解析/next-fire/匹配纯计算
  （INV-J1）。
- [`src/exec/`](src/exec/README.mbt.md)：任务模型 + 触发就绪谓词 + 触发
  循环投影（INV-J2）。

deps：nop-core（workspace 前置，moon.mod 声明；cron/exec 纯算法包无
mooncakes 子包消费——闭裁决 (f)）。
- `src/cron/anchor.mbt`（WI3 切片 3，INV-J2）：AnchorRepeatTrigger 锚点周期过滤装饰器投影——构造期 Guard（every<1 / unit 非 day|week / anchorDate 非 ISO 全 fail-fast）、matchesAnchor（day 整日差 mod every / week floor(整日差/7) mod every，锚点日前永不触发）、anchor_next 扫描过滤（MAX_SCAN=36600 → -1 终止约定）；内层触发器 = 注入闭包，时刻口径 = epoch 秒（本包同前）。测试：`src/cron/anchor_wbtest.mbt`（6 块，含 RP-04 day/week 判别向量）。
