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

## 10. XLang 兼容执行契约裁决（dsl:xlang，WI6）

> 何时读我：要在 MoonBit 端实现/校验 XLang 表达式与 `.xrun` 装载行为，或要判断某个 XLang 构造「支持/显式拒绝/channel-gap/Deferred」时。
> 证据基线：Nop oracle 只读探针 @ `cc59fa9ab0`（checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`）+ oracle jar `nop-kernel-cli-2.0.0-SNAPSHOT.jar` 实测（2026-12-30，probe 记录见 `docs/logs/2026/12-30-nop-dsl-compat.md`）；MoonBit 实态 = `modules/nop-xlang`（AST 子集 + `nop-core/value` 收敛语义）与 `nop-xpl/src/parse` 表达式子集解析（§6 映射表、§3 转义决策表已钉面，本节不重述）。证据等级：`[V]` = 实测命令/退出码实证，`[S]` = Nop 实名源文件锚定，`[U]` = 未探针（unverified）。

### 10.1 四态裁决表

「支持」基线 = `modules/nop-xlang/src/expr.mbt` AST 变体集 + `eval` 收敛语义；探针无法确证的项如实标 `unverified`，不推断补齐。

| 构造族 | 裁决 | Nop 侧锚 | MoonBit 实态 |
| --- | --- | --- | --- |
| 字面量（number/string/true/false/null/undefined） | 支持 | `XLangParser.g4` 字面量产生式 | `ENum/EStr/EBool/ENull/EUndefLit`；`undefined` 合一 `VNull` `[S]` |
| 算术 `+ - * / %` | 支持（收敛语义） | `XLangCommon.g4` 运算符产生式 | `EBin` 经 `VInt/VDec` 精确算术；除零 → `EDivZero`，非数值操作数 → `EBadOperand` `[S]` |
| 比较 `== === != !== < <= > >=` | 支持 | 同上 | `value_compare`/`value_eq`；不可比较 → `EBadOperand` `[S]` |
| 逻辑 `&& || !` 与三元 `?:`、`??` | 支持（短路值返回语义） | 同上 | `ELog`（短路值返回）/`ETernary`/`ECoalesce`（nullish=VNull）`[S]` |
| 成员访问 `a.b`/`a?.b` | 支持（缺属性 → VNull；非 optional 链 null base → `EUnpopulatedAccess`） | `XLangSemantics.getScopeValue` / UnpopulatedScopeAccessError 族 `XLangErrors.java` | `EMember` + `member_get` `[S]` |
| 内置函数 `IF/SUM/LEN` | 支持（样例收窄子集） | Nop builtin 函数表（完整表远大于此） | `lookup_builtin`；未知函数 → `EBadCallTarget` `[S]` |
| 标识符解析 / scope 链 | 支持（单层 Env 投影）；Nop 的 `scope-var-is-undefined` 形 = 未定义变量报错 | `XLangSemantics.getScopeValue`（`nop.err.xlang.exec.scope-var-is-undefined` @ `XLangErrors.java`（ERR_EXEC_SCOPE_VAR_IS_UNDEFINED 定义行））、`IEvalScope` 父链回溯注释 `[S]` | `EUndefinedVar`（无父链，Env 单层；MoonBit 侧无 scope-var/identifier 两级区分——见 10.2 偏差 D-3） |
| 位运算/正则字面量/`new`/函数定义/完整 XScript 语句面 | 显式拒绝（宿主降级声明，§7 表行） | `XLangParser.g4` 存在对应产生式（`BitNotExecutable.java` 等执行面）`[S]` | AST 无变体；构造该文本不在解析子集（`nop-xpl` parse）内 → 解析面拒绝；求值面无入口。residual risk：MoonBit 侧无完整 lexer/parser（module map §2 表行 3 待补），文本级"显式拒绝"以 `nop-xpl` `XplError::PSyntax`/`PUnsupportedTag` 承载，覆盖度未逐 token 断言 `[U]` |
| 宿主函数调用 / Java 类引用 / import | 显式拒绝 | `XLangErrors.java` import/函数族错误码 `[S]` | `EBadCallTarget`（内置表外一律拒绝，不静默）`[S]` |
| `c:*` 标签词汇（c:unit/for/if/choose/var/out/print/break/continue/script 等） | 支持（MoonBit 端经 `nop-xpl` exec 面交付的子集）；`.xrun` 装载通道 reject face 支持（runner adapter，WI6 Phase 2） | `InternalTagCompilers.java` static 块注册表实数 29 条 = 24 条 `c:*`（含 c:break）+ 5 条无条件 `macro:*`（超出 MoonBit 求值子集的标签 → 端侧显式拒绝；`.xrun` 装载通道词汇按 29 条全表裁决）`[S]` | `nop-xpl` exec 标签子集 + 未知标签 `XplError`；`.xrun` validate reject face 见 `nop-compat/runner` adapter（`dsl:xlang` `xlang.validate`）`[V]` |
| 动态标签 `xpl:is` | Deferred（MoonBit 端未实现该属性路由） | `XplConstants.java` `ATTR_XPL_IS` 常量、`xpl.xdef` 头注释「类似于 vue 框架的 is 属性，用于动态指定标签名」`[S]` | 无对应实现；不宣称支持 `unverified→Deferred` |
| 模板字面量 `` xpl`...` `` | Deferred | `XLangLexer.g4` `TemplateStringLiteral` 产生式（double-backtick 转义）`[S]` | 无对应实现（§2 内联脚本面宿主降级声明） |
| `.xrun` 未知根标签（xpl 装载通道） | 支持（reject face 确定性可执行） | 实测：`java -jar nop-kernel-cli-2.0.0-SNAPSHOT.jar validate bad-root.xrun` → exit 1、`[FAIL]`、`nop.err.xlang.xpl.not-allow-unknown-tag`（`XLangErrors.java`（ERR_XPL_NOT_ALLOW_UNKNOWN_TAG 定义行））；fileType `xrun` → `NoneXplModelLoader`（`xpl.register-model.xml` registry dump 实测）`[V]` | runner adapter `xlang.validate`：未知根标签 → `{exitCode:1, files:[{file,status:"FAIL"}], summary}` `[V]` |
| `.xrun` 未知标签属性 | 支持（reject face 确定性可执行，allowedNames=[lang,args,returnType]） | 实测：`validate bad-attr.xrun` → exit 1、`nop.err.xlang.xpl.unknown-tag-attr`、日志「允许的属性为[lang, args, returnType]」（`XLangErrors.java`（ERR_XPL_UNKNOWN_TAG_ATTR 定义行） ARG_ALLOWED_NAMES；属性名常量 `XplConstants.java` `LANG_NAME`/`ARGS_NAME`/`RETURN_TYPE_NAME` 常量）`[V]` | 同上，双错误码逐 case 对号 `[V]` |
| `.xrun` 合法 `<c:script>` 形（如 `lang="xpl"` + xmlns 声明） | 支持（装载接受正例对照） | 实测：合法形 → exit 0、`[OK] good.xrun`、`Validation completed: All 1 file(s) passed.` `[V]` | runner adapter 合法形 → `{exitCode:0, ...}` 接受 `[V]` |
| 求值成功外部通道（`xlang.evaluate` active case） | channel-gap | quarkus `nop-cli-2.0.0-BETA.1.jar`（实测存档 @ oracle checkout）：求值成功 exit 0/stdout 0 字节/`-o` 不落产物（driver `nop-compat/suite/drivers/dsl/xlang.md` §b 冻结实测记录）`[S]` | `xlang.evaluate` 维持 `not-run(missing-capability)`，gate=ISS-0054 item 1（人类批准未获）；无 active 求值 case 期间不宣称求值兼容 |
| null 传播 / 类型转换 | 支持（收敛投影） | `String`/数值转换边界经 `ConvertExecutable.java` 等（Java 侧完整转换器表未逐项探针）`[U]` | `to_disp` 拼接投影 + 无 JS `Number()` 强转（非数值 → `EBadOperand`）；Java 侧逐类型转换边界未逐项对账，标 `unverified` |

### 10.2 与 Nop 参考语义的已知偏差清单

| # | 偏差 | 依据 | 登记位置 |
| --- | --- | --- | --- |
| D-1 | JS double → `VInt(Int64)`/`VDec(Dec)` 精确算术；JS Infinity/浮点溢出不进投影 | `modules/nop-xlang/src/expr.mbt` 头注（module map §4 方案① INV-L6）+ `EDivZero` 除零裁决 | 本节 + `expr.mbt` INV 注记 |
| D-2 | `undefined` 与 `null` 合一 `VNull`；缺属性访问结果同样投影 `VNull` | 同上（`EUndefLit → VNull`、`member_get` 缺属性 → VNull） | 本节 |
| D-3 | 变量解析为单层 `Env`，无 Nop 的 scope 链/`scope-var` 两级形态；错误族收敛 `EUndefinedVar`，不复刻 `nop.err.xlang.exec.scope-var-is-undefined` 码文本 | `expr.mbt Env` struct（scope.ts resolve 最小面声明） | 本节 |
| D-4 | 非数值算术操作数报错（`EBadOperand`），不做 JS `Number()` 强转 | `expr.mbt` §4 算术收敛语义声明 | 本节 |
| D-5 | 内置函数表收窄为 `IF/SUM/LEN`（Nop 完整内置表未对账） | `lookup_builtin` 样例收窄声明 | 本节；扩表走后续 WI |

### 10.3 通道与声明纪律

- `dsl:xlang` 求值面在确定性外部通道出现前为 channel-gap（driver `nop-compat/suite/drivers/dsl/xlang.md` §b/§d 冻结口径）：**无 active 求值 case 期间不宣称求值兼容**；扩展通道 = Nop 参考实现代码变更，gate=ISS-0054 item 1（人类批准未获）。
- 本节裁决表是执行契约，不是兼容性宣称：`[V]` 行以冻结 case + runner adapter 契约向量为证据；`[U]` 行不得被下游引用为「已验证」。

## 11. XPL 模板渲染兼容执行契约裁决（dsl:xpl，WI7）

> 何时读我：要在 MoonBit 端实现/校验 `xpl.render` gen 通道行为（模板目录渲染、产物捕获、渲染失败形态），或要判断某个 XPL 渲染构造「支持/显式拒绝/channel-gap/Deferred」时。
> 证据基线：Nop oracle 只读探针 @ `cc59fa9ab0`（checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`）+ oracle jar `nop-kernel-cli-2.0.0-SNAPSHOT.jar` 实测（2026-12-30，probe 命令/输出记录见 `docs/logs/2026/12-30-nop-dsl-compat.md`；探针工作区 gitignored `_tmp/wi7-probe/`）；4 份冻结 case（`nop-compat/suite/cases/dsl/xpl/`）的 case.json/expected/checks-README 全读并逐条对照本表。`${}` 转义决策表引 §3、dsl:xlang 四态裁决与 D-1~D-5 偏差引 §10，本节不重述。证据等级：`[V]`/`[S]`/`[U]` 同 §10。

