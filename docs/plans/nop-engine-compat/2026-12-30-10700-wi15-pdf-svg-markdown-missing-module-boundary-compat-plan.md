---
status: active
mission: nop-engine-compat
work-item: WI15
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-pdf, moon-test-svg, moon-test-markdown, moon-info, digest-consistency, report-cli, age-docs, plan-check, check-support-matrix]
---

# 2026-12-30-10700-wi15-pdf-svg-markdown-missing-module-boundary-compat-plan PDF/SVG/Markdown 外部格式契约兼容与缺失 module 边界登记

> 来源：`docs/roadmaps/nop-engine-compat-roadmap.md` M2-WI15；设计：`docs/architecture/nop-compatibility-work-slicing.md` §4.2；Owner doc：`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`
> 相关：依赖 nop-engines-formats WI27 ✓（`modules/nop-pdf/`）、WI28 ✓（`modules/nop-svg/`）、WI29 ✓（`modules/nop-markdown-ext/`）、nop-parity-acceptance WI1 ✓——均已在 roadmap 勾选；同 roadmap WI1–WI7 全部 ✓。
> 协调者范围基线（planning probe 2026-12-30，实探在案）：(1) **诚实范围裁决**：MoonBit 侧 PDF/SVG/Markdown 能力 = 三 module 各自 README 闭裁决 (a) 纯逻辑有界子集——`nop-pdf`（TOC 目录行检测/键化/双向前缀匹配 + v2 outline/v1 toc 驱动 markdown 标题回填 + outline/TOC 纯模型 + 文本块四比较器 + extract Block 族/ResourcePage simplify + HorzLineDetector + tabula 六几何基元（仅几何）+ DocumentStats/ImageCensusEntry census + PdfErrors；PDFBox 解析渲染、tabula 抽取运行时、JTS、snakeyaml writer、verify 金标、pdf 生成 IO = 宿主 (b)/(d)）、`nop-svg`（path `d` 事件解析器 + transform 事件解析器 + 包内 2×3 Matrix 变换数学核 + computeArc 椭圆弧换算 + ISVGPathIterator 回调面 + SVGErrors；XXmlNode DOM 扩展、AWTPathProducer、AWT Shape 门面、XML 序列化、渲染 = 宿主 (b)/(d)）、`nop-markdown-ext`（`$$` math-fence 开/闭谓词 + NormalizeVisitor 纯算法 + MathNodeRenderer serialize 发射规则投影 + MathNode/MathBlock literal 载体；commonmark 解析/渲染管线、Tables/Math 扩展装配、AST 载体、SPI、IResource IO = 宿主 (b)/(d)）；本计划交付**契约层证据 + 可复用夹具 + 缺失 module 边界登记**，不承诺 PDF/SVG/Markdown 文件字节级 parity。(2) **缺失 module 边界实态**：Word 文档模型（上游 `nop-office-model` 27 main java / `nop-office-doc-model` 74 main java @ pin `5b0e96ca` 实测）、`nop-mermaid`（57 main java）、`nop-converter`（38 main java）、`nop-tablesaw`（9 main java）——五者均未列入 nop-engines-formats 交付清单且 module map §6.6 未立项（engine-compat roadmap Cross-Cutting 明文「按 WI15 的显式降级/拒绝口径处理」），MoonBit 侧 `modules/` 无对应 module（实探 ls 在案）→ 本计划**不扩实现**，按 §4.2 以显式 `not-run(missing-capability)` 唯一 carrier 登记（重开条件在案）。(3) 套件实态：suite v1.1.0 已由 WI7 落 `format` surface 条目（`not-run(missing-capability)` + WI7 note），仍**零 format driver、零 format case**；runner 矩阵无新增条目必要 → **本计划零 runner adapter、零 caseOverride 翻转**；format surface note 由本计划续写 WI15 carrier 口径，不新增 surface。(4) PDF/SVG/Markdown 通道冻结口径：冻结 suite 无 format driver/case，Nop 侧交换面在 compat 通道不可达，属 ISS-0054 族人类批准边界。(5) payload 卫生：日志/回执 prose 不得内联完整 payload hash；receipt 节内不预写任何语法形行。(6) 独立性：本 roadmap WI1–WI7 全部历史 actor（neng1–neng6 前缀五元组 + eng-wi7 四 actor）列入本计划冷启动审计者排除清单。(7) worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）；`nop-compat/suite/` 只读镜像零字节改动；Nop 侧全程只读。(8) open questions 裁定：plan-id `10700`（实测空位）；夹具落 module 契约向量（独立 `*_contract_fixtures_wbtest.mbt` 命名组文件，沿 WI7 先例）；format surface note 续写为 Phase 3 主路径（执行首日 guard 实跑定案）；偏差清单自 **D-13** 续号（连续编号）；缺失 module 探针锚以**源码计数为主**、guide 引用为辅（open question 4）。

