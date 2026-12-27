/// INV-L1 本地缓存算法面（Evidence §3/§4：Caffeine W-TinyLFU 的可移植算法降级面）：
/// - `LruCache`：容量 + 访问序驱逐（命中/覆盖即移至最新端，满时驱逐最旧端）。
/// - `LfuCache`：频率驱逐（访问计频，满时驱逐最低频；同频取最旧访问序）。
/// - `TtlCache`：写/访问过期——时钟注入 `now : () -> Int`（tick 任意单位，测试
///   确定性）；`ttl_jitter` 经注入 `jitter : () -> Int` 确定性施加于过期时刻
///   （裁决②雪崩防护；jitter 返回值由测试注入钉定）。
///
/// 契约面：三结构体全泛型 `[K, V]`（INV-C1 工具链裁决：泛型 trait 不可声明，
/// 契约 trait 单态化为 `[String, Value]` 实例）——四方法面（get/put/put_if_absent/
/// compute_if_absent）以同名泛型方法承载全实例语义，契约 trait impl 落
/// `[String, @value.Value]` 具体实例（委托泛型方法）；单线程重入语义全实例一致
/// （`compute_if_absent` 重入显式 raise `CacheReentrantError`，loading 守卫）。
/// 统计面：各实现自持 `CacheStats`（hits/misses/puts/evictions），TTL 过期移除
/// 计 evictions（对齐 Caffeine 过期计入 eviction 口径）。
///
/// 容量边界裁决：capacity >= 1（构造即定；0 容量与 Caffeine maximumSize=0 语义
/// 同形——写入即驱逐，见测试）。非 W-TinyLFU：经典 LRU/LFU 代替，README 降级声明。

///|
/// 重入守卫清理：移除 loading 集中的 key（loader 返回后必经路径）。
fn[K : Eq] remove_key(loading : Array[K], key : K) -> Unit {
  for i, k in loading {
    if k == key {
      let _ = loading.remove(i)
      return
    }
  }
}

///|
/// 通用线性扫描定位（小容量语义面；K 结构等值即可，不引入额外界）。
/// 返回命中下标或 None。
fn[K : Eq, V] find_entry(entries : Array[(K, V)], key : K) -> Int32? {
  for i, entry in entries {
    let (k, _) = entry
    if k == key {
      return Some(i)
    }
  }
  None
}

///|
/// 驱逐最旧端（下标 0）并计 evictions。
fn[K, V] evict_oldest(
  entries : Array[(K, V)],
  stats : @contract.CacheStats,
) -> Unit {
  if entries.length() > 0 {
    let _ = entries.remove(0)
    stats.evictions += 1
  }
}

///|
/// LRU：容量 + 访问序驱逐。
/// `entries` 即访问序数组（下标 0 最旧、末端最新）；get/put 命中均移至末端
/// （access-order）。容量满时先驱逐下标 0 再插入。
pub struct LruCache[K, V] {
  capacity : Int32
  entries : Array[(K, V)]
  /// compute_if_absent 重入守卫：执行中的 key 集（INV-C1 重入裁决）
  loading : Array[K]
  stats : @contract.CacheStats
}

///|
pub fn[K, V] LruCache::new(capacity : Int32) -> LruCache[K, V] {
  { capacity, entries: [], loading: [], stats: @contract.CacheStats::new(), }
}

///|
pub fn[K, V] LruCache::stats(self : LruCache[K, V]) -> @contract.CacheStats {
  self.stats
}

///|
pub fn[K, V] LruCache::size(self : LruCache[K, V]) -> Int32 {
  self.entries.length()
}

///|
pub fn[K, V] LruCache::touch(self : LruCache[K, V], index : Int32) -> Unit {
  let entry = self.entries[index]
  let _ = self.entries.remove(index)
  self.entries.push(entry)
}

///|
/// get 全实例语义（access-order 续命 + hits/misses 计数）。
pub fn[K : Eq, V] LruCache::get(self : LruCache[K, V], key : K) -> V? {
  match find_entry(self.entries, key) {
    Some(i) => {
      self.touch(i)
      self.stats.hits += 1
      let (_, v) = self.entries[self.entries.length() - 1]
      Some(v)
    }
    None => {
      self.stats.misses += 1
      None
    }
  }
}