### 11.1 gen 通道全链实名锚

- 命令链：`KernelCliGenCommand`（`nop-kernel/nop-kernel-cli/src/main/java/io/nop/kernel/cli/commands/KernelCliGenCommand.java`，`@CommandLine.Command(name="gen")`）→ `renderTemplate`（`-t <name>=/tpl` 前缀映射为输出子目录 → `new XCodeGenerator(tplResource.getStdPath(), targetPath).execute("/", scope)`）→ `XCodeGenerator extends TemplateFileGenerator`（`nop-kernel/nop-codegen/src/main/java/io/nop/codegen/XCodeGenerator.java`，class 声明行 extends TemplateFileGenerator）`[S]`。
- `-i`/`-P` 注入：`-i` JSON → `scope.setLocalValues(map)`（KernelCliGenCommand `--input` 分支）；`-P` dynamicParams → 逐键 `scope.setLocalValue`（后写）→ **`-P` 覆盖同键 `-i`** `[S]`；实测：`gen -i '{"who":"from-input"}' -Pwho=from-pair` → 产物 `from-pair`，exit 0 `[V]`。两者均为 scope 局部变量（等价于 MoonBit 端根 Scope 注入）。
- 模型装载：已注册类型（xdef/xmeta/xlib）→ `codeGenModel` 局部变量；未注册仅 `LOG.warn` 不阻断（KernelCliGenCommand 模型分支）`[S]`。
- 文件分发：`TemplateFileGenerator.isTplFile` = `.xgen`/`.xrun` 后缀（isTplFile 定义行）→ XPL 执行；非模板文件 `resource.saveToResource` **逐字节复制**（renderTemplate copy 分支 + `nop.tpl.copy-file` 日志面）`[S]`；实测 `.xpl`/`.txt` 复制件 sha256 与源逐字节一致、exit 0 `[V]`。目标文件名剥 `.xgen` 后缀（processTpl 仅剥 `XGEN_FILE_SUFFIX`）`[S]`。
- `@` 前缀忽略：`shouldIgnoreTpl` = 文件名 `startsWith("@")` `[S]`；实测 `@skipme.txt` 不进产物 `[V]`。
- 空产物删除：`remove-empty-resource` 分支（renderTemplate text<=0 → deleteTargetResource）`[S]`；实测 `<c:out value="${''}"/>` 模板 → 产物 `out/empty` 落盘后被删、`find output` 0 文件 `[V]`。
- `.xrun` 在 gen 通道：执行 + 输出丢弃（renderTemplate `DiscardOutputStream` 分支，源注释「xrun文件表示忽略其直接输出内容」）`[S]`；实测 `.xrun` `<c:log info=…/>` → exit 0、无该文件产物 `[V]`；`.xrun` 内文本输出 → **显式拒绝** exit 1、`nop.err.xlang.xpl.not-allow-output`（outputMode=none，`XLangErrors` not-allow-output 族）`[V]`（open question 4 裁决行）。
- 输出模式：`xpl.register-model.xml`（`nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/registry/`）：`xpl`/`xgen` → `HtmlXplModelLoader`（`XLangOutputMode.html`）、`xrun` → `NoneXplModelLoader`（none）`[S]`。
- errorCodes 提取链：driver §b 冻结「命令输出按 `errorCode=<token>` 确定性提取去重」；实测两失败 case 的 stdout/stderr 均含 `errorCode=nop.err.xlang.xpl.not-allow-unknown-tag` / `errorCode=nop.err.xlang.exec.scope-var-is-undefined`，exit 1、0 产物 `[V]`。两码实名定义行：`XLangErrors.java` ERR_XPL_NOT_ALLOW_UNKNOWN_TAG（定义行）、ERR_EXEC_SCOPE_VAR_IS_UNDEFINED（定义行）`[S]`。
- `xpl:lib` 解析：`XplCompiler.java` `ATTR_XPL_LIB`（ATTR_XPL_LIB import 行）→ `getAttrCsvSet`（getAttrCsvSet 行）逐项 `ns = XplLibHelper.getNamespaceFromLibPath(lib)` + `loadLib(...)`（loadLib 循环行）`[S]`。
- XML 声明头（open question 1 裁决）：见 11.2/11.3——driver §a「`.xgen` = text 输出模式」表述**不精确**，实测 `.xgen` element 模板产物带 `<?xml version="1.0" encoding="UTF-8" ?>\n` 头（见 11.3 表）；声明头文本形态锚 `XNode.saveToWriter` includeProlog 分支（`nop-kernel/nop-core/src/main/java/io/nop/core/lang/xml/XNode.java`，saveToWriter includeProlog 分支）`[S]`。
- 冻结 4 case oracle 实测（2026-12-30，全部逐字节命中 expected）：`render-text-loop` exit 0、`out/render` sha256 `709c9c22…` + `a1a2`、`out/tpl-text.xpl` 逐字节复制 `[V]`；`render-xml-interp` exit 0、`out/render` sha256 `527419cf…` + `<?xml…?>\n<div a="1" b="5">x</div>`（尾无换行）`[V]`；`render-error-bad-template`/`render-undefined-function` exit 1 + 单错误码 + 0 产物 `[V]`。

