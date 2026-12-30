// nop-xpl

`entropy-cloud/nop-xpl` 是 nop 平台 MoonBit 移植的 XPL/XLib 模板层
module（模板 AST、XNode→AST 解析、求值/渲染引擎；moon.work 第 21 member）。

上游来源：`nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xpl/`（84 文件
契约族，只读探针逐文件核实；探针时点 worktree `nop-entropy-master` HEAD =
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）——契约面
`IXplCompiler/IXplTag/IXplTagLib/IXplTagSlot/IXplTagSlotArg/IXplTagVariable/
IXplTagAttribute/IXplTagCompiler/IXplTagBody/IXplTagReturn/IXplLibTagCompiler`
+ `XplConstants/XplTagName/XplSlotType/XplIncludeType/XplInputFormat/
XLangParseBuffer` + `impl/{XplCompiler,XplModelParser,XplTaskLoader,
XplExprParser,XplTaskResult,DefaultXLangProvider}` + `tags/`（31 文件，
`InternalTagCompilers` 注册表）+ `output/`（7 文件）+ `loader/`（3 文件）+
`xlib/` + `utils/`。**AST 重建模裁决（Draft Review 约束②）**：上游
`XplModelParser` 实为编译到生成代码（非解释树），本 module 语义对齐
`XplCompiler` 的标签/槽位/属性面（`XplTagName`/`xpl:slot`/
`xpl:slotScope`/`xpl:slotArgs`/`ATTR_XPL_IS` 族），不照搬 XplModelParser
产物形态。

## 包布局（`source = "src"`）

- `ast`（`entropy-cloud/nop-xpl/ast`）：INV-A1——XplModel 节点四面
  （`NText` 文本 / `NInterp` `${expr}` 插值输出 / `NTag` 标签调用 /
  `NVerbatim` `xpl:ignoreTag` 原样输出 + 属性模板段）+ 内置标签任务树
  （c:unit/c:for/c:if/c:choose·when·otherwise/c:var/c:out/c:print/
  c:break/c:continue + `TSlotDecl` slot 声明 + `TDynamic` xpl:is 动态
  标签）+ `XplTagName::parse_tag_name` 拆分面 + 内置面钉定
  `is_builtin_tag`。表达式表示 = `nop-xlang::Expr` 直承（不另造表达式
  AST）。
- `parse`（`entropy-cloud/nop-xpl/parse`）：INV-P1~P4——`XplError`
  suberror（PSyntax/PUnsupportedTag/PEval/PSlot）+ XNode→AST 解析
  （文本插值扫描 `${...}`、逐内置标签属性校验、xlib 声明解析）+ 表达式
  文本子集解析器（`parse_expr_text` → `nop-xlang::Expr`；解析属本包，
  **求值属 nop-xlang**）。xlib 面为声明 only（IXplTagLib/IXplTagAttribute/
  IXplTagSlot 投影）；标签实现本体 = 注入注册，本期仅内置 c: 族。
- `exec`（`entropy-cloud/nop-xpl/exec`）：INV-E1/E2——注入
  `ExprEvaluator` 契约（缺省 `XlangEvaluator` = `nop-xlang::eval` 直通，
  不另造迷你求值器）+ 父链 `Scope`（c:for 循环变量/index 子作用域遮蔽）
  + c: 族任务执行 + 命名 slot 机制（`SlotImpl` 注入 + slotScope 绑定）
  + 输出面（escape xml/none）+ **孤儿 impl**
  `impl TemplateRenderer for XplRenderer`（Draft Review 约束④ a 案：
  本 module import nop-codegen 无环；codegen `generate` 渲染参数传入
  `XplRenderer` 即换装 XPL 执行面，WI14 `MinimalRenderer` 降级缺省可
  替换）。

依赖方向：`parse` → `ast` + nop-serialization（XNode）+ nop-xlang
（Expr 表示）；`exec` → `parse` + `ast` + nop-serialization + nop-xlang
（缺省 evaluator）+ nop-core（Value 值域）+ nop-codegen（render 契约
孤儿 impl）。四后端可用。

## 保真/降级表（上游 xpl 面逐项 owner 归属）

