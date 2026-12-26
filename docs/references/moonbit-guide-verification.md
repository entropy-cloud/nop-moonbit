# MoonBit 指南验证记录

> 对应 `docs/architecture/moonbit-dev-guide.md` 的规则编号 G1–G30。每条规则给出样例或证据；无法在本地验证的明确标注。
> 验证环境：`moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d`，MoonBit 核心库随工具链分发。
> 真库测试门控：`examples/web/pg_crud`（9）与 `examples/web/graphql_exec`（3）的 12 个真 PostgreSQL 测试仅在 `NOP_PG_LIVE_TESTS=1` 时执行（前置条件见 `docs/context/project-context.md`）；门 off 时它们在建立任何连接前返回，默认 `moon test --target all` 因此 exit 0。
> 本文件的计数是本仓库实测值；其他文档若复制这些数字，必须与本文件一致（不一致时以本文件为准）。计数表为**带日期的历史快照**：现行口径以表头日期的实跑为准；引用方必须随数字标注快照日期。

## 验证命令与结果（2026-12-26，本仓库实跑；`NOP_PG_LIVE_TESTS` 未设置）

```bash
export PATH="$HOME/.moon/bin:$PATH"
moon check --deny-warn     # exit 0
moon test --target wasm    # exit 0（195 passed）
moon test --target native  # exit 0（198 passed, 2 unsupported）
moon run examples/packages/app   # 输出 42
```

`moon test --target all` 的计数（门 off，2026-12-26 实测；wasm-gc/js 两行为 scoped 实测——`cmd/main` 不含测试，剔除后计数与整仓运行一致；仅后端不支持的包按 `supported_targets` 正常裁剪）：

| 后端 | 结果 |
| --- | --- |
| wasm | 195 passed, 0 failed |
| wasm-gc | 172 passed, 0 failed, 1 unsupported（`async test` 在 wasm-gc 后端被标记 unsupported） |
| js | 175 passed, 0 failed（含只在 js 后端构建的 `examples/js_interop` 的用例） |
| native | 198 passed, 0 failed, 2 unsupported（两个 `test "panic ..."` 用例在 native 后端被标记 unsupported；`examples/c_ffi` 只在 native 构建） |

其中含 12 个门控 no-op 的真库测试（pg_crud 9 + graphql_exec 3 live，门 off 时立即返回）；置 `NOP_PG_LIVE_TESTS=1` 并满足 `docs/context/project-context.md` 的 PostgreSQL 前置条件后才真连库。

**快照口径**：上表为 2026-12-26 迁移前快照。2026-12-26 porting_verify 20 包（157 个内联测试）入库后整仓计数上移，上表数字不再反映当前树；现行口径以重跑时点的实跑为准（引用方带日期）。

计数权威：本文件（规则→证据映射与验证命令结果的唯一权威）。`docs/input/project-scan.md` 只作输入侧扫描记录，不作为测试计数 owner。

`moon test --target all` 的 exit code 是 0，但 **exit 0 不等于全部执行**：必须同时看 passed/unsupported 计数。

## 规则 → 样例映射

| 规则 | 断言 | 样例/证据 | 结果 |
| --- | --- | --- | --- |
| G1 | 文件不是命名空间，包内声明可跨文件引用 | `examples/packages/lib`（`math.mbt` + 两个测试文件） | 通过 |
| G2 | 目录必须有 `moon.pkg` 才是包 | 所有样例目录都有 `moon.pkg` | 通过（结构） |
| G3 | 黑盒测试必须 `@pkg.` 限定 | `examples/packages/lib/math_test.mbt`；未限定时实测出现 `test_unqualified_package` 警告 | 通过 |
| G4 | 白盒测试用包内作用域 | `examples/packages/lib/math_wbtest.mbt` 调用私有 `clamp_low` | 通过 |
| G5 | 方法必须 `Type::` 定义 | `examples/testing` 的 `Point::manhattan` | 通过 |
| G6 | `impl` 之后需要 `extend` 才能 dot 调用 | `examples/traits` 的 `pub extend Circle with Shape::{area}` | 通过 |
| G7 | 标签字段 `label~ : T`；位置参数只写类型 | `examples/errors` 的 `ConfigError`；写成 `InvalidValue(key~ : String, value : String)` 被编译器拒绝（parse error） | 通过 + 反例 |
| G8 | `raise` 函数内直接调用即传播 | `examples/errors` 的 `read_port` 测试 | 通过 |
| G9 | `try!` 是 abort 不是传播 | `examples/errors` 的 `test "panic try! aborts instead of propagating"`（native 上 unsupported） | 通过（wasm/js） |
| G10 | 无 `++`/`--`；死循环 `for ;; {}` | `examples/basics` 的 `test "the infinite loop form is for ;; {}"` | 通过 |
| G11 | 索引越界 panic；Map 缺 key 也是 panic | `examples/basics` 的 `test "panic array index out of bounds"`（native unsupported）；Map 缺 key 的运行期 panic 由独立审计探针确认 | 通过（wasm/js） |
| G12 | 调试派生 `Debug` + `debug_inspect` | `examples/testing` 的快照测试 | 通过 |
| G13 | 值/函数小写，类型大写 | 无法用通过样例证明（是编译错误） | 反例（编译器） |
| G14 | 数组/Map 元素修改不需要 `let mut`；结构体字段必须声明 `mut` | `examples/basics` 的 `test "mutation through references does not need mut"` 与 `test "struct fields need mut at the field declaration"` | 通过 |
| G15 | String 是 UTF-16 | `examples/basics` 的第一个测试（长度 4、码元、代理对行为） | 通过 |
| G16 | 视图零拷贝 + `to_owned()` | `examples/basics` 的 `StringView`/`ArrayView` 测试 | 通过 |
| G17 | async 没有 `await` | `examples/concurrency` 的 `async test`（`@asy.sleep(1)` 直接调用） | 通过（wasm/js/native；wasm-gc unsupported） |
| G18 | 跨后端 `--target all`；exit 0 ≠ 全执行 | `moon test --target all` 四后端计数（见上表） | 通过 |
| G19 | 整数定宽回绕 | `examples/basics` 的 `test "integers are fixed width and wrap on overflow"` | 通过 |
| G20 | match 穷尽 + guard | `examples/basics` 的 `test "match with guard and default arm"` | 通过 |
| G21 | 依赖用 `moon add` | `examples/registry`：`moon add moonbitlang/x@0.5.10` 后 `moon test` 1 passed | 通过（嵌套 module） |
| G22 | `moon fmt` + `moon info` + 审 `.mbti` | 本仓库命令实跑（`.mbti` 已 gitignore，见下） | 通过 |
| G23 | `for "test"` 写在 import 块之后 | `examples/concurrency/moon.pkg`；`examples/packages/lib/moon.pkg` 的 `for "wbtest"` | 通过 |
| G24 | lambda 不能混用 `fn(x) =>` | `examples/testing/testing_test.mbt` 的 `(p : Point) => ...`；`fn(a : Point) => ...` 实测 parse error | 通过 + 反例 |
| G25 | 构造 struct：`Point::{ ... }` 或期望类型下的 `{ ... }` | `examples/testing` 的 `Point::{ x: 1, y: 2 }`；`Point({...})` 本仓库实测报 unbound identifier（诊断信息随上下文可能不同，审计探针曾在另一上下文报 [4199]） | 通过 + 反例 |
| G26 | 空 Map 字面量 `{}` 有歧义 | `examples/basics` 用 `Map([])`；`{}` 实测触发 `ambiguous_braces` 警告 | 通过 + 反例 |
| G27 | 泛型函数 `fn[T] name` | `examples/traits` 的 `pub fn[T : Shape] total_area(...)` | 通过 |
| G28 | `#external` 与 `type` 分两行 | `examples/js_interop` 的 `#external` + `pub type JsObject`（仅 js 后端） | 通过 |
| G29 | 空 trait 不保证自动实现 | `examples/traits` 的 `impl Marker for Tag`；不写 impl 时实测 E4018 | 通过 + 反例 |
| G30 | 跨包引用 `"<module>/<包路径>"` | `cmd/main/moon.pkg` 引用 `entropy-cloud/nop-moonbit/src/lib` | 通过 |

