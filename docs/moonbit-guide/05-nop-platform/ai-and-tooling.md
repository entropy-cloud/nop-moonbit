# AI 子系统与开发者工具链

> 何时读我：要复用/移植 Nop 的 AI agent 能力、tree-sitter 运行时、lint/refactor/code-index 工具，或判断哪些工具适合用 MoonBit 重写时。
> 证据：`~/app/nop-entropy/docs-for-ai/01-repo-map/module-groups.md`、`03-modules/{nop-ai,nop-treesitter,nop-code,nop-git}.md`、源码目录。`[S]` 官方文档/源码。
> 已交付实现：本文上游研究面中 jq/code/ai 的可移植核心已落 `modules/nop-{jq,code,ai}`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.7）。

## 1. 地图

| 分组 | 模块 | 职责 | MoonBit 相关性 |
| --- | --- | --- | --- |
| AI 子系统 | `nop-ai/{api,core,agent,toolkit,tools,gateway,rag,shell,coder,code-analyzer,dsl-orm,codegen,dao,meta,service,web,app}` | LLM 调用、agent DSL、工具执行、MCP、RAG、shell 沙箱、网关 | 中 |
| MCP 宿主 | `nop-spring-mcp-server` | Spring AI 适配的 MCP server | 低 |
| 代码搜索 | `nop-tools/nop-rg`、`nop-find` | ripgrep 等价、模糊文件名查找（JDK 22+） | 低–中（宿主文件系统） |
| jq 引擎 | `nop-tools/nop-jq` | 纯 jq 1.7.1 查询引擎 | **高**（纯计算） |
| tree-sitter 运行时 | `nop-tools/nop-treesitter` | 纯 Java 再实现，200+ 语法以二进制 blob 加载 | **高** |
| AST lint | `nop-tools/nop-lint` | YAML 驱动、ast-grep 风格 pattern + XLang 动态检查 | **高** |
| 代码修改 | `nop-tools/nop-refactor` | 批量 pattern 改写 + 语义 rename（check/plan/apply/verify） | **高** |
| 字节码分析 | `nop-tools/nop-bytecode` | 编译产物缺陷发现（report-only） | 低（JVM 字节码） |
| 增量构建 | `nop-tools/nop-ib` | 增量编译/测试选择（javac 文件式编译 + 字节码闭包） | 低 |
| Git 工具 | `nop-tools/nop-git` | git 兼容 CLI + Java Git 门面 + 危险操作拦截 | 低（宿主） |
| 代码智能 | `nop-code/{core,flow,lang-*,codegen,service,cli,dao,meta,web,app}` | 多语言代码索引、执行流、死代码、图分析 | **高**（图 + 解析） |
| 开发调试 | `nop-dev-tools/{nop-api-debugger,nop-xlang-debugger,nop-xlang-debug-web,nop-actuator,nop-devtools-recorder}` | XLang 在线调试、录制回放、运行时内省 | 中 |

## 2. 最值得移植的部分

### nop-treesitter（纯 Java tree-sitter）
- 不加载 native 库，200+ 上游语法以 **二进制 blob** 数据加载，运行时用 Java 实现。
- MoonBit 侧已有 tree-sitter 绑定（`tonyfettes/tree_sitter`）和增量 CST 框架（`seam`/`loom`），见 `../01-parsing/parser-landscape.md`。
- 移植思路：语法 blob 是数据（可复用）；运行时算法（解析表、增量）是纯计算 → 适合 MoonBit。

### nop-lint
- 输入：源码 + YAML 规则；输出：findings。
- 核心是 **AST 模式匹配**（ast-grep 风格）+ 动态检查。
- MoonBit：`enum Pattern { Node(kind, children); Wildcard; ... }` + `match` 遍历 CST/AST；规则 YAML 用 `yaml.mbt` 解析。

### nop-refactor
- 四段契约：`check → plan → apply → verify`，这是很好的 MoonBit 命令模型（enum `RefactorPhase` + 状态）。
- 语义 rename 依赖符号解析 → 需要一个 MoonBit 的 scope/reference 实现（参考 `official/parser` 的 `untyped_cst`/`syntax`）。

### nop-jq
- jq 1.7.1 的查询语言：解析器 + 求值器 + JSON 值。纯计算，MoonBit 强项（JSON 已有）。

### nop-code
- 多语言代码索引 + 调用图/执行流/死代码。
- MoonBit：图算法（已有 `nop-graph` 对应）、语言适配器（每个语言一个 parser 前端）、变更分析（diff）。
- 这是“MoonBit 作为代码智能工具语言”的最佳试验场。

### nop-ai
- 可移植：agent DSL 模型、tool 协议接口（`IToolExecutor`/`IToolManager`）、MCP 工具模型、skill 目录、prompt/response 结构化解析。
- 不可移植：LLM HTTP 调用、channel 网关、扫码登录、shell 沙箱执行（宿主）。

## 3. 工具链对 MoonBit 的启示

这些工具本身就是“编译器/解析器/代码分析”类程序，恰好是 MoonBit 的目标场景：

- 解析（tree-sitter、jq、lint pattern）
- AST/CST 与符号表（refactor、code index）
- 图算法（调用图、依赖图、死代码）
- 代码生成（codegen）
- 命令行 + 文件系统（宿主）

一个现实的分工：**MoonBit 写核心分析引擎（wasm 库），宿主 CLI/文件系统/网络留给所在平台**。

## 4. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 MoonBit 里重写 git/文件系统 | 宿主能力用 FFI |
| 把 LLM HTTP 调用搬进 kernel | 只移植协议/DSL 模型 |
| 直接搬 JVM 字节码分析 | 换目标（wasm 字节码或源码级） |
| 重写整个 tree-sitter 运行时 | 复用语法 blob，先做子集 |
| lint 规则写死成 if 链 | 规则模式 + match |
| 忽略增量 | 参考 seam/loom 的事件流 |

## 5. 决策清单

- 是纯计算（解析、匹配、图、查询）吗？→ 适合 MoonBit 移植。
- 需要文件系统/网络/进程/git 吗？→ 宿主 FFI。
- 有现成 MoonBit 库吗？→ 先查 `~/ai/moonbit` 语料与 mooncakes。
- 有原项目测试/规则文件吗？→ 作为 golden 验收。

## 6. 证据

- `~/app/nop-entropy/docs-for-ai/01-repo-map/module-groups.md`（nop-tools 分组明细、nop-ai 分层）
- `~/app/nop-entropy/docs-for-ai/03-modules/{nop-ai,nop-treesitter,nop-code,nop-git}.md`
- `~/app/nop-entropy/nop-tools/`、`nop-ai/`、`nop-code/`
- MoonBit 侧：`../01-parsing/parser-landscape.md`、`../01-parsing/cst-and-incremental.md`
