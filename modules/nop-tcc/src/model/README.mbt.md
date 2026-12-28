# nop-tcc/model

TCC 状态/记录模型闭面。契约来源：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
5b0e96ca2489a6df411df411fd9bd87d782e1d67149e2`
（逐行引用见包内 INV-T1~T6 注）：
`nop-tcc/nop-tcc-api/src/main/java/io/nop/tcc/api/TccStatus.java`
（:15-70 枚举体、:117-125 fromCode、:131-154 派生谓词）、
`api/ITccRecord.java`（:13-24）、`api/ITccBranchRecord.java`
（:15-43）、`core/impl/TccTransaction.java`（:25-46 包装、:478-481
isUndirected）、`api/TccErrors.java`（:27-29 CAS 冲突参数族）。

## 面

- `TccStatus`（INV-T1）：16 值闭集 CREATED=0…KILLED=15，`code`/
  `from_code`（越界 None 不抛）。
- 派生谓词（INV-T2）：`is_finished`（五终态）/`is_allow_confirm`/
  `is_in_transaction`/`is_rollback_only`/`is_cancelled`
  （**TIMEOUT_FAILED 不入列**，可再补偿）/`is_confirmed`。
- `TccRecord`/`TccBranchRecord`（INV-T3）：复合键记录闭集，**无 XID
  值对象**；status/branch_status 可空（脏数据口径）。
- `TccTransaction`（INV-T3）：initiator + driving_epoch 运行时包装。
- `TccError`（INV-T4）：ECasConflict/EInvalidPhase/EDirectionConflict/
  EUnsettledBranch/EWriteExhausted（构造子跨包只读→公开 helper）。
- `is_undirected`（INV-T6）：null/CREATED/TRYING/TRY_SUCCESS。
