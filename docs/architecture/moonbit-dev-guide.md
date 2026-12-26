# MoonBit 开发指南（AI 版）

> 面向已经会写 ML 系语言（Rust/OCaml/F#/Haskell）的 AI 编码代理。
> 这里**不教语法**：能直接写对的部分从简，只写“会写错、必须知道、错了很难查”的内容。
> 版本基线：`moon 0.1.20261207` / `moonc v1.0.0-rc2`（2026-12-21，`moon version --all`）。
> 证据与出处：`docs/references/moonbit-research.md`；规则编号 `G1`–`G30` 在文末汇总，并被
> `docs/references/moonbit-guide-verification.md` 引用。
> 文中 `~/ai/moonbit/...` 路径是本机语料出处，cold-start 环境没有该语料时以官方文档 `https://docs.moonbitlang.com` 为准。

## 0. 60 秒决策树

- 开始任务：找到 `moon.mod` 所在目录 → 读相关 `moon.pkg` → 需要新依赖？`moon add <pkg>` → 在已有包里写代码。
- 不熟悉某个 API：`moon ide doc "<类型或函数名>"`（比 grep 准，能查标准库和依赖）。
- 写完一段：`moon check --deny-warn` → `moon test` → `moon fmt` → `moon info`（看 `.mbti` diff）。
- 编译报错：`moon explain --diagnostic <编号或名字>`；定位符号用 `moon ide peek-def` / `hover` / `find-references`。
- 只在某一后端失败：`moon test --target <wasm|wasm-gc|js|native>` 缩小范围。
- 要自动化多步操作：写 `.mbtx` 脚本用 `moonx` 跑，不要堆 shell。

## 1. 项目与包布局

MoonBit 的组织单位是 **module → package → file**：

- **module**：有 `moon.mod` 的目录，通常对应一个仓库。`name = "user/project"`。
- **package**：有 `moon.pkg` 的目录，是**编译单元**（类似 Go package）。包名 = module 名 + 相对路径；默认别名 = 路径最后一段。
- **file**：`.mbt` 文件只是包内的一段源码。**文件名不构成命名空间**，同一包内任意文件可互相引用，声明可以在文件间自由移动。

推荐布局（本仓库实际使用）：

```
nop-moonbit/
├── moon.mod                    # module 元数据（name/version/preferred_target/import）
├── moon.pkg                    # 根包（如果根目录有 .mbt）
├── src/lib/                    # library 包：moon.pkg + *.mbt + *_test.mbt + *_wbtest.mbt
├── cmd/main/                   # executable 包：moon.pkg 里 pkgtype(kind: "executable")
├── examples/<topic>/           # 可运行样例（也是包）
└── docs/                       # AGE 工作流、研究记录、本指南
```

规则：

- **G1**：按“包”组织代码，不要按文件名想象模块；也不要假设 `foo.mbt` 里的类型叫 `foo.Type`。
- **G2**：新建目录若想成为包，必须放 `moon.pkg`；没有 `moon.pkg` 的子目录不属于任何包。
- **G30 跨包引用**：在 `moon.pkg` 写 `import { "<module 名>/<包路径>", }`，代码里用 `@<默认别名>.<符号>`；默认别名 = 包路径最后一段，可用 `@alias` 覆盖（实例：`cmd/main/moon.pkg` 引用 `entropy-cloud/nop-moonbit/src/lib`）。
- 内部实现放 `internal/<name>/`：只有父包及其子目录能 import。
- 可执行包写 `pkgtype(kind: "executable")`；默认是 library。
- 只支持部分后端时写 `supported_targets = "native"` 之类的表达式。
- 测试专用依赖写在 `moon.pkg` 的 `import { ... } for "test"`（黑盒）或 `for "wbtest"`（白盒）。

详细文档：`~/ai/moonbit/official/moonbit-docs/next/language/packages.md`。

## 2. 工具链工作流