### 11.2 四态裁决表

「支持」基线 = `modules/nop-xpl`（ast/parse/exec 实态：11 内置 `c:` 标签 + escape xml/none 输出面 + `XplEngine::render` 单模型内存渲染，§10 交叉引不重述）+ WI7 新落 gen 通道面（模板目录装载/产物捕获，落位见偏差 D-9 与执行记录）。

| 构造族 | 裁决 | Nop 侧锚 | MoonBit 实态 |
| --- | --- | --- | --- |
| `gen <model> -t name=/tpl [-i] [-P] [-o] -F` 命令面 | 支持（MoonBit 端以 runner adapter 承载同一外部契约；无 java 进程） | 11.1 命令链 `[S]` + 4 冻结 case oracle 实测 `[V]` | `nop-compat/runner` `xpl.render` adapter：`{exitCode, errorCodes, outputs}` 信封对齐 driver §b `[V]` |
| 模板目录 VFS 挂载（`-Dnop.core.resource.dir-override-vfs`） | 支持（adapter 内存模板树等价物承载同一分发语义） | KernelCliGenCommand 经 `VirtualFileSystem.instance().getResource` `[S]` | gen 通道面以内存文件树装载，无磁盘/VFS 依赖 `[V]`（契约向量） |
| `.xgen`/`.xrun` 执行、非模板逐字节复制、`@` 忽略、空产物删除 | 支持 | 11.1 分发锚 `[S]`+`[V]` | gen 通道面逐项同语义（含 `.txt` 等任意非模板后缀复制）`[V]` |
| 产物捕获/排序/sha256/text | 支持 | driver §b 冻结（输出目录相对路径排序自动捕获）`[S]` | adapter envelope 按 file 词法序 + `sha256_hex`（复用 runner 既有 SHA-256 本地面，零重实现）`[V]` |
| `-i`/`-P` scope 注入（`-P` 胜 `-i`） | 支持 | 11.1 实测 `-P` 覆盖 `-i` `[V]` | adapter `params.input`（JSON）→ `params.pairs` 覆盖（后写胜）`[V]`（契约向量）；JSON→Value 仅标量收敛 |
| `codeGenModel` 注入（entry xdef 装载） | 显式不支持（channel-gap 注记） | KernelCliGenCommand 模型分支 `[S]` | MoonBit 无 xdef 装载器；4 冻结 case 模板均不引用 `codeGenModel`（全读依据）→ 渲染结果不受影响 `[U]` |
| `c:include src="file"` 文件解析（gen 通道） | 支持（WI7 起 gen 通道面承载；nop-xpl parse/exec 单模型主面维持 §10.1 口径不变） | `InternalTagCompilers` c:include 注册 `[S]`；冻结 2 case 经 c:include 渲染成功 `[V]` | gen 通道面：按包含文件相对路径解析内联（被包含 `.xpl` 以同 html 输出模式解析）`[V]`；落位与 README 降级表如实更新见执行记录（ruling 7） |
| XML 声明头（element 输出模板） | 支持 | 11.1/11.3 `[S]`+`[V]` | gen 通道面：模型首根为 element → 前置 prolog（偏差 D-7）`[V]` |
| `${}` 插值与转义 | 支持（XPL 语境） | §3 决策表（不重述） | `nop-xpl` parse 插值扫描 + 属性模板逐段求值 `[S]` |
| `c:for/c:if/c:choose/c:var/c:out/c:print/c:unit` 等 11 内置标签 | 支持 | §10.1 表行（不重述） | `nop-xpl` exec 子集 `[S]` |
| 未知标签 | 支持（reject face 确定性） | probe exit 1 + `not-allow-unknown-tag` `[V]` | parse `PUnsupportedTag` → D-6a 映射 `[V]` |
| 未注册函数调用（xlib 未注册面） | 支持（reject face 确定性） | probe exit 1 + `scope-var-is-undefined` `[V]`（WI4 分支 (2) 深化） | 求值 `EBadCallTarget`（`expr.mbt` ECall 内置表外 → EBadCallTarget :298）→ D-6b 映射 `[V]` |
| `.xrun` 内文本输出 | 支持（显式拒绝确定性） | probe exit 1 + `not-allow-output` `[V]` | gen 通道面 `.xrun` 非空产物 → D-6c 映射 `[V]` |
| 宏标签/`c:script`/`c:try`/`c:throw`/`c:import`（编译器专属面） | 显式不支持（延续 §10.1 口径，不重述） | §10.1 表行 `[S]` | `PUnsupportedTag` fail-loud `[S]` |
| `xpl:lib` 标签库解析 | Deferred | `XplCompiler` ATTR_XPL_LIB/loadLib `[S]` | `nop-xpl` xlib 声明 only（§10.1）；gen 通道不解析 xlib `[U]` |
| `xpl:is` 动态标签 | Deferred（§10.1 已裁，不重述） | §10.1 表行 `[S]` | exec `TDynamic` 重派发面已有（单模型）；gen 通道未逐项对账 `[U]` |
| XLib impl 模板渲染（业务模型 classpath 注册） | channel-gap | driver `xpl.md` §a 冻结不可达口径 `[S]` | 不落 case；本计划零触碰（Deferred But Adjudicated 已登记） |
| XGen 独立外部通道 | channel-gap | frozen drivers/ 目录实测无 xgen 通道 `[S]` | `.xgen` 仅为本面模板表示形；新通道 = ISS-0054 同类 gate |

