# 字符串、字节、JSON 与 XML

> 何时读我：处理文本、编码、JSON/XML 数据，或移植 nop 的 `lang/json`、`lang/xml`、`nop-format` 解析器时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/fundamentals.md`、`~/ai/moonbit/official/core/{string,json,encoding/utf8}`、本仓库 `examples/basics`。`[V]` 实测、`[S]` 官方。

## 1. String 是 UTF-16，不是字节

| 操作 | 结果 |
| --- | --- |
| `s.length()` | UTF-16 码元数（`"ab😀"` = 4） |
| `s[i]` | 第 i 个码元 `UInt16` |
| `s.get_char(i)` | `Char?`：代理对高位返回完整字符，低位返回 `None` `[V]` |
| `for c in s` | 按字符（标量值）遍历 |
| `s[a:b]` | `StringView`，clamp 且不切开代理对 |
| `s.exact_view(start=, end=)` | 严格边界，否则 panic |
| `s.get_view(start=, end=)` | 非法边界返回 `None` |

```moonbit
///|
test "utf16 facts" {
  let s = "ab😀"
  assert_eq(s.length(), 4)
  assert_eq(s.get_char(2), Some('😀'))
  assert_eq(s.get_char(3), None)
}
```

- 需要拥有型字符串时 `.to_owned()`（不是 `to_string()`，它已弃用，G16）。
- 拼接大量文本用 `StringBuilder` + `<+`，不要反复 `+`。
- 字符串插值 `\{expr}`；多行字符串 `#|`（无转义）与 `$|`（有插值/转义）。

## 2. Bytes 与编码

- `Bytes` 是不可变字节序列，`b"abc"` 字面量；`FixedArray[Byte]` 可变定长。
- UTF-8 编解码要显式 import：

```moonbit
// moon.pkg
import {
  "moonbitlang/core/encoding/utf8" @utf8,
}
```

```moonbit
///|
test "utf8" {
  let encoded = @utf8.encode("中文")
  assert_eq(encoded.length(), 6)
  assert_eq(@utf8.decode(encoded), "中文")
}
```

- String ↔ Bytes 的转换不是零成本；大量处理时保持一种表示，边界再转。

## 3. JSON

core 的 `@json`（需在 `moon.pkg` import `moonbitlang/core/json`）：

```moonbit
///|
test "json basics" {
  let value = @json.parse("{\\"a\\": [1, true, null]}")
  assert_true(value is Json::Object(map) && map is { "a": Json::Array(items), .. } && items.length() == 3)
  assert_eq(value.stringify(), "{\\"a\\":[1,true,null]}")
}
```

- `Json` 是 enum：`Null | True | False | Number(Double, repr~) | String(String) | Array(Array[Json]) | Object(Map[String, Json])`。
- **包外不能直接构造** `Json` 构造器：用 `Json::number/string/boolean/array/object/null/empty_object` 工厂 `[V]`。
- 模式匹配可以用构造器；带标签字段要写 `Json::Number(n, ..)`（`Json::Number(..)` 会报 requires 1 positional argument）`[V]`。
- 解析选项：`max_nesting_depth~`、`reject_duplicate_keys~`、`preserve_number_repr~`。
- 类型化序列化：`#derive(ToJson, FromJson)`；协议要稳定时手写实现，不要依赖 derive 的格式。
- `json_inspect` / `Json::to_string` 用于测试快照。

## 4. XML

- core 没有内置 XML 包；社区实现是 `moonbit-community/xml-mbt`（`reader.mbt` pull parser、命名空间、DTD、W3C 一致性测试），已收录在 `~/ai/moonbit/community/xml-mbt/`。
- nop 的 `XNode` 是带位置信息的 XML 节点树（nop-core `lang/xml`）；移植时建议用 MoonBit enum：

```moonbit
///|
pub(all) enum XNode {
  Element(tag~ : String, attrs~ : Map[String, String], children~ : Array[XNode])
  Text(String)
}
```

- 解析器可用 `xml-mbt` 的 reader 作为参考（事件流），再建树。
- 序列化注意转义（`& < > " '`）与空白保留。

## 5. 常见陷阱

| 不要 | 要 |
| --- | --- |
| 假设 `s.length()` 是字符数 | 码元数（G15） |
| `s[i] == some_char` | `s.get_char(i) == Some(some_char)` |
| 反复 `s = s + piece` | `StringBuilder` |
| 用 `to_string()` 物化视图 | `to_owned()`（G16） |
| `Json::Object` 直接构造 | `Json::object(...)` 工厂 |
| derive 的 JSON 当稳定协议 | 手写 `ToJson`/`FromJson` |
| 字符串当字节用 | `Bytes` + `@utf8` |
| XML 手写拼接不转义 | 用 writer/转义函数 |

## 6. 证据

- `~/ai/moonbit/official/moonbit-docs/next/language/fundamentals.md`（String/Char/Byte(s)/Json 章节）
- `~/ai/moonbit/official/core/json/value.mbt`（Json enum 与工厂）
- `~/ai/moonbit/community/xml-mbt/src/reader.mbt`
- `examples/basics/basics.mbt`、`examples/testing/testing.mbt`
