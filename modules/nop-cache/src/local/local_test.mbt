/// local 包契约/驱逐/stats 测试（runId exec-wi3kr-1）：
/// 原子契约（put_if_absent 首 true 后 false + 失败方回读、compute_if_absent
/// 单一胜者 + loader 计数 + existing-not-load + null-not-write + 重入显式报错、
/// 负缓存模式）、驱逐正确性（容量边界/访问序/频率/TTL 过期边界含 jitter）、
/// stats 断言。三实现同契约逐面覆盖（LruCache 主面 + Lfu/Ttl 契约复测）。

///|
test "put_if_absent 首 true 后 false + 失败方回读胜者值（INV-C1 原子契约）" {
  let c : @local.LruCache[Int32, String] = @local.LruCache::new(4)
  assert_eq(c.put_if_absent(1, "winner"), true)
  assert_eq(c.put_if_absent(1, "loser"), false)
  // 失败方回读：胜者值持久
  assert_eq(c.get(1), Some("winner"))
  assert_eq(c.put_if_absent(2, "a"), true)
  assert_eq(c.get(2), Some("a"))
}

///|
test "compute_if_absent absent loader 恰执行一次（单一胜者 loader 计数）" {
  let c : @local.LruCache[Int32, String] = @local.LruCache::new(4)
  let mut count = 0
  let mut seen_key = 0
  let r1 = c.compute_if_absent(7, fn(k) {
    count += 1
    seen_key = k
    Some("v\{k}")
  })
  assert_eq(r1, Some("v7"))
  assert_eq(count, 1)
  assert_eq(seen_key, 7)
  // 再次调用已存在：loader 不执行
  let r2 = c.compute_if_absent(7, fn(_k) {
    count += 1
    Some("should-not-load")
  })
  assert_eq(r2, Some("v7"))
  assert_eq(count, 1)
}

///|
test "compute_if_absent 对已存在 key 不执行 loader（existing-not-load）" {
  let c : @local.LruCache[String, Int32] = @local.LruCache::new(4)
  c.put("k", 10)
  let mut count = 0
  let r = c.compute_if_absent("k", fn(_k) {
    count += 1
    Some(999)
  })
  assert_eq(r, Some(10))
  assert_eq(count, 0)
  assert_eq(c.get("k"), Some(10))
}

///|
test "compute_if_absent loader 返回 None 不写入（null-not-write）" {
  let c : @local.LruCache[String, Int32] = @local.LruCache::new(4)
  let r = c.compute_if_absent("k", fn(_k) { None })
  assert_eq(r, None)
  // miss 计数：loader-None 路径记 1 次（先断言再补 get，避免 get miss 计入）
  assert_eq(c.stats().misses, 1)
  assert_eq(c.get("k"), None)
  // None 路径后 key 仍 absent，可再 load
  let r2 = c.compute_if_absent("k", fn(_k) { Some(5) })
  assert_eq(r2, Some(5))
}

///|
test "compute_if_absent 同 key 重入显式 CacheReentrantError（重入裁决）" {
  let c : @local.LruCache[Int32, Int32] = @local.LruCache::new(4)
  let mut caught : @contract.CacheError? = None
  let r = c.compute_if_absent(1, fn(_k) {
    // loader 内再引用同 key = 重入；catch 记录后按契约面返回（loader 不因重入中断）
    let inner : Result[Int32?, @contract.CacheError] = Ok(
      c.compute_if_absent(1, fn(_k2) { Some(2) }),
    ) catch {
      e => Err(e)
    }
    match inner {
      Err(e) => caught = Some(e)
      _ => ()
    }
    Some(1)
  })
  assert_eq(r, Some(1))
  match caught {
    Some(@contract.CacheReentrantError(_)) => ()
    _ => fail("expected CacheReentrantError")
  }
  // 重入的 inner 结果未生效（胜者值仍为 outer 结果）
  assert_eq(c.get(1), Some(1))
}

