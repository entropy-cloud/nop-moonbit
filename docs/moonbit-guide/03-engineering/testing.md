# 测试策略与写法

> 何时读我：给 MoonBit 代码写测试、移植 Java/TS 的测试、判断该用黑盒还是白盒、快照怎么更新、`--deny-warn` 下测试报错时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/tests.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`、本仓库实跑（`moon test --target all`）。`[V]` 实测、`[S]` 官方文档。

## 1. 四种测试

| 类型 | 位置 | 作用域 | 用途 |
| --- | --- | --- | --- |
| 内联测试 | 任意 `.mbt` 的 `test "name" { ... }` | 包内（白盒） | 单元测试、最常用 |
| 白盒测试文件 | `*_wbtest.mbt` | 包内，可访问 private | 内部不变量、私有 helper |
| 黑盒测试文件 | `*_test.mbt` | 只能访问 public，必须 `@pkg.` 限定 | 验证公共 API 和可见性 |
| 文档测试 | docstring / `README.mbt.md` 的 `mbt check` 代码块 | 随 `moon check`/`moon test` 执行 | 示例即测试 |

另外有属性测试（core 自带 `quickcheck`）与异步测试（`async test`）。

规则：
- **G3**：黑盒测试里调用被测包的符号必须写 `@pkg.foo`，否则 `test_unqualified_package` 警告，`--deny-warn` 下失败 `[V]`。
- **G4**：白盒测试不需要前缀。
- 测试文件里的 `import { ... } for "test"` 只对 `_test.mbt` 生效；`for "wbtest"` 只对 `_wbtest.mbt` 生效 `[V]`。
- 测试的工作目录是 module 根目录，相对路径从根解析 `[S]`。

## 2. 断言与快照

```moonbit
///|
test "assertions" {
  assert_eq(1 + 1, 2)
  assert_true(2 > 1)
  assert_false(false)
}

///|
#derive(Debug, ToJson)
struct Point {
  x : Int
  y : Int
}

///|
test "snapshots" {
  debug_inspect(Point::{ x: 1, y: 2 })          // Debug 结构
  json_inspect(Point::{ x: 1, y: 2 })           // ToJson 结构
}
```

- 快照测试：省略 `content=`，运行 `moon test --update` 自动填入；更新后**要 review diff** 再提交。
- 用 `debug_inspect`（Debug）而不是 `inspect` + `#derive(Show)`；`Show` 是给人看的显示格式（G12）。
- `json_inspect` 需要 `ToJson`；复杂嵌套结构比 Debug 更易读。
- 完整过程快照：`@test.T::write` / `writeln` 写入 `__snapshot__/`。

## 3. 属性测试（quickcheck）

```moonbit
///|
test "addition is commutative" {
  @quickcheck.check((xy : (Int32, Int32)) => {
    let (x, y) = xy
    x + y == y + x
  })
}
```

- 需要 `moonbitlang/core/quickcheck`（普通 import；如果 `#derive(Arbitrary, Shrink)` 在库代码里用到，必须普通 import 而不是 `for "test"` `[V]`）。
- 属性必须是**单参数** `(A) -> Bool`；多参数用元组或结构体 `[V]`。
- 输入类型需要 `Arbitrary + Shrink + Debug`。
- 有反例时保存具体输入为回归测试，不要只依赖随机种子。

## 4. 异步测试

```moonbit
///|
async test "sleep returns" {
  @asy.sleep(1)
  assert_true(true)
}
```

- 包需在测试模式导入 `moonbitlang/core/async`（普通或 `for "test"`，视使用位置）。当前工具链（moon 0.1.20261207）不写 `options("allow-experimental-packages": true)` 即可直接导入并写 `async test` `[V]`；该选项仅在依赖声明的实验包被拒时才需要。
- `async test` 默认可以 raise；不要加 `raise`。
- 异步测试并行执行：避免共享端口/文件/环境变量。
- 后端支持不同：本仓库实测 `async test` 在 wasm-gc 被标 unsupported（不是失败）`[V]`。

## 5. 期望失败的测试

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

- `catch` 必须穷尽所有错误类型（否则 `partial_match`）`[V]`。
- 期望 panic：测试名以 `panic` 开头（`test "panic ..." { ... }`）。注意 native 后端不支持 panic 测试（unsupported）`[V]`。

## 6. 命令与后端

```bash
export PATH="$HOME/.moon/bin:$PATH"
moon test                      # 默认后端
moon test --target all         # wasm, wasm-gc, js, native
moon test -v                   # 显示测试名
moon test examples/basics      # 指定目录
moon test src/lib --filter 'Backoff::*'
moon test --update             # 更新快照
moon coverage analyze          # 覆盖率
```

- **exit 0 不等于全部执行**：要看 passed 与 unsupported 计数（wasm-gc 的 async、native 的 panic 测试会被标 unsupported）`[V]`。
- CI 里常用 `moon test --target all` + `moon check --deny-warn` + `moon fmt --check`。

## 7. 移植 Java/TS 测试

> Nop 平台移植的兼容范围（外部 REST/GraphQL/RPC、DSL/模型/模板/配置文件、持久化/交换格式；内部类/方法 API 与 `XNode` 方法集不属兼容契约）见 [nop-compatibility-scope.md](../../architecture/nop-compatibility-scope.md)；兼容性套件 `nop-compat` 的格式/子模块/runner 设计见 [nop-compat-suite.md](../../architecture/nop-compat-suite.md)；如何加入/运行/审核套件见 [nop-compatibility-and-parity-testing.md](../../architecture/nop-compatibility-and-parity-testing.md)。本节只讲 MoonBit 测试写法。

| 原生态 | MoonBit |
| --- | --- |
| JUnit `@Test` | 内联 `test "..."` |
| Mockito | 手写 fake，或依赖 trait 注入 |
| AssertJ `assertThat(x).isEqualTo(y)` | `assert_eq(x, y)` |
| Vitest `expect(x).toMatchSnapshot()` | `debug_inspect(x)` + `--update` |
| Jest/Vitest describe/it | 文件 + `test "group: case"` 命名 |
| 测试工具类 | 放在 `test` 包或 `_test.mbt` 里的 helper |

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 黑盒测试直接 `foo()` | `@pkg.foo()`（G3） |
| `inspect(x)` 而 x 只有 Debug | `debug_inspect(x)` |
| 在测试里 `unwrap` 期望失败 | `try/catch/noraise/fail` 配方 |
| 快照失败就 `--update` | 先看 diff 判断是不是预期变化 |
| 只跑默认后端 | 至少 `--target all` 跑一次 |
| 用 `for "test"` 导入库代码需要的包 | 需要库构建时也可见就用普通 import |

## 9. 决策清单

- 测公共 API → 黑盒 `_test.mbt`；测内部 → 内联或 `_wbtest.mbt`。
- 输出结构复杂 → 快照；输出稳定 → 断言。
- 有反例风险 → 属性测试 + 回归用例。
- 有异步 → `async test` + 每后端检查 unsupported。
- 移植 → 先搬测试向量，再搬实现。
