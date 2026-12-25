# 01-verify-normative-claims-with-the-compiler

> Date: 2026-12-21
> Severity: medium（错误的规范性文档会直接误导后续 AI 会话）

## 场景 / Scenario

`docs/architecture/moonbit-dev-guide.md` 第一版由“记忆 + 官方文档片段”写成。独立闭包审计逐条编译后发现 4 条 blocking 事实错误：

- `map["port"] catch { ... }`：Map 缺 key 是 panic，不是 raise；
- `@strconv.parse_int`：`strconv` 包存在但为空，正确 API 是 `@string.parse_int`；
- “修改结构体字段不需要 `mut`”：错，字段必须在声明处写 `mut`；
- `fn max_of[T : Compare]`：泛型参数必须在函数名之前（`fn[T] max_of`）。

另外 `#external type X` 单行写法、空 trait“自动实现”也与编译器实际行为不符。

## 根因 / Root Cause

- 文档是“二手证据”：官方文档可能落后于编译器（空 trait 就是例子），记忆更不可靠。
- 写作时只验证了脚手架里已有的样例，没有把指南里的每个规范性片段当成待编译代码。
- 机械门只检查 Markdown 引用，不检查代码片段能否编译。

## 正确做法 / Correct Practice

- 指南里的每个代码片段先放进 `examples/` 或临时包，用 `moon check --deny-warn` + `moon test` 编译通过后再写进文档。
- 无法在本地验证的规则显式标 `[U]`，不要写成肯定句。
- 官方文档与编译器冲突时，记录两者并以实测为准（例：空 trait）。

## 判定规则 / Decision Rule

**规范性代码片段在写入文档前必须有编译/运行证据；一条规则的证据要么在验证表里，要么显式标注未验证。**
复盘时先问：“这条断言我亲自跑过吗？”而不是“文档里是这么写的吗？”