安装（官方）：

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash
export PATH="$HOME/.moon/bin:$PATH"       # 本机安装到 ~/.moon
moon version --all
```

常用命令（标 ✅ 的已在本仓库实跑，输出见 `docs/input/project-scan.md`；其余来自 `moon help`，未逐个执行）：

| 场景 | 命令 |
| --- | --- |
| 新建项目 | `moon new my_project` |
| 类型检查 | `moon check --deny-warn`（会生成 `pkg.generated.mbti`） |
| 全后端检查 | `moon check --deny-warn --target all`（本仓库 exit 0：不支持的后端由包级 `supported_targets` 声明裁剪） |
| 构建 | `moon build`（产物在 `_build/<target>/<mode>/`） |
| 运行 | `moon run cmd/main`；`moon run -` 从 stdin；`moon run -e 'fn main { println("hi") }'` |
| 测试 | `moon test`；`moon test --target all`；`moon test --update`；`moon test -v`；`moon test <dir> --filter 'glob'` |
| 格式化 | `moon fmt`；只检查不改写用 `moon fmt --check` |
| 生成接口 | `moon info`（输出 `pkg.generated.mbti`） |
| 覆盖率 | `moon coverage analyze` |
| 基准 | `moon bench` |
| 依赖 | `moon add <pkg>[@version]`、`moon remove <pkg>`、`moon update`、`moon tree`、`moon search <kw>`、`moon view <module>`、`moon fetch <module>` |
| 发布 | `moon login` / `moon register` / `moon publish` / `moon package` |
| 诊断解释 | `moon explain --diagnostic <id|name>`、`moon explain --attribute <attr>` |

语义级导航（优先于 grep）：

```bash
moon ide doc "String::*rev*"          # API 发现，支持包/类型/方法/通配
moon ide outline .                    # 包内符号清单
moon ide peek-def Parser::read_u32    # 跳到定义
moon ide find-references Symbol      # 所有引用
moon ide hover sym --loc file.mbt:14:7
moon ide rename old new --loc file.mbt:2   # 默认只预览，--apply 才改
moon ide analyze [path]              # 公共 API 使用分析
```

脚本模式：`.mbtx` 文件（`fn main` + 顶部 `----` 之间的 import 块）用 `moonx script.mbtx` 直接运行，适合做多步自动化；进程调用用 `@process.Cmd`，不要拼 shell 字符串。详见
`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`。

## 3. 语言事实（只列反直觉的）

- **块状源码**：顶层条目用 `///|` 分隔；块内空行被忽略，想保留空行就在空行后写一行注释。
- **表达式导向**：`if` / `match` / 循环都有值，最后一个表达式就是返回值；不要习惯性写 `return`。
- **G14 可变性**：`let mut` 只用于“重新赋值变量”。修改 `Array` 元素、`array.push`、`map[k] = v` 不需要 `mut`；但**结构体字段默认不可变**，必须在字段声明处写 `mut`（`struct Q { mut x : Int }`），`let mut q` 不会让字段可变（会报 E4087 + unused_mut）。
- **G13 命名**：值/函数 `lower_snake`，类型/枚举构造器 `UpperCamel`；大写开头的变量/函数是编译错误。
- **可见性**：函数默认私有；类型默认 abstract（只露名字），`pub` = 只读（可读不可构造），`pub(all)` = 完全公开，`priv` = 完全隐藏。`pub` 类型不能暴露私有类型。
- **G5 方法**：`fn Type::name(self : Type, ...)` 才是方法；`fn name(self : Type)` 只是普通函数。方法只能在类型所在包定义（本地私有方法除外）。
- **G6 trait 的 dot 语法要显式挂接**：`impl Trait for Type with m(...) {...}` 只是实现；要 `x.m()` 还得 `extend Type with Trait::{m}`（`pub extend` 才对其他包可见）。否则报 E4015。`#derive(...)` 派生的 impl 同样需要 `extend` 才能点语法调用（实现 ≠ 挂接，PB5a `[V]`）。
- **G7 标签字段**：构造器/结构体里写 `name~ : Type`（调用/匹配 `name=value`），不是 `name : Type`。可选参数：`x~ : T`（必填标签）、`x~ : T = d`（默认值）、`x? : T`（可省略 → `T?`）。不要写 `x? : T?`（双重 Option）。枚举/错误构造器的位置参数只写类型（`Case(label~ : T, T)`），写成 `Case(label~ : T, name : T)` 是解析错误；匹配位置参数时直接绑名字（`Case(label~, value)`）。
- **G8 错误自动传播**：`raise` 函数里调用会抛错的函数，直接调用即可；不要加 `try` 标记（那是别的语言的习惯）。
- **G9 `try!` 是 abort**：它把错误变成 panic，不是传播；只有“确定不可能失败”时才用。
- **G15 String 是 UTF-16**：`s[i]` 是码元 `UInt16`，`s.get_char(i)` 是 `Char?`；按字符遍历用 `for c in s`。字节序列用 `Bytes`，UTF-8 编解码用 `@utf8.encode/decode`。已实测：`"ab😀".length() == 4`、`get_char(2) == Some('😀')`（代理对高位）、`get_char(3) == None`（低位）。
- **G16 视图零拷贝**：`StringView` / `BytesView` / `ArrayView[T]` 由 `s[...]`、`a[...]` 得到；物化用 `.to_owned()`（`to_string` / `to_bytes` / `to_array` 已弃用）。切片越界会 clamp；要严格边界用 `exact_view`，要 Option 用 `get_view`。
- **G19 整数定宽且回绕**：`Byte/Int16/Int32/UInt16/UInt32/Int64/UInt64`（`Int`/`UInt` 是 RC2 别名）。字面量按上下文重载。溢出不会报错，需要更大范围就换更宽类型或 BigInt。
- **G10 不支持 `++`/`--`**：写 `i += 1`。死循环写 `for ;; { ... }`，不要 `for { ... }`。
- **`for a, b in xs` 双变量迭代**：第一个变量是**下标**（index），第二个才是元素（与「第一个是元素」的直觉相反）`[V]`。
- **G11 索引会 panic**：`a[i]` 越界直接 abort；安全访问用 `a.get(i)` 得 `Option`。Map 同理：`m[k]` 缺 key 是 panic，不是 raise。
- **G26 空 Map 字面量的歧义边界**：带注解的 `let m : Map[K, V] = {}` 触发 `ambiguous_braces`（`--deny-warn` 下失败）；空 Map 写 `Map([])`，空 struct 写 `Type::{}`，空 JSON 对象写 `Json::empty_object()`。边界：**期望类型已知的实参位置**空 `{}` 合法（如 `read_port_or({}, 3000)`，见 `examples/errors/errors.mbt`）`[V]`。
- **G17 async 没有 `await`**：调用 async 函数直接写；`async fn` 默认可 raise，不要加 `raise`，只在绝不抛错时加 `noraise`。已用 `async test` 验证（`examples/concurrency`）；注意 async 测试在 wasm-gc 后端目前是 unsupported，不是失败。
- **G20 match 必须穷尽**：`match` 可以用 `guard`、区间、数组/位串/Map/Json 模式、`is` 表达式；不可达分支用 `_` 或 `guard ... else`。
- **G12 调试输出**：派生 `Debug` 用 `debug_inspect`；`Show` 是给人看的显示格式，不要为了调试派生。

