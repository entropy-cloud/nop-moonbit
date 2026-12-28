# src/model — GraphIR 图模型面

上游只读探针锚：`nop-stream/nop-stream-core/src/main/java/io/nop/stream/core/model/`（graph/ 17 文件 + model 纯契约 4 文件）@5b0e96ca。

- 图模型 structs（GraphIR/GraphNode/GraphStream/EdgePartitioning/KeyingSpec/
  WindowSpec/JoinSpec/GraphSourceSpec/GraphSinkSpec/GraphStateDecl/
  GraphPatternSpec/GraphRequirement 21 值/GraphStateScope 5 值）+
  JoinType/JoinMatch/JoinSideRecord（INV-M7/M8）。
- 指纹：`fingerprint_of` = SHA-256(canonicalJson(hash_face))（ir-fp-4），
  手写哈希+键序 canonical JSON（INV-M2/M3）；`diff_summary` 结构差异摘要。
- 派生：`derive_ir`（stateName=id-后缀六族 + 需求派生，声明序 canonical）
  （INV-M4）；合同：`validate_state_decls`/`validate_requirements`
  typed fail（INV-M6）；分类：`classify_param`/`structural_whitelist`
  fail-closed（INV-M7）。
- `insertion_sort`：包内确定性排序（内建 Array::sort 误排序复现规避）。
