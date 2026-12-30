# Java 生态 → MoonBit 对标

> 何时读我：把 nop-entropy（Java/Spring）的代码翻译成 MoonBit，或判断某个 Java 惯用法在 MoonBit 里应换成什么时。
> 证据：`docs/architecture/moonbit-dev-guide.md`（G1–G30，`[V]` 实测）、`~/ai/moonbit/official/moonbit-docs`（`[S]`）。标记 `[V]` 本仓库实测、`[S]` 官方文档、`[U]` 未验证。

## 0. 心智模型差异

| Java/JVM | MoonBit |
| --- | --- |
| class + interface + 继承 | struct + enum + trait（无继承，ADT 为主） |
| 运行期反射、注解、代理 | 无运行期反射；属性是编译期的（`#derive`、`#deprecated`…） |
| unchecked exception + checked exception | checked errors（`raise`/`suberror`） |
| 泛型类型擦除、wildcard、raw type | 泛型 + trait bound（`[T : Eq]`），无 wildcard |
| 堆对象 + GC | 值 + GC（无所有权标注） |
| `equals`/`hashCode` 手写 | `#derive(Eq, Hash)` |
| Jackson/反射序列化 | `#derive(ToJson, FromJson)` 或手写 |
| Lombok | `#derive(Debug, Eq, ToJson)` |
| Maven/Gradle | `moon` |
| JUnit/TestNG | `moon test`（黑盒/白盒/快照/属性） |
| SLF4J/Logback | `println`/宿主日志，或生态包（如 `moonbitstack/moonlog`） |
| Spring IoC / `@Autowired` | 显式构造参数 + trait object |
| JDBC / DAO | FFI（wasm/native）或宿主进程边界 |
| `synchronized`/线程池 | 结构化并发 `async` + task group（模型不同，不是一一对应） |

## 1. 类型映射

| Java | MoonBit | 备注 |
| --- | --- | --- |
| `class Point { int x; int y; }` | `struct Point { x : Int32; y : Int32 }` | 值类型；默认不可变字段 |
| `interface Shape` | `trait Shape` | 方法用 `Self` |
| `abstract class Expr` + 子类 | `enum Expr { ... }` | 用 ADT 取代继承 |
| `sealed interface` | `pub(all) enum` | 穷尽 match |
| `record`/POJO | `struct` + `#derive(Debug, Eq, ToJson)` | |
| `enum Color { RED, GREEN }` | `enum Color { Red; Green }` | 构造器 UpperCamel |
| `Optional<T>` | `T?`（`Some`/`None`） | |
| `List<T>` / `ArrayList<T>` | `Array[T]` | 可变、带 GC |
| `Map<K,V>` | `Map[K, V]` | 保持插入顺序 |
| `Set<T>` | `@set.Set[T]`（core `set`） | 需在 `moon.pkg` import |
| `StringBuilder` | `StringBuilder` / `StringBuilder` + `<+` | |
| `byte[]` | `Bytes` / `FixedArray[Byte]` | `Bytes` 不可变 |
| `String` | `String`（UTF-16） | 注意码元/字符区别（G15） |
| `long`/`Long` | `Int64` | 也有 `UInt64` |
| `int`/`Integer` | `Int32`（`Int` 是别名） | |
| `BigDecimal` | `@bigint.BigInt` 或 `moonbitlang/x/decimal` | 精度语义要显式选 |
| `char` | `Char` | Unicode 标量 |
| `Supplier<T>` | `() -> T` | 函数值 |
| `Function<A,B>` | `(A) -> B` | |
| `Consumer<T>` | `(T) -> Unit` | |
| `Stream<T>` | `Iter[T]` 或 `Array[T]` | core `iter` |
| `CompletableFuture<T>` | `async`（无 `await`） | 见 async 文档 |
| `Thread`/`ExecutorService` | `@async.with_task_group` | 结构化并发 |
| `Class<T>` | 无 | 无反射 |

## 2. 错误与异常

```java
// Java
try { return parse(s); }
catch (ParseException e) { return defaultValue; }
```

```moonbit
// MoonBit
fn parse_or_default(s : String, default : Int32) -> Int32 noraise {
  parse(s) catch {
    _ => default
  }
}
```

- `throws X` → `raise X`；`RuntimeException` → 要么 `raise`，要么 `try!`（abort）。
- `finally` → `defer`；出错/取消时清理 → `errdefer`。
- 不要把 Java 的 `catch (Exception e)` 直译成 `_ => ()`（会吞掉错误）；至少 `_ => raise e` 或记录诊断。
- 详见 `docs/moonbit-guide/02-language/errors-and-effects`。

## 3. 反射、注解与 IoC

Java 生态最不能直译的部分：

| Java 用法 | MoonBit 替代 |
| --- | --- |
| `@Autowired` 字段注入 | 构造函数参数显式传入 |
| `@Bean` 工厂 | 普通函数 |
| `@Value("${x}")` | 显式 `Config` struct |
| 注解处理器 / 运行期读注解 | 编译期属性 + 代码生成，或手写注册表 |
| `BeanWrapper`/`BeanTool` 反射读写属性 | `trait Bean { get(Self, String) -> Value raise; set(Self, String, Value) raise }` + 手写/生成的实现 |
| 动态代理（AOP） | 显式包装函数或 trait 装饰器 |
| `instanceof` + 强转 | `match` on enum（穷尽检查） |
| `Object` 万能类型 | 显式 `Value` enum（`Null/Bool/Int/Double/Str/…`） |

