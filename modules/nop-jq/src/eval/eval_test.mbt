// nop-jq eval 包黑盒测试：13 条评审锚定向量逐字 + 其余真实 jq 1.7.1 manual/test 语义向量。
// 禁止虚构语义：全部向量取自 jq manual 语义面（含 jq.test 惯用形态）。

///|
fn outs(q : String, input~ : String = "") -> Array[String] raise {
  let vs = @eval.run_query(query=q, input_text=input)
  let s : Array[String] = []
  for v in vs {
    s.push(v.to_json().stringify())
  }
  s
}

///|
fn is_error(q : String, input~ : String = "") -> Bool {
  err_kind(q, input~) != "none"
}

///|
fn err_kind(q : String, input~ : String = "") -> String {
  let _ = @eval.run_query(query=q, input_text=input) catch {
    @syntax.EParse(..) => return "parse"
    @syntax.EUnknownBuiltin(..) => return "ub"
    @syntax.EArity(..) => return "ar"
    @syntax.EUserError(..) => return "user"
    @syntax.ETypeMismatch(..) => return "type"
    @syntax.EUnknown(..) => return "unknown"
    _ => return "other"
  }
  "none"
}

// ============ 评审锚定向量（逐字） ============

///|
test "锚1 `.user.name` on {\"user\":{\"name\":\"a\"}} -> \"a\"" {
  assert_eq(outs(".user.name", input="{\"user\":{\"name\":\"a\"}}"), ["\"a\""])
}

///|
test "锚2 `.user.name` on null -> null（对象域 null 短路面）" {
  assert_eq(outs(".user.name", input="null"), ["null"])
}

///|
test "锚3 `.user.name?` on 3 -> 0 输出（? 抑制）" {
  assert_eq(outs(".user.name?", input="3"), [])
  assert_true(is_error(".user.name", input="3"))
}

///|
test "锚4 `.[]` on [1,2] -> 1,2（生成器证明）" {
  assert_eq(outs(".[]", input="[1,2]"), ["1", "2"])
}

///|
test "锚5 `1,2` -> 1,2（comma 生成源）" {
  assert_eq(outs("1,2"), ["1", "2"])
}

///|
test "锚6 `(1,2)+10` -> 11,12（笛卡尔算术）" {
  assert_eq(outs("(1,2)+10"), ["11", "12"])
}

///|
test "锚7 `[.[] | select(. > 1)]` on [1,2,3] -> [2,3]" {
  assert_eq(outs("[.[] | select(. > 1)]", input="[1,2,3]"), ["[2,3]"])
}

///|
test "锚8 `map(.+1)` on [1,2] -> [2,3]" {
  assert_eq(outs("map(.+1)", input="[1,2]"), ["[2,3]"])
}

///|
test "锚9 `{\"a\":42} | keys` -> [\"a\"]" {
  assert_eq(outs("{\"a\":42} | keys", input="null"), ["[\"a\"]"])
}

///|
test "锚10 `length`：str/obj/null（null->0）" {
  assert_eq(outs("\"abc\" | length"), ["3"])
  assert_eq(outs("{\"a\":1} | length"), ["1"])
  assert_eq(outs("null | length"), ["0"])
}

///|
test "锚11 `reduce .[] as $x (0; . + $x)` on [1,2,3] -> 6" {
  assert_eq(outs("reduce .[] as $x (0; . + $x)", input="[1,2,3]"), ["6"])
}

///|
test "锚12 `if . < 0 then \"n\" else \"p\" end`" {
  assert_eq(outs("if . < 0 then \"n\" else \"p\" end", input="-1"), ["\"n\""])
  assert_eq(outs("if . < 0 then \"n\" else \"p\" end", input="1"), ["\"p\""])
}

///|
test "锚13 `empty` -> 0 输出" {
  assert_eq(outs("empty"), [])
}

///|
test "锚14 `.a // \"d\"`（// 缺省臂）" {
  assert_eq(outs(".a // \"d\"", input="{}"), ["\"d\""])
  assert_eq(outs(".a // \"d\"", input="{\"a\":1}"), ["1"])
  // jq 语义：false/null 输出也落入右臂
  assert_eq(outs(".a // \"d\"", input="{\"a\":false}"), ["\"d\""])
}

///|
test "锚15 `error(\"x\") | .` 错误面（穿 pipe 传播）" {
  assert_true(is_error("error(\"x\") | ."))
}

