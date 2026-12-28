# nop-tcc/exec

TCC 编排执行投影包。契约来源：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
5b0e96ca2489a6df411df411fd9bd87d782e1d67149e2`（逐行引用见包内
INV-E1~E9 注）：`core/impl/TccBranchTransaction.java`（:51-167 相位
守卫族）、`core/impl/TccRunner.java`（:232-236 isBranchCancellable、
:268-334 保守聚合）、`core/impl/TccTransaction.java`（:73-121
endAsync 路由、:122-175 互斥守卫、:177-211 重试、:478-501 未定向与
rollbackOnly）、`core/impl/TccTransactionRegistry.java`（:17-74）、
`api/ITccRecordStore.java`（:20-51）。

## 面

- `TccRecordStore`（INV-E1）：注入存储契约，全部状态写 CAS（0 行→
  ECasConflict）。
- 相位守卫（INV-E4）：`begin_try`/`finish_try`/`begin_confirm`/
  `finish_confirm`/`begin_cancel`/`finish_cancel` + 三个 Outcome 注入
  枚举；守卫闭集外 → EInvalidPhase。
- `end_async`（INV-E5）：优先级路由（CONFIRMING 半区强制 confirm →
  CANCELLING 半区强制 cancel → timeout+未定向 cancel →
  rollbackOnly/exec-failed 决策）；`do_cancel`/`do_confirm` 互斥守卫
  NoOp；`is_rollback_only`（null 脏分支跳过）。
- 保守聚合（INV-E6）：`aggregate_cancel`（BIZ > CANCEL_FAILED
  （含 TIMEOUT_FAILED 映射）> 未决→CANCEL_FAILED）、
  `aggregate_confirm`（cancelled 抛 EInvalidPhase；未决→
  CONFIRM_FAILED）、`cancel_all`/`confirm_all` 逐分支隔离驱动。
- `write_with_retry`（INV-E8）：首跳方向证据写 ≤3 非 CAS 重试。
- `TccRegistry`（INV-E9）：注入式会话内注册表（register/get/suspend）。
