# nop-entropy / nop-chaos-flux → MoonBit 移植候选分析

> 日期：2026-12-22
> 方法：对两个仓库做结构分析（模块布局、Java/TS 文件数与行数、测试规模、包内容抽样），按「MoonBit 适配度」排序。
> 这是结构性评估，不是逐行代码审计；行数来自 `find ... | wc -l` 实测，具体模块的结论注明了抽样依据。

## 1. 为什么要挑着移植

MoonBit 的强项是：ML 系类型系统、带 GC 的值语义、多后端（wasm / wasm-gc / js / native）、适合写解析器/编译器/解释器/数据转换/CLI。
它的弱项也很明确：没有成熟 UI 框架，没有 JVM 生态（Spring、JDBC、Netty、反射/IoC），并发与 OS 集成仍依赖宿主。

所以「最适合」的判据不是模块大小，而是：

| 判据 | 权重 | 说明 |
| --- | --- | --- |
| 纯计算、无宿主平台依赖 | 25% | 不碰 DOM / JVM / Spring / JDBC / 线程池 |
| 算法核心价值 | 25% | 有可复用的解析、求值、合并、图算法、状态机 |
| MoonBit 能力匹配 | 20% | 值语义、模式匹配、泛型/trait 能直接表达 |
| 可验证性 | 15% | 原仓库有测试/golden 数据，可做移植验收 |
| 规模可承受 | 10% | 能切成 2–6 个 phase 的增量 |
| 与 AI 开发工作台协同 | 5% | 对 `nop-moonbit` 的知识库/工具链有用 |

## 2. 结构画像（实测）

### nop-entropy（Java，24,375 个 `.java` 文件）

| 模块 | 文件 | Java 行数 | 性质 |
| --- | --- | --- | --- |
| `nop-kernel/nop-xlang` | 1,018 | 145,025 | 语言栈：parse / ast / compile / exec(VM) / scope / xdef / delta / xpath / expr |
| `nop-kernel/nop-core` | 881 | 97,273 | 基础库：`lang/{ast,json,xml,sql,eval}`、集合、i18n、类型、反射 |
| `nop-kernel/nop-commons` | 493 | 65,562 | 通用工具（含 JVM 相关部分） |
| `nop-kernel/nop-api-core` | 403 | 32,637 | API/运行时契约 |
| `nop-kernel/nop-xlang-java` | 91 | 12,161 | XLang → Java 代码生成 |
| `nop-kernel/nop-dataset` | 65 | 4,008 | 数据集模型 |
| `nop-kernel/nop-jpath` | 36 | 3,154 | JSONPath |
| `nop-kernel/nop-codegen` | 55 | 4,463 | 代码生成模型 |
| `nop-format/nop-excel` | 364 | 45,057 | Excel 解析/生成 |
| `nop-format/nop-ooxml` | 173 | 37,697 | OOXML（docx/xlsx/pptx） |
| `nop-format/nop-record` | 171 | 22,101 | 记录/表格模型 |
| `nop-format/nop-pdf` | 174 | 21,166 | PDF |
| `nop-stream/nop-stream-core` | 838 | 130,601 | 流计算内核（DAG、算子、窗口、CEP） |
| `nop-stream/nop-stream-runtime` | 492 | 111,420 | 流运行时/调度 |
| `nop-stream/nop-stream-sql` | 63 | 10,887 | 流 SQL |
| `nop-rule/nop-rule-core` | 48 | 5,336 | 规则引擎 |
| `nop-graph/nop-graph-core` | 20 | 3,085 | 图算法 |
| `nop-wf/nop-wf-core` | 121 | 19,189 | 工作流状态机 |
| `nop-report` | 283 | 44,463 | 报表模型/渲染 |

### nop-chaos-flux（TypeScript/React monorepo）

实测：非测试源码 **212,178 行 `.ts` + 113,419 行 `.tsx`**，测试 **426,091 行**（测试比源码还多，是移植验收的宝贵资产）。

纯 TS（无 JSX）且测试厚的包：

