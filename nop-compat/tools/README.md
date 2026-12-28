# nop-compat/tools/

孵化期套件校验工具区（**incubation tooling**，非套件语料）：

- `validate-suite.mjs`：`nop-compat/suite/` 语料校验器（严格 JSON 解析诊断、suite.json/case.json 结构校验、ID↔目录一致性、路径不逃逸、文件存在性、cases↔注册清单双向一致性、`suiteDigest` 计算与校验、`--report` 报告校验模式）。用法见脚本头部注释。
- `validate-suite.test.mjs`：`node --test` 自测（夹具在临时目录构造，不写入 `suite/cases/`）。
- `embed-suite.mjs`：`EmbedTable` 生成器；追加 `--matrix <file>` 模式——改为输出轻量 `RegistryTable`（suiteVersion + suiteDigest + case IDs + 端口支持矩阵 JSON 原文）到 `nop-compat/runner/registry_generated.mbt`（生成物已入库，regenerate never hand-edit；`ci-report.sh` 每次再生同步检查）。
- `check-support-matrix.mjs` + `check-support-matrix.test.mjs`：端口支持矩阵校验器（schema/suiteVersion、声明词汇 pass|not-run + reason 规则、surface/override 悬空、moonbit 全覆盖）+ 报告↔矩阵↔registry 交叉校验（`--report`：ID 集合双向一致、计数/聚合、not-run 词汇、矩阵声明匹配）；负例自测齐全。
- `reconcile-model-families.mjs`：内置模型清单 49 family **三方对账守卫**（WI1，model-compat）——inventory 族声明（`suite/inventories/nop-builtin-models.json` `families[]`）↔ runner 处置表（直接解析 `runner/model_inventory_data.mbt` 内嵌 JSON 单载体，one fact one surface）↔ nopDir 可检出资源逐族重数（src/build 拆分=`target`/`_tmp` 路径段规则）三方闭包；未知 family 双向 fail-closed 非零 exit（裁决⑤）；构建副本=parity WI3 裁决登记 carrier（parity-wi4），不重审不重算。`model-family-guards.test.mjs` `node --test` 自测（临时夹具：三方绿、双向未知 family、计数漂移、缺文件、out-of-scope carrier 规则、哈希面 pin 漂移归因负例）。
- `check-model-hashes.mjs`：可检出子集**逐项 sha256 对账守卫**（WI1，model-compat）——对账基线=镜像自身声明（inventory 逐 item `sha256`）+ nopDir src 首类源逐项重算核对；nopDir HEAD 在 pin 时任何 mismatch=exit 1；HEAD 漂移=mismatch 按 parity WI3 裁决⑦归因登记 carrier parity-wi4、逐文件点名报告 exit 0（移动 HEAD 非锁定面）；src item 缺失恒 exit 1；构建副本不参与重算断言（裁决⑥）。
- `ci-report.sh`：本地全链 CI 报告夹具（validate-suite 语料 + 工具自测 + embed 再生同步 + 矩阵校验 + `moon test -p runner --target all` + `moon run nop-compat/report-cli` 报告捕获/校验 + `nop-compat/reports/latest.json` 汇总固化 + 总量打印；`--self-test` 以坏夹具要求全部拒绝）；GitHub workflow 以 `.github/workflows/nop-compat-report.yml.disabled` 模板落位（ISS-0042 remote 未接，不启用）。

**定位与迁移归属**：本目录是孵化期治理工具，归属 `nop-moonbit` 仓；`suite/` 保持纯资源（严格 JSON 元数据 + 原格式 input/expected/checks），不含任何工具代码。迁移到 `nop-entropy` 时（roadmap WI20），本工具不随 `nop-compat-suite` 资源模块迁入——其校验语义由 `nop-compat-core`（Java 侧 schema 校验/模型加载）接管，本脚本仅服务孵化期 `nop-moonbit` CI 门禁。格式规范以 `docs/architecture/nop-compat-suite.md` §3.1/§4/§5/§7 与 `suite/schema/*.json`（draft-07 规范文档）为准。
