# 端到端解析器 walkthrough（可运行）

> 何时读我：第一次在 MoonBit 写完整解析器，或想知道“词法 → 语法 → AST → 求值”在一个真实包里长什么样。
> 代码：`examples/parser_walkthrough/parser.mbt`（约 200 行，含 2 个通过的测试）。运行：`moon test examples/parser_walkthrough`。

## 1. 目标语言

```
expr   := term (('+' | '-') term)*
term   := atom (('*' | '/') atom)*
atom   := NUMBER | '(' expr ')'
```

一个只有整数四则运算和括号的表达式语言。它足够小，但覆盖了解析器的全部关键结构：token、lookahead、递归下降、优先级、错误类型、AST 求值。

## 2. 五层结构

| 层 | 代码 | 关键点 |
| --- | --- | --- |
| Token | `enum Token { Num(Int); Plus; ...; Eof }` | 用 `#derive(Debug, Eq)`；常量投影成 enum case |
| 错误 | `suberror ParseError { UnexpectedChar(UInt16, offset~ : Int); UnexpectedToken(Token); UnclosedParen(offset~ : Int) }` | 错误携带位置；标签字段 `offset~` |
| 词法 | `Lexer { src : StringView; mut pos : Int }` + `Lexer::next` | 跳过空白、读数字、识别符号、EOF；失败 `raise` |
| 语法 | `Parser { lexer; mut lookahead }` + `expr/term/atom` | 单 token lookahead 的递归下降 |
| AST/求值 | `enum Ast { Lit(Int32); Bin(op~, left~, right~) }` + `eval` | 模式匹配 + 除零 `raise Failure` |

## 3. 逐层要点

### 词法（Lexer）

```moonbit
///|
fn Lexer::next(self : Lexer) -> Token raise ParseError {
  self.skip_spaces()
  if self.pos >= self.src.length() { return Eof }
  let c = self.src.unsafe_get(self.pos)
  self.pos = self.pos + 1
  match c {
    '0'..='9' => { /* 读多位数字 */ }
    '+' => Plus
    ...
    _ => raise ParseError::UnexpectedChar(c, offset=self.pos - 1)
  }
}
```

- `StringView` + 位置游标避免复制（G16）；`unsafe_get` 返回码元 `UInt16`（G15）。
- 字符字面量在 `UInt16` 上下文里自动重载，所以 `match c { '0'..='9' => ... }` 合法。
- 错误用 `raise`，不是异常（G8）。

### 语法（递归下降 + 优先级）

```moonbit
///|
fn Parser::expr(self : Parser) -> Ast raise ParseError {
  let mut left = self.term()
  while self.lookahead is (Plus | Minus) {
    let op = self.advance()
    let right = self.term()
    left = Bin(op~, left~, right~)
  }
  left
}
```

- `lookahead` 是一个 token 的预读；`advance` 推进。
- 优先级靠函数分层：`expr` 调 `term`，`term` 调 `atom`。
- `while cond is Pattern` 是 MoonBit 的惯用写法；注意 `is ... as x` 在 `while` 条件里可能不被支持，需要绑定就先 `let` 再判断。

### AST 与求值

```moonbit
///|
pub fn eval(ast : Ast) -> Int32 raise {
  match ast {
    Lit(n) => n
    Bin(op~, left~, right~) => {
      let l = eval(left)
      let r = eval(right)
      match op { Plus => l + r; ...; Slash => if r == 0 { raise Failure("division by zero") } else { l / r } }
    }
  }
}
```

- `match` 必须穷尽（编译器强制）。
- 错误可以 `raise` 而不声明具体类型（默认 `Error`）。

## 4. 测试

`examples/parser_walkthrough/parser.mbt` 里的两个测试：

- 正常：`1+2*3 = 7`、`(1+2)*3 = 9`、`10 - 4 / 2 = 8`。
- 错误：`(1+2` → `UnclosedParen`，`1+` → `UnexpectedToken(Eof)`，`1 $ 2` → `UnexpectedChar`。

错误测试的配方是 `try ... catch { pattern => ... } noraise { _ => fail(...) }`。

## 5. 从最小实现到生产解析器

按顺序加：

1. **更好的错误**：错误里放 Span（起止偏移 + 行列），而不是单个 offset。
2. **错误恢复**：同步集 + 错误节点（见 [cst-and-incremental](cst-and-incremental.md)）。
3. **CST**：保留 token/trivia，再降级成 AST。
4. **用 `lexscan` 替代手写词法**：正则 DFA（参考 `~/ai/moonbit/official/core/json/lex_main.mbt`）。
5. **更复杂的文法**：用 moonyacc（见 [parser-generators](parser-generators.md)）或继续手写。
6. **增量**：seam/loom 的事件流模型。

## 6. 这个例子示范的 MoonBit 特性

- `enum` 带 payload、`#derive(Debug, Eq)`。
- `suberror` + 标签字段 + `raise`。
- `struct` + `mut` 字段 + 方法 `Lexer::next`。
- `match` 穷尽性、范围模式、`while ... is ...`。
- `StringView` 与码元处理。
- 黑盒/内联测试与 `try/catch/noraise`。

## 7. 证据

- 代码：`examples/parser_walkthrough/parser.mbt`（`moon test examples/parser_walkthrough` → 2 passed）
- 更完整的真实实现：`~/ai/moonbit/official/parser/`（手写 LL(k) + moonyacc）
- 词法正则化：`~/ai/moonbit/official/core/json/lex_main.mbt`
