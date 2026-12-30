# 文档/二进制格式与 Record Mapping

> 何时读我：要移植 Nop 的 Excel/OOXML/PDF/record 解析、做格式转换、或实现 record-mapping 的字段变换与条件校验时。
> 证据：`~/app/nop-entropy/nop-format/` 源码与行数实测、`~/app/nop-entropy/docs-for-ai/02-core-guides/record-mapping.md`。`[S]` 源码/官方文档。
> 已交付实现：本文上游研究面中各格式模块可移植面已逐项落 `modules/nop-record`、`modules/nop-record-codec`（原 `nop-record-netty`，ISS-0022 改名）、`modules/nop-excel`、`modules/nop-ooxml`、`modules/nop-pdf`、`modules/nop-svg`、`modules/nop-markdown-ext`（状态权威：`docs/architecture/nop-moonbit-module-map.md` §6.6）。

## 1. 模块地图（实测 Java 行数）

| 模块 | 文件 | Java 行 | 职责 | MoonBit 相关性 |
| --- | --- | --- | --- | --- |
| `nop-format/nop-excel` | 364 | 45,057 | Excel 读写 | **高** |
| `nop-format/nop-ooxml` | 173 | 37,697 | OOXML 包（docx/xlsx/pptx） | **高** |
| `nop-format/nop-record` | 171 | 22,101 | 记录/表格数据模型 | **高** |
| `nop-format/nop-pdf` | 174 | 21,166 | PDF 解析/生成 | 中–高 |
| `nop-format/nop-office-model` | — | — | Office 共享叶子模型（字体/样式/边框/颜色/对齐） | 中 |
| `nop-format/nop-office-doc-model` | — | — | Word 文档结构模型 | 中 |
| `nop-format/nop-markdown-ext` | — | — | Markdown 扩展 | **高** |
| `nop-format/nop-svg` | — | — | SVG 生成/解析 | **高** |
| `nop-format/nop-mermaid` | — | — | Mermaid 图 | 中 |
| `nop-format/nop-canvas2d` | — | — | Java2D Canvas 语义 | 否（渲染） |
| `nop-format/nop-chart-echarts` | — | — | ECharts 静态渲染（GraalJS） | 否 |
| `nop-format/nop-chart-export` | — | — | 图表导出壳 + option 适配 | 中（模型） |
| `nop-format/nop-tablesaw` | — | — | 表格数据分析 | 中 |
| `nop-format/nop-converter` | — | — | 格式转换 | 中 |
| `nop-format/nop-record-netty` | — | — | 二进制 record 的网络编解码 | **高**（编解码） |

## 2. Record 模型与 record-mapping

`record-mapping.md` 的默认结论 `[S]`：

1. `record-mapping` 默认是**字段变换 + 类型转换 + 条件校验**的统一入口，不只是简单拷贝。
2. 规则依赖 route、来源字段、上下文变量或条件分支时，优先放在 mapping 里，而不是先做独立的静态消息校验模型。
3. `field.when + mandatory + schema` 是“条件成立时字段才必填、才需要校验”的默认写法。
4. 嵌套对象/Map/List 用 `mapping` / `itemMapping` 递归，不要指望单个 `<schema/>` 完成整棵对象树的业务校验。
5. gateway 的 `requestMapping.bodyMapping` / `responseMapping.bodyMapping` 同时承担转换和 route-specific 校验。

DSL 形态：

```xml
<definitions x:schema="/nop/schema/record/record-mappings.xdef">
  <mapping name="CreateOrderRequest_to_OrderCmd">
    <fields>
      <field from="userId" name="operatorId" mandatory="true">
        <schema type="String"/>
      </field>
    </fields>
  </mapping>
</definitions>
```

不适合的场景：脱离 route 的平台级静态契约、完整对象树的通用 schema 校验器（那是 `SchemaBasedValidator`）、无规则差异的一对一复制。

`x:post-extends` 的 `GenReverseMappings` 反向名语义（record-mapping-gen.xlib inline JS 锚，nop-dsl-compat WI9/WI13 实测）：`reverseMappingName` 用 `split('_to_')` 且仅 `parts.length == 2` 时生成 `parts[1] + '_to_' + parts[0]`，否则不生成。**JS split 空侧计入**——`_to_a` → `a_to_`、`a_to_` → `_to_a`、`_to_` → `_to_` 这类退化名**生成**退化反向名，只有全空名走 JS falsy 守卫不生成；含两个分隔符的名字（`a_to_b_to_c`）不生成。移植时禁止用「两侧非空 ⇔ split 长度为 2」的等价式改写：MoonBit 手写扫描需按「首切分 + 其后无第二分隔符」判定，空侧参与拼接而非被过滤。

MoonBit 映射：

```moonbit
///|
pub(all) struct FieldRule {
  from : String
  to : String
  when_ : (Value) -> Bool
  mandatory : Bool
  schema : Schema?
}

///|
pub fn apply_rules(input : Map[String, Value], rules : Array[FieldRule]) -> Result[Map[String, Value], Array[ValidationError]] {
  // 逐条：条件 → 取值 → 类型转换 → schema 校验 → 写入输出
  ...
}
```

## 3. 格式解析的通用结构

这些格式本质是三类：

| 类别 | 例子 | MoonBit 策略 |
| --- | --- | --- |
| 文本标记格式 | Markdown、SVG、Mermaid | `StringView` + 手写 RD（参考 `../01-parsing/parser-landscape.md`） |
| Zip 容器 + XML | OOXML（docx/xlsx/pptx） | zip 解析（宿主或库）+ XML 解析 + 自有模型 |
| 二进制格式 | PDF、record-netty | `Bytes`/`FixedArray[Byte]` + 手写字节解析 |
| 表格模型 | Excel、record、tablesaw | 行列模型 + 类型系统（cell → Value） |

共同点：**先解析成中立的模型，再做业务处理/渲染**。MoonBit 适合模型与解析，不适合 PDF 渲染/Canvas 绘制。

## 4. 移植优先级

1. `nop-record` 模型 + `record-mapping` 执行器（数据变换核心）。
2. `nop-record-netty` 的二进制编解码。
3. `nop-excel` 的读取（xlsx 是 zip + XML）。
4. `nop-ooxml` 的包/部件模型。
5. `nop-markdown-ext`、`nop-svg`。
6. `nop-pdf` 的解析（生成/渲染靠宿主）。
7. `nop-tablesaw` 的分析函数（如果确实需要）。
8. 不移植 Canvas2D、ECharts、图表导出渲染。

## 5. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 把格式解析写成一次性大函数 | 分层：容器 → 部件 → 模型 |
| 用 String 处理二进制 | `Bytes` / `FixedArray[Byte]` |
| 忽略 zip 容器（OOXML 本质是 zip） | 先解容器再解 XML |
| 用单个 schema 校验整棵树 | `mapping`/`itemMapping` 递归 |
| record-mapping 当契约文档 | 它是 route-specific 转换/校验 |
| 在 MoonBit 里做 PDF 渲染 | 解析可移植，渲染靠宿主 |
| 忽略编码/字节序 | 显式 UTF-8/UTF-16/端序 |

## 6. Excel/OOXML 外部契约四态裁决（engine-compat WI7）

