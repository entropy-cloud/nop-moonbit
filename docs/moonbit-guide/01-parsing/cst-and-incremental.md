# CST、错误恢复与增量解析

> 何时读我：要保留原始文本（格式化器/诊断/编辑器）、要实现错误恢复、或要做“编辑后只重解析局部”的增量解析时；也是把 XLang/Flux 的解析结果接到编辑器或 IDE 之前的必读。
> 证据：`~/ai/moonbit/ecosystem/dowdiness/seam/`（源码）、`~/ai/moonbit/ecosystem/dowdiness/loom/`（README + core）、`~/ai/moonbit/official/parser/untyped_cst/`。`[S]` 源码/文档。

## 1. AST 与 CST 的区别

| | AST | CST（具体语法树） |
| --- | --- | --- |
| 内容 | 语义节点 | 每个 token、空白、注释、错误叶都保留 |
| 用途 | 编译、求值 | 格式化、诊断、编辑器、增量 |
| 可逆 | 丢失原文 | 可无损还原源码 |
| 变化 | 语义变则树变 | 编辑局部只影响局部 |

移植 XLang 时：**编译/求值用 AST；编辑器/格式化/错误恢复用 CST**。两者可以共用一套 kind 定义。

## 2. 绿色树模型（rowan / tree-sitter 血统）

`seam`（`~/ai/moonbit/ecosystem/dowdiness/seam`，1,744 行）是 MoonBit 里最小的语言无关 CST：

- `RawKind(Int)`：语言自定义 kind enum 与数字互转（`to_raw`/`from_raw`）。
- `CstToken { kind, text, hash }`：叶节点；`hash` 在构造时缓存，`Eq` 先比 hash 再比 kind/text。
- `CstNode` / `SyntaxNode`：内部节点与红树视图。
- `TreeBuilder` + `Event`：解析器产出事件流（start/finish/token/error），由 builder 组装成树。
- `NodeInterner`：节点去重，让相同子树共享，增量时可直接复用。

要点：**解析器不直接建树**，而是产出一串事件；建树与复用是独立的一层。这让同一份 parser 既能一次性建树，也能增量重建。

## 3. 增量解析（loom 的模型）

`loom`（`~/ai/moonbit/ecosystem/dowdiness/loom`，核心 14,646 行）把增量解析抽成：

```moonbit
// 概念签名（来自 loom README）
let parser = @loom.Parser(src, language)
let snap = parser.apply_changes(change_set)   // 返回 ParseSnapshot
snap.source        // 与树/诊断同一 revision
snap.reuse_count   // 复用了多少子树
parser.replace_source(new_source)             // 没有 ChangeSet 时
language.parse_once(source)                   // 一次性解析
```

关键设计 `[S]`：

- `Language[T, K]`：一个值描述一门语言（lexer + parser + kind traits）。
- `Lexer[T]`：`Stateless` / `Stateful` / `Batch` 三种（例如 Markdown 需要行首状态，MoonBit 有零宽 ASI token 用 Batch）。
- `text_change.ChangeSet`：编辑集（start/end/text），由 `@text_change` 包表示。
- `reuse_threshold`：编辑跨度小于阈值时子树可复用。
- `ParseSnapshot`：source / syntax tree / diagnostics 绑定同一 revision；实现 `@diagnostic.SourceResolver`。
- `ReactiveParser`：与 `dowdiness/incr` 的 `Input`/`Derived` cell 连接，做响应式投影。
- 错误恢复：parser 在 `SyntaxContext` 上恢复，诊断进 snapshot；grammar 样例（JSON/Markdown/MoonBit/CSS/HTML/JSX/Lambda）都有恢复策略。

## 4. 错误恢复的常用策略

1. **同步集（sync set）**：遇到错误时跳到下一个可确定的 token（`}`、`;`、EOF）。
2. **错误叶（error leaf）**：把无法解析的区间作为一个 `Error` 节点放进 CST，不中断整体。
3. **插入/删除修复**：缺失 `)` 时插入零宽 token；多余的 token 包成错误节点。
4. **最大错误数/深度**：防止病态输入无限恢复。

`official/parser/handrolled_parser` 是 MoonBit 自己的 LL(k) + 错误恢复实现，可作参照。

## 5. 在 MoonBit 里实现的注意点

- kind 用 `enum` + `RawKind` 互转；token 用 `struct`（不可变，缓存 hash）。
- 树节点用 `enum { Token(CstToken); Node(kind, Array[CstNode]) }` 或 arena（`Array[NodeData]` + 索引）。
- 复用依赖结构哈希：`#derive(Hash, Eq)` 或手写稳定 hash（seam 的做法）。
- `Map` 保持插入顺序，适合诊断/属性。
- 性能：避免每层都复制数组；用 `Array` 构建后冻结。
- 后端：增量逻辑是纯计算，wasm/js/native 都能跑；编辑器宿主负责 UI。

## 6. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 把 CST 当 AST 直接求值 | CST 只做无损/增量，求值前转 AST |
| 解析器里边解析边建树 | 事件流 + TreeBuilder，便于复用与测试 |
| 用 `String` 拼接做增量 | 用 `ChangeSet` + 偏移映射 |
| 忽略 revision 一致性 | snapshot 绑定同一 revision 的 source/tree/diagnostics |
| 错误恢复无限循环 | 同步集 + 最大错误数 |
| 假设所有语言 lexer 无状态 | 需要时用 Stateful/Batch |

## 7. 决策清单

- 需要格式化/保留注释/编辑器集成吗？→ CST。
- 只需要编译/求值吗？→ AST（或 CST + AST 两阶段）。
- 需要每次编辑增量吗？→ 事件流 + interner + ChangeSet。
- 错误要一次报多个吗？→ 错误叶 + 同步集。
- 要接响应式 UI 吗？→ `ReactiveParser` 的 Input/Derived 模型。

## 8. 证据

- `~/ai/moonbit/ecosystem/dowdiness/seam/{cst_node,syntax_node,event,interner}.mbt`
- `~/ai/moonbit/ecosystem/dowdiness/loom/core/loom/README.mbt.md`
- `~/ai/moonbit/official/parser/untyped_cst/`、`handrolled_parser/`
- 解析器全景：`docs/moonbit-guide/01-parsing/parser-landscape.md`
