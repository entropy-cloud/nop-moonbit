# nop-wf

`entropy-cloud/nop-wf` 是 nop 平台 MoonBit 移植的工作流/审批纯逻辑 core module：
步骤状态生命周期（14 态 + history-bound 单调终态守卫）+ 执行分组投票聚合
（or/and/seq/vote 四型 + 双阈值 + 排除语义）+ 委托/转办/加签/顺序签 +
投票幂等键 + 调度退避/超时升级决策 + 子流程/信号最小投影。零持久化、零
调度线程、零 XML 解析。

## 契约来源（上游只读探针锚，path@commit 钉定，ISS-0045）

- 锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  下 `nop-wf/`（13 Maven 子模块、317 java 文件；评审实测清点）。
- 逐文件核实（闭裁决 (a)–(g) 逐文件引用，见 plan Closed Adjudication）：
  - `nop-wf-core/src/main/java/io/nop/wf/core/_NopWfCoreConstants.java`——
    14 个步骤状态 int 常量（含 EXECUTED=35）+ HISTORY_BOUND=COMPLETED(40)
    + DELEGATE_SCOPE_ALL。
  - `store/beans/WorkflowStepRecordBean.java` `transitToStatus`——单调终态
    规则（≥40 禁止回迁 <40，`ERR_WF_INVALID_STEP_STATUS_TRANSITION`），
    守卫非闭合矩阵。
  - `model/WfExecGroupType.java` 五值 + `engine/ExecGroupSupport.java`
    `isVoteGroupComplete`/`isVoteGroupReject`/`activateNextSeqStep`——
    voteWeight 缺省 1、cancelled/transferred 成员排除（不计票不进分母）、
    passWeight/passPercent 双阈值（皆缺省 0.5）、seq-group 按 execOrder 激活。
  - `WorkflowEngineImpl.java` `addActor`(:1164) / `turnSignalOn`(:856) /
    `turnSignalOff`(:913) + 信号未就绪守卫错误。
  - `nop-wf-scheduler/.../WfTaskScanner.java`:461/569（常量 :63-65）——
    退避源形 `min(60_000L * (1L << min(failures-1, 12)), 3_600_000L)`。
  - `model/WfSubFlowModel.java` / `_WfSubFlowStartModel`——start/args/return
    模型族。
  - （WI2 增量）`NopWfCoreConstants.java`（`XDEF_PATH_WF`/`FILE_TYPE_XWF=
    "xwf"`/`STEP_ID_END="@end"`/`WF_ACTOR_NS_PREFIX="wf-actor:"`/`ACTION_
    CONFIRM="confirm"`）+ `model/IWorkflowStepModel.java`/`WfTransitionModel`
    /`WfActionModel`/`WfAssignmentModel`/`_gen/_WfAssignmentActorModel.java`
    （assignment 参与者解析模型面：actorType 人/角色/部门标注 + 动态
    `wf-actor:` 前缀 + voteWeight 缺省 1）+ `dao/entity/_gen/_NopWfStatusHistory
    .java`/`_NopWfWork.java`（状态历史/待办工作项可观察面；持久化=宿主）+
    nop-wf-core xlib `oa.xlib`（`specialType=='cc'` 传阅步骤
    WhenAllowAgree/Disagree/Reject/Complete 均 false、WhenAllowConfirm/
    Delegate 均 true）+ `engine/WfActorAssignSupport.java` `getAssignmentActors`
    （静态不存在=`ERR_WF_ACTOR_NOT_EXISTS`；动态多结果按 actorKey 去重）。
- pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 为上游 HEAD `4ae420b8` 祖先
  （`git merge-base --is-ancestor` OK，ISS-0045 形）。

## 包布局（`source = "src"`）

- `src/model/`（包 id `entropy-cloud/nop-wf/model`）：StepStatus 14 值 enum、
  WfAction、WfExecGroupType、WfDefinition/WfStepModel 最小结构面、
  Assignment/Vote、SignalState、WfSubFlowModel（INV-M1；6 测试）+
  `xwf.mbt`（INV-M2：`load_xwf` 统一装载入口 definition/step/transition/
  action/assignment 拼装 + 结构守卫、XwfAssignmentActor 人/角色/部门/动态
  标注面；6 测试）。
- `src/exec/`（包 id `entropy-cloud/nop-wf/exec`）：transition 单调终态守卫 +
  动作级守卫、vote-group 双阈值聚合 + 幂等账本、委托/转办/加签/顺序签、
  backoff_ms、dueTimeExpr 经 nop-xlang 求值、信号门、子流程投影（INV-E1；
  22 测试）+ `projection.mbt`（INV-E2：`StatusHistoryLedger` 状态历史账本
  + `WorkItem` 待办工作项可观察投影、`xwf_eval_action`/`xwf_advance` 求值
  统一入口 + cc 传阅语义守卫、`resolve_participants` 参与者解析；15 测试）。

