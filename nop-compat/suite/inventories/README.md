# nop-compat/suite/inventories/

固定 Nop commit 的**全量内置模型/DSL 清单**目录（来源路径 + SHA-256 对账），由 `docs/roadmaps/nop-compat-suite-roadmap.md` WI14 交付；当前为磁盘骨架占位，尚无清单文件。

- 契约：`docs/architecture/nop-compat-suite.md` §3.1（`inventories/` 目录职责）与 §2.2（`nop-compat-suite` 资源模块清单）；兼容门槛：`docs/architecture/nop-compatibility-scope.md` §4.5。
- 内容要求：从固定 Nop commit 生成全部内置 `*.orm.xml` 及其引用的 xdef/xmeta/字典/常量等模型资源清单（不得只挑样例），以及其他按支持面内置 DSL/模型/模板/配置文件清单；清单缺失/哈希不符即验证失败。