| 包 | 源码行 | 测试行 | 性质 |
| --- | --- | --- | --- |
| `flux-runtime` | 20,032 | 40,136 | 运行时引擎：scope、生命周期、校验、async data、插件 |
| `flux-core` | 11,706 | 9,072 | schema/AST、JSON merge、类型、诊断 |
| `flux-compiler` | 9,142 | 13,561 | Flux DSL 编译器 |
| `flow-designer-core` | 6,200 | 4,224 | 流程图核心（图/布局算法） |
| `spreadsheet-core` | 5,148 | 4,233 | 表格公式、依赖图、重算 |
| `flux-formula` | 3,849 | 3,858 | 公式/表达式引擎 |
| `flux-action-core` | 2,835 | 5,739 | action 分发核心 |
| `report-designer-core` | 2,540 | 2,740 | 报表设计模型 |
| `word-editor-core` | 1,994 | 3,341 | Word 文档模型 |
| `page-designer-core` | 1,809 | 2,275 | 页面设计模型 |
| `flux-print-core` | 1,574 | 1,361 | 打印模型 |
| `flux-xlang-debug` | 1,318 (+711 tsx) | 1,573 | XLang 调试 |
| `editor-core` | 786 | 801 | 编辑器核心 |
| `flux-renderers-ai/src/engine` | 2,435 | — | 框架无关的 AI 消息引擎 |
| `flux-renderers-ai/src/adapters` | 2,047 | — | 适配器 |

对照：`flux-react`、`ui`、`flux-renderers-*` 主要是 `.tsx`（React/DOM），不适合整体移植。

## 3. 分级结论

### S 级：最适合移植（纯计算、MoonBit 强项、有测试可验收）

| # | 候选 | 来源 | 规模 | 为什么最适合 |
| --- | --- | --- | --- | --- |
| S1 | **XLang 核心**：`parse` / `ast` / `expr` / `scope` / `compile` / `exec` / `xdef` / `xpath` / `delta` | nop-entropy `nop-kernel/nop-xlang`（145k 总，可移植子集约一半） | 大，需切片 | 这是「语言实现」：词法/语法、AST、作用域、编译到可执行结构、解释执行。MoonBit 的代数数据类型 + 模式匹配正是为此而生；`exec` 目录本身就是一棵 `Executable` 类层次，天然变成 MoonBit enum/struct。`delta`（结构合并）是 Nop 独有的算法资产。 |
| S2 | **core 纯子集**：`lang/json`、`lang/xml`、`lang/ast`、`lang/eval`、集合、i18n dict | nop-entropy `nop-kernel/nop-core` | 约 20–30k 可移植 | 基础数据结构 + JSON/XML 处理是每个 MoonBit 应用都要的；`lang/json` 已经有 Delta/Handler 体系，和 S1 的 delta 共用语义。 |
| S3 | **文档格式解析器**：`nop-ooxml` / `nop-excel` / `nop-record` / `nop-pdf` / markdown-ext / svg | nop-entropy `nop-format/*` | 每模块 20–45k | 字节/文本解析是 MoonBit 的舒适区，wasm 里跑解析器是最自然的落点；每个模块边界清晰、可独立交付。 |
| S4 | **Flux DSL 引擎**：`flux-core` + `flux-compiler` + `flux-formula` + `flux-action-core` | nop-chaos-flux | 27.5k 源码 + 32k 测试 | 与 S1 同族（schema → 编译 → 求值），但已经是 TS、测试极厚、和 nop-chaos 直接相关。可以作为「MoonBit 版 kernel + TS 宿主」的第一批。 |
| S5 | **spreadsheet-core** | nop-chaos-flux | 5.1k + 4.2k 测试 | 公式求值 + 依赖图 + 增量重算，是典型的「小核心、大价值」；MoonBit 的不可变数据结构与 pattern matching 很适合。 |
| S6 | **flow-designer-core** | nop-chaos-flux | 6.2k + 4.2k 测试 | 图算法、布局、拓扑排序，纯计算且无 UI。 |
| S7 | **小型纯引擎**：`nop-jpath`、`nop-graph-core`、`nop-dataset`、`nop-rule-core`、`nop-codegen` | nop-entropy | 3–5k each | 每个都能在 1–2 个 phase 内完成，适合做为 MoonBit 移植的第一批练手项目和基础设施。 |

### A 级：可移植，但需要宿主边界或只取核心

