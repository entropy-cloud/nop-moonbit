# nop-compat/suite/inventories/

固定 Nop commit 的**全量内置模型/DSL 清单**目录（来源路径 + SHA-256 对账），WI14 起为实盘清单。

- 契约：`docs/architecture/nop-compat-suite.md` §3.1（`inventories/` 目录职责）与 §2.2（`nop-compat-suite` 资源模块清单）；兼容门槛：`docs/architecture/nop-compatibility-scope.md` §4.5。
- 清单文件：`nop-builtin-models.json`（格式 `nop-compat-inventory/1`）：`pinnedCommit`（Nop 参考 worktree HEAD）、`generatedAt`、`caliber`（内置边界/家族规则/引用边口径的声明）、`families`（逐家族计数）、`dialectRegistry`（声明方言注册表逐项分类：real-db（`requires` + `not-run(host-unavailable)`）vs default-base / capability-mixin / special-store / reverse-helper）、`items[]`（逐项 `path`（worktree 相对）+ `relPath`（vfs 相对）+ `family` + `sha256`，orm 项附静态引用边 `referencedEdges`（`x:extends` + `dict=` 首跳静态可检边，非传递闭包））。
- 「内置」边界（scope §4.5 / owner §3.1）：固定 Nop worktree 中所有 `_vfs` 路径段下的文件（含 `_delta` 覆盖模型与 `_vfs` 测试夹具、编译产物中的 `_vfs` 资源副本）；`_vfs` 之外的非 VFS 资源排除。
- 工具链：`nop-compat/tools/gen-inventory.mjs` 生成（只读 Nop worktree）；`nop-compat/tools/check-inventory.mjs` 守卫校验：先断言 `HEAD == pinnedCommit` 且被扫描路径在 `git status` 中干净（排除 `check-inventory.mjs` 内登记的并行工作流他人脏路径）再全量重算（路径集合/家族/SHA/引用边）比对；pin 漂移 exit 3，要求再生清单，绝不静默重算。
- 基线（WI14，pin `ec71fe49678583361769e4a70c4045d1625b5d80`）：items 11177、orm 171（全量，无样例裁剪）；每个 orm 模型由 `cases/cli/db-migration/orm-<slug>` gen-migration case 全量承载。
