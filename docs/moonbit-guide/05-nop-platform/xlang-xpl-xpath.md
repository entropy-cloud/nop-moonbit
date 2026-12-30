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
