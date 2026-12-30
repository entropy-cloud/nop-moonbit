# nop-report

`entropy-cloud/nop-report` 是 nop 平台 MoonBit 移植的报表（xpt）纯逻辑有界
子集 module（层次单元格坐标面 CellCoordinate/CellCoordinateHelper/
CellLayerCoordinate + 展开布局模型 ExpandedTable/Sheet/Row/Col/Cell（单向
链 right/down 网格、merge/proxy/expandIndex 语义）+ 行/列展开引擎
TableExpander（XptExpandType r/c 分派——**展开语义在本 module，不在
nop-excel**）+ 表达式注入面（IXptRuntime evaluateCell 按 WI23 先例投影为
注入的一等闭包；ReportExpressionParser ExprFeatures.ALL 面 +
ICellSetExecutable 族）+ XptErrors/param/auth 错误码面 + XptConstants）：
上游 `nop-report/`（191 main java，多子模块）可移植面为闭裁决圈定的
坐标/模型/展开/表达式注入/错误纯逻辑子集（Closed Adjudication (a)），其余
为宿主面（(b)/(d) 排除面确认）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-report/nop-report-core@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，为上游 HEAD `7baf095f` 祖先，`git merge-base --is-ancestor`
本执行亲验；本执行仅只读探针零改动）。逐文件探针钉定（均相对
`src/main/java/io/nop/report/core/`）：

| 上游文件（pin 5b0e96ca） | 行锚 | 本 module 面 |
| --- | --- | --- |
| `coordinate/CellCoordinate.java` | L13/L19-38 | `src/report/coordinate.mbt` CellCoordinate + to_text |
| `coordinate/CellLayerCoordinate.java` | L21/L27-67 | `src/report/coordinate.mbt` CellLayerCoordinate + has_parent + to_string |
| `coordinate/CellCoordinateHelper.java` | L29-45/L47-103/L105-117/L158-214/L223-265/L267-333 | `src/report/helper.mbt` resolve 全家 + get_row/col_expand_index |
| `model/ExpandedTable.java` | L38/L51-53/L90-100/L175-194/L322-333/L335-461/L463-549 | `src/report/table.mbt` ExpandedTable（maxExpandRows 配置面投影为注入字段） |
| `model/ExpandedSheet.java` | L23/L38-42 | `src/report/table.mbt` ExpandedSheet（name/model/table 面） |
| `model/ExpandedRow.java` | L21/L49-63/L117-137/L183-228/L262-306 | `src/report/table.mbt` ExpandedRow + visit_two/three_row |
| `model/ExpandedCol.java` | L20/L34-48/L51-57/L68-84/L111-119/L140-188 | `src/report/table.mbt` ExpandedCol + visit_two/three_col |
| `model/ExpandedCell.java` | L13/L89-105/L112-158/L242-257/L281-312/L367-386/L400-411/L428-445/L462-467/L534-582/L627-645/L792-828/L931-937 | `src/report/cell.mbt` ExpandedCell 全家 |
| `engine/expand/TableExpander.java` | L20-22/L26-34/L36-59/L61-70 | `src/report/expand.mbt` TableExpander（r/c 分派） |
| `engine/expand/ICellExpander.java` | L15-17 | `src/report/expand.mbt` trait ICellExpander |
| `engine/expand/AbstractCellExpander.java` | L36-42/L44-68/L70-87/L89-115/L121-137/L163-173/L175-192/L194-215/L220-236 | `src/report/expand.mbt` 驱动 + counter + clear/init/addNew/copy |
| `engine/expand/CellRowExpander.java` | L23-24/L32-51/L54-105/L109-161/L163-174/L178-213 | `src/report/expand.mbt` 行展开 |
| `engine/expand/CellColExpander.java` | L20-21/L29-48/L51-102/L105-166/L169-204 | `src/report/expand.mbt` 列展开 |
| `engine/expand/CellNullExpander.java` | L8-13 | `src/report/expand.mbt` CellNullExpander |
| `engine/IXptRuntime.java` | L16/:33-35（IEvalScope/fromScope）/L144（evaluateCell） | `src/report/runtime.mbt` XptRuntime（求值器=注入闭包，WI23 先例） |
| `expr/ReportExpressionParser.java` | L13/L17-18 | `src/report/runtime.mbt` ReportExpressionParser + ExprFeatures.ALL 面 |
| `expr/ICellSetExecutable.java` | L15-21 | `src/report/runtime.mbt` ICellSetExecutable 枚举面 |
| `expr/CellRangeExecutable.java` | L26/L31-43/L59-77 | `src/report/runtime.mbt` CellRangeExecutable |
| `expr/CellLayerCoordinateExecutable.java` | L27/L32-48/L60-79 | `src/report/runtime.mbt` CellLayerCoordinateExecutable |
| `expr/FilterCellSetExecutable.java` | L19/L32-38/L51-56 | `src/report/runtime.mbt` FilterCellSetExecutable |
| `XptErrors.java` | L10-38 + 全码表 | `src/report/errors.mbt` code strings verbatim + XptFail typed carrier |
| `XptConstants.java` | L13+ 常量面 | `src/report/errors.mbt` XptConstants 子集 |
| `ReportParamErrors.java` / `ReportAuthErrors.java` | 常量面 | `src/report/errors.mbt` code strings verbatim（仅常量面可取） |
| `nop-format/nop-excel .../Xpt*Model.java + constants/XptExpandType.java` | `XptSheetModel.java:10` import `_XptSheetModel` | `src/report/template.mbt` Xpt 模板语义镜像（消费面，经已交付 modules/nop-excel 语义） |

