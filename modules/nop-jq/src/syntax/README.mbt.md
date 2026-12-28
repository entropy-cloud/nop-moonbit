# syntax — 封闭子集文法：lexer → 递归下降 parser → AST + JqError（INV-Q1~Q3）

`entropy-cloud/nop-jq/syntax` 承载 jq 查询文本到封闭 AST 的解析面。**语义源 = 公开 jq 1.7.1 规范（jq 1.7.1 manual）**；上游 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-tools/nop-jq/src/main/java/io/nop/jq/JqLexer.java` + `JqParser.java` + `JqToken(JTokenType).java` + `ast/*Node.java`（41 类）= **仅结构参照**（token 流/递归下降/AST 节点分层的形状参照），零 Java 转写（计划评审 R5 钉定）。

## 职责

- **INV-Q1 AST（`ast.mbt`）**：封闭 `Node` enum（Identity/Field/Index/Iterate/Slice/Optional/Comma/Pipe/Literal/Array/Object（`ObjEntry` 五形：OKey/OVar/OExprKey 含 `{(e)}` shorthand）/Binop/And/Or/Neg/If（elif 链 + else 缺省=identity 语义位）/Alt/Var/AsBind/Def/Reduce/Foreach（extract 可选）/Call）+ `Binop` 十一值 + `JqError` suberror 六变体（EParse(msg,pos)/EUnknownBuiltin/EArity/EUserError(Value)/ETypeMismatch/EUnknown）——未列入构造在解析期 `EParse` 显式拒绝（降级面 fail-loud，非静默）。
- **INV-Q2 lexer（`lexer.mbt`）**：手写单遍扫描（`#` 注释、字符串转义含 `\uXXXX` 与代理对合成、数字字面量指数展开为定点/整数——**不引入 IEEE-double**、`.foo`/`."foo"` → TField、`$var` → TVar、裸标识 → TIdent）；`..`（递归下降）、`@format`、`\(` 插值、`=`/`|=` 赋值在词法/解析期 `EParse` 显式降级拒绝。
- **INV-Q3 parser（`parser.mbt`）**：递归下降，优先级 pipe < comma < `//`（右结合）< or < and < 比较 < `+ -` < `* / %` < 一元负号 < 后缀（`.foo`/`.[]`/`.[e]`/`[a:b]` 切片开放端/`?`）< primary；`if-then-elif-else-end`（else 缺省 = identity，jq 语义）、`reduce`/`foreach`（extract 可选）、`as $x |`（无解构，`[$a]` 显式 EParse）、`def f:`/`def f($x):`（0/1 元；裸名与 `$x` 参数两形态均接受——bare 参数 = call-by-name 过滤器、`$x` 参数 = 值绑定投影）。

## 保真 / 降级（解析面）

| 面 | jq 1.7.1 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 封闭文法表 | 评审 R1 钉定子集 | `Node` enum 逐项 | ✅ 保真 |
| `.[a:b]` 切片（计划文法条目「`e1 to e2` 切片」的唯一真实 jq 形态=manual Arrayslice；jq 1.7.1 无裸 `to` 二元算子） | `.[e]:[e]` 开放端/负端 | NSlice 两端 `Node?` | ✅ 保真（条目映射偏差声明） |
| 递归下降 `..` | `..` | `EParse` 显式拒绝 | ⬇ 降级声明 |
| try/catch、label/break、reduce 以外的控制（while/until/repeat/limit/halt） | 规范算子 | `EParse` 显式拒绝 | ⬇ 降级声明 |
| `@format` 族 + 字符串插值 `\(...)` | 规范 | `EParse` 显式拒绝 | ⬇ 降级声明 |
| 路径表达式/update-assign `|=`/`=`/del/getpath/setpath/paths | 规范 | `EParse` 显式拒绝 | ⬇ 降级声明 |
| `as [$a,$b]` 解构绑定 | 规范 Patterns | `EParse` 显式拒绝 | ⬇ 降级声明 |
| `def f(a;b):` 多参 | 规范 | 0/1 元外 `EParse` 显式拒绝 | ⬇ 降级声明 |
| def 参数 `$x` vs 裸 `x` | 两者均合法 | 两形态均接受（bare=call-by-name 过滤器，`$x`=值绑定投影） | ✅ 保真 |
| 数字字面量 | IEEE-double | VInt/VDec 定点（指数展开，不引入 double） | ✅ 值域映射（精度注记见 module README） |

契约来源：plan Draft Review Record 评审 R1（封闭表）/R5（derivation）；测试矩阵见 `syntax_test.mbt`（解析矩阵 + 错误/降级路径负例）。