范围口径：本节裁决 Excel/OOXML 文档格式面的**纯逻辑契约层**可交付面与边界登记；不承诺 xlsx/docx/pptx 文件字节读写 parity（§3「Zip 容器 + XML」类的宿主面）。Oracle 全程只读：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）与 `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）。

探针证据锚（replayable，探针工作区为 Nop 侧 gitignored `_tmp/`）：

- **kernel-cli convert xlsx 不可达（live 复测，WI7）**：在 `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` 执行 `java -jar nop-kernel/nop-kernel-cli/target/nop-kernel-cli-2.0.0-SNAPSHOT.jar convert _tmp/wi7-probe/probe.record-mappings.xlsx -o "$PWD/_tmp/wi7-probe/out.record-mappings.xlsx"`（输入为最小 xlsx 名形占位文件，RAW 输出落 `_tmp/wi7-probe/probe.log`）→ **exit 1**，行首异常行 `io.nop.api.core.exceptions.NopException: NopException[seq=1,status=-1,errorCode=nop.err.core.component.unknown-model-file-type,params={fileType=record-mappings.xlsx},desc=未知的模型文件类型:record-mappings.xlsx]`——`record-mappings.xlsx` loader 未在 kernel-cli 注册，与 `nop-compat/suite/drivers/cli/convert.md` §a 冻结口径一致；quarkus `nop-cli` convert 失败 exit code 不可靠，非 oracle（同 §a）。
- **suite 无 format driver/case 存在性探针**：`git ls-tree -r --name-only HEAD`（migration checkout @ `cc59fa9a`）下 suite drivers/ 仅 cli/config/dsl/graphql/http/rpc/storage/xt(px) 目录形（17 份契约 md，零 `drivers/format/`），suite cases/ 零 `format/` 目录——INV-WI1-R1 禁止注册未声明 driver。
- **nop-excel 读写面宿主行复核**：pin `5b0e96ca` 下 `git grep -l "org.apache.poi" -- nop-format/nop-excel` 命中 13 文件（POI 绑定面）；宿主目录实测在树（`imp/`、`chart/`、`renderer/`、`print/`、`resolver/`、`model/`、`format/`、`util/`）；POI `XSSFWorkbook` 仅以注释引用于上游 `UnitsHelper.java` L61（数字宽度常数来源注记，非运行时依赖）。
- **nop-ooxml 宿主面复核**：pin `5b0e96ca` 下模块族实测 `nop-ooxml-common/-docx/-markdown/-pptx/-xlsx`；`nop-ooxml-docx` main java 19 文件、`nop-ooxml-pptx` 5 文件（高层对象模型 = 宿主）；zip OPC 运行时面实测于 `nop-ooxml-common`（`OfficePackage.java`/`impl/ResourceOfficePackagePart.java`/`IOfficePackagePart.java`，`git grep -l "ZipResourceStore\|IZipOutput"` 命中）。

四态裁决表（逐构造，锚 = 实名文件/行或探针 RAW）：

| 状态 | 构造面 | MoonBit 载体 | 锚 |
| --- | --- | --- | --- |
| 支持 | cellref A1↔行列 parse/format 往返、A1 行号 +1 显示语义、CellPosition/CellRange、safe_sheet_name | `modules/nop-excel` FG-E1 | `ExcelCellRef.java` L14/L73、`CellReferenceHelper.java` L38/L71/L92、`CellPosition.java` L44-53/L131-155 |
| 支持 | units EMU/pt/px 换算、fontwidth 查表、builtin_formats 闭表、constants、error_value 8 值 | FG-E4/FG-E5/FG-E3 + README 逐文件表 | `UnitsHelper.java` L46-48/L68/L97/L107/L117、`BuiltinFormats.java` L64/L68-79/L111/L125、`ExcelErrorValue.java` L14-63 |
| 支持 | date 模式识别（charset 闭集、数字不命中）+ 序列日期↔民用日期双向（1900 闰年 bug 兼容：序列 60 → 1900-03-01 lenient、`value>=60 → value++`） | FG-E2 | `ExcelDateHelper.java` L105-134/L245-263/L448-531/L538-561 |
| 支持 | OPC part-name M1.x 校验 + 自然序比较（数字段数值胜词典序、前导零长度尾差 quirk） | `modules/nop-ooxml` FG-O1/FG-O2 | `PackagePartName.java` M1.x、compare L433/L449 |
| 支持 | `_rels` URI resolve/relativize/combine/encode/decode、relationship-part 派生 | FG-O3 | `PackagingURIHelper.java` L257/L445/L460/L224/L237/L541/L577/L669/L508 |
| 支持 | content-type RFC 2616 解析核 + relationship_types/content_types/namespaces 闭表 | FG-O4/FG-O5 | `internal/ContentType.java`（252 行）、`PackageRelationshipTypes.java` L36-L131、`ContentTypes.java` L34-86/L118-136 |
| 显式拒绝 | 未校验通过的 part-name / 非法 content-type / 非法 URI：typed fail-loud（`ERR_OOXML_INVALID_PART_PATH`/`ERR_OOXML_INVALID_FORMAT`/`FailInvalidUri`），不发明兼容行为 | FG-O1/FG-O4 拒绝形向量 | 各 typed Err 载体（module README 保真表「投影」行） |
| channel-gap | xlsx zip/XML 文件字节读写 + POI 运行时 | 无 API 面（宿主，absence = fail-loud） | FG-E0；探针「nop-excel 读写面宿主行复核」（13 POI 文件 @pin）；README 降级表 (b)/(d) |
| channel-gap | OPC zip 容器运行时、XML 解析/生成、docx/pptx 高层对象模型 | 无 API 面（宿主） | FG-O0；探针「nop-ooxml 宿主面复核」（docx 19 / pptx 5 main java、`OfficePackage.java` zip 面实锚）；README 降级表 (b)/(d) |
| channel-gap | kernel-cli convert xlsx 交换通道 | 不落 case、不冒充 | live 探针 RAW（`unknown-model-file-type`，exit 1）；`nop-compat/suite/drivers/cli/convert.md` §a |
| channel-gap | quarkus nop-cli convert 通道（含 xlsx loader） | 非 oracle（失败形态 exit code 不可靠），不用于证据 | `nop-compat/suite/drivers/cli/convert.md` §a |
| Deferred | format surface driver/case 扩容（xlsx/docx/pptx 文件级 parity） | 不在本计划；reopening event = ISS-0054 类人类批准或 nop-parity-acceptance 落 format carrier | `support-matrix.json` moonbit surfaces `format` 条目（not-run/missing-capability + WI7 note） |

与 Nop 参考语义的已知偏差清单（源 = 两 module README 降级表，续 D- 序号；D-1 起为本清单起点）：

| # | 偏差 | 上游面 | 本面形态 | 源 |
| --- | --- | --- | --- | --- |
| D-1 | `isValidExcelDate` 负值守卫收窄 | `value > -Double.MIN_VALUE` | `value >= 0.0`（负序列日仅源于 BAD_DATE） | nop-excel README 降级表 |
| D-2 | NopException `.param()` 载荷折叠 | ErrorCode 参数化载荷 | ExcelFail/OoxmlFail 变体载荷折叠，`code()` 面保留 | 两 module README 降级表 |
| D-3 | `parse` null 返回 → typed Result | 上游 null 形 | `Result[.., ExcelFail/OoxmlFail]` | 两 module README 投影行 |
| D-4 | `java.net.URI` 投影不完整 | toURI 10 步归一化 | path-string 面 + step-5 反斜杠归一化 + RFC 3986 merge/remove_dot_segments 手写；其余 toURI 步未取 | nop-ooxml README 降级表 |
| D-5 | decodeURI 逐 %HH → char（POI quirk） | 非双射 | UTF-8 字节序列合成（encode/decode 双射保持）；astral 码点 → U+FFFD | nop-ooxml README 降级表 |
| D-6 | 自然序 javadoc 背离（D-O2/D-O3 钉） | javadoc 称 mixed-case 词典序 | 代码为准：lowercase 先行、数字段数值胜、前导零长度尾差无回落 0 | nop-ooxml README 关键发现 + FG-O2 |
| D-7 | relativizeURI javadoc 例实参转置（D-O1 钉） | javadoc 示例 | 代码为准：`'../document.xml'` 形 | nop-ooxml README 关键发现 + FG-O3 |
| D-8 | combine 双斜杠分支返回空串 | 上游 L237 原样 quirk | verbatim 镜像 | nop-ooxml README + FG-O3 |
| D-9 | ContentType 参数 HashMap 序 | 无序 | Array[(K,V)] 插入序（toString 确定性投影） | nop-ooxml README 投影行 |
| D-10 | compare(BigInteger) | 任意精度数字段 | 前导零修剪 + 长度 + 逐位数字差比较（pchar 闭面内非负数字段 BigInteger-exact，无 Int64 上界） | nop-ooxml README 降级表；`part_name.mbt:446-478` compare_numeric_runs |
| D-11 | encode 空白集 / decode 守卫 | `Character.isWhitespace` 全表 | ASCII 空白 + NBSP 闭集；`(length - i) < 2` 字面守卫 typed Err | nop-ooxml README 降级表 |
| D-12 | UnitsHelper 299 行子集限定 | 全量 | 换算子集（fixedPointToDouble/列宽像素公式未取） | nop-excel README 降级表 |

可复用夹具清单（Phase 2/3 定案；权威表 = 两 module README「Contract fixture roster (WI7)」节）：nop-excel FG-E0–E5（宿主边界声明 / cellref 往返 / date 序列化 / error-value / units / builtin_formats）、nop-ooxml FG-O0–O5（宿主边界声明 / part-name 校验 / 自然序 / URI 往返 / content-type / 闭表抽样），均为 module 内联 wbtest 命名组，带上游行锚与 `[V]/[S]/[U]` 等级，WI8/WI15 按名引用。§4.1 交付口径 = 契约层证据 + 可复用夹具 + channel-gap 登记，非文件字节 parity；无 case 面不宣称兼容。

## 7. PDF/SVG/Markdown 外部契约四态裁决与缺失 module 边界登记（engine-compat WI15）

范围口径：本节裁决 PDF/SVG/Markdown 三格式**纯逻辑契约层**可交付面与五缺失 module 边界登记；不承诺 pdf/svg/markdown 文件字节级 parity。Oracle 全程只读：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）与 `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）。MoonBit 载体 = `modules/nop-pdf`（WI27）、`modules/nop-svg`（WI28）、`modules/nop-markdown-ext`（WI29）三 module 契约夹具（本节「可复用夹具清单」）。

