# 前端渲染管线：Flux / AMIS / View 与 Page DSL

> 何时读我：要理解 Nop 的页面如何从 `view.xml` 生成 Flux JSON、要改页面/布局/取数 DSL，或评估“页面生成编译器”能否移植到 MoonBit 时。
> 证据：`~/app/nop-entropy/docs-for-ai/02-core-guides/{frontend-rendering-pipeline,flux-rendering,amis-rendering,view-and-page-customization,layout-syntax-reference,page-dsl-pattern-catalog}.md`。`[S]` 官方文档。

## 1. 管线总览

```
XView 模型:  {module}/model/{Entity}/{Entity}.view.xml   （手写 owner）
    │  页面组装: page.yaml
    │    x:gen-extends: <flux-web:GenPage view="..." page="main" xpl:lib="/nop/web/xlib/flux-web.xlib"/>
    ▼
Flux 渲染管线: flux-web.xlib + flux-control.xlib
    │  输出 Flux JSON Schema
    ▼
nop-chaos-flux（浏览器，TS/React 渲染器）
```

关键事实 `[S]`：

- **Flux 是默认且唯一受支持的渲染框架**（`nop.web.render-mode` 默认 `flux`）。AMIS 渲染已 deprecated，存量 AMIS 模型经 NormalizeAction 规范化。
- Flux 管线消费与 legacy AMIS **完全相同的 `view.xml` 模型**，只是输出不同框架的 JSON。
- `@query:` / `@mutation:` 等取数前缀由 Flux 管线经 NormalizeAction 自动规范化，书写时无需区分框架。

## 2. 页面定制规则

`view-and-page-customization.md` 的默认结论 `[S]`：

1. 页面结构优先从 XView 的 `view.xml` 理解。
2. 生成物通常在 `_gen/` 下；日常定制优先改**非下划线** `view.xml` / `page.yaml`。
3. 视图层改动仍优先遵守 Delta 思路，而不是复制整份生成页面。
4. 影响字段显示、表单布局、按钮、CRUD 结构时，优先改 XView 而不是先写框架 JSON。

## 3. Form Layout DSL（`<form><layout>` 的文本语法）

`layout-syntax-reference.md` 是权威参考 `[S]`。最小示例：

```xml
<form id="edit">
    <layout>
        userName[用户名] status[状态]
        email[邮箱] phone[电话]
    </layout>
</form>
```

支持：`*` 必填、`@` 只读、`!` 隐藏标签、跨列、字段分组、折叠、Tab、查询运算符配置。AMIS 与 Flux 的属性命名有差异（`requiredOn`、`readonlyOn`、`clearValueOnHidden`、`initFetch` 等），以 Flux 为准。

## 4. 页面 DSL 模式目录

`page-dsl-pattern-catalog.md` 不是基础教程，而是“仓库里真实存在的复杂配置模式，应该先抄哪一类结构”。原则 `[S]`：

1. 普通 CRUD 改动先看 `view-and-page-customization.md`。
2. 需要 form layout 语法看 `layout-syntax-reference.md`。
3. 复杂页面拼装再来模式目录找现成模式。
4. 优先复用已有 DSL 模式，不要手搓大段框架 JSON。

## 5. 为什么这对 MoonBit 有意义

**页面生成管线是一个编译器**：XView AST（XML）→ 语义校验 → Flux JSON AST（JSON/YAML）。这类“解析 + 变换 + 代码生成”正是 MoonBit 的强项，而且它完全可以在浏览器之外测试：

- 输入：`view.xml` + `page.yaml` + 配置
- 输出：Flux JSON（golden 文件对比）
- 错误：结构化诊断（路径 + 消息）

浏览器渲染（React/DOM/CSS）留在 TS，不需要也不应该迁。

## 6. MoonBit 映射

| Nop/Java | MoonBit |
| --- | --- |
| XView 模型（XML） | `enum ViewNode { Form(...); Grid(...); Field(...) }` |
| `view.xml` 解析 | 复用 XML 解析（`../02-language/strings-bytes-json-xml.md`） |
| page.yaml 解析 | YAML 解析（宿主或库） |
| GenPage / xlib 渲染 | 递归函数 `fn render(node : ViewNode, ctx : RenderContext) -> Json` |
| XPL 动态片段 | 子集解释器或函数值 |
| NormalizeAction | 纯函数 normalize pass |
| Flux JSON Schema | `Json`（已有）或强类型 `FluxNode` enum |
| 浏览器渲染器 | 不移植（TS/React） |

设计草图：

```moonbit
///|
pub(all) enum FluxNode {
  Page(title~ : String, children~ : Array[FluxNode])
  Form(id~ : String, fields~ : Array[FluxField])
  Table(source~ : String, columns~ : Array[String])
  Action(name~ : String, api~ : String?)
}

///|
pub fn generate_page(view : ViewNode, page : PageConfig) -> FluxNode raise PageError {
  // 1. 解析 XView 节点
  // 2. 应用 layout DSL（字段顺序、必填/只读/隐藏、分组、Tab）
  // 3. 绑定取数/动作（@query:/@mutation: → api）
  // 4. normalize（默认值、兼容别名）
  // 5. 生成 FluxNode
  ...
}
```

## 7. 移植建议

| 部分 | 结论 |
| --- | --- |
| XView / page.yaml 模型与解析 | ✅ 移植 |
| layout DSL 解析 | ✅ 移植（小型文本 DSL，见 `../01-parsing/parser-walkthrough.md`） |
| 取数/动作绑定与 NormalizeAction | ✅ 移植（纯变换） |
| Flux JSON 生成 | ✅ 移植（golden 对比） |
| xlib 模板/XPL 动态部分 | 中（先支持静态属性，再扩子集） |
| React 渲染器、DOM、CSS、路由、AMIS legacy UI | ❌ 不移植 |

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 MoonBit 里重写 React 渲染器 | 只做页面生成 kernel |
| 手改 `_gen/` 页面 | 改非下划线 view/page 或 Delta |
| 把 layout DSL 当 XML 解析 | 它是独立的文本 DSL |
| 直接拼框架 JSON 字符串 | 先建 AST 再序列化 |
| 忽略 AMIS/Flux 属性差异 | 以 Flux 为准 |
| 迁移只改页面不改消费端 | 同步 E2E 谓词/渲染器 key/打包配置 |

## 9. 证据

- `~/app/nop-entropy/docs-for-ai/02-core-guides/frontend-rendering-pipeline.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/flux-rendering.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/amis-rendering.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/view-and-page-customization.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/layout-syntax-reference.md`
- `~/app/nop-entropy/docs-for-ai/02-core-guides/page-dsl-pattern-catalog.md`
- nop-chaos-flux 前端：`../04-porting/ts-react-to-moonbit.md`
