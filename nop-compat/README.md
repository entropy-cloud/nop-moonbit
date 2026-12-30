# nop-compat — Nop 兼容性测试套件（只读镜像 + MoonBit adapter）

本目录是 Nop 平台兼容性测试套件在 `nop-moonbit` 的消费侧托管位置。套件语料的 canonical 来源已迁移至 `nop-entropy` 平台仓库的 `nop-compat` Maven 模块组；本目录承载 MoonBit runner/adapter、孵化期 recorder/report 工具，以及套件语料的**固定版本只读镜像**。

## Canonical 归属与只读镜像声明

- **Canonical**：`nop-entropy` 仓 `nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/`（分支 `feat/nop-compat-migration` @ commit `cc59fa9ab0`（tag `nop-compat-v1.1.0`；前序基点：WI4 Phase 2/3（含 round-2 重钉）`f26c21bd42`/`814066199f`/`8d1d72abfe`/`cc59fa9ab0`，更早 WI25 F5 `1bcb9c91f6…`），base `40c45224cbba1936ea9c4a4b7a6dd50eb7b3d052`；digest `65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1`，suiteVersion `1.1.0`）。语料演进在该仓按 SemVer 升版进行。
- **本仓 `nop-compat/suite/` = 固定版本（v1.1.0）只读镜像**：字节与 canonical 逐字节恒等，digest 锁定为 `65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1`（`validate-suite` 每次校验即重算该摘要）。**禁止在本仓新增/修改/删除 `suite/` 下任何文件**——任何语料变更（含本声明文件所在目录内的改动）都会破坏 digest 锁定；镜像升级 = 显式换钉（拉取新冻结字节 + digest 锁更新 + 门禁复跑）。
- 镜像只读声明落在本 README 而非 `suite/` 目录内新增声明文件：digest 算法覆盖 `suite/` 全目录（除 `suite.json` 外逐文件入摘要），在镜像目录内加文件即改变摘要，与零字节变化不变式冲突——这是显式裁决，非遗漏。
- **冻结 tag 锚（WI24 重锚）**：消费 tag `nop-compat-v1.0.0` 现锚定本仓交付 HEAD（含与本镜像逐字节恒等的语料，digest 即上值 `bbd87ae8…`）；原锚 `23cddc2b` 为 WI19 初冻语料（digest `3b07d385…`），因 inventory 元数据再生（patch=metadata 判定，`suiteVersion` 保持 `1.0.0`）于 WI24 重锚——判定记录见 owner `docs/architecture/nop-compat-suite.md` §7，历史锚点记录于 `docs/logs/2026/12-27.md`。
- **record 权威**：`nop-compat-nop` Java adapter 落地前，`recorder/nop`（本目录）保持 record 权威；adapter 落地后 record 权威移交 `nop-compat-nop`（WI21 终审核对双仓 canonical 唯一性）。canonical 切换门 = digest 恒等 + 独立复审（WI20 评审裁决，替代 MIGRATION.md §3 第 5 步原 adapter-baseline 先决门）。

## 目标

- 通过 Nop 兼容性 = 在声明支持的外部界面/DSL 子集上，通过固定版本套件的全部 active cases。
- 套件是持续演进的活资产：任何被认定需要兼容的外部行为/测试都整理成套件格式持续加入并优化。
- 只覆盖外部可见行为（HTTP/REST/GraphQL/RPC、加载的 DSL/模型/模板/配置文件、持久化与交换格式等），不测试 `XNode`/AST/内部类方法 API；内部单测不要求 Nop 对照。

## 当前状态

