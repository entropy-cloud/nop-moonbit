# 无运行时反射：IoC bean 容器 / 类模型 / 注解 / xmeta → 显式 trait + registry + meta 表

> 源项目：nop · 影响面：平台层反射地基（`nop-core/reflect` / `nop-api-core/ioc` / `nop-xlang/xmeta` / `reflect/aop` / `nop-codegen/graalvm`） · 证据：`/Users/abc/app/nop-entropy/nop-kernel/`（只读取证） · 状态：方案（样例已验证）

> 对应 WI：M2-WI7 · 对应盘点：[00-inventory.md](00-inventory.md) D2（严重度=高） · 语言构造依据：[../../02-language/generics-traits-visibility.md](../../02-language/generics-traits-visibility.md)、[../../02-language/errors-and-effects.md](../../02-language/errors-and-effects.md)

## 1. 问题

nop 平台的动态能力整体建立在 Java 运行时反射上：`IClassModel`（`IClassModel.java` 第 24 行 `public interface IClassModel extends IAnnotatedElement`）把一个类抽象成「属性读写器 + 方法/构造器模型 + 注解查询」的统一元数据面，`BeanTool.getProperty`（`BeanToolImpl.java` 第 112 行 `return getBeanModel(bean).getProperty(bean, propName, scope);`）按字符串属性名对任意对象读写；IoC 容器 `IBeanContainer` 按 bean 名（`getBean`）、按类型（`getBeanByType`/`getBeansOfType`）、按注解（`getBeansWithAnnotation`）三路查找并完成注入；`AnnotationProxy`（第 46 行 `Proxy.newProxyInstance(...)`）用 JDK 动态代理把注解元数据 `Map` 变成注解接口的运行期实现；xlang 的 xmeta 体系（`IObjMeta`/`ISchema` 族）以 XML 元描述驱动对象模型；AOP 代理则由 `AopCodeGenerator` 以 `StringBuilder` 拼接 **Java 源码**生成代理类（非字节码织入）。

MoonBit 无运行时反射、无 `Class`/`Method` 元对象、无 `Proxy` 动态代理、无 class 继承（见 `docs/moonbit-guide/02-language/generics-traits-visibility.md`）。因此「任意类的属性按名读写 + 注解扫描 + 动态代理」这一整套地基无法照搬，必须换范式。本难点回答四个子问题：(a) IoC bean 容器（按名/按类型查找、装配与注入）在 MoonBit 怎么落；(b) `IClassModel` 的属性/方法/注解元数据面用什么承载；(c) Java 注解（`@Inject`/`InjectValue`/`BeanMethod` 等，消费面为 `IAnnotatedElement`/`IAnnotationSupport`/`AnnotationProxy`）在 MoonBit 无注解语法下的等价物；(d) xmeta/xmir 元模型与 AOP 代理生成（`AopCodeGenerator`/`AopProxyHelper`、GraalVM `ReflectConfigGenerator`）在「解释 vs 代码生成」两条路线间怎么分。

## 2. 约束与不变量

移植后必须保持以下行为不变量（编号供 §6 验收引用）：

