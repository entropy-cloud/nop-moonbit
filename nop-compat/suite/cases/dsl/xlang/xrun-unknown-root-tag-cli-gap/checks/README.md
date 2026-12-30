# checks/ — dsl:xlang#xrun-unknown-root-tag-cli-gap

无 codeChecks。

## 语义说明

- **输入**：`input/xrun/bad-root.xrun` 为**合成的** XML 良构 `.xrun` 脚本（根标签 `c:not-a-script`，未在 xpl 词汇注册）。
- **channel-gap 口径**：`dsl:xlang` 的求值面当前无确定性外部产物通道（WI4 Phase 1 裁决：quarkus `nop-cli run` exit 0/stdout 0 字节、`-o` 不落产物；求值通道扩展需人类批准，ISS-0054 open）。本 case 冻结的是 `.xrun` 输入经 **xpl 装载通道**（kernel-cli validate，fileType `xrun` 已注册，`NoneXplModelLoader`）的 **reject 形态**：未知根标签 → `[FAIL]`、exit 1、确定性错误码 `nop.err.xlang.xpl.not-allow-unknown-tag`（错误详情走日志不入 expected）。显式标注 channel-gap：不伪装成求值语义断言。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`、`/files/0/file` 路径归一。
