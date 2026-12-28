# nop-job/exec

任务调度纯逻辑面。契约来源：`/Volumes/data2/app/nop-entropy-wt/
nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
`nop-job/nop-job-api/src/main/java/io/nop/job/api/spec/JobSpec.java:16-40`
+ `spec/TriggerSpec.java`（字段集逐字，闭裁决 (c)）+ `spec/
CalendarSpec.java:23-30`（annual/monthly/weekly/daily/holiday/cron 六种）
+ `api/JobDetail.java`（jobSpec + instanceState）+ `nop-job-core/.../
trigger/`（HandleMisfireTrigger.java:41-64 超阈值迟到丢弃、
PauseCalendarTrigger.java:33-52 暂停日历、LimitCountTrigger/
LimitTimeTrigger、OnceTrigger）。**无 job→job 依赖 DAG**（闭裁决 (d)）：
就绪语义 = 触发就绪谓词集；触发循环 = 注入 Clock/JobRunner traits 的纯
投影（单 tick 遍历，声明序非依赖序）。选主（nop-cluster 宿主边界）/调度
线程/持久化/治理 = 宿主（闭裁决 (e)/(g)）；nop-ioc 零 import（registered
deviation，闭裁决 (f)）。INV-J2。
