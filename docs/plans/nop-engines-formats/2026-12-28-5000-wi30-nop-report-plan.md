---
status: active
mission: nop-engines-formats
work-item: WI30
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-5000-wi30-nop-report-plan nop-report module（报表模型/表达式/布局——纯逻辑有界子集）

> Source: `docs/roadmaps/nop-engines-formats-roadmap.md` WI30；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5（deps nop-core/nop-record/nop-excel/nop-pdf/nop-ooxml/nop-xlang）；Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`
> Related: deps WI22 ✓ + WI23/25/26/27（record/excel/pdf/ooxml ✓）+ nop-xlang（表达式注入 ✓）；moon.work 第 62 member。上游 `nop-report/`（191 main java，多子模块——渲染接 Excel/PDF/DOCX=宿主，仅取模型/表达式/布局纯逻辑有界子集）。

## Current Baseline

- moon.work 61 members；WI1-29 交付。
- 上游只读探针锚（实 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD 祖先，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-report/`（191 main java；评审者探明可移植纯逻辑子集：报表模型（_gen 模板闭面）/单元格坐标与布局计算/表达式求值注入面/展开（expand）纯逻辑——逐文件引用；Excel/PDF/DOCX 渲染=宿主）。

### 闭裁决（评审钉定 @ 5b0e96ca，191 main java 实测：chart-report 2 / api 27 / app 1 / core 71 / dao 27 / demo 1 / docx 10 / ext 3 / pdf 31 / service 18）

- (a) 可移植闭面（包收口=单包 `src/report`）：
  - 坐标面：`nop-report-core/src/main/java/io/nop/report/core/coordinate/CellCoordinate.java`（:13 起，行/列/expandIndex 解析语义）、`CellCoordinateHelper.java`、`CellLayerCoordinate.java`。
  - 布局/展开语义：`core/model/ExpandedTable|ExpandedSheet|ExpandedRow|ExpandedCol|ExpandedCell.java`（ExpandedCell expandValue/expandIndex/isLeaf :385、:652-656）与 `core/engine/expand/`（`TableExpander.java` :36/:62-66 的 XptExpandType.r/c 分派 + CellRowExpander/CellColExpander/CellNullExpander/ICellExpander）、`ITwoCellProcessor|IThreeCellProcessor.java`。
  - 报表模型闭面：上游 `_gen` 模板不在 nop-report 而在 `nop-format/nop-excel/src/main/java/io/nop/excel/model/Xpt*Model.java`（`XptSheetModel.java:10` import `_XptSheetModel`）+ 常量 `constants/XptExpandType.java`——语义经已交付 `modules/nop-excel` 镜像/消费，nop-report 侧只取消费面。
  - 表达式注入：`core/engine/IXptRuntime.java`（:16 IEvalScope、:144 evaluateCell）+ `core/expr/ReportExpressionParser.java`（:15,:18 nop-xlang `ExprFeatures.ALL`）+ `ICellSetExecutable/CellRangeExecutable/CellLayerCoordinateExecutable/FilterCellSetExecutable.java`；求值器=注入（IEvalAction/IEvalScope，nop-core）。
  - 错误面：`core/XptErrors.java`（:10-:38，ErrorCode.define）+ `XptConstants.java`、`ReportParamErrors.java`、`ReportAuthErrors.java`（后两者仅常量面可取）。
- (b) 宿主多数（零转写）：`core/engine/renderer/`（Csv/Html/Fods/Rtf/Xlsx 工厂 + ReportRenderHelper）、`engine/ExpandedSheetChartGenerator`、`core/dataset/`（ReportDataSet/KeyedReportDataSet 装配）、`core/record/`（ExcelRecordInput/Output IO）、`core/imp/`（XlsxDslModelLoader、ExcelTemplateToXptModelTransformer）、`core/build/ExcelToXptModelTransformer`、`core/functions/`（ReportFunctions/RankCompute 走 xlang runtime）、`engine/ReportEngine|ExpandedSheetEvaluator`（渲染编排）、pdf 31 / docx 10 / api 27 / service 18 / dao 27 / web/app/codegen/demo/ext 全部。
- (c) deps 实态：闭面实消费 `nop-core`（IEvalAction/IEvalScope、ErrorCode、CellPosition）+ `nop-xlang`（ExprFeatures 解析面，求值器注入）；`nop-excel` 仅经 Xpt*Model/_gen 模板语义（已交付 module 镜像）；`nop-record`/`nop-pdf`/`nop-ooxml` 闭面零消费（record 仅在宿主 `core/record/` IO，pdf/ooxml 仅在宿主渲染）→ module map owner 行 6 deps 按「声明未消费」口径收窄为 nop-core/nop-xlang（+nop-excel 模板语义）。
- (d) 排除确认：Non-Goals 三项（渲染/数据集装配 IO/docx-pptx 高层模型）与上 (b) 一致，无遗漏可移植面。