///|
/// put 全实例语义（覆盖移至最新端；容量满先驱逐；0 容量写入即驱逐）。
pub fn[K : Eq, V] LruCache::put(
  self : LruCache[K, V],
  key : K,
  value : V,
) -> Unit {
  match find_entry(self.entries, key) {
    Some(i) => {
      self.entries[i] = (key, value)
      self.touch(i)
      self.stats.puts += 1
    }
    None => {
      if self.capacity <= 0 {
        self.stats.puts += 1
        self.stats.evictions += 1
        return
      }
      if self.entries.length() >= self.capacity {
        evict_oldest(self.entries, self.stats)
      }
      self.entries.push((key, value))
      self.stats.puts += 1
    }
  }
}

///|
/// put_if_absent 全实例语义（check-then-act 原子，INV-C1）。
pub fn[K : Eq, V] LruCache::put_if_absent(
  self : LruCache[K, V],
  key : K,
  value : V,
) -> Bool {
  match find_entry(self.entries, key) {
    Some(_) => false
    None => {
      if self.capacity <= 0 {
        // 0 容量：写入即驱逐（与 Caffeine maximumSize=0 同形）
        self.stats.puts += 1
        self.stats.evictions += 1
        return true
      }
      if self.entries.length() >= self.capacity {
        evict_oldest(self.entries, self.stats)
      }
      self.entries.push((key, value))
      self.stats.puts += 1
      true
    }
  }
}

///|
/// compute_if_absent 全实例语义（单一胜者 + null-not-write + 重入裁决，INV-C1）。
pub fn[K : Eq, V] LruCache::compute_if_absent(
  self : LruCache[K, V],
  key : K,
  loader : (K) -> V?,
) -> V? raise @contract.CacheError {
  if self.loading.contains(key) {
    raise @contract.CacheError::reentrant()
  }
  match find_entry(self.entries, key) {
    Some(i) => {
      // 已存在 key 不执行 loader（单一胜者契约）
      self.touch(i)
      self.stats.hits += 1
      let (_, v) = self.entries[self.entries.length() - 1]
      Some(v)
    }
    None => {
      self.loading.push(key)
      let loaded = loader(key)
      remove_key(self.loading, key)
      match loaded {
        Some(v) => {
          let _ = self.put_if_absent(key, v)
          Some(v)
        }
        // null-not-write：loader None 不写入，返回 None
        None => {
          self.stats.misses += 1
          None
        }
      }
    }
  }
}

///|
/// 契约 trait 实例（INV-C1 单态化裁决：`[String, @value.Value]`，委托泛型方法）。
pub impl @contract.Cache for LruCache[String, @value.Value] with fn get(
  self,
  key,
) -> @value.Value? {
  self.get(key)
}

///|
pub impl @contract.Cache for LruCache[String, @value.Value] with fn put(
  self,
  key,
  value,
) -> Unit {
  self.put(key, value)
}

///|
pub impl @contract.Cache for LruCache[String, @value.Value] with fn put_if_absent(
  self,
  key,
  value,
) -> Bool {
  self.put_if_absent(key, value)
}

///|
pub impl @contract.Cache for LruCache[String, @value.Value] with fn compute_if_absent(
  self,
  key,
  loader : (String) -> @value.Value?,
) -> @value.Value? raise @contract.CacheError {
  self.compute_if_absent(key, loader)
}

///|
/// LFU：频率驱逐。访问计频（get 命中/put/compute 均计），满时驱逐最低频；
/// 同频取访问序最旧端（`entries` 末端即最近访问，与 LRU 同数组序）。
pub struct LfuCache[K, V] {
  capacity : Int32
  entries : Array[(K, V)]
  freqs : Array[Int32]
  loading : Array[K]
  stats : @contract.CacheStats
}

///|
pub fn[K, V] LfuCache::new(capacity : Int32) -> LfuCache[K, V] {
  {
    capacity,
    entries: [],
    freqs: [],
    loading: [],
    stats: @contract.CacheStats::new(),
  }
}