1. **INV-1 按名查找语义**：`getBean(name)` 找到返回实例、找不到**报错而非返回 null**（Java 侧 `StaticBeanContainer.getBean` 第 54 行 `throw new IllegalArgumentException("unknown bean:" + name)`）；MoonBit 侧对应为显式错误类型（缺 bean 是可预期路径，用 `suberror` 变体而非 abort）。
2. **INV-2 按类型查找与消歧**：`tryGetBeanByType`/`getBeansOfType` 语义保留；同类型多实现时的候选消歧（`findAutowireCandidate`）在 MoonBit 侧有显式对应物（注册表内的类型谓词过滤 + 显式候选选择）。
3. **INV-3 装配顺序 = 依赖顺序**：Java 侧 bean XML 的依赖注入由容器按定义序/依赖图实例化；MoonBit 侧装配是纯函数：先构造被依赖 bean，再构造依赖它的 bean，再注册——顺序显式可见、可测试。
4. **INV-4 属性读写与直接字段访问同构**：热路径（ORM 实体访问、序列化循环）的属性读写在 MoonBit 侧编译为**直接字段访问**（trait 分派静态落实），不得退化为运行期字符串查找 + 装箱值解释（Java 反射的缺陷恰恰是 nop 用 `MethodInvokers`/`FunctionSpecializedPropertyGetter` 等手段规避的）。
5. **INV-5 注解驱动的行为开关保留**：`@Inject`/`InjectValue`/`BeanMethod`/`Description` 等注解携带的装配与描述信息在 MoonBit 侧全部保留（信息进模型层结构体），不丢失。
6. **INV-6 注解查询按类型可判定**：`IAnnotationSupport.getAnnotation(Class)` 的按注解类型查询语义保留，MoonBit 侧等价查询不依赖字符串解析。
7. **INV-7 元描述数据驱动性保留**：xmeta/xmir 是**数据**（XML/JSON 描述 → 运行期 `IObjMeta` 模型对象，`IObjMeta.java` 第 27 行 `interface IObjMeta extends IXDslModel, IObjSchema, ITagSetSupport, IExtensibleObject`），用户自定义模型必须继续走数据驱动路线，不能要求用户类型参与编译期生成。
8. **INV-8 AOP 拦截链语义保留**：`IMethodInterceptor` 链的前后置拦截语义保留；MoonBit 无动态代理，等价物为显式包装器组合或生成代理源码（与 Java 侧 `AopCodeGenerator` 同为**源生成/显式构造**，非字节码织入）。

MoonBit 侧硬约束：语言构造以 `docs/moonbit-guide/02-language/` 记载为准（trait/`impl`/泛型约束/`extend`/`enum`/`struct`/`Map`/`suberror`/`raise`）；`struct` 字段默认不可变，Java bean 的可变属性须显式 `mut`；trait 方法可声明 `raise`（本文 scratch 实测通过）；泛型约束下的 dot 调用可用，非泛型处 trait 方法 dot 调用需 `extend` 或限定调用 `Trait::m(x)`（guide G6）。

## 3. 候选方案（含否决理由）

### 候选 A：手写全量 meta trait（每类型手写 `IClassModel` 等价物）

思路：为每个需要反射语义的类型手写一个「类模型」impl（属性 getter/setter 映射 + 方法表 + 注解结构体），完全静态、零代码生成。

- 优点：零工具链依赖，形状最直白；类型安全最强（编译期穷尽）。
- 缺点（否决理由）：**维护成本爆炸**——nop 语料中 bean/实体/配置类数以百计（`nop-core/reflect/bean/` 一层就有 33 个类，全平台更多），每加一个属性要同步改两处（类型定义 + meta impl），漂移只能靠测试兜底；且与语料既有「模型由 xmeta/beans.xml 描述驱动」的现实相悖（描述改了代码要人肉同步）。作为**手写兜底示例**保留价值，作为全量方案否决。**否决：规模不可行。** [S]

### 候选 B：数据驱动 runtime 解释（DynamicObject + 属性表解释执行）

思路：把所有「反射消费对象」统一为 `DynamicObject { props : Map[String, PropValue] }`，`getProperty`/`setProperty` 全部查 Map 解释执行，完全对齐 xmeta 的数据驱动气质。

- 优点：实现最薄，与 WI8 `Value` enum、WI11 XLang 解释器天然衔接；对用户自定义模型（INV-7）是唯一自然形状。
- 缺点（否决理由）：破坏 **INV-4**——平台自身的静态类型（bean、实体）也退化为字符串查 Map + 装箱/拆箱，热路径（ORM 实体属性访问每次循环发生）性能不可接受；且静态类型字段（方法分派、编译期检查）全部丧失，Java 侧 `MethodInvokers` 精心做的调用点特化（避免反射开销）在 MoonBit 侧反向倒退。**否决：热路径性能与类型安全双失守（INV-4）。** [S]

### 候选 C：外部 codegen 产 MoonBit 注册文件（对齐既有 biz-gen 思路）