## Goals

- 新 module `modules/nop-report/`（moon.mod §4.4，import：nop-core + nop-xlang，nop-excel 模板语义镜像），子包划分（评审钉定：单包 `src/report`）：
  - 可移植纯逻辑子集（闭裁决圈定）：报表模型闭面/布局计算（单元格 span/expand 语义）/表达式注入求值/错误面；渲染=宿主。
- 发布要件：INV ×N、README + module README（保真/降级表：Excel/PDF/DOCX 渲染=宿主接同层格式 module；数据集装配=宿主；表达式引擎=注入 xlang）、`moon info` mbti；moon.work 第 62 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- Excel/PDF/DOCX 渲染（宿主接 nop-excel/nop-pdf/nop-ooxml 同层）；数据集装配/IO（宿主）；docx/pptx 高层模型（宿主）。

## Task Route

- Type: `implementation`（新 module：报表模型与布局纯逻辑有界子集）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-report && moon test --target all` |
| `moon-info` | `cd modules/nop-report && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engines-formats/2026-12-28-5000-wi30-nop-report-plan.md` |

## Phase 1 — 纯逻辑包 + 全树验证

Targets: `modules/nop-report/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 62 member + 模型闭面+布局计算+表达式注入+错误面 + README/INV + mbti + 测试。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 纯逻辑包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-nef30-1-1 exit=0 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb
- pass moon-check-all exec-nef30-1-2 exit=0 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb
- pass moon-fmt exec-nef30-1-3 exit=0 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb
- pass moon-test-all exec-nef30-1-4 exit=0 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb
- pass moon-test-member exec-nef30-1-5 exit=0 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb
- pass moon-info exec-nef30-1-6 exit=0 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb
- pass age-docs exec-nef30-1-7 exit=0 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb
- pass plan-check exec-nef30-1-8 exit=0 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb

- payload 7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb base=6b89537177d9416193263c4b9821b28e0b08dc63 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-engines-formats/2026-12-28-5000-wi30-nop-report-plan.md","modules/nop-report/moon.mod","modules/nop-report/README.mbt.md","modules/nop-report/src/report/cell.mbt","modules/nop-report/src/report/coordinate.mbt","modules/nop-report/src/report/errors.mbt","modules/nop-report/src/report/expand.mbt","modules/nop-report/src/report/helper.mbt","modules/nop-report/src/report/moon.pkg","modules/nop-report/src/report/report_wbtest.mbt","modules/nop-report/src/report/runtime.mbt","modules/nop-report/src/report/table.mbt","modules/nop-report/src/report/template.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: nef30-plan-reviewer · Executor: nef30-executor · 复审: nef30-reverifier · Closure audit: nef30-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-5000-wi30-nop-report-plan-1-7baf095f to nef30-plan-reviewer

