# MoonBit 使用介绍（移植视角）

> 何时读我：第一次在本工作区写 MoonBit，或需要一个 5 分钟的“这个语言/生态长什么样”的总览，再决定读哪篇专题文档。
> 本文是 `docs/moonbit-guide/` 的总入口之一；规则级的速查见 `docs/architecture/moonbit-dev-guide.md`（G1–G30）。

## 1. MoonBit 是什么

- **ML 系、表达式导向、带 GC** 的静态类型语言：struct/enum、模式匹配、泛型 + trait、带标签参数、可选参数、代数数据类型；没有所有权/生命周期标注，`let mut` 只在重新赋值变量时需要。
- **多后端**：`wasm`、`wasm-gc`、`js`、`native` 共用一份源码；FFI 用 `extern "C"` / `extern "js"` / wasm 内联。
- **包模型**：module（`moon.mod`）→ package（每个目录一个 `moon.pkg`）→ file。文件名不是命名空间，包才是编译单元。
- **工具链**：`moon`（构建/包管理/测试/格式化/文档/IDE 查询）与 `moonc`（编译器）、`moonrun`（运行器）、`moonx`（`.mbtx` 脚本）、`moonfmt`/`mooninfo`。版本：`moon 0.1.20261207`、`moonc v1.0.0-rc2`。
- **注册表**：mooncakes.io（调研当天 4,637 个 module、41,856 个 package、7,837 万行、1,489 万次下载）。

## 2. 一分钟工具链

```bash
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash   # 安装到 ~/.moon
export PATH="$HOME/.moon/bin:$PATH"
moon version --all
moon new my_project        # 生成 module 骨架
cd my_project && moon check --deny-warn && moon test
```

常用命令：`moon check --deny-warn`（类型检查，生成 `.mbti`）、`moon build`、`moon test --target all`、`moon fmt`、`moon info`、`moon run <pkg>`、`moon add/remove/update/search/view/fetch`、`moon ide doc|outline|peek-def|find-references|hover|rename`、`moon explain --diagnostic <id>`。完整命令清单见 `docs/input/project-scan.md` 的 Command Inventory。

## 3. 社区代码长什么样（从 800+ 仓库调研归纳）

- **块状源码**：顶层条目用 `///|` 分隔，一个块是一个声明；文件之间可以自由移动声明。
- **`moon.pkg` 是依赖边界**：`import { "owner/module/pkg" @alias, }`；`for "test"` / `for "wbtest"` 只作用于对应测试；`pkgtype(kind: "executable" | "library" | "foreign_library")`。
- **测试文化极强**：黑盒 `_test.mbt`、白盒 `_wbtest.mbt`、内联 `test`、快照（`inspect`/`debug_inspect`/`json_inspect`）、`mbt check` 文档测试、quickcheck 属性测试。真实项目的测试常常比源码还多（nop-chaos-flux：212k TS + 426k 测试）。
- **错误是值**：`suberror` + `raise` + `catch` / `try!` / `noraise`；没有异常。
- **derive 而不是反射**：`#derive(Debug, Eq, ToJson, Hash, ...)`；语言刻意不支持运行期反射。
- **解析器**：正则 `lexscan` + 递归下降是主流；`moonlex`/`moonyacc` 用于生成式；tree-sitter 用于复用现成语法；增量 CST 用 `seam`/`loom`。详见 [parser-landscape.md](01-parsing/parser-landscape.md)。

## 4. 解析器生态速览（本次调研结论）

| 路线 | 代表 | 何时用 |
| --- | --- | --- |
| 手写 RD + `lexscan` | `moonbitlang/core/json`、`xml-mbt`、`official/parser` handrolled | 默认；要精确错误信息/增量 |
| 解析器生成器 | `moonlex` + `moonyacc` | 文法稳定、想要 CST 与表驱动 |
| tree-sitter | `tonyfettes/tree_sitter` + 语法包 | 复用成熟语法/编辑器 |
| 增量 CST | `dowdiness/seam` + `dowdiness/loom` | 编辑器/IDE、每次编辑只重解析局部 |

对 XLang：先移植纯算法层（`delta`/`scope`/`xpath`/`expr`），再把 `exec/` 改成 enum VM，最后重写 ANTLR 的 `parse/`。详见 `01-parsing/xlang-porting`。

## 5. 移植 nop / nop-chaos 时的心智模型

| Java / TypeScript 侧 | MoonBit 侧 | 对应文档 |
| --- | --- | --- |
| class 层次 / interface | enum + trait + 模式匹配 | `04-porting/java-to-moonbit` |
| checked exception | `raise` + `suberror`（checked error） | `02-language/errors-and-effects` |
| Jackson / JSON 对象 | `@json.Json` + derive `ToJson`/`FromJson` | `02-language/strings-bytes-json-xml` |
| BigDecimal / long | `Int64`/`UInt64`/`BigInt`（core `bigint`） | `02-language/types-and-patterns` |
| Spring IoC / 反射 | 显式构造 + trait object（无运行期反射） | `04-porting/java-to-moonbit` |
| JDBC / DAO | wasm/native FFI 或宿主进程边界 | `03-engineering/ffi-and-backends` |
| React 组件 / zustand | 保留 TS 渲染层；kernel 用 MoonBit wasm | `04-porting/ts-react-to-moonbit` |
| ANTLR | moonyacc 或手写 RD | [parser-landscape.md](01-parsing/parser-landscape.md) |
| JUnit / Vitest | `moon test`（黑盒/白盒/快照/属性） | `03-engineering/testing` |
| Maven / pnpm | `moon` + mooncakes.io | `03-engineering/packages-and-build` |

## 6. 怎么用这套文档

1. 先读本文件，建立总览。
2. 按任务查 [index.md](index.md)：它按「任务 / 主题 / 关键词 / 文档」四种方式路由。
3. 写代码时把 `docs/architecture/moonbit-dev-guide.md` 的 G1–G30 当规则速查；本目录的专题文档负责“为什么”和“移植时怎么选”。
4. 每条“必须/禁止”结论都标了证据等级：`[V]` 本仓库实测、`[S]` 官方文档/源码、`[U]` 未验证。