思路：仿照语料既有代码生成范式（xmeta/xmir → 生成代码），写外部生成器：从 `beans.xml`/xmeta 描述（或直接扫 MoonBit `struct` 定义）生成 meta 表常量、`impl BeanOps`、registry 装配函数等 `.mbt` 注册文件，构建期参与编译。

- 优点：与 nop「模型描述驱动 + 代码生成」的既有工程气质完全同构（语料 AOP 本来就是 `AopCodeGenerator` 源生成而非织入）；生成的就是候选 A 的代码，人不用手写；生成的 meta 表可被编译器内联优化（INV-4 成立）。
- 缺点：引入构建期生成步骤（`moon test` 前置 codegen），调试链路变长；生成器本身要维护；对运行期才确定的用户自定义模型无能为力（仍需候选 B 的解释路线承接 INV-7）。
- 结论：**部分采纳**——作为「静态已知类型」的批量产出手段，与推荐方案同形状；工具归入原型 WI 落地。 [S]

### 候选 D：宏 derive 生成 meta 表（`#derive(...)` 编译期生成）

思路：用 MoonBit derive 宏在编译期从 `struct` 定义直接派生 meta 表与 `impl BeanOps`（如 `#derive(BeanMeta)`），免除外部生成器。

- 缺点（否决理由）：**derive 宏自定义能力未在 `docs/moonbit-guide/02-language/` 记载**（guide 仅记载内建 derive：`Eq`/`Debug`/`Compare` 等），自定义 derive 的能力边界、跨包可见性、触发方式均需 scratch 实测后才能采信；按计划条款「未记载构造先 scratch 实测」，本次 scratch 未实测宏（先验证目标形状），该路线作为 meta 表**产出手段**的候选记入 §7 R-1，待实测后可在原型 WI 替换候选 C 的外部生成器。
- 结论：**暂不采信，挂起待实测**（形状与 C 等价，若可行则优先于 C）。 [U]

## 4. 推荐方案（可行性 / 优雅 / 效率）

**推荐：显式 registry + trait 分派 + 类型级 meta 表**（产出手段：候选 C/D 二选一，形状相同）：

- 每个需要反射语义的 MoonBit 类型定义一个 `impl BeanOps`（属性按名 get/set 的 `match` 分派 + `prop_meta()` 元表），等价于 Java「每类一个 `IClassModel` 实例」（`ClassModelBuilder` 的生成物）；
- 装配期由纯函数构造 `BeanRegistry`（`Map[String, BeanRef]` + 按类型谓词查找），等价 `IBeanContainer` 的三路查找面；缺 bean 报 `BeanError::UnknownBean`（INV-1）；
- 注解信息落为 meta 表内的显式结构体字段（INV-5/6），`AnnotationProxy` 的「注解接口动态实现」不再需要——消费者直接读结构体。

- **可行性**：仅用 guide 记载构造（`pub trait` + 带 `raise` 的 trait 方法、`impl Trait for Type with fn`、泛型约束 `[T : BeanOps]`、`Map`、`suberror`、`#derive`）；scratch 包四后端（wasm/wasm-gc/js/native）`moon check --deny-warn` 0 告警 + `moon test` 6/6 通过（见 §5），可行性闭合。 [V]
- **优雅**：Java 的「反射元对象」映射为「trait impl 即元对象」——`get_prop` 的 `match` 分支与 Java `BeanPropertyModel` 一一对应；注册表装配函数对齐 beans.xml 的声明序（INV-3）；注解消费从「运行期代理」变成「结构体字段读取」，少一层间接。
- **效率**：泛型约束下 `read_prop`/`write_prop` 编译为 trait 分派的静态调用（每属性一个 `match` 分支，可被内联为直接字段访问，INV-4）；registry 查找是 `Map` 哈希，只发生在容器边界（Java 侧同样如此），不进热路径；meta 表为编译期数组常量，零运行期构建成本。
- **取舍声明**：属性名分派从 Java 运行期哈希查表变为编译期 `match`，失去**按字符串动态扩展属性**的能力——这部分正是候选 B（数据驱动解释）的领地。因此最终答案不是单选，而是**两路线分工**（对子问题 (d) 的结论）：
  1. **代码生成/静态路线**（推荐方案 + 候选 C/D 产出）：平台自身 bean、实体、配置类——静态已知，走 meta 表 + registry；
  2. **解释路线**（候选 B 的 `Value` 化变体）：xmeta/xmir 描述的用户自定义模型（INV-7）——运行期 XML/JSON → `IObjMeta` 等价模型对象 → 解释求值，与 WI8 `Value` enum、WI11 解释器协同。
  两路线的分界线与 Java 语料现实一致：Java 侧 xmeta 同样是数据驱动模型，`IClassModel` 反射只服务静态已知类。