- 2026-12-28：iteration 1，共识 pass #review-20261228-5000-wi30-nop-report-plan-1-7baf095f
  - nef30-plan-reviewer 冷启动独立评审：上游 pin `5b0e96ca` 祖先性亲验（HEAD `7baf095f25`，`git merge-base --is-ancestor` 通过）；191 main java 实测盘点，闭裁决 (a)-(d) 逐文件行锚钉入 Current Baseline（闭面：coordinate 3 文件、model/Expanded* 5+2 处理器、engine/expand 6 文件（TableExpander :36/:62-66 r/c 分派）、IXptRuntime 表达式注入（:16/:144）、ReportExpressionParser :18 ExprFeatures.ALL、XptErrors 错误面；_gen 模板面在上游 `nop-format/nop-excel` `Xpt*Model`（`XptSheetModel.java:10` _XptSheetModel）非 nop-report）；宿主多数（renderer/chart/dataset/record/imp/functions/ReportEngine|ExpandedSheetEvaluator/pdf/docx/api/service/dao/web）显式裁定零转写；deps 实态=闭面实消费 nop-core+nop-xlang、nop-record/nop-pdf/nop-ooxml 零消费、nop-excel 仅模板语义——owner 行 6-deps 按「声明未消费」口径收窄；包划分收口单包 `src/report`；moon.work 实测 61 member（60 modules/ + root）、增列后第 62 ✓；`## Verification` 保持 WI25-WI29 形位置（Phase 2 与 Independence Record 之间）；Non-Goals/gate keys/独立性五方互异在案；无 required fix，verdict pass。

## Execution

- Executor: nef30-executor