探针证据锚（replayable，探针工作区为 Nop 侧 gitignored `_tmp/`；2026-12-30 实测）：

- **nop-pdf 宿主面 PDFBox import 复核**：pin `5b0e96ca` 下 `git grep -l "org.apache.pdfbox" -- nop-format/nop-pdf` 命中 pom.xml + 21 main java（PdfDoc、text/ 三 Stripper、extract/parser 四件、tabula 七件、outline/census/verify/toc 路由与渲染面）+ 14 test java（142 main java 总量）；PDFBox 解析/渲染/生成 IO 全域 = 宿主。（22→21/五→四/八→七勘误：WI15 closure 回执 + WI12 开放式审核 F-2。）
- **nop-svg 宿主面 AWT/XXml 复核**：pin `5b0e96ca` 下 `git grep -l -i "java.awt|xxml|org.w3c"`（大小写不敏感）命中 4 main java（`ISVGPathIterator.java`、`SVGPath.java`、`SVGTransform.java`、`AWTPathProducer.java`）+ 1 test（12 main java 总量）；`ext/SVGTransformExtension` XXmlNode DOM 面 = 宿主（module README 降级表）；AWT Shape 门面/渲染 = 宿主。
- **nop-markdown-ext 宿主面 commonmark 复核**：pin `5b0e96ca` 下 `git grep -l -i "commonmark" -- nop-format/nop-markdown-ext` 命中 pom.xml + 6 main java（`MarkdownNormalizer.java`、`math/MathBlock.java`、`MathBlockParser.java`、`MathExtension.java`、`MathNode.java`、`MathNodeRenderer.java`；6 main java 429 行总量）；commonmark 管线/SPI/资源 IO = 宿主（宿主库实态 commonmark 非 flexmark、无 XXmlNode——WI29 Closed Adjudication 源实态）。（5→6 勘误：WI12 开放式审核 F-2——原「5」与同句六文件点名及 429 行总量矛盾，统一为 6。）
- **缺失 module 五面 main java 计数复核（pin `5b0e96ca`，`git ls-tree -r --name-only` 实测）**：`nop-format/nop-office-model` 27 / `nop-office-doc-model` 74 / `nop-mermaid` 57 / `nop-converter` 38 / `nop-tablesaw` 9 main java——MoonBit 侧 `modules/` 无对应 module（ls 实测）、module map §6.6 无立项行；engine-compat roadmap Cross-Cutting 明文按 WI15 显式降级/拒绝口径处理。可移植性判定：office-model/office-doc-model = Word 文档高层对象模型（宿主 OOXML 域）；mermaid = ANTLR4 语法引擎（`nop-antlr4-common` 依赖实锚）；converter = OOXML 间转换编排（xlsx/docx 依赖实锚）；tablesaw = 第三方 DataFrame 库绑定（`tablesaw-core` 依赖实锚）——五者均无 MoonBit 对应立项，边界登记见下表 channel-gap 行。
- **suite 无 format driver/case 存在性探针（`git ls-tree -r --name-only HEAD` @ `cc59fa9a`）**：`nop-compat/nop-compat-suite/.../drivers/` 仅 cli(2)/config/dsl(8 含 xt)/graphql/http/rpc(2)/storage 契约 md 共 17 份，零 `drivers/format/`；`cases/` 仅 cli/config/dsl/graphql/http/rpc/storage 顶层目录，零 `cases/format/`——MoonBit 侧只读镜像 `nop-compat/suite/` 同形实测（INV-WI1-R1 禁止注册未声明 driver）。

四态裁决表（逐构造，锚 = 实名文件/行或探针 RAW）：

| 状态 | 构造面 | MoonBit 载体 | 锚 |
| --- | --- | --- | --- |
| 支持 | TOC 行检测三形态（物理页 / 逻辑页 `3-1` / 中文汇编卷 `附件一-1`）+ clean_title + title < 3 丢弃 + 逻辑页 pageNo=None + 非数值 ref 整条丢弃（NaN 守卫） | `modules/nop-pdf` 夹具组 `pdf-toc` | `toc/TocLineDetector.java` TOC_ENTRY_RE L19 + headingize :182 NaN 守卫 |
| 支持 | TocKeys 键化/匹配往返：keyify（NFKC 降级投影）+ keyMatch 双向 min-4 前缀 + find_line + title_level 两档 | `pdf-toc` | `toc/TocKeys.java` L14/L16-19/L29/L46/L55/L65 |
| 支持 | 回填判据面：v2 outline 精确键/窗口替换/降序插入/深度钳 1..6；v1 toc isTocPage≥3 门/front-20%/maxGap=3/Figure-Table-样例过滤/tocDepth/pageOffset off 2..40 四重采纳/单调扫描/claimed+usedLines 去重/页顶兜底诚实未匹配 | `pdf-backfill` | `toc/OutlineBackfiller.java` L40、`toc/TocBackfiller.java` L55/L45/L136/L197 |
| 支持 | tabula 几何基元：Rectangle ILL_DEFINED_ORDER 迹序比较（vert ratio > 0.4 x-compare）、Ruling normalize within(angle,{0,180,90,270},1) 吸附、nearlyIntersects 2px/1px 探针、CohenSutherlandClipping clip stale-region 语义（越界全舍 None） | `pdf-geom` | `tabula/Rectangle.java` L19/L32、`tabula/Ruling.java` L34/L153/L157、`tabula/CohenSutherlandClipping.java` L21/L68 |
| 支持 | 四比较器排序往返：TLBased(top→left L15)/YDiffBased(|dy|≤1→left L22)/LineBased(中线带→left L24)/VOverlap(y 离散直判; 双比率<0.2→minY; else minX L30) | `pdf-cmp` | `extract/cmp/*.java` compare 行锚 |
| 支持 | census 载体面：DocumentStats 七字段 + accumulate 算术投影、ImageCensusEntry 构造序 verbatim + keep/repeated 判定 | `pdf-census` | `census/ImageCensus.java` 载体行 + module README INV-P8 |
| 支持 | path `d` 事件解析往返：全命令字母 M/L/H/V/C/S/Q/T/A/Z（隐式重复/相对绝对事件对/科学计数/弧 flag 闭域 '0'/'1'）+ trailing-garbage 守卫 | `modules/nop-svg` 夹具组 `svg-path` | `parse/SVGPathParser.java` L66-L207 命令循环 |
| 支持 | transform 解析往返 + Matrix 数学：matrix/translate/scale/rotate 单式+中心形/skewX/skewY；`)` 不消费怪癖（L227/L317/L375）钉定；rotate_about T·R·T⁻¹/concatenate 追加者先施/invert 行列式 | `svg-transform`/`svg-matrix` | `parse/SVGTransformParser.java` L227/L317/L375、`model/SVGTransform.java` L102/L109/L116/L152/L181 |
| 支持 | computeArc 椭圆弧端点→中心换算：radii scaling guard、sign=(laf==sf)?-1:1、±360 sweep 调整 + %360 归一；arcTo 退化守卫（零半径→lineTo、同端点省段） | `svg-matrix`（arc 面） | `model/SVGPath.java` L162/L117 |
| 支持 | `$$` fence 开/闭谓词（count==2 && trim=="$$"）+ indent<4 守卫 typed 拒绝 + fence 长度 max(3, run+1) 反早闭 + 反斜杠感知 `$` 扫描 + 未配对 `$` 原样保留 + serialize 发射规则投影 | `modules/nop-markdown-ext` 夹具组 `markdown-fence`/`markdown-normalize`/`markdown-serialize` | `math/MathBlockParser.java` L56/L73/L84、`MarkdownNormalizer.java` L117-138/L146-165/L167-222、`math/MathNodeRenderer.java` L26-37 |
| 显式拒绝 | 非法 path `d`（trailing garbage / unexpected char / expected char）：typed fail-loud 带 line/col 定位（行=1 起、列含上游 pushback 怪癖），不发明兼容行为 | `svg-path` 拒绝形向量 | `SvgError` EPathNotEnd/EUnexpectedChar/EExpectedChar（`SVGErrors.java` L14 码面） |
| 显式拒绝 | 非法 transform（词拼写错/期望字符/transform-not-end）+ invert det==0 → EMatrixInvertFail | `svg-transform`/`svg-matrix` 拒绝形向量 | `SVGErrors.java` L14（ETransformNotEnd/EMatrixInvertFail 码面） |
| 显式拒绝 | fence indent ≥ 4 → Err(EFenceOverIndent)（上游 `BlockStart.none()` 的类型化拒绝投影） | `markdown-fence` 拒绝形向量 | `MathBlockParser.java` Factory.tryStart L60-73 + module README 降级表 |
| channel-gap | PDFBox 解析/文本抽取/渲染/图像导出/金标 verify/pdf 生成 IO | 无 API 面（宿主，absence = fail-loud） | 探针「nop-pdf 宿主面 PDFBox import 复核」（21 main java @pin）；`modules/nop-pdf` README 降级表 (b)/(d) |
| channel-gap | XXmlNode DOM 扩展、AWTPathProducer Path2D 产出体、SVGPath AWT Shape 门面、XML 序列化/渲染 | 无 API 面（宿主） | 探针「nop-svg 宿主面 AWT/XXml 复核」（4 main java @pin）；`modules/nop-svg` README 降级表 (b) |
| channel-gap | commonmark Parser/Renderer 主管线、Tables/Math 扩展 SPI 装配、AST 遍历载体、IResource 目录 IO | 无 API 面（宿主） | 探针「nop-markdown-ext 宿主面 commonmark 复核」（6 main java @pin）；`modules/nop-markdown-ext` README 降级表 |
| channel-gap | PDF/SVG/Markdown compat 交换通道（冻结 suite v1.1.0 零 format driver/case，kernel-cli/quarkus convert 无对应 loader 可达面） | 不落 case、不冒充 | 探针「suite 无 format driver/case 存在性探针」（17 drivers md、零 format，@ `cc59fa9a`）；`support-matrix.json` moonbit surfaces `format` 条目（not-run/missing-capability + WI7/WI15 note） |
| channel-gap | **`nop-office-model`（Word 文档公共模型）**：27 main java @ pin（pom 依赖 `nop-xlang`）；无 MoonBit carrier、无兼容通道 | `not-run(missing-capability)` 唯一 carrier | 探针「缺失 module 五面 main java 计数复核」；重开条件 = 该面经 nop-engines-formats 立项交付，或 ISS-0054 类人类批准解锁 Nop 侧通道 |
| channel-gap | **`nop-office-doc-model`（Word 文档模型本体）**：74 main java @ pin（pom 依赖 `nop-office-model`/`nop-xlang`）；同上 | `not-run(missing-capability)` 唯一 carrier | 同上（同探针；重开条件同上） |
| channel-gap | **`nop-mermaid`（mermaid 图 DSL）**：57 main java @ pin（pom 依赖 `nop-antlr4-common`/`nop-codegen`——ANTLR4 语法引擎域）；同上 | `not-run(missing-capability)` 唯一 carrier | 同上（同探针；重开条件同上） |
| channel-gap | **`nop-converter`（文档格式转换编排）**：38 main java @ pin（pom 依赖 `nop-ooxml-xlsx`/`nop-ooxml-docx`——OOXML 间转换域）；同上 | `not-run(missing-capability)` 唯一 carrier | 同上（同探针；重开条件同上） |
| channel-gap | **`nop-tablesaw`（DataFrame 表算）**：9 main java @ pin（pom 依赖第三方 `tablesaw-core`）；同上 | `not-run(missing-capability)` 唯一 carrier | 同上（同探针；重开条件同上） |
| Deferred | PDF/SVG/Markdown 文件级 parity + format surface driver/case 扩容 + 五缺失 module 承载实现 | 不在本节范围；reopening event = ISS-0054 类人类批准、nop-parity-acceptance 落 format carrier、或对应 module 立项（另立计划承接） | `support-matrix.json` `format` 条目 + WI15 plan `Deferred But Adjudicated` 段 |

