# checks/ — dsl:orm#orm-minimal-cli-gap

无 codeChecks。

## 语义说明

- **输入**：`input/orm/minimal.orm.xml` 为**合成的**最小合法形态 ORM 模型（`orm` 根 + 单实体单列，`x:schema=/nop/schema/orm/orm.xdef`）。
- **channel-gap 口径**：`nop-kernel-cli` pom 无 nop-orm 依赖，validate 对 `orm.xml` 确定性报 `[FAIL]` + `nop.err.core.component.unknown-model-file-type`（WI11 三文件先例 + WI4 Phase 1 复测一致）。本 case 冻结**通道边界事实**（kernel-cli 未注册 orm 模型类型），非 DSL 语义错误；`[OK]` 形态阻塞于 kernel-cli 注册的人类批准（ISS-0054 open）。若未来注册，本 case 如实 fail 并触发 expected 重审。dsl:orm 需求单 cli 校验口径唯一 carrier = 本 case + drivers/dsl/orm.md。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`。
