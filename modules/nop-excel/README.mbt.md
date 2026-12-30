# nop-excel

`entropy-cloud/nop-excel` 是 nop 平台 MoonBit 移植的 Excel 纯逻辑有界子集
module（A1 单元格引用 parse/format 面 + bijective base-26 列号换算 +
EMU/px/pt 单位换算 + 字体宽度查表 + 内置数字格式 id↔格式串闭表 + Excel
日期模式识别与序列日期↔民用日期换算（1900 闰年 bug 兼容语义）+
ExcelErrorValue 错误值枚举面 + ExcelConstants 纯常量面 + ExcelErrors 错误码
面）：上游 `nop-format/nop-excel`（340 main java，45k 行——大模块）可移植面
为闭裁决圈定的 ~1.3k 行纯函数子集（Closed Adjudication (a)），其余为宿主面
（(b)/(d) 排除面确认）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-excel@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，为上游 HEAD `7baf095f` 祖先，`git merge-base --is-ancestor`
本执行亲验；本执行仅只读探针零改动）。逐文件探针钉定：

| 上游文件（pin 5b0e96ca） | 行锚 | 本 module 面 |
| --- | --- | --- |
| `util/ExcelCellRef.java` | L14/L73 | `src/excel/cellref.mbt` parse_cell_ref/safe_sheet_name/ExcelCellRef |
| `nop-core .../utils/CellReferenceHelper.java` | L38/L71/L92 | `src/excel/cellref.mbt` index_to_col_letters/col_letters_to_index/parse_position_ab_string |
| `nop-core .../table/CellPosition.java` + `CellRange.java` | L44-53/L131-155; L101/L116 | 包内 CellPosition/CellRange struct 投影（nop-core 不声明） |
| `util/UnitsHelper.java` | L46-48/L68/L70/L97/L107/L117 | `src/excel/units.mbt`（仅换算子集，299 行不整搬） |
| `util/ExcelFontWidth.java` | L22/L26 | `src/excel/fontwidth.mbt`（ExcelFont 依赖闭字段投影） |
| `format/BuiltinFormats.java` | L64/L68-79/L111/L125 | `src/excel/builtin_formats.mbt` 闭表 verbatim |
| `format/ExcelDateHelper.java` | L39-62/L73/L151/L245-263/L448-531/L538-561/L563-565/L580-602/L105-134 | `src/excel/date.mbt`（712 行仅取日期模式 + 序列日期子集） |
| `model/constants/ExcelErrorValue.java` | 全文 114 行 | `src/excel/error_value.mbt` 8 值枚举面 |
| `ExcelConstants.java` | L39 面 | `src/excel/constants.mbt` 纯常量子集 |
| `ExcelErrors.java` | 160 行 | `src/excel/errors.mbt` ARG/错误码面 + ExcelFail |

**关键发现（闭裁决逐项）**：

- **上游依赖投影、moon.mod 双声明零消费**（(c)）：上游 ExcelCellRef 依赖
  nop-core `CellPosition/CellRange` + nop-commons `StringHelper` → 以包内
  struct/助手承载（不声明消费）；nop-excel 对 nop-record 实测零消费（评审者
  `grep -rl "nop.record"` src/main/java 零命中，本执行复核零命中）——
  moon.mod 按 owner 行（module map §6.6）声明 nop-core + nop-record，两包
  实测零 import → WI11「声明未消费」口径登记（先例 WI12-WI24）。
- **A1 行号显示 +1 语义**：CellPosition.toABString 显示 `rowIndex+1`
  （0-based 内部 / 1-based 显示），roundtrip 面 `parse(format(x)) == x` 在
  测试钉定。
- **Excel 1900 闰年 bug 兼容语义逐字镜像**：setCalendar dayAdjust
  （wholeDays<61 → 0，否则 -1；1904 窗口 → 1904 起点 +1）；序列 60
  （虚构的 1900-02-29）按上游 lenient 归一化落 **1900-03-01**（上游注释
  L251-253 语义）；正反向 value>=60 → value++；Java lenient Calendar 归一化
  以 proleptic-Gregorian 日算术承载（Jan-60 溢出同构）。
- **日期模式 charset 为闭集、数字不在集内**（POI bug 镜像）：
  date_ptrn3b `^[\[\]yYmMdDhHsS\-T/年月日,. :"\\]+0*[ampAMP/]*$` 不含任意
  数字——`yyyy年m月d日` 命中、`2017年2月7日` 不命中（与上游一致），测试
  双向钉定；`[h]/[m]/[s]` elapsed 短路、`[DBNum1-3]`/`[$-...]`/`[颜色]`
  前缀剥离、`;` 首段切分、`;@` duplet 跳过、`\x` 转义剥离全部镜像
  L448-531 正则管线（手写无正则）。
