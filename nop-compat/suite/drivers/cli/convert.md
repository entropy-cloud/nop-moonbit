# drivers/cli/convert.md — DSL 模型格式互转契约（cli convert 通道）

## §a 职责与外部边界

本 driver 覆盖 Nop 模型交换格式面的外部可见行为：把真实上游模型文件交给固定 Nop 参考实现的 `nop-kernel-cli convert`（KernelCliConvertCommand）实际执行，钉住转换产物的字节形态与确定性错误签名。转换面按模型注册表（register-model.xml 的 loaders）逐 fileType 组合可达：本通道实测可达 `record-mappings.xml ↔ record-mappings.yaml`（nop-record-mapping）、`dict.yaml → dict.xml`（nop-datav 字典）；`xdef` 仅 DSL XML 形态（→ 任意非 xml 目标类型为确定性 unsupported-transformation 错误）。不做的事：不触及 XNode/AST 方法集与内部 loader 类 API；不断言转换日志时间戳。

**通道实测（WI12，Nop commit `799ecd1e4fc9`）**：
- `convert <input> -o <output>`：输入/输出 fileType 按**文件名第一个点之后**的剩余部分解析（`demo.record-mappings.xml` → `record-mappings.xml`）；目标/来源类型无 loader/saver 组合时抛 `java.lang.IllegalArgumentException: unsupported transformation from <from> to <to>`，exit 1、无产物。
- kernel-cli 的 `xdef`/`xmeta` 只有 DSL XML loader/saver（`xdef`→`json` 即 unsupported transformation）；**xlsx 形态在本通道不可达**（kernel-cli 未注册 `record-mappings.xlsx` loader——live 验证 `nop.err.core.component.unknown-model-file-type`）；quarkus `nop-cli` jar 虽含 xlsx loader，但其 convert 失败形态 exit code 不可靠（异常仅记日志、进程 exit 0），不作为本契约 oracle——如实登记，xlsx 交换面不落 case。
- 同一输入重复转换字节级确定（WI12 实测两次转换 sha256 一致）。

## §b action 词汇与 step input/expected 形态

- `cli.convert`：转换一个模型文件（工作区在 gitignored `_tmp/nop-compat-record/<safe-case-id>/`，输入逐字节复制、运行后清理）。
  - `input.entry`：主输入文件（case 相对路径）；`input.params.to`：工作区内输出文件名——**必须携带已注册的完整多段后缀**（如 `out.record-mappings.yaml`）。
  - 执行通道：`java -jar nop-kernel-cli-*.jar convert <work-rel-entry> -o <absWorkRoot>/<to>`（cwd = Nop checkout）。
  - `expected` 文件：结构化结果 JSON `{exitCode, errorMessage, errorCodes, outputs:[{file, sha256, text}...]}`，comparator `json-normalized`。`outputs` 自动捕获工作区内**非输入**的全部产物（排序按相对路径）；`text` 为产物 UTF-8 全文（二进制产物 `text` 为 null、只留 `sha256` 字节钉）；`errorMessage` 为输出中首个行首 `<fqcn>(Exception|Error): <msg>` 确定性异常行（时间戳/绝对路径形态的日志行永不匹配）；`errorCodes` 为 `errorCode=<token>` 去重提取。成功形态 `errorMessage` 为 null、`errorCodes` 为空数组。

## §c 断言/codeChecks 适用面

`json-pointer-equals`（`/exitCode`、`/errorMessage`、`/outputs/0/file`、`/outputs/0/text` 全文）、`array-length`（产物数）、`exists`/`absent`、`error-code`（失败形态钉 `nop.err.*` 码）。`http-status`、`numeric-close`、`unordered-set-equals` 不适用。无本面 code check ID。

### §c.1 per-face 错误面判据（WI16 F-6，消除批内教义不一致）

一个 face 的 expected 是否钉 `errorMessage`（含 Java 异常类名 prose），按**该字段是否属于此 face 的外部可观察进程契约**逐 face 裁定，不用一条全局规则：

- **cli/convert face：可钉**。`nop-kernel-cli convert` 的异常行直接打印到 CLI 进程 stderr/stdout，`errorMessage` 就是 CLI 的外部输出形态（WI12 逐案裁决 + checks/README 在案，如 `error-unsupported-target-format` 钉 `java.lang.IllegalArgumentException: …`）。脆断代价已知：宿主异常类名随 quarkus 升级即失效——重录时按「重录必须语义审核」规则重审该形态即可，不构成教义违规。
- **db-migration/gen-migration face：排除 `errorMessage`**。该通道的错误经宿主日志框架输出（含时间戳/宿主路径/内部栈形态的宿主耦合 prose），不属于稳定的外部进程契约；FAIL 形态一律钉 `exitCode` + `errorCodes`（外部可观察进程契约），31 个确定性加载失败形态即此口径。
- **判据（未来 face 确定性选取）**：钉 `errorMessage` 当且仅当 错误文本经被测进程的**外部输出通道**（CLI stderr/stdout、HTTP 信封字段）原样可观察、且逐案在 checks/README 声明；错误经宿主日志/内部异常链间接可观察时排除 `errorMessage`、钉 exitCode+errorCodes（或 HTTP 错误码信封）。两 face 并存非不一致——各自的外部契约形态不同。

## §d requires/not-run 口径

前提：固定 Nop checkout + `nop-kernel/nop-kernel-cli/target/nop-kernel-cli-*.jar`（record-meta `cliJar` path+sha256 钉住，字节漂移 = error/oracle untrusted）+ java。缺一 → `not-run(host-unavailable)`；MoonBit 端无模型转换器 → `not-run(missing-capability)`。转换失败形态（非零 exit + errorMessage）是正常快照对照判定，不是 error。