与 Nop 参考语义的已知偏差清单（源 = 三 module README 降级表，自 WI7 D-12 续号）：

| # | 偏差 | 上游面 | 本面形态 | 源 |
| --- | --- | --- | --- | --- |
| D-13 | keyify NFKC 规范化步骤降级 | `TocKeys.java` L46 `Normalizer.NFKC` | lowercase + `[a-z0-9\u4e00-\u9fff]` 过滤投影（全角折叠=宿主侧预处理） | nop-pdf README 降级表 |
| D-14 | Java regex 管线手写化 | TocKeys/回填器 regex | 字符级镜像（包内零 regex 依赖）；`findFirstTableAfterText` regex 分支 → 调用方谓词注入 | nop-pdf README 降级表 |
| D-15 | extract struct 继承投影 | Java Block 基类继承 | BlockBase 组合 + typed sum PageBlock（异构排序面） | nop-pdf README 降级表 |
| D-16 | Rectangle/Ruling 可变方法面 | setTop/merge 等原地修改 | 值返回式函数投影（immutable value） | nop-pdf README 降级表 |
| D-17 | TableBlock BaseTable/ICell 模型面 | nop-core 表模型族 | 稠密 cell 网格投影（row/col 计数 + 行主序重编号） | nop-pdf README 降级表 |
| D-18 | Ruling.findIntersections/collapseOrientedRulings 子集限定 | Log(n) 求交/共线折叠 | 未取（抽取运行时配套，宿主） | nop-pdf README 降级表 |
| D-19 | ReconstructHook 契约投影 | `Map<Integer,String>` front-pages | trait + Self receiver（MoonBit trait 需 Self 收点） | nop-pdf README 降级表 |
| D-20 | ErrorCode.define 机制（pdf/svg） | nop-core 错误注册表 | 码串 verbatim + PdfFail/SvgError typed 载荷（nop-excel ExcelFail 先例） | nop-pdf/nop-svg README 降级表 |
| D-21 | QuickSort natural-order 分支 | natural-order/RandomAccess 双分支 | comparator 版全镜像（MoonBit Array 即 RandomAccess 语义） | nop-pdf README 降级表 |
| D-22 | Ruling.oblique getPosition 系异常 | UnsupportedOperationException | `Result[Double, String]` typed 投影 | nop-pdf README 降级表 |
| D-23 | toSVGString float 格式差 | 上游 `10.0` 形 | `Double::to_string` 形（`10`）；roundtrip 解析等价 | nop-svg README 降级表 |
| D-24 | AbstractParser 流/编码入口降级 | InputStream/Reader + IoHelper | 内存字符串源承载同构 read 语义（JDK 流面=宿主） | nop-svg README 降级表 |
| D-25 | MarkdownWriter 输出投影 | `writer.line()`/`writer.block()` 具体输出 | `Line`→`"\n"`、`Block`→`"\n\n"` 载体投影约定（writer=宿主） | nop-markdown-ext README 降级表 |
| D-26 | MarkdownError 面降级 | 上游可移植面无失败路径 | 未配对 `$` = 保留语义非错误；`EFenceOverIndent` 为 indent≥4 守卫的类型化拒绝投影 | nop-markdown-ext README 降级表 |
| D-27 | commonmark 载体面宿主化 | AbstractVisitor/AbstractBlockParser/NodeRenderer SPI | 纯算法按闭裁决 (a) 提取转写，载体零转写 | nop-markdown-ext README 降级表 |

可复用夹具清单（Phase 2/3 定案；权威表 = 三 module src 包 README「Contract fixture roster (WI15)」节）：`modules/nop-pdf` `src/pdf/pdf_contract_fixtures_wbtest.mbt` 组 pdf-toc / pdf-backfill / pdf-geom / pdf-cmp / pdf-census；`modules/nop-svg` `src/svg/svg_contract_fixtures_wbtest.mbt` 组 svg-path / svg-transform / svg-matrix；`modules/nop-markdown-ext` `src/markdown/markdown_contract_fixtures_wbtest.mbt` 组 markdown-fence / markdown-normalize / markdown-serialize。均为 module 内联 wbtest 命名组，带上游行锚与 `[V]/[S]/[U]` 等级，WI8/WI16 按名引用。§4.2 交付口径 = 契约层证据 + 可复用夹具 + 缺失 module 边界登记，非文件字节 parity；无 case 面不宣称兼容。

## 8. 证据

