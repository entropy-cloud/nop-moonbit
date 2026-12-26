# 2026-12-26 Closure Audit（WI40 注释元数据提取器原型）

> Auditor: `docmeta-closure-auditor`（独立子代理，冷启动；非计划作者、非计划评审者、非执行者）
> Plan under audit: `docs/plans/porting-difficulties/2026-12-26-1430-wi40-docmeta-extractor-plan.md`
> Owner spec: `docs/architecture/comment-metadata-extraction.md`（状态「原型已验证」；A-1..A-8、INV-D1..D7）
> Verdict: **accepted**（零 P0、零未裁决 P1；P2×2 附 carrier）
> Audit id: `#audit-2026-12-26-wi40-docmeta-closure-1`

## 审计实跑命令（repo root，真实执行）

| 命令 | Exit | 结果 |
| --- | --- | --- |
| `moon check --deny-warn` | 0 | 0 告警 |
| `moon test --target all -p entropy-cloud/nop-moonbit/src/doc_lexer -p entropy-cloud/nop-moonbit/src/doc_ast -p entropy-cloud/nop-moonbit/src/doc_meta` | 0 | 43 tests × wasm/wasm-gc/js/native 全绿 |
| `moon run cmd/main -- doc-extract examples/prototypes/doc_meta/fixtures --out _tmp/docmeta_e2e` | 0 | feature 清单 2 条 + 4 类诊断 + delta 产物落盘 |
| `node tools/check-docmeta-e2e.mjs` | 0 | 18 项断言全过（lenient/strict × 全量/负例四变体 + delta yaml schema） |
| `node tools/plan-status.mjs --check <plan>` | 0 | receipt integrity PASS；`not delivery-ready`（见下） |
| `node tools/check-doc-references.mjs` | 0 | |
| `node tools/check-doc-timeliness.mjs` | 0 | |
| `node tools/check-docs-garbled.mjs --blocking` | 1 | 5 个 likely-garbled 全部为本轮未触碰的既有文件（`docs/audits/2026-12-24-…`、`docs/logs/2026/12-23-…`、`docs/moonbit-guide/07-porting-difficulties/…`×3），与计划回执口径一致 |
| `moon test --target all`（全仓） | 1 | 失败定位见 F-1 |

## A-1..A-8 逐条证据

- **A-1 附着规则**：`src/doc_ast/parser_test.mbt` 实读钉住 ≥7 条边界向量：空行续段附着不变、空行后非声明头 → `EOrphanDoc` 且 doc 不误附、`////` 非 doc、`///|` 中性行、`#derive/#inline` 属性行穿越、`#custom.*` 挂最近声明、字符串内 `///` 不成 doc、EOF 孤儿 doc。四后端随 scoped `moon test --target all` exit 0 一致。**pass**
- **A-2 声明面完备**：八类 Decl 各有向量（struct 字段/pub/span、enum 变体、error+suberror 合入 `ErrorDecl`、fn params/ret/raises 原文+body 跳过、trait 方法、impl trait+target、type alias/newtype/abstract 三形态、顶层 let+const）；嵌套块注释/字符串假 token/test 块不干扰向量在。match 全部穷尽无通配（`decl_name`/`decl_pub` 等 8 臂）。**pass**
- **A-3 叙述标签**：`src/doc_meta/doc_meta_test.mbt` 钉住续行/重复累积、自造 `@tag` lenient warn（`strict_failed=false`）/strict fatal（=true）、未注册 `#custom.*` 双模式同规则。**pass**
- **A-4 内置 codec**：feature 正例 + 缺 `id` 负例（EBadAttr、双模式致命）、reflect props 正例、reflect 越界参数（access=write、methods 键、坏 granularity）负例、自定义 codec 注册正例（`codec_wbtest.mbt` 同包 whitebox，注册 `audit:requires` 产出 MMap）。正反例合计 ≥5。**pass**
- **A-5 校验生效**：`@param wrongname` 不在签名 → `ESignatureMismatch`（负例 1）；reflect 指向 `priv struct` → `EBadAttr` 且 reflects 空（负例 2，pub-only 走 DeclAst `is_pub` 原型通道——计划显式登记的 WI41 前决策）；pub 正例对照通过。**pass**
- **A-6 端到端**：canonical 判定命令实跑 exit 0；断言脚本 18 项全过 exit 0；delta yaml 实读含 `# GENERATED — DO NOT EDIT` 头、`module:`/`delta:`/`key: ServiceConfig`/`granularity: props`/`access: read`。fixtures 覆盖八类声明、全陷阱与四类负例诊断（stdout 实证 `EOrphanDoc`/`EBadAttr`(pub-only)/`EUnknownTag`/`ESignatureMismatch`）。**pass**（附 F-2：`--out` 指向不存在目录时不建目录、裸 `@fs.open` 崩溃；canonical 路径 `_tmp/docmeta_e2e` 已存在故不受影响）
- **A-7 工具链门禁**：`moon check --deny-warn` exit 0；核心三包 scoped 四后端 43×4 全绿 exit 0（即 owner 规范 A-7「核心包四后端全绿」口径）。全仓 `moon test --target all` exit 1 为既有红，见 F-1。**pass（scoped，已标注）**
- **A-8 文档门禁**：refs/timeliness exit 0；garbled `--blocking` exit 1 为既有误报（5 文件均非本轮触碰），计划回执如实记为 fail 而非伪造 pass。**pass（既有红已裁决）**