///|
pub fn[K, V] LfuCache::stats(self : LfuCache[K, V]) -> @contract.CacheStats {
  self.stats
}

///|
pub fn[K, V] LfuCache::size(self : LfuCache[K, V]) -> Int32 {
  self.entries.length()
}

///|
/// 命中下标的计频 + 移至最新端（同频 tie-break：最旧访问序先驱逐）。
pub fn[K, V] LfuCache::touch(self : LfuCache[K, V], index : Int32) -> Unit {
  self.freqs[index] += 1
  let entry = self.entries[index]
  let f = self.freqs[index]
  let _ = self.entries.remove(index)
  let _ = self.freqs.remove(index)
  self.entries.push(entry)
  self.freqs.push(f)
}

///|
/// 驱逐最低频（同频取下标最小 = 访问序最旧）。
pub fn[K, V] LfuCache::evict_lfu(self : LfuCache[K, V]) -> Unit {
  if self.entries.length() == 0 {
    return
  }
  let mut victim = 0
  for i in 1..<self.entries.length() {
    if self.freqs[i] < self.freqs[victim] {
      victim = i
    }
  }
  let _ = self.entries.remove(victim)
  let _ = self.freqs.remove(victim)
  self.stats.evictions += 1
}

///|
pub fn[K : Eq, V] LfuCache::get(self : LfuCache[K, V], key : K) -> V? {
  match find_entry(self.entries, key) {
    Some(i) => {
      self.touch(i)
      self.stats.hits += 1
      let (_, v) = self.entries[self.entries.length() - 1]
      Some(v)
    }
    None => {
      self.stats.misses += 1
      None
    }
  }
}

///|
pub fn[K : Eq, V] LfuCache::put(
  self : LfuCache[K, V],
  key : K,
  value : V,
) -> Unit {
  match find_entry(self.entries, key) {
    Some(i) => {
      self.entries[i] = (key, value)
      self.touch(i)
      self.stats.puts += 1
    }
    None => {
      if self.capacity <= 0 {
        self.stats.puts += 1
        self.stats.evictions += 1
        return
      }
      if self.entries.length() >= self.capacity {
        self.evict_lfu()
      }
      self.entries.push((key, value))
      self.freqs.push(1)
      self.stats.puts += 1
    }
  }
}

///|
pub fn[K : Eq, V] LfuCache::put_if_absent(
  self : LfuCache[K, V],
  key : K,
  value : V,
) -> Bool {
  match find_entry(self.entries, key) {
    Some(_) => false
    None => {
      if self.capacity <= 0 {
        self.stats.puts += 1
        self.stats.evictions += 1
        return true
      }
      if self.entries.length() >= self.capacity {
        self.evict_lfu()
      }
      self.entries.push((key, value))
      self.freqs.push(1)
      self.stats.puts += 1
      true
    }
  }
}

///|
pub fn[K : Eq, V] LfuCache::compute_if_absent(
  self : LfuCache[K, V],
  key : K,
  loader : (K) -> V?,
) -> V? raise @contract.CacheError {
  if self.loading.contains(key) {
    raise @contract.CacheError::reentrant()
  }
  match find_entry(self.entries, key) {
    Some(i) => {
      self.touch(i)
      self.stats.hits += 1
      let (_, v) = self.entries[self.entries.length() - 1]
      Some(v)
    }
    None => {
      self.loading.push(key)
      let loaded = loader(key)
      remove_key(self.loading, key)
      match loaded {
        Some(v) => {
          let _ = self.put_if_absent(key, v)
          Some(v)
        }
        None => {
          self.stats.misses += 1
          None
        }
      }
    }
  }
}

///|
/// 契约 trait 实例（INV-C1 单态化裁决：`[String, @value.Value]`，委托泛型方法）。
pub impl @contract.Cache for LfuCache[String, @value.Value] with fn get(
  self,
  key,
) -> @value.Value? {
  self.get(key)
}

///|
pub impl @contract.Cache for LfuCache[String, @value.Value] with fn put(
  self,
  key,
  value,
) -> Unit {
  self.put(key, value)
}

