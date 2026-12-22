# 2026-12-22 moonbit-guide 深度审计记录

> 对象：`docs/moonbit-guide/`（索引 + 介绍 + 22 篇内容文档）与 `docs/roadmaps/moonbit-guide-roadmap.md`
> 审计者：独立子代理 `guide-auditor`（第一轮）、`guide-auditor-2`（第二轮）

## 第一轮 `#audit-2026-12-22-moonbit-guide-1-5d1c7e90`

Verdict: **reject**（无 blocking；4 major + 5 minor）

| # | 严重度 | 问题 | 处置 |
| --- | --- | --- | --- |
| 1 | major | `parser-generators.md` 中 `moon runwasm` 不是有效命令（实测 `no such subcommand`） | fixed → `moon run --target wasm` |
| 2 | major | roadmap 基线过期、WI 未勾选、`docs/plans/moonbit-guide/` 为空、无当日日志、WI4 的 `README.md` 不存在 | fixed（本轮补计划、日志、README；勾选见 roadmap） |
| 3 | major | `00-introduction.md` 路由到不存在的 `02-language/collections-and-strings`；索引说明过期 | fixed → 指向 `strings-bytes-json-xml.md`，删除过期说明 |
| 4 | major | 证据路径用 `.../` 缩写，不可解析 | fixed → 全部改为完整路径（目录内 `grep '.../'` 零命中） |
| 5 | minor | `parser-landscape.md` 与 `xlang-porting.md` 重复 XLang 规模表 | fixed → 只保留在 `xlang-porting`，另一处改为链接 |
| 6 | minor | `debugging.md` 的 G27 行现象/修法相同；E4086 描述与实测不符 | fixed → 拆行并改正 |
| 7 | minor | `performance.md` 用已弃用的 `StringBuilder::new()` | fixed → `StringBuilder()` |
| 8 | minor | `cst-and-incremental.md` 有 “secret” 笔误 | fixed |
| 9 | minor | `docs/index.md` 的 Directory Roles 未登记 `docs/moonbit-guide/` | fixed |

审计者另抽查 10 条断言，全部与编译器一致（G14/G6/G27/G7/G26/G10/G25/G28/G23/G29），并确认 G15、`Int`=`Int32`、`Float`≠`Double`、`Json::empty_object`、Int32 回绕、Map 插入序、切片 clamp。

冷启动结论：可完成“选路线 → 建包 → 写解析器/移植 → 测试”，但缺可运行解析器样例 → 已新增 `examples/parser_walkthrough/parser.mbt` 与 `01-parsing/parser-walkthrough.md`。

## 第二轮 `#audit-2026-12-22-moonbit-guide-2-a83f4b16`

Verdict: **reject**（无 blocking；仅 roadmap 记账未闭合）

- 处置核对：9 条中 8 条 fixed，1 条 partial（roadmap 勾选/审计记录/`audit-rounds`）。
- 新 P2：① `parser-walkthrough` 文档片段写 `Int` 而源码是 `Int32`（`Int` 是别名）；② 索引对 `parser-walkthrough` 的描述与 `parser-landscape` 串行；③ `moonbit-research.md` 第 9 行仍有 `.../`。
- 以上三条已修复；roadmap 记账在本记录与 roadmap 中补齐。
- 冷启动：**已闭环**。样例 204 行，词法→递归下降→AST→求值，结构化错误 + 2 个测试通过。
- 抽查 5 条断言全部与编译器一致（`StringBuilder()`、`fn[T] f`、两行 `#external type`、跨包构造 `pub` struct → E4036、`moon run -e`）。

## 机械门（两轮均实跑）

| 命令 | Exit |
| --- | --- |
| `moon check --deny-warn` | 0 |
| `moon test --target all` | 0（wasm 32；wasm-gc 31+1 unsupported；js 34；native 31+2 unsupported） |
| `moon test examples/parser_walkthrough` | 0（2 passed） |
| `node tools/check-doc-references.mjs` | 0 |
| `node tools/check-doc-timeliness.mjs` | 0 |

## 第三轮确认审计 `#audit-2026-12-22-moonbit-guide-3-e5b0d427`

Verdict: **pass**

- roadmap 基线与 live repo 一致；WI 9/11 有交付物证据；两轮 dispatch↔rejected receipt 配对；`audit-rounds` 与已消费轮次一致。
- `docs/plans/moonbit-guide/` 有计划文件；`docs/logs/2026/12-22-moonbit-guide.md`、`docs/moonbit-guide/README.md` 存在。
- `index.md` 对 `parser-walkthrough` 的描述准确；`moonbit-research.md` 已无 `.../`；`Int32` 与源码一致。
- 机械门：`check-doc-references` 0、`check-doc-timeliness` 0、`moon test examples/parser_walkthrough` 0（2 passed）。
- 唯一 P3：roadmap 的 Current Baseline 审计状态句仍只描述第一轮 → 已更新为三轮汇总。
