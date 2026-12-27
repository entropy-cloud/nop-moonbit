/// 共享字符扫描 helpers（render.mbt 先例同族实现）。

///|
fn chars_of(s : String) -> Array[Char] {
  let cs : Array[Char] = []
  for ch in s {
    cs.push(ch)
  }
  cs
}

///|
fn slice_str(cs : Array[Char], from : Int32, until : Int32) -> String {
  let sb = StringBuilder()
  for i in from..<until {
    sb.write_char(cs[i])
  }
  sb.to_string()
}

///|
fn trim_str(s : String) -> String {
  let cs = chars_of(s)
  let mut a = 0
  let mut b = cs.length()
  while a < b && is_space(cs[a]) {
    a = a + 1
  }
  while b > a && is_space(cs[b - 1]) {
    b = b - 1
  }
  slice_str(cs, a, b)
}

///|
fn is_space(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\r' || c == '\n'
}

///|
/// 在 [from, until) 内找单字符，返回下标；未找到返回 -1。
fn find_char(cs : Array[Char], from : Int32, until : Int32, c : Char) -> Int32 {
  let mut i = from
  while i < until {
    if cs[i] == c {
      return i
    }
    i = i + 1
  }
  -1
}