| 面 | 上游机制 | 本 module 归属 | 判定 |
| --- | --- | --- | --- |
| 循环标签 | `c:for`（var/items/index/begin/end/step 六属性；items 与 begin/end 互斥 = ForTagCompiler 校验） | `parse` 逐属性校验 + `exec` 列表/闭区间步进双形态 + 子作用域遮蔽 | ✅ 本期落地面（**c:foreach 上游不存在**，Draft Review 约束①） |
| 表达式求值 | XLang 编译器 + `IEvalAction.invoke` | 注入 `ExprEvaluator` 契约；缺省 = `nop-xlang::eval` 直通（`XlangEvaluator`）；WI7 增量：属性表达式 `${expr}` 剥壳形 + 数组字面量 `[...]`（nop-xlang `EList`→VList）+ 调用后缀 `f(args)`（ECall）解析面 | ✅ 注入契约（完整 XLang/XScript 编译器本体 = xlang 面，不重复承载） |
| 内置标签面 | `InternalTagCompilers` 注册 24 c:/macro: 编译器 | 执行面钉定 11 内置（c:unit/c:for/c:if/c:choose·when·otherwise/c:var/c:out/c:print/c:break/c:continue）；未知标签 → 显式 `XplError::PUnsupportedTag` | ✅ 钉定子集（Draft Review 约束③） |
| c:script/macro:*/c:import/c:try/c:return/c:throw/c:ast/c:predicate/c:collect/c:iif/c:assign/c:check/c:ignore/c:log/c:while | 编译器专属面（宏展开/宿主语句族） | **不落**——超出钉定面 → `PUnsupportedTag` 显式报错（parse/exec 单模型主面不变） | ⬇ 后续 WI / 显式不支持 |
| c:include（gen 通道） | `InternalTagCompilers` c:include + XCodeGenerator 模板目录渲染链 | **WI7 gen 通道面内落**（`src/gen`：c:include 按包含文件相对路径解析内联，含循环包含 fail-loud）；parse/exec 单模型主面仍 `PUnsupportedTag`（通道面归属见 owner doc §11.2） | ✅ gen 通道面（WI7） |
| xlib 自定义标签实现 | `IXplTag.getTagCompiler` + 注入注册（`IXplTagLib`） | 声明面解析 only（`parse_xlib`：attrs/slots）；实现本体 = 注入注册（本期仅内置 c: 族执行面） | ✅ 声明面 / ⬇ 实现注入后续 |
| slot 机制 | `xpl:slot` 属性 + `XplSlotProcessor` + slotType node/renderer | 命名 slot 最小面：`TSlotDecl` 声明点渲染注入 `SlotImpl`（slotScope 变量按名绑定，缺名 VNull）；缺失实现 → `PSlot` fail-loud | ✅ 最小落地（named slots） |
| slot extends/gen-extends 合并 | xlib 继承合并算法 | **不落**——Deferred（计划裁决行） | ⬇ Deferred |
| 宏标签 | `macro:*` 五编译器 | **不落**——Deferred（计划裁决行） | ⬇ Deferred |
| xpl:is 动态标签 | `ATTR_XPL_IS` 属性表达式（XplCompiler:186 `parseAttrTemplateExpr` 同源） | `TDynamic`：求值字符串标签名 → 替换 tag 重入 parse 重派发（`xpl:is` 自身剥除防环） | ✅ 本期落地面 |
| xpl:ignoreTag + 属性模板 | `ATTR_XPL_IGNORE_TAG` + `parseAttrTemplateExpr` | `NVerbatim` 原样输出 + `AttrSeg`（`{expr}`/`${expr}` 段求值） | ✅ 本期落地面 |
| 输出面 | `output/`（Text/Node/Html/Xml/NoneOutputTagCompiler + OutputModelHandlers） | escape xml/none 双模式（`c:out` 缺省 xml = OutTagCompiler 缺省；`c:print`/插值 = none 直出） | ✅ 最小投影 |
| `${'$'}` 转义决策表 | XPL 求值 vs 前端求值双语境（guide §决策表） | XPL 语境：`${'$'}` = 合法插值求值 `"$"`，随后 `{` 为普通文本（`parse_text_segments` 扫描 + nop-xlang 求值）；前端求值语境 = 浏览器面降级 | ✅ XPL 语境 / ⬇ 前端语境降级 |
| XGen 文件级编排 | `.xgen` = XplModel + `xpl.invoke`（codegen 面） | **不落**——WI14 nop-codegen 已承载（`generate` 注入 `TemplateRenderer`；本期 `XplRenderer` 即换装实现侧） | ✅ 对偶完成 |
| 模板装载 | `loader/XplModelLoader`（html/none 三装载器） + `XplTaskLoader` 资源装载 | 文本入口 `parse_model_text`（良构 XML 形）；资源/VFS 装载 = 宿主面（消费方经 loader 注入） | ⬇ 宿主面 |
| gen 通道模板目录渲染 | `KernelCliGenCommand` + `TemplateFileGenerator`（`.xgen`/`.xrun` 执行、非模板逐字节复制、`@` 忽略、空产物删除、html 输出模式 prolog） | **WI7 gen 通道面**（`src/gen` `render_gen_dir`：内存文件树等价承载同一分发语义；`.xrun` 非空产物显式拒绝 `not-allow-output` 形） | ✅ WI7 落地（runner adapter 薄壳消费，owner doc §11.1/§11.3） |
| XplModelParser 产物形态 | 编译到生成代码 | **不映射**（Draft Review 约束②重正）——AST 为本 module 重建模，语义对齐 XplCompiler 面 | ⬇ 重建模 |

## 教义核查清单（复审用）

- 四 import 真实使用：nop-core（Value 值域）；nop-serialization（XNode
  解析入口 `xnode_from_text`/`XElem` 树面）；nop-xlang（`Expr` 表示 +
  缺省 `eval` 求值器）；nop-codegen（render 契约孤儿 impl，无环）。
- 探针 HEAD 钉（ISS-0045）：`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`。
- moon.work 第 21 member；Nop 侧与既有 module 零触碰。

- `c:for` items=VNull 时零迭代宽松缺省（语义见 exec 源注记；WI19 审核 F-5 补披露）。
