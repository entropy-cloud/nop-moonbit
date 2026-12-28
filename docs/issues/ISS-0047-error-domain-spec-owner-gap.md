# ISS-0047: nop-core error 域规范无 owner 落点

## 状态
open · 2026-12-28 · 来源：WI11 阶段 1 开放式审核 F-3 → WI26 对账裁决

## 问题
5 个 serialization 包 + nop-vfs 等 module 的 README 以「nop-core error 域规范」为契约锚点，但该规范无 owner 文本落点（nop-core/src/error 无 README/规范；naming doc 仅一行）。约定靠模仿传播。

## 对账裁决（WI26）
规范本体为设计工作，不在对账 WI 落。Owner 落点裁决 = `docs/architecture/` module boundaries 文档增「跨模块错误契约」节（suberror 形态/受检 raise/ErrCtx 同形桥接三约定），挂后续触及该域的 WI。

## 载体
module-boundaries 文档错误契约节（后续 WI）；本 issue 追踪直至落点成立。