- **AOP 与 GraalVM 面归类**：`AopCodeGenerator`（第 40 行起，`StringBuilder buf` 拼接源码）本质是**代理源码生成**，MoonBit 侧等价物是「显式包装器组合」（把 `IMethodInterceptor` 链包进生成/手写的代理 `struct`，方法体为 `interceptor.before → target.m → interceptor.after`），与推荐方案同一范式；`enhancer/StringBeanModelEnhancer`（第 19 行 `implements IBeanModelEnhancer`）是**装配期对 BeanModel（反射模型）的增强**（给 `String` 属性挂特化 getter），非字节码织入——MoonBit 侧对应「meta 表构建期的钩子扩展」，同样无需织入；GraalVM `ReflectConfigGenerator`（`nop-codegen/graalvm/`，第 66 行生成 `reflect-config.json`）是给 native-image 补登记反射类的注册面，MoonBit 无反射即无此面，其等价物缩小为「registry 显式注册清单」——这一项在 MoonBit 侧**自然消失**，是换范式的直接收益。

**子问题结论**：(a) IoC = 装配期纯函数构造显式 `BeanRegistry`（按名 `Map` + 按类型谓词），Spring/Quarkus 双容器适配差异（`NopSpringBeanContainer` 委托 `ConfigurableApplicationContext`、`NopQuarkusBeanContainer` 委托 CDI `Instance`/`Arc` 容器）在 MoonBit 侧塌缩为同一显式注册表——「宿主容器适配」这一层整体退役；(b) 类模型 = `impl BeanOps`（trait impl 即元对象）+ 类型级 meta 表；(c) 注解 = meta 表/专用结构体显式承载（命名约定 + 显式注册，宏 derive 产出手段待实测）；(d) xmeta = 数据驱动解释路线保留，AOP = 源生成/显式包装，GraalVM 注册面自然消失。

## 5. MoonBit 代码（[V]）

验证包（已入库，2026-12-26 迁移）：`examples/prototypes/porting_verify/no_reflection/`（根 moon.mod 内的包，复跑命令见下）。

**验证命令与输出摘要**（2026-12-23 实跑）：

```bash
export PATH="$HOME/.moon/bin:$PATH"
(repo root，逐包复跑) moon check --deny-warn -p examples/prototypes/porting_verify/no_reflection
moon check --deny-warn        # → Finished. moon: ran 3 tasks, now up to date（0 error 0 warning）
moon test                     # → Total tests: 6, passed: 6, failed: 0.
moon test --target all        # → 6/6 passed on [wasm] [wasm-gc] [js] [native]（四后端全绿）
```

无任何后端失败。[V]
**2026-12-26 迁移复跑（入库包实跑）**：`moon test --target all -p examples/prototypes/porting_verify/no_reflection` → 四后端各 6/6，exit 0；`moon check --deny-warn -p examples/prototypes/porting_verify/no_reflection` 0 告警。入库实现为依据本文档覆盖点描述重建的最小实现（重建依据与缺口见包内 README）。[V]

核心代码（与 scratch 实跑版本一致，节选主干；内联测试 6 个见 scratch 文件）：

