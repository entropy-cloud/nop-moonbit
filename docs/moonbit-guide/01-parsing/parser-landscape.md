# MoonBit 社区解析器实现全景（调研）

> 何时读我：当你要在 MoonBit 里写/移植解析器（JSON、XML、DSL、XLang、Markdown、SQL…），或要决定「手写递归下降 / 解析器生成器 / tree-sitter / 增量 CST」时。
> 证据：本地语料 `~/ai/moonbit` 的真实仓库路径 + 行数（`find ... | wc -l` 实测，2026-12-22）。工具链 `moon 0.1.20261207` / `moonc v1.0.0-rc2`。

## 一句话结论

MoonBit 社区里四条路线都已有成熟实现，且各有清晰的适用面：

1. **手写递归下降 + 正则 DFA 词法**（标准库 JSON、XML、Markdown、SQL、TOML）——默认选择，最容易控制错误信息与增量。
2. **解析器生成器** `moonlex`（词法）+ `moonyacc`（LR(1)）——MoonBit 编译器自己的 `.mbt` 解析器就是两条路线并存：手写 LL(k) + moonyacc LR(1)。
3. **tree-sitter 绑定**（native C 与 JS 双实现，语法单独发包）——需要成熟的现成语法或编辑器生态时用。
4. **增量 CST 框架**（`seam` + `loom`）——需要「每次编辑只重解析受影响区域」的编辑器/IDE 场景时用。

移植 XLang 时，最现实的是 1（手写）或 2（moonyacc），并用 4 的 CST 思路保留错误恢复；tree-sitter 只有在要复用现成语法时才值得。

## 分类矩阵

| 路线 | 代表实现 | 位置（语料内） | 规模（.mbt 行） | 适用场景 |
| --- | --- | --- | --- | --- |
| 手写 RD + 正则词法 | `moonbitlang/core/json` | `official/core/json` | 12,120（含测试，5 个源文件） | 标准库级解析、错误信息要求高 |
| 手写字符级 pull parser | `moonbit-community/xml-mbt` | `community/xml-mbt` | 21,800（reader.mbt 1,834；W3C 一致性测试 14,744） | 规范严格的文档格式 |
| 手写 LL(k)+错误恢复 / LR(1) 双实现 | `moonbitlang/parser` | `official/parser` | ≈264k（yacc_parser 78.6k、test 70.6k、untyped_cst 45.7k、syntax 19.3k、handrolled 7.4k、lexer 4.9k） | 语言编译器前端 |
| 词法生成器 | `moonbitlang/moonlex` | `official/moonlex` | 9,831 | 正则词法、DFA 自动机 |
| LR(1) 解析器生成器 | `moonbitlang/moonyacc` | `official/moonyacc` | 68,257 | ocamlyacc 风格文法、CST |
| tree-sitter 绑定 | `tonyfettes/tree_sitter` | `official/moonbit-tree-sitter` | 10,156 | 复用成熟语法/编辑器 |
| tree-sitter 语法 | `tree-sitter-moonbit`、`tree-sitter-mbti` | `official/tree-sitter-moonbit`、`ecosystem/tonyfettes/tree-sitter-mbti` | 语法是 C/JS | 只需语法数据 |
| 增量 CST | `dowdiness/seam` | `ecosystem/dowdiness/seam` | 1,744 | 可重放的语法树 |
| 增量解析框架 | `dowdiness/loom` | `ecosystem/dowdiness/loom` | 核心 14,646（全仓 115,954） | 编辑器/IDE、错误恢复 |
| Markdown | `moonbit-community/cmark.mbt`、`mizchi/markdown.mbt` | 语料内 | — | CommonMark、增量更新 |

## 1. 手写递归下降（默认路线）

### 1.1 标准库 JSON：`lexscan` 正则词法 + 递归下降

位置：`official/core/json/{lex_main,lex_string,lex_number,parse}.mbt`。

关键惯用法（值得直接照抄）：

- **用 `lexscan ... with longest` 把词法写成正则 DFA**，而不是手写字符循环：

  ```moonbit
  fn ParseContext::lex_value(ctx : ParseContext) -> Json? raise ParseError {
    lexscan ctx with longest {
      re"^[ \t\r\n]*" + re"[{\[]" => None
      re"^[ \t\r\n]*" + re"\"" => Some(Json::string(ctx.lex_string()))
      re"^[ \t\r\n]*" + ((re"-?(0|[1-9][0-9]*)") as num) => ...
      ...
      _ => ctx.unexpected_token()
    }
  }
  ```

  这是 MoonBit 独有的「正则字面量 + lexscan/lexmatch」组合：一个 DFA 同时跳过空白、识别 token、校验数字；`with longest` 决定最长匹配，错误分支也可以写成正则（例如 `re"-"` 表示「负号后没有数字」）。
