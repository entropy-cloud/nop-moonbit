// gen

最小实体骨架生成器示例包（对齐上游 `AbstractGenCode` 产出形态的 MoonBit
端最小落地——本体 method-block 去重 helper 属 Deferred 不映射，Draft
Review 约束①；探针 HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，
ISS-0045 钉；guide §5「模型→MoonBit 代码生成器骨架」最小落地）。

- 链路（INV-E1）：XNode 模型（`@xml.xnode_from_text` 解析——nop-
  serialization 为模型解析入口）→ 打包最小实体 xdef（`ENTITY_XDEF_TEXT`
  自描述文本面；xmlns 前缀绑定注入，零 `xdef:` 字面）经 nop-xdefs
  `parse_definition` + `compile` + `validate_instance` schema 校验
  （collect-all 经 `@validate.ValidationCollector`；stub 注入
  RefSchemaRegistry/RefIndex——实体面无外部引用/check-ref，越界即
  fail-loud）→ 实体面提取（name/table/fields；字段类型最小映射
  string/int/bool/double → String/Int/Bool/Double，其余
  EUnsupportedType 显式降级）→ 注入 `TemplateRenderer` 渲染 →
  `task.generate` 编排写出 `<EntityName>.mbt`（targetRootPath 前缀/
  content cache/forceOverride 全链生效）。
- 缺省模板 `DEFAULT_ENTITY_TEMPLATE`：struct 字段 + `new` 构造骨架
  （props/fields/new 三面）。
- `GenError` 域 suberror 四分类（EBadModel/EValidationFailed/
  EUnsupportedType/EGenerate）+ `gen_error_text` 归一面。
- 换装演示：注入 stub renderer（UppercaseRenderer）→ 输出形随渲染器
  实现、而非模型变化——输出目标/渲染目标双可插拔证明。