- `~/app/nop-entropy/nop-format/`（excel/ooxml/record/pdf/markdown-ext/svg/office-model/…）
- `~/app/nop-entropy/docs-for-ai/02-core-guides/record-mapping.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/word-document-model.md`
- `~/app/nop-entropy/docs-for-ai/03-modules/nop-pdf.md`
- 解析器全景：`../01-parsing/parser-landscape.md`

## 9. 二进制 record 编解码与格式转换外部契约四态裁决（engine-compat WI16）

范围口径：本节裁决二进制 record 编解码**纯逻辑契约层**可交付面（framing 长度字段前缀逐判定链、缓冲投影、定宽标量、FixedStr/LV 字段、record 闭面 encode/decode）与格式转换面（二进制帧 ↔ RecordValue 闭面往返 + RecordValue → JSON 文本投影的损失规则）；不承诺二进制 wire 文件字节级 parity（Netty 传输/ByteBuf/粘包累积 = 宿主；冻结 suite v1.1.0 零 binary driver/case）。Oracle 全程只读：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，HEAD 祖先亲验）与 `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9ab0484d3faea0dfe3242ea2e708196667`）。MoonBit 载体 = `modules/nop-record-codec`（ISS-0022 改名交付）src/codec 契约夹具（本节「可复用夹具清单」）。

命名注记（ISS-0022）：§1/§4 历史行按上游名写 `nop-record-netty`，本节承接 ISS-0022 改名裁决——上游 `nop-format/nop-record-netty`（9 main java 全为 Netty 传输面）+ `nop-record` codec/serialization 二进制面的 MoonBit 承载 module 名为 `nop-record-codec`；§1/§4 历史行不改写。

探针证据锚（replayable，探针工作区为 Nop 侧 gitignored `_tmp/wi16-probe/`，RAW 落 `probe-raw.log` 与逐文件提取）：

- **ModelBasedPacketCodec framing 判定链复核（pin `5b0e96ca`，`codec/impl/ModelBasedPacketCodec.java`）**：构造 `:58-77`（`initialBytesToStrip != 0` 即 `ERR_RECORD_ATTRIBUTE_NOT_IMPLEMENTED` `:70-73`；`lengthEndian == null` 取 codecModel defaultEndian；`lengthFieldEndOffset = offset + lengthFieldLength`）+ `determinePacketLength` `:96-161`（`readableBytes() < lengthFieldEndOffset` → `UNDETERMINED_LENGTH` `:97-100`；raw < 0 → `ERR_RECORD_FIELD_LENGTH_IS_NEGATIVE` `:129-133`；`+adjustment+endOffset` 后 < endOffset → `ERR_RECORD_FIELD_LENGTH_IS_TOO_SMALL` `:135-139`；`maxFrameLength > 0` 且超 → `ERR_RECORD_FIELD_LENGTH_IS_TOO_LARGE` `:141-157`；`initialBytesToStrip > frameLength` → TOO_SMALL `:159-162`）+ `getUnadjustedFrameLength` `:235-272`（1/2/3/4 字节无符号 + 3 字节 unsignedMedium + 8 字节 `getLong` 有符号，else `ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH` `:268`）+ `encodeToBuf` `:216-233`（先 `writeZero(lengthFieldEndOffset)`，写 record 体，回填 `len = endIndex - lengthFieldEndOffset - lengthAdjustment`，`writeUnadjustedFrameLength` `:274-305` 按 Netty writeByte/Short/Medium/Int/Long 语义字段宽度内低位截断）。
- **序列化面复核（`serialization/ModelBasedBinaryRecordSerializer.java` / `ModelBasedBinaryRecordDeserializer.java`）**：字段序/类型由 `RecordObjectMeta` 驱动；serializer `writeField0` L31-49（transformOut 且非 content 字段先行 → `resolveBinaryCodec` → `encode(out, value, field.getLength())`，无 codec 则 `writeByteString(padBinary(...))`）；deserializer `readField0` L119-145（parseExpr → getFieldLength → codec.decode，无 codec 则 `decodeString`，`bytes.length < length` → `ERR_RECORD_NO_ENOUGH_DATA` L107-110）；`decode/encodeTypeDecider` = IEvalFunction 注入（`PacketCodec.determineType` L181-196，decider 为 null 取 `TYPE_DEFAULT`，type 未注册 → `ERR_RECORD_UNKNOWN_OBJ_TYPE`）。
- **LVFieldBinaryCodec / AbstractFixedLengthAsciiCodec 边界复核**：LV decode L28-40（`len <= 0` → null/空；`length > 0 && len > length` → `ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG`）；LV encode L42-48（先编长度字段，`len > 0` 才编体）。AbstractFixedLengthAsciiCodec decode L47-54（`bytes.length < length` → `ERR_RECORD_NO_ENOUGH_DATA`）；encode L56-61（`padBytes(text.getBytes(charset), length)`——pad 字符 + leftPad 标志，不足补齐）。
- **RecordErrors 码表逐码复核（`nop-record/RecordErrors.java` 行号 @pin）**：`ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG` :71、`ERR_RECORD_FIELD_IS_MANDATORY` :86、`ERR_RECORD_VALUE_NOT_MATCH_STRING` :89、`ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH` :92、`ERR_RECORD_FIELD_LENGTH_IS_TOO_LARGE` :96、`ERR_RECORD_FIELD_LENGTH_IS_TOO_SMALL` :99、`ERR_RECORD_FIELD_LENGTH_IS_NEGATIVE` :101、`ERR_RECORD_UNKNOWN_OBJ_TYPE` :104、`ERR_RECORD_UNKNOWN_FIELD_TYPE` :107、`ERR_RECORD_ATTRIBUTE_NOT_IMPLEMENTED` :127、`ERR_RECORD_NO_ENOUGH_DATA` :50。
- **nop-record-netty 宿主面复核（9 main java 实测，`git ls-tree -r --name-only` @pin）**：`NettyExtConstants`、`handlers/PacketProcess`、`handlers/PacketStateMachineHandler`（ChannelDuplexHandler）、`handlers/ProxyHandler`、`proxy/TransferServerProxy`、`server/ModelBasedTcpClient`、`server/ModelBasedTcpClientConfig`、`server/ModelBasedTcpServer`、`server/ModelBasedTcpServerConfig`——全为 Netty Channel/EventLoop/连接管理 = 宿主；唯一 ByteBuf 触点在 `nop-record/record/netty/ByteBufBinaryDataReader/Writer`（宿主）。
- **上游测试资源清单存在性探针（P2-2 修正路径，`nop-record/src/test/resources/_vfs/test/record/` @pin，28 entries 实测）**：`demo.record-file.xml` 1 份 + `test-*.record-file.xml` 19 份 + `test.record-file.xml`/`test.packet-codec.xml`/`test.record-file.xlsx`/`test.txt` + `tpl/` 4 份 record-template；codec 测试类 7 个（TestModelBasedPacketCodec/TestLVFieldBinaryCodec/TestFixedLengthStringCodec/TestBinaryWordTypeRoundtrip/TestBitmapTagBinaryCodec/TestDynCodecs/TestEOLFieldCodec）。**只作只读向量推导锚（衍生向量 + 行锚标注），零字面拷贝入仓。**
- **kernel-cli/quarkus 子命令族存在性探针（P2-1 勘误口径）**：kernel-cli `KernelMainCommand` 子命令族 = gen/convert/validate 三者（`subcommands = {KernelCliGenCommand, KernelCliConvertCommand, KernelCliValidateCommand}`，非「仅三子命令」的旧表述勘误为族口径）；quarkus `nop-runner/nop-cli-core` MainCommand 族另含 watch/watch-zip/dbmigration(11) 等家族。两棵 cli 树 `git grep -il "record-file|packet-codec|binary"` 仅命中 `nop-vfs-index.txt` 模型类型注册条目——**无 binary record 编解码可达通道**（convert 为 DSL 模型文件 XML/JSON/YAML/XLSX 文本格式互转面，非二进制 wire 面；ISS-0054 族）。

MoonBit 侧缺口清单裁决（`modules/nop-record-codec` src/codec，INV-C1~C6 + 26 测试实态（codec_wbtest 19 + contract 夹具 7）vs 切片 §4.3 义务）：framing 判定链/encode 回填（INV-C2）、缓冲 be/le 定宽 + f64 位投影（INV-C1）、标量闭域 TU8–TI64/TF64/TBool + FixedStr/LV（INV-C4）、record 闭面 schema 序往返 + FieldMissing/UnknownFieldType 拒绝（INV-C5）、CodecError 十变体逐码（INV-C3）已覆盖 §4.3 义务的可交付投影全集；「往返损失规则」投影面 = frame encode/decode 往返、标量/FixedStr/LV 往返、record 闭面往返、帧↔RecordValue↔JSON 转换往返（FLOAT(f32)→DOUBLE 承载损失点为唯一标量面损失向量）；未取面（元模型驱动/type decider 求值器/lengthFieldCodec 自定义/BitmapTag 等 codec 全家/字段 hooks）= 降级表登记面，见下表 channel-gap 行。夹具落位候选即 Phase 2/3 命名组。