## 4. Trait、泛型与 derive

```moonbit
///|
pub trait Shape {
  area(Self) -> Double
}

///|
pub(all) struct Circle {
  radius : Double
}

///|
impl Shape for Circle with area(self) { 3.141592653589793 * self.radius * self.radius }

///|
pub extend Circle with Shape::{area}     // 没有这行，c.area() 不可用
```

- 泛型约束（G27）：类型参数在函数名之前：`fn[T : Compare] max_of(a : T, b : T) -> T`；写成 `fn max_of[T]` 是解析错误。
- trait object：`let shapes : Array[&Shape] = [c as &Shape]`（期望类型已知时可省略 `as`）。
- 超 trait：`trait A : B`；在泛型体里调用来自超 trait 的方法要用限定调用 `B::method(x)`，不要 dot。
- 内置 trait：`Eq`、`Compare`、`Hash`、`Show`、`Default`、`ToJson` / `FromJson`。
- 可 derive：`Eq`、`Compare`、`Debug`、`Default`、`Hash`、`Arbitrary`、`Shrink`、`FromJson`、`ToJson`。派生要求所有字段都实现了该 trait。
- 空 trait（G29）：官方文档声称会自动实现，但 RC2 实测不会（`Type S does not implement trait Empty`，E4018）；需要时显式写 `impl Empty for S`，也不要依赖它做约束。

