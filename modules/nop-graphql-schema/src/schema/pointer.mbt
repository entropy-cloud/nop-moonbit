/// WI1 (nop-api-compat) JSON pointer helper: minimal `/a/b/c` traversal used by the
/// contract evidence vectors in the nop-compat suite graphql:Query case shape
/// (`json-pointer-equals` / `exists` 形状断言消费面——不发明新断言类型）。
///
/// 形参语义与 RFC 6901 一致的最小子集：以 `/` 分段，逐段对 Object 取键；
/// 纯数字段对 Array 取下标（suite case 形 `/data/fields/0/type` 需要）；
/// 未命中 → None。

///|
fn seg_index(seg : StringView) -> Int32? {
  let mut idx = 0
  for ch in seg {
    if !(ch >= '0' && ch <= '9') {
      return None
    }
    idx = idx * 10 + (ch.to_int() - '0'.to_int())
  }
  Some(idx)
}

///|
pub fn pointer_get(json : @json.Json, pointer : String) -> @json.Json? {
  let segs = pointer.split("/").filter(fn(s) { s != "" }).collect()
  let mut cur : @json.Json? = Some(json)
  for seg in segs {
    let c = match cur {
      Some(c) => c
      None => return None
    }
    match c {
      @json.Object(map) => cur = map.get(seg.to_owned())
      @json.Array(items) =>
        match seg_index(seg) {
          Some(idx) => cur = items.get(idx)
          None => return None
        }
      _ => return None
    }
  }
  cur
}
