/// INV-J3 段管线融合优化（对齐上游 `SegmentOptimizer.java` + 绑定约束④）：
/// 遍历段序列，连续 Property 段积攒——flushPendingProps：单 Property 原样
/// 保留、≥2 融合为 `FusedProperty`；非 Property 段先 flush 再原样透传。
/// 本期无编译缓存（绑定约束⑤；上游 `JsonPathCompiler.java` 的
/// `LocalCache<String, List<Segment>>` 面降级——compile 每次重解析，
/// Deferred 注入式后续 WI）。

///|
/// 融合连续 Property 段（对齐上游 `SegmentOptimizer.optimize`）。
pub fn optimize(segs : Array[Segment]) -> Array[Segment] {
  let out : Array[Segment] = []
  let pending : Array[String] = []
  for seg in segs {
    match seg {
      Property(name) => pending.push(name)
      _ => {
        flush_pending(out, pending)
        out.push(seg)
      }
    }
  }
  flush_pending(out, pending)
  out
}

///|
fn flush_pending(out : Array[Segment], pending : Array[String]) -> Unit {
  if pending.length() == 1 {
    out.push(Property(pending[0]))
  } else if pending.length() > 1 {
    out.push(FusedProperty(pending.copy()))
  }
  pending.clear()
}
