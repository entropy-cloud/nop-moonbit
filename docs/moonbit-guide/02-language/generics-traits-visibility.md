# 泛型、Trait 与可见性

> 何时读我：设计公共 API、写 trait/impl、给泛型加约束、决定 `pub` 还是 `pub(all)`、或遇到 E4015（方法找不到）/类型不可见时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/{packages,methods,derive}.md`、本仓库 `examples/traits`（`moon test` 通过）。`[V]` 实测、`[S]` 官方文档。

## 1. 可见性：四档

| 声明 | 外部可见性 |
| --- | --- |
| `priv` | 完全不可见 |
| 默认（无修饰） | abstract：只露名字，隐藏表示 |
| `pub` | readonly：可读/可解构/可点调用，不能构造或修改 |
| `pub(all)` | 完全公开：可构造、可读、可改 |

- 函数/`let` 默认私有，`pub` 才导出。
- `pub` 类型不能暴露私有类型（编译器会检查）。
- 同一包内没有这些限制。

Trait 同样四档：`priv trait`、默认 abstract（sealed）、`pub trait`（只读、sealed）、`pub(open) trait`（外部可实现）。实现（`impl`）也有独立可见性：不标 `pub` 的 impl 在包外不算“类型实现了该 trait” `[S]`。

## 2. 泛型

```moonbit
///|
pub fn[T : Eq] contains(xs : ArrayView[T], target : T) -> Bool {
  for x in xs {
    if x == target {
      return true
    }
  }
  false
}

///|
pub fn[T] first_or(xs : ArrayView[T], fallback : T) -> T {
  if xs.length() > 0 { xs[0] } else { fallback }
}
```

- 类型参数在函数名之前：`fn[T] name`（G27）。
- 约束用 trait 名：`[T : Eq]`、`[T : Eq + Show]`。
- 泛型类型：`struct Stack[T] { ... }`、`enum Tree[T] { ... }`。
- 没有 Java 的 wildcard、raw type、类型擦除强转。
- 泛型函数不能作为 `#export_name` 导出 `[S]`。

## 3. Trait

```moonbit
///|
pub trait Shape {
  area(Self) -> Double
  name(Self) -> String = _
}

///|
impl Shape for Circle with area(self) {
  3.141592653589793 * self.radius * self.radius
}

///|
impl Shape for Circle with name(self) {
  "circle"
}

///|
pub extend Circle with Shape::{area, name}
```

规则：

- 方法在 trait 里写 `fn m(Self, ...)`；`Self` 指实现类型。
- 默认实现：trait 里声明时加 `= _`，并在 `impl` 里写 `impl Trait with method(...) { ... }` `[S]`。
- 超 trait：`trait A : B`；在泛型体里调用来自超 trait 的方法用限定调用 `B::m(x)`，不要 dot `[S]`。
- **`impl` 只表示“实现了”，不会把方法挂到类型上**；dot 调用需要 `extend Type with Trait::{m}`（G6；否则 E4015）`[S]`。`pub extend` 才对其它包可见。
- trait object：`value as &Trait`；对象方法同样需要 extend 才能 dot 调用，否则用 `Trait::m(value)` `[S]`。
- 空 trait 不会自动实现：显式 `impl Empty for S`（G29）`[V]`。
- 一致性：类型的方法只能在类型所在包定义；impl 只能由类型包或 trait 包写。本地私有方法（local method）是例外 `[S]`。

## 4. 内置 trait 与 derive

内置：`Eq`、`Compare`（: Eq）、`Hash`、`Show`、`Default`、`ToJson`、`FromJson`。

可 derive：`Eq`、`Compare`、`Debug`、`Default`、`Hash`、`Arbitrary`、`Shrink`、`FromJson`、`ToJson`。

- 派生要求所有字段都实现了对应 trait。
- 运算符重载通过内置 trait：`+` = `Add`、`==` = `Eq`、`[]` = 方法别名 `_[_]` 等 `[S]`。

## 5. Java 对照

| Java | MoonBit |
| --- | --- |
| `public class Foo` | `pub(all) struct Foo` |
| `private` | 默认（包内）或 `priv` |
| `protected` | 没有直接对应物（包 + trait 组合） |
| `interface` | `trait` |
| `default` 方法 | trait 默认方法（`= _` + `impl`） |
| `extends`（继承实现） | `impl Trait for Type` + `extend` |
| `implements` | `impl Trait for Type` |
| `T extends Comparable<T>` | `[T : Compare]` |
| `? extends T` | 无；用只读视图或具体类型 |
| 泛型擦除 | 没有擦除语义的强转 |
| 注解处理器 | 编译期属性 + 代码生成 |

## 6. AI 常见错误

| 不要 | 要 |
| --- | --- |
| `impl` 后直接 `x.m()` | 加 `extend X with T::{m}`（G6） |
| 假设空 trait 自动实现 | 显式 `impl`（G29） |
| `fn m[T]` | `fn[T] m`（G27） |
| `pub struct` 后从外部构造 | 需要 `pub(all)` |
| 在别的包给类型加方法 | 只能在类型包；用本地私有方法或新 trait |
| 用 dot 调用超 trait 方法 | `SuperTrait::m(x)` |
| 为调试 derive `Show` | `#derive(Debug)`（G12） |

## 7. 决策清单

- 类型要被外部构造/修改吗？→ `pub(all)`；只读 → `pub`。
- 行为要开放给外部实现吗？→ `pub(open) trait`。
- 方法要被 dot 调用吗？→ 记得 `extend`。
- 泛型要什么能力？→ 最小约束（`Eq`、`Compare`、`Hash`、`Show`）。
- 需要运行期多态吗？→ `&Trait` object。
- 只是调试/相等/哈希？→ derive。
