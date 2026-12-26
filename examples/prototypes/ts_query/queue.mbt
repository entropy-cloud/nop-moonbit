/// 有界写队列背压（INV-T4 三件套：有界 + 拒绝 + 计数）。
/// 对齐语料 PgTelemetryStore.java:47 DEFAULT_WRITE_QUEUE_CAPACITY=1000、
/// :85-96 队列满 RejectedExecutionException → droppedWrites.incrementAndGet()
/// + warn 采样（nop.iot.telemetry.write-queue-full，丢弃计数永不静默、不随
/// drain 重置）。MoonBit kernel 版本：ArrayBlockingQueue 的阻塞语义不可照搬
/// （WI23 裁决），改写为 offer 即刻成败（false=拒绝）的非阻塞裁决；
/// 真实并发与落盘归 host（WI9 边界）。

///|
/// 有界写队列（owner §4 语义规格 3）：capacity 缺省 1000（语料
/// DEFAULT_WRITE_QUEUE_CAPACITY 同值）；dropped 丢弃计数，drain 不清零（INV-T4）。
pub(all) struct BoundedWriteQueue {
  capacity : Int32
  priv buf : Array[TelemetryRow]
  mut dropped : Int64
}

///|
/// 构造（capacity <= 0 显式拒绝：容量必须为正，无隐式钳制）。
pub fn BoundedWriteQueue::new(
  capacity : Int32,
) -> Result[BoundedWriteQueue, String] {
  if capacity <= 0 {
    return Err("BoundedWriteQueue capacity must be positive")
  }
  Ok({ capacity, buf: [], dropped: 0L, })
}

///|
/// offer 即刻成败（非阻塞，语料 AbortPolicy 拒绝面一致）：未满入队返回 true；
/// 已满丢弃并 dropped += 1 返回 false（丢弃可观测，INV-T4 不静默）。
pub fn BoundedWriteQueue::offer(self : Self, row : TelemetryRow) -> Bool {
  if self.buf.length() >= self.capacity {
    self.dropped = self.dropped + 1L
    return false
  }
  self.buf.push(row)
  true
}

///|
/// drain：FIFO 排空缓冲；**不清零 dropped**（INV-T4）。
pub fn BoundedWriteQueue::drain(self : Self) -> Array[TelemetryRow] {
  let out : Array[TelemetryRow] = []
  for r in self.buf {
    out.push(r)
  }
  self.buf.clear()
  out
}

///|
/// 丢弃计数读取（可观测出口；不随 drain 重置，INV-T4）。
pub fn BoundedWriteQueue::dropped_count(self : Self) -> Int64 {
  self.dropped
}
