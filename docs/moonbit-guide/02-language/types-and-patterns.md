# 类型、模式匹配与数据建模

> 何时读我：设计 MoonBit 的数据类型、把 Java/TS 的类层次改成 ADT、写 match/guard、或遇到“类型对不上/不可变/歧义”的编译错误时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/fundamentals.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`、本仓库样例。`[V]` 实测、`[S]` 官方文档。

## 1. 内置类型（够用即可，不展开）

`Unit` `Bool` `Byte` `Int16` `Int32`（`Int` 别名） `UInt16` `UInt32`（`UInt`） `Int64` `UInt64` `Float` `Double` `Char` `String`（UTF-16） `Bytes`（不可变字节） `Array[T]` `FixedArray[T]` `ReadOnlyArray[T]` `ArrayView[T]` `Map[K,V]` `Set[T]`（`@set`） `Option[T]`（`T?`） `Result[T,E]` `Json` `Ref[T]`。

非直觉点：

- **字符串是 UTF-16**：`s[i]` 是码元 `UInt16`，`s.get_char(i)` 是 `Char?`（G15）`[S]`。
- **`Array` 可变、`FixedArray` 定长、`ReadOnlyArray` 只读、`ArrayView` 是切片视图**；函数参数用视图可以零拷贝接收 `Array`/`FixedArray`/`ReadOnlyArray` `[S]`。
- **整数定宽回绕**：`Int32` 加溢出会变成负数（G19）`[S]`；字面量按上下文重载。
- **`Map` 保持插入顺序**，`m[k]` 缺 key 是 panic，`m.get(k)` 返回 `Option` `[S]`。
- **空 Map 字面量 `{}` 有歧义**（`ambiguous_braces`），写 `Map([])`（G26）`[V]`。
- `Json` 的构造器在包外是只读的：用 `Json::number/string/boolean/array/object/null/empty_object` 工厂函数构造，但可以模式匹配 `Json::Number(n, ..)` 等构造器 `[V]`。

## 2. 自定义类型

```moonbit
///|
pub(all) struct Point {
  x : Int
  y : Int
}

///|
pub enum Shape {
  Circle(radius~ : Double)
  Rect(width~ : Double, height~ : Double)
}

///|
pub type PointList = Array[Point]      // 类型别名

///|
struct Meters(Double)                  // tuple struct：单字段包装
```

- **struct**：命名字段；`pub`（只读）vs `pub(all)`（可构造/可改）vs 默认 abstract。
- **enum**：代数数据类型；构造器可带位置参数或 `label~` 标签参数（G7）。
- **tuple struct**：`struct Meters(Double)`，用于单位类型/不透明包装。
- **type alias**：`type A = B`，不产生新类型。
- 结构体字段默认不可变；需要赋值就写 `mut x : Int`（G14，`let mut` 不解决问题）`[V]`。
- 构造：期望类型已知时 `{ x: 1, y: 2 }`；否则 `Point::{ x: 1, y: 2 }`；`Point(...)` 只有在显式定义了同名构造函数时才有效（G25）`[V]`。

## 3. 模式匹配

支持：字面量、构造器、元组、数组（含 `..` rest）、位串、区间、Map、JSON、or-pattern、`as` 绑定、guard。

```moonbit
///|
pub fn classify(value : Json) -> String {
  match value {
    Json::String(s) => "str:\{s}"
    Json::Number(n, ..) if n < 0.0 => "negative"
    Json::Number(_, ..) => "number"
    Json::Array([first, .. _]) => "array starting with \{first}"
    Json::Object(map) if map is { "kind": Json::String(_), .. } => "object with kind"
    _ => "other"
  }
}
```

规则与非直觉点：

- `match` 必须穷尽；缺分支是编译错误（G20）。
- `guard` 语句：`guard expr is Pattern else { ... }`，用于提前返回；`else` 分支必须发散（return/raise/panic）。
- `if x is Pattern { ... }` 是表达式。
- or-pattern 的默认绑定：`A(x) | B(x)` 要求两边绑定相同的名字和类型。
- Map 模式 `{ "k": v, .. }` 匹配存在的键；JSON 模式同理。
- 带标签字段的构造器在模式里也要用 `..` 覆盖剩余字段：`Json::Number(n, ..)`（写 `Json::Number(..)` 会报“requires 1 positional argument”）`[V]`。
- 匹配 `Error` 时必须带 `_` 兜底；`MyError::_ as err` 可收窄到某个 suberror。

## 4. 泛型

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
```

- 类型参数写在函数名之前：`fn[T : Trait] name(...)`（G27；写成 `fn name[T]` 是解析错误）`[V]`。
- trait 约束可以组合：`[T : Eq + Show]`。
- trait object：`x as &Trait`（期望类型已知时可省 `as`）。
- 没有 Java 的 wildcard/raw type；用具体类型或只读视图表达协变。

## 5. 表达式与循环

- 一切都是表达式：`if`/`match`/循环都有值，最后表达式是返回值（不需要 `return`）。
- C 风格循环 → `for i in 0..<n { }` / `0..=n`。
- 函数式 `for`（状态在循环头，`continue` 更新状态，`nobreak` 收尾）适合把递归改成迭代 `[S]`。
- `for ;; { }` 才是死循环写法（G10）。
- 支持 `break`/`continue` 与带标签的 `continue label value` / `break label value` `[S]`。

## 6. derive 与内置 trait

可派生：`Eq`、`Compare`、`Debug`、`Default`、`Hash`、`Arbitrary`、`Shrink`、`FromJson`、`ToJson`。

- `#derive(Debug)` + `debug_inspect` 用于调试；不要为了调试派生 `Show`（G12）。
- `#derive(ToJson)` 的输出是调试/存储格式，不是稳定协议；跨系统 JSON 手写实现。
- `Default` 对 enum 要求恰好一个无参数构造器。
- 派生 `from_json`/`to_json` 的细节见官方 derive 文档（字段重命名等高级参数已标记 unstable）。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 用继承建模 | enum + trait |
| `Case(name : T)` | `Case(name~ : T)` |
| `let mut p` 后改 `p.x` | `struct { mut x }`（G14） |
| `Point(...)` 构造普通 struct | `Point::{ ... }`（G25） |
| `fn max[T]` | `fn[T] max`（G27） |
| `match` 漏分支 | 穷尽或用 `_` |
| `a[i]` 假设安全 | `a.get(i)`（G11） |
| `#derive(Show)` 调试 | `#derive(Debug)`（G12） |
| `{}` 当空 Map | `Map([])`（G26） |
| struct 取名 `Unit`/`Parser` 等高频名 | 避开内建类型名：同包 `struct Unit` 遮蔽内建 void 型 → 级联类型错（改名如 `CodeUnit`） |
| 假设移位计数可超过位宽 | Int32 移位计数静默取模 32（`x >> (56-i*8)` i≥4 错位不报错）：显式守卫循环界 `[V]` |

## 8. 决策清单

- 数据是“一组固定形状之一”吗？→ enum。是“一个记录”吗？→ struct。
- 需要外部构造吗？→ `pub(all)`；只读？→ `pub`；完全隐藏？→ 默认/`priv`。
- 要调试输出吗？→ derive Debug。
- 要相等/哈希吗？→ derive Eq/Hash。
- 要序列化吗？→ derive ToJson/FromJson（协议稳定则手写）。
- 字段要可变吗？→ 在字段声明写 `mut`。
- 要构造**无字段 struct** 的实例（trait stub / 占位）吗？→ `TypeName::{  }` 形（花括号内置空格；实测合法构造形）。`[V]`
