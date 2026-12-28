# nop-task/dag

图模式步骤 DAG 纯逻辑面。契约来源：`/Volumes/data2/app/nop-entropy-wt/
nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
`nop-task/nop-task-core/src/main/java/io/nop/task/model/_gen/
_GraphTaskStepModel.java`（enterSteps/exitSteps/steps）+ `_TaskStepModel.java`
（waitSteps/waitErrorSteps/next/nextOnError）+ `step/GraphTaskStep.java:54-70`
（运行时 waitCompleteSteps；**边无条件名称引用，无 edge-condition 字段**）+
`builder/GraphStepAnalyzer.java`（dup-name/no-enter-exit/unknown-ref/
`Dag.containsLoop` `_start` 虚源/enter∩wait 全硬失败）+ `step/
ChooseTaskStep.java`（decider→String 键→caseSteps{match,to}+defaultStep）+
`step/IfTaskStep.java` + `step/SelectorTaskStep.java`（顺序尝试异常忽略）。
条件表达式求值不在本包（exec 包经 nop-xlang）；本包路由为纯数据面键匹配。
