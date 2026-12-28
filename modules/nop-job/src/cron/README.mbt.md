# nop-job/cron

cron 表达式纯逻辑面。契约来源：`/Volumes/data2/app/nop-entropy-wt/
nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
`nop-job/nop-job-core/src/main/java/io/nop/job/core/utils/
CronExpression.java`（685 行；Spring 衍生 + Quartz 兼容扩展——6/7 字段闭
面、`* - , / ?` 特殊字符、DOM `L/L-n/nW/LW`、DOW `d#N/dL/L`（=SAT）单
token、dom∧dow AND、永不匹配日面构造期放行/求值期溢出、getTimeAfter 严格
之后整秒、TimeZone 构造入参 null→默认）+ `ICronExpression.java:44-52`
（isSatisfiedBy = −1s 回退等值）。tz 投影为注入 `tz_offset_min` 偏移
（默认 0=UTC）；年份穷尽/日面溢出 → `EExhausted`。纯算法包：无 mooncakes
依赖（civil 日历换算内建）。INV-J1。
