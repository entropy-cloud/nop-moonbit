# audit_probes — 文档/设计深度审计的实验证据

本模块是 [2026-12-26 文档与设计深度审计](../../docs/analysis/2026-12-26-1400-docs-design-deep-audit.md)
的**可复跑实验**：每个探针包把一条文档声明（验证命令、语言事实、架构设计所依赖的语义、
指南里的代码片段）变成一条最小可执行的 MoonBit 代码，用真实编译器/工具链判定真伪。

- 基线环境：`moon 0.1.20261207` / `moonc v1.0.0-rc2+ca74ebe6d`，HEAD `3967159`（含当时未提交的工作区改动），2026-12-26 实测。
- 嵌套 module（同 `examples/registry` 的隔离方式）：**根目录的 `moon` 命令会跳过本目录**（探针 R4 证明），
  所以这里故意写坏的负例永远不会把根模块的验证门禁染红。
- `_build/` 与 `pkg.generated.mbti` 已被根 `.gitignore` 忽略，不入库。

## 运行

```bash
export PATH="$HOME/.moon/bin:$PATH"
cd examples/audit_probes
./run-all.sh                 # 快速探针（热缓存约 1–2 分钟）
./run-all.sh --with-fix      # + PA4 修复原型（导出 HEAD 到临时目录做四后端完整构建，数分钟）
./run-all.sh --with-network  # + PB8 YAML 库探针（首次需联网 moon add）
```

每条探针输出 `[matches]`（观测结果等于审计当天的基线）或 `[DRIFT]`（工具链或仓库变了）。
出现 DRIFT 不是坏事——它说明某条发现被修掉了或工具链升级了；读懂之后把 `run-all.sh` 里的基线改掉即可。
退出码：全部匹配为 0，有漂移为 1。

单跑一个探针（负例包请用目录路径，不要用 `-p`）：

```bash
moon check --deny-warn pb1_gen
moon test --target all pb1b_gen_wrapper
```

**不要对整个模块执行 `moon fmt`**：`pa7_fmt_int_alias` 必须保持未格式化状态，它专门验证
`Int` → `Int32` 的格式化改写会令 `moon fmt --check` 失败。其余包已按规范格式化。

## 探针清单

### 根仓库（只读运行文档规定的验证命令）

| 探针 | 命令 | 基线结果 | 审计含义 |
| --- | --- | --- | --- |
| R1 | `moon fmt --check` | exit 255 | `examples/prototypes/{delta_merge,enum_vm,eql_subset}` 未过格式化；格式化器把 `Int` 改写为 `Int32` |
| R2-* | `moon check --deny-warn --target <t>` | wasm 0 / wasm-gc 1（51 错）/ js 1（20 错）/ native 0 | 默认 `moon check` 只查 `preferred_target`；"全后端检查"是红的 |
| R3 | `moon test --target all` | exit 1 | `moonback` 与 `core/async/http` 在 wasm-gc、js 上编译失败（`@http.ServerConnection is undefined`） |
| R4 | 从根目录 `-p <本模块包名>` | exit 255 | 根模块看不到嵌套模块 → 负例不会污染根门禁 |

### A. 门禁语义（`project-context.md` 验证表、dev guide G 规则）

| 探针 | 验证的声明 | 结果 |
| --- | --- | --- |
| PA5a | `--deny-warn` 是否把普通警告当错误 | 是：`unused_value` → exit 1 |
| PA5b/5d/5e | `moon check` 是否覆盖测试代码 | 是：内联 `test`、`*_test.mbt`、`*_wbtest.mbt` 的类型错误都被查出 |
| PA5c | G26 `let m : Map[K, V] = {}` 触发 `ambiguous_braces` | 成立 → exit 1 |
| PA7 | `Int` 别名与格式化 | `moon fmt --check` exit 255，diff 为 `Int` → `Int32` |
| PA8 | G17/G18：`async test` 在 wasm-gc、`panic` 测试在 native 为 unsupported，但 `--target all` 仍 exit 0 | 精确复现：wasm-gc/native 各 1 unsupported，exit 0 |
| PB6a/b | `moon run <pkg> -- args` 传参与 `@env.args()` | 可传参，`--` 可省；**js 后端用户参数从下标 2 开始**，其余后端从 1 开始 |

### B. nop 架构所依赖的语言事实

| 探针 | 验证的声明 | 结果 |
| --- | --- | --- |
| PB1 | 第三方包能否 `impl 外部 trait for 外部类型`（反射规范 §4"独立生成包"的形状） | **否**：`[4061] Cannot implement foreign trait … for foreign type …` |
| PB1b | 可行替代：生成包内用本地 newtype 包装 + `pub impl` + `&Trait` 动态分派 | 四后端通过 |
| PB2a | `pub trait` 能否被其他包实现 | **否**：`[4145] … because it is readonly` |
| PB2b | `pub(open) trait` + 外部包 `pub impl` + trait object 注册 | 四后端通过 |
| PB2c | 裸 trait 作字段/参数类型 | 否：`[4099] … is a trait, not a type` |
| PB3 | `Array[(String, (Value) -> Value raise EvalError)]` 这类带 `raise` 的函数值入表并分派 | 四后端通过 |
| PB4 / PB4b | `moon info` 生成的 `.mbti` 是否带 `mut`、方法签名、`raise`，是否区分 `pub`/`pub(all)`、是否隐藏私有函数 | 全部成立（私有 `helper` 不出现） |
| PB4c | 跨包字面量构造并写 `pub(all)` struct 的 `mut` 字段 | 四后端通过 |
| PB4d | 跨包字面量构造只读 `pub` struct（`constructor` 登记） | 否：`[4036] Cannot create values of the read-only type` |
| PB4e | 跨包写非 `mut` 字段（INV-R4 的 write 校验前提） | 否：`[4087] The record field x is immutable` |
| PB5a | 内置 `#derive(ToJson, FromJson)`；派生 impl 仍需 `extend` 才有点语法 | 四后端通过 |
| PB5b | 自定义 trait 能否 `#derive`（反射规范 S4/R-1） | **否**：`[4077] Don't know how to derive trait BeanOps for type S` |
| PB7a | `using` 的真实语法 | `using @pkg { value }` / `using @pkg { trait T }` 只是**包内别名** |
| PB7b/c | `pub using @pkg` / `pub using @pkg.{members}`（命名规范 §3.3 的 re-export 写法） | 解析错误 |
| PB7d | 别名能否被下游包当作 re-export 使用 | 否：`[4021] Value hi not found in package` |

