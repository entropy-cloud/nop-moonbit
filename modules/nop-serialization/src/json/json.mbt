/// INV-S1 JSON 往返稳定 / INV-S3 宽松绑定显式可配 / INV-S5 错误显式化
/// （契约来源：docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md
///  + 本计划 Draft Review Record 裁决② codec 谱系 (b) 包装扩展）。
///
/// 谱系裁决：本包 **不重定义** `Value::to_json`/`value_from_json`——序列化边界
/// 唯一谱系是 `entropy-cloud/nop-core/value` 的 codec（VDec repr 往返语义沿用）；
/// 本包做包装复用 + 扩展（文本入口、INV-S3 开关、错误域）。

///|
/// 编解码错误（域 suberror，nop-core error 域规范：显式分类、可判别、raise 传播）。
/// 对应 Evidence §5 `JsonCodecError` 裁决面 + INV-S5（错误显式、携带定位文本）。
#derive(Eq, Debug)
pub(all) suberror JsonCodecError {
  /// 文本不是合法 JSON（@cjson.parse ParseError 的包装）
  JsonDecodeFailed(String)
  /// 严格模式下对象出现重复键（lenient 模式放行为 last-wins）
  JsonDuplicateKey(String)
}

///|
/// INV-S3 codec 显式选项：默认 strict（重复键 = 显式错误）；
/// lenient = 容忍重复键（last-wins，对齐 Jackson `FAIL_ON_UNKNOWN_PROPERTIES=false`
/// 一侧的宽松绑定语义在动态 Value 层的可判定投影——动态吸收无"未知属性"概念，
/// 键面宽容落到重复键/文本容错裁决，见包 README）。
#derive(Eq, Debug)
pub(all) struct JsonCodecOptions {
  lenient : Bool
}

///|
/// 默认选项：strict（INV-S3 要求默认行为写死、不得隐式）
pub fn JsonCodecOptions::default() -> JsonCodecOptions {
  { lenient: false, }
}

///|
/// Value → Json：转发 nop-core 序列化边界（VInt/VDec 以 repr 输出精确文本）
pub fn to_json(v : @value.Value) -> Json {
  v.to_json()
}

///|
/// Json → Value：转发 nop-core 反序列化边界（repr 精确解析 → VInt/VDec）
pub fn from_json(j : Json) -> @value.Value {
  @value.value_from_json(j)
}

///|
/// JSON 文本 → Value → JSON 文本 完整往返（转发 nop-core）
pub fn round_trip(text : String) -> String raise Error {
  @value.json_round_trip(text)
}

///|
/// 文本级重复键扫描（INV-S3 strict 裁决依据）。
/// 标准库 `@cjson.parse` 把对象落进 `Map`（解析期即 last-wins 去重），树级校验看不到
/// 重复——故在委托标准库之前对原文做一次轻量键位扫描：跳过字符串（含转义），
/// 逐嵌套层记录 `"key"` 后跟 `:` 的键位出现，重复键按 options 裁决：
/// strict → raise JsonDuplicateKey（携带 `$.a` 形式键路径）；lenient → 放行。
fn check_duplicate_keys_text(
  text : String,
  options~ : JsonCodecOptions,
) -> Unit raise JsonCodecError {
  let stack : Array[Map[String, Bool]] = []
  let key_stack : Array[String] = []
  let mut in_string = false
  let mut escaped = false
  let mut cur_key = ""
  let mut saw_colon = false // 当前处于字符串结束后等待 `:` 判定的键候选
  let mut key_done = false // 字符串刚刚结束且判定为键
  let mut depth_path = "$"
  for i in 0..<text.length() {
    let c = text.get_char(i).unwrap()
    if in_string {
      if escaped {
        escaped = false
        cur_key = cur_key + c.to_string()
      } else if c == '\\' {
        escaped = true
      } else if c == '"' {
        in_string = false
        // 仅当该字符串紧跟 `:` 时是键；先记候选，等冒号判定
        saw_colon = true
        key_done = false
      } else {
        cur_key = cur_key + c.to_string()
      }
      continue
    }
    match c {
      '"' => {
        in_string = true
        cur_key = ""
        saw_colon = false
      }
      '\\' => () // 顶层反斜杠属语法错误，交给标准库报
      ':' =>
        if saw_colon {
          // cur_key 是键：登记到当前层
          let level = match stack.last() {
            Some(m) => m
            None => {
              // 键出现在无对象层的顶层：语法错误，交给标准库
              saw_colon = false
              continue
            }
          }
          match level.get(cur_key) {
            Some(_) =>
              if !options.lenient {
                raise JsonCodecError::JsonDuplicateKey(
                  "\{depth_path}.\{cur_key}",
                )
              }
            None => level[cur_key] = true
          }
          saw_colon = false
          key_done = true
          ignore(key_done)
        }
      '{' => {
        stack.push(Map([]))
        if key_done {
          key_stack.push(depth_path)
          depth_path = "\{depth_path}.\{cur_key}"
          key_done = false
        }
      }
      '}' => {
        let _ = stack.pop()
        match key_stack.pop() {
          Some(p) => depth_path = p
          None => ()
        }
      }
      _ =>
        // 非结构字符：取消键候选判定（如 "a" 后跟逗号说明是值字符串）
        if saw_colon && c != ' ' && c != '\t' && c != '\n' && c != '\r' {
          saw_colon = false
        }
    }
  }
  ignore(key_stack)
}