### 11.3 `.xgen` vs `.xpl` 输出模式决策表（open question 1 裁决）

| 模板文件 | 装载/输出模式（实名锚） | 产物形态 | 实测 |
| --- | --- | --- | --- |
| `.xgen` | `HtmlXplModelLoader` = html 输出模式（`xpl.register-model.xml` loader 行）`[S]` | 模板根为 **element** → 产物 = `<?xml version="1.0" encoding="UTF-8" ?>\n` + XML 序列化（`XNode.saveToWriter` includeProlog 文本形态）`[S]`；模板为纯文本/标签构造 → 无 prolog 直出 `[V]` | `tpl/direct.xgen` `<div a='1' b='${2+3}'>x</div>` → exit 0 + prolog 头；`render-text-loop`（c:for 根）→ `a1a2` 无 prolog `[V]` |
| `.xpl`（模板目录内） | 不经装载器——gen 通道分发面非模板文件 → **逐字节复制**（`isTplFile` 仅 `.xgen`/`.xrun`）`[S]` | 复制件 sha256 与源一致 `[V]` | `out/tpl-text.xpl`/`out/tpl-xml.xpl`/`.txt` 复制件 `[V]` |
| `.xpl`（c:include 目标） | 经包含链以当前输出模式（html）编译执行 `[S]` | element 根 → prolog 进包含方产物（一次）`[V]` | `render-xml-interp` `out/render` `[V]` |
| `.xrun` | `NoneXplModelLoader` = none 输出模式（registry）`[S]` | 执行 + 输出丢弃；文本输出 → `not-allow-output` 显式拒绝 `[V]` | edges probe `[V]` |

