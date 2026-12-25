# 内核：IoC、配置、插件、安全与启动

> 何时读我：要理解 Nop 平台的“骨架”（bean 容器、配置、插件生命周期、启动），或判断这些机制在 MoonBit 里应如何重新设计时。
> 证据：`~/app/nop-entropy/nop-core-framework/{nop-ioc,nop-config,nop-plugin,nop-security,nop-boot}` 源码实测，`~/app/nop-entropy/docs-for-ai/03-modules/nop-plugin.md`。`[S]` 源码/官方文档。

## 1. 规模与结构

| 子模块 | Java 文件 | 职责 | MoonBit 相关性 |
| --- | --- | --- | --- |
| `nop-ioc` | 234 | Bean 容器、bean 定义/作用域、属性解析器、拓扑排序、Spring 兼容 | 中 |
| `nop-plugin` | 78 | 插件定义 + 六态状态机 + coeffect + HMR | 中–高（状态机很适配） |
| `nop-config` | 55 | 配置源、组合、profile、动态配置、变更应用 | 中–高 |
| `nop-security` | 16 | 密钥管理、RSA/BouncyCastle、证书 | 低–中（仅纯算法） |
| `nop-log` | 14 | 日志门面 + `nop-log-core`/`nop-log-java`/`nop-log-logback`/`nop-log-log4j2` | 低 |
| `nop-boot` | 6 | `NopApplication`、banner、启动信息 | 中（生命周期） |

## 2. IoC：它做什么

`nop-ioc` 的核心概念 `[S]`：

- `BeanDefinition` / `BeanProperty`：bean 的声明（类型、属性、依赖、作用域、延迟等）。
- `BeanContainer` / `BeanScope`：容器与作用域（singleton / prototype / 请求作用域）。
- `IBeanPropValueResolver` 家族：属性值的来源解析器——`ConfigValueResolver`、`InjectRefValueResolver`、`PropsValueResolver`、`ListValueResolver`、`MapValueResolver`、`SetValueResolver`、`XplValueResolver`、`ConstantValueResolver`、`BeanValueResolver` 等。
- `BeanTopologySorter`：按依赖拓扑排序创建。
- `model/_gen`：由 XDef 模型生成的 bean 元数据类。
- `SpringBeanSupport`：与 Spring 容器互操作。

本质：**一个由 XML 配置驱动的反射式依赖注入容器**，在启动期解析配置、构造 bean、注入属性。

## 3. MoonBit 里怎么对应

MoonBit 没有运行期反射，也没有注解处理器，所以不能直译容器，而应把“注入”变成**显式构造**：

| Nop/Java | MoonBit |
| --- | --- |
| `@Inject` 字段/构造注入 | 构造函数参数（`fn App::new(db : Db, cfg : Config) -> App`） |
| `BeanDefinition` XML | 显式初始化函数 + 配置 struct |
| `BeanScope`（singleton/request） | struct 字段/所有权；请求级状态用显式 context 参数 |
| `IBeanPropValueResolver` | 每个属性一个 `fn(ctx) -> Value`，用 enum 表示来源 |
| `@Value("${x}")` | `Config` struct 字段 + 读取函数 |
| Spring 容器 | 无；宿主自己组装 |
| `model/_gen` bean 元数据 | 代码生成或手写注册表（`Map[String, () -> Any]`，谨慎） |

可行的 MoonBit 结构：

```moonbit
///|
pub struct AppConfig {
  db_url : String
  pool_size : Int32
}

///|
pub struct App {
  db : Db
  config : AppConfig
}

///|
pub fn App::new(config : AppConfig) -> App raise {
  let db = Db::connect(config.db_url, pool_size=config.pool_size)
  { db, config }
}
```

结论：**IoC 容器的“价值”在 MoonBit 里退化为普通的依赖传递**；真正值得移植的是配置模型和插件状态机，而不是反射容器。

## 4. 配置

`nop-config` 的结构 `[S]`：

- `IConfigSource` / `AbstractFileConfigSource` / `PropsFileConfigSource` / `KeyFileConfigSource` / `ProfileConfigSource` / `CompositeConfigSource` / `DynamicConfigSource`。
- `ConfigChangeApplier` / `ChangeSubscription` / `ChangeSubscriptions`：配置热更新。
- `DefaultConfigValueEnhancer` / `IConfigValueEnhancer`：值增强。

MoonBit 对应：

