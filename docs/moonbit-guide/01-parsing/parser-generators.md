# Parser Generators：moonlex 与 moonyacc

> 何时读我：想用生成器而不是手写词法/语法、要从 ANTLR 迁移、或需要 LR(1) 的可诊断解析器时。
> 证据：`~/ai/moonbit/official/moonlex/`（`main.mbt`、`tests/jsonlexer/jsonlexer.mbtx`、`tests/bytes_unicode_test/bytes.mbtx`）、`~/ai/moonbit/official/moonyacc/`（`README.md`、`~/ai/moonbit/official/moonyacc/doc/MANUAL.md`、`tests/calc_test/calc.mbty`）。`[S]` 源码/文档。

## 1. 什么时候用生成器

| 情况 | 建议 |
| --- | --- |
| 文法稳定、想要表驱动/LR 诊断、要 CST | moonyacc |
| 只需要正则级词法、想复用 DFA | moonlex |
| 文法有明显歧义、需要精确错误恢复、增量 | 手写递归下降（见 [parser-landscape](parser-landscape.md)） |
| 复用现成语言语法 | tree-sitter 绑定 |

MoonBit 官方解析器（`official/parser`）同时保留了手写 LL(k) 与 moonyacc 生成的 LR(1)，说明两者可以并存、互为对照。

## 2. moonlex（词法生成器）

输入是 `.mbtx` 文件：一个头部代码块 + 一个或多个 `rule`。规则体用 `parse { pattern => action }`。

```moonbit
// 头部：定义 token 类型、错误类型（会被原样嵌入生成文件）
{
priv enum Token {
  WHITESPACE
  NUMBER(String)
  LBRACE
}

pub suberror LexError {
  EndOfFile
  Unrecognized(String)
}
}

// 规则：参数是 lexbuf，返回 token，可 raise
rule token[T : @lexbuf.IStringLexbuf] (lexbuf : T) -> Token raise LexError {
  parse {
    [' ' '\t' '\r' '\n'] => { WHITESPACE }
    ('-'? ('0' | ['1'-'9'] ['0'-'9']*)) as t => { NUMBER(t) }
    '{' => { LBRACE }
    "" => { raise(EndOfFile) }        // "" 匹配 EOF
    _ as t => { raise(Unrecognized(String::make(1, t))) }
  }
}
```

要点 `[S]`：

- pattern 是 MoonBit 的正则语法：字符 `'a'`、字符类 `['a'-'z']`、字符串 `"true"`、组合 `? * + |`、捕获 `as t`、通配 `_`、EOF `""`。
- 可以调用外部函数（例如在字符串分支里继续读 lexbuf）。
- 生成代码通过 `dev_build(rule: ..., input: "...mbtx", output: "...mbt")` 集成到构建（见官方 `tests/*/moon.pkg`）。
- CLI：`moon run --target wasm <moonlex> -- --code-unit 1 --default-encoding utf8 input.mbtx -o output.mbt`（`--code-unit 1|2|4`、`--default-encoding ascii|latin1|utf8|utf16`）。

## 3. moonyacc（LR(1) 解析器生成器）

输入是 ocamlyacc 风格的 `.mbty`：

```text
%derive<Debug> Token
%derive<Debug> ParseError
%position<Int>
%start start

%token EOF
%token<Int> NUMBER
%token PLUS "+"

%type<Int> start
%type<Int> add

%%

start:
  | add EOF                 { $1 }

add:
  | lhs=add "+" rhs=NUMBER  { lhs + rhs }
  | NUMBER                  { $1 }
```

要点 `[S]`：

- 声明：`%token`（可带 payload 类型与字符串别名）、`%type<...>`、`%start`、`%position`、`%derive<...>`。
- 语义动作是 MoonBit 代码：可以用 `$1` 位置引用，也可以 `lhs=add` 命名绑定。
- 支持 inline 规则与参数化规则；注释支持 `//`、`(* *)`、`/* */`。
- **目前不支持错误恢复**（`MANUAL.md` 明确写着）→ 需要错误恢复时只能手写或后处理。
- 多种后端：`code`（默认）、`direct`、`table`、压缩表；`direct` 支持 `-O1`/`-O2`。
- 支持 expected-token 诊断、source map、JSON CST 输出。
- 运行：`moon run --target wasm . -- --backend direct grammar.mbty`（在 moonyacc 源码目录），或发布版 `moonx moonbitlang/yacc -- ...`。

## 4. 接入 MoonBit 项目

1. 把生成器作为构建依赖或在开发时生成，把生成的 `.mbt` 放进目标包。
2. 生成文件也要有 `moon.pkg` 的包上下文（放在哪个目录就属于哪个包）。
3. 在 `moon.pkg` 里导入 token/AST 所在包。
4. 生成产物不要手改；改动应回到 `.mbtx`/`.mbty`。
5. CI 里最好校验“生成结果可复现”：重新生成后 `git diff --exit-code`。

## 5. 从 ANTLR 迁移（XLang）

`nop-xlang` 的文法是 ANTLR4（`XLangLexer.g4` 825 行、`XLangParser.g4` 646 行、`XLangCommon.g4` 130 行、`XLangTypeSystem.g4` 328 行）。

| ANTLR | MoonBit |
| --- | --- |
| lexer 规则（正则级） | moonlex `.mbtx` 的 pattern，或 `lexscan` |
| parser 规则（ALL(*)） | moonyacc（若能改成 LR(1)）或手写 RD |
| `@header` / 成员代码 | moonlex 头部代码块 / MoonBit 普通函数 |
| 语义谓词 `{...}?` | 手写 RD 更容易；生成器不支持任意谓词 |
| 错误恢复 | moonyacc 不支持 → 手写或在 CST 层恢复 |
| AST 构造 visitor | 生成动作里直接构造 MoonBit enum |

建议：先用 moonyacc 试译一个子文法（表达式/类型），统计冲突；冲突多就回到手写 RD，词法仍可用 moonlex 或 `lexscan`。

## 6. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 手改生成文件 | 改 `.mbtx`/`.mbty` 后重新生成 |
| 指望 moonyacc 自动错误恢复 | 手写恢复或换手写解析器 |
| 把 ANTLR 谓词直接搬进生成器 | 谓词逻辑放手写解析器 |
| 生成文件放进错误目录 | 它属于放置目录的包 |
| 忘记 `%type` / `%start` | 按文法声明补全 |
| 用生成器做需要增量的编辑器解析 | 选 CST/增量方案 |

## 7. 决策清单

- 文法是否 LALR/LR(1)？→ moonyacc。
- 只需要词法？→ moonlex 或 `lexscan`。
- 需要错误恢复/增量/语义谓词？→ 手写 RD。
- 从 ANTLR 迁移？→ 先试译子文法，再决定。
- 生成物可复现吗？→ CI 重新生成并 diff。

## 8. 证据

- `~/ai/moonbit/official/moonlex/{main.mbt,README.md}`、`tests/jsonlexer/jsonlexer.mbtx`、`tests/bytes_unicode_test/bytes.mbtx`
- `~/ai/moonbit/official/moonyacc/{README.md,doc/MANUAL.md}`、`tests/calc_test/calc.mbty`
- 官方解析器的双实现：`~/ai/moonbit/official/parser/README.md`
