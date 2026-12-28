/// INV-O1~O5 测试（黑盒）：5 纯算子语义（map 保时间戳 / filter 透传原记录 /
/// flatMap 0..N / keyed reduce 末值赢语义+缺 key context typed fail /
/// union 输入序保持） + 窗口数据类型（TimeWindow [start,end) / maxTimestamp /
/// intersects / cover / GlobalWindow Long.MAX）+ 8 接口标记形状。

///|
fn[T] rec(value : T, ts : Int64) -> StreamRecord[T] {
  { value, timestamp: ts, }
}

///|
test "O1 map/filter/flatMap preserve record timestamps" {
  let input = [rec(1, 100L), rec(2, 200L), rec(3, 300L)]
  let mapped = stream_map(input, fn(x) { x * 10 })
  assert_eq(mapped.length(), 3)
  assert_eq(mapped[1].value, 20)
  assert_eq(mapped[1].timestamp, 200L)
  let filtered = stream_filter(input, fn(x) { x % 2 == 1 })
  assert_eq(filtered.length(), 2)
  // filter passes through the original record (identity, not a copy)
  assert_eq(filtered[0], input[0])
  let flat = stream_flat_map(input, fn(x) {
    if x == 2 {
      []
    } else {
      [x, x * 100]
    }
  })
  assert_eq(flat.length(), 4)
  assert_eq(flat[1].timestamp, 100L)
  assert_eq(flat[3].value, 300)
}

///|
test "O2 keyed reduce: last-value-wins running reduction + first value passthrough" {
  let state : Map[String, Int32] = Map([])
  let add = fn(a : Int32, b : Int32) { a + b }
  let (s1, o1) = reduce_step(state, Some("k1"), rec(5, 10L), add)
  // first value for the key → element emitted unchanged
  assert_eq(o1.value, 5)
  assert_eq(o1.timestamp, 10L)
  let (s2, o2) = reduce_step(s1, Some("k1"), rec(7, 20L), add)
  assert_eq(o2.value, 12)
  assert_eq(o2.timestamp, 20L)
  let (s3, o3) = reduce_step(s2, Some("k1"), rec(1, 30L), add)
  assert_eq(o3.value, 13)
  // independent keys
  let (s4, _) = reduce_step(s3, Some("k2"), rec(100, 40L), add)
  assert_eq(s4.get("k1").unwrap(), 13)
  assert_eq(s4.get("k2").unwrap(), 100)
  // purity: input state unchanged by a step
  assert_eq(state.get("k1") is None, true)
}

///|
test "O2 reduce without key context = typed fail (ERR_STREAM_OPERATOR_ERROR)" {
  let state : Map[String, Int32] = Map([])
  try {
    let _ = reduce_step(state, None, rec(1, 1L), fn(a, b) { a + b })
    assert_eq(true, false)
  } catch {
    op_err =>
      match op_err {
        EReduceRequiresKeyContext(msg) =>
          assert_eq(msg.contains("requires key context"), true)
        _ => assert_eq(true, false)
      }
  }
}

///|
test "O3 union preserves input order across branches" {
  let a = [rec("a1", 1L), rec("a2", 2L)]
  let b = [rec("b1", 3L)]
  let c : Array[StreamRecord[String]] = []
  let merged = stream_union([a, b, c])
  assert_eq(merged.length(), 3)
  assert_eq(merged[0].value, "a1")
  assert_eq(merged[2].value, "b1")
  let empty : Array[Array[StreamRecord[Int32]]] = []
  assert_eq(stream_union(empty).length(), 0)
}

///|
test "O4 TimeWindow: [start,end) semantics + intersects + cover" {
  let w1 : TimeWindow = { start: 0L, end_: 10L, }
  let w2 : TimeWindow = { start: 10L, end_: 20L, }
  let w3 : TimeWindow = { start: 5L, end_: 15L, }
  // maxTimestamp = end - 1
  assert_eq(w1.max_timestamp(), 9L)
  // adjacent windows do not intersect (shared only the exclusive end)
  assert_eq(w1.intersects(w2), false)
  assert_eq(w1.intersects(w3), true)
  let cov = w1.cover(w3)
  assert_eq(cov.start, 0L)
  assert_eq(cov.end_, 15L)
  // single-millisecond overlap
  let w4 : TimeWindow = { start: 9L, end_: 10L, }
  assert_eq(w1.intersects(w4), true)
}

///|
test "O5 GlobalWindow maxTimestamp = Long.MAX_VALUE" {
  assert_eq(GlobalWindow::max_timestamp(), 9223372036854775807L)
  ignore(GlobalWindow::new())
}

///|
test "O6 operator face shapes: 8 interfaces/markers as enum/struct" {
  let chained : StreamOperatorFace = { chaining: Always, }
  assert_eq(chained.chaining, Always)
  let head : StreamOperatorFace = { chaining: Head, }
  assert_eq(head.chaining == Head, true)
  let one_in : OneInputStreamOperatorFace = OneInputStreamOperatorFace::{ }
  let in_f : InputFace = InputFace::{ }
  let out_f : OutputFace = OutputFace::{ }
  let trig : TriggerableFace = TriggerableFace::{ }
  let share : ShareableFace = ShareableFace::{ }
  ignore(one_in)
  ignore(in_f)
  ignore(out_f)
  ignore(trig)
  ignore(share)
  let kc = KeyContext::new()
  assert_eq(kc.current_key is None, true)
  kc.current_key = Some("k42")
  assert_eq(kc.current_key.unwrap(), "k42")
}