///|
pub impl @contract.Cache for LfuCache[String, @value.Value] with fn put_if_absent(
  self,
  key,
  value,
) -> Bool {
  self.put_if_absent(key, value)
}

///|
pub impl @contract.Cache for LfuCache[String, @value.Value] with fn compute_if_absent(
  self,
  key,
  loader : (String) -> @value.Value?,
) -> @value.Value? raise @contract.CacheError {
  self.compute_if_absent(key, loader)
}

///|
/// TTL：写/访问过期。时钟注入（tick 任意单位）；写入时刻计算过期点
/// `expire_at = now + ttl + jitter()`（ttl = expire_after_write 优先、否则
/// expire_after_access、均未配置 = 不过期）；get 命中时若配置访问过期则滑动
/// 续期 `expire_at = now + expire_after_access + jitter()`。过期移除计
/// evictions + 该次 get 计 miss。
pub struct TtlCache[K, V] {
  expire_after_write : Int32?
  expire_after_access : Int32?
  ttl_jitter : Int32
  now : () -> Int32
  jitter : () -> Int32
  /// entry = (value, expire_at)；expire_at None = 不过期
  entries : Array[(K, V, Int32?)]
  loading : Array[K]
  stats : @contract.CacheStats
}

///|
/// 构造（显式面）。`jitter` 为注入的确定性抖动函数（裁决②：返回值由测试注入
/// 钉定，如恒 5 模拟固定抖动；生产面接宿主随机源 = 宿主 FFI）。
pub fn[K, V] TtlCache::new(
  now~ : () -> Int32,
  jitter~ : () -> Int32,
  expire_after_write? : Int32,
  expire_after_access? : Int32,
  ttl_jitter~ : Int32 = 0,
) -> TtlCache[K, V] {
  {
    expire_after_write,
    expire_after_access,
    ttl_jitter,
    now,
    jitter,
    entries: [],
    loading: [],
    stats: @contract.CacheStats::new(),
  }
}

///|
/// 配置面构造（INV-C1 CacheConfig 映射：expire_after_write/access + ttl_jitter；
/// `maximum_size` 归 Lru/Lfu 容量面，本实现无界——README 声明）。
pub fn[K, V] TtlCache::from_config(
  config : @contract.CacheConfig,
  now~ : () -> Int32,
  jitter~ : () -> Int32,
) -> TtlCache[K, V] {
  {
    expire_after_write: config.expire_after_write,
    expire_after_access: config.expire_after_access,
    ttl_jitter: config.ttl_jitter,
    now,
    jitter,
    entries: [],
    loading: [],
    stats: @contract.CacheStats::new(),
  }
}

///|
pub fn[K, V] TtlCache::stats(self : TtlCache[K, V]) -> @contract.CacheStats {
  self.stats
}

///|
pub fn[K, V] TtlCache::size(self : TtlCache[K, V]) -> Int32 {
  self.entries.length()
}

///|
/// 三元条目版线性扫描（TtlCache 用）。
fn[K : Eq, V] find_entry3(entries : Array[(K, V, Int32?)], key : K) -> Int32? {
  for i, entry in entries {
    let (k, _, _) = entry
    if k == key {
      return Some(i)
    }
  }
  None
}

///|
/// 过期点计算：`now + ttl + jitter()`；ttl 未配置（None）= 不过期。
/// ttl_jitter 施加于每个新过期点（雪崩防护最小形式）。
pub fn[K, V] TtlCache::expire_at_for(
  self : TtlCache[K, V],
  ttl : Int32?,
) -> Int32? {
  match ttl {
    None => None
    Some(t) => Some((self.now)() + t + (self.jitter)())
  }
}

///|
/// 写入 ttl：expire_after_write 优先，否则 expire_after_access，否则不过期。
pub fn[K, V] TtlCache::write_ttl(self : TtlCache[K, V]) -> Int32? {
  match self.expire_after_write {
    Some(t) => Some(t)
    None => self.expire_after_access
  }
}

///|
pub fn[K, V] TtlCache::is_expired(
  self : TtlCache[K, V],
  expire_at : Int32?,
) -> Bool {
  match expire_at {
    None => false
    Some(at) => (self.now)() >= at
  }
}

