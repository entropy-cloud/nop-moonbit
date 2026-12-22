# 性能：测量、分析与优化

> 何时读我：移植后性能不达标、要选数据结构、或要给热点路径做 benchmark 时。先测量再优化。
> 证据：`moon help`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`（Profiling Hot Paths）、本仓库实跑。`[V]` 实测、`[S]` 官方。

## 1. 工具链

```bash
export PATH="$HOME/.moon/bin:$PATH"

moon bench --release --target wasm-gc          # 带 #[bench] 的基准
moon run --profile --target native --release cmd/main   # 采样分析（需要完整 Xcode）
moon coverage analyze > uncovered.log          # 覆盖率，顺带找没测到的分支
moon test --release --target all               # release 模式验证
moon build --release --target native
```

`--profile` 输出 self-time / inclusive-time 表，并生成 `profile.json` 与 `.trace`（可给 Instruments）。它要求 `xcrun xctrace`，只有 Command Line Tools 时不可用。

## 2. 基准方法学

- **同机对比**：不同机器/负载的绝对数字没有意义。
- **交替跑**：A/B 两版背靠背交替，避免负载漂移。
- **release 模式**：debug 的数字只能看相对量。
- **固定输入**：用有代表性的 fixture；解析器类项目要同时测小输入和深输入。
- **重复与热身后取中位数**：单次测量噪声很大。
- **一次只改一个变量**。

MoonBit 基准写法（`moon bench`）：

```moonbit
///|
test "bench: string builder" (b : @bench.T) {
  b.bench(fn() {
    let sb = StringBuilder()
    for i in 0..<100 {
      sb <+ "x\{i}"
    }
    b.keep(sb.to_string())
  })
}
```

（具体 API 以 `moon ide doc "@bench"` 为准 `[S]`。）

## 3. 常见热点与选择

| 场景 | 选择 | 原因 |
| --- | --- | --- |
| 切片/只读遍历 | `StringView` / `ArrayView[T]` | 零拷贝（G16） |
| 构建大文本 | `StringBuilder` + `<+` | 避免 O(n²) 拼接 |
| 频繁索引 | `Array` / `FixedArray` | O(1) |
| 键值查找 | `Map`（`Hash + Eq`） | 平均 O(1) |
| 有序数据 | `@sorted_map` / `@sorted_set` | 有序 |
| 指令分派 | `enum` + `match` | 比 trait object 动态分派快 |
| 动态扩展点 | `&Trait` | 只在需要开放扩展时 |
| 数值循环 | 具体窄类型（`Int32`/`Int64`） | 避免 `Value` 装箱 |
| JSON 大对象 | `Json` 一次性解析 | 不要反复 stringify/parse |

## 4. 后端差异

- `native`：C 代码 + 系统优化，通常最快，但启动慢、需要编译。
- `wasm-gc` / `wasm`：接近原生，适合嵌入；用 `moon-wasm-opt`（随工具链安装）做体积/速度优化。
- `js`：受 JS 引擎影响；FFI 边界成本高。
- 测性能时明确后端与是否 `--release`。

## 5. 分配与 GC

- MoonBit 有 GC：减少短命对象的创建（尤其是循环内的 `Array`/`String`）。
- 复用缓冲区、用视图代替切片拷贝。
- `Value` 这类动态包装在热路径里代价高；能为每种类型写专门分支就写。
- 大对象/长生命周期结构注意内存增长（可用 native profile 看分配）。

## 6. 优化工作流

1. 写可复现的 benchmark（release）。
2. Profile 找热点（self-time）。
3. 判断类型：算法复杂度？分配？后端/FFI 边界？数据结构选错？
4. 改一个点，重测。
5. 记录前后数字（日志/文档）。
6. 没有改善就回退，别留下更复杂的代码。

## 7. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 没测就“优化” | 先 bench + profile |
| 用 debug 模式下结论 | `--release` |
| 跨机器比较数字 | 同机交替 |
| 为省一次拷贝引入复杂所有权逻辑 | MoonBit 没有所有权，视图通常足够 |
| 在热路径用 trait object 做本该 enum 的分派 | enum + match |
| 反复 `stringify`/`parse` | 解析一次，传结构 |
| 用快照测试当性能测试 | 单独 bench |

## 8. 决策清单

- 有热点证据吗？→ 没有就先 profile。
- 瓶颈是算法吗？→ 先改复杂度。
- 是分配吗？→ 复用/视图/避免装箱。
- 是后端/FFI 吗？→ 减少边界穿越。
- 改完更快了吗？→ 重测并记录；否则回退。