四态裁决表（逐构造，锚 = 实名文件/行或探针 RAW）：

| 状态 | 构造面 | MoonBit 载体 | 锚 |
| --- | --- | --- | --- |
| 支持 | framing 参数闭面：`lengthFieldLength ∈ {1,2,3,4,8}`（1/2/3 无符号 + 3 字节 unsignedMedium + 8 有符号 long）× `lengthEndian`（缺省 defaultEndian 投影）× `lengthFieldOffset` × `lengthAdjustment`；帧长判定链 negative/too-small/too-large 逐步；encode 零填充 + 回填 `endIndex - endOffset - adjustment` + 字段宽度内低位截断 | `modules/nop-record-codec` 夹具组 `codec-frame` | `ModelBasedPacketCodec.java` 构造 :58-77、判定链 :96-161、`getUnadjustedFrameLength` :235-272、`encodeToBuf` :216-233、`writeUnadjustedFrameLength` :274-305 |
| 支持 | 缓冲投影：ByteWriter/ByteReader 可增长字节数组承载 write/read-index；be/le 定宽 1/2/3/4/8 字节 + f64 位投影往返 | `codec-buffer` | `IBinaryDataWriter`/`IBinaryDataReader` 家族投影 + `ByteBufBinaryDataReader/Writer`（接口形状）；INV-C1 |
| 支持 | 标量闭域 TU8/TI8/TU16/TI16/TU24/TU32/TI32/TU64/TI64/TF64/TBool 编解码往返（整数统一 Int64 承载） | `codec-scalar` | codec/impl 二进制标量面 + `StdDataType` 二进制子集投影；INV-C4 |
| 支持 | FixedStr(n)：不足补空格（pad 字符投影）、取回裁尾空格、超长显式失败；LV：u16be 长度 + 体，len=0 空体投影（上游 len<=0 → null） | `codec-field` | `AbstractFixedLengthAsciiCodec.java` L47-61、`LVFieldBinaryCodec.java` L28-48 |
| 支持 | record 闭面：schema 序逐字段 encode/decode 往返；缺 schema 字段 → FieldMissing；类型不可判定 → UnknownFieldType；零字段 schema/空 record 形 | `codec-record` | `ModelBasedBinaryRecordSerializer.writeField0` L31-49、`ModelBasedBinaryRecordDeserializer.readField0` L119-145、`determineType` L181-196 |
| 支持 | 格式转换面：二进制帧 ↔ RecordValue 闭面往返 + RecordValue → JSON 文本投影（标量面损失规则逐项显式：整数 Int64 承载、f64 位投影、FixedStr 裁尾空格、LV len=0 空投影） | `codec-convert` | 复用 `nop-record` StdDataType 转换矩阵面（`src/model/record.mbt` StdDataType 闭集）+ serializer/deserializer 行锚 |
| 显式拒绝 | 帧长判定链 typed 拒绝：FieldLengthTooLarge/TooSmall/Negative、UnsupportedPacketLengthFieldLength（lengthFieldLength ∉ {1,2,3,4,8}）、NoEnoughData（单帧输入不足，上游 UNDETERMINED_LENGTH→宿主累积投影）、AttributeNotImplemented（initialBytesToStrip 非零构造即报） | `codec-frame` 拒绝形向量 | RecordErrors.java :50/:92/:96/:99/:101/:127 + 判定链行锚 |
| 显式拒绝 | 字段面 typed 拒绝：FixedStr 超长（DecodeLengthTooLong）、LV encode 体长 > 0xFFFF（DecodeLengthTooLong，u16 位宽；decode 侧无 declared-length 面——wire len 原样接受、缓冲不足 → NoEnoughData，非 DecodeLengthTooLong；上游 L37-40 declared-length 拒绝 = D-31 元模型收窄面之外）、标量值域越界、BadBytes（utf8 解码失败投影面） | `codec-field`/`codec-scalar` 拒绝形向量 | RecordErrors.java :71；LV encode 0xFFFF 检查 `scalar.mbt:146-153`、LV decode 实态 `scalar.mbt:197-204`（WI12 开放式审核 F-1 勘误 + 探针 RAW） |
| 显式拒绝 | record 面 typed 拒绝：FieldMissing（ERR_RECORD_FIELD_IS_MANDATORY）、UnknownFieldType（UNKNOWN_OBJ_TYPE/UNKNOWN_FIELD_TYPE 投影） | `codec-record` 拒绝形向量 | RecordErrors.java :86/:104/:107 |
| channel-gap | Netty 传输/ChannelHandler/EventLoop、粘包/拆包累积缓冲（PacketCodecHandler、aggMaxMessageSize/allowedDecodeErrorCount）、ByteBuf（ByteBufBinaryDataReader/Writer） | 无 API 面（宿主，absence = fail-loud；单帧 decode 不完整即 NoEnoughData 显式失败） | 探针「nop-record-netty 宿主面复核」（9 main java @pin）；module README 降级表 |
| channel-gap | `RecordObjectMeta` 元模型驱动 + IEvalFunction decode/encodeTypeDecider 求值器 + lengthFieldCodec 自定义 + BitmapTag/CountArray/Dyn*/EOL/Static/Bean codec 全家 + 字段 when/readWhen/afterRead/beforeWrite hooks + FLOAT(f32) 位投影 | 无 API 面（宿主/超子集；闭面 RecordSchema/FieldValue 承载，FLOAT = DOUBLE 承载损失点） | 探针「序列化面复核」（determineType L181-196）+ module README 降级表 |
| channel-gap | 二进制 wire parity 交换通道（冻结 suite v1.1.0 零 binary/record-encoding driver/case；kernel-cli/quarkus 无 binary record 编解码可达通道） | 不落 case、不冒充 | 探针「kernel-cli/quarkus 子命令族存在性探针」+「上游测试资源清单」；`support-matrix.json` moonbit surfaces `format` 条目（not-run/missing-capability + WI16 carrier 口径）；重开条件 = ISS-0054 类人类批准解锁 binary 通道，或 nop-parity-acceptance 落 binary driver/case，或 nop-record-codec 扩面 WI 立项 |
| Deferred | wire 字节级 parity + binary driver/case 扩容 + 元模型驱动 codec 族实现 | 不在本节范围；reopening event 见上行 + plan `Deferred But Adjudicated` 段 | `support-matrix.json` `format` 条目 + WI16 plan Deferred 段 |

与 Nop 参考语义的已知偏差清单（源 = `modules/nop-record-codec` module README 降级表，自 WI15 D-27 续号）：

| # | 偏差 | 上游面 | 本面形态 | 源 |
| --- | --- | --- | --- | --- |
| D-28 | Netty 传输/ChannelHandler/EventLoop 宿主化 | `PacketStateMachineHandler`/`PacketProcess`/`ModelBasedTcpServer/Client` + Config/`TransferServerProxy` | 未取（传输面 = 宿主；纯逻辑面承载编解码契约） | nop-record-codec README 降级表 |
| D-29 | 粘包/拆包累积降级 | `PacketCodecHandler` 累积缓冲 + `aggMaxMessageSize`/`allowedDecodeErrorCount` | 单帧 decode：不完整即 `NoEnoughData` 显式失败 | nop-record-codec README 降级表 |
| D-30 | ByteBuf 触点宿主化 | `ByteBufBinaryDataReader/Writer` | 注入 `ByteWriter`/`ByteReader` 可增长数组投影（接口形状保留） | nop-record-codec README 降级表 |
| D-31 | `RecordObjectMeta` 元模型驱动投影 | 声明式 meta 闭集 + `_gen` bean 模型 | 闭面 `RecordSchema`/`FieldValue` struct（字段面窄于上游声明式闭集） | nop-record-codec README 降级表 |
| D-32 | type decider 注入求值器降级 | `decodeTypeDecider`/`encodeTypeDecider`（IEvalFunction） | 最小面 = 缺省单类型；多类型分派 = 宿主求值器注入 | nop-record-codec README 降级表 |
| D-33 | `lengthFieldCodec` 自定义超子集 | 自定义长度字段编解码 | 固定 1/2/3/4/8 无符号定宽（8 = 有符号 long，同上游 getLong） | nop-record-codec README 降级表 |
| D-34 | FLOAT(f32) 位投影超子集 | f32 标量编码 | DOUBLE 承载（工具链无 f32 位投影 API）；损失点向量在夹具显式标注 | nop-record-codec README 降级表 |
| D-35 | codec 全家超子集 | `BitmapTagBinaryCodec`/`CountArrayBinaryCodec`/`DynCountArrayBinaryCodec`/`DynLVFieldBinaryCodec`/`EOLFieldCodec`/`StaticFieldBinaryCodecFactory`/`BeanBinaryCodec` | 未取（宿主或后续 WI 扩展） | nop-record-codec README 降级表 |
| D-36 | 字段 hooks 宿主化 | when/readWhen/afterRead/beforeWrite 等 IEvalFunction hooks | 未取（宿主注入求值器） | nop-record-codec README 降级表 |

