# nop-svg

`entropy-cloud/nop-svg` 是 nop 平台 MoonBit 移植的 SVG 纯逻辑有界子集
module（SVG path `d` 事件解析器 + SVG transform 事件解析器——双解析器可移植
核心（Closed Adjudication (a)）+ SVGTransform 变换数学核心（包内自有 2×3
Matrix struct，NOT AWT AffineTransform）+ SVG 规范椭圆弧 endpoint→center
参数换算（SVGPath.computeArc）+ ISVGPathIterator 回调闭包迭代面（上游明确不
extends PathIterator，L30）+ SVGErrors 错误码面）：上游
`nop-format/nop-svg`（12 main java，3684 行——小模块）可移植面为闭裁决圈定的
~6.5/12 文件（约 1700 行），核心价值=双解析器，其余为宿主面（(b)/(d) 排除面
确认）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-svg@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，本执行亲验 `git merge-base --is-ancestor` 对上游 HEAD
`7baf095f` 通过；本执行仅只读探针零改动）。逐文件探针钉定（均相对
`src/main/java/io/nop/svg/`）：

| 上游文件（pin 5b0e96ca） | 行锚 | 本 module 面 |
| --- | --- | --- |
| `parse/Parser.java` | L10（纯接口） | 回调闭包 trait 面（PathHandler/TransformListHandler 两 face 承载约定） |
| `parse/TransformListHandler.java` | L29（纯接口，default 方法） | `src/svg/transform_parser.mbt` TransformListHandler trait |
| `parse/SVGTransformParser.java` | 全文 471L（零 io.nop import） | `src/svg/transform_parser.mbt` parse_transform_to / parse_matrix / parse_rotate / parse_translate / parse_scale / parse_skew / skip_transform |
| `parse/SVGPathParser.java` | 全文 960L（唯一 nop import=SVGPath AWT 门面） | `src/svg/path_parser.mbt` parse_path_to / parse_m(M) / parse_lineto / parse_h/v/c/q/s/t/a + skipCommaSpaces2 隐式重复 |
| `parse/NormalizingReader.java` | L31/L85-L115（\r\n→\n、\r→\n 归一 + line/column） | `src/svg/reader.mbt` NormalizingReader |
| `parse/AbstractParser.java` | L122 skipSpaces / L141 skipCommaSpaces / L383-L475 parseFloat + buildFloat + pow10 表 | `src/svg/reader.mbt` SvgParseState + parse_float + build_float |
| `SVGErrors.java` | L14（ARG_LINE/COL/CUR/EXPECTED/TYPE + 7 码） | `src/svg/errors.mbt` SvgError suberror 码面（码串 verbatim） |
| `model/ISVGPathIterator.java` | L30（不 extends PathIterator）/L34/L74 SEG_ARCTO=4321 | `src/svg/path_iterator.mbt` SvgPathIterator trait + SEG_* 常量 |
| `model/SVGTransform.java` | L65 parse / L96 matrix / L108 rotate / L123 translate / L166 invert | `src/svg/matrix.mbt` Matrix struct + rotate/rotate_about/translate/scale/skew_x/skew_y/flip_x/flip_y/rotate_from_vector/invert |
| `model/SVGPath.java` | L117 arcTo / L162 computeArc（SVG 规范换算）/ toSVGString | `src/svg/arc.mbt` compute_arc + arc_to_guards；`src/svg/path_iterator.mbt` to_svg_string |
| `parse/AWTPathProducer.java` | L45-175 current/center 跟踪事件面（java.awt.geom 体=宿主） | `src/svg/path_data.mbt` PathDataBuilder（事件契约可移植） |

**关键发现（闭裁决逐项）**：

- **可移植面=双解析器 + 变换数学**（(a)）：SVGTransformParser 零 io.nop
  import；SVGPathParser 唯一 nop import 是 `io.nop.svg.model.SVGPath`——
  AWT Shape 门面（宿主），解析语义经 PathHandler 事件面转写。
- **上游单式 transform 括号怪癖**（SVGTransformParser L227/L317/L375）：
  `rotate(θ)`/`translate(tx)`/`scale(sx)` 单式分支 return 时不消费 `)`——但
  doParse 循环头 `current = reader.read()` 在 switch 前重读覆盖，故该怪癖
  **潜伏不可观测**（单式列表带/不带分隔符均解析成功）；本移植逐字镜像并测试
  双向钉定。
- **NormalizingReader 列计数怪癖**（L85-L115）：raw 路径的普通字符**不递增
  column**（仅 13/10 分支与 pushback 弹出路径更新 line/column）——`\r` 折叠
  之后的字符经 pushback 路径才计数；错误位置 line/col 逐字镜像（测试按上游
  实态钉定，非「理想」列号）。
- **parseFloat 9 位尾数窗口**：mantDig<9 之外的数字转 expAdj（含小数
  expAdj-- 与 leading-zero 快速路径）、buildFloat exp<-125→0 / exp≥128→±∞ /
  mant≥2^26 进位圆整、pow10 双精度表——逐分支镜像 L383-L475。
- **AWT concatenate 语义**：`concatenate(T)` = T 先施加、已累积矩阵后施加
  （Tx' = this·T）；SVG transform 列表按属性序逐事件 concatenate 即 SVG 规范
  左到右合成——MoonBit 侧 Matrix.multiply(a,b)=a∘b（b 先施加）承载。
- **AWT Shape 门面零转写**（(b)）：SVGPath/SVGTransform 的
  AffineTransform/Path2D 载体面=宿主；SVGTransform 数学核心落包内 Matrix
  值型；AWTPathProducer 仅事件契约转写（current/center 平滑曲线反射
  `cur*2-center`、close 回最后 moveto）。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/svg` | reader（NormalizingReader + parseFloat/buildFloat）+ matrix（SVGTransform 数学核心）+ transform_parser（TransformListHandler face + 双解析器之一）+ path_parser（PathHandler face + 双解析器之二）+ path_data（SVGPathData/PathDataBuilder）+ arc（computeArc 换算）+ path_iterator（ISVGPathIterator face + to_svg_string roundtrip）+ errors（SVGErrors 码面） | INV-S1~S8（包 README） |

## 保真/降级表

| 上游能力 | 本 module 处置 |
| --- | --- |
| XXmlNode DOM 构建（ext/SVGTransformExtension，IXNodeExtension/XNode/StyleMap） | 宿主投影（(b) 零转写） |
| parse/AWTPathProducer java.awt.geom Path2D 产出体 | 宿主；事件契约=PathHandler face 转写 |
| model/SVGPath java.awt.Shape 门面（bounds/contains/transform/createTransformedShape） | 宿主；构造语义经 PathHandler/SVGPathData 间接转写 |
| XML 序列化 / 渲染 | 宿主（Non-Goals） |
| ErrorCode.define 错误注册机制（nop-api） | 宿主；码串 verbatim + SvgError typed 载体（nop-excel 先例） |
| AbstractParser InputStream/Reader/编码入口 + IoHelper | 宿主 JDK 面；内存字符串源承载同构 read 语义 |
| SVGPath.toSVGString float 格式（`10.0`） | Double::to_string 形（`10`）；roundtrip 解析等价 |
| Arc2D/AffineTransform 弧段渲染 | 宿主；computeArc 纯参数换算（center form）转写 |
| SVGPath clone（ERR_SVG_CLONE_NOT_SUPPORTED） | 码面 completeness（clone 机制=宿主） |

上游依赖实态（(c)）：pom 仅 `nop-core`；闭面零 nop API 触及——moon.mod 按
module map §6.6 声明 nop-core，包级实测零 import → WI11「声明未消费」口径
登记。