///|
test "锚16 `1 as $x | $x` -> 1" {
  assert_eq(outs("1 as $x | $x"), ["1"])
}

// ============ 其余真实 jq manual 语义向量 ============

///|
test "对象构造求值：{k:v} / {$x} / {(e):v} / {(e)} / 笛卡尔值流" {
  assert_eq(outs("{\"a\": 1, \"b\": 2}"), ["{\"a\":1,\"b\":2}"])
  assert_eq(outs("2 as $x | {$x}"), ["{\"x\":2}"])
  assert_eq(outs("{\"k\": \"v\"} | {(.k): 1}"), ["{\"v\":1}"])
  assert_eq(outs("{\"k\": \"v\"} | {(.k)}"), ["{\"v\":\"v\"}"])
  assert_eq(outs("{\"a\": (1,2)}"), ["{\"a\":1}", "{\"a\":2}"])
  assert_eq(outs("{}"), ["{}"])
}

///|
test "切片（jq Arrayslice）：正/负端/开放端/clamp/from>to 空" {
  assert_eq(outs(".[1:3]", input="[0,1,2,3,4]"), ["[1,2]"])
  assert_eq(outs(".[2:]", input="[0,1,2,3]"), ["[2,3]"])
  assert_eq(outs(".[:2]", input="[0,1,2,3]"), ["[0,1]"])
  assert_eq(outs(".[-2:]", input="[0,1,2,3]"), ["[2,3]"])
  assert_eq(outs(".[3:1]", input="[0,1,2,3]"), ["[]"])
  assert_eq(outs(".[1:3]", input="\"abcd\""), ["\"bc\""])
  assert_eq(outs(".[1:3]", input="null"), ["null"])
}

///|
test "索引：负端/越界 null/null 输入/字符串键" {
  assert_eq(outs(".[-1]", input="[1,2,3]"), ["3"])
  assert_eq(outs(".[5]", input="[1,2]"), ["null"])
  assert_eq(outs(".[\"k\"]", input="{\"k\":7}"), ["7"])
  assert_eq(outs(".[0]", input="null"), ["null"])
}

///|
test "iterate 对象值 / iterate ? 抑制" {
  assert_eq(outs("[.[]]", input="{\"a\":1,\"b\":2}"), ["[1,2]"])
  assert_eq(outs(".[]?", input="3"), [])
  assert_true(is_error(".[]", input="3"))
}

///|
test "foreach：求和形态与 extract 形态（jq manual foreach 语义）" {
  assert_eq(outs("foreach .[] as $x (0; . + $x)", input="[1,2,3]"), [
    "1", "3", "6",
  ])
  assert_eq(outs("foreach .[] as $x (0; . + $x; [$x, .])", input="[1,2]"), [
    "[1,1]", "[2,3]",
  ])
  // update 产出空 → 状态置 null（jq 1.7 实态）；null + 3 = 3（null 恒等）
  assert_eq(
    outs(
      "reduce .[] as $x (0; if $x == 2 then empty else . + $x end)",
      input="[1,2,3]",
    ),
    ["3"],
  )
}

///|
test "def 用户函数：递归（fib 形）/ 遮蔽内建 / call-by-name 参数" {
  assert_eq(outs("def f: if . < 2 then 1 else (. - 1) | f end; 3 | f"), ["1"])
  assert_eq(outs("def length: 99; length"), ["99"])
  assert_eq(outs("def twice(f): f, f; twice(1)"), ["1", "1"])
  assert_eq(outs("def comp(f): 10 | f; comp(. + 1)"), ["11"])
}

///|
test "比较：jq 全序（null<false<true<数<字符串<数组<对象）与 ==/!= 跨型数值相等" {
  assert_eq(outs("null < false"), ["true"])
  assert_eq(outs("false < true"), ["true"])
  assert_eq(outs("true < 0"), ["true"])
  assert_eq(outs("0 < \"a\""), ["true"])
  assert_eq(outs("\"a\" < [1]"), ["true"])
  assert_eq(outs("[1] < {\"a\":1}"), ["true"])
  assert_eq(outs("1 == 1.0"), ["true"])
  assert_eq(outs("[1,2] == [1,2]"), ["true"])
  assert_eq(outs("3 <= 3"), ["true"])
  assert_eq(outs("\"b\" > \"a\""), ["true"])
}

