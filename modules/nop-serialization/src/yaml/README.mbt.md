# yaml — 声明子集 → Value（Y1）

`entropy-cloud/nop-serialization/yaml` 是 YAML 配置资源的 MoonBit 入口（对应 snakeyaml `YamlParser` 依赖的子集替代）。

## 职责

- **声明子集（Y1 裁决）**：block mapping / block sequence（含 `- ` 内联 map 首键与嵌套 seq）/ plain scalar（bool/null/整数→`VInt`/小数→`VDec`/其余→`VStr` 自动定型）/ 引号标量（双引号 `\n`/`\t`/`\"`/`\\` 转义；单引号 `''` 转义）/ 注释跳过（行首与行内 `#`，引号内不误删）。
- **单出口（Y1）**：`yaml_to_value(text~) -> Value`——与 json codec 同一 Value 出口，正例可与 JSON 对拍恒等。
- **INV-Y 显式降级**：锚点 `&`、别名 `*`、tag `!!`、多文档 `---`/`...`、flow 集合 `[..]`/`{..}`、块标量 `|`/`>` 一律显式报 `YamlError::YamlUnsupported(feature, line)`——不静默错读；子集内语法错误报 `YamlSyntax(desc, line)`。
- **错误域**：`YamlError` suberror（nop-core error 域规范）。

## 契约来源

- INV-Y 与 Y1 裁决：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §3(c)「YAML 子集 vs 降级」/§4 取舍表。

## 保真 / 降级表

| 面 | 语义 | 与 Java/snakeyaml 对齐差异 |
| --- | --- | --- |
| block map/seq/scalar | 保真（子集内与 snakeyaml 输出对拍恒等） | — |
| 引号标量转义 | 双引号基本转义集 | `\uXXXX` 等 snakeyaml 全量转义不在子集（显式语法错误） |
| 注释 | 跳过（Java 侧 `keepComment` 本就可选） | 注释语义不保留 |
| 锚点/别名/多文档/复杂键/tag 树 | 显式 `YamlUnsupported` | 超范围存量配置需逐个登记转换（Evidence R-2） |
| 行号定位 | 行级（无列级） | 粒度粗于 snakeyaml（裁决已声明） |
| tab 缩进 | 保守按 4 空格展开 | YAML 规范禁 tab，宽松承接 |