## 5. 错误处理

MoonBit 用 **checked errors**（不是异常）：

```moonbit
///|
pub suberror ConfigError {
  MissingKey(key~ : String)
  InvalidValue(key~ : String, String)
}

///|
pub fn read_port(map : Map[String, String]) -> Int32 raise ConfigError {
  let raw = match map.get("port") {
    Some(raw) => raw
    None => raise ConfigError::MissingKey(key="port")
  }
  @string.parse_int(raw) catch {
    _ => raise ConfigError::InvalidValue(key="port", raw)
  }
}
```

注意：`map["port"]` 缺 key 是 **panic** 而不是 raise，必须用 `get`；`@string.parse_int` 需要在 `moon.pkg` 导入 `moonbitlang/core/string`。

- 传播：在声明了 `raise` 的函数里直接调用即可（G8）。
- 处理：`expr catch { ... }` 或 `try { ... } catch { ... } noraise { ... }`；`catch` 匹配不到时不会自动吞掉。
- `try!`：失败即 abort（G9）。
- `noraise`：声明“不抛错”；在 `noraise` 函数里必须处理掉所有错误。
- 错误多态：高阶函数参数可能抛错时用 `raise?`。
- 不要写 `function_name!(...)` 或 `function_name(...)?`（旧语法，已废弃）。
- 预期失败的测试配方：

```moonbit
///|
test "invalid port is reported" {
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

## 6. 测试策略

| 类型 | 位置 | 作用域 |
| --- | --- | --- |
| 内联测试 | 任意 `.mbt` 的 `test "name" { ... }` | 包内（白盒） |
| 白盒测试文件 | `*_wbtest.mbt` | 包内，可访问 private |
| 黑盒测试文件 | `*_test.mbt` | 只能访问 public，必须 `@alias.` 限定（G3） |
| 文档测试 | docstring / `README.mbt.md` 里的 `mbt check` 代码块 | 随 `moon check` / `moon test` 执行 |
| 属性测试 | `test` 块内用 core 自带 `quickcheck` | 类型需 `Arbitrary + Shrink + Debug` |
| 异步测试 | `async test "name" { ... }` | 包需在 `for "test"`（黑盒）或 `for "wbtest"`（白盒）中导入 `moonbitlang/core/async` |

- `.mbti` 被 gitignore 时，`moon info` 前后的接口变化用工作树文件对比（或临时保存基线），不依赖 `git diff`。
- 快照：`inspect`（Show）、`debug_inspect`（Debug）、`json_inspect`（ToJson）；省略 `content=` 后跑 `moon test --update` 自动填充。更新后要 review diff。
- **G23** `import { ... } for "test"` 必须写在 import 块的 `}` 之后，且只对 `_test.mbt` 生效；内联 `test` 块属于包自身，需要普通 import。`for "wbtest"` 只对 `_wbtest.mbt` 生效。
- 属性测试的 `@quickcheck.check` 接收单参数属性 `(A) -> Bool`；多参数用元组或结构体。
- 规范性代码片段必须先经编译验证再入指南（`docs/lessons/01-verify-normative-claims-with-the-compiler.md`）；交付验收先于 roadmap 勾选（`docs/lessons/02-accept-before-roadmap-tick.md`）。
- 测试的工作目录是 module 根目录，相对路径从根目录解析。
- `test "panic ..."` 前缀表示期望 panic。
- 覆盖率：`moon coverage analyze`。

## 7. 后端与 FFI

- 四个后端：`wasm`、`wasm-gc`、`js`、`native`（本仓库 `moon test --target all` 在 `NOP_PG_LIVE_TESTS` 未设置时 exit 0——12 个真库测试在此默认门下直接跳过、不建连接；置 `NOP_PG_LIVE_TESTS=1` 并按 `docs/context/project-context.md` 的 PostgreSQL 前置条件运行时才执行；另 wasm-gc 有 1 个 async 测试 unsupported、native 有 2 个 panic 测试 unsupported —— exit 0 不等于全部执行）。
- 默认后端由 `moon.mod` 的 `preferred_target` 决定（本仓库是 `wasm`）；包级可用 `supported_targets` 限定。
- **G18 跨后端代码必须用 `--target all` 验证**；宿主 I/O API 可能只在部分后端可用，先 `moon ide doc "@async"` 查。JS FFI 边界用 `FixedArray[T]`，不要假设可变的 `Array[T]` 在 JS 侧的表示稳定（`FixedArray` 已在 `examples/js_interop` 验证；`Array` 表示不稳定是官方文档结论）。
- 外部类型（G28）：`#external` 单独一行，下一行才是 `type ExternalRef`（写在一行是解析错误）；表示形式 wasm: externref、js: JS value、C: `void*`。
- C 函数：`extern "C" fn put_char(ch : UInt32) -> Unit = "put_char"`；动态库链接在 `moon.pkg` 写 `options("link": { "native": { "cc-link-flags": "-l..." } })`；C stub 文件用 `options("native-stub": [...])`。C FFI / `native-stub` 已由 `examples/c_ffi`（native）验证；`foreign_library` 仍 `[U]`（见验证记录）。
- JS 函数：`extern "js" fn cos(d : Double) -> Double = #|(d) => Math.cos(d)`。
- 被外部宿主消费的包用 `pkgtype(kind: "foreign_library")` `[U]`（未验证）。
- 更多：`~/ai/moonbit/official/moonbit-docs/next/language/ffi.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-c-binding/SKILL.md`。

