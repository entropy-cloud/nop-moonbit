# src/op — 算子/窗口面

上游 io.nop.stream.core.operators 纯算子子集 + windowing/windows @5b0e96ca。

- 8 接口/标记：StreamOperator/OneInputStreamOperator/Input/Output/
  Triggerable/Shareable/KeyContext struct 形状 + ChainingStrategy 三值 enum
  （INV-O6）。
- 5 纯算子：stream_map（时间戳保持）/stream_filter（透传原记录）/
  stream_flat_map（0..N Collector 语义）/reduce_step（keyed 末值赢
  D1=(a) 语义，缺 key context typed fail）/stream_union（输入序保持）
  （INV-O1~O3）。
- TimeWindow [start,end)（maxTimestamp=end-1/intersects/cover）+
  GlobalWindow Long.MAX（INV-O4/O5）。
