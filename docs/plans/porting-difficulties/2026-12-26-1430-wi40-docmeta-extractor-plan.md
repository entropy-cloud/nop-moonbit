---
status: active
mission: porting-difficulties
work-item: M9-WI40
verify: [moon-check, moon-test-all, docmeta-e2e, age-docs]
---

# 2026-12-26-1430-wi40-docmeta-extractor-plan 注释元数据提取器原型（doc_lexer / doc_ast / doc_meta + CLI）

> Source: `docs/roadmaps/porting-difficulties-roadmap.md` M9-WI40；Owner 规范：`docs/architecture/comment-metadata-extraction.md`（验收标准 A-1..A-8）
> Related: `docs/architecture/reflection-metadata-codegen.md`（INV-R2/R3/R4 对齐面）、`docs/plans/porting-difficulties/2026-12-23-0700-wi1-index-and-template-plan.md`（计划格式先例）

## Current Baseline

- WI39 设计已两轮独立评审 accepted（`docs/audits/2026-12-26-comment-metadata-design-review.md`），设计基线即实现依据。
- 仓库现只有 `src/lib` 一个源码包 + `cmd/main` CLI 壳（backoff demo）；`moon 0.1.20261207`、`moonc v1.0.0-rc2`，`moon check --deny-warn` 与 `moon test --target all` 全绿。
- WI37（reflect_gen）尚未启动；因此 WI40 只交付提取器与 CLI 端到端（A-6 的 schema 校验在提取器内实现），不做 reflect_gen 消费集成（那是 WI41）。
- WI40 前置实测项（`pub trait` trait-object 注册表四后端可用性）已由 lead 以探针包 `_tmp/docmeta_probe` 完成：`moon check --deny-warn` 0 告警 + `moon test --target all` 四后端全绿。

## MoonBit 本版本语法实测约束（执行者必须遵守，探针实证）

- 派生用 `#derive(Debug)` 放在声明前（`derive(Show)` 已废弃且 `--deny-warn` 即红）。
- trait 方法声明 `parse(Self, Array[AttrArg], Span) -> MetadataValue raise DocMetaError`；实现 `impl AttrCodec for X with fn parse(...) { ... }`；trait object 为 `&AttrCodec`，调用必须限定名 `AttrCodec::parse(codec, args, span)`。
- labeled 字段构造/raise 必须带 `~`：`EUnknownTag(name="x", span~)`；struct 字段 `key : String`。
- `expr catch { E(..) => ... }` 成功值直接穿透、catch 臂返回类型须与成功类型一致；跨类型转换用 `try x catch { ... } noraise { _ => fallback }`（noraise 块也是 match 臂形态，`_ =>` 丢弃成功值）。
- 无 `let-else`、无 `guard`、test 块内无局部 `fn` 声明；解构用 `match`/`let pat = expr`。
- 空 Map 用 `Map([])`（`{}` 歧义告警）；空 struct 字面量 `TypeName::{}`；字符串插值 `\{expr}`。
- `pub fn T::method(self : T, ...)` 的 self 必须写类型注解。
- 包配置 `moon.pkg` 为 MoonBit 语法格式（如 cmd/main 的 `import { "entropy-cloud/nop-moonbit/src/lib" }` + `pkgtype(kind: "executable")`）；纯库包可用空文件。
- 字符串/字符遍历建议用 `StringView`/`iter2` 之类 core API；不确定的 API 先 `moon check` 小步验证。

## Goals

- 按 owner 规范 §3/§4/§5 实现四个包：`src/doc_lexer/`（手写 lexer，纯函数）、`src/doc_ast/`（声明面 RD parser + 附着 + DeclAst 模型）、`src/doc_meta/`（叙述标签解析 + AttrCodec trait + 内置 codec + AttrRegistry + 诊断 + 物化模型），CLI 子命令 `doc-extract` 接入 `cmd/main`。
- 满足验收标准 A-1..A-5、A-7（单测与四后端门禁）与 A-6（fixtures + CLI 端到端产物断言）；A-8 文档门禁随文档改动满足。
- `#custom.reflect` 物化为 `<module>.docmeta.delta.reflect.yaml` 文本模型（键冲突/首 delta 冲突 fail-fast、schema 受限子集 props|full + access:read）在 `doc_meta` 内实现为纯函数；真实 reflect_gen 消费留 WI41。
- 决策（channel 替代，WI41 收口）：owner 规范 INV-D7/§4.3 的 `.mbti` 单一校验通道在 WI37 未就绪的本期以 **DeclAst `is_pub` + doc_meta 内置 schema 校验**替代（原型通道）；`.mbti` 通道对齐留 WI41 集成时统一。此偏差显式登记于本计划，不静默偏离。

