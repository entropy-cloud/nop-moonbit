# porting_verify/expression_compiler

`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的 lexer（双字符长优先/字符串转义/小数）、9 层优先级 RD、13 变体 AST、求值器（短路返回左值/JS 提升/双空/成员/内置 IF·SUM·LEN）。
- 缺口：差分向量以 13 条正向（12 表驱动 + 1 独立）+ 5 条错误入库，少于文档记录的 26+4；文档 §4.2 的向量清单可按同规则机械增补（向量结构已表驱动）。求值错误向量的作用域约定见 diff_vectors_err 注释。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/expression_compiler`；`moon test --target all -p …`（2026-12-26 实测 11/11 × 四后端，exit 0）。
