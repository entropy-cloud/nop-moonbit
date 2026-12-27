# nop-plugin — 插件定义、六态状态机、coeffect 与热更新边界（M5-WI23）

`entropy-cloud/nop-plugin` 是 nop 平台 MoonBit 移植的插件运行时 module（moon.work 第
25 member）：`*.plugin.xml` 声明解析、单层六态状态机纯函数面、coeffect 门控输入契约、
LIFO effect/disposer 资源栈与注入 Hasher 契约。

## 上游探针锚（path@commit 全形钉定，ISS-0045）

- `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-plugin/`（78 文件子树逐文件核实）
- 关键对照文件：`nop-plugin-api/src/main/java/io/nop/plugin/api/PluginState.java`（六态逐字）、`nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/VfsPluginDefinition.java`（门控/暂停/reconcile 级联/卸载守卫实态）、`impl/ICoeffectEvaluator.java`（coeffect 回引契约）、`nop-plugin-api/src/main/resources/_vfs/nop/schema/plugin/plugin.xdef`（声明 schema 面）、`resolver/HttpPluginResourceResolver.java` + `PluginManagerErrors.java`（SHA256 = uber-jar 轨实态，ERR_PLUGIN_SHA256_MISMATCH）、`impl/PluginScopeImpl.java`（effect 注册/LIFO close）、`impl/PluginManagerImpl.java`（jar 轨装配与 reconcile 级联点）。

## 包结构

| 包 | 职责 | 上游来源 |
| --- | --- | --- |
| `sm` | PluginState 六枚举 + transition 纯函数（穷尽矩阵）+ 门控 activate 四分支 + 暂停标志位（阈值 5）+ CoeffectEvaluator 契约 + reconcile 最小面 | `PluginState.java` + `VfsPluginDefinition.java` + `ICoeffectEvaluator.java` |
| `eff` | EffectScope LIFO disposer 栈 + 失败聚合（refs 保留）+ 聚合 → FAILED 面 | `PluginScopeImpl.java` + `VfsPluginDefinition.doDeactivate/rollbackActivation` |
| `defn` | *.plugin.xml 声明解析（XNode）+ 注入 Hasher 契约（jar 轨校验面）+ 双轨来源声明 + nop-ioc 激活钩子查守 + run_lifecycle 端到端 | `plugin.xdef` + `HttpPluginResourceResolver.java` + `activateInternal` |

依赖：`entropy-cloud/nop-core@0.1.0`（Value 域——if-property expected 承载）、
`entropy-cloud/nop-state-machine@0.1.0`（§6.2 行 deps 对齐——声明导入，见降级表）、
`entropy-cloud/nop-ioc@0.1.0`（registry 查守——ActivationHook 实际消费）、
`entropy-cloud/nop-serialization@0.1.0`（xml 包 XNode 解析——defn 实际消费，实现依赖）。

## 语义钉定（Draft Review Record 绑定约束①-⑦）

1. **coeffect 面（①）**：归 `sm/` 为门控输入契约——`CoeffectEvaluator` =
   `is_requires_satisfied(Set[String])` + `is_global_config_matched(prop, expected)`，
   `requires="csv-set"`/`if-property="prop|expected"` 声明在 defn 解析（load 时注入回引，
   数据流缝），供门控评估（is_definition_gate_satisfied）与 reconcile 级联
   （reconcile_should_auto_activate）消费。
2. **SHA256 实态（①续）**：仅 uber-jar 轨校验（HttpPluginResourceResolver：header/
   `{url}.sha256`/expectedHashes 三源、缓存重验、无源显式失败）；**VFS 轨零哈希**——
   defn 声明解析不触碰 Hasher；jar 轨本体（下载/解压）已在 Non-Goals（宿主），本期仅落
   注入契约。
3. **教义红线（②）**：`Hasher` trait 是唯一哈希落地——**无内置摘要实现**（WI8 先例：
   hash = 密码学原语 = 宿主 FFI；moonbitlang/core/crypto 建议未验证不采纳）。