## Current Baseline

- **MoonBit 侧实态（实探）**：`modules/nop-pdf/src/pdf`（toc/backfill/outline/blocks/geom/cmp/census/errors 八面，pdf_wbtest.mbt 在树，19 测试，四后端绿；README 含 pin `5b0e96ca` 逐文件行锚表 + 闭裁决 (a)/(b)/(d) 边界）、`modules/nop-svg/src/svg`（path_parser/transform_parser/matrix/arc/path_iterator/path_data/reader/errors，svg_wbtest.mbt 在树，36 测试；README 同形降级表）、`modules/nop-markdown-ext/src/markdown`（math_fence/normalize/serialize/errors，markdown_wbtest.mbt 在树，11 测试；README 记载上游实态 commonmark 非 flexmark、6 main java 429 行）。三 module 均**无 WI7 形「Contract fixture roster」节**——本计划为其补契约向量夹具命名组。
- **缺失 module 边界实态（实探）**：MoonBit 侧 `modules/` 无 nop-office-model/nop-office-doc-model/nop-mermaid/nop-converter/nop-tablesaw（ls 实测）；module map §6.6 无此五者立项行；engine-compat roadmap Cross-Cutting 明文其外部契约按 WI15 显式降级/拒绝口径处理。Nop 侧 pin `5b0e96ca` 下五上游 module main java 计数实测：office-model 27 / office-doc-model 74 / mermaid 57 / converter 38 / tablesaw 9——边界登记行按此实测计数落锚，不扩实现。
- **套件与 runner 实态（实探）**：`nop-compat/suite/` 零 PDF/SVG/Markdown driver/case（grep 实测仅误命中 orm case 输入 XML 与 inventory JSON）；`nop-compat/runner/support-matrix.json` 八 surfaces（dsl/graphql/http/rpc/config/cli/format/storage——format 由 WI7 新增；评审 m1 勘误：schema 为 JSON 顶层键非 surface）均 not-run(missing-capability)；caseOverrides 恒 10；runner adapters 无 format adapter。INV-WI1-R1 禁止注册未声明 driver。
- **冻结通道事实**：PDF/SVG/Markdown 在冻结 suite v1.1.0 无任何 driver/case；kernel-cli/quarkus convert 通道无对应 loader 可达面（xlsx 不可达先例同族，`drivers/cli/convert.md` §a）——本计划如实登记 channel-gap，不落 case、不伪装。
- **roadmap Baseline 明文**：`support-matrix.json` 各 surface 仍 `not-run(missing-capability)`；内部 module 单测与 examples 不能替代 Nop 兼容证据；suite 只读镜像不得修改；套件扩容仅经 nop-parity-acceptance。
- **ISS-0054 边界**：items 1/2（Nop 参考实现代码变更）OPEN——本计划零触碰 Nop 侧、全程只读 oracle。
- **先例契约面**：WI7 已交付 excel/ooxml 契约层 + FG-E0–E5/FG-O0–O5 夹具 + format surface 登记条目（owner doc §6）；本计划为同 doc § 兄弟节（PDF/SVG/Markdown + 边界登记），口径互补不重叠。

## Goals

