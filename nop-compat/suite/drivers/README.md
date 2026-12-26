# nop-compat suite/drivers/

每个 surface/feature 的跨语言 driver 语义契约（纯契约文档，非实现代码）。职责定义见 `docs/architecture/nop-compat-suite.md` §3.1；action 由本契约定义，runner 只实现 adapter。

## 契约文档格式（v1 冻结）

契约文档固定路径 `drivers/<surface>/<feature>.md`，必需小节如下（小节标题用 `## §a` … `## §d` 前缀形态书写）：

- **§a 职责与外部边界**：本 driver 覆盖的外部可见行为、不做的事（禁止触及内部 API/XNode/AST，范围见 `docs/architecture/nop-compatibility-scope.md`）。
- **§b action 词汇与 step input/expected 形态**：本 surface/feature 可用的 `action` 名单及每 action 的 `input`（root/entry/params）与 `expected` 文件形态、comparator 适用面（如 HTTP/GraphQL/RPC 的 `request.json`/`response.json` 通用信封）。
- **§c 断言/codeChecks 适用面**：八类声明式断言（`http-status`、`json-pointer-equals`、`exists`、`absent`、`error-code`、`array-length`、`unordered-set-equals`、`numeric-close`）中本面可用的子集与语义；本面定义的 code check ID 及其语义说明（有说明才允许 case 引用）。
- **§d requires/not-run 口径**：本面执行所需的外部依赖（host、数据库、固定版本工具等）；缺失依赖时按 owner §7 报 `not-run` + `reason`（`host-unavailable | unsupported-backend | missing-capability`），不算通过。

逐 surface/feature 的契约内容由 roadmap WI9/WI10/WI14 交付；本 WI 只冻结文档格式。