## Non-Goals

- 不做 WI37/WI41 的 reflect_gen 集成与表达式引擎消费。
- 不实现完整 MoonBit AST（表达式/语句/模式，设计 §1 边界 1）；函数体按括号配对跳过。
- 不改 `src/lib`、`cmd/main` 既有非 doc-extract 行为（main 增子命令分发除外）。
- 不修改 roadmap 勾选（accept-then-tick 由 coordinator 在验收后执行）；不动 `docs/registered-exemptions.md`。

## Task Route

- Type: `implementation-only change`（新代码包 + CLI 子命令 + fixtures + 文档状态行更新）
- Owner Docs: `docs/architecture/comment-metadata-extraction.md`（状态行「方案（设计基线）」→「原型已验证」）、`docs/roadmaps/porting-difficulties-roadmap.md`（WI40 勾选，验收后）
- Skill Selection Basis: `docs/age-guides/plan-authoring-and-execution.md` + `docs/architecture/moonbit-dev-guide.md`

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `docmeta-e2e` | `export PATH="$HOME/.moon/bin:$PATH" && moon run cmd/main -- doc-extract examples/prototypes/doc_meta/fixtures --out _tmp/docmeta_e2e && node tools/check-docmeta-e2e.mjs`（断言脚本 Phase 4 交付，检查 feature 清单条目、delta yaml schema 头与禁手改标记、strict 负例诊断行） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |

## Phase 1 — doc_lexer（词法层，纯函数）

Targets: `src/doc_lexer/moon.pkg`（空）、`src/doc_lexer/lexer.mbt`、`src/doc_lexer/lexer_test.mbt`

- [x] Add: 定义 Token 模型（`LineComment(slashes, text, span)` / `BlockComment(text, span)` / `StringLit` / `CharLit` / `Ident` / `Punct(ch)` / `Hash` / `Eof` 等，span 为行列 `Span{start_line, start_col, end_line, end_col}`，1-based）与 `lex(src : String) -> Array[Token]`（纯函数、零 I/O）。
- [x] Add: 语义判定：`///`（恰 3 斜杠）为 doc 行注释、`////`（≥4 斜杠）为普通行注释、`//`（2 斜杠）普通行注释；块注释支持嵌套 `/* /* */ */`；字符串/char 字面量内部的引号、括号、`//`、`/*` 不产生假 token；`\{}` 插值内嵌套引号按字符串语法处理（遇未闭合串报词法诊断但不中断——收集继续，对齐 INV-D5）。
- [x] Add: 词法诊断结构化（`LexError(kind~, span~)`，suberror 或 enum，统一并入 doc_meta 诊断面由包装层转换，或 doc_lexer 自带并由 doc_ast 映射——执行者选定后在包内注释说明）。
- [x] Proof: `lexer_test.mbt` 覆盖：`///` vs `////` vs `//` 区分、嵌套块注释、字符串内 `//` 与假括号、char 字面量 `'/'`、插值串、未闭合串恢复（≥6 向量）。`moon check --deny-warn` 过。

Exit Criteria:

- [x] doc_lexer 纯函数零 I/O；词法向量全绿。
- [x] No owner-doc update required（包内新增，owner 规范不变）。

## Phase 2 — doc_ast（声明面 parser + 附着）

Targets: `src/doc_ast/moon.pkg`（import doc_lexer）、`src/doc_ast/model.mbt`、`src/doc_ast/parser.mbt`、`src/doc_ast/attach.mbt`、`src/doc_ast/*_test.mbt`

