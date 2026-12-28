# 工作流引擎（nop-wf）

> 何时读我：要移植 Nop 的审批流/会签/加签/投票逻辑，或理解工作流引擎的并发、扫描与状态生命周期时。
> 证据：`~/app/nop-entropy/docs-for-ai/03-modules/nop-wf.md`、`~/app/nop-entropy/nop-wf/` 源码结构。`[S]` 官方文档/源码。
> 已交付实现：本文上游研究面中 nop-wf 可移植面（步骤状态生命周期守卫、会签/投票/顺序签分组语义、幂等键 + backoff 投影；nop-engine-compat WI2 增量：xwf 模型装载/求值统一入口、状态历史/待办工作项可观察投影、抄送（cc）传阅语义、assignment 参与者解析模型面）已落 `modules/nop-wf`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.5）。

## 1. 定位

`nop-wf` 是完整的工作流/BPM 引擎，**独立于 `nop-task`**（不依赖、不引用）。它的特点是大量复用 Nop 平台通用的 XDSL、Delta、模板继承与编译期元编程，而不是为 workflow 单独发明一套扩展体系。

能力 `[S]`：复杂审批流、多步骤类型（人工/自动/子流程）、参与者分配（人/角色/部门）、委托、转办、会签、加签、顺序签、投票（带权重）、子工作流、信号机制、超时升级、步骤级动作、完整状态生命周期。

## 2. 核心实体

| 实体 | 表 | 用途 |
| --- | --- | --- |
| `NopWfDefinition` | `nop_wf_definition` | 工作流定义 |
| `NopWfDefinitionAuth` | `nop_wf_definition_auth` | 定义级权限 |
| `NopWfInstance` | `nop_wf_instance` | 运行实例 |
| `NopWfStepInstance` | `nop_wf_step_instance` | 步骤实例 |
| `NopWfStepInstanceLink` | `nop_wf_step_instance_link` | 步骤转换链接 |
| `NopWfAction` | `nop_wf_action` | 动作 |
| `NopWfStatusHistory` | `nop_wf_status_history` | 状态历史 |
| `NopWfOutput` / `NopWfVar` | `nop_wf_output` / `nop_wf_var` | 输出 / 变量 |
| `NopWfWork` | `nop_wf_work` | 待办工作项 |

步骤状态（owner doc 原文）`[S]`：

```
created → suspended → waiting → activated → completed / expired / failed / killed /
skipped / rejected / withdrawn / cancelled / transferred
```

## 3. 并发与扫描契约（最值得学习的部分）

`nop-wf.md` 记录了非常具体的工程契约 `[S]`：

- **wf 实例条带锁**：同一实例的“组完成判定 → 组迁移 → 落盘”经 `wfInstanceId` 级 64 槽条带锁串行化，锁内重读兄弟步骤最新状态。
- **全局锁序不变式**：跨 wf 锁嵌套只允许「持子锁 → 取父锁」，禁止反向。
- **流程终结三段式**：锁内预留终态 → 锁外执行 end 脚本/子流程通知 → 锁外 `AFTER_END` 收尾。
- **跨进程边界**：条带锁只覆盖单 JVM；多节点退化为 DB 乐观锁。
- **扫描 fencing**：due/remind 扫描用 DB 条件 UPDATE 抢占（`scanHolderId` + `scanLeaseTime`，租约默认 120s），`rowsAffected==1` 为单飞赢家。
- **分批与毒步骤收敛**：`limit(batchSize)` + `(dueTime, stepId)` 二元游标；失败步骤指数退避 `now + min(60s × 2^n, 1h)`。
- **逐项 action deadline**：`action-deadline-ms`（默认 60s，`0` = 禁用），超时条目记错误并走退避。
- **账本保留策略**：`nop_wf_*`/`nop_task_*` 只增不删，平台不内置归档；建议 DBA 按终态时间戳两段式归档。

## 4. MoonBit 映射

