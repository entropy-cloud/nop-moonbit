/// W10-graphql-exec（api WI2）：RFC 6901 JSON pointer 最小子集遍历（契约证据
/// 向量断言面，与 nop-graphql-schema/src/schema/pointer.mbt 同族独立实现——
/// 此处作用于执行出口 @vae.Value 树）。段转义 `~1`→`/`、`~0`→`~`；VMap 按键、
/// VList 按十进制下标；miss/类型不符 → None（fail-quiet，断言面用）。

///|
fn parse_usize_seg(s : String) -> Int32? {
  if s.is_empty() {
    return None
  }
  let mut v = 0
  for ch in s {
    guard ch >= '0' && ch <= '9' else { return None }
    v = v * 10 + (ch.to_int() - 48)
  }
  Some(v)
}

///|
pub fn value_pointer(root : @vae.Value, ptr : String) -> @vae.Value? {
  if ptr == "" {
    return Some(root)
  }
  if !ptr.has_prefix("/") {
    return None
  }
  let mut cur : @vae.Value = root
  let segs : Array[StringView] = ptr[1:].split("/").collect()
  for seg in segs {
    let key = seg
      .to_owned()
      .replace(old="~1", new="/")
      .replace(old="~0", new="~")
    match cur {
      @vae.VMap(m) =>
        match m.get(key) {
          Some(v) => cur = v
          None => return None
        }
      @vae.VList(items) => {
        let idx = match parse_usize_seg(key) {
          Some(i) => i
          None => return None
        }
        if idx < 0 || idx >= items.length() {
          return None
        }
        cur = items[idx]
      }
      _ => return None
    }
  }
  Some(cur)
}