///|
/// JSON 文本 → Value（INV-S3 显式开关入口）：
/// 1. 文本级重复键扫描裁决（strict 默认拒绝；标准库 Map 解析期去重前的显式关口）；
/// 2. `@cjson.parse(preserve_number_repr=true)` 保数字 repr 文本（repr 不可依赖时的精确解析依据）；
/// 3. 数值语义交由 nop-core `value_from_json`（整值 → VInt、非整数 repr → VDec 精确承载）。
pub fn value_from_json_text(
  text~ : String,
  options~ : JsonCodecOptions = JsonCodecOptions::default(),
) -> @value.Value raise JsonCodecError {
  check_duplicate_keys_text(text, options~)
  let j = @cjson.parse(text, preserve_number_repr=true) catch {
    parse_error =>
      raise JsonCodecError::JsonDecodeFailed(parse_error.to_string())
  }
  from_json(j)
}

///|

///|
test "基础往返：嵌套 map/list/中文/emoji（原型向量随迁）" {
  let text = "{\"a\":{\"b\":[1,\"二\",\"😀\"]},\"c\":null,\"d\":true}"
  assert_eq(round_trip(text) catch { _ => "" }, text)
}

///|
test "100 组样例往返恒等（INV-S1）" {
  for i in 0..<100 {
    let text = "{\"i\":\{i},\"s\":\"v\{i}\"}"
    let out = round_trip(text) catch { _ => "" }
    assert_eq(out, text)
  }
}

///|
test "Int64 > 2^32 精度保真（整值 VInt，VDec repr 语义沿用）" {
  match value_from_json_text(text="{\"n\":9007199254740993}") {
    @value.VMap(m) =>
      match m.get("n") {
        Some(@value.VInt(i)) => assert_eq(i, 9007199254740993L)
        _ => fail("expected VInt")
      }
    _ => fail("expected map")
  }
  let big : @value.Value = @value.VInt(9007199254740993L)
  assert_true(to_json(big).stringify().contains("9007199254740993"))
}

///|
test "非整数值经 VDec 精确承载（repr 往返，不静默取整/降字符串）" {
  let v = value_from_json_text(text="{\"pi\":3.14}")
  match v {
    @value.VMap(m) =>
      match m.get("pi") {
        Some(@value.VDec(d)) => assert_eq(@value.dec_to_string(d), "3.14")
        _ => fail("expected VDec")
      }
    _ => fail("expected map")
  }
  // 文本级完整往返
  assert_eq(round_trip("{\"pi\":3.14}"), "{\"pi\":3.14}")
}

///|
test "解码错误显式化（INV-S5，域 suberror 可判别）" {
  let outcome : Result[@value.Value, Error] = Ok(
    value_from_json_text(text="{oops}"),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(JsonCodecError::JsonDecodeFailed(_)) => true
      _ => false
    },
  )
}

///|
test "INV-S3 strict 默认：重复键显式拒绝，携带定位路径" {
  let outcome : Result[@value.Value, Error] = Ok(
    value_from_json_text(text="{\"a\":1,\"a\":2}"),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(JsonCodecError::JsonDuplicateKey(p)) => p == "$.a"
      _ => false
    },
  )
  // 嵌套对象同样拦截
  let nested : Result[@value.Value, Error] = Ok(
    value_from_json_text(text="{\"a\":{\"b\":1,\"b\":2}}"),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match nested {
      Err(JsonCodecError::JsonDuplicateKey(_)) => true
      _ => false
    },
  )
}

///|
test "INV-S3 lenient：显式选项放行重复键（last-wins）" {
  let v = value_from_json_text(text="{\"a\":1,\"a\":2}", options={
    lenient: true,
  })
  match v {
    @value.VMap(m) => assert_eq(m.get("a"), Some(@value.VInt(2L)))
    _ => fail("expected map")
  }
  // lenient 不放宽语法错误
  let outcome : Result[@value.Value, Error] = Ok(
    value_from_json_text(text="{oops}", options={ lenient: true, }),
  ) catch {
    e => Err(e)
  }
  assert_true(outcome is Err(_))
}

///|
test "包装谱系一致：本包转发与 nop-core 直调恒等" {
  let v : @value.Value = @value.VMap({
    "i": @value.VInt(7L),
    "d": @value.VDec(@value.dec_parse("2.50").unwrap()),
    "l": @value.VList([@value.VNull, @value.VBool(false)]),
  })
  assert_eq(to_json(v).stringify(), v.to_json().stringify())
  let j = @cjson.parse("{\"i\":7,\"d\":2.50}", preserve_number_repr=true)
  assert_eq(from_json(j), @value.value_from_json(j))
  assert_eq(round_trip("{\"i\":7,\"d\":2.50}"), "{\"i\":7,\"d\":2.50}")
}

///|
test "默认选项为 strict（INV-S3 默认行为写死）" {
  assert_eq(JsonCodecOptions::default(), { lenient: false, })
}