## INV-D1..D6 代码符合性（实读）

- **D1 附着单规则**：`parser.mbt` 注释与实现一致——`///` 连续累积、`///|` 与内置属性行中性、`#custom.*` 进附着面、空行后首个非注释 token 一次判定、孤儿报 `EOrphanDoc`、识别失败区 `ESkipRegion`（R-2 宁多报不错附）。与规范 §2 INV-D1 逐字对齐。
- **D2 穷尽**：八类 Decl enum，全部消费点（`decl_display_name`/`decl_is_pub`/测试助手）穷尽 match 无 `_` 兜底。
- **D3 固定集 + 未注册进诊断**：`is_fixed_tag` 四标签写死；非固定 `@tag` → `EUnknownTag`；未注册 `#custom.*` 通用文法解析仍产出 MetadataValue，lenient warn/strict `EUnknownAttr` 致命——不静默丢弃。
- **D4 注册表形态**：`pub trait AttrCodec` + `AttrRegistry{codecs : Map[String, &AttrCodec]}` + `put/get`；内置 feature/reflect codec 自带；reflect schema 子集写死（props|full、access 仅 read、越界键 EBadAttr）。与 §4.2 一致。
- **D5 结构化诊断、收集不中断**：`DocMetaError` suberror 全带 span（见 W-1 例外）或经 `err_to_diagnostic` 统一为 `Diagnostic{path,kind,message,span,fatal}`；`extract` 收集继续（未闭合串向量实证 decls 仍为 2）；strict 升级致命由 `strict : Bool` 承载。新增 `ELex` 变体为 INV-D5 要求的词法位（规范六变体无词法位），偏差 1 已登记——**接受**。
- **D6 零 I/O**：`src/doc_lexer|doc_ast|doc_meta` 无 `@fs`/`@env` 引用（grep 实证）；I/O 只在 `cmd/main` 壳。js 后端无文件 I/O 的壳拆分（`main_js.mbt` 提示 + e2e 走默认目标）与规范 §5「wasm 后端仅测核心包」口径一致——偏差 4 **接受**。

## Receipt 完整性

`node tools/plan-status.mjs --check <plan>` → `receipt integrity: PASS`（exit 0）。剩余非绿行全部为预期门禁态而非回执缺陷：`moon-test-all`（既有 vendored 红 + F-1）、`age-docs`（既有 garbled 误报红）、`independent closure acceptance required`（本审计即该环节）。计划无伪造 pass 行：两条 fail 均如实标注既有红与 scoped 复核。

## 偏差裁决（Execution 区 5 项）

