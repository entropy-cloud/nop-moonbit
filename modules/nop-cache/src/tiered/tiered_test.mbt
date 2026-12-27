/// tiered 包测试（INV-T1）：近层优先调用序（探针记录）、miss-promotion 回填
/// L1、write-through 两层、put_if_absent 胜者判定近层优先 + 失败方回读、
/// compute_if_absent 分层命中不执行 loader + null-not-write + 重入显式报错、
/// 组合统计面；另以 LruCache(near)+LruCache(far) 契约实例做集成面复测。

///|
/// 调用序探针：记录操作序列到共享 log（引用语义），可选预置条目。
/// 实现 `@contract.Cache`（String × Value 契约实例）。

///|
struct ProbeCache {
  name : String
  log : Array[String]
  entries : Map[String, @value.Value]
}

///|
fn ProbeCache::new(
  name : String,
  log : Array[String],
  entries~ : Array[(String, @value.Value)] = [],
) -> ProbeCache {
  let m : Map[String, @value.Value] = Map([])
  for pair in entries {
    let (k, v) = pair
    m[k] = v
  }
  { name, log, entries: m, }
}

///|
fn ProbeCache::record(self : ProbeCache, op : String) -> Unit {
  self.log.push("\{self.name}:\{op}")
}

///|
pub impl @contract.Cache for ProbeCache with fn get(self, key) -> @value.Value? {
  self.record("get")
  self.entries.get(key)
}

///|
pub impl @contract.Cache for ProbeCache with fn put(self, key, value) -> Unit {
  self.record("put")
  self.entries[key] = value
}

///|
pub impl @contract.Cache for ProbeCache with fn put_if_absent(self, key, value) -> Bool {
  self.record("put_if_absent")
  if self.entries.contains(key) {
    false
  } else {
    self.entries[key] = value
    true
  }
}

///|
pub impl @contract.Cache for ProbeCache with fn compute_if_absent(
  self,
  key,
  loader : (String) -> @value.Value?,
) -> @value.Value? raise @contract.CacheError {
  self.record("compute_if_absent")
  match self.entries.get(key) {
    Some(v) => Some(v)
    None =>
      match loader(key) {
        Some(v) => {
          self.entries[key] = v
          Some(v)
        }
        None => None
      }
  }
}

///|
test "get 近层优先调用序：L1 命中不触 L2；L1 miss 才查 L2（INV-T1）" {
  let log : Array[String] = []
  let l1 : &@contract.Cache = ProbeCache::new("L1", log, entries=[
    ("hit", @value.VStr("1")),
  ])
  let l2 : &@contract.Cache = ProbeCache::new("L2", log, entries=[
    ("hit", @value.VStr("1")),
    ("far", @value.VStr("2")),
  ])
  let t = @tiered.TieredCache::new(l1, l2)
  assert_eq(t.get("hit"), Some(@value.VStr("1")))
  assert_eq(log, ["L1:get"]) // L1 命中：L2 未被触
  let _ = log.remove(0)
  assert_eq(t.get("far"), Some(@value.VStr("2")))
  // 近层先于远层；L2 hit 触发 promote 回填（L1:put 为 promotion 落层面）
  assert_eq(log, ["L1:get", "L2:get", "L1:put"])
}

///|
test "miss-promotion：L2 hit 回填 L1，后续 get 直接 L1 命中（裁决①）" {
  let log : Array[String] = []
  let l1p = ProbeCache::new("L1", log)
  let l2p = ProbeCache::new("L2", log, entries=[("k", @value.VStr("42"))])
  let l1 : &@contract.Cache = l1p
  let l2 : &@contract.Cache = l2p
  let t = @tiered.TieredCache::new(l1, l2)
  assert_eq(t.get("k"), Some(@value.VStr("42")))
  // 回填落 L1（探针 Map 可直读）
  assert_eq(l1p.entries.get("k"), Some(@value.VStr("42")))
  let _ = log.clear()
  assert_eq(t.get("k"), Some(@value.VStr("42")))
  assert_eq(log, ["L1:get"]) // 第二次仅 L1
  // 组合层命中计数：两次 get 均计组合 hits
  assert_eq(t.stats().hits, 2)
}

///|
test "write-through：put 两层同写 + 组合 stats.puts（INV-T1）" {
  let log : Array[String] = []
  let l1p = ProbeCache::new("L1", log)
  let l2p = ProbeCache::new("L2", log)
  let t = @tiered.TieredCache::new(l1p, l2p)
  t.put("k", @value.VStr("7"))
  assert_eq(l1p.entries.get("k"), Some(@value.VStr("7")))
  assert_eq(l2p.entries.get("k"), Some(@value.VStr("7")))
  assert_eq(log, ["L1:put", "L2:put"]) // 两层同写
  assert_eq(t.stats().puts, 1)
  // get miss（双 miss）计组合 misses
  assert_eq(t.get("none"), None)
  assert_eq(t.stats().misses, 1)
}