- **owner doc 新 § 就位**：PDF/SVG/Markdown 外部格式契约裁决落 `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md` 新 §（四态裁决表：支持 / 显式拒绝 / channel-gap / Deferred，current-tense；Nop 侧只读探针锚定），与 WI7 §6 同形。覆盖：nop-pdf 纯逻辑契约面逐项（TOC 检测/键化/回填判据/比较器/几何基元/census）、nop-svg 双解析器契约面逐项（path `d` 事件流、transform 事件流、Matrix 变换数学、computeArc 换算）、nop-markdown-ext 契约面逐项（math-fence 谓词、normalize 纯算法、serialize 发射规则）；三格式的宿主排除登记；缺失 module（Word 文档模型 office-model/office-doc-model、mermaid、converter、tablesaw）`not-run(missing-capability)` 唯一 carrier 登记与重开条件；可复用夹具清单与使用口径。含「与 Nop 参考语义的已知偏差清单」（自 WI7 D-12 续编号 D-13 起，三 module README 降级表为源）。
- **可复用夹具交付**：三 module 契约向量固化为可复用夹具形——按 §4.2 分片组织的命名向量组（pdf-toc 往返/键化、pdf-backfill 判据、pdf-geom 几何基元、svg-path 解析往返、svg-transform 解析往返、svg-matrix 变换数学含 computeArc、markdown-fence 谓词、markdown-normalize、markdown-serialize），每向量带上游行锚与 `[V]/[S]/[U]` 等级，WI8/WI16 可按名引用。
- **显式拒绝/边界面完整一致**：三格式宿主面（PDFBox/渲染/生成 IO、AWT/渲染、commonmark 管线）、缺失 module 五面（office-model/office-doc-model/mermaid/converter/tablesaw）、format driver/case 通道全部 fail-loud 登记为 channel-gap/宿主边界/missing-capability，绝不静默降级或冒充兼容；`support-matrix.json` format surface note 续写 WI15 carrier 口径（执行首日 guard 实跑定案；不新增 surface、不动既有八条目）。
- 证据：三 module 契约向量全绿 + 矩阵守卫 + 全树门禁不回退 + owner doc 锚点自证。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054 items 1/2 OPEN；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像的任何直接修改；format surface driver/case 扩容走 nop-parity-acceptance carrier（本计划仅续写登记口径）。
- PDFBox/宿主渲染、SVG 渲染/序列化、commonmark 解析渲染管线的实现（三 module README 闭裁决 (b)/(d) 宿主排除面；本计划只登记，不实现）。
- **Word 文档模型（`nop-office-model`/`nop-office-doc-model`）、`nop-mermaid`/`nop-converter`/`nop-tablesaw` 的任何实现或 module 立项**（§4.2 明文「未立项 module 不在本片扩实现」；本计划仅唯一 carrier 登记 + 重开条件）。
- runner format driver adapter 与 caseOverride 翻转（suite.json 无 format driver 声明，INV-WI1-R1 拒绝未声明注册；矩阵不翻任何 case）。
- 二进制 record 编解码（归 WI16）、report 模型与竖切片（归 WI8）、Excel/OOXML 契约（WI7 已交付，交叉引用 only）。

## Task Route

- 类型：`implementation`（PDF/SVG/Markdown 外部格式契约投影证据 + 可复用夹具 + 缺失 module 边界登记）
- Owner Docs：`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（新 § 裁决表）、`docs/architecture/nop-compatibility-work-slicing.md` §4.2（设计）、`docs/architecture/nop-compat-suite.md`（suite 契约/digest freeze）、`modules/nop-pdf/README.mbt.md`、`modules/nop-svg/README.mbt.md`、`modules/nop-markdown-ext/README.mbt.md`
- Skill Selection Basis: `nop-git`（worktree/commit 纪律）；评审期可选用 `nop-grillme` 澄清裁决表边界；其余无专属 skill。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，自当期分支头含 WI7 交付分叉——Phase 1 首日显式确认/创建），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-engine-compat.md`（slug 后缀）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-pdf` | `cd modules/nop-pdf && moon test --target all` |
| `moon-test-svg` | `cd modules/nop-svg && moon test --target all` |
| `moon-test-markdown` | `cd modules/nop-markdown-ext && moon test --target all` |
| `moon-info` | `cd modules/nop-pdf && moon info && cd ../nop-svg && moon info && cd ../nop-markdown-ext && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-30-10700-wi15-pdf-svg-markdown-missing-module-boundary-compat-plan.md` |

intra-phase guard（frontmatter 清单外显式路径守卫）：`node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json`。Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）与 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`）；探针工作区在 gitignored `_tmp/`；可重放探针产物（lesson 12 增补口径）原样落 owner doc 锚。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：Nop 侧只读探针 + 四态裁决表落 owner doc

Targets: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（新 §），`docs/logs/{year}/{month}-{day}-nop-engine-compat.md`
Skill: none