- **词法与语法分在同一个 `ParseContext` 上**：`ParseContext` 持 `offset` / `end_offset`，词法函数推进游标，递归下降函数直接消费。
- **checked errors**：解析器签名是 `raise ParseError`，调用方自动传播；错误类型是 `suberror ParseError`。
- **显式嵌套深度上限**：`max_nesting_depth~ : Int32 = 128`，防止恶意输入爆栈（MoonBit 没有尾递归保证时的关键防御）。
- **带标签的可选参数**做配置：`reject_duplicate_keys~ : Bool = false`、`preserve_number_repr~ : Bool = false`。
- **文档即测试**：docstring 里的 `mbt check` 代码块会被 `moon test` 执行。
- 数字解析用 `lex_number_end(start, end)` 二次处理，而不是重新扫描。

### 1.2 XML：字符级 pull parser

位置：`community/xml-mbt/src/{reader,types,namespace,dtd}.mbt`。

- **事件流 API**：`EventKind` 是 enum（`Start(XmlElement)`、`End(String)`、`Empty`、`Text`、`CData`、`Comment`、`PI(target~, data~)`、`Decl(...)`），`Reader` 是可变状态机，逐个产出事件。这是「pull parser」而不是一次性建树，适合大文档。
- **Reader 显式保存位置状态**：`pos`、`offset`、`line`、`column`、`tag_stack`、`seen_root`、`seen_doctype`、`entities`、`entity_expansion_remaining`（防实体膨胀攻击）、`namespace_aware`、`default_attributes`。
- **一致性测试驱动**：`w3c_conformance_test.mbt` 14,744 行，直接以 W3C 测试套件为准。这是移植文档格式解析器时最值得复制的方法。
- 字符串按 `Array[Char]` 处理（`input.to_array()`），注意这会复制；对超大文档应改用 `StringView`（见 `docs/architecture/moonbit-dev-guide.md` G16）。

### 1.3 MoonBit 官方解析器：双解析器并存

位置：`official/parser`（README 明确说明）。

- 同一套 AST（`syntax/`）和 CST（`untyped_cst/`）之上，有 **手写 LL(k)**（`handrolled_parser/`，带错误恢复）和 **moonyacc 生成的 LR(1)**（`yacc_parser/`，78.6k 行，含生成代码）。
- `lexer/` 4.9k 行独立成包；`fmt/` 9.6k 行格式化器复用同一 AST；`mbti_parser/` 20.9k 行处理接口文件。
- **教训**：在 MoonBit 里维护一个真实语言前端，AST/CST 与词法是稳定层，解析算法是可替换层（LL 与 LR 可以并存对照）。

### 1.4 其他手写解析器

- `community/sqlparser`（27 个源文件，16.9k 行）：SQL 词法/语法分层。
- `community/toml-parser`（42 文件，15.1k）：TOML 1.1 + 一致性测试。
- `ecosystem/mizchi/markdown.mbt`：无损、可增量更新的 Markdown。

## 2. 解析器生成器：`moonlex` + `moonyacc`

### 2.1 moonlex（词法生成器）

位置：`official/moonlex`（`automaton/`、`regex/`、`codegen/`、`parser/`、`type/`）。

- 输入正则规则，构建自动机，生成 MoonBit 词法代码。
- 对 XLang 的意义：ANTLR 的 lexer 规则可以机械地迁到 moonlex（两者都是正则级别的词法）。

### 2.2 moonyacc（LR(1) 解析器生成器）

位置：`official/moonyacc`（`grm/`、`lr1/`、`desugar/`、`elab/`、`codegen/`、`driver/`）。

- ocamlyacc 风格文法、带类型 token payload、MoonBit 语义动作、命名绑定、参数化规则。
- 四种后端：`code`、`direct`、`table`、压缩表；支持 array/pull 输入，支持 JSON CST 输出与 expected-token 诊断。
- 对 XLang 的意义：如果 `nop-xlang` 的 ANTLR 文法接近 LR(1)，moonyacc 是最省事的移植路径；若文法有冲突（ANTLR 是 ALL(*)），就先化简或改手写 RD。

## 3. tree-sitter 路线

位置：`official/moonbit-tree-sitter`、`ecosystem/tonyfettes/tree-sitter-mbti`。