```moonbit
// 属性值建模（最小化；完整版接 WI8 Value enum）
#derive(Eq, Debug)
pub enum PropValue {
  S(String)
  I(Int)
}

// 属性元数据：= BeanPropertyModel 的 name/readable/writable 最小面（INV-5/6）
#derive(Eq, Debug)
pub struct PropMeta {
  name : String
  readable : Bool
  writable : Bool
}

// 缺 bean / 属性不存在：= StaticBeanContainer.getBean 抛 IllegalArgumentException（INV-1）
#derive(Eq, Debug)
pub suberror BeanError {
  UnknownBean(name~ : String)
  UnknownProp(bean~ : String, name~ : String)
}

// trait 分派：每种 bean 类型一个 impl（= IClassModel 每类一实例）
pub trait BeanOps {
  get_prop(Self, name : String) -> PropValue raise BeanError
  set_prop(Self, name : String, v : PropValue) -> Unit raise BeanError
  prop_meta(Self) -> Array[PropMeta]
}

// 示例 bean：= Java POJO
#derive(Eq, Debug)
pub struct UserService {
  mut name : String
  mut retries : Int
}

// 类型级 meta 表：编译期写死（= ClassModelBuilder 生成物）
fn user_service_meta() -> Array[PropMeta] {
  [
    { name: "name", readable: true, writable: true },
    { name: "retries", readable: true, writable: true },
  ]
}

// impl = 该类型反射模型的手写/生成实例（推荐方案的形状；产出可由 codegen/derive 宏生成）
impl BeanOps for UserService with fn get_prop(self, name) {
  match name {
    "name" => PropValue::S(self.name)
    "retries" => PropValue::I(self.retries)
    _ => raise BeanError::UnknownProp(bean="UserService", name~)
  }
}

impl BeanOps for UserService with fn set_prop(self, name, v) {
  match name {
    "name" =>
      match v {
        PropValue::S(s) => self.name = s
        _ => raise BeanError::UnknownProp(bean="UserService", name~)
      }
    "retries" =>
      match v {
        PropValue::I(n) => self.retries = n
        _ => raise BeanError::UnknownProp(bean="UserService", name~)
      }
    _ => raise BeanError::UnknownProp(bean="UserService", name~)
  }
}

impl BeanOps for UserService with fn prop_meta(_self) {
  user_service_meta()
}

// 异构 bean 装箱（保持分派同构；完整版可扩为 per-type 注册结构，见 §7 R-2）
#derive(Eq, Debug)
pub enum BeanRef {
  UserService(UserService)
}

// 注册表：编译期/装配期构造的显式 registry（= IBeanContainer 查找面，INV-1/2）
#derive(Eq, Debug)
pub struct BeanRegistry {
  by_name : Map[String, BeanRef]
}

pub fn BeanRegistry::get(self : BeanRegistry, name : String) -> BeanRef raise BeanError {
  match self.by_name.get(name) {
    Some(bean) => bean
    None => raise BeanError::UnknownBean(name~)
  }
}

// 按类型查找（= tryGetBeanByType(clazz) + findAutowireCandidate 消歧入口，INV-2）
pub fn BeanRegistry::try_get_by_type(
  self : BeanRegistry,
  matcher : (BeanRef) -> Bool,
) -> BeanRef? {
  for entry in self.by_name {
    let (_, bean) = entry
    if matcher(bean) {
      return Some(bean)
    }
  }
  None
}

// 泛型分派：属性读（= BeanTool.getProperty，trait 约束静态落实，INV-4）
pub fn[T : BeanOps] read_prop(bean : T, name : String) -> PropValue raise BeanError {
  bean.get_prop(name)
}

// 装配期构造：= bean XML 解析后逐条注册（构造注入顺序显式可见，INV-3）
pub fn build_registry() -> BeanRegistry {
  let reg = BeanRegistry::new()
  let svc = { name: "default", retries: 3 }
  reg.register("userService", BeanRef::UserService(svc))
  reg
}

///|
test "registry 按名查找" { /* get + read_prop 断言 */ }

///|
test "缺失 bean 报错路径" {
  let outcome = (reg.get("nope") catch { err => Err(err) } noraise { b => Ok(b) })
  match outcome {
    Err(BeanError::UnknownBean(name~)) => assert_eq(name, "nope")
    _ => fail("expected UnknownBean")
  }
}

///|
test "属性读写与直接字段访问同构" {
  let svc = { name: "a", retries: 1 }
  write_prop(svc, "retries", PropValue::I(5))
  assert_eq(svc.retries, 5)          // 写入后直接字段可见 → 同一存储（INV-4）
  assert_eq(read_prop(svc, "name"), PropValue::S("a"))
}

///|
test "meta 表查询" { /* prop_meta 返回 2 条、首条 name="name" */ }

///|
test "按类型查找（tryGetBeanByType 等价）" { /* 谓词命中/不命中各断言一次 */ }
```

