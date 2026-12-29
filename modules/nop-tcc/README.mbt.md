# nop-tcc

`entropy-cloud/nop-tcc` 是 nop 平台 MoonBit 移植的 TCC 分布式事务纯逻辑
core module（16 值状态闭面 + 复合键记录 + 分支相位守卫 + 全局方向优先
路由 + 保守聚合 + 三层补偿幂等）：上游
`nop-tcc/`（11 子模块 70 src java：core 26/api 16/dao 16/service 7/web 2/
app 1/codegen 1/integration 1/meta 0）可移植面为 nop-tcc-core impl 的
状态机/决策/聚合 + nop-tcc-api 的状态与记录闭面（Closed Adjudication (f)）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
5b0e96ca2489a6df411df411fd9bd87d782e1d67149e2`
（实 commit 40 位，前缀唯一可解析，`merge-base --is-ancestor` OK）。

**关键发现（闭裁决逐项）**：

- **无 XID 值对象——复合键**（(a)）：全局事务=`api/ITccRecord.java`
  （:13-24）仅 txnGroup+txnId+TccStatus+expireTime 四面；分支=
  `api/ITccBranchRecord.java`（:15-43）getter 闭集含 branchNo/
  parentBranchId（嵌套分支）/confirmMethod/cancelMethod；运行时包装
  `core/impl/TccTransaction.java`（:25-46）=initiator+drivingEpoch
  （恢复 fencing）。投影按 (txn_group, txn_id) 与
  (txn_group, txn_id, branch_id, branch_no, parent_branch_id) 复合键，
  无独立 XID 结构体。
- **16 值单一 enum 而非两态机**（(b)）：`api/TccStatus.java`（:15-70）
  CREATED=0…KILLED=15 唯一闭集 + 派生谓词 finished/allowConfirm/
  inTransaction/rollbackOnly/cancelled（**TIMEOUT_FAILED 不入
  cancelled**——超时取消失败分支可被 cancelAllAsync 重补偿，:147-151
  源注释）；begin/finish 相位守卫（TccBranchTransaction:51-167）+
  CAS 守卫存储写（`api/TccErrors.java:27-29`
  ERR_TCC_STATUS_CAS_CONFLICT 参数族 fromStatus/toStatus/txnId/branchId）。
- **优先级路由而非朴素 all-confirm/any-cancel**（(c)）：
  `TccTransaction.endAsync`（:73-121）①CONFIRMING/CONFIRM_FAILED→
  强制 confirm（confirm 开始后不可回滚）②CANCELLING/CANCEL_FAILED→
  强制 cancel ③timeout+未定向态（null/CREATED/TRYING/TRY_SUCCESS，
  isUndirected :478-481；1.6-C6-015：超时恢复无回滚证据一律回滚）→
  cancel ④任一分支 rollbackOnly 或执行失败→cancel 否则 confirm；
  doCancel/doConfirm 互斥守卫（:122-145/:147-175，对侧已开始/已完结
  →no-op success；null 脏态不命中拦截）；首跳方向证据写有限重试
  ≤3（STATUS_WRITE_MAX_ATTEMPTS :211，仅非 CAS 错，CAS=语义冲突
  不重试）；`TccRunner`（:268-334）保守聚合——未决分支⇒
  CANCEL_FAILED/CONFIRM_FAILED，confirm 中 cancelled 分支抛
  ERR_TCC_INVALID_CONFIRM_BRANCH_STATUS（状态机破坏），TIMEOUT_FAILED
  聚合映射可重试 CANCEL_FAILED，BIZ_CANCEL_FAILED 优先。
- **三层补偿幂等**（(d)）：①方向守卫（互斥 no-op + 终态短路）
  ②相位守卫（beginConfirm/beginCancel 状态闭集否则
  EInvalidPhase；CONFIRMING/CONFIRM_FAILED 允许重入续跑）③存储 CAS
  （条件更新 0 行→ECasConflict 语义冲突，重试必然再失败 :183-185）；
  null 状态脏分支在决策与聚合中均跳过（:486-490/:273-277）。
- **deps = nop-core 单依赖**（(e)）：上游 nop-tcc-core pom 仅
  nop-core/nop-commons/nop-tcc-api/nop-rpc-api/nop-codegen——
  nop-state-machine 与 nop-dao 均 pom+import 双零消费（状态面=自有
  enum 非 StateTable；持久化=注入 `api/ITccRecordStore.java`
  :20-51，dao entity 落 nop-tcc-dao 子模块=宿主/后续）。module map
  §6.5 行交付时订正为仅 nop-core 部分真实（本 module 包级零 import
  nop-core——声明依赖，WI11 先例形偏离登记）。

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| 16 值 TccStatus + 派生谓词（TccStatus:15-70） | `model.TccStatus` 逐值投影 + 六谓词 + from_code 越界 None | 保真 |
| ITccRecord/ITccBranchRecord 字段闭集（:13-24/:15-43） | `model.TccRecord`/`TccBranchRecord` 复合键 struct（request 为序列化承载） | 保真 |
| TccTransaction 运行时包装 initiator+drivingEpoch（:25-46） | `model.TccTransaction` | 保真 |
| endAsync 优先级路由（:73-121） | `exec.end_async` 四级路由逐支投影 | 保真 |
| doCancel/doConfirm 互斥守卫 + 终态短路（:122-175） | `exec.do_cancel`/`do_confirm` NoOp 面 | 保真 |
| 首跳方向写 ≤3 重试、CAS 不重试（:177-211） | `exec.write_with_retry`（STATUS_WRITE_MAX_ATTEMPTS=3） | 保真 |
| 分支 begin/finish 相位守卫（TccBranchTransaction:51-167） | `exec.begin_*/finish_*` 七函数逐行投影 | 保真 |
| TccRunner 聚合（:268-334）+ isBranchCancellable（:232-236） | `exec.aggregate_cancel/aggregate_confirm/is_branch_cancellable` | 保真 |
| CompletionStage 异步编排 | 同步 Result 面（async=宿主桥函数承载，WI12 先例） | 同步投影 |
| 驱动结果（ApiResponse/Throwable） | `TryOutcome`/`CompOutcome`/`CancelOutcome` 注入枚举 | 投影 |
| 持久化（ITccRecordStore dao 落 nop-tcc-dao） | 注入 `TccRecordStore` trait（CAS 语义由实现承载） | 注入 + 宿主适配器 |
| 资源锁定/网络传播/RPC 调用 | 不落 | 宿主 |
| 自动恢复扫描线程/过期扫描（fetchExpired/killExhausted） | 不落（store trait 不含恢复查询） | 宿主 |
| TccTransactionRegistry（IContext attrs 域 :17-74） | `exec.TccRegistry` 注入式会话内注册表 | 会话内投影 |
| RPC 拦截器（TccRpcServiceInterceptor）/meta 反射装载 | 不落 | 宿主 |
| 治理界面（web/app/service）| 不落 | 宿主 |

## 包

- `src/model/`：`TccStatus`（INV-T1/T2）、`TccRecord`/`TccBranchRecord`/
  `TccTransaction`（INV-T3）、`TccError` suberror 五变体 + 构造 helper
  （INV-T4）、`is_undirected`（INV-T6）。
- `src/exec/`：`TccRecordStore` 注入契约（INV-E1）、相位守卫七函数
  （INV-E4）、`end_async` 优先级路由 + `do_cancel`/`do_confirm` 互斥
  守卫（INV-E5）、批量驱动 + 保守聚合（INV-E6）、`write_with_retry`
  ≤3（INV-E8）、`TccRegistry`（INV-E9）。
- `src/exec/cancel.mbt`（WI3 切片 2，INV-C10）：cancel 失败路径幂等守卫——`cancel_repeat_decision` 16 态 + null 全闭集决策表（ReDrive={TRYING,TRY_SUCCESS,TRY_UNKNOWN,CANCELLING,CANCEL_FAILED,BEFORE_TIMEOUT,TIMEOUT_FAILED}；BIZ_CANCEL_FAILED → NoBizRetry 终态不可重驱；其余 NoOpDone 含已补偿幂等跳过）、`recover_cancel` cancel 失败族恢复重驱动闭集入口（闭集外相位守卫拒绝）、`cancel_all_idempotent` 按决策表驱动的幂等 cancel-all（跳过分支零状态写、逐分支隔离）。测试：`src/exec/cancel_wbtest.mbt`（9 块）。
