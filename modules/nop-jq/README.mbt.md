# nop-jq

`entropy-cloud/nop-jq` 是 nop 平台 MoonBit 移植的 jq 查询引擎 module：jq 1.7.1 **封闭子集**文法的解析器 + 流式生成器求值器 + JSON 值域（纯计算）。查询对象树/值域 = `entropy-cloud/nop-core/value` 的 `Value`（VNull/VBool/VInt/VDec/VStr/VList/VMap），JSON 文本经 `entropy-cloud/nop-serialization/json` codec 出入；moon.mod 双 import 与 module map §6.7 行保行一致。

## Derivation 声明（评审 R5）

**语义源 = 公开 jq 1.7.1 规范（jq 1.7.1 manual）**；上游 `nop-tools/nop-jq` 的 *Node AST 家族 / JqLexer / JqParser / JqExecutor / JqBuiltins / JqValue = **仅结构参照**（WI3 拆分先例——规范语义 + 结构参照，零 Java 转写）。

## 上游来源（只读探针，path@commit，ISS-0045 形）

`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-tools/nop-jq/`：

- `src/main/java/io/nop/jq/JqLexer.java` + `JqParser.java` + `JqToken.java` + `JqTokenType.java`：token 流 / 递归下降 / 终结符分层结构参照。
- `src/main/java/io/nop/jq/ast/`（41 个 *Node AST 类）+ `IJsonQuery.java`：AST 节点家族分层结构参照。
- `src/main/java/io/nop/jq/runtime/`：JqExecutor/JqBuiltins/JqValue（Null/Boolean/Number/String/Array/Object/Function 域）求值器结构参照。
- `JqEngine.java` / `JqDirectQuery.java`：门面形状参照（CLI/宿主面不落）。
- `file/`：文件查询宿主面（Non-Goal）。

**java-count 口径行（评审 R6）**：`find nop-tools/nop-jq -path '*main*' -name '*.java' | wc -l` = **73**（执行者实测复现，对齐评审实测基线 73 main java 文件口径）。

## 包布局（`source = "src"`）

- `syntax`（`entropy-cloud/nop-jq/syntax`）：INV-Q1~Q3——封闭 `Node` AST + `JqError` suberror 六变体 + 手写 lexer（转义/代理对/数字指数定点展开）+ 递归下降 parser（封闭文法表逐项；降级构造解析期 `EParse` fail-loud）。详见包 README。
- `eval`（`entropy-cloud/nop-jq/eval`）：INV-Q4~Q7——流式生成器求值器（`Array[Value]` 追加承载，无语言级 generator）、错误即值传播（`?` 抑制 / `//` 取右臂）、jq 全序比较、封闭内建集 **28 名**（WI4 复审订正）、call-by-name 用户函数（0/1 元，遮蔽内建）。详见包 README。

依赖方向：`eval` → `syntax`（+ nop-core/value、nop-serialization/json）。

## 封闭文法（评审 R1 表）与内建封闭集

文法（27 构造）：`.`、`.foo`/`.foo?`/`."foo"`、`.[e]`/`.[]`、`.[a:b]` 切片（开放端/负端）、`a,b`、`a|b`、`?` 后缀、字面量 null/true/false/number/string（转义含 `\uXXXX` 代理对）、`[...]`、`{...}`（`{k:v}`/`{"k":v}`/`{$x}`/`{(e):v}`/`{(e)}`）、比较 `== != < <= > >=`（jq 全序）、算术 `+ - * / %`、`and or not`、一元负号、`if-then-elif-else-end`（else 缺省=identity）、`a // b`、`$x` 与 `... as $x |`、`def f:`/`def f($x):`（0/1 元，遮蔽内建）、`reduce`、`foreach`（extract 可选）、`error`/`error(msg)`、`empty`、函数调用（`;` 分隔多参）。

内建封闭集 **28 名（最终计数，WI4 复审订正：builtins dispatch 表 distinct 计数）**：select / map / length / keys / keys_unsorted / values / type / has / empty / error / not / first / last / tostring / tonumber / add / join / contains / startswith / endswith / ltrimstr / rtrimstr / tojson / fromjson / range / floor / ceil / fabs（error 0-1、first/last 0-1、range 1-2 元变体）。

