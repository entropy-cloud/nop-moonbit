# nop-task/exec

任务/步骤状态机 + 注入运行器执行驱动。契约来源：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
`nop-task/nop-task-core/src/main/java/io/nop/task/core/_NopTaskCoreConstants.java:54-89`
（任务态 8 int 常量）+ :9-49（步骤态 9 值含 EXECUTED=35）+
`TaskConstants.java:111`（TASK_STATUS_TIMEOUT = TASK_STATUS_EXPIRED 别名）+
`impl/TaskImpl.java:304-338`（skipTerminalOverwrite 终态覆写跳过）+
`step/GraphTaskStep.java`（initFutures/stepFutures 三通道就绪推进，
enterSteps 初始就绪、exitSteps 全完成即图完成）+ `step/ChooseTaskStep.java`/
`IfTaskStep.java`/`SelectorTaskStep.java`（decider/if 条件 IEvalAction 经
nop-xlang `eval(Expr, Env)` 求值）。nop-state-machine 不复用（闭裁决 (e)）。
