# convert — cli:convert 执行面（record-mappings family，WI9）

上游只读锚（Nop @ cc59fa9ab0）：`KernelCliConvertCommand.java`（convert
全链 + `unsupported transformation` 抛出点）、`StringHelper.fileType`
（第一个点之后的多段后缀解析）、`RegisterModelDiscovery.buildConfig`
（xdsl-loader → DslJsonResourceLoader/DslXmlResourceLoader）、
`record-mappings.register-model.xml`（xml/yaml loader 组合）、
`AbstractDslResourcePersister.saveDslNodeToResource`（saver 链）、
`record-mapping-gen.xlib`（GenReverseMappings 反向映射生成）、
`CollectXmlHandler`（XML 产出形态：4 空格缩进 / 属性 120 列换行 /
一级子元素空行 / null 属性跳过）、`record-mapping.xdef`
（`!boolean=false` 默认值声明）。冻结字节 oracle：suite v1.1.0
`cases/cli/convert/`（record-mapping-xml-to-yaml / record-mapping-yaml-to-xml
/ error-unsupported-target-format）。

## 职责（closed face）

- **有序 XML 解析**（`oxml.mbt`，D-13）：属性序/子序/CDATA 逐字保留；
  声明头/注释/PI 跳过；DOCTYPE 显式拒绝；纯空白文本节点丢弃
  （pretty 容差，对齐 XNodeParser 空白语义）。不复用
  `nop-serialization/xml` `xnode_from_text`（Map 属性无序，字节钉不成立）。
- **record-mappings 模型投影**（`record_model.mbt`）：有序 props +
  分类 children（fields/patternFields 列表、schema 节点、when/
  computeExpr/newItemExpr XML 值）。`x:schema`/`x:dump` 丢弃、`x:`
  结构子元素不透传（post-extends 见下）。
- **post-extends 执行面**：`x:post-extends` 的 GenReverseMappings 按
  record-mapping-gen.xlib 逐字投影——单向 `_to_` mapping 自动生成反向
  mapping（xlib_reverse_mapping_name + 字段 name=from/from=name、flattenFrom/
  flattenTo 互换、mapping/itemMapping 反转、构造序按 xlib attr 序、空
  attrText 值丢弃、schema/newItemExpr 子节点拷贝；已显式定义反向名时跳过）。
  冻结 expected 尾部 4 个生成 mapping 逐字节钉 [V]。
- **默认值表**（D-14，冻结字节反推）：XML→YAML 方向 field/
  patternField 布尔族按序补全（field: virtual, mandatory, optional,
  ignoreWhenEmpty, flattenFrom, flattenTo, disableFromPropPath,
  disableToPropPath；patternField 前置 ignore）；列表子元素「有则产出
  （空列表 `[]` flow 形）、无则缺省」（EmptyItemMapping `<fields/>` ↔
  `fields: [\n ]`，PatternFieldTest 无 fields ↔ 无键）。YAML→XML 方向
  `!boolean=false` 属性（10 项）值等于默认时省略（saver 语义）。
- **作用域 YAML 子集**（`yaml_lexeme.mbt`，D-18）：block map/seq
  （indentless `- `）、plain/单引号标量、Nop dumper 空 flow 形
  `{\n<+2>}`/`[\n<+2>]`、`<_>…</_>` 原值；flow 非空集合/锚点/多文档
  一律 `CParse` fail-loud。不复用 `nop-serialization/yaml`（Y1 拒 flow
  且 Value 不保键序）。
- **产出层**（`xml_writer.mbt`/`emit.mbt`）：CollectXmlHandler 形态
  writer（prolog/缩进/120 列属性换行/一级子元素空行）+ YAML 发射器
  （键序保持、仅歧义标量单引号：空/数值串/前导特殊字符/内含 ` #`）。
- **fileType 注册表 + 拒绝面**（`convert.mbt`）：loader =
  record-mappings.xml / record-mappings.yaml / xdef；saver =
  record-mappings.xml / record-mappings.yaml。未注册组合 →
  `CUnsupportedTransformation` → 字面 FQCN 行
  `java.lang.IllegalArgumentException: unsupported transformation from
  <from> to <to>`（D-17：外部可观察信封 parity，非 Java 异常语义）。
- **已交付边**：record-mappings.xml → record-mappings.yaml、
  record-mappings.yaml → record-mappings.xml。同类型往返边未交付（无
  冻结 oracle，D-19 declared-unsupported fail-loud）；dict family 归
  `nop-datav/src/dict`（D-16）；xlsx / db-migration = channel-gap（owner
  doc §8.1）。

## 显式排除（host / 不在本包）

- xdef/xdsl 元模型加载语义（nop-xdefs 域）；变换执行语义（src/mapping，
  数据交换执行归 nop-engine-compat WI6）；dict family（nop-datav/src/dict）；
  xlsx 形态（channel-gap）；独立 CLI 进程形态（runner 以
  `input.entry`/`input.params.to` 词汇注入，纯函数执行面；PB6 归一化为
  独立 CLI 进程的实现约束注记，owner doc §8.1）。

## 证据等级

- [V]：4 冻结 case 形内联镜像 bytes-exact（convert_wbtest.mbt）+
  runner 侧 sha256/text 经 `json_normalized_excluding` 复用比较。
- [S]：上述 Nop 实名文件锚。
- [U]：无未验证声明（未交付边一律显式拒绝面 + owner doc §8 登记）。