| Java | MoonBit |
| --- | --- |
| `IConfigSource` | `trait ConfigSource { fn load(Self) -> Map[String, String] raise }` |
| `CompositeConfigSource` | 多个 source 依次覆盖（`Array[&ConfigSource]`） |
| `ProfileConfigSource` | profile 名 + 目录约定 |
| `DynamicConfigSource` + change listener | 显式 `fn reload(cfg) -> Unit` 或事件回调 |
| value enhancer | 解析函数（JSON/TOML/数字转换） |

配置格式解析可以复用已有的 MoonBit 库（TOML/YAML/JSON 见 `../02-language/strings-bytes-json-xml.md`）。

## 5. 插件：六态状态机（最值得移植）

`nop-plugin` 的 owner doc 定义 `[S]`：

```
UNLOADED ──load──▶ LOADED ──activate(门控满足)──▶ ACTIVATING ──▶ ACTIVATED
   ▲                  │  ▲                            │              │
   │                  │  └── activate 失败 ──▶ FAILED │              │ deactivate
   └── unload ────────┘                          ▼
                     └── unload ◀── LOADED ◀── DEACTIVATING ◀───────┘
```

- 单层状态机：定义（load/unload）与激活（activate/deactivate）在同一对象上演进。
- `activate()` 同步返回 `Bool`（门控不满足 no-op、已激活幂等）；`deactivate()` 异步 `CompletionStage`（LIFO 回退 effect）。
- FAILED 可重试；连续自动激活失败 5 次后暂停。
- 双轨来源：`*.plugin.xml` 或 uber jar；artifact 下载带 SHA256 校验。
- HMR（热重载）。

MoonBit 映射非常自然：

```moonbit
///|
pub(all) enum PluginState {
  Unloaded
  Loaded
  Activating
  Activated
  Deactivating
  Failed
}

///|
pub fn transition(state : PluginState, event : PluginEvent) -> PluginState raise PluginError {
  match (state, event) {
    (Unloaded, Load) => Loaded
    (Loaded, Activate) => Activating
    (Activating, Activated) => Activated
    (Activated, Deactivate) => Deactivating
    (Deactivating, Deactivated) => Loaded
    (_, ActivateFailed) => Failed
    _ => raise PluginError::InvalidTransition(state, event)
  }
}
```

- 状态机是纯函数，用 MoonBit enum + match 表达，测试容易（穷尽性由编译器保证）。
- effect 回退用资源栈（`Array[() -> Unit raise]`，LIFO）。
- SHA256 用 `moonbitlang/core/crypto` 的哈希能力（先 `moon ide doc "@crypto"` 确认）。
- HMR/文件监听是宿主能力，用 FFI。

## 6. 安全与启动

- `nop-security`：`IKeyManager`/`DefaultKeyManager`、`RsaHelper`、`BcCertHelper`（BouncyCastle）、`CertInfo`。纯密码学部分可以考虑移植（或通过宿主 FFI 调用成熟库）；**不要自己实现密码学**。
- `nop-boot`：`NopApplication`、`NopBootConfigs`、banner、`StartupInfoLogger`。MoonBit 里就是 `fn main` + 显式初始化顺序。

## 7. 移植结论

| 部分 | 建议 |
| --- | --- |
| 插件状态机 + effect 回退 | ✅ 移植（纯逻辑，MoonBit 强项） |
| 配置源组合 + 解析 | ✅ 移植核心（文件读取用 FFI/async） |
| Bean 容器/反射注入 | ⚠️ 不移植容器，改为显式依赖传递 |
| Spring 兼容层 | ❌ |
| 密钥/证书/密码学 | ⚠️ 只接成熟库或宿主 FFI |
| 启动生命周期 | ✅ 简单的显式初始化 |

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 在 MoonBit 里重造反射 IoC 容器 | 显式构造 + trait object |
| 用 `Map[String, Any]` 当万能容器 | 强类型 struct |
| 自己实现 RSA/证书解析 | 用库或宿主 FFI |
| 把插件状态机写成嵌套 if | enum + match 状态机 |
| 热更新直接改全局变量 | 显式 reload 函数 + 回调 |
| 忽略 effect 回退顺序 | LIFO 资源栈 |

## 9. 证据

- `~/app/nop-entropy/nop-core-framework/nop-ioc/src/main/java/io/nop/ioc/`
- `~/app/nop-entropy/nop-core-framework/nop-config/src/main/java/io/nop/config/`
- `~/app/nop-entropy/nop-core-framework/nop-plugin/`、`~/app/nop-entropy/docs-for-ai/03-modules/nop-plugin.md`
- `~/app/nop-entropy/nop-core-framework/nop-security/`、`nop-boot/`
- 平台全景：`platform-landscape.md`
