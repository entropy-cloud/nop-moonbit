# nop-wf/model

定义/状态模型面（INV-M1）。上游探针锚（path@commit，ISS-0045）：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
下 `nop-wf/nop-wf-core/src/main/java/io/nop/wf/core/_NopWfCoreConstants.java`
（14 步骤状态 int 常量 + HISTORY_BOUND=40）、`model/WfExecGroupType.java`
（五值分组——上游无 SignPolicy enum）、`model/WfSubFlowModel.java`。

- `StepStatus`：14 值投影 enum（含 Evidence 生命周期链漏写的 EXECUTED=35，
  以源码为准）+ `code`/`name`/`is_terminal`/`step_status_from_code`。
- `WfAction`：步骤级动作 + 签署/委派动作封闭集。
- `WfExecGroupType`：none/or-group/and-group/seq-group/vote-group（`label`
  回上游字面值）。
- `WfDefinition`/`WfStepModel`：最小结构面（group type、exec_order、
  participants、assignee）。
- `Assignment{owner, delegate_}` / `Vote{actor, weight, decision}` /
  `SignalState{on, subscriptions}` / `WfSubFlowModel{start, args, return_}`。

降级：信号 pattern 通配符匹配 = 宿主（此处仅承载订阅表状态）；
`WfSubFlowModel.return` 关键字避让记 `return_`。

## WI2 增量（INV-M2，`xwf.mbt`）

- `load_xwf`：xwf 模型统一装载入口——definition/step/transition/action/
  assignment 结构面拼装 + 结构守卫（步骤 id 唯一 `EDuplicateStep`、空步骤集
  `EEmptySteps`、transition 目标未声明 `EBadTransition`；`@end` 特殊步合法）。
  上游锚：`NopWfCoreConstants.java`（`XDEF_PATH_WF`/`FILE_TYPE_XWF="xwf"`/
  `STEP_ID_END="@end"`）+ `IWorkflowStepModel`/`WfTransitionModel`/
  `WfActionModel`/`WfAssignmentModel`。XML/XDSL 文本装载=宿主。
- `XwfAssignmentActor`：参与者解析模型面（actorType 人/角色/部门标注 +
  `wf-actor:` 动态前缀 `is_dynamic`/`kind`；voteWeight 缺省 1、selectUser
  缺省 true——`_WfAssignmentActorModel` 字段缺省逐位）。身份数据靠宿主。
