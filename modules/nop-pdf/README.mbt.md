# nop-pdf

`entropy-cloud/nop-pdf` 是 nop 平台 MoonBit 移植的 PDF 纯逻辑有界子集
module（TOC 目录行检测（headingize TOC_ENTRY_RE 三形态直译：物理页/逻辑页
`3-1`/中文汇编卷 `附件一-1`）+ 标题键化/双向前缀匹配原语 + v2 outline 驱动
与 v1 toc 驱动的 markdown 标题回填（带锚页块扫描、窗口升级、pageOffset 四重
采纳判据、单调扫描、claimed/usedLines 去重、BODY_H1 pass）+ outline/TOC 纯
模型载体 + 文本块四比较器（TL/YDiff/Line/VOverlap）+ extract Block 族
（ResourcePage simplify L51）+ HorzLineDetector 水平分割线检测 + tabula 六
几何基元（Rectangle/Ruling/PageDims/Pair/QuickSort/CohenSutherlandClipping，
仅几何不含抽取运行时）+ DocumentStats/ImageCensusEntry census 聚合 +
PdfErrors 错误码面）：上游 `nop-format/nop-pdf`（142 main java——21 个直接
PDFBox import）可移植面为闭裁决圈定的纯逻辑子集（Closed Adjudication (a)），
其余为宿主面（(b)/(d) 排除面确认）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-pdf@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，本执行亲验 `git merge-base --is-ancestor` 对上游 HEAD
`7baf095f` 通过；本执行仅只读探针零改动）。逐文件探针钉定（均相对
`src/main/java/io/nop/pdf/`）：

| 上游文件（pin 5b0e96ca） | 行锚 | 本 module 面 |
| --- | --- | --- |
| `toc/TocLineDetector.java` | L19（TOC_ENTRY_RE）/L28（cleanTitle）/L32/L39/L62 | `src/pdf/toc.mbt` match_toc_entry 手写镜像 + toc_detect/toc_detect_all/clean_title |
| `toc/TocLine.java` | 全文 | `src/pdf/toc.mbt` TocLine |
| `toc/TocKeys.java` | L14（ANCHOR_RE）/L16-L19/L29/L35/L39/L46（keyify）/L55（keyMatch）/L65 | `src/pdf/toc.mbt` find_anchor_page/title_level/is_body_h1/is_source_heading_like/keyify/key_match/find_line |
| `toc/BackfillOptions.java` / `RoutingDecision.java` / `BackfillStats.java` / `ReconstructHook.java` | 全文 | `src/pdf/backfill.mbt` 同名 struct/trait 面 |
| `toc/OutlineBackfiller.java` | L40（backfill，headingizeFromOutline :70-126 直译） | `src/pdf/backfill.mbt` outline_backfill |
| `toc/TocBackfiller.java` | L46（isNumericPage）/L55（backfill，headingize :128-358 机制清单直译）/L356（rawTitleOf）/L361（scoreWithOffset） | `src/pdf/backfill.mbt` toc_backfill/is_numeric_page/raw_title_of/score_with_offset |
| `outline/PdfOutline.java` / `PdfOutlineEntry.java` / `PdfOutlineStats.java` | 全文 | `src/pdf/outline.mbt` 同名 struct |
| `extract/cmp/YDiffBasedTextBlockComparator.java` / `LineBasedTextBlockComparator.java` / `VOverlapBasedBlockComparator.java` / `TLBasedTextBlockComparator.java` | L22/L43/L30/L15（compare） | `src/pdf/cmp.mbt` 四 compare 函数 |
| `extract/struct/Block.java` / `TextBlock.java` / `TextlineBlock.java` / `ShapeBlock.java` / `TableBlock.java` / `TableCellBlock.java` / `ParagraphBlock.java` / `ImageBlock.java` | L60（increateViewBounding）/L59/L36/L40/L51（simplify）/L32/L17 | `src/pdf/blocks.mbt` BlockBase + 同名 struct |
| `extract/struct/ResourcePage.java` | L51（simplify）/L186/L201/L234/L254/L275/L338 | `src/pdf/blocks.mbt` ResourcePage（simplify/get_sorted_blocks/reset_all_block_index/find_*） |
| `extract/BlockFilters.java` | L8 | `src/pdf/blocks.mbt` filter_table |
| `extract/ILineDetector.java` / `ITocDetector.java` | 全文 | `src/pdf/blocks.mbt` trait 面 |
| `extract/parser/HorzLineDetector.java` | L22-42（默认值）/L85（detect）/L99/L172/L197/L224 | `src/pdf/blocks.mbt` HorzLineDetector |
| `tabula/Rectangle.java` | L19（ILL_DEFINED_ORDER）/L32/L53/L57/L73/L94/L105/L163 | `src/pdf/geom.mbt` Rectangle 值投影 |
| `tabula/Ruling.java` | L18-19/L26（normalize L34）/L45/L49/L60/L81/L100/L135/L139/L157/L175/L179/L271/L292 | `src/pdf/geom.mbt` Ruling |
| `tabula/PageDims.java` / `Pair.java` | L16 / 全文 | `src/pdf/geom.mbt` PageDims/Pair |
| `tabula/QuickSort.java` | L41/L48（sort）/L59（quicksort 显式栈）/L79（partition） | `src/pdf/geom.mbt` quicksort |
| `tabula/CohenSutherlandClipping.java` | L21/L28-34/L39（clip）/L114/L127 | `src/pdf/geom.mbt` CohenSutherlandClipping |
| `census/DocumentStats.java` | L15-21（聚合字段面） | `src/pdf/census.mbt` DocumentStats + accumulate |
| `census/ImageCensusEntry.java` | L17（构造器序） | `src/pdf/census.mbt` ImageCensusEntry |
| `core/PdfErrors.java` | L3（io.nop.api.core）/L10（ErrorCode.define） | `src/pdf/errors.mbt` ARG_*/ERR_* 常量 + PdfFail enum 面 |