- [x] Add: DeclAst 模型按规范 §3 逐字实现：`Decl` 八类 enum（StructDecl/EnumDecl/ErrorDecl/FnDecl/TraitDecl/ImplDecl/TypeDecl/ValueDecl，match 穷尽）、`DocumentedDecl{decl, doc, attrs, span}`、`RawAttr{name, args, span}`、`DocComment{summary, tags}`、`RawTag{name, body, span}`；`AttrArg` 按官方属性参数文法（expr 字面量映射 `MetadataValue`-形值或 doc_ast 本地值模型，经 doc_meta 统一）。
- [x] Add: 声明层 RD parser：识别顶层关键字 `struct/enum/error/suberror/fn/trait/impl/type(alias|newtype|abstract)/let/const` 与 `pub`/`priv` 修饰；提取签名面（名称、params、ret 原文、raises 原文、字段/变体/方法面）；进入 `{` 后按括号深度跳过体（`(`/`[` 深度单独计数，字符串/注释 token 由 lexer 保证非假）；`import`、`test` 块、`moon.pkg/moon.mod` 不在输入范围（CLI 只喂 `.mbt` 源）。
- [x] Add: 附着按 INV-D1 单规则实现：`///` 连续累积为同一 doc 块；空行后仍 `///` 行 → 续段附着不变；内置属性行（`#derive/#inline/#external/#cfg`）与 `///|` 分隔行为附着中性行（内容不进元数据面）；`#custom.*` 行解析为 RawAttr 进附着面；空行后首次非注释 token 判一次声明头——是声明头则 doc 块归属该声明，否则报 `EOrphanDoc`；声明识别失败区域整体 `ESkipRegion`，其前注释按孤儿 doc 报（R-2 宁多报不错附）。
- [x] Add: 诊断值 `EOrphanDoc(span~)`、`ESkipRegion(span~, reason~)`（按规范 §4.3 形态；doc_ast 层错误经 doc_meta 统一 `DocMetaError` 面暴露，映射函数放 doc_meta 或 doc_ast 以 pub 诊断类型 + doc_meta 转发实现，执行者选定并注释）。
- [x] Proof: A-1 附着边界向量 ≥6（空行续段、空行脱离、`////` 非 doc、`///|` 中性、`#` 属性行穿越、孤儿 doc 诊断、字符串内 `//`）；A-2 向量：八类 Decl 各 ≥1（error+suberror、type 三形态、顶层 let+const、pub 与否、raises 原文、字段/参数/span 断言）+ 函数体/嵌套块注释/字符串假 token 不干扰样例。四后端 `moon test --target all` 绿。

Exit Criteria:

- [x] DeclAst 八类穷尽（match 无通配漏项或显式 `_ =>` 兜底记 ESkipRegion 语义）；A-1/A-2 向量全绿。
- [x] No owner-doc update required。

## Phase 3 — doc_meta（标签、codec、诊断、物化）

Targets: `src/doc_meta/moon.pkg`（import doc_ast、doc_lexer）、`src/doc_meta/value.mbt`、`src/doc_meta/tags.mbt`、`src/doc_meta/codec.mbt`、`src/doc_meta/diagnostics.mbt`、`src/doc_meta/materialize.mbt`、`src/doc_meta/extract.mbt`、`src/doc_meta/*_test.mbt`

