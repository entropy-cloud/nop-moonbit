# TypeScript / React → MoonBit 对标

> 何时读我：把 nop-chaos-flux 的纯 TS 内核（`flux-core`、`flux-compiler`、`flux-formula`、`flux-action-core`、设计器 core）迁到 MoonBit，或判断某个 React/TS 代码该不该迁时。
> 证据：`nop-chaos-flux` 包结构与行数实测（2026-12-22：非测试源码 212k TS + 113k TSX，测试 426k）、`~/ai/moonbit/official/moonbit-docs`。`[S]` 文档/源码、`[V]` 本仓库实测。

## 0. 先决定“迁什么”

| 层 | 例子 | 结论 |
| --- | --- | --- |
| 纯数据/算法内核 | `flux-core` schema/AST、`flux-compiler`、`flux-formula`、`flux-action-core`、`spreadsheet-core`、`flow-designer-core` | ✅ 适合迁 MoonBit |
| 运行时调度 | `flux-runtime` 的 scope/lifecycle/validation | 🟡 抽核心，渲染契约留在 TS |
| UI 组件 | `flux-react`、`flux-renderers-*`、`ui`、Tailwind | ❌ 不迁；保留 TS/React |
| 测试/工具 | `flux-test-server`（Node+Chrome） | ❌ 不迁 |

推荐架构：**MoonBit kernel（编译成 wasm-gc 或 js） + TS 渲染层**。TS 负责 DOM/React/样式，MoonBit 负责解析、编译、求值、状态变换。

## 1. TS → MoonBit 类型映射

| TypeScript | MoonBit | 备注 |
| --- | --- | --- |
| `interface Foo { x: number }` | `pub(all) struct Foo { x : Double }` | 数值类型要显式选 |
| `type A = B \| C`（判别联合） | `enum A { B(B); C(C) }` | 穷尽 match |
| `type X = string`（别名） | `type X = String` | |
| `enum`（字符串枚举） | `enum E { A; B }` | 构造器 UpperCamel |
| `T \| undefined` / `T \| null` | `T?`（`Option[T]`） | |
| `readonly T[]` | `ReadOnlyArray[T]` / `ArrayView[T]` | |
| `T[]` | `Array[T]` | 可变 |
| `Record<K, V>` | `Map[K, V]` | 保持插入顺序 |
| `Map<K, V>` | `Map[K, V]` | |
| `Set<T>` | `@set.Set[T]` | 需 import |
| `bigint` | `Int64`/`UInt64`/`BigInt` | 视范围 |
| `number` | `Int32`/`Int64`/`Double` | TS 只有 number，必须重新选 |
| `unknown`/`any` | `Json` 或显式 `Value` enum | 不要用万能类型 |
| `Promise<T>` | `async`（无 await） | |
| 函数类型 `(a: A) => B` | `(A) -> B` | |
| `class` + 方法 | `struct` + `fn Type::method` | |
| `abstract class` + 子类 | `enum` | |
| `private` 字段 | 默认可见性 / `priv` | |
| `zod` schema | struct + 手写校验函数 | 无反射 |

## 2. 常见 TS 惯用法的 MoonBit 替身

| TS | MoonBit |
| --- | --- |
| `switch` + `never` 穷尽 | `match`（编译器强制穷尽） |
| `Array.map/filter/reduce` | `Array::map/filter/fold`（看 core 文档） |
| `Object.freeze` | 默认不可变字段；`pub` 只读 |
| `structuredClone` | 不可变数据 + 显式 `copy()` |
| `JSON.parse` | `@json.parse`（`Json` 值）→ 手写 `FromJson` |
| `JSON.stringify` | `#derive(ToJson)` 或手写 |
| `try/catch` | `raise` + `catch`（checked） |
| `throw new Error` | `raise MyError::...` |
| `Promise.all` | `with_task_group` |
| `setTimeout` | `@asy.sleep` |
| `EventEmitter` | 显式回调 / trait |
| `useReducer` | 纯函数 `(State, Action) -> State` |
| `zustand` store | 纯状态变换函数 + 宿主（TS）保存状态 |
| `useMemo` | 无需：值语义 + 显式缓存 |
| `Proxy` | 无对应物；显式包装 |
| `Symbol` | 无对应物 |

## 3. JS 互操作

- MoonBit 的 `js` 后端可以直接 `extern "js"`；wasm 后端则需要宿主 glue。
- 边界类型用 `FixedArray[T]` 和 `#external type JsObject`（两行写法）。
- 回调：把 MoonBit 函数传给 JS 需要 `FuncRef` 或宿主 glue（见 FFI 文档与 `~/ai/moonbit/official/moonbit-agent-guide/moonbit-c-binding/references/callbacks.md`）。
- 对象属性读写：`extern "js"` 内联函数或宿主提供的 typed wrapper。

```moonbit
///|
#external
pub type JsObject

///|
extern "js" fn get_title(obj : JsObject) -> String =
  #|(o) => o.title
```

## 4. React 组件怎么办

不要试图在 MoonBit 里重写 React：

- 组件、hooks、样式、可访问性、动画都留在 TS。
- 把组件里的**纯逻辑**抽出来迁到 MoonBit：schema 解析、表达式求值、校验、数据变换、布局计算、调度。
- 组件通过 kernel API 调用 MoonBit（wasm 导出或 js FFI），kernel 返回普通数据结构（JSON/record）。
- 状态：TS 侧保存（zustand 等），MoonBit 只做 `(State, Action) -> State` 的纯变换。

## 5. 构建与依赖

| TS 侧 | MoonBit 侧 |
| --- | --- |
| pnpm workspace | MoonBit module + 多 package |
| `package.json` exports | `moon.pkg` import 路径 |
| `tsconfig` strict | `moon check --deny-warn` |
| `tsup` / `vite` | `moon build`（多后端） |
| `node_modules` | `.mooncakes/` |
| npm registry | mooncakes.io |
| ESLint/Prettier | `moon fmt` + 编译器警告 |

## 6. 移植策略（针对 flux）

1. **选纯 TS 包**：`flux-formula`（3.8k）→ `flux-core`（11.7k）→ `flux-compiler`（9.1k）→ `flux-action-core`（2.8k）。
2. **先搬测试向量**：426k 行测试是最大的资产；把关键用例改写成 `moon test`。
3. **保持 API 形状**：TS 的输入/输出用 JSON 表示，MoonBit kernel 接受/返回 JSON，边界简单。
4. **渲染层不动**：`flux-renderers-*` 继续在 TS。
5. **逐步替换**：先让 kernel 与 TS 版并行跑、差分对比，再切换。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 把 React 组件翻成 MoonBit | 只迁纯逻辑 |
| `number` 直接变 `Double` | 按语义选 `Int32`/`Int64`/`Double` |
| `any` → 万能类型 | 显式 `Value`/`Json` |
| 在 MoonBit 里保存 UI 状态 | 状态留在 TS，kernel 做纯变换 |
| JS FFI 边界传 `Array` | `FixedArray`（G18） |
| 把 `try/catch` 直译 | `raise`/`catch` |
| 忽略 wasm 与 js 的后端差异 | `moon test --target all` |

## 8. 证据

- nop-chaos-flux 包结构：`packages/*/package.json`、`packages/*/src`（实测行数）
- MoonBit 语言规则：`docs/architecture/moonbit-dev-guide.md`
- FFI：`docs/moonbit-guide/03-engineering/ffi-and-backends.md`
- 解析器生态：`docs/moonbit-guide/01-parsing/parser-landscape.md`
