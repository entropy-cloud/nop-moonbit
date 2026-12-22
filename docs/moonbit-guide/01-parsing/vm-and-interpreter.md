# 解释器与 VM 的写法

> 何时读我：把 nop-xlang 的 `Executable` 层次、Flux 的 action/runtime 或任何 AST 求值器移植到 MoonBit；要选“树遍历 / 编译成 IR / 字节码”时。
> 证据：`~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/exec/`、`~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/compile/`（源码实测）、`~/ai/moonbit/ecosystem/oboard/moonbit-eval/interpreter/core/`、`~/ai/moonbit/official/MiniMoonbit2025/`。`[S]` 源码/文档。

## 1. 三种求值形态

| 形态 | 结构 | 优点 | 缺点 |
| --- | --- | --- | --- |
| 树遍历（AST walker） | `fn eval(ast) -> Value` 递归 | 简单、易调试、错误位置准 | 每次都要重新分派、慢 |
| 可执行树（IR tree） | AST 先编译成 `Executable` 节点树 | 语义与语法分离、可优化 | 节点多、仍递归 |
| 字节码 / 线性 IR | `Array[Instr]` + 栈 | 快、可跳转、易做 CFG | 需要栈/寄存器设计与反编译信息 |

nop-xlang 走的是第二条：`compile/` 把 AST 编译成 `Executable` 对象树，`exec/` 里每个节点是一个类（`AbstractExecutable` 的实现），`IExpressionExecutor` 递归执行。MoonBit 不必照抄“每个节点一个类”。

## 2. MoonBit 的推荐写法：enum + match

```moonbit
///|
pub(all) enum Value {
  Null
  Bool(Bool)
  Int(Int64)
  Double(Double)
  Str(String)
}

///|
pub(all) enum Instr {
  Const(Value)
  Load(Int)                                  // 槽位
  Bin(Op, Instr, Instr)
  JumpIfFalse(Instr, Int)
  Call(Instr, Array[Instr])
}

///|
pub fn run(frame : Frame, code : Instr) -> Value raise EvalError {
  match code {
    Const(v) => v
    Load(slot) => frame.slots[slot]
    Bin(op, l, r) => bin_op(op, run(frame, l), run(frame, r))
    JumpIfFalse(cond, offset) => if truthy(run(frame, cond)) { ... } else { ... }
    Call(f, args) => call(frame, run(frame, f), args.map(run(frame, _)))
  }
}
```

要点：

- **enum 取代继承**：Java 的 `instanceof BinaryExecutable` + 强转 → `match` 分支，编译器保证穷尽。
- **trait object 只在需要开放扩展时用**：`&Instr` 允许外部包添加新指令，但每次调用都是动态分派；内部 VM 用 enum 更快。
- **Value 用 enum**：Java `Object` + 自动装箱 → MoonBit 的显式 `Value`；数值区分 `Int(Int64)` / `Double`，避免运行时猜测。
- **环境/作用域**：`struct Frame { slots : Array[Value]; parent : Frame? }` 或用 `Map[String, Value]`；词法作用域就是链式查找。
- **错误**：`raise EvalError` 是 checked error；热路径如果关心性能，可以把错误放在 `Frame` 的状态里，最后统一检查（先测量再优化）。
- **递归深度**：解释器天然递归；深表达式的栈溢出风险要用显式栈或深度上限防御（参考 core/json 的 `max_nesting_depth`）。

## 3. Java → MoonBit 对照（以 nop-xlang 为例）

| nop-xlang（Java） | MoonBit |
| --- | --- |
| `interface IExecutableExpression` | `enum Instr`（或 `trait Instr`） |
| `class BinaryExecutable extends AbstractExecutable` | `Bin(Op, Instr, Instr)` |
| `instanceof` + 强转 | `match` |
| `EvalRuntime`（栈 + 上下文） | `struct Frame` |
| `IExpressionExecutor` | `fn run(frame, instr) -> Value raise` |
| `NopEvalException(ErrorCode)` | `suberror EvalError { ... }` |
| `BeanTool.getProperty(obj, name)`（反射） | 显式 `trait Bean { get(Self, String) -> Value raise }` |
| `Object` 返回值 | `Value` enum |
| Java `BigDecimal` | `Int64`/`BigInt`/`decimal`（显式选） |

## 4. 真实 MoonBit 参考

- `~/ai/moonbit/ecosystem/oboard/moonbit-eval/interpreter/core/`：MoonBit 写的解释器核心，有 `scope.mbt`、`control_flow.mbt`、`iter.mbt`、`function_context.mbt`、`prims_stubs.mbt`。是“用 MoonBit 实现脚本语言解释器”的现成范例。
- `~/ai/moonbit/official/MiniMoonbit2025/`：lexer + parser 的教学实现。
- `~/ai/moonbit/official/wasm5/`、`~/ai/moonbit/community/moonbit-scheme-r6rs/`：更完整的语言实现。

## 5. 测试与差分验证

- **Golden 程序**：每个 nop XLang 脚本 → 期望输出；MoonBit VM 跑同样脚本对比。
- **差分测试**：同一批表达式分别用 Java 版与 MoonBit 版求值，比较结果与错误。
- **属性测试**：`@quickcheck.check` 验证求值的不变量（如 `eval(Const(v)) == v`）。
- **快照**：错误信息/位置用 `inspect` 固定。

## 6. 性能提示（先测量再优化）

- enum 分派 > trait object 动态分派（除非需要开放扩展）。
- 避免在热路径构造 `Value` 包装；可以用 `Array[Value]` 栈复用。
- 字符串用 `StringView` 切片，避免复制。
- `moon bench` 对比两种指令表示；`moon run --profile --target native --release` 看热点。
- 递归解释器注意栈深度；必要时改成显式栈。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 照抄 Java 的类层次 | enum + match |
| 用 `Any`/动态类型模拟 `Object` | 显式 `Value` enum |
| 在 VM 里用反射 | 显式 trait/表 |
| 每个节点都 `raise` 再层层包装 | 统一错误类型 + 位置信息 |
| 忽略递归深度 | 深度上限或显式栈 |
| 未测就优化 | bench + profile |
| 忘记尾部位置 | 尾调用/循环优化（如果目标平台支持） |

## 8. 决策清单

- 只是简单求值？→ 树遍历。
- 需要优化/多 pass？→ 编译成 IR 树。
- 需要跳转/循环/性能？→ 线性字节码。
- 要开放给外部扩展指令？→ trait object；否则 enum。
- 有 Java 参考实现？→ 先差分测试再优化。