- **isInternalDateFormat 闭域**：0x0e-0x16 + 0x2d/0x2e/0x2f（L538-561
  switch 逐值）。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/excel` | cellref（A1↔行列 + CellPosition/CellRange 投影 + sheet 引用）/ units / fontwidth / builtin_formats / date（模式识别 + 序列日期）/ error_value / constants / errors | INV-E1~E10 |

## Contract fixture roster (WI7)

Named contract fixture groups live in `src/excel/excel_contract_fixtures_wbtest.mbt`
(inline wbtest vectors — day-1 adjudication: a separate fixtures package would
duplicate the pub face and add a member for no reuse gain; the named wbtest
groups are referenceable by name for WI8/WI15). Each vector carries an upstream
line anchor (pin `5b0e96ca`) and a grade `[V]`（探针实证）/[S]（源码引用）/[U]（诚实未证）:

| 组名 | 面 | 锚（pin 5b0e96ca） | 等级 |
| --- | --- | --- | --- |
| FG-E0 | 宿主边界声明：xlsx 文件字节读写（zip + XML + POI XSSFWorkbook 运行时）= 宿主，无 API 面（absence = fail-loud），绝不静默降级 | README 降级表 (b)/(d) 行；live 探针 `nop.err.core.component.unknown-model-file-type`（WI7 log） | [V] |
| FG-E1 | excel-cellref-roundtrip：`parse(format(x)) == x` 双向 + A1 行号 +1 显示语义（0-based 内部 / 1-based 显示） | `ExcelCellRef.java` L14/L73、`CellReferenceHelper.java` L38/L71/L92、`CellPosition.java` L44-53/L131-155 | [V] |
| FG-E2 | excel-date-serialization：序列↔民用双向；1900 闰年 bug lenient 行（序列 60 → 1900-03-01；`value>=60 → value++`）；charset 闭集向量（`yyyy年m月d日` 命中 / `2017年2月7日` 不命中）；1904 窗口 | `ExcelDateHelper.java` L105-134/L245-263（注释 L251-253）/L448-531/L538-561 | [V] |
| FG-E3 | excel-error-value：8 值闭集 `get_text`/`from_text` 往返 + 未知文本 typed absence | `ExcelErrorValue.java` L14-63/L75-82/L91-98 | [V] |
| FG-E4 | excel-units：EMU/pt/px 换算向量 + 常量钉定 | `UnitsHelper.java` L46-48/L68/L97/L107/L117 | [V] |
| FG-E5 | excel-builtin-formats：id↔格式串闭表抽样 + `FIRST_USER_DEFINED_FORMAT_INDEX=164` | `BuiltinFormats.java` L64/L68-79/L111/L125 | [V] |

读写往返损失规则（纯逻辑可交付面声明）：本 module 只承载纯逻辑契约层；xlsx
文件字节读写为宿主面（FG-E0），文件级往返损失不可在本面观察，也不冒充兼容。

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| xlsx zip/XML 读写 | 宿主（或后续 WI） | 闭裁决 (b)/(d) 排除 |
| POI 运行时（XSSFWorkbook 等） | 宿主 | 闭裁决 (b)/(d) 排除 |
| `imp/`（ImportExcelParser/TreeTableDataParser） | 宿主 | 闭裁决 (b) 排除 |
| `chart/`、`renderer/`、`print/`、`resolver/`、`model/_gen` + Xpt* | 宿主 | 闭裁决 (b) 排除 |
| `format/ExcelFormatHelper.java`（POI 面） | 宿主 | 闭裁决 (b) 排除 |
| `util/ExcelDataValidationHelper.java` / `ExcelModelHelper.java` / `MultiLineConfigParser.java` | 宿主 | 闭裁决 (b) 排除 |
| `model/constants/` 其余常量枚举族（ExcelLineStyle/ExcelIndexedColors 等 32 类） | 按需取用、不整包搬（后续 WI 扩展面） | 闭裁决 (a) 尾注 |
| UnitsHelper 其余子集（fixedPointToDouble/列宽像素公式等） | 未取（299 行不整搬） | 闭裁决 (a) 子集限定 |
| ExcelDateHelper locale/timezone 注入换算（getJavaDate(date,tz) 族） | 未取（本面为窗口化纯算术子集） | 闭裁决 (a) 子集限定 |
| convertTime("HH:MM[:SS]") / parseYYYYMMDDDate | 未取（字符串解析面归宿主/后续 WI） | 执行者子集收窄（(a) 行锚未圈定） |
| isValidExcelDate `value > -Double.MIN_VALUE` | 投影为 `value >= 0.0`（负序列日仅源于 BAD_DATE） | 降级表登记 |
| NopException ErrorCode `.param()` 载荷 | ExcelFail 变体载荷折叠（code() 面保留） | 降级表登记 |
| ExcelCellRef.parse 返回 null 形 | typed `Result[.., ExcelFail]` 承载 | 投影 |
| ExcelFontWidth 静态 ConcurrentHashMap | ExcelFontWidthTable 值对象投影（注册表生命周期=调用方） | 投影 |
