/// INV-G5 Tarjan 强连通分量（对齐上游 `TarjanSCC.java`：迭代式防栈溢出）：
/// 显式帧栈 + 子树回传 lowLink 传播（上游 audit G11-15-01 语义——回传帧
/// 合并「刚完成的邻居」的 lowLink，而非仅最后邻居）；根判定
/// lowLink == index → 弹栈成组。SCC 输出序：起点扫描序决定（对齐上游
/// nodes 集迭代序）；分量内节点为弹栈逆序（上游 LinkedHashSet 收集序）。
/// 入参校验：nodes 空 → InvalidArgument（上游 IllegalArgumentException 面）。

///|
/// 计算 nodes 集上的全部强连通分量（每个分量为一组节点 id）。
pub fn compute_scc(
  graph : &@core.Graph,
  nodes : Array[String],
) -> Array[Array[String]] raise @core.GraphError {
  if nodes.length() == 0 {
    raise InvalidArgument("nodes must not be empty")
  }
  let index : Map[String, Int32] = Map([], capacity=8)
  let low_link : Map[String, Int32] = Map([], capacity=8)
  let on_stack : Map[String, Bool] = Map([], capacity=8)
  let stack : Array[String] = []
  let result : Array[Array[String]] = []
  let counter = [0]
  for node_id in nodes {
    if index.get(node_id) is None {
      strongconnect(
        graph, node_id, index, low_link, on_stack, stack, result, counter,
      )
    }
  }
  result
}

///|
/// 显式调用栈帧：v + 下一条待扫出边下标 + 是否子树回传帧。
priv struct Frame {
  v : String
  edge_idx : Int32
  returning : Bool
}

///|
fn strongconnect(
  graph : &@core.Graph,
  start : String,
  index : Map[String, Int32],
  low_link : Map[String, Int32],
  on_stack : Map[String, Bool],
  stack : Array[String],
  result : Array[Array[String]],
  counter : Array[Int32],
) -> Unit {
  let call_stack : Array[Frame] = [{ v: start, edge_idx: 0, returning: false, }]
  while call_stack.length() > 0 {
    let frame = call_stack.remove(call_stack.length() - 1)
    let v = frame.v
    let edge_idx = frame.edge_idx
    if !frame.returning && index.get(v) is None {
      let _ = index.set(v, counter[0])
      let _ = low_link.set(v, counter[0])
      counter[0] += 1
      stack.push(v)
      let _ = on_stack.set(v, true)
    }
    let out_edges = graph.get_out_edges(v)
    // 子树回传：合并刚完成的邻居（edge_idx - 1）的 lowLink
    // （上游 audit G11-15-01：否则首个子代含回边的 SCC 会被拆裂）
    if frame.returning && edge_idx > 0 && edge_idx - 1 < out_edges.length() {
      let w = out_edges[edge_idx - 1].target_id
      match (low_link.get(v), low_link.get(w)) {
        (Some(lv), Some(lw)) => {
          let _ = low_link.set(v, if lw < lv { lw } else { lv })
        }
        _ => ()
      }
    }
    let mut pushed_child = false
    for i in edge_idx..<out_edges.length() {
      let w = out_edges[i].target_id
      if index.get(w) is None {
        call_stack.push({ v, edge_idx: i + 1, returning: true, })
        call_stack.push({ v: w, edge_idx: 0, returning: false, })
        pushed_child = true
        break
      } else if on_stack.get(w) is Some(true) {
        match (low_link.get(v), index.get(w)) {
          (Some(lv), Some(iw)) => {
            let _ = low_link.set(v, if iw < lv { iw } else { lv })
          }
          _ => ()
        }
      }
    }
    if !pushed_child {
      if low_link.get(v) == index.get(v) {
        let scc : Array[String] = []
        while stack.length() > 0 {
          let w = stack.remove(stack.length() - 1)
          let _ = on_stack.set(w, false)
          scc.push(w)
          if w == v {
            break
          }
        }
        result.push(scc)
      }
    }
  }
}