**裁决**：driver §a「`.xgen` = text 输出模式的 XPL」措辞在「text 输出模式」上不精确——`.xgen` 与 `.xpl`（include 目标）同为 **html 输出模式**装载；`render-xml-interp` expected 的 `<?xml…?>` 头即 html 模式下 element 输出的 prolog 注入（exit 0 实测复现，sha256 逐字节命中 expected）`[V]`。MoonBit gen 通道面以「模型首根为 element → 前置一次 prolog」承载该形态（偏差 D-7）。

### 11.4 与 Nop 参考语义的已知偏差清单（D-6 起；D-1~D-5 见 §10.2）

| # | 偏差 | 依据 | 登记位置 |
| --- | --- | --- | --- |
| D-6 | 逐 case 错误码映射表（Coordinator ruling 6 口径：映射码仅在对应真实 MoonBit 失败类上发出，成功形态恒 errorCodes=[]；逐行锚冻结 case，不全局推断） | 见下表 | 本节 + `nop-compat/runner` adapter 映射行注释 + 契约向量 |
| D-7 | prolog 以「模型首根为 element → 前置一次 `<?xml version="1.0" encoding="UTF-8" ?>\n`」单规则承载 html 输出模式 element 形态；文本+element 混排时 prolog 位置未逐形态探针 | 11.3 表 `[V]` + Nop element 输出序列化面 `[S]` | 本节 |
| D-8 | `codeGenModel` 不注入（无 xdef 装载器）；gen 第一参数仅作通道形参承载 | 11.2 表行 `[U]`（4 case 模板不引用） | 本节 |
| D-9 | 模板目录装载 = 内存文件树等价物（无 VFS 挂载/磁盘产物）；目录枚举取词法序，Nop resource children 枚举顺序未逐项对账（冻结 case 单执行模板 + 复制件，不受排序影响） | 11.2 表行 `[V]`/`[U]` | 本节 |

**D-6 逐 case 映射表**：

| 行 | 冻结 case / 探针锚 | MoonBit 失败类 | 映射码（仅该类失败时发出） |
| --- | --- | --- | --- |
| D-6a | `dsl:xpl#render-error-bad-template`（oracle probe exit 1 `[V]`；`XLangErrors.java` ERR_XPL_NOT_ALLOW_UNKNOWN_TAG 定义行 `[S]`） | parse `XplError::PUnsupportedTag`（未知标签） | `nop.err.xlang.xpl.not-allow-unknown-tag` |
| D-6b | `dsl:xpl#render-undefined-function`（oracle probe exit 1 `[V]`；`XLangErrors.java` ERR_EXEC_SCOPE_VAR_IS_UNDEFINED 定义行 `[S]`） | 求值 `EBadCallTarget`（内置表外函数调用，经 exec `XlangEvaluator` 包装为 `PEval("expression evaluation failed: EBadCallTarget…")`，adapter 按该确定性前缀识别，契约向量双向断言：`EDivZero` 等其它 PEval 不映射） | `nop.err.xlang.exec.scope-var-is-undefined` |
| D-6c | edges probe：`.xrun` 内文本输出 exit 1 `[V]`（2026-12-30） | gen 通道面 `.xrun` 模板渲染非空产物 | `nop.err.xlang.xpl.not-allow-output` |
| D-6d | 其余失败类（XML 非良构等） | `PSyntax`/其它 `PEval` | **不映射**——exit 1 + errorCodes=[] fail-loud `[U]`（对应 nop 码族未逐项探针，不发明码） |

### 11.5 通道与声明纪律（WI7）

- XLib impl 模板渲染与 XGen 独立通道 = channel-gap（计划 Deferred But Adjudicated 段）；**无 case 通道不宣称兼容**。
- 本节裁决表是执行契约不是兼容性宣称：`[V]` 行以冻结 case oracle 实测 + runner 契约向量为证据；`[U]` 行不得被下游引用为「已验证」。
- 后续晋升触发器：ISS-0054 获批或 nop-parity-acceptance 落 XLib/XGen 可执行 case 载体（登记于计划 Deferred 段，本节仅声明）。

## 12. XRun/XT/XPath 语义契约与套件缺口登记（dsl:xt 契约面 + XPath 间接覆盖，WI8）

