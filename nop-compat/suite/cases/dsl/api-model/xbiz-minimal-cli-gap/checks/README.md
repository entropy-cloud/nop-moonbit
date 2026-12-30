# checks/ — dsl:api-model#xbiz-minimal-cli-gap

无 codeChecks。

## 语义说明

- **输入**：`input/xbiz/minimal.xbiz` 为**合成的**最小合法形态 BizModel（`biz` 根 + 单 obj 单 action，`x:schema=/nop/schema/biz/xbiz.xdef`）。
- **channel-gap 口径**：xbiz 模型类型未在 kernel-cli classpath 注册，validate 确定性报 `[FAIL]` + `nop.err.core.component.unknown-model-file-type`（WI11 orm/xbiz 三文件先例 + WI4 Phase 1 复测一致）。channel-gap 冻结，非 DSL 语义错误；`[OK]` 形态阻塞于人类批准（ISS-0054 open）。
- **dsl:xbiz 需求单 carrier**：xbiz 不新建独立契约（WI4 Phase 1 裁决：双源重复），需求单 cli 校验口径项落本 case（api-model 契约名下），语义/操作面口径由 WI11 既有投影两例（`graphql:Query#xbiz-active-findpage`、`http:REST#xbiz-active-findpage`）承载。唯一 carrier = drivers/dsl/api-model.md + 本 case + parity-wi4 计划。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`。