**关键发现（闭裁决逐项）**：

- **展开语义在 nop-report-core 的 engine/expand，而非 nop-excel**：Xpt*Model
  报表模板（_gen 闭面）上游在 `nop-format/nop-excel` model/，nop-report 侧
  只取消费面——本 module 以 `template.mbt` 局部 struct 镜像模板语义
  （XptCellModel/XptRowModel/XptSheetModel/XptColumnModel + ExpandType r/c），
  不重搬 _gen 机制。
- **表达式求值器=注入**（WI23 先例）：上游 IXptRuntime 骑 nop-xlang 表达式
  运行时（IEvalScope/ExprFeatures.ALL/IEvalAction）；本面把 evaluateCell/
  field/expandExpr/valueExpr 全部投影为一等闭包注入（XptRuntime +
  XptCellModel action 字段），parse/求值引擎本身 = 宿主接 nop-xlang。
- **deps 实态收窄**（(c)）：闭面实消费 nop-core（CellPosition/CellRange/
  IEvalScope/ErrorCode 语义）+ nop-xlang（ExprFeatures 解析面，求值器注入）
  ——两包均以包内投影承载，零 package import；nop-record（仅宿主
  `core/record/` IO）/nop-pdf/nop-ooxml（仅宿主渲染）闭面零消费；
  nop-excel 仅 Xpt 模板语义（已交付 module 镜像）。moon.mod 按「声明未消费」
  口径声明 nop-core + nop-xlang（WI11 家族先例 WI12-WI25），nop-record/
  nop-pdf/nop-ooxml/nop-excel 的 narrowing 在本 README 登记。
- **展开算法 r/c 对称**：行/列平等对待（ExpandedTable.java L35-37 注释），
  TableExpander L62-66 按 XptExpandType 分派 c→CellColExpander、r→
  CellRowExpander、else→CellNullExpander；父格未展开先回队（L45-55）；空
  展开列表 clearCell（markEvaluated）或 shouldRemoveEmpty 删格；
  expandInplaceCount 复用预留行/列（isAllowReuse：同父兄弟可复用）；
  P1-3.6-001 语义（展开区域起点 +offset）逐字保留。
