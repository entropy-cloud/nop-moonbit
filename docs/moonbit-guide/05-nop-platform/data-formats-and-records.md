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

## 6. 证据

- `~/app/nop-entropy/nop-format/`（excel/ooxml/record/pdf/markdown-ext/svg/office-model/…）
- `~/app/nop-entropy/docs-for-ai/02-core-guides/record-mapping.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/word-document-model.md`
- `~/app/nop-entropy/docs-for-ai/03-modules/nop-pdf.md`
- 解析器全景：`../01-parsing/parser-landscape.md`
