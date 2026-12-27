// nop-xpath

`entropy-cloud/nop-xpath` 是 nop 平台 MoonBit 移植的 XPath 子集求值 +
XT 树转换 module（moon.work 第 22 member）。

上游来源：`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xpath/`
（41 文件：adapter/ evaluator/ operator/ parse/ selector/ 子目录 +
IXPathContext/IXPathEvaluator/IXPathElementSelector/IXPathOperator/
IXPathValueSelector/DefaultXPathContext/DefaultXPathProvider/XPathHelper）
+ `io/nop/xlang/xt/`（62 文件：IXTransform/IXTransformContext/
IXTransformRule + core/ loader/ model/ rules/；rules/ 14 文件 = 1 抽象
AbstractSelectorRule + 13 具体规则类）。只读探针逐文件核实；探针时点
worktree `nop-entropy-master` HEAD =
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（ISS-0045 钉）。

## 包布局（`source = "src"`）

- `path`（`entropy-cloud/nop-xpath/path`）：INV-P1/P2——XPath 子集
  AST + 解析 + 求值（XNode 树，链式父承载）。边界清单见下。
- `xt`（`entropy-cloud/nop-xpath/xt`）：INV-X1——XT 规则引擎（规则表
  `Array[(pattern, transform)]` + 递归重写 + 落地指令子集）。

依赖方向：`xt` → `path` + nop-serialization（XNode）+ nop-xlang（expr
求值）+ nop-core（Value 值域）；`path` → 同上三 module。四后端可用。

## XPath 子集边界清单（Draft Review 约束③，钉定）

支持的语法面：

| 形 | 语义 | 上游对齐 |
| --- | --- | --- |
| `/a/b` | 绝对路径（根起算） | RootSelector + ChildEvaluatorSelector |
| `a/b` | 相对路径（当前节点起算） | 同上（无 RootSelector） |
| `*` | 任意子元素 | AnyChildSelector |
| `.` | 当前节点 | CurrentNodeSelector |
| `..` | 父节点（根上显式 PEval 拒） | ParentSelector |
| `//a` | 级联：自身 + 全部后代递归 | CascadeSelector |
| `[i]` | 下标谓词（0 起下标） | ChildIndexSelector（CollectionHelper.getByIndex） |
| `[@attr]` | 属性存在谓词 | ChildEvaluatorSelector + ExprEvaluator（attr 面） |
| `[@attr='v']` | 属性相等谓词 | 同上 |
| `[expr]` | 表达式谓词，**表示委托 nop-xlang::Expr**（节点绑定环境 node/tag/text） | ChildEvaluatorSelector（IMatchEvaluator） |
| `a \| b` | 并集（分支结果拼接） | MultiXPathSelector |
| `@attr` | 终端算子：属性值 | AttrOperator |
| `text()` | 终端算子：文本 | TextOperator |
| `value()` | 终端算子：节点值 | ValueOperator |
| `tag()` | 终端算子：标签名 | TagOperator |

**边界声明一**：上游谓词面是任意 xlang 表达式（`XPathExprParser` +
`XLangCompileTool` 编译）——比本实现宽；本包 `[expr]` 的*表示*委托
nop-xlang::Expr，但*文本*形仅投影子集（字面量/变量/一元比较/括号，
`parse_expr_text`）；完整 xlang 文法 = xlang 编译器面，Deferred。
**边界声明二**：Evidence §6 草图遗漏 Parent/Current/Union 三步且把
Descendant 记为 `//`——本实现以实测上游 selector 族为准（`//` =
CascadeSelector 递归自身+后代）。

显式不支持（fail-loud，非静默）：

- 轴语法 `axis::name`（ancestor/following 等全轴）→ `PUnsupported`；
  全轴与函数库 = Deferred。
- `$name` 命名算子与其余终端算子（html()/innerXml()/outerXml()/
  identity 等注册表面）→ `POpUnknown`（上游
  ERR_XPATH_UNKNOWN_OPERATOR 同形）。
- 语法违例 / 根上 `..` → `PSyntax` / `PEval`。

## XT 13 指令表（Draft Review 约束②，逐项标注）

| 指令（上游规则类） | 状态 | 本实现 |
| --- | --- | --- |
| If（IfRule） | **landed** | `RIf` 条件真 → then 规则 |
| Choose（ChooseRule，when·otherwise） | **landed** | `RChoose` 首个真 when + otherwise |
| Each（EachRule） | **landed** | `REach` 路径选点逐节点体规则 |
| Value（ValueRule） | **landed** | `RValue` output.setValue |
| ValueOutput（ValueOutputRule） | **landed** | `RValueOutput` 同 output.setValue 面 |
| CopyNode（CopyNodeRule） | **landed** | `RCopyNode` 选中节点深拷贝追加 |
| CopyBody（CopyBodyRule） | **landed** | `RCopyBody` children 逐个深拷贝追加 |
| Script（ScriptRule） | **landed** | `RScript` 可选选点 + nop-xlang::eval 直通（WI15 缺省 evaluator 复用先例）；output 注入 XPL 联动 = Deferred |
| ApplyMapping（ApplyMappingRule） | **deferred** | 未落 |
| ApplyTemplate（ApplyTemplateRule） | **deferred** | 未落 |
| CustomTag（CustomTagRule） | **deferred** | 未落 |
| Gen（GenRule） | **deferred** | 未落 |
| Composite（CompositeRule） | **deferred** | 未落（条目内规则序列承载条目级组合） |

重写语义钉定：命中规则的节点 children = 规则产出（递归经 Each/
CopyNode/CopyBody 显式驱动）；未命中节点原样 passthrough 且 children
逐个递归重写；文本节点恒 passthrough；规则表 first-match-wins。

## 兼容性

- **XSLT 兼容 = 明确非目标**（上游 XT 亦非 XSLT 引擎）。
- 模板文法（xt.xdef 规则文件校验面，nop-xdefs `_vfs/nop/schema/`
  xt.xdef）= 校验面对接 Deferred；本 module 只承载规则表程序面。
- 上游 IXPathContext 适配器族（BeanXNodeAdapter 泛型元素面）= 单一
  XNode 落地，泛型化 Deferred。