样例覆盖点：按名查找、缺 bean 报错路径、属性不存在报错路径、属性读写与直接字段访问同构、meta 表查询、按类型查找。scratch 实测获得的工具链事实：trait 方法可声明 `-> T raise SubError` 并在 impl 中 `raise`（四后端验证通过）；`const` 不接受 `Array` 复合常量（需改为 `fn` 返回）；trait impl 方法 dot 调用在非泛型处需限定调用 `BeanOps::prop_meta(u)`（guide G6 实证）；`try` 块内混入 `fail(...)`（`Failure`）会导致 catch 分支按 `Failure` 统一而无法匹配 `BeanError`——用「`expr catch { err => Err(err) } noraise { x => Ok(x) }` → `match Result`」配方绕开。[V]

## 6. 验证计划与验收标准

可执行验收（每条对应一个可运行命令或测试名）：

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | 样例包编译零告警 | `(repo root，逐包复跑) moon check --deny-warn -p examples/prototypes/porting_verify/no_reflection && moon check --deny-warn` exit 0 |
| A-2 | 样例全后端测试通过（含 INV-1/2/3/4 覆盖点） | `moon test --target all` 输出 wasm/wasm-gc/js/native 各 `6, passed: 6` |
| A-3 | registry 按名/按类型查找可单测 | scratch 测试 `"registry 按名查找"` + `"按类型查找（tryGetBeanByType 等价）"` 通过 |
| A-4 | 缺失 bean 报错路径有测试 | scratch 测试 `"缺失 bean 报错路径"`（`UnknownBean` 变体 + 名字断言）与 `"属性不存在报错路径"`（`UnknownProp`）通过 |
| A-5 | 属性读写路径与直接字段访问同构 | scratch 测试 `"属性读写与直接字段访问同构"`：`write_prop` 后 `svc.retries` 直接读为 5（同一存储，非副本） |
| A-6 | 根工作区不受影响 | worktree 根 `moon check --deny-warn` 与 `moon test --target all` exit 0（scratch 完成后复跑） |
| A-7 | 文档引用无悬空 | `node tools/check-doc-references.mjs` 等 age-docs 三命令 exit 0 |

**P0 原型规则衔接**：roadmap「分级标准」要求每个 P0/P1 难点有可运行原型或说明为何无法原型化。M6 现有原型清单（WI26–WI32）不含反射原型。处理如下：

- **§5 scratch 样例（[V]，四后端全绿）是当前最小可运行验证**——它已覆盖推荐方案的全部机制形状（registry/trait 分派/meta 表/错误路径）。
- **完整原型推迟理由**：反射替代的完整原型（多类型 registry、xmeta 解释路线、AOP 包装器链、注解结构体族）**依赖 IoC 装配方案定型**——registry 形状（per-type 注册结构 vs enum 装箱）、注解承载结构、与 WI8 `Value`/WI11 解释器的接缝都要等本方案的推荐结论经后续 WI（WI8/WI11）校准后再固化，否则原型必然返工。建议 coordinator 在 roadmap 增补一个原型 WI（如「IoC registry + meta 表原型」），落地为 `examples/prototypes/bean_registry/`，其设计输入即本文档 §4/§5；落盘后在本目录登记原型索引。

**规范载体**：候选 C 的落地规范已独立成文——`docs/architecture/reflection-metadata-codegen.md`（声明式元数据文件 + delta 叠加 + 粒度闸门 + 一次生成四类产物），roadmap M8 WI36–WI38 承接；本文档 §3/§4 的结论不变，该规范是其机制细化与工程化形态。

后续增量验证计划：Java 侧既有 IoC/反射测试（`/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/test/java/io/nop/api/core/ioc/TestBeanContainer.java`）可作为差分测试向量来源；热路径性能基准对比属性访问每千次分派成本（trait 静态分派 vs Java `MethodInvoker`）。

