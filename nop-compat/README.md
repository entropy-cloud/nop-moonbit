# nop-compat — Nop 兼容性测试套件（孵化中）

本目录是 Nop 平台兼容性测试套件在 `nop-moonbit` 的**孵化托管位置**。套件成熟后迁移到 `nop-entropy` 平台仓库的 `nop-compat` Maven 模块组；在迁移完成前，本目录是套件语料的 canonical 来源。

## 目标

- 通过 Nop 兼容性 = 在声明支持的外部界面/DSL 子集上，通过固定版本套件的全部 active cases。
- 套件是持续演进的活资产：任何被认定需要兼容的外部行为/测试都整理成套件格式持续加入并优化。
- 只覆盖外部可见行为（HTTP/REST/GraphQL/RPC、加载的 DSL/模型/模板/配置文件、持久化与交换格式等），不测试 `XNode`/AST/内部类方法 API；内部单测不要求 Nop 对照。

## 当前状态

**当前基线（WI13）**：`suite/suite.json` **v0.5.0**（48 active case：dsl/xdef 4 + xdsl 2 + xmeta 2 + xpl 3、graphql/Query 7、http/REST 9、rpc/jsonrpc 5、config/bootstrap 4、cli/convert 4 + cli/db-migration 1、storage/entity-storage 5；14 份 driver 契约：dsl xdef/xdsl/xmeta/xlang/xpl/orm/api-model、graphql/Query、http/REST、rpc/jsonrpc、config/bootstrap、cli/convert、cli/db-migration、storage/entity-storage（rpc/px 口径记于 WI9 日志，未注册 contract 条目）；digest `4343e8559aea4c99e9dbc129b2a9e8e6d8fcdfa3dfecc7a284c263b02199e89e`）；recorder 通道（cli/http/rpc→http、config→config driver、**cli convert/genmigration → cli driver 双 jar pin（kernel-cli + quarkus nop-cli）、storage → http 通道 + 单 case 有序步骤 declarative bindings（query./body./bearer params 形态）**）；`nop-record-verify` 48 case 全 pass（Nop commit `799ecd1e4fc9`；WI12 录制时代 digest 语义证据 + 语料字节级重落地，见 runner/support-matrix.json 证据注记）；MoonBit adapter 48 case 全部 not-run(missing-capability)，由支持矩阵 `runner/support-matrix.json` 矩阵驱动派生（runner_tests.mbt + registry_generated.mbt 固化矩阵↔registry 一致性）；报告经专用入口 `report-cli/` 输出 `nop-compat-report/1`，由 `tools/ci-report.sh` 捕获/校验/固化到 `reports/latest.json`。
- 套件格式 v1 已冻结：`suite/schema/{suite-1,case-1,report-1}.json`（JSON Schema draft-07 规范文档）、`suite/suite.json`（v0.1.1，surface 全集、comparator 目录、2 个 driver 契约条目、cases 注册清单、`suite.json` 内容摘要）、孵化期校验器 `tools/validate-suite.mjs`（严格 JSON 诊断 + 结构/ID/路径/摘要校验 + `--test` 自测）已落地；runner 核心（M1-WI3）已落地：`runner/` 单包 MoonBit 实现（suite/case 解析校验、四 comparator 含词面精确数值、8 类断言 + JSON Pointer、report 模型、driver/FsReader SPI、embed 表装载校验，57 例四后端单测，含 WI4 首批 2 case 的 not-run(missing-capability) 行为固化）+ `tools/embed-suite.mjs` 生成器；孵化期 Nop 参考 record/verify 工具（M1-WI4）已落地：`recorder/nop/`（record 只写 staging、verify 只读跑 Nop 基线，操作手册见其 README）；首批 2 个 active case 已落位：`dsl:xdef#extends-basic`、`graphql:Query#introspection-auth-gate`（Nop 基线 verify 全 pass；MoonBit adapter 侧按 WI4 裁决为 not-run(missing-capability)，归后续 roadmap 实现能力）。
- 设计/契约：见 `docs/architecture/nop-compat-suite.md`（格式、子模块/目录、record/verify、迁移）。
- 兼容范围：`docs/architecture/nop-compatibility-scope.md`。
- 使用/贡献/审核流程：`docs/architecture/nop-compatibility-and-parity-testing.md`。
- 执行路线：`docs/roadmaps/nop-compat-suite-roadmap.md`。
- 隔离边界：`nop-compat/` 是测试资产，不是发布 module——不进入根 `moon.work`/`modules/` 的 `nop-*` 发布 module 清单，不随其发布；canonical 归属以本目录 README 与根 README 声明为准。

## 孵化期目录

```text
nop-compat/
├── README.md       # 本文件
├── suite/          # 语言中立套件资源（未来 nop-compat-suite）：suite.json v0.5.0、schema/{suite-1,case-1,report-1}.json、48 个 active case + 14 份 driver 契约已落位
│   ├── schema/     # JSON Schema draft-07 规范文档（WI2 冻结：suite/case/report）
│   ├── drivers/    # per-surface/feature driver 语义契约（dsl 7 份、graphql/Query、http/REST、rpc 2 份、config/bootstrap、cli/convert、cli/db-migration、storage/entity-storage 已落位；format/protocol 归 WI14+）
│   ├── inventories/ # 固定 Nop commit 内置模型/DSL 全量清单（WI14 交付）
│   ├── cases/      # active cases 区（dsl/{xdef,xdsl,xmeta,xpl}、graphql/Query、http/REST、rpc/jsonrpc、config/bootstrap、cli/{convert,db-migration}、storage/entity-storage）
│   └── templates/case/ # 新 case 空白模板区（格式指针已更新，模板实体按需复制手写）
├── tools/          # 孵化期套件校验工具（validate-suite 校验器 + embed-suite 表生成器 + 支持矩阵/报告校验器 + ci-report.sh 本地全链夹具 + 自测；不随语料迁入 Nop，见其 README）
├── runner/         # MoonBit 侧 suite runner 核心（解析/comparator/断言/report/SPI/embed 校验已落地；support-matrix.json 端口支持矩阵 + registry_generated.mbt 嵌入表驱动逐 case 报告派生；外部边界 adapter 归后续 WI；48 case 为 not-run(missing-capability) 矩阵固化；不随 corpus 迁入 Nop）
├── report-cli/     # runner 专用机器可读报告入口（moon run 输出 nop-compat-report/1 JSON，矩阵驱动；不依赖 moon test stdout）
├── reports/        # CI 报告产物（latest.json committed 汇总；runs/ 明细 gitignored；owner doc §3.3/§7）
└── recorder/nop/   # 孵化期临时 Nop 参考 record/verify 工具（已落地：record 只写 staging / verify 只读出 nop-compat-report/1 报告；用法与 record→审核→锁定流程见其 README；迁移后由 nop-compat-nop 接管）

```

迁移目标与每个子目录/子模块的职责以 `docs/architecture/nop-compat-suite.md` 为准。
