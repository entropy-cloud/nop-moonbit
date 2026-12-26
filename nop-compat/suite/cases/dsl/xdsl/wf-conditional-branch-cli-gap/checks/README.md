# checks/ — dsl:xdsl#wf-conditional-branch-cli-gap

无 codeChecks。

## 语义说明

- **输入**：`input/_vfs/nop/wf/examples/conditional-branch/v1.xwf` 为 Nop 上游真实 workflow 语料（HEAD 7154bbd9516a，逐字节复制，保留 `_vfs/` 相对布局）。
- **channel-gap 口径**：`.xwf` 模型类型仅在 nop-wf 模块 classpath 注册；nop-kernel-cli 与 quarkus 版 nop-cli 的 validate 均报 `nop.err.core.component.unknown-model-file-type`（WI10 双 jar 实测）。本 case 冻结的是**通道边界事实**（drivers/dsl/xdsl.md §a 显式标注），不是 DSL 语义错误；xwf 成功加载/执行语料由后续 server 面工作项承接。若未来 cli 注册 xwf 类型，本 case 如实 fail 并触发 expected 重审。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`、summary 计数。
