# eval — 流式生成器求值器 + 封闭内建集 28 名（WI4 复审订正）（INV-Q4~Q7）

`entropy-cloud/nop-jq/eval` 消费 `@syntax.Node`，对 `@value.Value` 树做 0..n 输出的流式求值。**语义源 = 公开 jq 1.7.1 规范**；上游 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-tools/nop-jq/src/main/java/io/nop/jq/runtime/`（JqExecutor/JqBuiltins/JqValue 域）= **仅结构参照**，零 Java 转写（评审 R5）。

## 职责

- **INV-Q4 生成器求值（`eval.mbt`）**：`eval(node, input, out, env=)` 向 `out : Array[Value]` 追加 0..n 输出（**单元素 Array/回调承载，无语言级 generator**——工具链先例）；comma/pipe/iterate/foreach 为生成源；管道笛卡尔逐层展开。`eval_all` 全收集；`run_query` 文本入口（query 解析 + 输入 JSON 文本经 nop-serialization json codec 出入，保持 JqError 单一错误面）。词法环境 = 变量帧 + 用户函数帧（自尾向首、后绑定遮蔽；**def 先于内建查找 = 内建遮蔽语义**）；用户函数 call-by-name（参数过滤器绑定为零元函数，携带调用点环境——递归 def 经单元素 cell 回填）。
- **INV-Q5 错误即值传播**：错误以 raise 穿 pipe/reduce/foreach 直至被捕获——`?`（`NOptional`：抑制 → 无输出）与 `//`（`NAlt`：左臂错误或 falsy/null 输出 → 右臂；truthy 输出胜出）；`error`/`error(msg)` = `EUserError(Value)`。try/catch 降级（语法面显式拒）。
- **INV-Q6 运算语义（`builtins.mbt` apply_binop）**：`+` 数值/字符串拼接/数组连接/对象浅合并/null 恒等；`-` 数值相减/**数组去差（jq_eq 逐个剔除）**；`*` 数值乘/**对象深合并**/**字符串×次数重复（n≤0→null）**；`/` 数值除（整除→VInt，否则定点 VDec=精度降级注记面）、字符串除（split）降级拒绝；`%` 截断为整数后取余（除零 ETypeMismatch）；比较走 `jq_cmp` **jq 全序**（null < false < true < numbers < strings < arrays < objects；数值跨 VInt/VDec 提升；字符串码元序自承载——`String::compare` 非纯字典序先例；数组逐元素后比长；对象先比有序键集再按序比值）；`and`/`or` 短路真值（false/null falsy）；一元负号数值取负。
- **INV-Q7 封闭内建集 28 名（WI4 复审订正）**：select/map/length/keys/keys_unsorted/values/type/has/empty/error/not/first/last/tostring/tonumber/add/join/contains/startswith/endswith/ltrimstr/rtrimstr/tojson/fromjson/range/floor/ceil/fabs（error 0-1 元、first/last 0-1 元、range 1-2 元）。arity 不符 → `EArity`；未入集名 → `EUnknownBuiltin`。`values` = `select(. != null)`（作用于输入本体，jq 实态）；`length` number = 绝对值（jq 实态）；reduce/foreach update 产出空 → 状态置 null（jq 1.7 实态）；`keys` 对象键码元序排、数组 = 下标序列；`contains` 字符串子串/数组逐元素包含/对象递归键值/标量 jq_eq。

## 保真 / 降级（求值面）

| 面 | jq 1.7.1 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 生成器语义 | `jq_value` 迭代器流 | `Array[Value]` 追加面（回调承载） | ✅ 语义保真（承载形态声明） |
| `?` / `//` 捕获 | 全错误类型 | JqError 全变体抑制/取右臂 | ✅ 保真 |
| 数值域 | IEEE-double | VInt/VDec 定点（nop-core `Value`） | ✅ 值域映射 + 精度降级注记（module README） |
| 除法 | double（10/4=2.5） | 整除→VInt；否则定点 scale=10 HALF_EVEN + 尾零归约 | ⬇ 精度降级注记 |
| 排序族 sort/group_by/unique/min/max、limit/until/while/repeat、halt、路径/赋值/del 族、debug、input/env、正则/日期/IO、ascii 族、其余数学 | 规范内建 | 未入封闭集 = `EUnknownBuiltin` fail-loud | ⬇ 降级声明（module README 逐项表） |
| utf8bytelength 等 | 规范内建 | `EUnknownBuiltin`（带降级措辞） | ⬇ 降级声明 |

契约来源：plan Draft Review Record 评审 R4（生成器/错误值/值域）；锚定向量 13 条 + 真实 jq manual 向量见 `eval_test.mbt`。
