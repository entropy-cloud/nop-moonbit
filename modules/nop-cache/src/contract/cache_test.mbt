/// contract 包测试：契约面形态测试（config 默认值、stats 起点为零、错误域
/// 可判别、负缓存模式文档形态的类型级演示、trait `pub(open)` 开放性证明——
/// 测试内本地类型 impl `Cache`（WI2 先例：跨包 impl 需开放 trait））。

///|
test "CacheConfig::default 全 None + ttl_jitter=0（INV-C1 配置面默认语义）" {
  let c = @contract.CacheConfig::default()
  assert_eq(c.maximum_size, None)
  assert_eq(c.expire_after_write, None)
  assert_eq(c.expire_after_access, None)
  assert_eq(c.ttl_jitter, 0)
}

///|
test "CacheStats 起点为零（LocalCache metrics 计数面对齐）" {
  let s = @contract.CacheStats::new()
  assert_eq(s.hits, 0)
  assert_eq(s.misses, 0)
  assert_eq(s.puts, 0)
  assert_eq(s.evictions, 0)
  s.hits += 1
  s.misses += 1
  assert_eq((s.hits, s.misses, s.puts, s.evictions), (1, 1, 0, 0))
}

///|
test "CacheError 域 suberror 可判别（raise/match 受检传播）" {
  let e : @contract.CacheError = @contract.CacheError::CacheReentrantError("k1")
  assert_eq(e, @contract.CacheReentrantError("k1"))
  assert_eq(
    @contract.CacheError::reentrant(),
    @contract.CacheReentrantError("reentrant compute_if_absent on same key"),
  )
  let msg = match e {
    CacheReentrantError(key) => "reentrant:\{key}"
  }
  assert_eq(msg, "reentrant:k1")
}

///|
/// `pub(open)` 开放性证明：本包测试内本地类型可 impl `Cache`
/// （工具链约束实测先例的契约面复钉；内存 Map 实现四方法直查）。

///|
struct MemCache {
  m : Map[String, @value.Value]
}

///|
pub impl @contract.Cache for MemCache with fn get(self, key) -> @value.Value? {
  self.m.get(key)
}

///|
pub impl @contract.Cache for MemCache with fn put(self, key, value) -> Unit {
  self.m[key] = value
}

///|
pub impl @contract.Cache for MemCache with fn put_if_absent(self, key, value) -> Bool {
  if self.m.contains(key) {
    false
  } else {
    self.m[key] = value
    true
  }
}

///|
pub impl @contract.Cache for MemCache with fn compute_if_absent(
  self,
  key,
  loader : (String) -> @value.Value?,
) -> @value.Value? raise @contract.CacheError {
  match self.m.get(key) {
    Some(v) => Some(v)
    None =>
      match loader(key) {
        Some(v) => {
          self.m[key] = v
          Some(v)
        }
        None => None
      }
  }
}

///|
test "trait pub(open)：测试内本地类型 impl Cache + 四方法面语义烟测（INV-C1）" {
  let c : &@contract.Cache = MemCache::{ m: Map([]), }
  c.put("k", @value.VStr("v1"))
  assert_eq(c.get("k"), Some(@value.VStr("v1")))
  assert_eq(c.put_if_absent("k", @value.VStr("v2")), false)
  assert_eq(c.get("k"), Some(@value.VStr("v1"))) // 失败方回读胜者值
  assert_eq(c.put_if_absent("k2", @value.VStr("w")), true)
  let r = c.compute_if_absent("k3", fn(_k) { Some(@value.VStr("loaded")) })
  assert_eq(r, Some(@value.VStr("loaded")))
  let r2 = c.compute_if_absent("k3", fn(_k) { Some(@value.VStr("no-load")) })
  assert_eq(r2, Some(@value.VStr("loaded"))) // 已存在不执行 loader
  let r3 = c.compute_if_absent("k4", fn(_k) { None })
  assert_eq(r3, None)
  assert_eq(c.get("k4"), None) // null-not-write
}

///|
/// 负缓存模式类型级演示：泛型结构体面 `Cache[K, Option[V]]` 实例——
/// 载值类型即 `Option[V]`，外层 `V?` 表命中/未命中，内层 `None` 表负条目。
/// 运行期语义由 local 包负缓存测试承载。

///|
fn negative_loader_demo(loader_result : Int32??) -> Int32?? {
  // loader 形 `(K) -> Option[Option[V]]`：外层 None = 不写入；Some(None) = 写负条目
  loader_result
}

///|
test "负缓存 loader 形拼写（穿透防护裁决②类型面）" {
  let neg : Int32?? = Some(None)
  let pos : Int32?? = Some(Some(7))
  assert_eq(negative_loader_demo(Some(None)), neg)
  assert_eq(negative_loader_demo(Some(Some(7))), pos)
  assert_eq(negative_loader_demo(None), None)
}