- **identity 承载**：Java 对象图按引用同一性维护（cellMap/IdentityHashMap/
  descendants contains）；MoonBit Map 为结构相等键，本面以 table 分配的
  `seq` 序号承载同一性（cell_same），语义等价、降级表登记。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/report` | coordinate（层次坐标 + A1 投影）/ helper（resolve 全家 + CellRange 投影）/ template（Xpt 模板语义镜像 + XptValue）/ cell（ExpandedCell）/ table（ExpandedTable/Sheet/Row/Col + 处理器回调面）/ expand（TableExpander + r/c 展开引擎）/ runtime（XptRuntime 注入闭包 + 表达式解析面 + cell-set executables）/ errors（XptErrors/XptConstants/param/auth） | INV-R1~R8 |

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| `core/engine/renderer/`（Csv/Html/Fods/Rtf/Xlsx + ReportRenderHelper） | 宿主（接同层格式 module） | 闭裁决 (b) 排除 |
| `engine/ExpandedSheetChartGenerator` | 宿主 | 闭裁决 (b) 排除 |
| `core/dataset/`（ReportDataSet/KeyedReportDataSet/DynamicReportDataSet 装配） | 宿主（expand 的 ds 分支落空→空列表） | 闭裁决 (b) 排除 |
| `core/record/`（ExcelRecordInput/Output IO） | 宿主 | 闭裁决 (b) 排除 |
| `core/imp/`（XlsxDslModelLoader/ExcelTemplateToXptModelTransformer） | 宿主 | 闭裁决 (b) 排除 |
| `core/build/ExcelToXptModelTransformer` | 宿主 | 闭裁决 (b) 排除 |
| `core/functions/`（ReportFunctions/RankCompute） | 宿主 | 闭裁决 (b) 排除 |
| `engine/ReportEngine` / `ExpandedSheetEvaluator`（渲染编排） | 宿主 | 闭裁决 (b) 排除 |
| pdf 31 / docx 10 / api 27 / service 18 / dao 27 / web/app/codegen/demo/ext | 宿主 | 闭裁决 (b) 排除 |
| Xpt*Model/_gen 模板机制（nop-format/nop-excel） | 模板语义镜像（template.mbt 消费面） | 闭裁决 (a) 消费面 |
| HtmlRenderHelper dumpHtml 调试分支（AbstractCellExpander L66-67） | 未取（workbook/dump 面=宿主） | 闭裁决 (a) 子集限定 |
| NopReportCoreConfigs.CFG_MAX_EXPAND_ROWS 配置面 | ExpandedTable.max_expand_rows 注入字段（默认 0=不限） | 投影 |
| NopException ErrorCode `.param()` 载荷 | XptFail 变体载荷折叠（code() 面保留） | 降级表登记 |
| ExcelColumnConfig/ExcelPageMargins 等版面模型 | XptColumnModel 宽度/隐藏 + Sheet 面（仅 layout 所需） | 降级表登记 |
| CollectionHelper.toIterator / intersection / Limit/FillMinIterator | value_to_iterator / intersect_cells / max/min 截断补齐投影 | 投影 |
| markProxy Guard（!isProxyCell() fail-loud） | null-safe 幂等 walk（乱边容忍） | 降级表登记 |
| IXptRuntime i18n/dict/SQL 安全/子报表/cleanup/formula 族 | 未取（宿主 runtime 面） | 闭裁决 (a) 子集限定 |
| 对象同一性（IdentityHashMap/引用 contains） | table 分配 seq 序号承载（cell_same） | 降级表登记 |

## WI8 声明消费闭裁决（first-of-kind「声明已消费」翻转，ruling 9 选项 (i)）

本 module moon.mod 原为 WI11「声明未消费」家族（声明 nop-core + nop-xlang、包级零 import）。WI8 竖切片集成夹具翻转记法首例：追加声明依赖 `entropy-cloud/nop-rule@0.1.0`、`entropy-cloud/nop-record@0.1.0`、`entropy-cloud/nop-record-codec@0.1.0`，经 `src/report/moon.pkg` `import { ... } for "wbtest"` 五包导入（tree/matrix/model/mapping/codec），**仅集成夹具消费**（`report_slice_fixtures_wbtest.mbt`）；便携面本体仍零 import。nop-pdf/nop-ooxml 保持 declared-unconsumed（宿主渲染）；nop-excel 维持 Xpt 模板语义消费（闭裁决 (a)）。偏差对齐 owner doc `data-formats-and-records.md` §10（D-37–D-41，权威源 §10 首段钉定）。

## 值域桥损失规则表（WI8，对齐 §10 D-37）

| 桥段 | 上游形 | 本面投影 | 损失/拒绝 |
| --- | --- | --- | --- |
| rule `Value.VDec` → record `Value.VFloat` | BigDecimal(unscaled, scale) | 最近 f64（unscaled·10⁻ˢᶜᵃˡᵉ） | 精度损失（loss 登记 `rule.dec->record.f64`） |
| rule/record `VInt(Int64)` → codec `FieldValue.VInt` | long | Int64 直投（TI64 往返无损） | 无 |
| record `VInt` → XptValue `VInt(Int32)` | long | 越出 Int32 域 → `BridgeReject::Int32Overflow` fail-loud | 显式拒绝（不截断） |
| record `VString` → codec `TFixedStr(n)` | 定长 ASCII | 超长 → `DecodeLengthTooLong` fail-loud；尾随空格 decode 裁尾 | 拒绝 + 裁尾损失 |
| record `VFloat` → codec `TF64`/XptValue `VDouble` | double | 位投影往返 | 无损 |
| record `VList` → XptValue `VList` | Collection | 逐项递归；空列表 → `value_to_iterator` 空展开 | 无 |
| record `VMap` → XptValue | Map | 无投影 → `BridgeReject::MapProjection` fail-loud | 显式拒绝 |
| codec `VBytes` → XptValue | byte[] | hex 文本投影 | loss 登记 `codec.bytes->hex-text` |
| 错误族贯通 | NopException 单族 | RuleError(5)/MappingError(7)/CodecError(10)/XptFail 变体族逐段保留，断言终态错误码 + 阶段标识 | D-40 |

## Contract fixture roster (WI8) — `report-slice` 命名组

文件：`src/report/report_slice_fixtures_wbtest.mbt`（module 内联 wbtest 命名组，带上游行锚与等级；既有夹具组零新增向量零触碰；消费形裁决见 owner doc §10 D-41）。

| 组 | 内容 | 等级 |
| --- | --- | --- |
| slice-bridge | 值域桥逐项往返 + 损失点：rule Value→record Value（Dec→f64 精度损失登记）、Int64 载体经 codec TI64 无损 + Int32 越界 fail-loud、FixedStr 补空格/裁尾/超长拒绝、f64 位投影、list/nested/empty 投影、VMap 拒绝、VBytes hex 损失 | [V]（损失规则逐项断言）+ [S]（桥面 = 本计划新增集成面锚 §10） |
| slice-e2e | rule 决策树（first-match）+ 决策矩阵（行列交叉/缺格 NULL_ACTION）→ 值桥 → record-mapping（from/valueMapper/computeExpr 注入闭包/StdDataType）→ codec encode_packet/decode_packet 往返 → XptValue → Xpt 模板（merge/span + r 展开多行）→ TableExpander 展开 → ExpandedTable 确定性 JSON 文本 `r0[TITLE#-1=REPORT];r1[A#0=HIGH,B#-1=120];…` + 状态行 `status=ok rows=4 cols=3`；空展开 shouldRemoveEmpty 删除形；expandInplaceCount 复用（CellRowExpander.java :131/:209-212）。值求值由驱动注入（编排 = 宿主） | [V]（产物逐字断言）+ [S]（展开链行锚探针 A） |
| slice-reject | 全链 typed 拒绝传播：rule EOutputEmpty/EWeightSizeMismatch/EDimOverflow、mapping EFieldMandatory/EConvertFailed、codec UnsupportedPacketLengthFieldLength/AttributeNotImplemented/NoEnoughData/FieldMissing、report MissingVarCell/MaxExpandRowsExceeded——逐段注入断言终态错误码 + 阶段标识 | [V] |
| slice-consume | codec-* 家族经声明依赖实调用（encode_packet/decode_packet/encode_field/decode_field）；FG-E1 锚经本包 A1 投影面 position_to_ab_string 按名断言（FG-E 向量仍在 modules/nop-excel，零新增）；XptExpandType r/c 语义消费面；宿主渲染/文件通道 typed fail-loud 码面声明（ERR_XPT_UNSUPPORTED_RENDER_TYPE/unsupported-xpt-file-type；FG-O*/pdf-*/svg-*/markdown-* 家族按名引用、向量零触碰） | [V] + [S] |