## 研究中观察到的反例（编译器真实报错）

1. 黑盒测试未限定：`Warning (test_unqualified_package): delay_ms is implicitly imported in test. Use @lib.delay_ms instead.`（`--deny-warn` 下失败）。
2. 构造器位置参数写名字：`InvalidValue(key~ : String, value : String)` → `Parse error, unexpected token ':'`；正确写法 `InvalidValue(key~ : String, String)`。
3. lambda 混用：`fn(a : Point, b : Point) => ...` → parse error；正确 `(a : Point, b : Point) => ...` 或 `fn(...) { ... }`。
4. 普通 struct 当构造函数：`Point({ x: 1, y: 2 })` → `The value identifier Point is unbound`；正确 `Point::{ x: 1, y: 2 }`。
5. `for "test"` 写进 import 块内部：`Parsing error: unexpected token for`；必须写在 `}` 之后。
6. 内联 `test` 块使用 `for "test"` 导入的包：`Cannot use @quickcheck: package quickcheck is not imported`；内联测试需要普通 import。
7. 用 `println` 插值 `Option`：`Warning (deprecated): Use Debug instead of Show for debugging purposes`；用 `Repr(...)` 或 `debug_inspect`。
8. `@quickcheck.check` 的属性只接受一个参数：双参数闭包报 `expects 1 argument(s), but is given 2`；传元组或单参数结构体。
9. 空 Map 字面量：`Warning (ambiguous_braces)`；用 `Map([])`。
10. 空 trait 约束：`Error [4018] Type S does not implement trait Empty: no impl is defined`（官方文档声称会自动实现，RC2 实测相反）。
11. 结构体字段赋值：`Error [4087] The record field x is immutable`；`let mut` 不会解决，必须在字段声明写 `mut x : Int`（独立审计探针确认）。
12. 泛型函数写成 `fn max_of[T]`：`Parse error, unexpected fn f[T], you may expect fn[T] f`（独立审计探针确认）。
13. 单行 `#external type X`：parse error；正确是两行（独立审计探针确认）。

## 已知不一致与处理

- `.mbti` 被 `.gitignore` 忽略：`moon info` 的产物不能用 `git diff` 审查。需要审查接口时，直接读 `pkg.generated.mbti` 或用 `moon info` 后对比工作树文件（G22 的“审 diff”依赖外部保存一份基线；本仓库暂不提交 `.mbti`）。
- 指南中引用的 `~/ai/moonbit/...` 语料路径只在本机存在，cold-start 环境不可用（指南已在上下文里写出必要结论，路径仅作溯源）。

## 结论

- 指南中“必须/禁止”的规则里，`foreign_library` 与发布流程仍未验证，指南中标注 `[U]`；G21（注册表依赖）与 C FFI / `native-stub` 已分别由 `examples/registry`、`examples/c_ffi` 验证。其余规则有通过样例或编译器反例。
- 后端差异是真实存在的：`panic` 期望测试在 native 上不被支持、`async test` 在 wasm-gc 上不被支持，但 `moon test --target all` 在 `NOP_PG_LIVE_TESTS` 未设置（门 off，真库测试不建连接跳过）时仍然 exit 0；因此“全绿”必须同时看计数与 unsupported。