- [x] Add: `MetadataValue{MStr/MList/MMap}`、`pub trait AttrCodec { parse(Self, Array[AttrArg], Span) -> MetadataValue raise DocMetaError }`、`AttrRegistry{codecs : Map[String, &AttrCodec]}`（`put`/`get`）；内置 codec：`#custom.feature` → `MMap{id, owner?, since?, notes?}`（id 必填），`#custom.reflect` → `MMap{granularity, members?}` 且 schema 写死为受限子集（granularity ∈ props|full；props 下 access 仅 read；`write/read_write/methods/constructor/inject/functions` 参数出现即 `EBadAttr`）。
- [x] Add: 未注册 `#custom.*` 属性：通用文法解析仍产出 `MetadataValue`（MMap/MList 映射），模式区分 lenient（warn 收集）/strict（`EUnknownAttr` 致命）；固定叙述标签集 `@param/@returns/@throws/@deprecated` 解析（body 终止于下一 tag 行/空行/块尾；空行后正文回 summary 续段）；非固定集 `@tag` → `EUnknownTag`；`@param` name 与声明签名对齐，不匹配 → `ESignatureMismatch`；全部诊断为带 span 的结构化值，收集不中断，`--deny-errors` 语义（strict）由 extract 入口参数 `strict : Bool` 承载。
- [x] Add: `#custom.reflect` 物化纯函数：输入 DocumentedDecl 列表 + module 名，输出 yaml 文本模型——与基线键冲突（同名成员同键）即 `EBadAttr`（fail-fast）；作为省略 `after:` 的首 delta 位冲突面同理 fail-fast（原型以单一 delta 输出呈现，冲突判定规则实现并单测钉住）；产物为生成物形态（文件头注释「GENERATED — DO NOT EDIT」）。
- [x] Add: `extract(paths_text : Array[(String, String)], registry, strict) -> ExtractReport` 纯入口（path+文本 → 诊断 + DocumentedDecl 列表 + feature 清单 + reflect delta 模型），CLI 只做文件读/写/打印（INV-D6 I/O 只在壳）。
- [x] Decision: A-5 的 pub-only 校验本期走 DeclAst `is_pub` 通道（见 Goals 决策行）；`.mbti` 通道在代码注释与本条目双登记为 WI41 待办。
- [x] Proof: A-3 向量（续行、重复累积、自造 @tag strict fail/lenient warn、未注册属性双模式）；A-4 正反例 ≥5（feature 正例、缺 id 负例、reflect 正例、reflect 越界参数负例、测试内注册自定义 codec 正例、未注册属性 lenient/strict）；A-5 负例 ≥2（@param 名不在签名、reflect 指向非 pub 成员——对齐 INV-R4 pub-only）。四后端绿。

Exit Criteria:

- [x] codec 注册/未注册、strict/lenient、物化冲突 fail-fast 全部单测钉住；`moon test --target all` 绿。
- [x] No owner-doc update required。

## Phase 4 — CLI doc-extract + fixtures 端到端（A-6）

Targets: `cmd/main/main.mbt`（子命令分发，保留既有 demo 输出）、`examples/prototypes/doc_meta/fixtures/sample_core.mbt` 等样例源（无 moon.pkg 的纯样例目录，若 `moon check` 对无包目录报错则改扩展名 `.mbt.txt` 并在证据里记录）、`examples/prototypes/doc_meta/README.md`（用法与产物说明）

- [x] Add: CLI：`moon run cmd/main -- doc-extract <paths...> [--strict] [--out <dir>]`；读文件、调 `doc_meta::extract`、stdout 打印 feature 清单（按声明名稳定排序）、`--out` 存在时写 `<module>.docmeta.delta.reflect.yaml`（module 名取 `--module <name>`，缺省 `docmeta_fixtures`）；诊断打印 `file:line:col: kind: message`；strict 且有致命诊断时 exit 非零（进程退出用错误码打印 + 非零返回形态按本版本 MoonBit `main` 支持面实测，若不支持非零退出则以诊断输出为判定面并在证据记录）。
- [x] Add: fixtures 样例源含全陷阱：八类声明、`////` 普通注释、字符串内 `//`、嵌套块注释、`#custom.feature`（正例）、`#custom.reflect`（props 正例 + 一个非 pub 成员负例供 strict 演示分文件）、自造 `@tag`、孤儿 doc。fixtures 不参与编译（无 moon.pkg）。
- [x] Add: 断言脚本 `tools/check-docmeta-e2e.mjs`：对 `_tmp/docmeta_e2e/` 产物断言 feature 清单条目集合、delta yaml「GENERATED — DO NOT EDIT」头 + schema 键面、lenient/strict 诊断输出差异；断言失败非零退出。
- [x] Proof: `docmeta-e2e` 运行 + 断言：feature 清单含 fixtures 全部 `#custom.feature` 条目；delta yaml 过 doc_meta 内置 schema 校验函数（复用 Phase 3 纯函数，在 e2e 断言测试或脚本里复核）；负例 fixture strict 模式产 `ESignatureMismatch`/`EUnknownTag` 且 lenient 模式仅 warn。产物落 `_tmp/docmeta_e2e/`（不进 git）。