4. **暂停 = 标志位（④）**：非第七态——`AUTO_ACTIVATION_FAILURE_THRESHOLD = 5` 逐字、
   `is_auto_activation_paused` 标志位、仅显式成功 activate 清计数 + 解除暂停
   （`on_activation_succeeded`）；计数面仅由激活失败驱动（上游 doDeactivate 无计数调用）。
5. **穷尽矩阵（⑤）**：48 对 state×event 全覆盖——含 `DeactivateFailed→FAILED` 与
   unload/activate 类型化守卫拒绝（`NotDeactivated`/`NotLoaded`，ERR_PLUGIN_NOT_DEACTIVATED
   / ERR_PLUGIN_DEFINITION_NOT_LOADED 投影）。
6. **disposer 失败聚合（⑥）**：disposers 可 raise；失败逐段尽力不阻断后续回退；
   聚合保留 ref id + 错误；聚合非空 → `DeactivateFailed` → FAILED（半停不可信）。
7. **门控四分支（⑦）**：ACTIVATED 幂等 true / ACTIVATING·DEACTIVATING false /
   UNLOADED 类型化拒绝 / LOADED·FAILED 门控不满足 no-op false。

## 保真 / 降级表

| 面 | Java/upstream 形态 | 本 module 形态 | 判定 |
| --- | --- | --- | --- |
| 六态状态机 | PluginState.java 守卫式方法（lifecycleLock） | PluginState 六枚举 + transition 纯函数（事件投影声明） | 保真（合法再模型化投影声明） |
| 门控 activate | isDefinitionGateSatisfied + activate 分支序 | gate_activate 四分支 + is_definition_gate_satisfied | 保真 |
| coeffect 注入缝 | manager load 时注入 ICoeffectEvaluator 回引 | CoefficientEvaluator trait 注入 + 评估器缺省保守放行（warn→true 防御面投影） | 契约保真；manager 级遍历 = 宿主编排 |
| 自动激活暂停 | AUTO_ACTIVATION_FAILURE_THRESHOLD=5 / isAutoActivationPaused | 同值常量 + 标志位纯函数（非第七态） | 保真 |
| effect 栈 | PluginScopeImpl scope.effect + LIFO close | EffectScope（ref id + 逆序回退 + 失败聚合） | 保真（单线程面） |
| 容器装配/bean | BeanContainerBuilder 管线 + activator bean 实例化 | ActivationHook = registry 查守轻耦合（装配本体对接 WI） | 降级声明（对接 WI） |
| uber-jar 下载/解压 + SHA256 校验 | HttpPluginResourceResolver（header/sidecar/expectedHashes 三源 + 缓存重验） | **宿主/jar-track Deferred**——仅注入 Hasher 契约 + Sha256Mismatch 投影 | Deferred（教义：Hasher 唯一哈希落地、零内置摘要） |
| HMR/文件监听 | 上游 HMR = reconcile/配置订阅驱动（onConfigChanged→reconcile 级联），**非文件监听本体** | reconcile_should_auto_activate 最小面；文件监听 = 宿主 FFI | 宿主 FFI（上游 HMR=reconcile/配置订阅驱动非文件监听本体） |
| AOP 织入 / 分布式插件仓库 | 上游无/未落 | 非目标 / Deferred | 非目标（计划 Non-Goals） |
| updateConfig 定义级配置域（热应用/合并） | applyConfigProviderDefinitionConfigProvider 合并视图 | 不落（定义级配置域 = 对接 WI） | Deferred |
| invokeCommand/getService 代理面 | 命令 bean 路由 + ServiceProxy | 不落（代理 = 宿主面） | Deferred |
| nop-state-machine 复用 | 模块图 §6.2 行 deps | 声明导入（六态为专用单层机，非数据驱动 StateTable——包级未消费） | 声明对齐（降级注记） |
| 并发原语 | lifecycleLock/volatile/ConcurrentHashMap | 顺序投影（单线程面保真） | 单线程保真；原子性 = 宿主并发面 |

## 发布要件

INV ×3（sm/eff/defn 各包源文件头注 + 包 README）+ 本 module README + `moon info` mbti ×3；
门禁：`moon check --deny-warn`（树/成员）、`--target all`、`moon fmt --check`、
`moon test --target all`（树级基线不回退 + 成员级全绿）、`moon info`（无 diff）。