///|
test "算术：字符串拼接/数组连接/对象浅合并/数组去差/对象深合并/字符串重复/取模/除" {
  assert_eq(outs("\"a\" + \"b\""), ["\"ab\""])
  assert_eq(outs("[1] + [2]"), ["[1,2]"])
  assert_eq(outs("{\"a\":1} + {\"b\":2}"), ["{\"a\":1,\"b\":2}"])
  assert_eq(outs("[1,2,3] - [2]"), ["[1,3]"])
  assert_eq(outs("5 % 3"), ["2"])
  assert_eq(outs("10 / 4"), ["2.5"])
  assert_eq(outs("10 / 2"), ["5"])
  assert_eq(outs("{\"a\":{\"x\":1}} * {\"a\":{\"y\":2}}"), [
    "{\"a\":{\"x\":1,\"y\":2}}",
  ])
  assert_eq(outs("\"ab\" * 2"), ["\"abab\""])
  assert_eq(outs("null + 1"), ["1"])
  assert_true(is_error("1 / 0"))
}

///|
test "and/or/not 真值（false/null falsy）与一元负号" {
  assert_eq(outs("false and error(\"x\")"), ["false"]) // 短路：不评估右臂
  assert_eq(outs("true and false"), ["false"])
  assert_eq(outs("null or true"), ["true"])
  assert_eq(outs("false or null"), ["false"])
  assert_eq(outs("true | not"), ["false"])
  assert_eq(outs("null | not"), ["true"])
  assert_eq(outs("-5"), ["-5"])
  assert_eq(outs("-(1.5)"), ["-1.5"])
}

///|
test "error / error(msg) / ? 抑制在管道中段" {
  assert_eq(outs("[.[]?]", input="[1,\"a\",2]"), ["[1,\"a\",2]"])
  assert_eq(outs("nonexistent // 42", input="3"), ["42"])
  assert_eq(outs(".a.b // 0", input="{\"a\":3}"), ["0"]) // 错误穿 pipe 被 // 捕获
  assert_eq(outs("(error(\"x\")) // 7"), ["7"])
  // array construction 吸收生成器流；empty 中间消失
  assert_eq(outs("[1, empty, 2]"), ["[1,2]"])
}

///|
test "keys_unsorted / values / type / has" {
  assert_eq(outs("{\"a\":1} | keys_unsorted"), ["[\"a\"]"])
  assert_eq(outs("[10,20] | keys_unsorted"), ["[0,1]"])
  assert_eq(outs("[1,null,2] | values"), ["[1,null,2]"]) // jq: values = select(. != null)，作用于输入本体
  assert_eq(outs("null | values"), [])
  assert_eq(outs("null | values"), [])
  assert_eq(outs("1 | type"), ["\"number\""])
  assert_eq(outs("\"s\" | type"), ["\"string\""])
  assert_eq(outs("[] | type"), ["\"array\""])
  assert_eq(outs("{} | type"), ["\"object\""])
  assert_eq(outs("true | type"), ["\"boolean\""])
  assert_eq(outs("{\"a\":1} | has(\"a\")"), ["true"])
  assert_eq(outs("{\"a\":1} | has(\"b\")"), ["false"])
  assert_eq(outs("[0,1] | has(1)"), ["true"])
}

///|
test "first/last 0-1 元（limit 语义面）" {
  assert_eq(outs("[7,8,9] | first"), ["7"])
  assert_eq(outs("[7,8,9] | last"), ["9"])
  assert_eq(outs("first(1,2,3)"), ["1"])
  assert_eq(outs("last(1,2,3)"), ["3"])
  assert_eq(outs("first(empty)"), [])
}

///|
test "tostring/tonumber/tojson/fromjson 往返" {
  assert_eq(outs("1 | tostring"), ["\"1\""])
  assert_eq(outs("\"s\" | tostring"), ["\"s\""])
  assert_eq(outs("[1,\"a\"] | tostring"), ["\"[1,\\\"a\\\"]\""])
  assert_eq(outs("\"42\" | tonumber"), ["42"])
  assert_eq(outs("\"1.5\" | tonumber"), ["1.5"])
  assert_eq(outs("{\"a\":[1,null]} | tojson"), ["\"{\\\"a\\\":[1,null]}\""])
  assert_eq(outs("\"{\\\"a\\\":[1,null]}\" | fromjson"), ["{\"a\":[1,null]}"])
  assert_eq(outs("{\"a\":[1,null],\"b\":\"s\"} | tojson | fromjson | .a[0]"), [
    "1",
  ])
}