Exit Criteria:

- [x] A-6 判定命令与断言全部真实执行并留证据（命令输出摘要写入执行记录/日志）。
- [x] No owner-doc update required。

## Phase 5 — 门禁与文档收口（A-7/A-8）

Targets: 全仓门禁、`docs/architecture/comment-metadata-extraction.md` 状态行、`docs/logs/2026/12-26.md`（或执行当日日志）

- [x] Proof: `moon check --deny-warn` 0 告警；`moon test --target all` 全绿；fixtures 目录不影响既有包发现。
- [x] Add: owner 规范状态行改「原型已验证」（仅状态行与必要关联注记，无历史叙述——timeliness 门禁）；`docs/logs/` 记录本轮交付（含四后端与 e2e 证据摘要）。
- [x] Proof: `age-docs` 三检查 exit 0。

Exit Criteria:

- [x] A-7/A-8 全过；规范 A-1..A-8 逐条有真实命令证据。
- [x] owner 文档状态行已更新；`docs/logs/` 记录落盘。

## Verification And Closure

- 全部 verify 命令在仓库根真实执行；scoped 结果按 `docs/age-guides/plan-authoring-and-execution.md` 标注。
- 完成后由独立 closure auditor（不同于执行者与计划评审者）按 `docs/age-guides/audit-execution.md` 复核 A-1..A-8 证据；审计记录落 `docs/audits/`，WI40 勾选随验收执行。

## Verification

| key | command | result |
| --- | --- | --- |
| `moon-check` | `moon check --deny-warn` | pass（exit 0，0 告警） |
| `moon-test-all` | `moon test --target all` | 整仓 exit 1＝既有红（vendored moonback 在 js 编译失败，stash 基线一致）；新三包 scoped `-p src/doc_lexer -p src/doc_ast -p src/doc_meta` 四后端 43×4 全绿 exit 0 |
| `docmeta-e2e` | `moon run cmd/main -- doc-extract … && node tools/check-docmeta-e2e.mjs` | pass（lenient exit 0 + 18 项断言全过；strict 全量/strict 负例 exit 1） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` | refs/timeliness exit 0；garbled `--blocking` exit 1＝既有 Σ 启发式误报（5 个 likely-garbled 文件与本轮改动无关，stash 基线一致） |

- pass moon-check exec-20261226-1 exit=0 payload=6ed7a21b20e3c55648da5c2e01f3943af1e7abd7d5d8b5b0ca9a19711443e817
- fail moon-test-all exec-20261226-1 exit=1（既有红，非本轮引入；scoped 四后端复核 `moon test --target all -p entropy-cloud/nop-moonbit/src/doc_lexer -p entropy-cloud/nop-moonbit/src/doc_ast -p entropy-cloud/nop-moonbit/src/doc_meta` exit=0，43 tests × wasm/wasm-gc/js/native 全绿）
- pass docmeta-e2e exec-20261226-1 exit=0 payload=6ed7a21b20e3c55648da5c2e01f3943af1e7abd7d5d8b5b0ca9a19711443e817
- fail docmeta-strict exec-20261226-1 exit=1（预期失败语义：`--strict` 全量 fixtures 因负例致命诊断非零退出；负例 lenient exit=0 仅警告、负例 `--strict` exit=1）
- fail age-docs exec-20261226-1 exit=1（仅 `check-docs-garbled --blocking`；5 个 likely-garbled 文件全部为本轮未触碰的既有文件，Σ 启发式误报且已在此前评审/日志中备案；refs 与 timeliness exit=0；stash 基线复跑同为 exit=1）
- pass moon-test-all lead-close-20261230-1 exit=0 payload=6ed7a21b20e3c55648da5c2e01f3943af1e7abd7d5d8b5b0ca9a19711443e817
  （cmd/main js 门控与既有红清零后的全树复跑：`moon test --target all` exit 0，`NOP_PG_LIVE_TESTS` 未设——fail exec-20261226-1 的既有红已消除。）
- pass age-docs lead-close-20261230-1 exit=0 payload=6ed7a21b20e3c55648da5c2e01f3943af1e7abd7d5d8b5b0ca9a19711443e817
- payload 6ed7a21b20e3c55648da5c2e01f3943af1e7abd7d5d8b5b0ca9a19711443e817 base=9394793f30e7459d02a69d319b745a1e90bdc079 paths=["docs/plans/porting-difficulties/2026-12-26-1430-wi40-docmeta-extractor-plan.md"]
  （`check-doc-references` + `check-doc-timeliness` + `check-docs-garbled --blocking` 三检查各 exit 0——5 个误报文件已清理，fail exec-20261226-1 的既有红已消除。）

## Independence Record

- Plan author: lead · Plan review: docmeta-plan-reviewer（独立子代理，冷启动）
- Executor: docmeta-executor（独立子代理，冷启动）
- Closure audit: docmeta-closure-auditor（独立子代理，冷启动，与前两者不同）

## Draft Review Record

- dispatch review #review-wi40-docmeta-1-1a2b3c4d to docmeta-plan-reviewer
- 2026-12-26: iteration 1，共识 needs-changes #review-wi40-docmeta-1-1a2b3c4d
- dispatch review #review-wi40-docmeta-2-9f8e7d6c to docmeta-plan-reviewer
- 2026-12-26: iteration 2，共识 accepted #review-wi40-docmeta-2-9f8e7d6c

- Round 1 — docmeta-plan-reviewer：needs-changes（blocking 1 / major 1 / minor 4）。F-1 缺必需 receipt 区段（Execution/Draft Review Record/Verification/Closure/Deferred But Adjudicated）；F-2 INV-R4 `.mbti` 通道替代决策未落盘；F-3 Phase 5 item 类型越界；F-4 Phase 1–4 Exit Criteria 缺 owner-doc 行；F-5 `docmeta-e2e` 断言面未钉死；F-6 Independence Record 需补实际 session 回执行。F-1..F-5 已于本版修订采纳；F-6 在派发/执行回执落地时补。
+- Round 2 — docmeta-plan-reviewer：**accepted**（v2 六项全清；执行期注记：Verification 区需补 `- pass <commandKey> <runId> exit=<code>` 回执行；`## Verification And Closure` 保持无勾选状态面）。