- [x] 新增：Nop 侧只读语义探针（pin `5b0e96ca` / `cc59fa9a` checkout，仅补漏），逐项取证并钉实名锚：上游 `nop-format/nop-pdf` 宿主面（PDFBox 直接 import 文件复核）、`nop-format/nop-svg` 宿主面（AWT/XXml 扩展面复核）、`nop-format/nop-markdown-ext` 宿主面（commonmark 管线复核）、缺失 module 五面实测复核（office-model 27 / office-doc-model 74 / mermaid 57 / converter 38 / tablesaw 9 main java 计数 + 各自可移植性判定行）、Nop 侧 suite 无 PDF/SVG/Markdown driver/case 的存在性探针（`git ls-tree` 形）。**证据规则：每个裁决行锚实名文件/行号/冻结 case 口径；无法确证如实标 `unverified`。**
- [x] 新增：MoonBit 侧实态探针（只读）：三 module 现有 face 与 §4.2 分片义务的逐项缺口清单——「往返损失规则」在纯逻辑子集上的可交付投影面裁决（TOC 键化/匹配往返、path `d` 事件解析往返、transform parse→Matrix→parse 往返、computeArc 数值换算、math-fence 开闭谓词、normalize 规则往返），产出夹具落位候选清单供 Phase 2/3 裁决。
- [x] 决策：四态裁决表逐构造落 owner doc 新 §（current-tense）：支持面（三 module 纯逻辑契约，WI15 起以夹具钉定）、显式拒绝面（未支持格式构造的 fail-loud 声明形——非法 path `d`/transform 定位错误、非法 fence 构造 typed 拒绝）、channel-gap 行（三格式宿主面、PDF/SVG/Markdown compat 通道不可达、五缺失 module 面——唯一 carrier 登记）、Deferred 行（reopening event = ISS-0054 类人类批准或 parity carrier 扩容）；含「与 Nop 参考语义的已知偏差清单」表（自 D-13 续号）与可复用夹具清单占位（Phase 2/3 定案）。
- [x] 证明：裁决表每行可溯源（实名锚/降级表行/可重放探针 RAW）；`digest-consistency` exit 0（镜像零改动实证）；`age-docs` exit 0；`plan-check` exit 0。

Exit Criteria:

- [x] owner doc 新 § 就位：四态裁决表 + 偏差清单 + 夹具清单占位 + 探针证据锚，冷启动读者可据此执行 Phase 2/3。
- [x] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需）。
- [x] `docs/logs/` 更新（裁决记录一节；slug 后缀日志文件）。

## Phase 2 — PDF 契约层证据 + 可复用夹具（nop-pdf）

Targets: `modules/nop-pdf/src/pdf/`（契约向量夹具），module README/INV
Skill: nop-git

Phase 首日显式动作：确认 roadmap 专属 worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）。

- [x] 决策：夹具组织形裁决（执行首日定案写入 Execution 记录）：契约向量按 §4.2 分片命名成组（pdf-toc 检测/键化/匹配往返、pdf-backfill 判据含 pageOffset 采纳/单调扫描/claimed 去重钉定、pdf-geom 六基元含 CohenSutherlandClipping stale-region 语义、pdf-cmp 四比较器、pdf-census），沿用 WI7 内联 wbtest 命名组先例（独立 `pdf_contract_fixtures_wbtest.mbt` 文件），每向量带上游行锚注释与 `[V]/[S]/[U]` 等级标注，供 WI8/WI16 引用。
- [x] 新增：pdf 契约向量夹具——TOC_ENTRY_RE 三形态（物理页/逻辑页 `3-1`/中文汇编卷 `附件一-1`）检测往返向量、keyify/keyMatch 双向前缀往返、backfill 采纳判据钉定向量（含 NaN 守卫「V17」ref 丢弃）、四比较器排序往返、tabula Rectangle/Ruling normalize/CohenSutherlandClipping stale-region 钉定；「解析往返损失规则」以纯逻辑可交付面声明（PDFBox 解析/渲染/生成 IO = 宿主，fail-loud 不实现）。
- [x] 证明：`moon-test-pdf` 契约向量全绿（含显式宿主边界声明形）；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0。

Exit Criteria:

- [x] pdf 契约层夹具落地：向量组可被外部 WI 按名引用，锚点与等级齐备。
- [x] module README/INV 更新（夹具清单节 + 宿主排除项重申）。
- [x] `docs/logs/` 更新（实现一节）。

## Phase 3 — SVG/Markdown 契约层证据 + 夹具（nop-svg / nop-markdown-ext）+ 边界登记/矩阵口径闭合

Targets: `modules/nop-svg/src/svg/`（契约向量夹具），`modules/nop-markdown-ext/src/markdown/`（契约向量夹具），`nop-compat/runner/support-matrix.json`（format surface note 续写），`nop-compat/runner/README.md`
Skill: nop-git

