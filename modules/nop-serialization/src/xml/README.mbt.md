# xml — XNode enum 树 + 事件流解析（B2）

`entropy-cloud/nop-serialization/xml` 是 bean XML/xmeta 资源的良构解析与 `Value` 互转底座（对应 Nop `XNodeParser` 自研手写扫描器的同范式迁移）。

## 职责

- **XNode 树**：`XNode` enum（`Elem(XElem)` / `Text(String)`）；`XElem { tag, attrs, children }`（XNode.java:57-76 最小投影）。
- **`x:` 前缀字符串约定（INV-S4）**：`prefix_of` 恰好一冒号取前缀；`XElem::x_attr(local_name~)` 按 `x:<local>` 路由——非 W3C namespace 机制，`xmlns` 声明只是普通属性。
- **事件流解析**：`xnode_from_text(text~, options~)`——元素/属性/文本/注释跳过/PI 跳过/CDATA、实体（具名五种 + 数字 `&#NN;`/`&#xHH;`）、行列定位错误（INV-S5）。
- **xml:space 语义**：`xml:space="preserve"`（含祖先继承）文本逐字保留；否则纯空白文本节点丢弃（pretty-print 容差，对齐 XNodeParser :581-585 空白语义面）。
- **looseMode 容错**：`XmlOptions { loose }` 默认 strict；loose 下 EOF 未闭合标签自动闭合、裸 `&` 字面保留、未引号属性值按裸词承接；错配闭合/多根仍显式报错。
- **Value 互转**：`xnode_to_value` / `value_to_xnode`——Element → `VMap { tag, attrs?（非空才有）, children?（非空才有）}`，文本子节点 → `VStr`，顺序保持，非法形态显式报错。
- **错误域**：`XmlError` suberror（`XmlSyntax(desc, line, col)` / `XmlUnsupported(desc, line, col)`）。

## 契约来源

- INV-S4/S5 与 B2 裁决：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §2/§3(b)/§4。

## 保真 / 降级表

| 面 | 语义 | 与 Java 侧对齐差异 |
| --- | --- | --- |
| `x:` 扩展 | 前缀字符串约定 + 按前缀路由 | 损失 ≈0（XNode.java:174-175 本就是前缀约定） |
| W3C namespace / DTD | xmlns 为普通属性；DOCTYPE/声明类构造显式 `XmlUnsupported` | namespace 解析机制降级（xdef 绑定不需要） |
| CDATA | 内容并入文本（`<![CDATA[…]]>` → Text） | CDATA/文本区分降级为文本 |
| looseMode | 显式 `XmlOptions.loose`（EOF 自动闭合/裸 & /裸属性值） | AI 生成容错的具体规则重定义，范围显式声明 |
| xml:space | preserve 继承逐字保留；否则纯空白丢弃 | 显式选项化 |
| DOM 编辑面（split/ext/jpath/父指针） | 不在本 WI | 推迟（B3 裁决），配置消费只需树构建 + 读取 |
| xdef/xmeta 声明式绑定 | 不在本 WI | 后续 meta-model WI |
