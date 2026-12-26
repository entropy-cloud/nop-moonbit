# porting_verify/test_migration

`docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/05-test-migration.md` §5 的 [V] 验证包（2026-12-26 迁移入库）。

- 重建依据：文档 §5 的 compileNode 三类节点 + 静态折叠 + 模板编译容错（未闭合降级 static 回显）+ golden 向量（V1–V4、E1、F1/F2，溯源 flux template-exec.test.ts / formula-compiler.test.ts）+ 断言三件套。
- 缺口：表达式子集不含数组下标（V4 原文即标注为「去数组下标的简化投影」）；EVar 未定义投影 VUndef 为模板求值语义（渲染空串、`??` 兜底可达），E1 的成员访问抛错语义保持分类断言。
- 复跑：`moon check --deny-warn -p examples/prototypes/porting_verify/test_migration`；`moon test --target all -p …`（2026-12-26 实测 12/12 × 四后端（8 内联 + 4 黑盒自导入），exit 0）。