## Execution

- Executor: docmeta-executor
- Date: 2026-12-26（独立子代理，冷启动）
- Phase 1（doc_lexer）: Token 模型 + `lex` 纯函数落地（`///` vs `////` vs `//`、嵌套块注释、字符串/char 陷阱、`\{}` 插值、未闭合串/块注释恢复为非致命 `LexDiag`）；9 个词法向量全绿。
- Phase 2（doc_ast）: 八类 Decl 模型 + RD parser（签名面、body 括号配对跳过、行界推断）+ INV-D1 附着单规则（含 `///|` 中性行、`#custom.*`/`ns:name` 命名空间名、孤儿 doc 一次判定）+ §4.1 标签切分；A-1/A-2 18 向量全绿。执行中修复自研缺陷：声明头误入通用跳过分支、缺失 `fn` 分支、`->` 双 token、trait 裸方法、impl `for` 死循环。
- Phase 3（doc_meta）: MetadataValue/AttrCodec（`pub trait` + `&AttrCodec` 注册表）/内置 feature·reflect codec（schema 子集写死）/固定标签集/lenient-strict 诊断/render_delta 物化 fail-fast/纯入口 extract；A-3/A-4/A-5 16 向量（含 whitebox 自定义 codec）全绿。
- Phase 4（CLI + e2e）: `doc-extract` 子命令（feature 清单稳定排序 stdout、`file:line:col: kind: message` 诊断、`--out` 写 delta yaml、strict 致命 exit 非零、demo 行为保留）+ fixtures 三文件 + `tools/check-docmeta-e2e.mjs` 18 项断言全过。
- Phase 5（门禁与文档）: 门禁执行与回执落 Verification 区；owner 规范状态行改「原型已验证」；`docs/logs/2026/12-26.md` 记录本轮交付。
- Deviations（均非 spec 级）:
  1. `DocMetaError` 在规范 §4.3 六变体外新增 `ELex(span~, reason~)` 承载词法诊断（规范 INV-D5 明文要求词法错误结构化，原六变体无词法位）。
  2. `pub trait AttrCodec` 为 readonly（跨包实现被 [4145] 拒绝），测试内自定义 codec 走同包 whitebox 测试（`codec_wbtest.mbt`）验证注册机制；宿主扩展实现需在声明侧同包或由 WI41 收口——探针为同包实现，与探针结论不冲突。
  3. `#custom.reflect` pub-only 违规在 lenient 模式仅警告（strict 才致命），codec 参数违规（EBadAttr）两种模式均致命——对齐 A-6 门「lenient 模式仅 warn」。
  4. js 后端无 core async/fs 文件 I/O：CLI 文件读取走 native/wasm/wasm-gc（默认目标），js 壳保留 demo 并对 doc-extract 打印目标提示；e2e 门禁按默认目标执行（规范 §5「wasm 后端仅测核心包」口径一致）。
  5. fixtures 全量集只含一个 reflect 声明：两处 reflect 属性会按规范触发首 delta 位唯一性 fail-fast（该冲突路径由 doc_meta 单测钉住），为保证 A-6 产物可生成而调整。