- 绑定按后端分文件：`*.native.mbt`（C FFI）与 `*.js.mbt`（JS FFI），同一 API 两个后端。这是 MoonBit 多后端项目组织 FFI 的标准范式（见 G18）。
- 语法本身是独立的 tree-sitter grammar（C/JS），通过 `moon add` 引入对应的 MoonBit 绑定包。
- **适用**：需要成熟现成语法（JSON/YAML/Markdown/SQL/多语言高亮）、或要与编辑器生态共用语法时。
- **不适用**：需要精确错误信息、需要语言特有语义、或要控制 CST 形状时（tree-sitter 的树形状由 grammar 决定，MoonBit 侧只能消费）。

## 4. 增量解析与 CST

### 4.1 `seam`：语言无关的 CST

位置：`ecosystem/dowdiness/seam`（13 个 `.mbt`，1,744 行）。

- `CstNode` / `SyntaxNode` / `TreeBuilder` / `Event` / `NodeInterner` / `Hash`。
- 核心思想：解析器产出事件流（token、start、finish），由 `TreeBuilder` 组装成带绿色/红色节点的无损 CST，节点用 interner 去重，便于增量复用。
- 这是 tree-sitter 的「绿色树」思想在 MoonBit 里的最小实现，非常适合做 XLang 的 CST 层。

### 4.2 `loom`：增量解析框架

位置：`ecosystem/dowdiness/loom`（核心 14,646 行）。

- 一个 `Language[T, K]` 值描述一门语言：`Lexer[T]`（`Stateless` / `Stateful` / `Batch`）+ `SyntaxContext[T, K]` 上的递归下降 + token/syntax-kind traits。
- 已有文法样例：JSON、Markdown、MoonBit、CSS、HTML、JSX、Lambda。
- 错误恢复、无损 CST、reactive projection（`Input`/`Derived` cell，来自 `dowdiness/incr`）、诊断渲染都已具备。
- **对 XLang 的意义**：如果目标是「编辑器里的 XLang 增量解析」，loom 的架构就是参考实现；如果只是批处理编译，直接用官方 `parser` 的手写 + yacc 组合更简单。

## 5. 对 XLang 移植的含义

各子包的文件数、Java 行数与移植难度见 [xlang-porting.md](xlang-porting.md) §2（单一 owner，本文不重复）。

建议的移植顺序（详见 `xlang-porting.md`）：

1. **纯算法层**：`delta`（1.2k）、`scope`（1.1k）、`xpath`（1.8k）、`expr`（3k）——不依赖解析器，最快能用。
2. **AST 子集 + exec**：从 `ast/` 中取表达式/语句节点，把 `exec/` 的 `Executable` 层次改成 MoonBit enum + match。
3. **解析层**：用 moonyacc 或手写 RD 重写 `parse/`（ANTLR 文法 → MoonBit）。
4. **元模型**：`xdef` / `xmeta`。

## 6. 决策清单

- 需要精确错误恢复、增量、或语言特有语义 → **手写递归下降 + `lexscan` 词法**（参考 core/json、official/parser handrolled）。
- 文法稳定、想要生成器和 CST → **moonyacc**（参考 official/parser yacc_parser）。
- 已有成熟语法、只为消费 → **tree-sitter 绑定**。
- 编辑器场景、要增量 → **seam + loom** 架构。
- 文档格式（XML/Excel/PDF）→ 字符/字节 pull parser + 原规范的一致性测试（参考 xml-mbt 的 W3C 套件）。

## 7. 证据索引

| 主题 | 路径 |
| --- | --- |
| JSON 解析器 | `~/ai/moonbit/official/core/json/{lex_main,parse}.mbt` |
| XML 解析器 | `~/ai/moonbit/community/xml-mbt/src/{reader,types}.mbt` |
| 官方语言解析器 | `~/ai/moonbit/official/parser/README.md`、`handrolled_parser/`、`yacc_parser/`、`untyped_cst/`、`syntax/` |
| 词法生成器 | `~/ai/moonbit/official/moonlex/` |
| LR(1) 生成器 | `~/ai/moonbit/official/moonyacc/` |
| tree-sitter 绑定 | `~/ai/moonbit/official/moonbit-tree-sitter/README.md` |
| 增量 CST | `~/ai/moonbit/ecosystem/dowdiness/seam/` |
| 增量框架 | `~/ai/moonbit/ecosystem/dowdiness/loom/README.md` |
| XLang 规模 | `nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/`（外部仓库 `~/app/nop-entropy`） |
