# porting_verify/error_model

`docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md` §5 的 [V] 验证包（2026-12-26 由已消失的 `_tmp/error-model-scratch/` 迁移入库）。

- 重建依据：文档 §5 代码主干（域 suberror + ErrCtx 载荷 + Result 边界降级）与 §6 A-1…A-5 覆盖点；桩函数 `get_loc`/`get_param` 按「match 提取 ctx 字段」描述重建。
- 缺口：无。跨域宽化传播测试以 EqlError 构造值直接分类（等价于经 `raise Error` 签名传播后的 catch 结果）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/error_model`；`moon test --target all -p …`（2026-12-26 实测 5/5 × 四后端，exit 0）。