依赖（闭裁决 (f)）：`entropy-cloud/nop-core`（`value` 包 Value 域——
workspace 前置）+ `entropy-cloud/nop-xlang`（dueTimeExpr 等表达式钩子经
`eval(Expr, Env)` 求值，真实消费）。**nop-state-machine 不复用**——已交付
面为 fin-voucher 专用 StateTable/PermissionTable，与 wf 14 态生命周期无同构；
wf 自建 `StepStatus`+`transition` 纯函数（闭裁决 (f)）。

## 关键纠正（相对 Evidence 草图，以源码为准）

- **无 SignPolicy enum**：上游不存在 `SignPolicy{All;Any;Quorum;Weighted}`——
  聚合语义在 `WfExecGroupType` 五值（All=and-group、Any=or-group、
  Quorum/Weighted=vote-group），本 module 按 (b) 落 `WfExecGroupType`。
- **Weighted 草图错误**：Evidence `Weighted => 加权和 > 0` 与源不符——
  vote-group 为双阈值（passWeight 或 passPercent，皆缺省 0.5，判定
  `complete*1.0/total >= passPercent`）+ cancelled/transferred 排除。
- **退避 off-by-one**：Evidence `60s << n` 差一次移位——源形为
  `base * 2^(failures-1)`（首败 60s），本 module `backoff_ms` 以源形钉定。
- **无上游幂等键**：(stepId, actor, action) 去重键 + 终态守卫双保险是
  MoonBit 投影要求，语义锚 = history-bound 单调终态守卫（闭裁决 (c)）。

## 保真 / 降级表

| 上游面 | 本 module 处置 |
| --- | --- |
| 14 步骤状态常量 + history-bound 单调终态守卫 + 动作级守卫 | 保真（`StepStatus` / `transition`，闭裁决 (a)） |
| WfExecGroupType 五值 + vote-group 双阈值/排除聚合 + seq 激活链 | 保真（`aggregate` / `seq_next` / `vote_group_complete`/`reject`，闭裁决 (b)） |
| 加签 addActor / 转办 transferToActor（排除）/ 委托 delegate | 保真（`add_actor` / `transfer_member` / `resolve_actor`，闭裁决 (b)） |
| 退避 backoff 源形 + 超时=dueTimeExpr+配置 dueAction（无自动升级） | 保真（`backoff_ms` / `evaluate_due`，闭裁决 (d)） |
| 子流程 start/args/return 数据面 + 信号 on/off/订阅/未就绪守卫 | 最小投影（`SubFlowHandle` / `SignalState` / `guard_signal`，闭裁决 (e)） |
| 投票幂等（上游无独立键） | MoonBit 投影：(stepId, actor, action) 键 + 终态守卫双保险（闭裁决 (c)） |
| 条带锁 / DB 乐观锁 / 多节点 | 宿主——设计注记：宿主实现须维持「先取行锁再改状态」的锁序不变式（step row → step record），防死锁 |
| XML 定义解析（wf.xdef 模型装载） | 宿主或后续 WI——MoonBit 侧只接结构化模型面 |
| 持久化 nop_wf_* 账本 / 保留策略 | 宿主 |
| 扫描器后台线程 / 逐项 action-deadline 调度 | 宿主（backoff/游标纯函数可移植——`backoff_ms` 已移植） |
| 治理界面 / REST / XPL 脚本钩子完整面 | 宿主（表达式钩子经 nop-xlang `eval` 承载） |
| 信号 pattern 通配符匹配（eventPattern 完整语义） | 降级：最小投影 = 全等匹配 |
| 顺序签组内并行/条件激活（seq-group 完整编排） | 降级：按 execOrder 升序线性激活 |
| .xwf XML/XDSL 文本装载（wf.xdef 模型装载） | 降级：结构化模型面（`load_xwf`）；XML 解析=宿主 |
| 状态历史 nop_wf_status_history / 待办 nop_wf_work 持久化 | 宿主（`StatusHistoryLedger`/`WorkItem` 仅投影可观察状态） |
| 抄送 cc（传阅）confirm/delegate 放行 + 审批四动作拒绝 | 保真（`xwf_eval_action`，oa.xlib WhenAllow* 逐字） |
| assignment 参与者解析（人/角色/部门标注 + wf-actor: 动态） | 模型面 + 宿主 resolver（身份数据靠宿主；缺失=`EActorNotExists`，动态多结果按 key 去重） |
