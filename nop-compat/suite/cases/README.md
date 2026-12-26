# nop-compat suite/cases/

active cases 区：只放完整（input+expected 可验证）的 active case，按 `<surface>/<feature>/<scenario>/` 组织，目录路径与 case ID 一一对应；case.json 的可选 `profile`（`login` 运行时登录绑定 / `excludePointers` 双侧剔除指针，理由记 case `checks/README`）只承载声明式执行口径，token 等运行时值绝不写入本目录。职责与组织规则见 `docs/architecture/nop-compat-suite.md` §3.1。
