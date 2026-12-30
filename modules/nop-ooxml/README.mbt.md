# nop-ooxml

`entropy-cloud/nop-ooxml` 是 nop 平台 MoonBit 移植的 OOXML（OPC 包）纯逻辑
有界子集 module（关系类型 URI/content-type/namespace 闭表 +
TargetMode/OfficeXmlRelation 形状 + OfficeConstants 前缀面 + OfficeErrors
错误码面 + OPC part 名校验与自然序比较 + `_rels` 路径构建与相对 target
解析语义（resolve/relativize/combine/createPartName）+ percent
encode/decode + RFC 2616 media-type 纯解析核）：上游
`nop-format/nop-ooxml`（130 main java）可移植面为闭裁决圈定的
nop-ooxml-common 内 ~2.2k 行中 zip/XML 无关纯函数子集（Closed Adjudication
(a)），其余为宿主面（(b)/(d) 排除面确认）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-ooxml/nop-ooxml-common@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，为上游 HEAD `7baf095f` 祖先，`git merge-base --is-ancestor`
本执行亲验，HEAD `7baf095f25`；本执行仅只读探针零改动）。逐文件探针钉定：

| 上游文件（pin 5b0e96ca） | 行锚 | 本 module 面 |
| --- | --- | --- |
| `constants/PackageRelationshipTypes.java` | L36/L43/L50/L104/L110/L122/L128/L131 全集 | `src/ooxml/relationship_types.mbt` URI 闭表 verbatim |
| `constants/ContentTypes.java` | L34-86 默认表 + L118-136 扩展映射 | `src/ooxml/content_types.mbt` 常量 + content_type_from_file_extension |
| `constants/PackageNamespaces.java` | L30-50 | `src/ooxml/namespaces.mbt` 闭表 verbatim（RELATIONSHIPS 前缀 PKG_NS_ 防撞 OfficeConstants.NS_RELATIONSHIPS） |
| `constants/TargetMode.java` | L11 | `src/ooxml/namespaces.mbt` TargetMode + parse_target_mode |
| `constants/OfficeXmlRelation.java` | L13-27 | `src/ooxml/office_xml_relation.mbt` struct（type→rel_type 关键字改名） |
| `OfficeConstants.java` | L11-28/L33-42 | `src/ooxml/office_xml_relation.mbt` NS_*/EXPR_PREFIX/NS_EXT_PREFIX/VAR_* |
| `OfficeErrors.java` | L34-51 | `src/ooxml/errors.mbt` ARG_*/错误码 verbatim + OoxmlFail（ErrorCode.define 机制=宿主） |
| `model/PackagePartName.java` | M1.1/M1.3-M1.10 + compare L433/L449 | `src/ooxml/part_name.mbt` 校验/比较/isRelationshipPartURI |
| `model/PackagingURIHelper.java` | L541/L577/L388/L257/L377/L224/L237/L445/L460/L669/L508/L171-199 | `src/ooxml/packaging_uri.mbt` rel-part-name/resolve/relativize/combine/create_part_name/encode/decode/filename 族 |
| `model/internal/ContentType.java` | type/subtype/params 全文 252 行 | `src/ooxml/content_type.mbt` RFC 2616 纯解析核 |

**关键发现（闭裁决逐项）**：

- **OPC 常量/URI 解析面天然 zip/XML 无关**（(a)）：闭面 10 文件实测仅
  `java.net.URI`/`StringHelper`/`NopException`/slf4j 消费点，零 XML/zip
  依赖——URI 面以 path-string + RFC 3986 §5.2 merge/remove_dot_segments
  手写投影承载 `java.net.URI.resolve` 语义；`^^.*/_rels/.*\.rels$` 正则以
  扫描投影承载。