**关键发现（闭裁决逐项）**：

- **可移植面 = toc-detect / outline-backfill / block-geometry 子集**（(a)）：
  142 main java 中 21 个直接 `org.apache.pdfbox` import 文件（PdfDoc、
  text/*、tabula ObjectExtractor*/TextStripper/TabulaHelper、toc/
  StructureSourceRouter、SortedPageTexts、census/ImageCensus、utils/
  PdfBoxHelper、verify/*）+ extract parser/processor/export 管线 +
  tabula detectors/extractors 运行时 + RectangleSpatialIndex（JTS STRtree）
  + PdfOutlineYamlWriter（snakeyaml）全部零转写（(b) 排除）。
- **TOC_ENTRY_RE 手写无正则镜像**：`^(.{3,140}?)[ .]{2,}(ref)\s*\r?$` 的
  lazy group1 逐长度扫描 + 分隔串（[ .] ≥2）+ 页码三形态（字母前缀可选
  数字/连字符逻辑页/中文汇编卷）严格整尾消费；`V17 .......... 9` 行中 V17
  是标题而 9 是页码——字母前缀伪页码 NaN 守卫只作用于 ref 位（页眉
  "V17" 类 ref 整条丢弃），测试双向钉定。
- **Cohen–Sutherland clip 的 stale-region 语义**：上游比较用 scratch
  outsidePoint 携带的旧 region（仅 setPositionAndRegion 重算），边界点归
  被探测侧点；重算比较会死循环/错位——逐字镜像后对角线穿窗收敛到
  (0,5)-(5,10)（slope=1）。
- **回填器 v1/v2 分工镜像**：v2 OutlineBackfiller 整键相等 + 上一物理页
  窗口（章节 opener 常在上一页底部）+ 原位替换；v1 TocBackfiller 全部
  命中为**插入**（heading 插在命中行之前，原行保留）+ isTocPage(≥3)/
  front-20% 门/maxGap=3 目录带/条目<3 放弃/Figure-Table-样例过滤/
  tocDepth 深度过滤（numDepth 依赖 raw 尾随空白，"1.1 Deep" 组因 lazy
  group1 截断退化为 indent 判据）/pageOffset off 2..40 四重采纳判据/
  逻辑页单调扫描（scanFrom+extra≤12）/claimed-usedLines 去重/页顶兜底/
  BODY_H1 pass；扫描未命中绝不退回页码兜底（诚实 unmatched）。
- **deps 实态与 WI11 声明**（(c)）：闭面内唯一 nop 侧 import 为
  `PdfErrors.java` L3（io.nop.api.core）与 `TextlineBlock.java` L4
  （io.nop.commons MutableString）→ moon.mod 按 module map §6.6 owner 行
  声明 nop-core@0.1.0，包级实测零 import（MutableString 投影为内建
  StringBuilder/trim 面）→ WI11「声明未消费」口径登记（先例
  WI12-WI26）。
- **HorzLineDetector 判据链**：空块/有效区域（上部 25%）外/与表格相交/
  长宽比 <20/宽度 <70% 页宽五级排除 + 独立性检查（与 range 内 shape 相交
  即非分割线）；desc_order 仅切换 comparator 键（maxY），排序仍升序
  （上游 desc comparator 同形镜像）。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/pdf` | geom（Rectangle/Ruling/PageDims/Pair/quicksort/CohenSutherlandClipping）/ blocks（Block 族 + BlockFilters + HorzLineDetector + ILineDetector/ITocDetector）/ cmp（四比较器）/ toc（TocLine/TocKeys/TocLineDetector）/ backfill（Options/RoutingDecision/Stats/ReconstructHook + 双回填器）/ outline（PdfOutline 族）/ census（DocumentStats/ImageCensusEntry）/ errors（PdfErrors 面 + PdfFail） | INV-P1~P8（包 README） |

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| PDFBox 解析/文本抽取（PdfDoc、text/*、TabulaHelper、ObjectExtractor*、TextStripper） | 宿主 | 闭裁决 (b)/(d) 排除 |
| PDF 渲染/图像导出（verify/ 渲染与金标/图像 diff 运行时） | 宿主 | 闭裁决 (b)/(d) 排除 |
| tabula 抽取运行时（detectors/、extractors/、ProjectionProfile、Table 装配、writers/） | 宿主（或后续 WI） | 闭裁决 (b)/(d) 排除 |
| `tabula/RectangleSpatialIndex.java`（JTS STRtree） | 宿主（不引第三方） | 闭裁决 (b)/(d) 排除 |
| `outline/PdfOutlineYamlWriter.java`（snakeyaml） | 宿主 | 闭裁决 (b)/(d) 排除 |
| `outline/PdfOutlineExtractor.java`（PDFBox 遍历） | 宿主 | 闭裁决 (b) 排除 |
| `census/ImageCensus.java`（PDFBox 逐页图片清单本体） | 宿主；仅 DocumentStats/ImageCensusEntry 载体 + accumulate 算术面落地 | 闭裁决 (b) 排除 |
| `toc/StructureSourceRouter.java` / `SortedPageTexts.java`（PDDocument 绑定路由） | 宿主；ReconstructHook 仅注入契约（输出确定性校验随宿主路由） | 闭裁决 (b) 排除 |
| pdf 生成/装配 IO（PdfStampOptions/盖章面） | 宿主 | 闭裁决 (d) 排除 |
| keyify 的 NFKC 规范化步骤 | lowercase + [a-z0-9\u4e00-\u9fff] 过滤投影（全角折叠=宿主侧预处理） | 降级表登记 |
| TocKeys/回填器 Java regex 管线 | 手写字符级镜像（包内零 regex 依赖）；`findFirstTableAfterText` 的 regex 分支投影为调用方谓词注入 | 投影声明 |
| extract struct Java 继承（Block 基类） | BlockBase 共享 struct 组合投影（typed sum PageBlock 承载异构排序面） | 投影声明 |
| Rectangle/Ruling 可变方法面（setTop/merge 等） | 值返回式函数投影（immutable value） | 投影声明 |
| TableBlock 的 BaseTable/ICell/ICellView（nop-core 模型面） | 稠密 cell 网格投影（row/col 计数 + resetCellBlockIndex 行主序重编号） | 投影声明 |
| Ruling.findIntersections / collapseOrientedRulings（Log(n) 求交/共线折叠） | 未取（抽取运行时配套，宿主） | 闭裁决 (a) 子集限定 |
| ReconstructHook 契约（Map<Integer,String> front-pages） | trait + Self receiver 投影（MoonBit trait 需 Self 收点；泛型 run_reconstruct 承载调用面） | 投影声明 |
| ErrorCode.define 机制（nop-core 错误注册表） | 错误码串常量 + PdfFail typed enum 载荷面（nop-excel ExcelFail 先例） | 投影声明 |
| QuickSort natural-order / RandomAccess 分支 | comparator 版全镜像（MoonBit Array 即 RandomAccess 语义） | 投影声明 |
| Ruling.oblique 的 getPosition 系 UnsupportedOperationException | `Result[Double, String]` typed 投影 | 投影声明 |
