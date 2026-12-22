///|
test "String is UTF-16: indexing yields a code unit, get_char yields a Char" {
  let s = "ab😀"
  assert_eq(s.length(), 4)
  assert_eq(s.get_char(0), Some('a'))
  let unit : UInt16 = s[0]
  assert_eq(unit.to_int(), 97)
  assert_eq(s.get_char(2), Some('😀'))
  assert_eq(s.get_char(3), None)
  let mut chars = 0
  for _ in s {
    chars += 1
  }
  assert_eq(chars, 3)
}

///|
test "StringView slices are zero-copy and clamped" {
  let s = "hello world"
  let v : StringView = s[6:]
  assert_eq(v.to_owned(), "world")
  assert_eq(s[0:100].to_owned(), "hello world")
  let emoji = "ab😀cd"
  assert_true(emoji.get_view(end=3) is None)
}

///|
test "ArrayView shares the underlying array" {
  let a : Array[Int32] = [1, 2, 3]
  let v : ArrayView[Int32] = a[1:]
  assert_eq(v.length(), 2)
  assert_eq(v[0], 2)
}

///|
test "integers are fixed width and wrap on overflow" {
  let max : Int32 = 2147483647
  assert_eq(max + 1, -2147483648)
  let wide : Int64 = max.to_int64() + 1
  assert_eq(wide, 2147483648)
}

///|
test "Map literals, indexing and patterns" {
  let m : Map[String, Int32] = { "a": 1, "b": 2 }
  assert_eq(m["a"], 1)
  m["c"] = 3
  assert_true(m is { "a": 1, "c": 3, .. })
  assert_eq(m.get("missing"), None)
}

///|
test "Bytes are immutable and utf8 encodes Strings" {
  let b : Bytes = b"hi"
  assert_eq(b.length(), 2)
  let encoded = @utf8.encode("中文")
  assert_eq(encoded.length(), 6)
  assert_eq(@utf8.decode(encoded), "中文")
}

///|
test "mutation through references does not need mut" {
  let a : Array[Int32] = []
  a.push(1)
  a.push(2)
  assert_eq(a.length(), 2)
}

///|
test "the infinite loop form is for ;; {}" {
  let mut n = 0
  for ;; {
    n += 1
    if n == 3 {
      break
    }
  }
  assert_eq(n, 3)
}

///|
test "panic array index out of bounds" {
  let a : Array[Int32] = [1]
  ignore(a[5])
}

///|
test "match with guard and default arm" {
  let classify = fn(n : Int32) -> String {
    match n {
      x if x > 0 => "positive"
      0 => "zero"
      _ => "negative"
    }
  }
  assert_eq(classify(5), "positive")
  assert_eq(classify(0), "zero")
  assert_eq(classify(-1), "negative")
}

///|
priv struct Counter {
  mut value : Int32
}

///|
test "struct fields need mut at the field declaration" {
  let c : Counter = { value: 0, }
  c.value = 1
  assert_eq(c.value, 1)
}

///|
test "empty Map is written Map([])" {
  let m : Map[String, Int32] = Map([])
  assert_true(m.is_empty())
}