- **宿主-bound 多数零转写**（(b)/(d)）：130 main java 的压倒性主体是
  XNode/IEvalContext 绑定（OfficeRelsPart/ContentTypesPart/
  OfficeRelationship.parse(XNode)）、zip 容器 OPC 运行时
  （OfficePackage/impl/*Part/IOfficeBinaryDataProcessor）、POI/docx4j
  绑定高层模型（docx/pptx 全、xlsx model/parse/output/imp/chart ~40
  文件）、markdown 双转换器、`gen/` Xpl 面（XplGenConfig(Parser)）、
  `output/` 模板渲染——全部宿主，降级表登记。
- **deps 实态 = 闭面零 nop-core import**（(c)）：上游 pom 声明
  `nop-core`/`nop-xlang` 但闭面不触及——moon.mod 按 owner 行（module map
  §6.6）声明 nop-core，实测零 import → WI11「声明未消费」口径登记（先例
  WI12-WI25）。
- **上游 javadoc 与代码两处背离（以代码为准镜像）**：①
  relativizeURI javadoc 例（'word/media/image1.gif', '/word/document.xml'
  => 'media/image1.gif'）实参转置——L257 算法对 source=/word/media/
  image1.gif、target=/word/document.xml 产出 `../document.xml`（测试钉
  定）；② compare javadoc 称 mixed-case 走词典序——L449 代码先双方
  lowercase 再数字段数值比较，数字段仍胜（测试钉定）；③ 前导零数字段
  数值相等后由长度尾差裁决、无回落 0（测试钉定，2 != 0 quirk）。
- **decodeURI 逐 %HH → char 是 POI quirk**：与 encode 的 UTF-8 字节编码
  不构成双射；本面 decode 以 UTF-8 字节序列合成回码点（双射保持，降级
  表载）；decodeURI 的 `(length - i) < 2` 上游字面守卫镜像（typed Err）。
- **combine 双斜杠分支返回空串**是上游 L237 原样 quirk（verbatim 镜像，
  测试钉定）。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/ooxml` | relationship_types（URI 闭表）/ content_types（MIME 默认 + 扩展映射）/ namespaces（OPC namespace + TargetMode）/ office_xml_relation（struct + OfficeConstants）/ errors（错误码面）/ part_name（M1.x 校验 + 自然序比较）/ packaging_uri（rel-part-name/resolve/relativize/combine/create_part_name/encode/decode/filename）/ content_type（RFC 2616 解析核） | INV-O1~O11 |

## Contract fixture roster (WI7)

Named contract fixture groups live in `src/ooxml/ooxml_contract_fixtures_wbtest.mbt`
(inline wbtest vectors — day-1 adjudication: same rationale as nop-excel;
referenceable by name for WI8/WI15). Grades `[V]/[S]/[U]` as in nop-excel:

| 组名 | 面 | 锚（pin 5b0e96ca） | 等级 |
| --- | --- | --- | --- |
| FG-O0 | 宿主边界声明：zip OPC 容器运行时（OfficePackage/\*Part/IOfficeBinaryDataProcessor）与 docx/pptx 高层对象模型（POI/docx4j 绑定）= 宿主，无 API 面（absence = fail-loud typed declaration 形），绝不冒充支持 | README 降级表 (b)/(d) 行；上游 `nop-ooxml-docx` 19 main java / `nop-ooxml-pptx` 5 main java @pin（WI7 探针） | [V] |
| FG-O1 | ooxml-partname-validate：M1.x 校验矩阵 + typed `ERR_OOXML_INVALID_PART_PATH` 拒绝形 | `PackagePartName.java` M1.1/M1.3-M1.10 | [V] |
| FG-O2 | ooxml-partname-natural-order：数字段数值胜词典序（lowercase 先行，javadoc 背离钉 D-O2）；前导零数值相等后长度尾差裁决（`/f007.png` vs `/f7.png` = 2，无回落 0，钉 D-O3） | `PackagePartName.java` compare L433/L449 | [V] |
| FG-O3 | ooxml-uri-roundtrip：resolve/relativize/combine 往返；javadoc 背离钉 D-O1（relativizeURI javadoc 例实参转置 → `'../document.xml'`）；combine 双斜杠 → `""` quirk；encode/decode 往返 | `PackagingURIHelper.java` L257/L445/L460/L224/L237/L669/L508 | [V] |
| FG-O4 | ooxml-content-type-rfc2616：parse/toString 往返（参数插入序投影）+ typed `ERR_OOXML_INVALID_FORMAT` 拒绝形 | `internal/ContentType.java` 全文 252 行 | [V] |
| FG-O5 | ooxml-closed-tables：relationship_types/content_types 抽样钉定（docx 扩展无默认表项 = 上游 null 面） | `PackageRelationshipTypes.java` L36-L131、`ContentTypes.java` L34-86/L118-136 | [V] |

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| zip 容器 OPC 运行时（OfficePackage/impl/*Part/IOfficeBinaryDataProcessor） | 宿主（或后续 WI） | 闭裁决 (b)/(d) 排除 |
| XML 解析/生成（OfficeRelsPart L10-16 XNodeParser、ContentTypesPart L20-23 XNode、OfficeRelationship.parse(XNode)） | 宿主 | 闭裁决 (b) 排除 |
| docx/xlsx/pptx 高层对象模型（POI/docx4j 绑定，xlsx chart ~40 文件） | 宿主 | 闭裁决 (b)/(d) 排除 |
| markdown 双向转换器 / `output/` 模板渲染 / `IResource` 面 | 宿主 | 闭裁决 (b) 排除 |
| `gen/` Xpl 标签库（XplGenConfig(Parser)） | 宿主 | 闭裁决 (b) 排除 |
| `exceptions/InvalidFormatException.java` | OoxmlFail typed 变体投影（message 折叠单 String 载荷） | 投影 |
| ErrorCode.define 注册机制 + `.param()` 载荷 | code strings verbatim + OoxmlFail 变体载荷折叠（code() 面保留） | 降级表登记 |
| `java.net.URI` 解析/构造（toURI 10 步归一化） | path-string 面 + toURI step-5 反斜杠归一化 + RFC 3986 merge/remove_dot_segments 手写投影；其余 toURI 步（方括号/百分号归一化/fragment 编码/尾空白/缺 authority） | 降级表登记（宿主/后续 WI） |
| compare(BigInteger) 数字段比较 | Int64 投影（超 Int64 数字段名落闭面之外） | 降级表登记 |
| decodeURI 逐 %HH → char（POI quirk，非 UTF-8 合成） | UTF-8 字节序列合成（encode/decode 双射保持）；astral 码点 → U+FFFD 替换 | 降级表登记 |
| encode 的 Character.isWhitespace 全表 | ASCII 空白集 + NBSP 0xA0 闭集 | 降级表登记 |
| ContentType java.util.HashMap 参数序 | Array[(K,V)] 插入序（toString 确定性投影） | 投影 |
| ContentType quoted-string 值（`"..."`） | 保留去引号值（上游 regex `"?"...?"?"` 同形）；toString 不重加引号（上游同） | 投影 |
| PackagePartName URI 对象面（getURI/hashCode/compareTo） | name 字符串 + name_equals/compare 函数面 | 投影 |
| OfficeXmlRelation Serializable | #derive(Eq, Debug) struct | 投影 |

**上游只读**：本执行对
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin
`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，HEAD `7baf095f25`）仅只读探针，
零改动。