## 保真 / 降级表（评审 R1 显式降级清单逐项）

| jq 1.7.1 面 | 本 module 形态 | 判定 |
| --- | --- | --- |
| 封闭文法表 + 内建 28 名 | syntax/eval 逐项实现，真实 jq manual 向量测试 | ✅ 保真 |
| try/catch | 解析期 `EParse` 显式拒绝（`?` 承载错误抑制面） | ⬇ 降级声明 |
| `@format` 族 + 字符串插值 `\(...)` | 词法/解析期 `EParse` 显式拒绝 | ⬇ 降级声明 |
| 正则 / 日期 / IO（`test`/`capture`/`now`/`input_filename` 等） | 未入集 = `EUnknownBuiltin` fail-loud | ⬇ 降级声明 |
| `input` / `inputs` / `env` / `$ENV` | 未入集 = `EUnknownBuiltin`（`$ENV` 为未绑定变量） | ⬇ 降级声明 |
| `debug` | 未入集 = `EUnknownBuiltin` | ⬇ 降级声明 |
| `label` / `break` | 解析期 `EParse` 显式拒绝 | ⬇ 降级声明 |
| 路径表达式 / update-assign `\|=` / `=` / `del` / `getpath` / `setpath` / `paths` | 赋值词法期显式拒；其余未入集 fail-loud | ⬇ 降级声明 |
| `limit` / `until` / `while` / `repeat` / `halt` 族 | 未入集 = `EUnknownBuiltin` | ⬇ 降级声明 |
| 排序族 sort / group_by / unique / unique_by / min / max（二批候选） | 未入集 = `EUnknownBuiltin`（比较序 `jq_cmp` 已就绪） | ⬇ 降级声明 |
| ascii 族（ascii_downcase 等）/ 其余数学（sqrt/pow/log/exp 等） | 未入集 = `EUnknownBuiltin` | ⬇ 降级声明 |
| 递归下降 `..`、`$__loc__`、`getpath` 面函数、`splits`/字符串 `/` 除 | 解析期或求值期显式拒绝 | ⬇ 降级声明 |
| `@base64` 等格式字面量 | 词法期显式拒绝 | ⬆ 已在降级行覆盖 |
| VInt/VDec vs IEEE-double 精度（**精度降级注记**，评审 R4） | jq 数值 = double（10/4=2.5）；本 module VInt/VDec 定点：加/减/乘精确；除法整除→VInt、否则定点 scale=10 HALF_EVEN+尾零归约（10/4→2.5，1/3→0.3333333333 与 double 尾数位面存在偏差）；超大整数无 2^53 损失（jq 有） | ⬇ 降级声明（README 注记） |
| 字符串除（split 语义） | 求值期显式拒绝 | ⬇ 降级声明 |
| jq CLI / REPL / -n/-r 选项面 / `file/` 文件查询 | 宿主面，不落 | ❌ 宿主 |
| SQL/异步/宿主型 builtin | 宿主或后续 WI（Deferred） | ⬇ Deferred |

## 测试

45（syntax 10 + eval 35）：13 条评审锚定向量逐字 + 其余真实 jq 1.7.1 manual/jq.test 语义向量（对象构造五形、切片、foreach/extract、def 递归/遮蔽内建/call-by-name、`//` 链、`?` 抑制、算术/字符串拼接、contains 族、tojson/fromjson 往返、jq 全序比较、错误面 EArity/EUnknownBuiltin/EUnknown），**零虚构语义**。

## 验证基线

全树四后端 `moon test --target all`：wasm 1140 / wasm-gc 1101（1097+4 unsupported）/ js 1103 / native 1145（1143+2 unsupported）——WI3 基线 1095/1056（1052+4）/1058/1100（1098+2）零回退，各后端 +45。成员级 `cd modules/nop-jq && moon test --target all` 四后端全绿；包级 -p syntax 10 / eval 35。`moon info` 双包 mbti 零 diff（gitignored 生成面）。`moon.work` 第 31 member。

契约来源：plan Draft Review Record 评审 R1~R6；`docs/plans/nop-ai-toolchain/2026-12-29-0100-wi4-nop-jq-plan.md`。