///|
test "put_if_absent：近层优先胜者判定 + 失败方回读 + write-through" {
  let log : Array[String] = []
  let l1 : &@contract.Cache = ProbeCache::new("L1", log, entries=[
    ("k", @value.VStr("1")),
  ])
  let l2 : &@contract.Cache = ProbeCache::new("L2", log)
  let t = @tiered.TieredCache::new(l1, l2)
  // L1 有：败，不触 L2（近层优先）
  assert_eq(t.put_if_absent("k", @value.VStr("99")), false)
  assert_eq(t.get("k"), Some(@value.VStr("1"))) // 失败方回读胜者值
  // 双层均无：胜，write-through 两层
  assert_eq(t.put_if_absent("new", @value.VStr("5")), true)
  assert_eq(t.get("new"), Some(@value.VStr("5")))
  // L1 无而 L2 有：败 + promote 回填 L1
  let log2 : Array[String] = []
  let n1p = ProbeCache::new("L1", log2)
  let n2p = ProbeCache::new("L2", log2, entries=[("k", @value.VStr("1"))])
  let t2 = @tiered.TieredCache::new(n1p, n2p)
  assert_eq(t2.put_if_absent("k", @value.VStr("99")), false)
  assert_eq(n1p.entries.get("k"), Some(@value.VStr("1"))) // L2 胜者值回填 L1
  assert_eq(t2.get("k"), Some(@value.VStr("1")))
}

///|
test "compute_if_absent：L1/L2 命中不执行 loader；双 miss 单次 loader write-through；None 两层不写" {
  let log : Array[String] = []
  let l1 : &@contract.Cache = ProbeCache::new("L1", log, entries=[
    ("a", @value.VStr("1")),
  ])
  let l2 : &@contract.Cache = ProbeCache::new("L2", log, entries=[
    ("b", @value.VStr("2")),
  ])
  let t = @tiered.TieredCache::new(l1, l2)
  // L1 命中
  let mut count = 0
  assert_eq(
    t.compute_if_absent("a", fn(_k) {
      count += 1
      Some(@value.VStr("0"))
    }),
    Some(@value.VStr("1")),
  )
  assert_eq(count, 0)
  // L2 命中（L1 miss）→ promote
  assert_eq(
    t.compute_if_absent("b", fn(_k) {
      count += 1
      Some(@value.VStr("0"))
    }),
    Some(@value.VStr("2")),
  )
  assert_eq(count, 0)
  // 双 miss → loader 恰一次，write-through 两层
  assert_eq(
    t.compute_if_absent("c", fn(_k) {
      count += 1
      Some(@value.VStr("3"))
    }),
    Some(@value.VStr("3")),
  )
  assert_eq(count, 1)
  assert_eq(t.get("c"), Some(@value.VStr("3")))
  // loader None：两层均不写
  assert_eq(
    t.compute_if_absent("d", fn(_k) {
      count += 1
      None
    }),
    None,
  )
  assert_eq(t.get("d"), None)
}

///|
test "compute_if_absent 同 key 重入显式 CacheReentrantError（组合面重入守卫）" {
  let l1 : &@contract.Cache = ProbeCache::new("L1", [])
  let l2 : &@contract.Cache = ProbeCache::new("L2", [])
  let t = @tiered.TieredCache::new(l1, l2)
  let mut caught : @contract.CacheError? = None
  let r = t.compute_if_absent("k", fn(_k) {
    let inner : Result[@value.Value?, @contract.CacheError] = Ok(
      t.compute_if_absent("k", fn(_k2) { Some(@value.VStr("2")) }),
    ) catch {
      e => Err(e)
    }
    match inner {
      Err(e) => caught = Some(e)
      _ => ()
    }
    Some(@value.VStr("1"))
  })
  assert_eq(r, Some(@value.VStr("1")))
  match caught {
    Some(@contract.CacheReentrantError(_)) => ()
    _ => fail("expected CacheReentrantError")
  }
  assert_eq(t.get("k"), Some(@value.VStr("1")))
}

///|
test "真实组合集成：LruCache(L1) + LruCache(L2) 契约实例——L2 驱逐后 L1 仍持有副本、组合统计" {
  let l1i : @local.LruCache[String, @value.Value] = @local.LruCache::new(4)
  let l1 : &@contract.Cache = l1i
  let l2i : @local.LruCache[String, @value.Value] = @local.LruCache::new(1)
  let l2 : &@contract.Cache = l2i
  let t = @tiered.TieredCache::new(l1, l2)
  t.put("a", @value.VStr("10"))
  t.put("b", @value.VStr("20")) // L2 容量 1：驱逐 "a"，L1 两层各持 a/b
  assert_eq(t.get("a"), Some(@value.VStr("10"))) // L1 命中
  // L2 视角："a" 已被驱逐 → 组合层查 "b" 仍命中（L1）
  assert_eq(t.get("b"), Some(@value.VStr("20")))
  let s = t.stats()
  assert_eq((s.hits, s.misses, s.puts), (2, 0, 2))
  // 全链 miss
  assert_eq(t.get("zz"), None)
  assert_eq(t.stats().misses, 1)
}
