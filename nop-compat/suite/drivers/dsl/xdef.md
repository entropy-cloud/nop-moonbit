# drivers/dsl/xdef.md — XDef DSL 校验契约

## §a 职责与外部边界

本 driver 覆盖 Nop XDef DSL 文件的外部可见**加载/校验**行为：把一个 xdef 文件（含 `x:extends` 继承）交给固定 Nop 参考实现的模型加载链（ResourceComponentManager / XDefinitionParser）实际解析，钉住其接受/拒绝结果。不做的事：不触及 XNode/AST 方法集或内部 Java API；不生成代码、不比较解析后的内部模型结构；不定义 xdef 语义本身（语义由 Nop 参考实现是唯一 oracle 的原则承载，owner §6）。孵化期执行通道为 `nop-compat/recorder/nop/` 的 cli driver（`nop-kernel-cli validate`）；迁移后归 `nop-compat-nop`。

## §b action 词汇与 step input/expected 形态

- `xdef.validate`：校验一个或多个 xdef 文件。
  - `input.entry`：主输入文件（case 相对路径；约定保留原 `_vfs/` 相对路径形态，如 `_vfs/test/xmeta-ext.xdef`，保证 x:extends 相对语义可复现）。
  - `input.params.files`：传给校验命令的 case 相对输入文件清单（默认 `[input.entry]`）；`input.params.verbose`：是否附加 `-v`（默认 false）。
  - 执行通道：driver 把输入逐字节复制进 Nop checkout 的 gitignored 工作区（`_tmp/nop-compat-record/<safe-case-id>/`，运行后清理），在 Nop checkout 下执行 `java -jar nop-kernel/nop-kernel-cli/target/nop-kernel-cli-*.jar validate <work-rel-paths> [-v]`；`/nop/schema/*.xdef` 等 base 文件经 jar 内置 classpath VFS 解析，case 输入不遮蔽内置 VFS，**不随 case 携带 base 副本**。
  - `expected` 文件：结构化结果 JSON `{exitCode, files:[{file,status}...], summary}`，comparator 用 `json-normalized`。`file` 归一为 case 相对路径（工作区前缀剥离），`status` 为命令逐文件打印的 `[OK]`/`[FAIL]`/`[ERROR]`，`summary` 为 `Validation completed:` 汇总行；日志时间戳等易变输出不入 expected。

  **全口径（WI10 扩充）**：validate 的完整外部语义 = 接受形态 + 拒绝形态。accept（`[OK]`、exit 0）钉住加载链接受语义（含 `x:extends` 经 classpath VFS 解析 base）；reject（`[FAIL]`、exit 1、summary 计数）钉住两类错误形态——**格式错**（非 XML/词法错误，XNode parse 失败）与**未知/缺失 base**（`x:schema` 指向不存在的元模型 → 加载链报错）。错误详情（异常类名/堆栈）走日志不入 expected；结构化结果只钉 exitCode/逐文件 status/summary 计数。多文件一次 validate 的逐文件 status 混合形态（同批 OK+FAIL）属正常外部输出，可直接落 case。

## §c 断言/codeChecks 适用面

本面可用的声明式断言子集：`json-pointer-equals`、`array-length`、`exists`、`absent`、`error-code`（对结构化结果 JSON 求值；`error-code` 语义通常不适用，除非未来契约给输出加错误码字段）。`http-status`、`numeric-close`、`unordered-set-equals` 不适用。无本面定义的 code check ID；能外部化的不变量一律落 expected 文件 + 断言。

## §d requires/not-run 口径

执行前提：固定 Nop checkout（case manifest/record-meta 钉 commit）+ 已构建的 `nop-kernel-cli` jar（`nop-kernel/nop-kernel-cli/target/nop-kernel-cli-*.jar`）+ `java` 在 PATH。缺 jar、缺 checkout 或 `git rev-parse` 失败 → `not-run`，reason `host-unavailable`；MoonBit 端尚无 XDef 加载器 → `not-run`，reason `missing-capability`（owner §7：not-run 不计通过）。校验失败（输出 `[ERROR]`/非零 exit）不是 not-run，而是正常快照对照下的 `pass`/`fail` 判定。