可复用夹具清单（Phase 2/3 定案；权威表 = `modules/nop-record-codec` src/codec 包 README「Contract fixture roster (WI16)」节）：`codec_contract_fixtures_wbtest.mbt` 命名组 codec-frame（framing 参数矩阵 ×endian×offset×adjustment + 判定链逐分支 + encode 零填充/回填/宽度内截断）、codec-buffer（定宽 be/le 家族 + f64 位投影）、codec-scalar（TU8–TI64/TF64/TBool 闭域）、codec-field（FixedStr 补空格/超长失败 + LV 空/超长拒绝）、codec-record（schema 序往返 + FieldMissing/UnknownFieldType 拒绝）、codec-convert（帧 ↔ RecordValue ↔ JSON 投影往返 + 损失规则）。均为 module 内联 wbtest 命名组，带上游行锚与 `[V]/[S]/[U]` 等级，WI8/WI10 按名引用。§4.3 交付口径 = 契约层证据 + 可复用夹具 + 通道边界登记，非 wire 字节 parity；无 case 面不宣称兼容。补充证据面：`modules/nop-record-codec` module README（探针锚表 + ISS-0022 + 降级表）、其 `src/codec` 包 README（INV-C1~C6）。

## 10. 报表模型 rule→record→report 竖切片集成契约四态裁决（engine-compat WI8）