| # | 候选 | 说明 |
| --- | --- | --- |
| A1 | `flux-runtime` 的核心：scope、生命周期、校验、async-data（约 20k 中的一半） | 与 React 渲染契约耦合，需先抽掉 renderer 接口；可作为 wasm kernel 的调度层。 |
| A2 | `report-designer-core` / `word-editor-core` / `page-designer-core` / `editor-core` / `flux-print-core` | 文档模型与命令栈是纯逻辑；渲染层留在 TS。 |
| A3 | `flux-renderers-ai/src/engine` + `adapters` | 框架无关的消息引擎；LLM I/O 用宿主 FFI。 |
| A4 | `nop-wf-core` | 工作流状态机核心；持久化/调度留在 Java 宿主。 |
| A5 | `nop-stream-core`（130k）/ `nop-stream-sql` | 计算引擎本身很纯，但规模大、并发模型（线程/背压）与 MoonBit 的 async 语义需要重新设计；建议先移植窗口/算子/DAG 的小切片。 |
| A6 | `nop-report` 的模型与布局计算 | 渲染依赖字体/POI，模型层可移植。 |
| A7 | `flux-i18n` / `nop-i18n` | 纯数据 + 查表，简单但价值中等。 |
| A8 | `nop-debugger`（11.9k 纯 TS） | 调试协议/状态机可移植；依赖浏览器 DevTools 的部分不可。 |

### B 级：只能抽取其中的纯逻辑，整体不适合

- `flux-renderers-*`、`flux-react`、`ui`、`theme-tokens`、`tailwind-preset`：React/DOM/CSS 是宿主层。正确做法是把其中的校验、数据变换、布局、调度算法抽到 MoonBit kernel，由 TS 渲染层调用。
- `nop-format` 的 `nop-canvas2d` / `nop-chart-echarts` / `nop-mermaid`：依赖 JS 绘图/浏览器。
- `nop-ai`：提示词/agent 逻辑可以移植，但网络与模型调用必须走宿主。

### C 级：不建议移植（JVM/服务/平台绑定）

`nop-auth`、`nop-cluster`、`nop-job`、`nop-message`、`nop-network`（Netty）、`nop-persistence`/ORM/DAO/JDBC、`nop-spring`、`nop-quarkus`、`nop-ioc`（反射 + 依赖注入）、`nop-web`、`nop-duckdb`、`nop-frontend-support`，以及 `flux-test-server`（Node + Chrome）、`flux-react`、所有 `.tsx` 渲染器。

## 4. 推荐移植顺序

前置：`nop-moonbit` 已有可验证的 MoonBit 工具链与 AI 开发指南（G1–G30）。

| 波次 | 内容 | 验收 |
| --- | --- | --- |
| Wave 1（基础设施） | S7 五个小引擎 + S5 spreadsheet-core | 每个模块：MoonBit 测试 + 从原仓库移植的 golden 用例 |
| Wave 2（Flux kernel） | S4：flux-formula → flux-core → flux-compiler → flux-action-core | 复用原 TS 测试向量（426k 行测试是大礼包） |
| Wave 3（XLang 语言栈） | S1 的 lexer/parser/AST/expr/scope → compile → exec | 用 `nop-xlang-java-e2e` 的脚本做行为对照 |
| Wave 4（文档/数据） | S3 的 ooxml → excel → record；A5 的 stream 小切片 | golden 文件（xlsx/docx/pdf）+ 差异对比 |

每波次都应该是一个独立的 roadmap（AGE 格式），一个 work item 对应 2–6 个 phase 的 plan。

## 5. 风险与前置条件

1. **并发模型差异**：`nop-stream` / `nop-wf` 依赖 Java 线程与调度器；MoonBit 的 async 是结构化并发，需要重新设计背压与调度，不是逐行翻译。
2. **FFI 边界**：JVM 侧只能通过 wasm 组件/进程边界调用；没有 JDBC/反射。移植前要先确定「MoonBit kernel 由谁调用」。
3. **没有 UI 生态**：所有 `.tsx` 渲染器保持 TS；MoonBit 只做 kernel。
4. **规模**：`nop-xlang` 145k 行不能一次搬完，必须按 S1 的子包切片，每片独立验收。
5. **工具链仍在 RC**：`moonc v1.0.0-rc2`，语法/标准库会有变化，指南需随工具链更新。
6. **测试移植成本**：原测试是最大资产也是最大工作量，需要自动化搬运（脚本 + golden 对比）。

## 6. 一句话结论

**最值得先做的是「语言与 DSL 内核」：nop-entropy 的 `nop-xlang` 核心 + nop-chaos-flux 的 `flux-core/flux-compiler/flux-formula`。**
它们都是「解析 → AST → 编译 → 求值」同一条流水线，MoonBit 的类型系统和多后端能力正好匹配；而 Excel/OOXML 解析器、spreadsheet-core、flow-designer-core 是低风险、高确定性的第二梯队。