## 8. 依赖与发布

- 依赖写进 `moon.mod` 的 `import { "owner/pkg@version", }`，用 `moon add` / `moon remove` 维护，不要手抄版本号（G21；实例 `examples/registry`：嵌套 module + `moon add moonbitlang/x@0.5.10`）。
- `moon update` 刷新注册表；`moon tree` 看解析结果；`moon search` / `moon view` 查包。
- `moon fetch <owner/module>` 把只读源码下载到 `.repos/`（记得 gitignore）。
- 发布：`moon login` → `moon register`（首次）→ `moon package` / `moon publish`（本仓库未执行过，标 `[U]`）。

## 9. 规则总表（AI 常见错误）

| ID | 不要 | 要 | 原因 |
| --- | --- | --- | --- |
| G1 | 想象 `foo.mbt` 是模块 `Foo` | 按包组织；文件只是包内片段 | 文件名不构成命名空间 |
| G2 | 新目录直接放 `.mbt` | 先放 `moon.pkg` | 没有 `moon.pkg` 的目录不是包 |
| G3 | 黑盒测试里直接写 `foo()` | `@pkg.foo()` | `test_unqualified_package` 警告，`--deny-warn` 失败 |
| G4 | 白盒测试里也加 `@pkg.` | `_wbtest.mbt` 用包内作用域 | 白盒测试就在包内 |
| G5 | `fn area(self : Circle)` 后写 `c.area()` | `fn Circle::area(self : Circle)` | 只有 `Type::` 才是方法 |
| G6 | `impl T for X with m()`（或 `#derive` 派生 impl）后写 `x.m()` | 再加 `extend X with T::{m}` | 实现（含派生）≠ 挂接，否则 E4015 |
| G7 | `Case(name : String)` | `Case(name~ : String)` | 标签字段语法；匹配时 `name=value` |
| G8 | 每个调用都加 `try` | 直接调用，函数签名声明 `raise` | 自动传播 |
| G9 | 用 `try!` 传播错误 | `try!` 只在确实要 abort 时用 | 它转成 panic |
| G10 | `i++` / `for { }` | `i += 1` / `for ;; { }` | 语言不支持 `++`；`for {}` 不是死循环写法 |
| G11 | `a[i]` 后假设安全 | `a.get(i)` 或先检查 `i < a.length()` | 越界 panic |
| G12 | `#derive(Show)` + `inspect` 调试 | `#derive(Debug)` + `debug_inspect` | Show 是展示格式，不是调试格式 |
| G13 | `let Foo = ...` / `fn Bar()` | 值/函数小写，类型/构造器大写 | 大写开头是编译错误 |
| G14 | 改数组元素前 `let mut a` | 只有重新赋值变量才 `mut` | GC + 引用语义 |
| G15 | `s[0] == 'a'`（变量） | `s.get_char(0) == Some('a')` 或字面量比较 | `s[i]` 是 `UInt16` 码元 |
| G16 | `v.to_string()` 物化视图 | `v.to_owned()` | 旧方法已弃用 |
| G17 | `async { await f() }` | 直接 `f()`；`async fn` 默认可 raise | 没有 `await` 关键字 |
| G18 | 只测默认后端 | `moon test --target all` | 后端能力不同；JS 边界用 FixedArray |
| G19 | 假设整数无限精度 | 选合适宽度或 BigInt，并测边界 | 定宽回绕 |
| G20 | match 少分支 / 用 `if` 链 | 穷尽 match + `guard` / `is` | 编译器强制穷尽，模式更安全 |
| G21 | 手写依赖版本号 | `moon add owner/pkg@ver` | 版本解析交给工具链 |
| G22 | 改完直接提交 | `moon fmt` + `moon info` + review `.mbti` | 格式化与公共接口信号 |
| G23 | `import { "x" for "test" }` | `import { "x", } for "test"` | `for` 修饰整个 import 块，写在 `}` 之后 |
| G24 | `fn(x) => x` | `(x) => x` 或 `fn(x) { x }` | 两种 lambda 语法不能混用 |
| G25 | 用 `Point(...)` 构造普通 struct | `Point::{ ... }` 或期望类型下的 `{ ... }` | `T(...)` 只调用显式定义的构造函数 |
| G26 | `let m : Map[K, V] = {}` | `Map([])` | 空花括号有歧义（ambiguous_braces）；期望类型已知的实参位置 `{}` 合法 |
| G27 | `fn max_of[T : Compare] (a, b)` | `fn[T : Compare] max_of(...)` | 类型参数在函数名之前 |
| G28 | `#external type X`（一行） | `#external` 换行 `type X` | 单行是解析错误 |
| G29 | 假设空 trait 会自动实现 | 显式 `impl Empty for S` | RC2 实测报 E4018 |
| G30 | 用文件名引用别的包 | `"<module>/<包路径>"` + `@别名.` | 包名由 module + 相对路径决定 |

