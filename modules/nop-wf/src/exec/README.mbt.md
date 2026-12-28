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
