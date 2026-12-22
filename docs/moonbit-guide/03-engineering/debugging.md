# 调试与诊断

> 何时读我：遇到编译错误、类型错误、运行期 panic、测试失败、或某后端行为不一致时。本文是“从错误信息到根因”的路线图。
> 证据：`moon help`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`、本仓库实跑。`[V]` 实测、`[S]` 官方。

## 1. 编译错误的处理顺序

1. 先读错误码和第一行信息（编译器通常给出“期望什么”）。
2. `moon explain --diagnostic <编号或名称>` 看官方解释 `[S]`：

   ```bash
   moon explain --diagnostic 4015
   moon explain --diagnostic unused_optional_argument
   moon explain --diagnostic            # 列出所有 warning 名字
   ```

3. `moon explain --attribute <name>` 查属性（`#derive`、`#deprecated`、`#cfg`…）。
4. 用 `moon ide` 定位符号（见下）。
5. 如果错误在 `--deny-warn` 下才出现：先看警告本身是否指真实问题，再决定修代码还是（谨慎地）调整。

常用 `--diagnostic-limit <N>` 控制输出量。

## 2. 常见错误码对照

| 现象 | 含义 | 修法 |
| --- | --- | --- |
| E4015 / method not found | impl 了 trait 但没有挂到 dot 语法 | `extend Type with Trait::{method}`（G6） |
| E4087 / record field is immutable | struct 字段没声明 `mut` | `struct S { mut x : T }`（G14） |
| E0011 / partial_match | `match` 或 `catch` 没穷尽 | 补分支或 `_` |
| unused_package | `moon.pkg` 导入了没用的包 | 删 import 或使用它 |
| package is not imported | 用了 `@x` 但没 import | 在 `moon.pkg` 加 `"…/x"`；注意 `for "test"` 不作用于内联测试 |
| E4036 / cannot create read-only type | 类型是 `pub`（readonly）却想构造 | 改 `pub(all)`，或用工厂函数（如 `Json::number`） |
| E4199 / no custom constructor | `Type(...)` 调用普通 struct | `Type::{...}`（G25） |
| E4085 / unknown label | 构造器没有该标签参数 | 按声明写 `label~` / 位置参数 |
| 带标签字段漏参数 | 构造时漏标签 → E4086；模式参数不够 → E4080（`A()` 是 parse error） | 补 `label=value` / `label~` 或 `..` |
| parse error `fn f[T]` | 泛型参数位置写反 | `fn[T] f`（G27） |
| parse error `#external type X` | 单行外部类型 | 分两行（G28） |

## 3. 语义级定位（比 grep 准）

```bash
moon ide outline .                          # 包内符号清单
moon ide peek-def Parser::read_u32          # 跳到定义
moon ide hover sym --loc file.mbt:14:7      # 该位置的类型
moon ide find-references TranslationUnit    # 所有引用
moon ide doc "String::*rev*"                # API 发现
moon ide analyze [path]                     # 公共 API 使用分析
```

## 4. 运行期问题

| 症状 | 常见原因 | 做法 |
| --- | --- | --- |
| panic: index out of bounds | `a[i]` 越界 | 用 `a.get(i)` 或先检查长度（G11） |
| panic: unwrap None | `unwrap()` 在 `None` | `match`/`unwrap_or` |
| panic（`try!`） | 显式 abort | 改成 `catch` 或 `raise` 传播（G9） |
| 测试报错但没信息 | 错误被吞 | `catch { err => inspect(err) }` |
| wasm 与 js 结果不同 | 后端能力差异 | `--target js/wasm/wasm-gc/native` 分别跑 |
| 测试 unsupported | 后端不支持（async@wasm-gc、panic@native） | 不是失败，换后端或改测试 |

调试输出：

```moonbit
///|
#derive(Debug, ToJson)
struct State { n : Int }

///|
test "debug" {
  let s : State = { n: 1 }
  debug_inspect(s)          // Debug 结构
  json_inspect(s)           // JSON 结构
}
```

- 不要用 `println` 插值 `Option`/复杂类型：会触发 “Use Debug instead of Show” 弃用警告；用 `debug_inspect` 或 `Repr(x)` `[V]`。

## 5. 测试失败

```bash
moon test -v                          # 显示每个测试名
moon test src/lib --filter 'Backoff::*'
moon test --update                    # 只用于确认过的快照变化
moon test --target all                # 后端差异
```

快照失败：先看 diff，判断是行为变化还是预期变化，再 `--update`。

## 6. 最小复现

- `moon run -e 'fn main { ... }'`：一行代码级复现。
- `moon run -`：从 stdin 读代码。
- 在 `/tmp` 建一个只含 `moon.mod` + 一个小包的 probe（这几次调研就是这么验证的）。
- 用 `///|` 块把问题缩到一个函数。

## 7. 性能问题

```bash
moon bench --release --target wasm-gc
moon run --profile --target native --release cmd/main   # 需要完整 Xcode
moon coverage analyze > uncovered.log
```

- 先测量再改；对比时同机、交替跑。
- 看 self-time 找热点，inclusive-time 找调用子树。

## 8. 排查清单

- [ ] 错误码查过 `moon explain` 了吗？
- [ ] 符号用 `moon ide peek-def`/`hover` 确认过类型吗？
- [ ] `moon check --deny-warn` 有额外警告吗？
- [ ] 四个后端都试过了吗（还是只是 unsupported）？
- [ ] 有一个 /tmp 的最小复现吗？
- [ ] 是快照过期还是行为变化？
- [ ] 修完后 `moon fmt` + `moon test --target all` 了吗？