### C. 指南代码片段逐字编译（lesson 01：规范性代码须有编译证据）

| 探针 | 片段出处 | 结果 |
| --- | --- | --- |
| PC1a | `docs/moonbit-guide/03-engineering/testing.md` §3 quickcheck 示例 | **编译失败**：`[4013] … expects 1 argument(s), but is given 2 argument(s)` |
| PC1b | 同节规定的元组写法 | 四后端通过 |
| PC2a | `docs/moonbit-guide/01-parsing/xlang-porting.md` L1 AST 枚举 | **解析失败**：`unexpected token ':'`（构造器位置参数写了字段名） |
| PC2b | 按 G7 改写的同一枚举（`label~` + `#derive(Debug)`） | 四后端通过 |
| PC3a | G26 的边界：`{}` 作函数实参（期望类型已知） | 通过——G26 规则表述过宽 |
| PC3b | `let m : Map[K, V] = {}` | `ambiguous_braces` → exit 1 |
| PC4 | 不写 `allow-experimental-packages` 直接导入 `core/async` 并写 `async test` | 通过——该选项在当前工具链并非必需 |

### D. 修复原型（PA4，`--with-fix`）

`scripts/pa4_supported_targets_fix.sh` 把 HEAD 导出到临时目录，给
`examples/web/minimal_http` 与 `examples/web/http_router_wasm_probe` 各加一行
`supported_targets = "native+wasm"`（`moon.pkg` 是受保护区域，所以只在副本里演示）：

| 步骤 | 四后端 `moon check --deny-warn` | `moon test --target all` |
| --- | --- | --- |
| HEAD 原样 | wasm-gc ✗、js ✗ | exit 1（编译失败） |
| + `supported_targets` | 四后端全部 exit 0 | exit 2：wasm-gc 130（1 unsupported）、js 132、wasm 152、native 157（2 unsupported）中**恰好 12 个失败** |

剩下的 12 个失败全部是需要真连 PostgreSQL 的测试（`examples/web/pg_crud` 9 个 +
`examples/web/graphql_exec` 3 个）。脚本把连接串指向关闭端口让它快速失败；若沿用文档里的默认连接串而
端口后面没有数据库，这 12 个测试会**无限挂起**。

### E. YAML 生态库（PB8，`--with-network`）

`scripts/pb8_yaml_library.sh` 在临时模块里 `moon add moonbit-community/yaml@0.0.10` 并在四后端解析：

- 反射规范 §3.2 的登记样例：四后端无损解析。
- 合并键 `<<: *defaults`：**不处理**，被当成普通键 `"<<"`。
- `yes` / `on`：按 YAML 1.2 核心模式解析为**字符串**（Java 侧 snakeyaml 按 YAML 1.1 解析为布尔）。
- 块标量、`!!str` 标签、带引号的键、多文档：均支持。

### C2. 修复后指南片段复验（lesson 01：编译落地文本而非平行副本）

| 脚本 | 编译对象 | 结果 |
| --- | --- | --- |
| `scripts/l01_testing_quickcheck_fixed.sh` | 落地后的 `docs/moonbit-guide/03-engineering/testing.md` §3 quickcheck 示例（原样提取） | `moon check --deny-warn` + `moon test --target all`（wasm/wasm-gc/js/native）exit 0（2026-12-26） |
| `scripts/l02_xlang_enum_fixed.sh` | 落地后的 `docs/moonbit-guide/01-parsing/xlang-porting.md` L1 `enum Expr` 块（原样提取；前置仅补同节引用的 `Value`/`Ident`/`BinaryOp` 支撑定义） | 四后端 `moon check --deny-warn` exit 0（2026-12-26） |
| `scripts/l11b_for_pair.sh` | L-11b 事实：`for a, b in xs` 第一个变量是下标、第二个是元素 | 四后端 `moon check --deny-warn` + `moon test --target all` exit 0（2026-12-26） |

## 目录结构

```
examples/audit_probes/
├── moon.mod                # 嵌套 module：entropy-cloud/nop-moonbit-audit-probes
├── run-all.sh              # 一键复跑（基线断言写在这里）
├── scripts/
│   ├── pa4_supported_targets_fix.sh
│   └── pb8_yaml_library.sh
├── pa5*/ pa7*/ pa8*/       # A. 门禁语义
├── pb1*/ … pb7*/           # B. 语言事实
└── pc1*/ … pc4*/           # C. 指南片段
```
