# porting_verify/cep_shadow

`docs/moonbit-guide/07-porting-difficulties/nop-app-iot/03-cep-rule-shadow.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。
- 重建依据：文档 §5 的窗口边界（整数除法纪元）、滑动覆盖集、事件时间聚合、三模式判定、影子 merge/版本冲突/观察者注入、限流管线。
- 缺口：原 scratch 为独立 moon 模块，入库后统一为根模块包（Phase 5 Decision）；管线编排以 size=slide 滚窗口承载（滑动覆盖集已由 covering_windows 单测承载）；「短任务失败取消同伴」取消语义未入测。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/cep_shadow`；`moon test --target all -p …`（2026-12-26 实测 7/7 × 四后端，exit 0）。