策略/状态机/窗口类逻辑（Spring 调度线程 + 系统时钟 + 网络 I/O 深度耦合的，如熔断器、断点续传）按「纯逻辑 + port 注入」抽取：时间用 `now() -> Int64` 参数或注入函数、I/O 用 trait（`Fs`/`HttpSend`/`Hasher` 形）构造传入——核心决策面零 `async`/零宿主依赖，四后端离线可测；宿主实现只在组装点注入（nop-ai gateway 三态熔断+滑动窗口、nop-http 续传状态机先例）。

## 4. 泛型与 trait

- Java 的 `interface` + 默认方法 → `trait` + 默认实现（MoonBit 的默认方法需要 `impl` 中写 `= _` 标记，详见 methods 文档）。
- `T extends Comparable<T>` → `[T : Compare]`。
- Java 的 `? extends T` → MoonBit 没有 wildcard；传具体类型或 `ArrayView[T]` 之类的只读视图。
- Java 的 raw type/强转 → MoonBit 不允许；用 enum 包装或显式转换函数。
- 方法挂接：`impl Trait for Type` 之后，dot 调用还需要 `extend Type with Trait::{method}`（G6，`[V]`）。

## 5. 并发与 I/O

- Java 线程池 + 阻塞 I/O → MoonBit `async` 结构化并发（`with_task_group`、`spawn_bg`、取消、`defer`/`errdefer`）。
- 没有 `synchronized`：单线程事件循环 + 结构化任务；共享可变状态要自己设计（或宿主 FFI）。
- 文件/网络/进程 API 是宿主能力，不同后端可用性不同（先 `moon ide doc "@async"`，再 `--target all` 验证）。
- JVM 特有的 `ThreadLocal`、`Executor`、`ForkJoin` 没有直接对应物。

## 6. 构建、依赖与测试

| Java | MoonBit |
| --- | --- |
| `pom.xml` / `build.gradle` | `moon.mod` + `moon.pkg` |
| Maven Central | mooncakes.io（`moon add`） |
| `mvn test` | `moon test --target all` |
| JUnit `@Test` | `test "name" { ... }` |
| AssertJ/Hamcrest | `assert_eq`、`assert_true`、`inspect` 快照 |
| Mockito | 手写 fake / 依赖 trait 注入 |
| JaCoCo | `moon coverage analyze` |
| Javadoc | `moon doc` + `///` 注释 |

## 7. 移植检查清单

- [ ] 每个 Java 类先分类：数据（struct/enum）、行为（trait/fn）、还是框架胶水（重写）。
- [ ] 继承层次先用 enum 表达，再考虑 trait。
- [ ] 异常路径全部改成 `raise` 或 `Result`，没有直译的 `catch (Exception e)`。
- [ ] 反射点列成清单，逐个换成显式 trait 或代码生成。
- [ ] 数值类型逐个确认（`int`→`Int32`、`long`→`Int64`、`BigDecimal`→显式 decimal）。
- [ ] 有 Java 测试的模块，先把测试用例改写成 `moon test`（golden 对照）。
- [ ] 并发/IO 部分单独设计，不逐行翻译。

## 8. 跨语言 golden 语料消费（verify-only adapter）

消费权威侧（如 Java 仓）录制并冻结的 golden 语料做跨语言比对时：

- **MoonBit 侧只读**：adapter/runner 只实现 load + compare 面；record（写 expected）面只存在于权威侧。消费方代码既出题又判卷，测试退化为自证。
- **镜像钉死版本**：本仓镜像注明来源 commit/digest，文档声明 canonical 位置（未合并时给出权威分支与重开条件）；不做第二权威，语料修正一律回权威侧重录后重新镜像，不在镜像上就地编辑。
- **同步走守卫**：digest 锁定 + 守卫脚本族（见 [03-engineering/testing.md](../03-engineering/testing.md) §8 derive-embed-assert-gate），不靠人肉同步多点引用。
- **发现问题走 issue/上游**，不改本地副本。

落地实例：`nop-compat`（recorder 为 record 面、adapter/runner 为 verify 面、digest 以 `check-digest-consistency.mjs` 守卫门禁所指 live digest 为准（随 Nop 侧 SemVer 升版换钉演进）），设计见 `docs/architecture/nop-compat-suite.md`；教训背景见 `docs/lessons/07-golden-corpus-verify-only-consumer.md`。

## 9. 证据

- MoonBit 规则：`docs/architecture/moonbit-dev-guide.md`
- 可见性/包：`~/ai/moonbit/official/moonbit-docs/next/language/packages.md`
- trait/方法：`~/ai/moonbit/official/moonbit-docs/next/language/methods.md`
- 错误：`~/ai/moonbit/official/moonbit-docs/next/language/error-handling.md`
- 本仓库样例：`examples/traits/`、`examples/errors/`、`examples/packages/`