> 何时读我：要判断 `.xrun` 脚本执行、XT 树转换、XPath 子集求值某个构造「支持/显式拒绝/channel-gap/Deferred」，或要查 XRun/XT/XPath 三个面的套件缺口登记（carrier/gate/重开触发器）时。
> 证据基线：Nop oracle 只读 @ `cc59fa9ab0`（checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`）；冻结实测结论引 driver `nop-compat/suite/drivers/dsl/xlang.md` §b/§c 与 `xt.md` §a（WI4 冻结，本节不重做 Nop 探针、不重述其表）；MoonBit 实态 = `modules/nop-xpath/src/path`（XPath 子集）+ `modules/nop-xpath/src/xt`（XT 规则引擎）+ `modules/nop-xlang`（表达式求值，§10 基线不重读）；6 份冻结 case（2 份 `dsl:xlang` + 4 份 `dsl:xt`，`nop-compat/suite/cases/dsl/{xlang,xt}/`）的 case.json/expected/checks-README 全读逐条对照。dsl:xlang 装载 reject face 与求值 channel-gap 引 §10.1 不重述；`.xrun` gen 通道执行与 `not-allow-output` 拒绝引 §11.1/§11.2（D-6c）不重述。证据等级：`[V]`/`[S]`/`[U]` 同 §10。
> XT 计数域（显式，评审 round-1 P2-1 折叠口径）：`modules/nop-xpath/src/xt` 规则表程序面 **13 指令 = 8 landed（逐项）+ Script 的 output-XPL 联动面为 Deferred 子项（Script 指令本体 landed，仅其上游 output 注入联动不落）+ 5 指令整体 deferred（逐项）**——「13」数的是上游 `xt/rules/` 的 13 具体规则类（1 抽象 AbstractSelectorRule 之外）。

### 12.1 XRun 面（`.xrun` 脚本执行）四态裁决

`.xrun` 装载 reject face（未知根标签/未知标签属性/合法形接受）= §10.1 表行已裁，本表不重述。本表只补 gen 通道形态与求值通道缺口：

| 构造 | 裁决 | Nop 侧锚 | MoonBit 实态 |
| --- | --- | --- | --- |
| quarkus `nop-cli run <file.xrun>` 求值成功形态 | channel-gap（文本输出不可观测：exit 0、stdout 0 字节、`-o` 仅注入 `outputDir` 变量不落产物） | driver `xlang.md` §b 冻结实测（2026-12-30 复测，quarkus `nop-cli-2.0.0-BETA.1.jar`）`[S]` | 端侧无求值通道可对齐；`xlang.evaluate` 维持 `not-run(missing-capability)`，gate=ISS-0054 item 1 `[V]`（§10.1 表行同口径） |
| quarkus `run` 错误形态（如未定义函数） | 仅错误码可观测（`nop.err.xlang.exec.scope-var-is-undefined`，带时间戳日志非确定性不入 expected）——不足以构成求值 case 族 | driver `xlang.md` §b 冻结 `[S]` | 不落 case；「无 active 求值 case 不宣称求值兼容」（§10.3 纪律） |
| kernel-cli 子命令面（`gen`/`convert`/`validate`，无 run/eval） | 事实锚（求值通道缺口的根因） | driver `xlang.md` §b（`KernelMainCommand.java` 注册表 + 2026-12-30 复测）`[S]` | 无对齐面（WI9 CLI 通道面独立 work item，不吸收） |
| `.xrun` 在 gen 通道执行 + 输出丢弃、文本输出显式拒绝 | 支持（§11 已裁） | §11.1/§11.2 D-6c 行（不重述） | gen 通道面 `[V]`（WI7 契约向量） |

### 12.2 XT 面（树转换规则引擎）四态裁决

「支持」基线 = `modules/nop-xpath/src/xt`（`rule.mbt` 规则表 `XTransform.entries` + `rewrite` 递归重写 + `Output` 输出盒 + 深拷贝 `clone_node`，INV-X1）；上游对齐面 = `xlang/xt/` rules/ 13 具体规则类（README.mbt.md ISS-0045 钉）。

| 构造 | 裁决 | Nop 侧锚 | MoonBit 实态 |
| --- | --- | --- | --- |
| `xt:if`（IfRule） | 支持（程序面） | `IfRule.java`（rules/ 13 类族）`[S]` | `RIf` 条件真 → then（`rule.mbt` Rule 枚举；`xt_test.mbt` 真假两路向量）`[S]` |
| `xt:choose`（when·otherwise） | 支持（程序面） | `ChooseRule.java` `[S]` | `RChoose` 首个真 when + otherwise（`xt_test.mbt` when·when·otherwise）`[S]` |
| `xt:each`（EachRule） | 支持（程序面） | `EachRule.java` `[S]` | `REach` selectNodes 逐节点体规则（`xt_test.mbt`）`[S]` |
| `xt:value`（ValueRule） | 支持（程序面） | `ValueRule.java` `[S]` | `RValue` → output.setValue（`xt_test.mbt`）`[S]` |
| `xt:value-output`（ValueOutputRule） | 支持（程序面） | `ValueOutputRule.java` `[S]` | `RValueOutput` 同落 output.setValue 面、后写胜（`xt_test.mbt`）`[S]` |
| `xt:copy-node`（CopyNodeRule） | 支持（程序面） | `CopyNodeRule.java` `[S]` | `RCopyNode` 选中节点深拷贝追加（`xt_test.mbt` 深拷贝隔离）`[S]` |
| `xt:copy-body`（CopyBodyRule） | 支持（程序面） | `CopyBodyRule.java` `[S]` | `RCopyBody` children 逐个深拷贝追加（`xt_test.mbt`）`[S]` |
| `xt:script`（ScriptRule）本体 | 支持（程序面：可选选点 + 脚本求值经 `nop-xlang::eval` 直通，值丢弃） | `ScriptRule.java` `[S]` | `RScript`（`rule.mbt`；`xt_test.mbt` Script 向量）`[S]` |
| Script 的 output 注入 XPL 联动面 | Deferred（Script 指令本体的子项，不计独立指令） | 上游 ScriptRule output 注入面 `[S]` | `RScript` 只承载求值触发，不落 output-XPL 联动（`rule.mbt` 头注明文）`[S]` |
| `xt:apply-mapping`（ApplyMappingRule） | Deferred（整体不落） | rules/ 13 类族之一 `[S]` | 无对应 Rule 变体（`rule.mbt` Deferred 5 明文）`[S]` |
| `xt:apply-template`（ApplyTemplateRule） | Deferred（整体不落） | 同上 `[S]` | 同上 `[S]` |
| 自定义标签输出（CustomTagRule） | Deferred（整体不落） | 同上 `[S]` | 同上 `[S]` |
| `xt:gen`（GenRule） | Deferred（整体不落） | 同上 `[S]` | 同上 `[S]` |
| `xt:composite`（CompositeRule 组合） | Deferred（条目内 `Array[Rule]` 顺序序列承载条目级组合，Composite 不单列指令） | 同上 `[S]` | `RuleEntry.rules` 序列承载（`rule.mbt` 注释）`[S]` |
| xt.xdef 校验面对接（xt.xml 装载/校验） | Deferred（MoonBit 无 XT 文件加载器，README 兼容性节明文） | kernel-cli `xt.register-model.xml` fileType `xt.xml` → `xdsl-loader`（xt.md §a 冻结锚）`[S]` | 无 XT 文件加载器；4 份冻结 `dsl:xt` case 端侧 `not-run(missing-capability)`（xt.md §d 口径）`[V]`（Phase 3 口径守卫向量） |
| XT 运行时求值（apply-template 实际渲染） | channel-gap（无独立确定性外部通道） | xt.md §a 冻结通道裁决 `[S]` | 程序面单测（`xt_test.mbt` 16 例）不冒充兼容证据；缺口登记见 12.6 ② |
| 4 份冻结 `dsl:xt` case（校验面 `[OK]` 接受） | 支持（Nop 侧校验面归属；oracle 实测 `[OK]`） | xt.md §a 首批 case 裁决 + 各 case checks/README 逐项代表性审核 `[S]` | 端侧 missing-capability（无加载器），不翻转、不冒充 `[V]` |

### 12.3 XPath 面（子集求值）四态裁决

「支持」基线 = `modules/nop-xpath/src/path`（INV-P1 子集 AST + 链式求值器 + `matches_tag_chain` XT 模式匹配；INV-P2 子集文本解析器）。边界清单以 module README 钉定为准（本表只做四态归类，不重述其表）：

| 构造族 | 裁决 | Nop 侧锚 | MoonBit 实态 |
| --- | --- | --- | --- |
| 步进语法：`/` 根、命名子步、`*`、`.`、`..`、`//` 级联 | 支持 | 上游 `XPathSelectorParser`（selector 族 41 文件）`[S]` | `SRoot/SCurrent/SParent/SCascade/SChild`；`path_test.mbt` 步进正例 `[S]` |
| 谓词：`[i]`（0 起）、`[@attr]`、`[@attr='v']`、`[expr]` 文本子集 | 支持（`[expr]` 文本形仅投影子集——完整 xlang 文法 = xlang 编译器面 Deferred） | `CollectionHelper.getByIndex` 语义 + 谓词表达式面 `[S]` | `PIndex/PAttrExists/PAttrEq/PExpr`（PExpr 委托 `nop-xlang::eval`）`[S]`；投影收窄 = 偏差 D-11 |
| 终端算子：`@attr`/`text()`/`value()`/`tag()` | 支持 | selector 族 `[S]` | `OAttr/OText/OValue/OTag` `[S]` |
| `|` 并集 | 支持 | selector 族 `[S]` | `XPathPath`/`Selector`/`XSelector` 并集 `[S]` |
| 轴语法 `axis::name`（ancestor/following 等）与函数库 | Deferred | 上游 parser 存在轴产生式 `[S]` | 显式 `PUnsupported` fail-loud（`parse.mbt`）`[S]` |
| `$name` 命名算子与其余算子（html/innerXml/outerXml 等） | 显式拒绝 | 上游算子表超子集 `[S]` | 显式 `POpUnknown` fail-loud，零静默 `[S]` |
| 语法违例（bare `=`、嵌套 `[`、空路径等） | 显式拒绝 | 上游 `XPathParser` 错误族 `[S]` | `PSyntax` fail-loud `[S]` |
| 求值失败（空链取根/根上父步/谓词求值失败） | 显式拒绝（根上 `..` 同上游 ERR_XPATH_ROOT_NOT_ALLOW_PARENT_SELECTOR 同形 fail-loud） | `XNode` selector 族错误路径 `[S]` | `PEval` fail-loud `[S]`（`path_test.mbt` 边界负例 22 例） |
| XPath 独立外部契约与 case | 事实：不存在（xt.md §a 裁决明文「XPath 不另立契约」，kernel-cli 无 xpath 子命令、服务端无 xpath 端点）——显式登记为既有通道覆盖、非静默遗漏 | xt.md §a 冻结裁决 `[S]` | 间接覆盖面划界与充分性裁决见 12.6 ③/④ |

