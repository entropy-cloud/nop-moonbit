# nop-wf/exec

执行编排纯逻辑面（INV-E1）。上游探针锚（path@commit，ISS-0045）：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
下 `WorkflowStepRecordBean.transitToStatus`（单调终态守卫）、
`ExecGroupSupport`（投票聚合/排除/顺序签）、`WfTaskScanner.java`:461/569
（退避源形）、`WorkflowEngineImpl`（addActor/turnSignalOn/Off）。

- `transition`：单调终态规则（≥COMPLETED(40) 不可离开/回迁 <40，
  `EInvalidTransition`）+ 动作级守卫（`EActionNotAllowed`）——规则式守卫，
  非闭合矩阵（闭裁决 (a)）。
- `VoteLedger.record`：(stepId, actor, action) 幂等键 + 终态守卫双保险
  （闭裁决 (c)）。
- `aggregate`/`vote_group_complete`/`vote_group_reject`/`tally`：or/and/seq/
  vote 四型 + none；vote-group 双阈值（passWeight 或 passPercent，皆缺省
  0.5）；cancelled/transferred 成员不计票不进分母（闭裁决 (b)）。
- `seq_next`：seq-group 按 execOrder 升序激活；`add_actor`（加签）/
  `transfer_member`（转办排除）/`resolve_actor`（委托）。
- `backoff_ms`：源形 `min(60_000 * 2^min(failures-1, 12), 3_600_000)`
  （Evidence 草图 `60s<<n` off-by-one 已按源形钉定，闭裁决 (d)）。
- `evaluate_due`：dueTimeExpr 经 nop-xlang `eval(Expr, Env)` 求值 + 配置
  dueAction（缺失 = NoDue 无副作用，无内置自动升级）。
- `guard_signal`/`turn_signal_on`/`turn_signal_off`/`subscribe`：信号门 +
  `ESignalNotReady`。
- `start_sub_flow`/`collect_sub_flow`：子流程 WAITING→汇收
  `VAR_SUB_WF_RESULTS` 投影。

降级：退避计数为扫描器内存 map（重启归零可接受，上游 MA-05 同款）=
宿主；信号 pattern 全等匹配（通配符=宿主）；XPL 脚本钩子完整面 = 宿主
（表达式经 nop-xlang eval 承载）。

## WI2 增量（INV-E2，`projection.mbt`）

- `StatusHistoryLedger`：状态历史账本投影（`_NopWfStatusHistory`
  wfId/fromStatus/toStatus/operatorId 可观察面；append-only，逐条经
  transition 单调终态+动作级双守卫——`WorkflowEngineImpl.java:950-951`
  EXECUTED 终态守卫同源）。持久化=宿主。
- `WorkItem`：待办工作项投影（`_NopWfWork` workId/wfId/stepId/workType/
  title/ownerId + readTime/finishTime 布尔化；`WorkType` todo/cc；mark_read/
  finish 守卫）。持久化/时间戳=宿主。
- `xwf_eval_action`/`xwf_advance`：xwf 求值统一入口——cc 传阅语义守卫
  （agree/disagree/reject/complete 拒绝、confirm 完成、委派放行不改状态，
  oa.xlib WhenAllow* 逐字）+ 完成→第一条 transition 目标（`@end` 或下一
  step id）；未知 stepId 拒绝。
- `resolve_participants`：assignment 参与者解析（`WfActorAssignSupport
  .getAssignmentActors` 投影）：静态条目经宿主 resolver（人/角色/部门），
  空解析=`EActorNotExists`（`ERR_WF_ACTOR_NOT_EXISTS`）；动态 `wf-actor:`
  多结果按 actor key 去重首见保留；voteWeight 逐条目承载。身份数据靠宿主。
