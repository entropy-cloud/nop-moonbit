# nop-config — 配置源/组合覆盖/profile/动态配置及变更应用（M5-WI22）

`entropy-cloud/nop-config` 是 nop 平台 MoonBit 移植的配置运行时 module（moon.work 第 24 member）。

## 上游探针锚（path@commit 全形钉定，ISS-0045）

- `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-config/src/main/java/io/nop/config/`——40 .java 实态（非盘点稿 55），子树 `source/`（含 `file/` 子包）、`impl/`、`enhancer/`、`expr/`、`initialize/`、`model/`、`router/`、`starter/`、`ConfigConstants.java`、`ConfigErrors.java` 逐文件核实。
- 关键对照文件：`source/{IConfigSource,CompositeConfigSource,ProfileConfigSource,StaticConfigSource,DynamicConfigSource}.java`、`source/file/{PropsFileConfigSource,KeyFileConfigSource}.java`、`impl/{ConfigChangeApplier,ChangeSubscriptions,ChangeSubscription,DefaultConfigProvider}.java`、`enhancer/{IConfigValueEnhancer,DefaultConfigValueEnhancer}.java`、`expr/ConfigExpressionResolver.java`。

## 包结构

| 包 | 职责 | 上游来源 |
| --- | --- | --- |
| `source` | ConfigSource trait + ConfigValue（ValueWithLocation 投影）+ Static/PropsFile/KeyFile/Profile/Composite 五源 + 注入 loader + JsonPropsLoader + ConfigError + env 键映射（envToConfigVar/configVarToEnv/isValidConfigVar/normalizeConfigVar）+ env/sysprops 注入式 loader + starter 命名装配/优先级/profile 包裹 + 拒绝契约码面与时机面 | `io.nop.config.source` 族 + `StringHelper` env 映射族 + `ConfigStarter` 装配面 + `ConfigErrors`/`ApiErrors` 码面 |
| `dyn` | DynamicConfigSource + ConfigChangeApplier（dirty-flag 合并）+ ChangeSubscriptions（pattern 订阅）+ diff（Map<name, oldValue> 含 removed）+ ConfigProvider/wire | `io.nop.config.source.DynamicConfigSource` + `io.nop.config.impl` 族 |
| `enhance` | ConfigValueEnhancer 双方法面 + ${prop[:default]} 占位符 + 平凡类型转换 + @switch Deferred + @sec 注入 cipher + ConfigProviderFace/MapProvider | `io.nop.config.enhancer` + `io.nop.config.expr` |

依赖：`entropy-cloud/nop-core@0.1.0`（Value 统一动态值出口）+ `entropy-cloud/nop-serialization@0.1.0`（JsonPropsLoader 经 json 值域解析——包级实际消费面；`moon info` mbti 的 package import 由工具链生成）。

## 语义钉定（Draft Review Record 绑定约束①-④）

