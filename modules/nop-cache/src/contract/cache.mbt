/// INV-C1 缓存契约（ICache 权威描述最小面）：
/// `Cache` trait = get / put / put_if_absent / compute_if_absent 四方法
/// （对应 Evidence `docs/moonbit-guide/05-nop-platform/resources-and-cache.md` §3 契约表）。
///
/// **工具链裁决（trait 单态化）**：本工具链（moon 0.1.20261207）不支持泛型
/// trait 声明（`trait Cache[K, V]` 语法 parse error，guide §4 映射草图为
/// 目标形而非现工具链形）——契约 trait 落为端口动态值域的单态实例：
/// key = `String`、value = `entropy-cloud/nop-core/value` 的 `Value`（nop
/// 平台统一动态值出口，谱系唯一）；算法结构体（LruCache/LfuCache/TtlCache）
/// 保持全泛型 `[K, V]`，仅在契约实例 `[String, Value]` 上 `impl Cache`。
/// 泛型面语义经各实现包的泛型测试承载（同方法面、同契约）。
///
/// 契约裁决（单线程重入语义，本 module 核心裁决）：
/// - `put_if_absent`：check-then-act 原子——同 key 首次调用返回 true 并写入，
///   后续调用返回 false（失败方经 `get` 回读到胜者值）。Java 侧并发多线程单一
///   胜者语义属宿主分布式缓存面（MoonBit 无数据竞争，README 声明降级）。
/// - `compute_if_absent`：单一胜者——已存在 key 不执行 loader；absent key
///   loader 恰执行一次且结果写入；loader 返回 `None` 不写入（null-not-write）；
///   同 key 重入（loader 内再引用同 key）显式 raise `CacheReentrantError`
///   （防自引用死循环；Java「返回进行中的既有值」语义不可用——无并发）。
/// - `CacheConfig` 对齐 LocalCache（Caffeine）唯一 nop 侧配置面语义：
///   maximumSize / expireAfterWrite / expireAfterAccess + ttl_jitter
///   （Draft Review 裁决②雪崩防护最小形式）。热刷新 / `IConfigRefreshable`
///   = 宿主面降级（历史坑：刷新守卫判错对象致热刷新静默失效——module README）。
/// - 负缓存模式（Draft Review 裁决②穿透防护）：不与 null-not-write 冲突的
///   显式形态是实例化 `Cache[K, Option[V]]`（泛型结构体面）并把「命中但为负」
///   表达为内层 `None`——loader 形 `(K) -> Option[Option[V]]`：外层 `None` =
///   不写入（契约不变），`Some(None)` = 写入负条目（穿透防护）。见 contract
///   README 与 local 包负缓存测试。
///
/// `pub(open)`：本 module 的 local/tiered 包需为本模块类型提供 impl（跨包 impl
/// 需开放 trait，工具链实测，WI2 先例）。

///|
/// 缓存错误域（域 suberror，显式分类、可 `match` 判别、`raise` 受检传播）。
/// 现仅重入变体：`compute_if_absent` 对同 key 重入加载显式报错。
#derive(Eq, Debug)
pub(all) suberror CacheError {
  /// 同 key 重入加载（loader 执行期间再次引用同 key）——防自引用死循环
  CacheReentrantError(String)
}

///|
/// 重入错误统一诊断载荷（实现侧统一 raise 形；测试经 variant 模式判别）。
pub fn CacheError::reentrant() -> CacheError {
  CacheReentrantError("reentrant compute_if_absent on same key")
}

///|
/// 计数面（对齐 LocalCache/Caffeine metrics 命名：hits/misses/puts/evictions）。
/// 各实现自持一份并在操作路径上累计；字段 pub(all) 供测试直读。
/// 线程面降级：单线程计数（Caffeine 并发计数器 = 宿主面）。
#derive(Eq, Debug)
pub(all) struct CacheStats {
  mut hits : Int32
  mut misses : Int32
  mut puts : Int32
  mut evictions : Int32
}

///|
pub fn CacheStats::new() -> CacheStats {
  { hits: 0, misses: 0, puts: 0, evictions: 0, }
}

///|
/// 配置面（对齐 LocalCache 唯一支持 nop 侧配置的语义）。
/// 时间量单位为「tick」——与实现注入的时钟 `now : () -> Int` 同单位（纯逻辑面，
/// 不绑定真实时钟；真实时间 = 宿主面）。
/// - `maximum_size`：容量上限（None = 无界）
/// - `expire_after_write`：写后过期 ticks（None = 不启用）
/// - `expire_after_access`：访问后过期 ticks（None = 不启用）
/// - `ttl_jitter`：过期时刻的最大附加抖动 ticks（雪崩防护最小形式，裁决②；
///   实现经注入 jitter 函数确定性取值，默认 0 = 不抖动）
#derive(Eq, Debug)
pub(all) struct CacheConfig {
  maximum_size : Int32?
  expire_after_write : Int32?
  expire_after_access : Int32?
  ttl_jitter : Int32
}

///|
/// 默认配置：无界、无过期、无抖动。
pub fn CacheConfig::default() -> CacheConfig {
  {
    maximum_size: None,
    expire_after_write: None,
    expire_after_access: None,
    ttl_jitter: 0,
  }
}

///|
/// 缓存契约最小 trait（INV-C1 四方法面，对齐 ICache 权威描述表）。
/// 单态实例：String key × `Value` value（工具链裁决见文件头）。
/// 配置经构造面传入实现（trait 无 config 面——`getConfig() == null` 不支持配置
/// 的实现家族在 MoonBit 形态下由「构造即定」表达；热刷新 = 宿主面降级）。
pub(open) trait Cache {
  /// 命中返回 `Some(value)`，未命中（含已过期）返回 `None`
  fn get(Self, String) -> @value.Value?
  /// 写入/覆盖（覆盖命中也计 puts）
  fn put(Self, String, @value.Value) -> Unit
  /// check-then-act 原子（单线程重入语义）：absent 写入并返回 true；
  /// 已存在不覆盖并返回 false，失败方经 `get` 回读到胜者值
  fn put_if_absent(Self, String, @value.Value) -> Bool
  /// 单一胜者：已存在 key 直接返回既有值且不执行 loader；absent key loader
  /// 恰执行一次，`Some(v)` 写入并返回、`None` 不写入并返回 `None`；
  /// 同 key 重入 raise `CacheReentrantError`
  fn compute_if_absent(Self, String, (String) -> @value.Value?) -> @value.Value? raise CacheError
}
