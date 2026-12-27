# error — 结构化校验错误 + 显式收集器（INV-V1/V2）

`entropy-cloud/nop-validate/error` 是本 module 错误域：结构化 `ValidationError` + 显式
`ValidationCollector`（collect-all 缺省 / fail_fast 开关）+ nop-core error 域 raise 风格
桥接。组合 `nop-core/value` + `nop-core/error`。

## 职责

- **INV-V1 结构化错误**：`ValidationError{code,message,path}` 三字段独立可判（非字符串
  拼接，Evidence §4 设计要点 / §6 AI 错误表第一行正例）。
- **INV-V2 双模式显式化**：`ValidationCollector::new()` collect-all 缺省、
  `fail_fast=true` 首错即经桥接 raise（上游探针：ThrowValidationErrorCollector.addError
  = fail-fast、ListValidationErrorCollector = collect-all，两模式显式化对齐 Evidence §6）。
  可变状态以 Array 容器承载（struct mut 字段工具链不可用，WI5 先例）。
- **嵌套路径**：`push_path`/`pop_path` 前缀栈 + `full_path` 点分拼接（空段跳过、空栈
  pop no-op）。
- **桥接 API**（collector 汇总转换）：`to_err_ctx` → `ValidateErrCtx`（ErrCtx 同形面：
  code/status/seq/loc/params/biz_fatal/not_rollback，params 同为 `Map[String, nop-core
  Value]` 携带 count + 首错 code/path/message）；`raise_if_any` collect-all 显式检查点。
  **降级声明**：nop-core `ErrCtx`/`SourceLoc` 为 `pub struct`（字段私有、跨 module 不可
  构造）→ 桥接以同形子错误 `ValidateError::Failed(ctx~)` 承载，宽化 Error 域互通经
  `classify_widened`（归 `@error.ErrorKind::Other`）证明 raise 域一致；宿主侧 ErrCtx
  本体构造属 nop-core 内部面。
- **Evidence §4 草图向量**：`validate_required(value : T?, path~, errors~)` 泛型必填 +
  `validate_order`（customerId 必填 + total 非负，一次 collects 2 errors）逐字随迁。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 双模式收集器 | Throw/List 两 collector 类 | 单 collector + `fail_fast` 显式开关 | ✅ 语义保真（显式化） |
| fail-fast 抛出 | `NopException`（ErrCtx 域） | `ValidateError::Failed(ValidateErrCtx)` 同形 suberror | ⚠ ErrCtx 字段私有 → 同形承载 + classify 互通（降级声明） |
| 嵌套路径 | 属性路径字符串 | 前缀栈 + `full_path` | ✅ 语义保真 |
| 草图向量 | —（Evidence §4 设计稿） | `validate_required`/`validate_order` 测试向量随迁 | ✅ 逐字 |
