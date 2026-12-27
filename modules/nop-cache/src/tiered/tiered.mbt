/// INV-T1 两级缓存组合（Draft Review 裁决①：TieredCache miss-promotion +
/// 分层写入 + 近层优先，纯逻辑组合满足 module map 职责行「两级/多级缓存」面）：
/// near (L1) / far (L2) 均为注入的 `&@contract.Cache`（组合不复制算法面）。
/// - get：L1 miss → L2 hit → promote 回填 L1（write-back 一次）→ 返回；
///   双 miss = miss。查找顺序严格近层优先（L1 先于 L2，测试以调用序探针钉定）。
/// - put / put_if_absent / compute_if_absent：write-through 两层同写
///   （put_if_absent 胜者判定近层优先；compute_if_absent loader None 负结果
///   两层均不写——null-not-write 契约贯穿）。
/// - 重入守卫：TieredCache 自持 loading 集，同 key 重入 raise
///   `CacheReentrantError`（INV-C1 重入裁决在组合面贯彻）。
/// - 统计面：TieredCache 自持 CacheStats（组合级 hits/misses/puts），
///   分量统计经 L1/L2 实例 `stats()` 直读。
/// - 方法面：四方法以 pub 类型方法承载全语义（trait impl 委托——impl 方法不可
///   直接 dot 调用，工具链需显式 promote）。
/// 分布式/真 L2（Redis 等）= 宿主 FFI 降级（README 声明）。

///|
/// 两级缓存（近层 L1 优先、回填 promote、write-through）。
pub struct TieredCache {
  near : &@contract.Cache
  far : &@contract.Cache
  loading : Array[String]
  stats : @contract.CacheStats
}

///|
/// 构造：`near` = L1（近层，如本地 LRU）、`far` = L2（远层，宿主面可为 FFI 适配）。
pub fn TieredCache::new(
  near : &@contract.Cache,
  far : &@contract.Cache,
) -> TieredCache {
  { near, far, loading: [], stats: @contract.CacheStats::new(), }
}

///|
/// 组合级统计（对齐 LocalCache metrics 计数面）。
pub fn TieredCache::stats(self : TieredCache) -> @contract.CacheStats {
  self.stats
}

///|
/// get 全实例语义：近层优先（L1 命中不触 L2；L1 miss → L2 hit → promote 回填）。
pub fn TieredCache::get(self : TieredCache, key : String) -> @value.Value? {
  match self.near.get(key) {
    Some(v) => {
      self.stats.hits += 1
      Some(v)
    }
    None =>
      match self.far.get(key) {
        Some(v) => {
          // promote：L2 hit 回填 L1（write-back 一次）
          self.near.put(key, v)
          self.stats.hits += 1
          Some(v)
        }
        None => {
          self.stats.misses += 1
          None
        }
      }
  }
}

///|
/// put 全实例语义：write-through 两层同写。
pub fn TieredCache::put(
  self : TieredCache,
  key : String,
  value : @value.Value,
) -> Unit {
  self.near.put(key, value)
  self.far.put(key, value)
  self.stats.puts += 1
}

///|
/// put_if_absent 全实例语义：胜者判定近层优先；L2 胜者值 promote 回填 L1；
/// 失败方经 get 回读胜者值（契约测试钉定）。
pub fn TieredCache::put_if_absent(
  self : TieredCache,
  key : String,
  value : @value.Value,
) -> Bool {
  match self.near.get(key) {
    Some(_) => false
    None =>
      match self.far.get(key) {
        Some(v) => {
          self.near.put(key, v)
          false
        }
        None => {
          let won = self.near.put_if_absent(key, value)
          let _ = self.far.put_if_absent(key, value)
          if won {
            self.stats.puts += 1
          }
          won
        }
      }
  }
}

///|
/// compute_if_absent 全实例语义：近层优先任一命中即不执行 loader；
/// 双 miss 单次 loader；Some(v) write-through 两层；None 两层均不写；
/// 同 key 重入 raise `CacheReentrantError`。
pub fn TieredCache::compute_if_absent(
  self : TieredCache,
  key : String,
  loader : (String) -> @value.Value?,
) -> @value.Value? raise @contract.CacheError {
  if self.loading.contains(key) {
    raise @contract.CacheError::reentrant()
  }
  match self.near.get(key) {
    Some(v) => return Some(v)
    None => ()
  }
  match self.far.get(key) {
    Some(v) => {
      self.near.put(key, v)
      return Some(v)
    }
    None => ()
  }
  self.loading.push(key)
  let loaded = loader(key)
  remove_key(self.loading, key)
  match loaded {
    Some(v) => {
      self.near.put(key, v)
      self.far.put(key, v)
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
/// 重入守卫清理（与 local 包同形：loader 返回后必经路径）。
fn remove_key(loading : Array[String], key : String) -> Unit {
  for i, k in loading {
    if k == key {
      let _ = loading.remove(i)
      return
    }
  }
}

///|
/// 契约 trait 实例（委托 pub 类型方法——impl 方法不可直接 dot 调用）。
pub impl @contract.Cache for TieredCache with fn get(self, key) -> @value.Value? {
  self.get(key)
}

///|
pub impl @contract.Cache for TieredCache with fn put(self, key, value) -> Unit {
  self.put(key, value)
}

///|
pub impl @contract.Cache for TieredCache with fn put_if_absent(self, key, value) -> Bool {
  self.put_if_absent(key, value)
}

///|
pub impl @contract.Cache for TieredCache with fn compute_if_absent(
  self,
  key,
  loader : (String) -> @value.Value?,
) -> @value.Value? raise @contract.CacheError {
  self.compute_if_absent(key, loader)
}