- [x] 新增：svg 契约向量夹具——path `d` 全命令字母往返向量（含隐式重复/相对绝对事件对/科学计数/弧 flag 闭域）、行/列错误定位向量、transform 解析往返（matrix/translate/scale/rotate 单式+中心形/skewX/skewY；`)` 不消费怪癖钉定）、Matrix 变换数学（rotate_about T·R·T⁻¹/concatenate 追加者先施/invert 行列式）、computeArc 换算钉定（radii scaling guard/±360 sweep）；宿主面（AWT/XXml/渲染）显式拒绝声明形。
- [x] 新增：markdown 契约向量夹具——`$$` fence 开/闭谓词闭集向量（indent<4 守卫 typed 拒绝形）、maxBacktickRunLength/fence max(3, run+1) 反早闭规则、collectUntilUnescapedDollar 反斜杠感知扫描、normalizeMathNode 配对含未配对 `$` 原样保留、serialize 发射规则投影钉定；宿主面（commonmark 管线/SPI/IResource IO）显式拒绝声明形。
- [x] 新增：缺失 module 边界登记——owner doc 新 § 内五面 `not-run(missing-capability)` 唯一 carrier 行（Word 文档模型 office-model/office-doc-model、mermaid、converter、tablesaw；每行带上游 main java 实测计数锚 + 重开条件 = 该面经 nop-engines-formats 立项或 ISS-0054 类人类批准）；`support-matrix.json` format surface note 续写 WI15 carrier 口径（契约层与夹具归属 + 缺失 module 边界登记归属；零 caseOverride、不动既有八 surface 条目；guard 实跑 exit 0——执行首日验证 note 续写与 guard coverage 口径兼容，不兼容则登记位置改 owner-doc-only 并记录裁决——open question 1/ruling 8）。
- [x] 证明：runner 侧零 adapter 零翻转实证（registry_generated.mbt 零 diff）；`moon-test-svg`/`moon-test-markdown` 全绿；`moon-check`/`moon-check-all`/`moon-fmt` exit 0；`report-cli` 报告 suiteVersion/digest 一致且 caseOverrides 恒 10。

Exit Criteria:

- [x] svg/markdown 契约层夹具落地 + 五缺失 module 边界登记就位（one fact, one surface：与 owner doc 新 § 登记一致）。
- [x] `nop-compat/runner/README.md` 更新（format surface note 续写面说明）。
- [x] `docs/logs/` 更新（矩阵/登记一节）。

## Phase 4 — 证据固化 + 全树验证 + 冷启动独立审计收口

Targets: 契约测试向量（Phase 2/3 已落），`nop-compat/reports/latest.json`（如再生则入库），本计划
Skill: none

