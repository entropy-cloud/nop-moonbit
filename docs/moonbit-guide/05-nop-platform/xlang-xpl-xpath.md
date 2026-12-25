# XLang / XPL / XPath / XT Transform 深挖

> 何时读我：要写/改 `.xpl`、`.xlib`、`.xrun`、`.xgen` 模板，遇到 `${}` 转义问题，或要移植 XPath 子集与 XT 树转换时。
> 证据：`~/app/nop-entropy/docs-for-ai/02-core-guides/{xlang-and-xpl-basics,xpl-escaping-reference,xpath-and-xtransform}.md`。`[S]` 官方文档。

## 1. 四类文件先分清

`xlang-and-xpl-basics.md` 的开篇问题就是：遇到 `.xpl`、`.xlib`、`.xrun`、`.xgen` 时怎么快速理解角色。默认结论 `[S]`：

| 文件 | 角色 |
| --- | --- |
| `.xpl` | XPL 模板（页面/片段） |
| `.xlib` | 标签库（定义可复用标签） |
| `.xrun` | 可执行脚本 |
| `.xgen` | 代码生成模板 |
| XScript | 内联脚本（类 JS 语义） |

## 2. 基础语法（常用）

- **文本输出模板**：普通文本 + `${expr}`。
- **循环 / 条件**：XPL 标签。
- **原样输出**：`c:print`。
- **动态标签**：`xpl:is`。
- **内联脚本 / XScript**：支持 `try/catch/finally`（JS 语义）。
- **删除属性**：`delete`。
- **XScript 中嵌入 XPL**：`` xpl`...` `` 模板字面量。

## 3. 转义（最容易出错的地方）

`xpl-escaping-reference.md` 的核心问题 `[S]`：XPL 模板和前端框架（Flux、legacy AMIS）**都用 `${expr}`**，前者服务端求值，后者浏览器求值。当 XPL 用来**生成**前端代码时必须转义。

一句话规则：**在 Xpl 上下文里想输出一个给浏览器用的 `${id}`，写 `${'$'}{id}`。**

按文件类型 × 上下文：

| 位置 | 怎么写 |
| --- | --- |
| `.view.xml` 主体（非 XPL） | 直接 `${id}` |
| `.view.xml` 的 `<x:gen-extends>` / `<x:post-extends>`（XPL） | `${'$'}{id}` |
| `.view.xml` 的 `<gen-control>`（XPL-xjson） | 见决策表 |
| `.xpl` / `.xlib` 模板（XPL） | `${'$'}{id}`（若要传给前端） |
| `.xgen` 代码生成模板（XPL） | `${'$'}{id}` |
| `.page.yaml` 的 `x:gen-extends:`（XPL 字符串） | `${'$'}{id}` |
| `.page.yaml` 主体（JSON） | 直接 `${id}` |

发现 `_gen/` 文件转义有误时，不要手改生成物：修源模板/模型后重新生成。

## 4. XPath 子集

`io.nop.xlang.xpath` 是平台内建的简化 XPath 选择器 `[S]`：

- 支持基本路径、谓词、取值 operator（路径最后一段）、内置变量。
- 有明确的不支持清单（边界）。
- 与 XT Transform 的 `xpath` 属性共用同一套语法与实现。

MoonBit 侧：XPath 子集就是一棵树上的查询 AST + 求值，完全可移植（XML 树模型见 `../02-language/strings-bytes-json-xml.md`）。

## 5. XT Transform

`io.nop.xlang.xt` 是类 XSLT 的声明式 XML 树转换 DSL（schema `xt.xdef`）`[S]`：

- 文档结构：规则 + 指令。
- 13 个规则指令实现类。
- `xt-expr` / `xt-value` 表达式。
- 执行模型：输入树 → 规则匹配 → 输出树。
- 错误码清单。

这又是一个纯树重写算法，与 Delta 合并同族但语义不同。

## 6. MoonBit 映射

| Nop/Java | MoonBit |
| --- | --- |
| XPL 模板 | `enum XplNode { Text(String); Expr(String); Tag(name, attrs, children); If(...); ForEach(...) }` |
| XPL 求值 | `fn eval(node : XplNode, ctx : EvalContext) -> String raise` |
| XScript | 子集解释器（或函数值），不追求完整 JS |
| `${}` 转义 | 按上下文查表的纯函数 `fn escape(context : Context, expr : String) -> String` |
| XPath 子集 | `enum XPath { Child(name); Descendant(name); Predicate(...) }` + `query(tree, path)` |
| XT Transform | 规则表 `Array[(Pattern, Transform)]` + 递归重写 |
| xlib 标签库 | `Map[String, (Array[XNode], EvalContext) -> XNode]` |

设计草图（转义是上下文驱动的状态机）：

```moonbit
///|
pub(all) enum XplContext {
  PlainXml   // 非 XPL 主体
  XplBody    // XPL 模板
  GenControl // XPL-xjson
  JsonBody   // page.yaml 主体
}

///|
/// 返回要写进源文件的文本（不是浏览器最终看到的文本）。
pub fn escape(context : XplContext, expr : String) -> String {
  match context {
    XplBody | GenControl => "${'$'}{" + expr + "}"   // 源文本：${'$'}{id}
    PlainXml | JsonBody => "${" + expr + "}"          // 源文本：${id}
  }
}

///|
test "escape produces source text" {
  assert_eq(escape(XplBody, "id"), "${'$'}{id}")
  assert_eq(escape(PlainXml, "id"), "${id}")
}
```

（`$` 在 MoonBit 字符串里没有特殊含义，插值只认 `\{...}`；上面的函数返回“要写进源文件的文本”，断言已在 probe 中实测通过。）

## 7. 移植建议

| 部分 | 结论 |
| --- | --- |
| XPL 模板 AST + 求值器（文本/表达式/循环/条件/动态标签） | ✅ 高价值 |
| `${}` 转义规则 | ✅ 纯函数，最容易验证 |
| XPath 子集 | ✅ 移植 |
| XT Transform 规则引擎 | ✅ 移植 |
| XScript 完整 JS 语义 | 中（只做子集或交给宿主 JS） |
| xlib 标签库 | 中（依赖宿主能力） |

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 XPL 里直接写 `${id}` 生成前端代码 | `${'$'}{id}` |
| 手改 `_gen/` 的转义错误 | 改源模板 |
| 把 `${}` 当同一种语义 | 区分服务端 XPL 与浏览器 Flux |
| 用正则改 XPL | 解析成 AST 再生成 |
| 假设 XPath 是完整实现 | 平台是子集，查边界清单 |
| 把 XT 当 XSLT 全兼容 | 按 `xt.xdef` 与 13 个指令实现 |

## 9. 证据

- `~/app/nop-entropy/docs-for-ai/02-core-guides/xlang-and-xpl-basics.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/xpl-escaping-reference.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/xpath-and-xtransform.md`
- XLang 移植：`xlang-porting.md`
- 前端渲染：`../06-applications/frontend-rendering.md`