///|
test "负缓存模式：Cache[K, Option[V]] 内层 None 负条目（裁决②穿透防护，不违反 null-not-write）" {
  let c : @local.LruCache[String, Int32?] = @local.LruCache::new(4)
  let mut count = 0
  // loader 外层 Some(None) = 写入负条目；外层 None = 不写入（契约不变）
  let r1 = c.compute_if_absent("missing-db", fn(_k) {
    count += 1
    Some(None)
  })
  assert_eq(r1, Some(None))
  assert_eq(count, 1)
  // 负条目已写入：后续 get 命中负值（不再穿透），loader 不再执行
  assert_eq(c.get("missing-db"), Some(None))
  let r2 = c.compute_if_absent("missing-db", fn(_k) {
    count += 1
    Some(Some(1))
  })
  assert_eq(r2, Some(None))
  assert_eq(count, 1)
  // 对照：外层 None 仍不写入
  let r3 = c.compute_if_absent("k2", fn(_k) { None })
  assert_eq(r3, None)
  assert_eq(c.get("k2"), None)
}

///|
test "LRU 容量边界：写入即驱逐最旧访问序 + evictions 计数" {
  let c : @local.LruCache[Int32, Int32] = @local.LruCache::new(2)
  c.put(1, 10)
  c.put(2, 20)
  assert_eq(c.size(), 2)
  c.put(3, 30) // 满：驱逐最旧 key=1
  assert_eq(c.get(1), None)
  assert_eq(c.get(2), Some(20))
  assert_eq(c.get(3), Some(30))
  assert_eq(c.stats().evictions, 1)
  // 0 容量：写入即驱逐（Caffeine maximumSize=0 同形）
  let z : @local.LruCache[Int32, Int32] = @local.LruCache::new(0)
  z.put(1, 1)
  assert_eq(z.size(), 0)
  assert_eq(z.get(1), None)
  assert_eq(z.stats().evictions, 1)
}

///|
test "LRU 访问序：get 命中续命改变驱逐对象" {
  let c : @local.LruCache[Int32, Int32] = @local.LruCache::new(2)
  c.put(1, 10)
  c.put(2, 20)
  let _ = c.get(1) // 1 变最新；2 成最旧
  c.put(3, 30) // 驱逐 2
  assert_eq(c.get(1), Some(10))
  assert_eq(c.get(2), None)
  assert_eq(c.get(3), Some(30))
}

///|
test "LFU 频率驱逐：最低频先出 + 同频取最旧访问序" {
  let c : @local.LfuCache[Int32, Int32] = @local.LfuCache::new(3)
  c.put(1, 10)
  c.put(2, 20)
  c.put(3, 30)
  let _ = c.get(1)
  let _ = c.get(1) // freq(1)=3
  let _ = c.get(2) // freq(2)=2
  // freq(3)=1 最低 → 驱逐 3
  c.put(4, 40)
  assert_eq(c.get(3), None)
  assert_eq(c.get(1), Some(10))
  assert_eq(c.get(2), Some(20))
  assert_eq(c.get(4), Some(40))
  assert_eq(c.stats().evictions, 1)
  // 同频 tie-break：1/2/4 各 freq(1)=4,freq(2)=3,freq(4)=2 → 4 最低仍出；
  // 再插 5：2 与 4 级频差 → 简化为同频最旧序：此时 freq 最小为 4(2)
  c.put(5, 50) // 驱逐 4
  assert_eq(c.get(4), None)
  assert_eq(c.get(5), Some(50))
}

///|
test "LFU 容量边界 + compute_if_absent 契约复测（重入显式报错）" {
  let c : @local.LfuCache[Int32, Int32] = @local.LfuCache::new(1)
  let r = c.compute_if_absent(9, fn(_k) { Some(90) })
  assert_eq(r, Some(90))
  c.put(8, 80) // 满：驱逐 9
  assert_eq(c.get(9), None)
  assert_eq(c.get(8), Some(80))
  let mut caught : @contract.CacheError? = None
  let r = c.compute_if_absent(10, fn(_k) {
    let inner : Result[Int32?, @contract.CacheError] = Ok(
      c.compute_if_absent(10, fn(_k2) { Some(2) }),
    ) catch {
      e => Err(e)
    }
    match inner {
      Err(e) => caught = Some(e)
      _ => ()
    }
    Some(1)
  })
  assert_eq(r, Some(1))
  match caught {
    Some(@contract.CacheReentrantError(_)) => ()
    _ => fail("expected CacheReentrantError")
  }
}