**当前基线（WI18，v1.0.0 冻结）**：`suite/suite.json` **v1.0.0**（220 active case：dsl/xdef 4 + xdsl 2 + xmeta 2 + xpl 3、graphql/Query 7、http/REST 9、rpc/jsonrpc 5、config/bootstrap 4、cli/convert 4 + cli/db-migration 173（WI12 orm-diff 1 + WI14 全量内置 ORM gen-migration 171 + WI14 H2 migrate 1）、storage/entity-storage 5；14 份 driver 契约：dsl xdef/xdsl/xmeta/xlang/xpl/orm/api-model、graphql/Query、http/REST、rpc/jsonrpc、config/bootstrap、cli/convert、cli/db-migration、storage/entity-storage（rpc/px 口径记于 WI9 日志，未注册 contract 条目）；digest `bbd87ae8b111e5fc68de34d1dc7ef9eabc623e5d213f003d21172211e373f999`）；内置模型全量清单 `suite/inventories/nop-builtin-models.json`（`nop-compat-inventory/1`，Nop pin `5b0e96ca2489`（2026-12-28 WI25 交付门 F5 漂移再生：上游自 WI21 pin `74cb4db6c17f` 推进至 `5b0e96ca2489`，_tmp 场景工作副本清理 → items 11008 / orm 162（4 个被移除 orm 均为 `_tmp/m9-scenario-b` 瞬态副本，真实语料不变；`EXPECTED_ORM_COUNT` 重钉 166→162）/ 49 族；WI21 再生：上游自 WI18 pin `820abc8e1334` 推进至 `74cb4db6c17f`，items/orm/族计数不变；WI18 再生：原 pin `1efa1c25e398` 上游推进；orm 语料 166 不变、`EXPECTED_ORM_COUNT` 维持；同轮 WI17 F-2：`yaml-config` 混合桶按后缀语义拆为 `amis-page`/`prompt`/`i18n`/`flux` 四族（`yaml-config` 余 111），xml-model 混合桶拆分 Deferred；清单 nopDir 为仓根相对形态，`--nop-dir` 覆盖保留），items 11008 / orm 162 / 49 族 / 声明方言注册表分类登记，gen/check 工具守卫 HEAD==pin + 脏路径断言 + 全量重算 + 无条件 orm 语料下限（`EXPECTED_ORM_COUNT`，schema/family 键控））；recorder 通道（cli/http/rpc→http、config→config driver、**cli convert/genmigration/migrate.h2 → cli driver 双 jar pin（kernel-cli + quarkus nop-cli）、storage → http 通道 + 单 case 有序步骤 declarative bindings（query./body./bearer params 形态）**；WI17 F-1：cli driver 以 `path.resolve(nopDir)` 单点归一，相对 `--nop-dir`（即清单记录形态）下 workRoot/-jar/-o 产物/-D override-vfs 全部绝对传递，caller-cwd 无关）；`nop-record-verify` 220 case 全 pass **重钉于 Nop commit `820abc8e1334`**（基线报告 `reports/baseline-wi18.json`，committed，钉 commit + digest + mtime；31 个确定性加载失败形态重审零漂移——冻结 oracle 全部维持，见 runner/support-matrix.json 证据注记）；140 个 ORM 模型干净加载+差分、31 个确定性加载失败形态如实钉住、H2 真实 JDBC migrate 链通过）；MoonBit adapter 220 case 全部 not-run(missing-capability)，由支持矩阵 `runner/support-matrix.json` 矩阵驱动派生（runner_tests.mbt + registry_generated.mbt 固化矩阵↔registry 一致性）；报告经专用入口 `report-cli/` 输出 `nop-compat-report/1`，由 `tools/ci-report.sh` 捕获/校验/固化到 `reports/latest.json`。
- 套件格式 v1 已冻结：`suite/schema/{suite-1,case-1,report-1}.json`（JSON Schema draft-07 规范文档）、`suite/suite.json`（v0.1.1，surface 全集、comparator 目录、2 个 driver 契约条目、cases 注册清单、`suite.json` 内容摘要）、孵化期校验器 `tools/validate-suite.mjs`（严格 JSON 诊断 + 结构/ID/路径/摘要校验 + `--test` 自测）已落地；runner 核心（M1-WI3）已落地：`runner/` 单包 MoonBit 实现（suite/case 解析校验、四 comparator 含词面精确数值、8 类断言 + JSON Pointer、report 模型、driver/FsReader SPI、embed 表装载校验，57 例四后端单测，含 WI4 首批 2 case 的 not-run(missing-capability) 行为固化）+ `tools/embed-suite.mjs` 生成器；孵化期 Nop 参考 record/verify 工具（M1-WI4）已落地：`recorder/nop/`（record 只写 staging、verify 只读跑 Nop 基线，操作手册见其 README）；首批 2 个 active case 已落位：`dsl:xdef#extends-basic`、`graphql:Query#introspection-auth-gate`（Nop 基线 verify 全 pass；MoonBit adapter 侧按 WI4 裁决为 not-run(missing-capability)，归后续 roadmap 实现能力）。
- 设计/契约：见 `docs/architecture/nop-compat-suite.md`（格式、子模块/目录、record/verify、迁移）。
- 兼容范围：`docs/architecture/nop-compatibility-scope.md`。
- 使用/贡献/审核流程：`docs/architecture/nop-compatibility-and-parity-testing.md`。
- 执行路线：`docs/roadmaps/nop-compat-suite-roadmap.md`。
- 隔离边界：`nop-compat/` 是测试资产，不是发布 module——不进入根 `moon.work`/`modules/` 的 `nop-*` 发布 module 清单，不随其发布；canonical 归属以本目录 README 与根 README 声明为准（canonical 现位于 nop-entropy 仓 `nop-compat` 模块组，本仓 `nop-compat/suite/` 为只读镜像）。