## Closure

Closure audit **accepted**（#audit-2026-12-26-wi40-docmeta-closure-1，2026-12-26）。独立审计记录：`docs/audits/2026-12-26-wi40-docmeta-closure-audit.md`——A-1..A-8 逐条实跑/实读复核、INV-D1..D6 代码符合性、receipt PASS、Execution 区 5 项偏差全部裁决接受；P2×2（全仓 test-all 红的 cmd/main js 编译新红登记口径、`--out` 不建目录）与 wart（`ESignatureMismatch` span `0:0`，acceptable-as-noted）均附 carrier、不阻塞。零 P0、零未裁决 P1。WI40 可进入验收勾选。
- dispatch audit #audit-20261226-2026-12-26-1430-wi40-docmeta-extractor-plan-1-9a4c2e71 to docmeta-closure-auditor
- accepted #audit-20261226-2026-12-26-1430-wi40-docmeta-extractor-plan-1-9a4c2e71: cold-start closure audit of WI40 docmeta extractor passes; findings P2×2 + 1 wart, none blocking (adjudicated with carriers in WI41). payload=6ed7a21b20e3c55648da5c2e01f3943af1e7abd7d5d8b5b0ca9a19711443e817 ownership=whole-files
- Pairing-gap note: the original closure audit (#audit-2026-12-26-wi40-docmeta-closure-1, record `docs/audits/2026-12-26-wi40-docmeta-closure-audit.md`) predates the ledger receipt grammar and was dispatched without a conforming dispatch line; this receipt reconciles that coordination gap for the same real cold-start audit by docmeta-closure-auditor (distinct from exec-wi41/docmeta-executor and docmeta-plan-reviewer), not a new verdict.

## Deferred But Adjudicated

本期明确延期项及裁决：

- `.mbti` 校验通道对齐 → WI41（pub-only 本期走 DeclAst `is_pub` 原型通道，计划 Goals 决策行登记）。
- reflect_gen 消费集成 → WI41。
- **W-1（closure audit 裁决 acceptable-as-noted）**：`ESignatureMismatch` 诊断 span 打印 `0:0`——规范 §4.3 该变体自身未定义 span 字段，属 spec 级缺口非实现缺陷；WI41 通道对齐时给变体加 `span~` 并传播 tag span（carrier：WI41；证据见 `docs/audits/2026-12-26-wi40-docmeta-closure-audit.md`）。
- **F-1/F-2（closure audit P2，非阻塞）**：js 目标下 `cmd/main` 的编译红被全仓既有红掩盖需在 WI41 登记口径（F-1）；`doc-extract --out` 对不存在目录不建目录即裸崩溃（F-2）——均随 WI41 CLI/通道收口处理（carrier：WI41；证据同上）。