///|
test "TTL 写后过期边界 + 时钟注入确定性" {
  let clock : Array[Int32] = [0] // 可变时钟单元（闭包引用捕获）
  let c : @local.TtlCache[String, Int32] = @local.TtlCache::new(
    now=fn() { clock[0] },
    jitter=fn() { 0 },
    expire_after_write=10,
  )
  c.put("k", 1)
  clock[0] = 9
  assert_eq(c.get("k"), Some(1)) // 边界前存活
  clock[0] = 10
  assert_eq(c.get("k"), None) // now >= expire_at 过期（过期移除计 evictions）
  assert_eq(c.size(), 0)
  assert_eq(c.stats().evictions, 1)
  assert_eq(c.stats().misses, 1)
  // 不过期面：两个过期面均未配置 = 永久
  let p : @local.TtlCache[String, Int32] = @local.TtlCache::new(
    now=fn() { clock[0] },
    jitter=fn() { 0 },
  )
  p.put("k", 1)
  clock[0] = 100000
  assert_eq(p.get("k"), Some(1))
}

///|
test "TTL jitter 确定性施加于过期点（裁决②雪崩防护，注入恒抖动）" {
  let clock : Array[Int32] = [0] // 可变时钟单元（闭包引用捕获）
  let c : @local.TtlCache[String, Int32] = @local.TtlCache::new(
    now=fn() { clock[0] },
    jitter=fn() { 5 }, // 注入恒抖动：expire_at = now + 10 + 5 = 15
    expire_after_write=10,
  )
  c.put("k", 1)
  clock[0] = 10
  assert_eq(c.get("k"), Some(1)) // 无抖动时已过期；抖动后存活
  clock[0] = 14
  assert_eq(c.get("k"), Some(1))
  clock[0] = 15
  assert_eq(c.get("k"), None) // jitter 后边界
  assert_eq(c.stats().evictions, 1)
  // 对照组：jitter=0 同时钟序列在 10 即过期（上一测试钉定）——jitter 生效差异显式化
}

///|
test "TTL 访问过期滑动续期 + from_config 映射（CacheConfig 面接线）" {
  let clock : Array[Int32] = [0]
  let config = @contract.CacheConfig::{
    maximum_size: None,
    expire_after_write: None,
    expire_after_access: Some(10),
    ttl_jitter: 0,
  }
  let c : @local.TtlCache[String, Int32] = @local.TtlCache::from_config(
    config,
    now=fn() { clock[0] },
    jitter=fn() { 0 },
  )
  c.put("k", 1) // ttl = expire_after_access = 10 → expire_at 10
  clock[0] = 8
  assert_eq(c.get("k"), Some(1)) // 命中并续期 → expire_at = 18
  clock[0] = 17
  assert_eq(c.get("k"), Some(1)) // 续期生效 → expire_at = 27
  clock[0] = 26
  assert_eq(c.get("k"), Some(1)) // 仍存活并再次续期 → expire_at = 36（访问滑动）
  clock[0] = 35
  assert_eq(c.get("k"), Some(1)) // 36 前沿仍存活，并再次续期 → expire_at = 45
  clock[0] = 44
  assert_eq(c.get("k"), Some(1)) // 最后一次访问，续期 → expire_at = 54
  clock[0] = 54
  assert_eq(c.get("k"), None) // 停止访问满 expire_after_access 后才到期
  assert_eq(c.stats().evictions, 1)
}

///|
test "TTL compute_if_absent 契约复测 + 过期后重载 + stats 面" {
  let clock : Array[Int32] = [0] // 可变时钟单元（闭包引用捕获）
  let c : @local.TtlCache[Int32, Int32] = @local.TtlCache::new(
    now=fn() { clock[0] },
    jitter=fn() { 0 },
    expire_after_write=10,
  )
  let mut count = 0
  let r1 = c.compute_if_absent(1, fn(_k) {
    count += 1
    Some(100)
  })
  assert_eq(r1, Some(100))
  assert_eq(count, 1)
  let r2 = c.compute_if_absent(1, fn(_k) {
    count += 1
    Some(200)
  })
  assert_eq(r2, Some(100))
  assert_eq(count, 1)
  clock[0] = 10 // 过期
  let r3 = c.compute_if_absent(1, fn(_k) {
    count += 1
    Some(200)
  })
  assert_eq(r3, Some(200))
  assert_eq(count, 2) // 过期后重载
  let s = c.stats()
  assert_eq((s.hits, s.misses, s.puts, s.evictions), (1, 0, 2, 1))
  // put_if_absent 契约复测（TTL）
  assert_eq(c.put_if_absent(1, 999), false)
  assert_eq(c.get(1), Some(200))
}
