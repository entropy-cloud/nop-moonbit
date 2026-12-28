# 错误、效果与异常语义

> 何时读我：写任何可能失败的 MoonBit 函数、移植 Java 的异常/`Optional`/`Result`、设计公共 API 的错误类型，或调试 `raise`/`catch`/`try!` 相关编译错误时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/error-handling.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`、本仓库 `examples/errors`（`moon test` 通过）。标记 `[V]` 实测、`[S]` 官方文档。

## 一句话模型

MoonBit 用 **checked errors**：错误是值，`Error` 是所有错误类型的父类型，函数在签名里声明 `raise`，调用者要么处理、要么继续声明 `raise`。没有 Java 式的 unchecked exception，也没有隐式栈展开。

## 1. 定义错误类型

```moonbit
///|
pub suberror ConfigError {
  MissingKey(key~ : String)
  InvalidValue(key~ : String, String)   // 位置参数只写类型
}
```

规则：

- `suberror` 是 `Error` 的子类型，可以自动提升为 `Error`。[S]
- 标签字段写 `label~ : T`，调用与匹配时用 `label=value`；位置参数只写类型（写成 `name : T` 是解析错误）。[V]
- 内置的 `Failure` 通常不直接用；用 `fail("msg")`，它会带上源码位置。[S]

## 2. 声明与传播

```moonbit
///|
pub fn read_port(map : Map[String, String]) -> Int32 raise ConfigError { ... }