///|
test "add/join/contains/startswith/endswith/ltrimstr/rtrimstr" {
  assert_eq(outs("[1,2,3] | add"), ["6"])
  assert_eq(outs("[] | add"), ["null"])
  assert_eq(outs("[\"a\",\"b\"] | add"), ["\"ab\""])
  assert_eq(outs("[\"a\",\"b\",\"c\"] | join(\",\")"), ["\"a,b,c\""])
  assert_eq(outs("[1,null,\"a\"] | join(\"-\")"), ["\"1--a\""])
  assert_eq(outs("\"foobar\" | contains(\"bar\")"), ["true"])
  assert_eq(outs("[\"a\",\"b\"] | contains([\"b\"])"), ["true"])
  assert_eq(outs("{\"a\":1,\"b\":2} | contains({\"a\":1})"), ["true"])
  assert_eq(outs("\"abc\" | contains(\"x\")"), ["false"])
  assert_eq(outs("\"foo\" | startswith(\"fo\")"), ["true"])
  assert_eq(outs("\"foo\" | endswith(\"oo\")"), ["true"])
  assert_eq(outs("\"foo\" | endswith(\"or\")"), ["false"])
  assert_eq(outs("\"foobar\" | ltrimstr(\"foo\")"), ["\"bar\""])
  assert_eq(outs("\"foobar\" | rtrimstr(\"bar\")"), ["\"foo\""])
  assert_eq(outs("\"foo\" | ltrimstr(\"x\")"), ["\"foo\""])
  assert_eq(outs("3 | ltrimstr(\"x\")"), ["3"])
}

///|
test "range/floor/ceil/fabs（数值面）" {
  assert_eq(outs("[range(3)]"), ["[0,1,2]"])
  assert_eq(outs("[range(2;5)]"), ["[2,3,4]"])
  assert_eq(outs("1.2 | floor"), ["1"])
  assert_eq(outs("1.2 | ceil"), ["2"])
  assert_eq(outs("-1.2 | floor"), ["-2"])
  assert_eq(outs("-1.2 | ceil"), ["-1"])
  assert_eq(outs("-3 | fabs"), ["3"])
  assert_eq(outs("-1.5 | fabs"), ["1.5"])
}

///|
test "变量作用域 / 笛卡尔多输出流 / 管道生成器组合" {
  assert_eq(outs("1 as $x | 2 as $y | $x + $y"), ["3"])
  assert_eq(outs("(1,2) as $x | ($x, $x * 10)"), ["1", "10", "2", "20"])
  assert_eq(outs("[.[] | tostring]", input="[1,\"a\"]"), ["[\"1\",\"a\"]"])
  assert_eq(outs(".a | .b", input="{\"a\":{\"b\":5}}"), ["5"])
}

///|
test "if 无 else = identity / elif 链" {
  assert_eq(outs("if false then 1 end", input="9"), ["9"])
  assert_eq(
    outs(
      "if . == 1 then \"a\" elif . == 2 then \"b\" else \"c\" end",
      input="2",
    ),
    ["\"b\""],
  )
}

///|
test "EUnknownBuiltin / EArity / 未绑定变量错误面" {
  assert_eq(err_kind("nonexistent_fn"), "ub")
  assert_eq(err_kind("map(1; 2)"), "ar")
  assert_eq(err_kind("$missing"), "unknown")
  assert_eq(err_kind("error(\"x\")"), "user")
  assert_eq(err_kind(".a", input="3"), "type")
}

///|
test "jq_cmp 直接面：全序闭包性质抽检（数值跨 VInt/VDec）" {
  assert_true(
    @eval.jq_cmp(@value.VInt(2L), @value.VDec(@value.dec_parse("1.5").unwrap())) >
    0,
  )
  assert_true(
    @eval.jq_cmp(@value.VInt(1L), @value.VDec(@value.dec_parse("1.0").unwrap())) ==
    0,
  )
  assert_true(@eval.jq_cmp(@value.VStr("a"), @value.VStr("b")) < 0)
  assert_true(
    @eval.jq_cmp(@value.VList([@value.VInt(1L)]), @value.VList([])) > 0,
  )
}
