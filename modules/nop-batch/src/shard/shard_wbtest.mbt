///|
fn expect_err(
  f : () -> Unit raise ShardError,
  want : String,
) -> Unit raise Error {
  try {
    f()
    assert_true(false)
  } catch {
    e => assert_eq(err_kind(e), want)
  }
}

///|
fn cc(s : String, i : Int32) -> Int32 {
  let mut k = 0
  for ch in s {
    if k == i {
      return ch.to_int()
    }
    k += 1
  }
  -1
}

///|
fn err_kind(e : Error) -> String {
  match e {
    EBadCount(_) => "badcount"
    EDegenerate(_) => "degenerate"
    ENonAscii(_) => "nonascii"
    _ => "other"
  }
}

///|
test "long split: uniform, remainder +1 goes to first boundaries (adjudication a)" {
  // gap=10, n=3: step=3, remainder=1 → 边界 +1 分给边界 1
  assert_eq(long_range_split(0L, 10L, 3), [0L, 4L, 7L, 10L])
  // gap=10, n=4: step=2, remainder=2 → 边界 1、2 各 +1
  assert_eq(long_range_split(0L, 10L, 4), [0L, 3L, 6L, 8L, 10L])
  // gap=7, n=3: step=2, remainder=1
  assert_eq(long_range_split(0L, 7L, 3), [0L, 3L, 5L, 7L])
  // 偏移区间不破坏余数分布：gap=10, n=3 起点 100
  assert_eq(long_range_split(100L, 110L, 3), [100L, 104L, 107L, 110L])
}

///|
test "long split: remainder distributes step+1 to first r boundaries (adjudication a)" {
  // gap=23, n=5: step=4, remainder=3 → 边界 1..3 为 5, 边界 4 为 4
  assert_eq(long_range_split(0L, 23L, 5), [0L, 5L, 10L, 15L, 19L, 23L])
}

///|
test "long split: auto-swap on reversed endpoints (adjudication a)" {
  assert_eq(long_range_split(10L, 0L, 3), [0L, 4L, 7L, 10L])
  assert_eq(long_range_split(110L, 100L, 3), [100L, 104L, 107L, 110L])
}

///|
test "long split: degenerate left==right returns [left,right] (adjudication a)" {
  assert_eq(long_range_split(5L, 5L, 4), [5L, 5L])
  assert_eq(long_range_split(-3L, -3L, 1), [-3L, -3L])
}

///|
test "long split: step==0 shrinks n to remainder (adjudication a)" {
  // gap=2, n=8: step=0, remainder=2 → 3 个边界（步长 1）
  assert_eq(long_range_split(0L, 2L, 8), [0L, 1L, 2L])
  // gap=1, n=100: step=0, remainder=1 → 2 个边界
  assert_eq(long_range_split(5L, 6L, 100), [5L, 6L])
}

///|
test "long split: Int64 extremes via BigInt carrier, no overflow (adjudication a)" {
  let lo : Int64 = -9223372036854775807L
  let hi : Int64 = 9223372036854775807L
  let parts = long_range_split(lo, hi, 4)
  assert_eq(parts[0], lo)
  assert_eq(parts[4], hi)
  // 单调且跨度均匀：gap/4 = 4611686018427387903（无余数）
  let parts2 = long_range_split(lo, hi, 2)
  assert_eq(parts2, [lo, 0L, hi])
}

///|
test "ascii split: endpoints preserved verbatim, interior digits rebuilt (adjudication a)" {
  // "a"=97, "e"=101, gap=4, n=4: step=1 → 边界 98,99,100 = b,c,d
  let parts = ascii_range_split("a", "e", 4)
  assert_eq(parts[0], "a")
  assert_eq(parts[4], "e")
  assert_eq(parts[1], "b")
  assert_eq(parts[2], "c")
  assert_eq(parts[3], "d")
}

///|
test "ascii split: radix-128 positional expansion over multi-char strings (adjudication a)" {
  // "aa" = 97*128+97 = 12513; "ab" = 12514; n=2 → 中间边界 12513.5 上取整 → 12514? gap=1 n=2: step=0 remainder=1 → n=1 退化区间
  let parts = ascii_range_split("aa", "ab", 2)
  // step==0 → n 收缩为 1 → 仅端点（端点原样保留）
  assert_eq(parts, ["aa", "ab"])
  assert_eq(parts.length(), 2)
  // "a"=97 到 "ba"=98*128+97=12641，gap=12544, n=2 → 中间 6369
  // = 49*128+97 → 数字位 [97,49]（低位在后）还原 chars a/'1'
  let parts2 = ascii_range_split("a", "ba", 2)
  assert_eq(parts2[0], "a")
  assert_eq(parts2[2], "ba")
  assert_eq(parts2.length(), 3)
  assert_eq(cc(parts2[1], 0), 49)
  assert_eq(cc(parts2[1], 1), 97)
}

///|
test "ascii split: degenerate and swap (adjudication a)" {
  assert_eq(ascii_range_split("abc", "abc", 3), ["abc", "abc"])
  assert_eq(ascii_range_split("e", "a", 4), ["e", "b", "c", "d", "a"])
}

///|
test "ascii split: interior boundaries carry high digit position (adjudication a)" {
  // "a"=97 .. "ba"=12641，n=4 → step=3136，边界 3233/6369/9505
  let parts = ascii_range_split("a", "ba", 4)
  assert_eq(parts[0], "a")
  assert_eq(parts[4], "ba")
  // 3233 = 25*128+33 → [33,25] 反转后高位 25 在前
  assert_eq(cc(parts[1], 0), 25)
  assert_eq(cc(parts[1], 1), 33)
  // 6369 = 49*128+97
  assert_eq(cc(parts[2], 0), 49)
  assert_eq(cc(parts[2], 1), 97)
  // 9505 = 74*128+33
  assert_eq(cc(parts[3], 0), 74)
  assert_eq(cc(parts[3], 1), 33)
}

///|
test "min_max_char_code: min/max scan (adjudication a)" {
  assert_eq(min_max_char_code("hello"), (101, 111))
  assert_eq(min_max_char_code("a"), (97, 97))
}

///|
test "error path: EBadCount on n<1 for both splitters (adjudication a)" {
  expect_err(
    fn() raise ShardError { ignore(long_range_split(0L, 10L, 0)) },
    "badcount",
  )
  expect_err(
    fn() raise ShardError { ignore(long_range_split(0L, 10L, -1)) },
    "badcount",
  )
  expect_err(
    fn() raise ShardError { ignore(ascii_range_split("a", "b", 0)) },
    "badcount",
  )
}

///|
test "error path: ENonAscii on code>=128 endpoint (adjudication a)" {
  let s = '你'.to_string()
  expect_err(
    fn() raise ShardError { ignore(ascii_range_split("a", s, 2)) },
    "nonascii",
  )
  expect_err(
    fn() raise ShardError { ignore(min_max_char_code("x\u{7f}y")) },
    "nonascii",
  )
}

///|
test "EDegenerate reserved: upstream null-endpoint class unreachable (adjudication a)" {
  // 退化切分不是错误；端点类型化非空 → EDegenerate 保留位不触发
  ignore(long_range_split(1L, 1L, 2))
  ignore(ascii_range_split("a", "a", 2))
}