- [x] 证明：`moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0，新基线计数实记）；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。
- [x] 证明：证据等级 `[V]/[S]/[U]` 逐条标注于夹具注释与 owner doc 裁决表；channel-gap 事实与「无 case 面不宣称兼容」写入 owner doc § 与执行记录；§4.2 交付口径声明 = 契约层证据 + 可复用夹具 + 缺失 module 边界登记（非文件字节 parity）。
- [x] 独立复审（冷启动子代理，命名排除 neng1–neng6 全部前缀 actor 与 eng-wi7-planner/eng-wi7-executor/eng-wi7-fix-auditor/eng-wi7-plan-reviewer 及本计划起草者/执行者）：复核三 module 夹具向量锚点自证、矩阵 format note 口径、owner doc 裁决表与边界登记行、payload 不动点卫生、suite 镜像零改动 → 复审回执（Draft Review Record）。
- [x] Follow-up（晋升触发器：ISS-0054 获批解锁 Nop 侧 format 通道，或 nop-parity-acceptance 落 format surface driver/case 扩容载体，或五缺失 module 之一经 nop-engines-formats 立项）：登记触发条件于 Deferred 段与 owner doc §；本计划内仅登记。
- [x] 证明：复审通过（re-audit-until-pass；cold-start auditor 须异于本 roadmap WI1–WI7 全部历史 actor）；`node tools/check-plan-receipt-format.mjs` 0 malformed。

Exit Criteria:

- [x] 全部门禁 key（frontmatter `verify` 全清单）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [x] `nop-compat/suite/` 只读镜像零字节改动（`digest-consistency` + git 状态实证，审计者复核）。
- [x] closure audit 由冷启动独立第三方（排除清单同上，≠ 起草者/执行者/复审者）出具 accepted 回执；record-note 评估完成（显式判定随交付落日志）。
- [x] `docs/logs/` 更新（验证收口一节，slug 后缀文件）。

## Execution

- Executor: eng-wi15-executor
- - 首日裁决（Phase 2）：夹具组织形 = WI7 内联 wbtest 命名组先例，独立 `pdf_contract_fixtures_wbtest.mbt` / `svg_contract_fixtures_wbtest.mbt` / `markdown_contract_fixtures_wbtest.mbt` 三文件（评审 m1 勘误已折叠：surfaces 枚举以 storage 实际键为准，未影响本面）。
- 矩阵 note 口径实测（ruling 8，Phase 3 首日）：`check-support-matrix` 3 参 guard 实跑 exit 0——format surface note 续写 WI15 carrier 口径与 guard coverage 兼容，登记保留矩阵条目内，未走 owner-doc-only 回落；caseOverrides 恒 10、`registry_generated.mbt` 零 diff、suite 只读镜像零字节改动。
- keyify/keyMatch 澄清钉定：`keyMatch` 本体无标题侧 min-4 地板（`m = min(4, len)`），min-4 守卫在回填调用方 `tk.length() < 4`——夹具向量按代码实态断言。

## Independence Record

- 计划作者：eng-wi15-planner · 计划评审：eng-wi15-plan-reviewer · 执行者：eng-wi15-executor · 复审/收口审计：eng-wi15-fix-auditor（五方互异；均排除 neng1–neng6 全部历史 actor 与 eng-wi7 四 actor）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-10700-wi15-pdf-svg-markdown-missing-module-boundary-compat-plan-1-12bc1f69 to eng-wi15-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-10700-wi15-pdf-svg-markdown-missing-module-boundary-compat-plan-1-12bc1f69
  （冷启动独立复核：roadmap WI15 deps/交付物、design §4.2 义务、19/36/11 测试计数、pin 5b0e96ca 下五缺失 module main java 计数 27/74/57/38/9、suite 零 format driver/case、8 surfaces/10 caseOverrides、D-1–D-12 续号、ISS-0054 open 全部亲验吻合；13 verify keys 全真实（check-support-matrix frontmatter 有 WI7+WI10–14 先例）；receipt 节净空；2 minor：m1 surfaces 枚举一处误写（schema 为 JSON 顶层键非 surface，实际键=storage——执行探针落 owner doc 时以实际键为准修正表述，已折叠）；m2 phase 分组顺序与 §4.2 骨架略异（义务全集覆盖无缺，不需重构）。status 可翻 active。）

## Verification

（全部门禁 RAW pass 行 + payload 行落此处；草案态零预写，payload 完整 hash 只在 plan 回执行实时值。）

- pass moon-check exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
- pass moon-check-all exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
- pass moon-fmt exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
- pass moon-test-all exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
  (RAW tails: wasm 2510/2510, wasm-gc 2453 total/2449 passed + 4 unsupported pre-existing, js 2455/2455, native 2515 total/2513 passed + 2 unsupported pre-existing; check-test-counts.mjs 2510,2453,2455,2515 exit=0)
- pass moon-test-pdf exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
- pass moon-test-svg exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
- pass moon-test-markdown exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
- pass moon-info exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
  (nop-pdf/nop-svg/nop-markdown-ext triple; zero tracked .mbti diff)
- pass digest-consistency exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
  (nop-compat/suite/ read-only mirror zero-byte change, git status evidence)
- pass report-cli exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
  (reports/latest.json regen byte-identical; caseOverrides constant 10)
- pass age-docs exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
  (check-doc-references + check-doc-timeliness + check-docs-garbled --blocking, all exit=0)
- pass plan-check exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
- pass check-support-matrix exec-wi15-1 exit=0 payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95
  (3-arg guard: suite mirror + support-matrix.json + reports/latest.json; day-one ruling 8: WI15 note continuation compatible)
- payload fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95 base=712660cfd0a03cd03e36db57ef41253b34b9a91c paths=["docs/logs/2026/12-30-nop-engine-compat.md","docs/moonbit-guide/05-nop-platform/data-formats-and-records.md","docs/plans/nop-engine-compat/2026-12-30-10700-wi15-pdf-svg-markdown-missing-module-boundary-compat-plan.md","modules/nop-markdown-ext/src/markdown/README.mbt.md","modules/nop-markdown-ext/src/markdown/markdown_contract_fixtures_wbtest.mbt","modules/nop-pdf/src/pdf/README.mbt.md","modules/nop-pdf/src/pdf/pdf_contract_fixtures_wbtest.mbt","modules/nop-svg/src/svg/README.mbt.md","modules/nop-svg/src/svg/svg_contract_fixtures_wbtest.mbt","nop-compat/runner/README.md","nop-compat/runner/support-matrix.json"]

## Closure

- dispatch audit #audit-20261230-2026-12-30-10700-wi15-pdf-svg-markdown-missing-module-boundary-compat-plan-1-c73e9b52 to eng-wi15-fix-auditor
- accepted #audit-20261230-2026-12-30-10700-wi15-pdf-svg-markdown-missing-module-boundary-compat-plan-1-c73e9b52: 复审 FIX AUDIT VERDICT pass（contract-layer + fixtures + boundary-registration 计划全项核实：五缺失 module 计数锚 git ls-tree 复算恒等 27/74/57/38/9；上游行锚 TocLineDetector L19/TocKeys L14/46/55/SVGTransformParser quirk L227/317/375/MathBlockParser L56/73/84 逐一命中；夹具独立重算 5+ 处命中（TOC 三形态含 V17 语义、pageOffset 算术、四比较器、`)` quirk 双向、computeArc F.6.6 radii scaling、rotate T·R·T⁻¹、serialize 块发射重算）；九键+守卫+十三键 RAW 实跑全绿 2510/2449+4/2455/2513+2；payload 1e936c7f… 11 路径双跑复现、13+1 行全携现值；suite 镜像/五缺失 module/WI7 计划零触碰；两断言语义发现记录真实（keyMatch min-4 守卫在调用方、to_svg_string 规范形稳定）。3 项 prose 证据精度勘误登记（PDFBox 计数 22→21、headingize NaN 守卫锚行 :182→:278 且属外部 kb 仓库、markdown 锚行 L146-165→L123-126 + pom+6 main）——均不影响任何门禁/断言/裁决，随交付以勘误注记承载，WI13 修复循环不触发）payload=fb2bde0b516fd0516dc8aea11d572cdfbd40e2f2a1071d5d5efed7ce556a1f95 ownership=whole-files

## Deferred But Adjudicated

### PDF/SVG/Markdown 文件级 parity（宿主面：PDFBox/渲染/生成 IO、AWT/渲染/序列化、commonmark 管线）

- 分类：`watch-only residual`（channel-gap 面——三 module README 闭裁决 (b)/(d) 宿主排除面 + 冻结 suite 零 format driver/case + ISS-0054 族通道不可达）
- 未阻塞结项的原因：无确定性外部 oracle 通道（ISS-0054 items 1/2 OPEN）；冻结口径如实登记，不落 case，不冒充兼容。
- 需要后续计划：`no`（reopening event：ISS-0054 类人类批准或宿主渲染/解析能力立项后，经 parity carrier 另立计划）

### 五缺失 module（Word 文档模型/mermaid/converter/tablesaw）的承载实现

- 分类：`watch-only residual`（missing-capability 面——§4.2 明文未立项 module 不在本片扩实现；唯一 carrier 已登记）
- 未阻塞结项的原因：五上游面（office-model 27 / office-doc-model 74 / mermaid 57 / converter 38 / tablesaw 9 main java @ pin）无 MoonBit carrier 且无兼容通道；显式登记 + 重开条件满足「不静默裁剪」义务。
- 需要后续计划：`yes`（Next plan: 触发条件 = 五者之一经 nop-engines-formats 立项交付后，由该 WI 计划承接其外部契约面）

### format surface driver/case 扩容

- 分类：`watch-only residual`
- 未阻塞结项的原因：冻结 suite v1.1.0 无 format driver/case；扩容需 Nop 侧套件流程（nop-parity-acceptance carrier）。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-parity-acceptance 落 format surface 扩容 case 载体后另立计划）

### report 竖切片对 pdf/svg/markdown 夹具的消费

- 分类：`out-of-scope improvement`（sibling work-item carrier）
- 未阻塞结项的原因：归本 roadmap WI8（依赖本 WI）；本计划只保证夹具可按名引用。
- 需要后续计划：`no`（由 WI8 计划自行承载）
