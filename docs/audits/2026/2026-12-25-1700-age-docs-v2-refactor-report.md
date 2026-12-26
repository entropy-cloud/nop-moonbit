# AGE 0.2 文档结构重构执行报告（2026-12-25）

> 隐私边界：不在本仓（或其他项目）汇总其他检出的名称、路径、清单或提交 sha。每个受影响项目自身的迁移记录只写入该项目自己的 `docs/logs/2026/12-25.md`；提交 sha 也只在各项目自己的 `git log` 查询。

## 范围与结果

- AGE 模板与全部 AGE 主分支检出（34 个根，含模板与 1 个初始 unborn main 检出）完成文档分类法迁移；初始 unborn main 合并为一个初始提交。
- 所有非主分支 worktree / feature 检出按分支规则跳过、未修改（合并回主分支后自然继承布局）。
- 平台型检出的内部 `ai-dev/` 文档根完成 AGE 0.2 分类映射（issues/handbook/registries/generated/age-guides + README/AGENTS 路由）；其既有对外 `docs/` 与 `docs-for-ai/` 保持零 diff。非主分支平台检出跳过。
- 迁移范围含 AGE 指南与契约、handbook 命名、issues 与机器台账规则、版本 `AGE_VERSION` 0.2.0、origin schema 2 兼容、迁移工具与验证；各项目自己的日志记录其本仓迁移。

## 验证（本仓范围）

- 本仓文档门禁：`check-doc-references` exit 0（155 active docs）；`check-doc-timeliness` exit 0（59 docs）；`check-docs-garbled` 诊断模式 exit 0。
- AGE 模板（其自身仓库）验证：聚焦 node --test 131 pass；eval test 23 pass；verify-consumer PASS；doc reference/timeliness/neutrality/garbled 门禁 exit 0。
- 其他检出：迁移工具/台账校验与文档门禁结果记录在对应项目自身的执行日志中；既有历史门禁失败仍按各项目原有基线处理。

## 边界与遗留

- 旧版遗留目录与项目自定义缺陷/数据台账按 fix-on-touch 保留，不批量搬迁；AGE 指南/AGENTS/index/skills/bugs README 层的旧 ledger 措辞已清理。
- 模板及其他并行工作区中的既有未提交改动不被夹带；各项目提交只包含本次迁移相关文件。
- 逐项目 commit 与已改/未改清单不跨项目汇总，仅在各自仓库的本地 git 历史与 `docs/logs/2026/12-25.md` 中可查。