## 7. 风险与未决点

- **R-1 meta 表产出手段未定型（宏 vs 外部 codegen）**：自定义 derive 宏能力未在 `docs/moonbit-guide/02-language/` 记载（候选 D，[U] 未实测）。影响：若宏不可用/受限，全量类型覆盖必须走外部 codegen（候选 C），构建链多一步。观察方式：原型 WI 首项即实测自定义 derive 宏（含 `raise` 方法、跨包 impl、可见性），按结果二选一。
- **R-2 异构 bean 的开放扩展**：scratch 用 `enum BeanRef` 装箱，新增 bean 类型需改 enum——封闭但改点集中；Java 侧容器对类型开放。影响：插件式扩展（第三方注册 bean）需要 trait object（`&Trait`，guide 记载）或 codegen 重新生成注册清单。观察方式：原型 WI 验证 `&BeanOps` 形状的 four-backend 可用性与性能。
- **R-3 注解语义深水面**：Java 注解有默认值、嵌套注解、`Class` 类型成员（如 `annotations/core/` 族的 `BeanClass`/`StaticFactoryMethod`）；MoonBit 显式结构体需逐个决定默认值表达（构造函数参数）与 `Class` 成员替代（类型级 token / 函数引用）。影响：注解结构体设计工作量随注解族增长。观察方式：原型 WI 选取 `@Inject`/`InjectValue`/`BeanMethod` 三个代表先验证，再批量。
- **R-4 解释路线与 WI8/WI11 耦合**：xmeta 用户自定义模型的解释执行依赖 `Value` enum（WI8）与表达式解释器（WI11）的 API 定型。影响：本方案的两路线分界线（§4）在 WI8/WI11 落地前只锁定静态侧，解释侧形状可能调整。观察方式：WI8/WI11 方案评审时回查本文档 §4 分界线条款。
- **R-5 MoonBit 工具链演进**：trait `raise` 方法、`impl ... with fn` 等处于快速演进期（WI6 scratch 已踩到 `derive()`→`#derive()`、`Show`→`Debug` 废弃）。影响：scratch/原型需随 moon 升级维护。观察方式：每次升级后在 `examples/prototypes/porting_verify/no_reflection/` 复跑 `moon check --deny-warn && moon test --target all`。

## 8. 证据

源码（语料只读 `/Users/abc/app/nop-entropy`；均已在引用前 `ls`/`grep` 核验存在，取自实际源码树，不含 `_tmp/`/`target/`/`_dump/`/构建副本）：

- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/IClassModel.java`（第 24 行 `public interface IClassModel extends IAnnotatedElement`；第 73–89 行 `getConstructors`/`getMethods`/`getMethodWithAnnotation`/`getConstructor` 族）——类模型抽象面（子问题 b）
- **反射调用点（带行号）**：`/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/bean/BeanToolImpl.java`（第 100 行 `public Object getProperty(Object bean, String propName, IEvalScope scope)`，第 112 行 `return getBeanModel(bean).getProperty(bean, propName, scope);`）——按名属性读写的反射分派消费点（INV-4）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/proxy/AnnotationProxy.java`（第 32 行 `implements InvocationHandler`，第 46 行 `Proxy.newProxyInstance(...)`）——注解接口的动态代理生成（子问题 c）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/IAnnotationSupport.java`（第 12–13 行 `interface IAnnotationSupport` / `<T extends Annotation> T getAnnotation(Class<T> annotationClass)`）；同目录 `IAnnotatedElement.java`、`IAnnotationData.java`——注解查询面（INV-6）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/impl/ClassModelBuilder.java` 与 `impl/ClassModel.java`——`IClassModel` 的构建与实现（meta 表的手写对照物，候选 A 参照）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/ioc/IBeanContainer.java`——容器查找面：`getBean(String)`/`getBeanByType`/`tryGetBeanByType`/`getBeansOfType`/`getBeansWithAnnotation`/`findAutowireCandidate`/`injectTo`（子问题 a，INV-1/2）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/ioc/StaticBeanContainer.java`（第 54 行 `throw new IllegalArgumentException("unknown bean:" + name)`）——缺 bean 报错语义基准（INV-1）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/main/java/io/nop/api/core/annotations/ioc/`——注入注解族：`BeanMethod.java`（第 22 行 `public @interface BeanMethod`）、`InjectValue.java`（第 22 行 `public @interface InjectValue`）、`DelayMethod.java`、`IgnoreDepends.java`（INV-5）
- `/Users/abc/app/nop-entropy/nop-spring/nop-spring-core-starter/src/main/java/io/nop/spring/core/ioc/NopSpringBeanContainer.java`（第 100–101 行 `getBeansWithAnnotation` 委托 `context.getBeansWithAnnotation(annClass)`）——Spring 容器适配
- `/Users/abc/app/nop-entropy/nop-quarkus/nop-quarkus-core-starter/src/main/java/io/nop/quarkus/core/ioc/NopQuarkusBeanContainer.java`（第 128 行 `container().select(Object.class, new MarkerInterfaceAnnotation(annClass))`）——Quarkus/CDI 容器适配（双容器差异证据）
- **bean XML → 实例化路径**：`/Users/abc/app/nop-entropy/nop-spring/nop-spring-delta/src/main/java/io/nop/spring/delta/beans/NopBeansAutoConfiguration.java`（第 42 行 `findModuleResources(false,"/beans", "beans.xml")`，第 51 行 `DslNodeLoader.INSTANCE.loadFromResource(resource,"/nop/schema/beans.xdef")`，第 56 行 `reader.loadBeanDefinitions(springResource)`）——beans.xml 经 xdef 校验后交给 Spring `XmlBeanDefinitionReader` 实例化（INV-3）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/`——元描述体系：`IObjMeta.java`（第 27 行 `interface IObjMeta extends IXDslModel, IObjSchema, ITagSetSupport, IExtensibleObject`）、`ISchema.java`、`ObjMetaHelper.java`；`xmeta/reflect/` 子目录——数据驱动模型（子问题 d，INV-7）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/aop/AopCodeGenerator.java`（第 40 行 `public class AopCodeGenerator`，第 44 行 `private final StringBuilder buf = new StringBuilder()`）——AOP 代理**源码生成**（非字节码织入）；同目录 `AopProxyHelper.java`（`InvocationHandler` 公共方法分派）、`IMethodInterceptor.java`、`AopAnnotationsLoader.java`（INV-8）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/reflect/enhancer/StringBeanModelEnhancer.java`（第 19 行 `public class StringBeanModelEnhancer implements IBeanModelEnhancer`，`enhance` 内挂 `FunctionSpecializedPropertyGetter`）——装配期 BeanModel 增强（模型级增强，非源生成也非字节码织入）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-codegen/src/main/java/io/nop/codegen/graalvm/ReflectConfigGenerator.java`（第 37 行 `public class ReflectConfigGenerator`，第 66 行生成 `reflect-config.json`）——GraalVM native-image 反射注册面（MoonBit 侧自然消失）
- `/Users/abc/app/nop-entropy/nop-kernel/nop-api-core/src/test/java/io/nop/api/core/ioc/TestBeanContainer.java`——容器行为差分测试向量来源

本仓库：

- 语言构造依据：`docs/moonbit-guide/02-language/generics-traits-visibility.md`（trait/impl/extend/trait object/泛型约束）、`docs/moonbit-guide/02-language/errors-and-effects.md`（`suberror`/`raise`/`catch`/`noraise`）
- 既有可运行样例：`examples/traits/traits.mbt`、`examples/errors/errors.mbt`
- 本 WI scratch 包（[V] 实测）：`examples/prototypes/porting_verify/no_reflection/`（`moon check --deny-warn` 0 告警；`moon test --target all` wasm/wasm-gc/js/native 各 6/6 通过）
- 盘点依据：`docs/moonbit-guide/07-porting-difficulties/nop-platform/00-inventory.md` D2
- 先例文档：`docs/moonbit-guide/07-porting-difficulties/nop-platform/01-error-model.md`（结构/标注风格基准；R-2 与本文档同范式）