## 孵化期目录

```text
nop-compat/
├── README.md       # 本文件
├── suite/          # 语言中立套件资源（canonical= nop-entropy 仓 nop-compat-suite）：v1.0.0 冻结只读镜像（digest 锁定，禁改；canonical 指针见本文件「Canonical 归属与只读镜像声明」节）：suite.json v1.0.0（WI19 SemVer 冻结，digest 不变）、schema/{suite-1,case-1,report-1}.json、220 个 active case + 14 份 driver 契约 + inventories/ 全量内置模型清单已落位
│   ├── schema/     # JSON Schema draft-07 规范文档（WI2 冻结：suite/case/report）
│   ├── drivers/    # per-surface/feature driver 语义契约（dsl 7 份、graphql/Query、http/REST、rpc 2 份、config/bootstrap、cli/convert、cli/db-migration、storage/entity-storage 已落位；format/protocol 归 WI14+）
│   ├── inventories/ # 固定 Nop commit 内置模型/DSL 全量清单（WI14 交付）
│   ├── cases/      # active cases 区（dsl/{xdef,xdsl,xmeta,xpl}、graphql/Query、http/REST、rpc/jsonrpc、config/bootstrap、cli/{convert,db-migration}、storage/entity-storage）
│   └── templates/case/ # 新 case 空白模板区（格式指针已更新，模板实体按需复制手写）
├── tools/          # 孵化期套件校验工具（validate-suite 校验器 + embed-suite 表生成器 + 支持矩阵/报告校验器 + ci-report.sh 本地全链夹具 + 自测；不随语料迁入 Nop，见其 README）
├── runner/         # MoonBit 侧 suite runner 核心（解析/comparator/断言/report/SPI/embed 校验已落地；support-matrix.json 端口支持矩阵 + registry_generated.mbt 嵌入表驱动逐 case 报告派生；外部边界 adapter 归后续 WI；220 case 为 not-run(missing-capability) 矩阵固化；不随 corpus 迁入 Nop）
├── report-cli/     # runner 专用机器可读报告入口（moon run 输出 nop-compat-report/1 JSON，矩阵驱动；不依赖 moon test stdout）
├── reports/        # CI 报告产物（latest.json committed 汇总；runs/ 明细 gitignored；owner doc §3.3/§7）
└── recorder/nop/   # 孵化期临时 Nop 参考 record/verify 工具（已落地：record 只写 staging / verify 只读出 nop-compat-report/1 报告；用法与 record→审核→锁定流程见其 README；迁移后由 nop-compat-nop 接管）

```

迁移目标与每个子目录/子模块的职责以 `docs/architecture/nop-compat-suite.md` 为准。
