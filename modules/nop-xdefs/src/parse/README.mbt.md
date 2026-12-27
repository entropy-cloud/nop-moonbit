// parse

xdef 文档解析包：XNode 树 → 元模型 structs（上游
`xdef/parse/XDefinitionParser.java` + `XDefTypeDeclParser.java` 面投影；探针
HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。

- `XDefError` suberror：PSyntax（语法/值域面）/PRef（引用面）/PUnsupported
  （不支持面）。
- `resolve_keys`（绑定④）：扫描根元素 xmlns 绑定，`value == schema_url`
  （注入参数）判别元模型前缀——绝不硬编码 `xdef:` 字面
  （XDefinitionParser.java:720 警告：xdef.xdef 自举时 `xdef-meta` 重映射
  命名空间下字面前缀会误捕获业务名字空间同名元素）；无绑定 → PSyntax
  fail-loud。`<xdef-meta:unknown-tag>` 自举根形态天然支持（tag_name 归一 "*"）。
- `parse_type_decl`（INV-X5，绑定⑤）：前缀循环 `~`deprecated/`!`mandatory/
  `#`cp-expr/`&`internal（任序，上游 tryConsume 循环语义）+ stdDomain
  （至 [/:= 或空白）+ `[domain]` + `:options` + `=@attr:a,b` + `=default`。
  默认值简单值面：null/true/false/整数（VInt）/小数（VDec 十进值投影）/
  引号字符串；**偏差声明**：裸词默认值宽化 VStr（上游 parseSimpleJsonValue
  严格 JSON 面失败，README 载本地裁决）。
- `parse_definition`（上游 XDefinitionParser 根处理投影）：根元属性
  （version/check-ns csv/prop-ns csv/default-extends/transform）+ 根子级
  `define`（递归收集，name 必填）+ doc 级 check 五表（id/select/errorCode/
  message/scope/prop/targetSelect/targetProp/keyProp/disallowSelf/props/
  atLeastOne/condition/requiredProps/forbiddenProps 全字段）+ `def-type` +
  业务属性/子节点声明（重复 → PSyntax = ERR_XDEF_DUPLICATE_CHILD 面）+
  refSchemas 外部路径收集（含 '/' 判别——本地 `#Name` 不入集）。
- `parse_node_elem`：元模型前缀属性 → 节点声明面（body-type 三值之外
  PSyntax、default-override 8 值之外 PSyntax、unknown-attr 承载、mandatory
  等布尔面）；其余属性 → attr 声明（类型声明语法）；子级 `<prefix:unknown-tag>`
  → unknown_tag 声明本体。
