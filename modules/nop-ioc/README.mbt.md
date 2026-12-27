# entropy-cloud/nop-ioc

nop 平台 IoC bean 容器移植（无运行时反射）：显式注册表 DI、作用域/生命周期子集、meta 表。

## 定位与职责

- 上游对位：`nop-kernel/nop-api-core/.../ioc/IBeanContainer.java`（三路查找面 getBean/getBeanByType/tryGetBeanByType/getBeansOfType/getBeansWithAnnotation/findAutowireCandidate）+ `StaticBeanContainer.java`（缺 bean 报错实态）+ `nop-core-framework/nop-ioc/`（IocConstants scope 常量、api/IBeanScope 族、impl/BeanTopologySorter 依赖序装配对照物）。
- Evidence：`docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md`（INV-1..8；推荐方案 = 显式 registry + trait 分派 + 类型级 meta 表；双路线分工 = 静态 meta 表 / Value 化解释）。
- 设计输入（已验证 scratch，**原位保留未动**）：`examples/prototypes/porting_verify/no_reflection/`——复用其 `BeanOps`（非泛型 trait + Self 方法）/`BeanError`/`build_registry` 形状与 §5 工具链事实。
- 范式：Java 反射元对象（IClassModel/AnnotationProxy）→「trait impl 即元对象 + 注解信息结构体字段」；宿主容器适配层（Spring/Quarkus 双容器）整体退役，塌缩为同一显式注册表。

## 上游探针钉定（ISS-0045，path@commit）

只读探针 HEAD：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（worktree rev-parse 实测钉定，本 WI 零写入）。

| 本仓文件 | 上游来源（path@HEAD commit） |
| --- | --- |
| `src/meta/meta.mbt` | `nop-kernel/nop-api-core/src/main/java/io/nop/api/core/ioc/StaticBeanContainer.java`（getBean 报错语义）/ `nop-core/src/main/java/io/nop/core/reflect/bean/BeanToolImpl.java`（getProperty 分派消费点）/ `.../IAnnotationSupport.java`（按注解类型查询面）/ `annotations/ioc/{Inject,InjectValue,BeanMethod,Description}` 族（注解种类闭合枚举对位） |
| `src/registry/registry.mbt` | `nop-kernel/nop-api-core/.../ioc/IBeanContainer.java`（查找/消歧/注解查询/scope 面）+ `nop-core-framework/nop-ioc/src/main/java/io/nop/ioc/IocConstants.java`（SCOPE_SINGLETON/"singleton"、SCOPE_PROTOTYPE/"prototype" 实态）+ `impl/BeanTopologySorter.java`（依赖序装配对照物） |
| `src/dyn/dyn.mbt` | `nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/IObjMeta.java`（第 27 行：元描述 → 运行期模型对象的数据驱动对照物，INV-7） |

## 包划分

- `meta/`：BeanMeta 显式元数据表 + trait BeanOps 元对象面 + 泛型自由函数分派（INV-4/5/6）。
- `registry/`：BeanRef closed enum（Static/Dyn）+ BeanRegistry 三路查找/装配纯函数/scope-destroy 生命周期 + registry 持有的注解扫描查询（INV-1/2/3/6）。
- `dyn/`：Value 化动态 bean 解释路线最小面（运行期描述符 → 模型对象 → nop-core Value 解释存取，INV-7），与静态 registry 端到端协同。

## 保真 / 降级表

| 上游面 | 本仓处置 |
| --- | --- |
| getBean(name) 缺 bean 抛 IllegalArgumentException | **保真**：`BeanError::UnknownBean` 显式 suberror（INV-1） |
| tryGetBeanByType/getBeansOfType + findAutowireCandidate | **保真（谓词化）**：类型谓词过滤 + NoCandidate/AmbiguousCandidate 显式消歧（INV-2）；Class 类型标签 → `type_tag` 字符串标签（无 Class 元对象，范式声明） |
| 装配依赖序（BeanTopologySorter） | **保真（纯函数化）**：`BeanRegistry::assemble` 拓扑序 + MissingDependency/CycleDetected fail-loud（INV-3） |
| getBeansWithAnnotation | **保真（范式换形）**：registry meta 表扫描 + AnnotationKind 闭合枚举判定，零字符串解析（INV-6）；AnnotationProxy 动态代理不再需要（消费面直读结构体） |
| 注解信息（@Inject/InjectValue/BeanMethod/Description） | **保真（结构体字段化）**：`AnnotationInfo{kind, value}` 进 BeanMeta/描述符（INV-5）；注解默认值/嵌套注解/Class 成员 = 结构体字段逐个裁决（Evidence R-3，批量扩展随对接 WI） |
| scope：singleton/prototype（IocConstants 实态）+ IBeanScope task scope | **子集保真**：BeanScope 两值 + `scope_of`；prototype 逐次新建实例化语义 = **降级**（注册表存引用，工厂面随对接 WI）；task/custom scope = 降级 |
| destroy-method 生命周期回调 | **子集保真**：`destroy_method` 字段 + `destroy_all` 逆序钩子；init-method/延迟初始化/启动编排（start/stop/restart/awaitStartFinished）= 降级/对接 WI |
| containsBean / getBeanScope(String) / injectTo / supportInjectTo | **降级行**：containsBean → `get` catch `UnknownBean` 承载；getBeanScope 字符串面 → `scope_of` BeanScope 枚举承载；injectTo 属性注入器（setter 扫描）= 宿主/对接 WI，不落本期 |
| bean XML 模型族 + loader（beans.xdef/BeanDefinition 解析族，237 文件主体） | **Deferred**：后续对接 WI（meta 表已为其装配期数据底座）；moon.mod 的 nop-xdeps… nop-xdefs import 为**声明导入面**（module map §6.2 deps 行一致） |
| AOP（AopCodeGenerator 源生成/AopProxyHelper/IMethodInterceptor 链） | **显式范式声明**：等价物 = 显式包装器组合（interceptor.before → target.m → interceptor.after 包进手写/生成代理 struct），不落通用框架（INV-8，Non-Goal） |
| GraalVM ReflectConfigGenerator（reflect-config.json） | **范式消失声明**：无反射即无 native-image 反射登记面，等价物缩小为 registry 显式注册清单（Evidence §4 直接收益） |
| 宿主容器适配（NopSpringBeanContainer/NopQuarkusBeanContainer） | **退役声明**：双容器差异在 MoonBit 侧塌缩为同一显式注册表（Evidence §4 子问题 a 结论） |
| xmeta 实体元模型完整面（IObjMeta/ISchema 族） | **Deferred**：nop-xdefs 对接 WI；本期仅落解释路线最小面（INV-7） |

## 依赖

- `entropy-cloud/nop-core@0.1.0`：Value enum（dyn 解释路线动态值出口）。
- `entropy-cloud/nop-xdefs@0.1.0`：声明导入面（module map §6.2 deps 行；bean XML 模型族对接 WI 的 xdef 校验前置）。

## 验证

`cd modules/nop-ioc && moon check --deny-warn && moon test --target all`（四后端）；全树门禁见计划 Verification 行。