///|
pub fn read_port_twice(map : Map[String, String]) -> Int32 raise {
  read_port(map) * 2        // 自动传播，不要写 try
}
```

- 在声明了 `raise` 的函数里，普通调用即传播（G8）。[S]
- `raise` 不带类型 = `raise Error`（宽化）。
- `noraise`：声明“不抛错”，函数体内必须处理所有错误。
- `raise?`：错误多态（高阶函数参数可能抛、也可能不抛）。[S]
- `async fn` 默认可 raise；不要给 async 函数加 `raise` 做传播，只在必须不抛时加 `noraise`。[S]

## 3. 抛出

```moonbit
raise ConfigError::MissingKey(key="port")
raise                      // 在 raise 函数里重抛当前错误（catch 里常见）
```

## 4. 处理

| 写法 | 语义 |
| --- | --- |
| `expr catch { ... }` | 捕获并匹配错误；无错误时返回 expr 的值 |
| `try { ... } catch { ... } noraise { ... }` | 明确区分“出错”和“成功”分支 |
| `try! expr` | 出错即 abort（panic），不是传播（G9） |
| `Result` 转换 | 在 `catch` 里返回 `Err(err)`，成功分支返回 `Ok(v)` |
| `match` on `Error` | 必须带 `_` 兜底；`Type::_ as err` 可收窄到某个 suberror |

```moonbit
///|
test "expected failure" {
  try read_port({ "port": "nope" }) catch {
    ConfigError::InvalidValue(key~, value) => {
      assert_eq(key, "port")
      assert_eq(value, "nope")
    }
    _ => fail("unexpected error")
  } noraise {
    _ => fail("expected ConfigError")
  }
}
```

`catch` 必须覆盖所有可能错误（编译器会检查穷尽性，缺分支报 `partial_match`）。[V]

## 5. Java 语义对照

| Java | MoonBit | 注意 |
| --- | --- | --- |
| `throws IOException`（checked） | `raise IoError` / `raise` | 概念最接近 |
| `RuntimeException`（unchecked） | `raise` + `try!` 或显式 `catch` | MoonBit 没有“看不见的异常” |
| `try { } catch (E e) { } finally { }` | `try { } catch { } noraise { }` + `defer`/`errdefer` | 清理用 `defer`（总是）或 `errdefer`（出错/取消时） |
| `Optional<T>` | `T?`（`Some`/`None`） | 标准库 `Option` |
| `Either<L,R>` / `Result<T,E>` | `Result[T, E]` | core 有 `Result` |
| `throw new IllegalArgumentException` | `raise InvalidArgument(...)` | 建议用有意义的 suberror |
| `e.printStackTrace()` | `inspect(err)` / 诊断渲染 | 无栈回溯的默认打印 |
| `@Transactional` 回滚 | `errdefer` 清理 + 显式状态 | 无运行期事务代理 |

## 6. 测试技巧

- 期望成功：直接调用可失败的函数（测试块本身可以 raise，失败会显示真实错误）。
- 期望失败：上面的 `try ... catch ... noraise { _ => fail(...) }` 配方。
- 快照错误：`catch { err => inspect(err) }`。
- `test "panic ..."` 前缀表示期望 panic（`try!`、越界、`unwrap`）。注意 native 后端不支持 panic 测试（会被标 unsupported）。[V]

## 7. AI 常见错误

| 不要 | 要 | 原因 |
| --- | --- | --- |
| 每个调用都加 `try` | 直接调用，签名声明 `raise` | G8：自动传播 |
| 用 `try!` 传播 | `try!` 只在确实要 abort 时 | G9：它转成 panic |
| `catch { e => ... }` 吞掉未知错误 | 明确分支 + `_ => raise e` 或 `_ => fail(...)` | 避免静默丢错 |
| 把 `raise` 当返回值 | 用 `Result[T, E]` 表示可检查的失败 | 语义不同 |
| 在 `noraise` 函数里调用可失败函数 | 先处理错误 | 编译错误 |
| 给 async 函数加 `raise` | 不加；只在绝不抛时 `noraise` | async 默认可 raise |
| 用异常做控制流 | 用 `Option`/`Result` 或显式状态 | 可读性 + 性能 |

## 8. 跨包边界：typed-raise 非协变与只读 suberror `[V]`

nop-data-service 移植链（nop-biz/nop-auth/nop-rpc，WI9–WI11 三例复发）实测的两个跨包错误面陷阱：

- **typed-raise 非协变**：`fn() -> Unit raise BizError` 闭包**不能**传入声明为 `() -> Unit raise`（宽化 raise）的高阶形参——typed `raise E` 不是 `raise Error` 的子类型，`--deny-warn` 下直接拒编译。跨包事务/回调交界面（如 nop-dao `with_tx`）签名应取宽 `raise Error`，typed 错误沿调用链上行；typed `raise MyError` 只保留在自家不接收高阶回调的调用面。
- **不 raise 的闭包不得标 `raise E`**：`unused_error_type` deny-warn。组合子要求 raise 位而实现不抛时，用非 raising 闭包去标注，或以源内助手（如 `-> T raise Err` 返回型标注的具名函数 / `raise_unknown` 兜底变体）承载。
- **suberror 跨包只读**：`pub suberror` 的构造子仅定义包可用，消费者不能跨包 `raise @pkg.Err::X`；跨包 raise 的错误类型必须 `pub(all) suberror`（nop-postgres `PgAdapterError` 先例同形）。消费者自有错误域时，定义本地 suberror 并在边界映射（WI12 `SliceError::AuthDenied`）。

## 9. 决策清单

- 失败是“预期内”的吗？→ `Result[T, E]` 或 `Option[T]`。
- 失败需要携带结构化信息吗？→ `suberror` + 标签字段。
- 调用者需要精确匹配某种错误吗？→ 具体 `raise MyError`；否则 `raise Error`。
- 有清理逻辑吗？→ `defer`（总是）/ `errdefer`（错误或取消时）。
- 是测试吗？→ 期望失败用 `try/catch/noraise/fail` 配方。
- 写 `catch` 时各 arm 的**类型必须一致**（同型），含错误类型标注——`Unit raise @pkg.Err` 侧以具名 `let f : () -> Unit raise @pkg.Err = () => { ... }` 承载失败路径，两 arm 才能同型（实测 deny-warn 下异型 arm 拒编译）。`[V]`
- 高阶/事务交界面要接他人闭包吗？→ 形参取宽 `raise Error`，不要 typed `raise E`（非协变，拒编译）。
- 错误类型要被其它包 raise 吗？→ `pub(all) suberror`；只读消费则 `pub suberror` + 消费者本地错误域映射。

## 10. 证据

- 官方错误处理文档：`~/ai/moonbit/official/moonbit-docs/next/language/error-handling.md`
- 可运行样例：`examples/errors/errors.mbt`（本仓库）
- 规则速查：`docs/architecture/moonbit-dev-guide.md` G8/G9/G20
- 跨包 typed-raise 非协变 / 只读 suberror 实测：nop-data-service WI9–WI11/WI4 交付日志与计划（`with_tx` 边界、`DbToolError pub(all)`、`PgAdapterError` 先例）