1. **覆盖序（①）**：CompositeConfigSource 列表序 = 优先级高→低、**先列者胜**（上游 getConfigValues 逆序 putAll + getConfigVar 前向首中双证）。
2. **profile（②）**：ProfileConfigSource = `%profile.key` 前缀键解析（无前缀透传、`%` 无 `.` 跳过、构造期逆序探测 = **后列 profile 胜**、每 source 独立解析再由 Composite 合并）；profile 目录约定属 starter 面 = 降级。
3. **变更（③）**：dirty-flag 合并（requestUpdate 置位排程 → executor → applyChange 清位重跑 handler）+ 变更集 = 新旧快照 diff 的 `Map<name, oldValue>`（旧值域、removed included、新增键 VNull）+ pattern 匹配 ChangeSubscription（触发顺序 = 订阅登记序）。
4. **值增强（④）**：本期子集 = ${prop[:default]} 占位符 + 平凡类型转换（Int/Bool/String/Double→VDec）；@switch: → SwitchValue 模型 Deferred（显式报错）；@sec: → 注入 cipher 契约降级。
5. **env 键映射（WI1 增量①，真实边界冻结）**：单 `_`→`.`、双 `__`→`-`、三 `___`→`_`、全小写（StringHelper.java:3695-3719），逆向 `.→_`/`-→__`/_→___` 全大写（:3727-3728）；**单下划线形式映射 ≠ 目标键 → 永不匹配故不生效**（`NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED` → `nop.graphql.schema.introspection.enabled` ≠ `nop.graphql.schema-introspection.enabled`；bootstrap.md:10/:62 实测冻结，以负例承载，不补齐）。
6. **来源优先级（WI1 增量③）**：env > sysprops > bootstrap.yaml（ConfigStarter.java:108-114）；bootstrap 缺失 = warn + 空 source 非 fail（:243-247）；application.yaml `.yml` 回退（:424-433）；application-{profile}.yaml（:434-441）；per-source profile 包裹仅含 `%` 前缀键的 source（:191-208）。
7. **拒绝契约（WI1 增量④）**：BootEager 变量 boot 装配期检查（非法 → boot 失败，签名 `nop.err.api.config.var-convert-to-type-fail`）；RuntimeLazy 变量惰性读取、探针运行时才拒绝（bootstrap.md:57-65）。

## 保真 / 降级表

| 面 | Java/upstream 形态 | 本 module 形态 | 判定 |
| --- | --- | --- | --- |
| 配置源五族 | IConfigSource/Static/PropsFile/KeyFile/Profile/Composite | 同名面同语义（覆盖序/profile 解析钉定） | 保真 |
| 值域 | ValueWithLocation(Object) | ConfigValue(loc, nop-core Value) | 保真（值域收敛） |
| 文件 IO | NIO/FileResource 直读 | 注入 PropsLoader/TextLoader | 保真（注入化，stub 可测试） |
| OS 文件 watch | 宿主 WatchService/定时 refresh | 显式 reload 契约 | 降级（宿主） |
| expr/router/starter 上游面 | ConfigExpressionResolver 完整表达式/RouterConfigSource/ConfigStarter 装配 | router/starter 不落（降级声明）；expr 占位符子集入 enhance | 降级声明（约束②④） |
| initialize 面 | ConfigInitializer 初始化编排 | 不落 | 降级声明（Draft Review ⑤初始化包降级） |
| model 面 | ConfigModel/ConfigVarModel 模型族 | 不落（模型族对接 WI） | Deferred |
| @switch: | SwitchValue 条件开关模型 | ESwitchDeferred 显式报错 | Deferred（约束④） |
| @sec: | ITextCipher 注入解密 | TextCipher 注入契约 + fail-loud | 契约保真；解密 = 宿主降级 |
| 并发原语 | AtomicBoolean/CAS/CopyOnWriteArrayList/volatile | 布尔/数组 cell 顺序投影 | 单线程面保真；原子性 = 宿主并发面 |
| 跨订阅监听器去重/精确反订阅 | LinkedHashSet/removeListener(listener)（函数身份） | 登记序逐位触发/移除最近登记位 | 降级声明（函数身份不可比，dyn README 载） |
| Env/SysProperty 配置源 | EnvConfigSourceLoader/SysPropertyConfigSourceLoader（读 System.getenv/getProperties） | EnvConfigSourceLoader/SysPropConfigSourceLoader 注入闭包（env 键映射 envToConfigVar/configVarToEnv 双向 + isValidConfigVar 状态机 + normalizeConfigVar）；真实 env/-D 读取 = 宿主注入 | 契约保真（WI1 增量②）；进程环境 = 宿主降级 |
| Jdbc 配置源 | 专用 loader | 不落 | 降级声明（宿主环境面） |
| ConfigStarter 装配 | bootstrap.yaml/application(-{profile}).yaml 命名装配 + env > sysprops > bootstrap.yaml 优先级 + per-source profile 包裹 + boot-fail/惰性拒绝契约 | starter.mbt 装配投影（缺失 = 空 source 非 fail、yml 回退、getProfiles）+ rejection.mbt 错误码面（ConfigErrors.java:23-48 + ApiErrors.java:104）+ BootEager/RuntimeLazy 时机面 | 保真投影（WI1 增量③④） |
| YAML 合并键/1.1 布尔 | 语料零使用 | 不落 | watch-only（roadmap 注记） |

## 发布要件

INV ×3（各包 mbti + 包 README）+ 本 module README + `moon info` mbti ×3；门禁：`moon check --deny-warn`（树/成员）、`--target all`、`moon fmt --check`、`moon test --target all`（树级基线不回退 + 成员级全绿）。