1. `ELex` 诊断变体 — **接受**：INV-D5 明文要求词法错误结构化，原六变体缺词法位；包内注释 + 计划双登记。
2. readonly trait 跨包 impl 受限 → 同包 whitebox 测试（`codec_wbtest.mbt`）验证注册机制 — **接受**：工具链限制实测在案（[4145]），A-4「测试内注册」语义仍被真实钉住；宿主扩展路径留 WI41 收口合理。
3. reflect pub-only 违规 lenient 仅 warn、codec 参数违规双模式致命 — **接受**：与 A-6 门「lenient 模式仅 warn」自洽，且 EBadAttr 属 codec 语义层（规范文法层由编译器保证）。
4. js 后端 CLI 提示 + e2e 默认目标 — **接受**（但见 F-1：js 目标下 cmd/main 的编译红需登记口径修正）。
5. fixtures 单 reflect 声明（两处即触发首 delta 位 fail-fast）— **接受**：冲突路径由 `render_delta` 单测钉住（key 冲突 + 首位冲突双 fail-fast 向量在），e2e 产物可生成的合理取舍。

## Wart 裁决（lead 提请）

**W-1（P2，acceptable-as-noted）**：`negative_sample.mbt` 的 `ESignatureMismatch` 诊断打印 `0:0`（tag span 未传播）。证据：e2e stdout `negative_sample.mbt:0:0: ESignatureMismatch: …`；根因是规范 §4.3 自身对 `ESignatureMismatch(tag~, detail~)` 就**未定义 span 字段**，`diagnostics.mbt` 只能填零 span。即 INV-D5「全带 span」与规范错误签名自身矛盾，非执行者引入的实现缺陷。**裁定：不阻塞闭包**；修复需改规范错误签名（加 `span~`）+ 提取点传播 tag span，属 spec 级微调。carrier：已记入计划 `Deferred But Adjudicated`（WI41 通道对齐时一并处理）。

## Findings

| ID | 严重度 | 问题 | 裁决 / Carrier |
| --- | --- | --- | --- |
| F-1 | P2 | 全仓 `moon test --target all` exit 1 的失败**并非全部局限于 `.mooncakes`**：根因确在 vendored `moonbitlang/moonback`（js 目标 `@http/@socket` 未定义，实读 /tmp 抓取的完整输出，所有 mooncakes 报错文件均在其内），但 js 目标下 `cmd/main/main.mbt`（`@fs.exists/opendir/walk` 缺失）与 `examples/web/http_router_new` 依赖面同样报编译错。cmd/main 的 js 编译红是 WI40 引入的**新红**（既有 cmd/main 无 @fs），被全仓既有红掩盖。计划回执「整仓 exit 1＝既有红」对 cmd/main 部分不准确。severity=P2：scoped 验证面已显式声明、偏差 4 已登记、js 壳行为已文档化、未改变既有门禁 exit code | 登记（非静默）：已在本审计记录在案；WI41 收口 doc-extract js 通道或 `.mbti` 对齐时一并处理（或按 `docs/age-guides/issue-writing.md` 立 issue）。`examples/web/http_router_wasm_probe` 报错为 vendored moonback 级联，属既有红 |
| F-2 | P2 | `doc-extract --out <dir>` 对不存在目录不创建，直接裸 `@fs.open()` 崩溃（审计实跑 `_tmp/audit_e2e` 复现 exit 1；canonical `_tmp/docmeta_e2e` 因断言脚本预建目录而通过）。robustness 小缺陷，不影响 A-6 判定命令 | 登记：WI41 CLI 收口（或 issue）；README 已记载 canonical 用法 |
| W-1 | P2 | 见上节，acceptable-as-noted | Deferred But Adjudicated（WI41） |

## 已知既有债（不重复审计，仅核验）

`moon test --target all` 全仓 exit 1 与 `check-docs-garbled --blocking` exit 1 均为同日早前登记的既有红（vendored moonback js 编译失败；garbled 5 文件均非本轮触碰）。核验属实：本轮交付的验证面为 scoped `-p` 三包四后端 + canonical e2e，与登记口径一致。**澄清**：全仓红的报错文件除 `.mooncakes` 外还有其 js 目标依赖方（见 F-1），根因仍在 vendored 包。

## 结论

八条验收标准全部有实跑或实读证据支撑，六项 INV 符合性在代码中逐条成立，receipt 无伪造，五项偏差均合理登记且可接受。P2×2 + wart×1 均已附 carrier、不阻塞。**Verdict: accepted** — WI40 可进入验收勾选（coordinator 执行）。
