# nop-compat/tools/

孵化期套件校验工具区（**incubation tooling**，非套件语料）：

- `validate-suite.mjs`：`nop-compat/suite/` 语料校验器（严格 JSON 解析诊断、suite.json/case.json 结构校验、ID↔目录一致性、路径不逃逸、文件存在性、cases↔注册清单双向一致性、`suiteDigest` 计算与校验、`--report` 报告校验模式）。用法见脚本头部注释。
- `validate-suite.test.mjs`：`node --test` 自测（夹具在临时目录构造，不写入 `suite/cases/`）。

**定位与迁移归属**：本目录是孵化期治理工具，归属 `nop-moonbit` 仓；`suite/` 保持纯资源（严格 JSON 元数据 + 原格式 input/expected/checks），不含任何工具代码。迁移到 `nop-entropy` 时（roadmap WI20），本工具不随 `nop-compat-suite` 资源模块迁入——其校验语义由 `nop-compat-core`（Java 侧 schema 校验/模型加载）接管，本脚本仅服务孵化期 `nop-moonbit` CI 门禁。格式规范以 `docs/architecture/nop-compat-suite.md` §3.1/§4/§5/§7 与 `suite/schema/*.json`（draft-07 规范文档）为准。
