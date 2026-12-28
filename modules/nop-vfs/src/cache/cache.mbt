/// WI2 契约扩展（本计划 Closed Adjudication ②(e)）：资源缓存条目刷新/失效可观察行为
/// （契约级，非文件监听）。上游锚 @5b0e96ca2489a6df411fd9bd87d782e1d67149e2：
/// ResourceCacheEntry.java:149-154（isRefreshEnabled 判定）。

///|
/// 资源缓存条目：值 + 最近装载时刻（注入单调时钟纳秒值，非 epoch——上游 R4-32
/// 单调时钟换源注记同口径）。失效后取值显式 `VfsNotFound`（Java 监视器内
/// `object = null` 失效标记的 MoonBit 形态）。
pub struct ResourceCacheEntry {
  mut value : String
  mut last_load_time_ns : Int64
  mut invalidated : Bool
}

///|
/// 构造：装载即记时（Java loadObject 写入侧 lastLoadTime 成对语义）。
pub fn ResourceCacheEntry::new(
  value : String,
  now_ns : Int64,
) -> ResourceCacheEntry {
  { value, last_load_time_ns: now_ns, invalidated: false, }
}

///|
/// 重装载：值替换 + 记时刷新（Java loadObject 再次装载的写侧语义）。
pub fn ResourceCacheEntry::mark_loaded(
  self : ResourceCacheEntry,
  value : String,
  now_ns : Int64,
) -> Unit {
  self.value = value
  self.last_load_time_ns = now_ns
  self.invalidated = false
}

///|
/// 刷新判定（Java ResourceCacheEntry.java:149-154 判定结构逐形对应）：
/// `now - last_load_time > refresh_min_interval_ms`（毫秒口径换算纳秒比较）。
/// 时钟为注入值——调用方保证单调。
pub fn ResourceCacheEntry::is_refresh_enabled(
  self : ResourceCacheEntry,
  now_ns : Int64,
  refresh_min_interval_ms : Int64,
) -> Bool {
  now_ns - self.last_load_time_ns > refresh_min_interval_ms * 1000000L
}

///|
/// 失效标记：仅打标不销毁（Java 监视器内 `object = null` 标记失效语义）。
pub fn ResourceCacheEntry::invalidate(self : ResourceCacheEntry) -> Unit {
  self.invalidated = true
}

///|
/// 取值：失效后显式 `VfsNotFound`（携带路径文本）。
pub fn ResourceCacheEntry::get(
  self : ResourceCacheEntry,
  path : String,
) -> String raise @path.VfsError {
  if self.invalidated {
    raise @path.VfsError::VfsNotFound(path)
  }
  self.value
}

///|
test "刷新判定阈值边界（ResourceCacheEntry.java:149-154 判定结构）" {
  let entry = ResourceCacheEntry::new("v1", 1000000L)
  // 间隔恰等阈值 → 不刷新（严格大于）
  assert_eq(entry.is_refresh_enabled(1000000L + 5000000000L, 5000L), false)
  // 超过阈值 → 刷新
  assert_eq(entry.is_refresh_enabled(1000000L + 5000000001L, 5000L), true)
  // 重装载刷新记时基准
  entry.mark_loaded("v2", 9000000L)
  assert_eq(entry.is_refresh_enabled(9000000L + 4999999999L, 5000L), false)
  assert_eq(entry.get("/cfg/a.json") catch { _ => "" }, "v2")
}

///|
test "失效标记：取值显式 VfsNotFound（object = null 标记语义）" {
  let entry = ResourceCacheEntry::new("v1", 0L)
  assert_eq(entry.get("/cfg/a.json") catch { _ => "" }, "v1")
  entry.invalidate()
  let miss : Result[String, Error] = Ok(entry.get("/cfg/a.json")) catch {
    err => Err(err)
  }
  match miss {
    Err(@path.VfsError::VfsNotFound(p)) => assert_eq(p, "/cfg/a.json")
    _ => fail("expected VfsNotFound")
  }
}