///|
/// 移除下标 i 的过期条目（计 evictions）。
pub fn[K, V] TtlCache::expire_at_index(
  self : TtlCache[K, V],
  index : Int32,
) -> Unit {
  let _ = self.entries.remove(index)
  self.stats.evictions += 1
}

///|
pub fn[K : Eq, V] TtlCache::get(self : TtlCache[K, V], key : K) -> V? {
  match find_entry3(self.entries, key) {
    Some(i) => {
      let (_, v, expire_at) = self.entries[i]
      if self.is_expired(expire_at) {
        self.expire_at_index(i)
        self.stats.misses += 1
        return None
      }
      // 访问过期面：命中滑动续期（未配置访问过期 = 保持原过期点不变）
      let new_at = match self.expire_after_access {
        Some(_) => self.expire_at_for(self.expire_after_access)
        None => expire_at
      }
      self.entries[i] = (key, v, new_at)
      self.stats.hits += 1
      Some(v)
    }
    None => {
      self.stats.misses += 1
      None
    }
  }
}

///|
pub fn[K : Eq, V] TtlCache::put(
  self : TtlCache[K, V],
  key : K,
  value : V,
) -> Unit {
  let at = self.expire_at_for(self.write_ttl())
  match find_entry3(self.entries, key) {
    Some(i) => {
      self.entries[i] = (key, value, at)
      self.stats.puts += 1
    }
    None => {
      self.entries.push((key, value, at))
      self.stats.puts += 1
    }
  }
}

///|
pub fn[K : Eq, V] TtlCache::put_if_absent(
  self : TtlCache[K, V],
  key : K,
  value : V,
) -> Bool {
  match find_entry3(self.entries, key) {
    Some(i) => {
      // 已存在：过期语义判定——过期条目视为 absent（移除后写入）
      let (_, _, expire_at) = self.entries[i]
      if self.is_expired(expire_at) {
        self.expire_at_index(i)
      } else {
        return false
      }
      let at = self.expire_at_for(self.write_ttl())
      self.entries.push((key, value, at))
      self.stats.puts += 1
      true
    }
    None => {
      let at = self.expire_at_for(self.write_ttl())
      self.entries.push((key, value, at))
      self.stats.puts += 1
      true
    }
  }
}

///|
pub fn[K : Eq, V] TtlCache::compute_if_absent(
  self : TtlCache[K, V],
  key : K,
  loader : (K) -> V?,
) -> V? raise @contract.CacheError {
  if self.loading.contains(key) {
    raise @contract.CacheError::reentrant()
  }
  match find_entry3(self.entries, key) {
    Some(i) => {
      let (_, v, expire_at) = self.entries[i]
      if self.is_expired(expire_at) {
        self.expire_at_index(i)
      } else {
        self.stats.hits += 1
        return Some(v)
      }
    }
    None => ()
  }
  self.loading.push(key)
  let loaded = loader(key)
  remove_key(self.loading, key)
  match loaded {
    Some(v) => {
      let at = self.expire_at_for(self.write_ttl())
      self.entries.push((key, v, at))
      self.stats.puts += 1
      Some(v)
    }
    None => {
      self.stats.misses += 1
      None
    }
  }
}

///|
/// 契约 trait 实例（INV-C1 单态化裁决：`[String, @value.Value]`，委托泛型方法）。
pub impl @contract.Cache for TtlCache[String, @value.Value] with fn get(
  self,
  key,
) -> @value.Value? {
  self.get(key)
}

///|
pub impl @contract.Cache for TtlCache[String, @value.Value] with fn put(
  self,
  key,
  value,
) -> Unit {
  self.put(key, value)
}

///|
pub impl @contract.Cache for TtlCache[String, @value.Value] with fn put_if_absent(
  self,
  key,
  value,
) -> Bool {
  self.put_if_absent(key, value)
}

///|
pub impl @contract.Cache for TtlCache[String, @value.Value] with fn compute_if_absent(
  self,
  key,
  loader : (String) -> @value.Value?,
) -> @value.Value? raise @contract.CacheError {
  self.compute_if_absent(key, loader)
}
