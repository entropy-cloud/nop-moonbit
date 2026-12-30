# checks/ — dsl:xlang#xrun-unknown-tag-attr-cli-gap

无 codeChecks。

## 语义说明

- **输入**：`input/xrun/bad-attr.xrun` 为**合成的** XML 良构 `.xrun` 脚本（合法 `c:script` 根 + 未注册属性 `bogusAttr`）。
- **channel-gap 口径**：同上（xlang 求值面无通道，ISS-0054 open）。本 case 冻结 xpl 装载通道对未知标签属性的 reject 形态：`[FAIL]`、exit 1、确定性错误码 `nop.err.xlang.xpl.unknown-tag-attr`（allowedNames=[lang, args, returnType]，日志面观察值，不入 expected）。
- **断言**：`/exitCode=1`、`/files/0/status="FAIL"`。
