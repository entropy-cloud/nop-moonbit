# Development Log - 2026-12-22

### 2026-12-22

- User decision: 深度分析 MoonBit 社区的 JSON/XML 解析与 tree-sitter 类解析器实现，考虑 XLang 移植；把调研写成 MoonBit 使用介绍材料；为 `moonbit-guide` 写 roadmap，分类编写惯用法文档（含 Java 生态对标）并建立高效索引，最后做深度审计。
- AI decision: 解析器生态按四条路线组织（手写 RD + 正则词法 / 解析器生成器 / tree-sitter / 增量 CST），每条给代表实现与证据路径，而不是罗列所有仓库。
- AI decision: `moonbit-guide` 按 `01-parsing`、`02-language`、`03-engineering`、`04-porting` 分类；索引同时提供任务路由、目录、登记表、关键词、阅读路径五种入口，避免“只有一棵树”。
- AI decision: 把 `docs/moonbit-guide` 加进 `tools/check-doc-references.mjs` 的 DOC_ROOTS，让新文档的内部链接和引用被机械校验（否则该目录是检查盲区）。
- AI decision: 冷启动缺口用可运行的 `examples/parser_walkthrough/parser.mbt`（词法→语法→AST→求值）补上，而不是再加一篇纯文字教程。
- Repeat: 多次把语料路径写成 `.../` 缩写，导致 `check-doc-references` 反复失败（5 次以上）→ 规则：文档里引用路径必须写完整，不写省略号；已在所有文档中替换。
- Audit: 第一轮深度审计 reject（无 blocking，4 major + 5 minor：无效命令、roadmap 基线过期、死路由、路径缩写、重复表、错误码描述、弃用 API、笔误、目录未登记）；已逐条修复并派发第二轮审计。
- Verification: `moon check --deny-warn` exit 0；`moon test --target all` exit 0（wasm 32、wasm-gc 31+1 unsupported、js 34、native 31+2 unsupported）；`check-doc-references` 与 `check-doc-timeliness` exit 0。细节见 `docs/moonbit-guide/index.md` 与 `docs/references/moonbit-guide-verification.md`。
- Bug/lesson assessment: 候选 lesson——“文档中的路径/计数必须机械可校验，且只保留一个 owner”。等第二轮审计结论后再决定是否写入 `docs/lessons/`。
- Audit round 2: `guide-auditor-2` 仍 reject，但明确“无 blocking，cold start 已闭环”，仅剩 roadmap 记账与 3 条 P2（Int/Int32 片段、索引描述串行、`.../` 残留）。3 条 P2 已修复。
- Bookkeeping: 新建 `docs/plans/moonbit-guide/2026-12-22-1200-moonbit-guide-corpus-plan.md` 与 `docs/audits/2026/2026-12-22-moonbit-guide-audit.md`；roadmap 写入两轮审计 receipt、`audit-rounds: 2`、勾选 WI1–WI9（9/11；WI10 等第三轮接受，WI11 delivery commit 待用户确认）。
- Follow-up: 第三轮确认审计 `guide-auditor-3` 已派发。
- Audit round 3: `guide-auditor-3` **pass**（记账、P2、机械门全部确认；cold start 闭环）。roadmap 勾选 WI10（10/11），`audit-rounds: 3`，`Deep Audit Record` 有 accepted `findings=none` receipt。唯一剩余 WI11 是 delivery commit（等用户确认）。
- Closure: M7 文档工作 WI12–WI39 全部交付并勾选。审计共 7 轮（第 4–7 轮见 `docs/audits/2026/2026-12-22-moonbit-guide-audit.md`），最后一轮 reject 但无 blocking，findings 已逐项修复并核验；协调者裁定收口，未再追加第 8 轮确认审计。剩余已知细节类差异记录在审计文档，不影响技术内容。
- Coverage: moonbit-guide 现有 49 个文件，覆盖 nop-entropy 的 37 个模块 owner doc 面与 54 个核心指南中的主要主题，以及 nop-app-erp / nop-app-iot 的技术栈。
- 更正说明（2026-12-26，exec-s01，per `docs/plans/standalone/2026-12-26-1520-status-truth-receipts-plan.md` Phase 3，日志 append-only、不改动任何旧条目）：`docs/logs/2026/12-21-moonbit-foundation.md` 的 `### 2026-12-21` 节中第 4–7 轮审计内容实际发生于 2026-12-22；权威记录以本文件的 `### 2026-12-22` 节（第 18 行 Closure 条目）与 `docs/audits/2026/2026-12-22-moonbit-guide-audit.md`「## 第七轮」为准。