范围口径：本节裁决报表竖切片**集成契约面**——rule 段（决策树/矩阵求值）、值域桥（三 module 值域互异的显式桥接投影与逐项损失规则）、record 段（record-mapping 变换 + 二进制 codec 闭面往返）、report 段（Xpt 模板展开 → ExpandedTable 布局）——的纯逻辑端到端可组合面与通道边界。本节为 §6/§7/§9 的**兄弟节**（编号显式确认无冲突：现有 §1–§9，本节 = §10），不新增前三节的切片义务，零触碰其命名夹具组。**偏差续号权威源钉定：与 Nop 参考语义的已知偏差清单自 D-37 续号（D-36 为 WI16 末号），本段即该清单的唯一权威编号来源。** 交付口径 = 竖切片集成证据：分段锚 + 全链确定性产物（ExpandedTable → 确定性 JSON 文本 + typed 状态行），**非** xlsx/pdf/docx 文件字节 parity；上游无单一 rule→record→report oracle 文件，不虚构端到端 oracle。Oracle 全程只读：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）与 `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）；探针工作区 = `nop-compat-migration` checkout 下 Nop 侧 gitignored `_tmp/wi8-probe/`（RAW：`probe-raw.log`）。

探针证据锚（replayable，2026-12-30 实测，@pin）：

- **TableExpander r/c 分派 + 父格回队 + expandInplaceCount 复用**：`nop-report-core/.../engine/expand/TableExpander.java` expand 循环 :45-49 colParent 未展开→`processing.push(cell)+push(colParent)` 回队、:51-55 rowParent 同形、:57 `getCellExpander(cell).expand(cell, processing, xptRt)`、:61-70 分派（c→CellColExpander.INSTANCE、r→CellRowExpander.INSTANCE、else CellNullExpander.INSTANCE）；`CellRowExpander.java` :131 expandInplaceCount 复用注释、:209-212 `isNeedInsert`（`expandIndex >= expandInplaceCount` 才插行）；`CellColExpander.java` :200-203 同形；`ExpandedTable.java` :319 max-expand-rows 上限注释（复用行不过此检查）。
- **expr 注入面**：`expr/CellRangeExecutable.java` :73 与 `expr/CellLayerCoordinateExecutable.java` :75 `xptRt.evaluateCell(layerCell)`（求值 = IXptRuntime 注入闭包面）；`expr/ReportExpressionParser.java` :18 ExprFeatures.ALL。
- **core/record/ dataset IO 宿主面**：`core/record/` 4 main java（`ExcelIOConfig`/`ExcelRecordInput`/`ExcelRecordOutput`/`ExcelResourceIO`）——xlsx 记录 IO = 宿主。
- **渲染宿主计数复核**：`nop-report-pdf` 31 main java（PDFBox）/26 test = 57 全量；`nop-report-docx` 10 main java（POI/ooxml）/6 test = 16 全量（`git ls-tree -r --name-only` 实测，与 module README 降级表一致）。
- **pom modules = 13**：`nop-report/pom.xml` `<module>` 实测 13（core/codegen/api/dao/service/web/app/demo/pdf/meta/ext/docx/chart-report）。
- **Xpt*Model 模板消费面**：`nop-format/nop-excel/.../excel/model/` 7 份 Xpt*Model.java（Cell/CondStyle/Param/Row/Sheet/Workbook/Xpl）——模板语义由 MoonBit 侧 `modules/nop-report` XptCellModel/XptRowModel/XptSheetModel/XptColumnModel 局部结构体承载，展开语义在 nop-report-core engine/expand（本节 A 行锚）。
- **kernel-cli/quarkus report 通道缺失**：两棵 cli 树 `git grep -il "report|xpt"` 仅命中 pom/native-image/NopCliApplication/dbmigration 命令族与 _cases 测试产物——无 report/xpt 可达命令通道（ISS-0054 族）；kernel-cli 子命令族 gen/convert/validate、quarkus 另含 watch/watch-zip/dbmigration 家族（WI16 勘误口径沿用）。
- **上游 xpt 测试资源存在性**（衍生向量推导锚，零拷贝）：`nop-report-core/src/test/resources/_vfs/nop/report/` 下 10 份 `test-*.xpt.xlsx` demo（含 `test-expand-inplace-count.xpt.xlsx`、`test-layer-coordinate.xpt.xlsx`）+ 12 份 `test/*.xpt.xml`（含 max-rows/subreport/cond-styles 形）。

MoonBit 侧导出面对读（四 module 交叉，2026-12-30 实态）：值域三态互异——rule 段 = `nop-core/value` `Value{VNull,VBool,VInt(Int64),VDec(Dec),VStr,VList,VMap}`（`Evidence`/`execute_tree`/`MatrixRule`/`normalize` 8 聚合；`RuleError` 5 变体）；record 段 = `nop-record/model` `Value{VNull,VBool,VInt(Int64),VFloat(Double),VString,VList,VMap}`（JSON 形闭枚举；`MappingError` 7 变体；`std_convert` 矩阵；`RecordMapping::map_object` 注入 `EvalFn`）+ `nop-record-codec` `FieldValue{VInt(Int64),VFloat(Double),VStr,VBytes}`/`RecordValue`/`encode_packet`/`decode_packet`（`CodecError` 10 变体）；report 段 = `XptValue{VNull,VBool,VInt(Int32),VDouble,VStr,VList,VRuntime}`（`XptCellModel`/`ExpandType r|c`/`TableExpander`/`ExpandedTable`；`XptFail` 变体族）。桥投影清单（本计划新增集成面，wbtest 内联）：rule Value→record Value（VDec→VFloat f64 承载 = 精度损失点；其余逐构造直投）；record Value→codec FieldValue（VInt Int64 直投、VString→VStr、VList 逐项、VMap/空形逐项登记）；codec FieldValue/record Value→XptValue（VInt Int64→Int32 越界 fail-loud、VFloat→VDouble 位投影、VMap 投影为损失登记、列表/嵌套/空投影）。错误类型贯通形：RuleError / MappingError / CodecError / XptFail 为**互不相交的 typed suberror 族**，全链逐段传播不折叠（各段注入非法输入 → 断言终态错误码 + 阶段标识）。

四态裁决表（逐构造，锚 = 实名文件/行或探针 RAW）：

| 状态 | 构造面 | MoonBit 载体 | 锚 |
| --- | --- | --- | --- |
| 支持 | rule 段：决策树 first-match/multiMatch 叶收集 + 输出射出（`execute_tree`/`fire_outputs`）；决策矩阵行列交叉（`execute_matrix` 先 row 后 col、缺格 NULL_ACTION）+ 8 聚合法 `normalize` | `modules/nop-rule` src/tree/src/matrix/src/model（WI1 交付；夹具组先例 tree/matrix/model cases） | `ExecutableRule.java`/`RuleDecider.java`/`ExecutableMatrixRule.java` 行锚（nop-rule 包 README INV-R1/R2 钉定）；本节探针 A 表（展开链同域） |
| 支持 | 值域桥：rule Value→record Value→codec FieldValue/XptValue 逐构造投影 + 损失规则逐项登记（Dec→f64 精度、Int64→Int32 越界拒绝、FixedStr 裁尾、f64 位投影、列表/嵌套/空投影、VMap 损失登记） | `modules/nop-report/src/report/report_slice_fixtures_wbtest.mbt` 组 slice-bridge（桥 = 本计划新增集成面，wbtest 内联） | 四 module pkg 导出面对读（本节 MoonBit 侧段）；WI8 计划 ruling 4 |
| 支持 | record 段：record-mapping 字段变换（from/computeExpr/valueExpr/when/mandatory/defaultValue，求值 = 注入 `EvalFn` 闭包）+ codec 闭面 `encode_packet`/`decode_packet` 往返（帧 + schema 序 record） | `modules/nop-record` src/mapping + `modules/nop-record-codec` src/codec（WI6/WI16 交付；codec-* 夹具组） | `ModelBasedRecordMapping.java` mapField0 行锚（nop-record mapping 包 README）；§9 codec-frame/record 行锚 |
| 支持 | report 段：Xpt 模板展开（`XptCellModel` expandType r/c + expand/value 注入动作）→ `TableExpander` r/c/null 分派 + 父格回队 + expandInplaceCount 复用 + 空 expansion 删除形 → `ExpandedTable` 布局（merge/span/expandIndex）→ 确定性 JSON 文本产物 + 状态行 | `modules/nop-report` src/report（WI30 交付）+ slice-e2e 集成向量 | 本节探针 A（TableExpander.java :45-70、CellRowExpander.java :131/:209-212、ExpandedTable.java :319） |
| 支持 | 坐标/表达式面：`CellCoordinate`/`CellLayerCoordinate` resolve 全家 + `ICellSetExecutable` 族（range/layer/filter，求值 = 注入闭包） | `modules/nop-report` helper.mbt/runtime.mbt | 本节探针 B（CellRangeExecutable.java :73、CellLayerCoordinateExecutable.java :75、ReportExpressionParser.java :18） |
| 显式拒绝 | 全链 typed 拒绝传播：RuleError 5 变体（EBadExpr/EDimOverflow/EOutputEmpty/EWeightSizeMismatch/EBadAggregate）→ MappingError 7 变体（EFieldMandatory/EConvertFailed/EUnknownFields/ESubMappingHost 等）→ CodecError 10 变体（FieldLengthTooLarge/TooSmall/Negative、UnsupportedPacketLengthFieldLength、DecodeLengthTooLong、NoEnoughData、FieldMissing、UnknownFieldType、AttributeNotImplemented、BadBytes）→ XptFail 变体族（MissingVarCell/MaxExpandRowsExceeded 等）逐码贯通，不折叠不串段 | slice-reject 集成向量（各段注入非法输入，断言终态错误码 + 阶段标识） | `RuleError`（tree.mbt）/`MappingError`（mapping/errors.mbt）/`CodecError`（codec/errors.mbt 十变体 = §9 RecordErrors 行锚）/`XptFail`（report/errors.mbt）typed 载体 |
| 显式拒绝 | 桥面 fail-loud：VInt 越出 Int32 承载域、VMap/嵌套 map 进 XptValue 投影、FixedStr 超长、非法转换文本（EConvertFailed）——不静默截断、不发明兼容值 | slice-bridge/slice-reject 拒绝形向量 + 损失登记条目 | 桥投影清单（本节 MoonBit 侧段）；§9 D-34 同族口径 |
| channel-gap | xlsx/pdf/docx 文件字节输出 + PDFBox/POI 渲染（`nop-report-pdf` 31 main / `nop-report-docx` 10 main 宿主渲染面） | 无 API 面（宿主，absence = fail-loud；`ERR_XPT_UNSUPPORTED_RENDER_TYPE`/`unsupported-xpt-file-type` 码面登记） | 探针 D（31/26=57、10/6=16 实测）；module README 降级表 |
| channel-gap | 报表 dataset/record IO 宿主（`core/record/` ExcelRecordInput/Output/ResourceIO xlsx 记录读写） | 无 API 面（宿主） | 探针 C（4 main java 实测） |
| channel-gap | kernel-cli/quarkus report/xpt 交换通道 | 不落 case、不冒充 | 探针 G（两棵 cli 树 grep 仅命中 pom/dbmigration 族/_cases 产物）；ISS-0054 族；`support-matrix.json` `format` 条目 WI8 carrier 句（本计划续写）；重开条件 = ISS-0054 类人类批准或 nop-parity-acceptance 落 format/report driver/case |
| Deferred | Xpt*Model 元模型/模板解析（nop-excel _gen 面）、ReportEngine|ExpandedSheetEvaluator 编排、renderer 五族/chart/functions、文件级 report parity 扩容 | 不在本节范围；reopening event 见上行 + WI8 plan `Deferred But Adjudicated` 段 | `support-matrix.json` `format` 条目；nop-report module README 降级表 |

与 Nop 参考语义的已知偏差清单（源 = 竖切片集成面实态，自 WI16 D-36 续号；**权威源 = 本节首段钉定**）：

| # | 偏差 | 上游面 | 本面形态 | 源 |
| --- | --- | --- | --- | --- |
| D-37 | 值域桥 = 显式投影非单一值域 | 上游全链 java.lang.Object + CollectionHelper 强转 | 三闭枚举显式桥（rule Value/record Value/XptValue）+ 逐项损失登记（Dec→f64、Int64→Int32 越界 fail-loud、FixedStr 裁尾、f64 位投影、VMap 损失登记） | WI8 桥面（slice-bridge 向量） |
| D-38 | 端到端产物 = 确定性 JSON 文本 + 状态行 | 上游 ExpandedTable → renderer 文件字节（宿主渲染） | `ExpandedTable` → 行主序确定性 JSON 文本 + `status=ok rows=N cols=M` 状态行（渲染 = 宿主，产物为纯逻辑可观察面） | WI8 slice-e2e 向量 + 探针 D |
| D-39 | 上游无单一 rule→record→report oracle 文件 | 上游逐段测试类（TestExcelToXptModelTransformer 等）+ xpt.xlsx demo 资源 | 分段上游行锚 + 全链确定性产物断言（竖切片证据模式），xpt 测试资源只作衍生向量推导锚、零拷贝 | 探针 G + WI8 计划 ruling 1 |
| D-40 | 错误族不折叠跨段传播 | 上游 NopException 单一族（errorCode 字符串路由） | 四 typed suberror 族（RuleError/MappingError/CodecError/XptFail）逐段保留、断言终态错误码 + 阶段标识 | 四 module errors.mbt 实态 |
| D-41 | report-slice 集成夹具消费既有组为「按名引用 + 实调用」双形 | 上游同 JVM 内直接类引用 | codec-* 家族经 moon.mod 声明依赖实调用导出面；FG-E*/FG-O*/pdf-*/svg-*/markdown-* 家族按名引用其权威锚（跨 module 向量零新增零触碰；FG-E 系锚经 nop-report A1/XptExpandType 同域投影面断言） | WI8 计划 ruling 9 选项 (i) + §6/§7/§9 roster |

可复用集成夹具清单（Phase 2 定案落位）：`modules/nop-report/src/report/report_slice_fixtures_wbtest.mbt` 命名组 `report-slice` 四族——slice-bridge（值域桥逐项往返 + 损失点）、slice-e2e（rule→record→report→JSON 产物/状态主链：多行/列展开、merge/span、expandIndex 复用、空展开删除形）、slice-reject（全链 typed 拒绝传播：逐段注入 + 终态错误码 + 阶段标识）、slice-consume（FG-E*/FG-O*/pdf-*/svg-*/markdown-*/codec-* 按名消费向量）。均为 module 内联 wbtest 命名组，带上游行锚与 `[V]/[S]/[U]` 等级，WI10 深度审核按名引用；既有夹具组（§6/§7/§9 roster）零新增向量、零触碰。交付口径 = 值域桥 + 集成夹具 + 通道边界登记，非文件字节 parity；无 case 面不宣称兼容。