### 12.4 与 Nop 参考语义的已知偏差清单（D-10 起；D-1~D-9 见 §10.2/§11.4）

| # | 偏差 | 依据 | 登记位置 |
| --- | --- | --- | --- |
| D-10 | XT 指令子集：13 指令程序面落 8（If/Choose/Each/Value/ValueOutput/CopyNode/CopyBody/Script），Script 的 output-XPL 联动面 Deferred 子项，5 指令（ApplyMapping/ApplyTemplate/CustomTag/Gen/Composite）整体 deferred；XT 文件加载器与 xt.xdef 校验面对接均 Deferred（端侧无 XT 装载能力） | `modules/nop-xpath/src/xt/rule.mbt` 落地/Deferred 注释 + README.mbt.md（ISS-0045 钉）`[S]` | 本节 12.2 |
| D-11 | XPath 谓词文本形仅投影子集（字面量/变量/一元比较/括号）；上游谓词面为任意 xlang 表达式（更宽）；全轴与函数库 Deferred | `modules/nop-xpath/src/path/parse.mbt` `parse_expr_text` + README 边界声明 `[S]` | 本节 12.3 |
| D-12 | XPath 错误族归一为 `PSyntax`/`PUnsupported`/`POpUnknown`/`PEval` 四分类；不复刻上游逐错误码文本（如 ERR_XPATH_ROOT_NOT_ALLOW_PARENT_SELECTOR 只保同形 fail-loud 语义） | `modules/nop-xpath/src/path/path.mbt` XPathError 定义 `[S]` | 本节 12.3 |