## 10. 调试流程

1. 编译错误：读错误码 → `moon explain --diagnostic <码>` → `moon ide peek-def <符号>` 确认定义。
2. 类型不符：`moon ide hover <符号> --loc <file:line:col>` 看推断类型；必要时加显式类型注解缩小范围。
3. 运行期 panic：先定位是索引越界、`unwrap` 还是 `try!`；改成 `get()` / `match` / `catch`。
4. 测试失败：`moon test -v` 看用例名 → 最小复现 → 修复后 `moon test`；快照失败先看 diff 再 `--update`。
5. 只在某后端失败：`moon test --target js|native|wasm|wasm-gc`，再查该后端的 FFI/宿主限制。
6. 公共 API 意外变化：`moon info` 后看 `pkg.generated.mbti` 的 diff，确认是否本意。

## 11. 交付前检查清单

- [ ] `moon check --deny-warn` 通过
- [ ] `moon test --target all` 通过（默认门 off：真库测试跳过；如设 `NOP_PG_LIVE_TESTS=1` 需 PostgreSQL 前置，或说明只跑了哪些后端）
- [ ] `moon fmt --check` 通过
- [ ] `moon info` 后 `.mbti` diff 已审
- [ ] 公共 API 变更有对应文档/测试
- [ ] 没有 `...` TODO 占位、没有未处理的 `raise`
- [ ] 相关文档（`docs/`）已更新，没有占位符
