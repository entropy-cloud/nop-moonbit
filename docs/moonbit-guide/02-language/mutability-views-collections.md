# 可变性、视图与集合

MoonBit 的值语义容易让来自 Java/TS 的开发者写错：什么时候需要 `mut`、什么时候发生复制、什么时候是视图。本文只讲这些“会写错”的点。

> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/fundamentals.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`、本仓库 `examples/basics`（`moon test` 通过）。`[V]` 实测、`[S]` 官方文档。

## 1. `mut` 的三层含义

| 场景 | 需要 `mut` 吗 | 说明 |
| --- | --- | --- |
| 重新赋值变量 `x = ...` | 需要 `let mut x` | 变量本身可变 |
| 修改 `Array` 元素 / `push` / `Map[k] = v` | 不需要 | 引用语义，数组内容可变 |
| 修改 struct 字段 `p.x = ...` | **在字段声明处写 `mut x : T`** | `let mut p` 不会让字段可变（E4087 + unused_mut）`[V]` |

```moonbit
///|
struct Counter {
  mut value : Int
}

///|
test "mutability" {
  let c : Counter = { value: 0 }
  c.value = 1                 // OK：字段声明了 mut
  let a : Array[Int] = []
  a.push(1)                   // OK：不需要 mut
  let m : Map[String, Int] = Map([])
  m["k"] = 1                  // OK
  assert_eq(c.value, 1)
}
```

- 原始类型（`Int`、`Bool` 等）要“按引用改”，用 `Ref[T]` `[S]`。
- `let mut` 只影响变量绑定，不影响它指向的对象。

## 2. 视图：零拷贝切片

| 拥有型 | 视图 | 产生方式 |
| --- | --- | --- |
| `String` | `StringView` | `s[:]`、`s[start:end]` |
| `Bytes` | `BytesView` | `b[:]`、`b[start:end]` |
| `Array[T]` / `FixedArray[T]` / `ReadOnlyArray[T]` | `ArrayView[T]` | `a[:]`、`a[start:end]` |

- 函数参数写视图类型，可以直接接收拥有型（隐式转换）；反过来不行，要 `.to_owned()` 物化 `[S]`。
- `to_string()` / `to_bytes()` / `to_array()` 已弃用，用 `to_owned()`（G16）。
- 切片边界：
  - `s[a:b]` 会 clamp，并避免切开代理对；
  - `s.exact_view(start=, end=)` 要求精确合法边界，否则 panic；
  - `s.get_view(start=, end=)` 返回 `Option`。
- String 的偏移是 UTF-16 码元，不是字符数（G15）。

## 3. 集合语义

| 类型 | 可变性 | 备注 |
| --- | --- | --- |
| `Array[T]` | 可变、可增长 | 引用语义；`push`/`pop`/`sort` 等 |
| `FixedArray[T]` | 定长 | JS FFI 边界用它 |
| `ReadOnlyArray[T]` | 只读 | 不复制底层数据 |
| `ArrayView[T]` | 只读切片 | 零拷贝 |
| `Map[K, V]` | 可变 | 保持插入顺序；`m[k]` 缺 key = panic；`m.get(k)` = Option |
| `Set[T]` | 可变 | `@set` 包，需要 import |
| `Bytes` | 不可变 | 字节序列 |
| `String` | 不可变 | UTF-16 |

- 空 `Map` 字面量 `{}` 有歧义：写 `Map([])`（G26）`[V]`。
- Map 模式 `{ "k": v, .. }` 匹配存在的键。
- 数组/Map 是引用：赋给另一个变量不会复制内容。

## 4. 常见陷阱

| 不要 | 要 |
| --- | --- |
| `let mut` 后改 struct 字段 | 字段声明 `mut x : T`（G14） |
| 对 `Bytes` 下标赋值 | `Bytes` 不可变；要改先用 `FixedArray[Byte]` 或构造新值 |
| 用 `String` 拼接大文本 | `StringBuilder` + `<+` |
| 每个函数都收 `String` | 参数用 `StringView`，需要拥有时 `to_owned()` |
| 假设 `Array` 赋值是拷贝 | 它是引用；需要拷贝用 `copy()`/`to_owned()` |
| `s[0] == some_char` | `s.get_char(0) == Some(some_char)`（G15） |
| `Map` 缺 key 用 `m[k]` | `m.get(k)`（G11） |
| 合同面（指纹/canonical 序/哈希输入）依赖平台 `Array::sort` | 包内插入排序 + 显式比较器：平台 sort 是实现行为非语言合同（wasm 轨确定性失效实例在案）`[V]`；先例 nop-stream `sortutil` / nop-jq `sorted_keys`，规则见 `docs/lessons/14-contract-order-faces-no-platform-sort.md` |

## 5. 性能直觉

- 视图避免复制：解析器、字符串处理优先 `StringView`/`ArrayView`。
- `Array.push` 均摊 O(1)；`Array` 是引用，传参不复制。
- `Map` 查找依赖 `Hash + Eq`；自定义 key 记得 `#derive(Hash, Eq)`。
- 大数组用 `FixedArray` 减少指针间接？先 `moon bench` 再定。
- `@json` 解析返回拥有型 `Json`；不需要时不要深层拷贝。

## 6. 证据

- 可运行样例：`examples/basics/basics.mbt`
- 官方文档：`~/ai/moonbit/official/moonbit-docs/next/language/fundamentals.md`
- 规则速查：`docs/architecture/moonbit-dev-guide.md` G14/G15/G16/G26