### 12.5 通道与声明纪律（WI8）

- XRun 求值成功形态、XT 运行时求值、XPath 独立外部通道 = channel-gap（12.6 登记单 + 计划 Deferred But Adjudicated 段）；**无 active case 通道不宣称兼容**。
- 本节裁决表是执行契约不是兼容性宣称：`[V]` 行以冻结 case + runner 契约向量为证据；`[S]` 行以 module 实态 + Nop 实名源锚定；`[U]` 行不得被下游引用为「已验证」。
- 本计划零矩阵翻转：已翻转的 6 条 caseOverrides（WI6 2 + WI7 4）不动；4 份 `dsl:xt` case 维持 `not-run(missing-capability)`，端侧词汇无一处虚翻。

### 12.6 套件缺口登记单（正式交付物）

| # | 缺口 | 冻结证据锚 | 影响（无 active case 的能力面） | carrier | gate / 重开触发器 |
| --- | --- | --- | --- | --- | --- |
| ① | XRun 求值成功形态外部通道不可观测（exit 0/stdout 0 字节/`-o` 不落产物——求值结果无确定性外部产物） | driver `xlang.md` §b 冻结实测 + 12.1 表行 | `xlang.evaluate` 求值语义（表达式/脚本成功值、确定性序列化） | nop-parity-acceptance WI4（roadmap 行明文「xlang 求值、`.xrun` 可观测输出」需求单） | gate=ISS-0054 item 1（人类批准未获）；重开：ISS-0054 获批或 parity WI4 落求值通道 case |
| ② | XT 覆盖广度：import 依赖族批次（import-a/import-conflict/import-noprefix-conflict 等同批多文件形态）+ XT 运行时求值/apply-template 渲染通道 | xt.md §a 冻结通道裁决 + xt case checks/README 逐项代表性审核与未采纳语料登记节 | import 语义、template-not-found/circular reject 形态、apply-template 实际渲染产物 | nop-parity-acceptance WI4（XT 需求单实名）/WI6（第三批扩容通道） | 无独立人类批准 gate（扩容走 parity carrier）；重开：parity 落 XT 运行时/import case 载体 |
| ③ | XPath 无独立外部契约（kernel-cli 无 xpath 子命令、服务端无 xpath 端点——xt.md §a 明文裁决，既有通道覆盖非静默遗漏） | xt.md §a 冻结裁决 + 12.3 表行 | XPath 子集求值语义（步进/谓词/终端算子/并集）无直接钉住通道 | nop-parity-acceptance WI4（roadmap 行明文「XT/XPath」需求单）/WI6 | 若判定需独立通道则 ISS-0054 同类人类批准 gate；重开：parity 需求单扩容落地 |
| ④ | XPath 间接覆盖不足：`xpl.render` 产物字节对 XPath 子集求值语义的实际钉住范围 ≈ 空（详见 12.7 划界） | 12.7 划界裁决 + 冻结 4 份 `dsl:xpl` case 全读（无 XPath 构造进入模板/产物） | XPath path/谓词/终端算子语义在套件内零字节钉住 | nop-parity-acceptance WI4/WI6（并入 ③ 同一需求单措辞，不另立通道） | 同 ③；重开：parity 需求单为 XPath 落可观测 case 或判定维持间接覆盖口径并复核 12.7 划界 |

**固定声明**：无 active case 通道不宣称兼容；不以内部单测冒充兼容证据；Nop side read-only。

三方对账（本表 / parity WI4·WI6 roadmap 行 / `coverage_matrix_data.mbt` carrier 表）：zero-case carrier 表登记集为空（v1.1.0/232 每 driver 契约 ≥1 active case，dsl:xt 4 case 在册）——本登记单登记的是**覆盖广度/通道缺口**，不是 zero-case 缺口，与 carrier 表「gap 集空 + dsl 需求单由 parity WI4 承载」注释一致，无漂移（WI8 执行复核，ruling 9）。

### 12.7 XPath「既有通道覆盖」充分性裁决（12.6 ④ 的划界依据）

- `xpl.render` 产物字节实际钉住的语义面：`${...}` 插值经 xlang 表达式求值收敛（冻结 case：`b='${2+3}'` → `b="5"`、数组字面量、c:for 循环）——这是 **xlang 表达式语义**，不是 XPath path/谓词/终端算子语义。
- XPath 构造进入 xpl 产物的路径检查：4 份冻结 `dsl:xpl` case 的模板与产物全读——无任何 XPath 步进/谓词/终端算子构造；xpl 内置标签子集（§10.1/§11.2 已钉 11 标签）不以 XPath 为求值通道。
- 间接链「xpl.render → XT 运行时 → XPath」中 XT 运行时求值本身即 channel-gap（12.6 ②），链条断在第一环。
- **裁决**：`xpl.render` 间接覆盖对 XPath 子集求值语义的钉住范围 ≈ 空（仅共享的 xlang 表达式求值子面经由 PExpr 委托间接受益，非 XPath 语义本身）——**不足以背书子集求值语义**，登记为 12.6 ④，并入 WI4/WI6 需求单措辞；不落 case、不新建通道（本计划零行为扩展）。