- 2026-12-29（runId exec-nef30-1，冷启动独立执行；Phase 2 复审不自签，留 nef30-reverifier）。上游只读探针锚（path@commit，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-report/nop-report-core@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（40 位真值，对上游 HEAD `7baf095f` `git merge-base --is-ancestor` 本执行亲验通过；仅只读探针零改动）。闭裁决 (a) 逐文件落地于单包 `src/report`：**coordinate.mbt**（CellCoordinate L13 + appendTo L25-38 语法 `name:[!][+]pos`、CellLayerCoordinate L21 + has_parent/to_string `name[rows;cols]` 语法、nop-core CellPosition.toABString 投影——0-based 内部/1-based 显示）；**helper.mbt**（CellCoordinateHelper resolve 全家：resolveLayerCoordinate L29-45 + row L47-103（空列表即 resolve-to-null L62-66）/col L158-214（null 即落空、容忍空列表 L173）行列判异语义 + get_row/col_expand_index L105-117 + resolveCell L223-235 + resolveCellRange L237-250 + resolveAbsoluteCellRange L252-265 + 父链 walk L267-333 + CellRange 投影）；**template.mbt**（Xpt 模板语义镜像：ExpandType r/c（XptExpandType.java L10-13）+ XptCellModel/XptRowModel/XptSheetModel/XptColumnModel 局部 struct——上游模板在 nop-format/nop-excel model/（XptSheetModel.java:10 import _XptSheetModel），本面只取消费面 + XptValue 闭枚举 + value_to_iterator（CollectionHelper.toIterator 投影））；**cell.mbt**（ExpandedCell：markProxy L242-257（null-safe 幂等 walk，README 降级表）/changeRowColSpan L931-937/isExpanded L384-386/markEvaluated L289-297/isStaticCell L299-312/setRemoved L367-378/row&col closest L562-582/roots L428-439/expandable parents L627-645/layerCoordinate L112-158/addRowChild/addColChild L792-828）；**table.mbt**（ExpandedRow/Col/Table/Sheet：make_empty L102-111、insert_empty_row/col L362-423 链重联线、remove_row/col L463-549（跨行/列左上格下沉继承 L481-493 分支）、checkMaxExpandRows L322-333（CFG_MAX_EXPAND_ROWS→注入字段）、named registry L175-194、visit_two/three_row/col 处理器回调面 + ITwoCellProcessor/IThreeCellProcessor trait、getExpandGroup/isExpandGroupHeader L262-285、useNextRow/ColStyle）；**expand.mbt**（TableExpander 构造 L26-34 + expand L36-59 父格先行回队 + getCellExpander L61-70 r/c/null 分派 + trait ICellExpander（ICellExpander.java L15-17）+ AbstractCellExpander 驱动 L44-68 + runExpandExpr L70-87（expandMaxCount 截断/expandMinCount 补 null）+ runExpandExpr0 L89-111（expandExpr→注入 action；无 field→singleton；ds→宿主落空）+ duplicate L121-137 + clearCell L175-192 + initRowParentAndColParent L194-215 + addNewCellToParentDescendants L220-236 + copyCellValue L163-173 + CellRowExpander 全算法 L32-213 + CellColExpander 全算法 L29-204（isAllowReuse 同父兄弟复用 + expandInplaceCount + P1-3.6-001 +offset 语义）+ CellNullExpander）；**runtime.mbt**（XptEvalScope（IEvalScope 投影）+ XptRuntime（evaluateCell L144/field=注入一等闭包，WI23 先例；fromScope L33-35；incAndGet/getAndInc/seq）+ ReportExpressionParser face L17-18（useEvalException+ExprFeatures.ALL 特性记录）+ ICellSetExecutable 枚举面 + CellRangeExecutable L31-77 + CellLayerCoordinateExecutable L32-79 + FilterCellSetExecutable L32-56 + ExpandedCellSet.filter）；**errors.mbt**（XptErrors L10-38 码表 verbatim + XptFail suberror typed carrier（nop-excel ErrorCode.define=宿主 先例）+ XptConstants 子集 + ReportParamErrors/ReportAuthErrors 常量面）。**(b)** 宿主零转写：renderer 五族/ExpandedSheetChartGenerator/core/dataset/core/record/core/imp/core/build ExcelToXptModelTransformer/core/functions/ReportEngine|ExpandedSheetEvaluator/pdf 31/docx 10/api 27/service 18/dao 27/web/app/codegen/demo/ext——零行转写。**(c)** moon.mod §4.4 声明 nop-core + nop-xlang（实消费=语义投影+注入，零 package import→WI11「声明未消费」登记，先例 WI12-WI29）；nop-record/nop-pdf/nop-ooxml/nop-excel narrowing 登记 module README。moon.work 第 62 member。module README（derivation + 关键发现 5 条 + 保真/降级表 18 行 + 24 文件探针钉表）+ INV-R1~R8 + `moon info` mbti ×1（gitignored，二次运行无 diff）+ 33 测试（坐标 to_text 语法向量 + A1 投影 + 布局 insert/remove/markProxy/layerCoordinate/静态格语义 + 展开行/列/组合+父格回队/空 clear-vs-remove/min-max 截断补齐/inplace 复用/上限 fail-fast + 处理器回调 two/three row/col + 注入闭包 evaluateCell/counters/fromScope + range/layer/filter executables + toAbsolute + 错误路径 missing-var-cell/max-expand-rows + 错误码 verbatim + 常量面）。
- 工具链事实（本 WI 新增）：trait 方法声明须 `fn method(Self, ...)` 形 + impl 侧 `pub impl T for S with fn method(...)`（`with method` 裸形非法）；trait 对象字面量入 match 臂须逐臂 `(Value::{} : &Trait)` 注解（match 臂统一推断不前传）；空 map 字面量禁 `{}`→`Map([])`；struct 同一性作 Map 键不可行（结构相等）→ table 分配 seq 序号承载（cell_same）；`(expr : Type)` 注解入调用实参须整层加括号 `Some((x : T))`；String 无 charcode_at→`get_char(i)`/`Int32::unsafe_to_char`；`Ok/Err` 出口触发 result_error_return lint→`raise` 形（子错误 suberror）；trait 对象默认方法不可用→驱动函数取 `&Trait` 参数承载 AbstractCellExpander 共享逻辑。
- 验证（runId exec-nef30-1，实跑）：根树 `moon check --deny-warn` / `--deny-warn --target all` / `moon fmt --check` 全 exit 0；`moon test --target all` RAW tails **wasm 1828 / wasm-gc 1789（1785+4 unsupported）/ js 1791 / native 1833（1831+2 unsupported）**——基线 1795/1756=1752+4/1758/1800=1798+2 均匀 **+33** 零回退零失败；成员级 `cd modules/nop-report && moon test --target all` 四后端全绿同数；包级 33/33×4（`-p entropy-cloud/nop-report/report`）；`moon info` 幂等无 diff；`node tools/check-test-counts.mjs 1828,1789,1791,1833` exit 0；age-docs 三检查 exit 0；`check-plan-receipt-format`（docs/plans/nop-engines-formats，directory 形）exit 0；`plan-status --check` exit 0（pending-reverify 符合预期——复审与 closure 归 coordinator/复审者）；check-log-order exit 0；snapshot payload 见本节 Verification pass 行（fixed-point 面——log 不内嵌哈希以闭自指环）；触碰面核验：仅 modules/nop-report/** + moon.work +1 行 + 本计划 + 本日志 + module map §6.5 nop-report 行——Nop 侧（上游 worktree 仅只读探针零改动）/其它 module/roadmap 零触碰，未 commit（交付归 coordinator）。偏差：①resolve_row/col_coordinates 空列表判异投影按上游两分支逐字（row 空→null、col 容忍空）——组合语义测试钉定；②markProxy Guard fail-loud 投影为 null-safe 幂等 walk（README 降级表）；③XptValue 闭枚举承载 object-graph 值域（dataset/runtime 对象=宿主），VRuntime 变体承载 scope 注入往返；④Phase 2 复审不自签——复审回执留 nef30-reverifier。


- 2026-12-28：复审 pass #reverify-nef30-reverifier-1-16adfa6e（nef30-reverifier 冷启动独立，零编辑）：闭裁决逐项源亲验全 pass（**偏差①亲验成立**：resolveRowCoordinates L47-103 空→null（L62-66）vs resolveColCoordinates L158-214 容忍空列表（仅判 cells==null）判异语义逐字一致；TableExpander L36 poll→removed/expanded skip→父格先行回队+L61-70 c/r/null 三臂分派+duplicateCell L109-161（expandSpan/expandOffset 缺省/startIndex=rowIndex+offset=P1-3.6-001/newIndex=index+span*expandIndex/expandInplaceCount 同父兄弟复用 minReuse-maxReuse-incSpan 计数序）；IXptRuntime :16/:144 evaluateCell 一等闭包注入+ExprFeatures.ALL 四旗投影；XptErrors **25/27 码逐字**（未携 2 码=undefined-chart/image-model-prop，宿主闭裁决 (b) 面——非阻塞观察按 25/27 口径）；narrowing 段+降级表 10+ 行/§6.5 行/moon.work L63 第 62 member/零 package import grep）；偏差②-⑤ sound；实质抽查 pass（coordinate to_text 向量/expand 分派/复用 6 行断言/resolve_layer/abs）；门禁全复跑 exit 0（1828/1789=1785+4/1791/1833=1831+2、包 33×4、moon info 幂等、counts/log-order）；snapshot 零漂移 payload=16adfa6e92df1bbddb54b7edcd6867391a7fec061aa5014f728615b0b6329065 base=6b89537177d9416193263c4b9821b28e0b08dc63
## Closure
- dispatch audit #audit-nef30-closure-auditor-1-d7687e4e to nef30-closure-auditor
- accepted #audit-nef30-closure-auditor-1-d7687e4e: 2026-12-29 WI30 nop-report 冷启动独立收口审计 pass（nef30-closure-auditor 零编辑，HEAD 6b895371）：snapshot 16 声明路径逐位复现 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb base=6b895371（复审回执后散文续写 lesson-10 renewal，16adfa6e 为执行/复审时点历史值）；实质抽检全 pass（get_cell_expander expand.mbt:327-338 三臂 vs L61-70 精确；resolve row-vs-col 空分歧 verbatim（helper.mbt:76+ None 折叠 vs :147+ 容忍）；零 import+WI11 narrowing 段（nop-core+nop-xlang 语义消费；record/pdf/ooxml/excel narrow）/moon.work L63 第 62 member/§6.5 行同步含 33 测试+宿主多数清单）；回执面 pass（8 pass 行语法合规直置 Verification、复审回执 #reverify-nef30-reverifier-1-16adfa6e、Draft Review 机读对 canonical、Executor 在案、Independence 五方互异、log WI30 节、plan-status exit 0、receipt-format 22 plans 0 malformed）；复跑 moon check --deny-warn(227 tasks)/moon fmt --check/age-docs 三检 exit 0、js -p report 33/33。roadmap WI30 勾选 post-commit（payload 外）。 payload=7b954709846671616585ef2a3fd64384c02655881eb30c35fdf40bced5e196fb ownership=whole-files



## Deferred But Adjudicated

（Excel/PDF/DOCX 渲染 → 宿主；数据集装配/IO → 宿主；未圈定面 → 后续 WI 扩展）
