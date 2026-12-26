# porting_verify/serialization

`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的 Value↔JSON 双向编解码（整值保真/非整值 VStr 显式降级）、路径归一化、内存 VFS、租户前缀。
- 缺口：文档历史计数 10 个测试，入库包为 9 个（「100 组往返恒等」与「基础往返」合并覆盖 INV-S1 的两个面向，其余覆盖点一一对应）；`@json.parse` 按 2026-12-26 实测口径使用 `preserve_number_repr=true`（repr 存在，与文档 §5「repr=None」注记的实测时点不同）。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/serialization`；`moon test --target all -p …`（2026-12-26 实测 9/9 × 四后端，exit 0）。
