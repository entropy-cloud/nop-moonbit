# porting_verify/lang_frontend

`docs/moonbit-guide/07-porting-difficulties/nop-platform/06-language-frontend.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的 lexer/enum AST/RD parser/求值器主干与错误恢复语义（坏语句记 1 个错误、恢复到 ';'、后续语句仍求值）。
- 缺口：无（文档给的 7 个覆盖点全部入测）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/lang_frontend`；`moon test --target all -p …`（2026-12-26 实测 7/7 × 四后端，exit 0）。
