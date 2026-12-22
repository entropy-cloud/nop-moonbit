# FFI 与多后端

> 何时读我：调用 C/JS 宿主能力、导出 MoonBit 函数给外部、写 native stub、处理 `externref`/`FixedArray`、或某个后端行为不一致时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/ffi.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-c-binding/SKILL.md`、本仓库 `examples/c_ffi`、`examples/js_interop`（均 `moon test` 通过）。`[V]` 实测、`[S]` 官方文档、`[U]` 未验证。

## 1. 四个后端

| 后端 | 典型用途 | 特点 |
| --- | --- | --- |
| `wasm` | 浏览器/嵌入式 wasm | 1.0 wasm，线性内存，宿主 import |
| `wasm-gc` | 现代 wasm、组件模型 | GC 提案，结构类型更直接 |
| `js` | Node/浏览器 | JS 值，性能取决于引擎 |
| `native` | CLI、服务端、嵌入 | 生成 C 再编译，可链接 C 库 |

- 默认后端来自 `moon.mod` 的 `preferred_target`（本仓库 `wasm`）。
- 单个包可以限定后端：`supported_targets = "native"`。
- 后端能力不同：async、panic 测试、C stub、文件/网络 API 都可能只在部分后端可用 → 永远用 `moon test --target all` 验证（G18）。

## 2. 外部类型与函数

```moonbit
///|
#external
pub type JsObject          // 两行！单行是解析错误（G28）

///|
extern "js" fn js_object() -> JsObject =
  #|() => ({})

///|
extern "C" fn nop_add_one(x : Int) -> Int = "nop_add_one"
```

- `#external type T` 的表示：wasm/wasm-gc = `externref`，js = JS 值，C = `void*`。
- `extern "C" fn f(...) = "symbol"`：绑定 C 符号。
- `extern "js" fn f(...) = #|(x) => ...`：内联 JS lambda，或 `= "Math" "cos"` 形式。
- `extern "wasm" fn f(...) = #|(func ...)|`：内联 wasm。
- 常量 enum 可以指定整数表示（`enum Flags { A = 1; B = 2 }`），适合 C flags。

## 3. C FFI（native-stub）

本仓库 `examples/c_ffi` 的最小可运行例子：

```moonbit
// moon.pkg
pkgtype(kind: "library")
supported_targets = "native"

options(
  "native-stub": ["stub.c"],
)
```

```c
// stub.c
#include <moonbit.h>

int32_t nop_add_one(int32_t x) { return x + 1; }
```

```moonbit
///|
extern "C" fn nop_add_one(x : Int) -> Int = "nop_add_one"

///|
test "C stub is linked and callable" {
  assert_eq(nop_add_one(41), 42)
}
```

- `native-stub` 里的 C 文件必须与 `moon.pkg` 同目录（工具链不递归子目录）。
- 动态库链接：`options("link": { "native": { "cc-link-flags": "-lmylib" } })`。
- 头文件在 `$MOON_HOME/include/moonbit.h`，包含基础类型与 GC 辅助函数。
- 类型映射（C 绑定指南 `[S]`）：

| C | MoonBit | 注意 |
| --- | --- | --- |
| `int32_t` | `Int32` | |
| `int64_t` | `Int64` | |
| `double` | `Double` | |
| `bool` | `Bool` | ABI 是 `int32_t`，不是 C99 `_Bool` |
| `uint8_t*` / `char*` | `Bytes` | 必要时 `#borrow` |
| `void*`（不透明） | `#external type Handle` 或 `type Handle` | 生命周期/终结器 |
| 输出参数 `int*` | `Ref[Int32]` | |

- 所有权注解 `#borrow` / `#owned`、回调 trampoline、finalizer：见 `~/ai/moonbit/official/moonbit-agent-guide/moonbit-c-binding/references/`。

## 4. JS FFI

本仓库 `examples/js_interop`：

```moonbit
// moon.pkg
supported_targets = "js"

///|
extern "js" fn js_identity(x : Int) -> Int =
  #|(x) => x

///|
extern "js" fn js_array_length(a : FixedArray[Int]) -> Int =
  #|(a) => a.length
```

- **边界用 `FixedArray[T]`**，不要假设可变的 `Array[T]` 在 JS 侧的表示稳定（G18）。
- Promise/异步：用 async FFI 形式（见 async 文档）。
- JS 值用 `#external type` 表示。

## 5. 导出给外部

```moonbit
// moon.pkg
pkgtype(kind: "foreign_library")

///|
#export_name("add")
pub fn add_one(value : Int32) -> Int32 {
  value + 1
}
```

- native 后端产出静态库（`.a`/`.lib`），**不是** `.so`/`.dll`。
- 宿主在调用导出函数前必须先调用 `moonbit_init()` 初始化运行时与顶层值。
- 宿主编译：`cc -I "$MOON_HOME/include" host.c path/to/lib.a -lm -o host`。
- `#export_name` 不能用于泛型函数、带可选参数的函数、方法、无函数体的声明。
- `foreign_library` 在本仓库没有样例验证 `[U]`。

## 6. 多后端包的组织

`~/ai/moonbit/official/moonbit-tree-sitter/src/` 是真实范式：

- `input.native.mbt` / `input.js.mbt`：按后端分文件。
- `tree.native.mbt` / `range.js.mbt`：同一 API 两套实现。

也可以：
- 整个包 `supported_targets = "native"`（本仓库 c_ffi）。
- 用 `#cfg(target="native")` 在单文件内裁剪。
- 在 `moon.pkg` 里用 `"targets": { "file.mbt": ["native"] }` 按文件限定。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| `#external type X` 一行 | `#external` 换行 `type X`（G28） |
| JS 边界传 `Array[T]` | `FixedArray[T]`（G18） |
| 只测默认后端 | `moon test --target all` |
| C 文件放子目录 | 与 `moon.pkg` 同目录 |
| 假设 `foreign_library` 产出 `.so` | native 产出静态库 `.a`，需 `moonbit_init()` |
| 忘记 `supported_targets` | 只用某后端就声明 |
| `bool` 直接对接 C `bool` | 用 `Bool`（ABI int32）或 C stub 转换 |

## 8. 决策清单

- 只是读文件/网络/时间？→ 先查 core/async 的宿主 API，别急着自己写 FFI。
- 要调用现成 C 库？→ `native-stub` + `cc-link-flags`，类型按上表映射。
- 要调用浏览器/Node API？→ `extern "js"`，边界用 `FixedArray`/`#external type`。
- 要被外部宿主调用？→ `foreign_library` + `#export_name` + 宿主 `moonbit_init()`。
- 两个后端都要？→ 分文件（`*.native.mbt` / `*.js.mbt`）或 `#cfg`，并 `--target all`。