| Nop/Java | MoonBit |
| --- | --- |
| 步骤状态字符串 | `enum StepStatus { Created; Waiting; Activated; Completed; ... }` |
| 状态迁移 | `fn transition(status : StepStatus, action : WfAction) -> StepStatus raise WfError` |
| 会签策略 | 上游**无 SignPolicy enum**——`WfExecGroupType { none; or-group; and-group; seq-group; vote-group }` 五组型投影（ WI2 闭裁决 (b)；早期草拟的 SignPolicy 四值映射已被上游源码否定，见 §MoonBit 映射注记与 `modules/nop-wf/README` ） |
| 投票 | `struct Vote { actor : String; weight : Int32; decision : Decision }` + 聚合函数 |
| 委托/转办 | `struct Assignment { owner : String; delegate_ : String? }` + 纯函数 |
| 超时升级 | `struct TimeoutPolicy { after_ms : Int64; action : WfAction }` + 计算函数 |
| 条带锁/DB 乐观锁 | 宿主能力，不可移植；保留锁序不变式作为设计注释 |
| 扫描退避 | `fn backoff_ms(attempt : Int32) -> Int64`：`60_000L << n` 后封顶 `3_600_000L`（注意 `^` 在 MoonBit 是位异或，不是幂） |
| 工作流定义 XML | 解析为 `WfDefinition` struct（复用 XML 解析） |
| XPL 脚本钩子 | 函数值或子集解释器 |

设计草图：

```moonbit
///|
#derive(Eq)
pub(all) enum Decision {
  Approve
  Reject
}

///|
pub(all) struct Vote {
  actor : String
  weight : Int
  decision : Decision
}

///|
（本节早期草拟的 `SignPolicy { All; Any; Quorum; Weighted }` 四值映射已被
上游源码否定——nop-wf 实态为 `WfExecGroupType` 五组型，投票判定为
`ExecGroupSupport` 双阈值（passWeight 或 passPercent，缺省 0.5），成员
取消/转办同时退出分子与分母，拒绝判定用最优可达比例。交付面见
`modules/nop-wf/`（nop-engines-formats WI2 闭裁决 (b)）。

///|
（勘误：下式 `60_000L << n` 为早期草拟，与上游源形差一次移位——nop-wf 交付实态
为 `min(60_000 * (1 << min(failures-1, 12)), 3_600_000)`（首败 60s，WfTaskScanner:
461/569；nop-engines-formats WI2 闭裁决 (d)）。
pub fn backoff_ms(attempt : Int32) -> Int64 {
  let n = if attempt > 10 { 10 } else { attempt }
  let value : Int64 = 60_000L << n
  if value > 3_600_000L {
    3_600_000L
  } else {
    value
  }
}
```

## 5. 移植建议

| 部分 | 结论 |
| --- | --- |
| 步骤状态机与迁移表 | ✅ 优先移植（纯 enum + match） |
| 会签/加签/顺序签/投票语义 | ✅ 移植（策略 + 聚合） |
| 参与者解析（人/角色/部门） | 中（模型可移植，身份数据靠宿主） |
| 超时升级/退避公式 | ✅ 纯函数 |
| 工作流定义模型（XDSL/Delta） | ✅ 模型可移植 |
| 持久化、调度、扫描 job、条带锁、DB fencing | ❌ 宿主 |
| XPL 脚本钩子 | 中（子集解释器） |

## 6. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 用字符串表示步骤状态 | enum + 迁移函数 |
| 把会签写成特例 if | 策略 enum + 聚合函数 |
| 在 MoonBit 里重写条带锁/DB 锁 | 宿主；只保留锁序不变式 |
| 忽略并发下重复投票 | 幂等键 + 状态守卫 |
| 把扫描 job 当库函数 | 宿主调度 |
| 记录无界账本 | 保留策略是 DBA 动作 |
| 直接翻译 XPL 钩子 | 先支持最小脚本子集或函数值 |

## 7. 证据

- `~/app/nop-entropy/docs-for-ai/03-modules/nop-wf.md`
- `~/app/nop-entropy/nop-wf/{nop-wf-core,nop-wf-dao,nop-wf-service,nop-wf-scheduler,nop-wf-web,nop-wf-ai}`
- 应用层工作流集成：`../06-applications/erp-landscape.md`（`wf-integration-design.md`）
