---
audit-rounds: 0
---

# Nop 兼容验收设施与最终 Parity Roadmap

> 目标：提供跨全部兼容面的 MoonBit adapter/报告/覆盖矩阵设施，按 Nop 侧流程扩容并换钉固定版本 `nop-compat` 套件，最终以“全部适用 active cases 通过 + 162 ORM 数据库层全量门槛”完成全边界 Nop 兼容声明与独立审核收口。
> 来源：用户 2026-12-28 显式授权（8 份 Nop 兼容 roadmap 家族）。
> Owner docs：`docs/architecture/nop-compat-suite.md`、`docs/architecture/nop-compatibility-and-parity-testing.md`、`docs/architecture/nop-compatibility-scope.md` §7。
> 前置：`nop-compat-suite` 已交付套件 v1.0.0 与迁移（canonical 归 `nop-entropy`，本仓 `nop-compat/suite/` 为固定只读镜像）；各能力兼容 roadmap 提供 surface 实现。下列 `deps:` 只写额外能力依赖。
> 依赖方向：Nop 侧 cases/driver 契约是独立 oracle，只依赖 Nop 参考实现与套件契约，永不等待 MoonBit 实现；MoonBit 能力 WI 消费这些固定 cases 做验证。若编写 Nop 侧 case 需要尚不存在的通道或能力，创建或指向 Nop 侧 authoring item，不把 MoonBit 能力 WI 加入 oracle-authoring 依赖。
> 执行：计划隔离于 `docs/plans/nop-parity-acceptance/`。

## Work Item Status

### M1 — 验收执行设施

- [x] WI1 MoonBit adapter 执行框架（按 surface/feature/action 分发全部 driver 契约：cli/config/dsl/graphql/http/rpc/storage/format/protocol；多步 bindings、内存 token 注入、`excludePointers`、codeChecks 同名双侧实现、真实执行报告模型；复用已交付 runner 核心的四 comparator/断言/report/矩阵派生（nop-compat-suite WI3/WI13），adapter 只接 driver 执行、不重实现比较语义；触及 embed/registry 时经 `tools/embed-suite.mjs` 再生同步，不手改生成物） (Owner: `docs/architecture/nop-compat-suite.md` §3–§5; Deliverable: `nop-compat/runner/` adapter 执行框架 + 自测; deps: nop-compat-suite WI20, nop-compat-suite WI13)
- [x] WI2 support-matrix 与报告闭环（backend×surface×case override 矩阵、`pass/fail/not-run/error` 状态、合法 reason 枚举 `host-unavailable`/`unsupported-backend`/`missing-capability`、carrier 唯一性、matrix 翻转工具、`report-cli` 入口 + `tools/ci-report.sh` 校验链（report schema/四态计数/矩阵↔registry 一致/not-run 词汇/report↔suite 的 suiteVersion/suiteDigest 一致性）、`latest.json` committed 汇总与 CI 接入（remote 接入前按 ISS-0042 口径以 disabled workflow 模板落位），报告含 suiteVersion/digest/后端矩阵/命令证据） (Owner: `docs/architecture/nop-compat-suite.md` §7; Deliverable: `nop-compat/runner/support-matrix.json` 工具链 + 报告/CI 接入; deps: WI1)
- [x] WI3 覆盖矩阵、基线锁定与缺口登记（220 active cases / 11008 items 49 families / 162 ORM / 21 dialectRegistry / 全部 feature 与 WI 映射；driver 契约 ↔ active case ↔ 端口能力声明三方对账；codeChecks 全清单与同名双侧实现核对；固定 pin+digest+哈希守卫，复用 `tools/check-support-matrix.mjs`/`check-inventory.mjs`/`check-digest-consistency.mjs` 并纳入 verify 清单；无 active case 的支持声明能力必须登记缺口与唯一 carrier，不得视为通过） (Owner: `docs/architecture/nop-compatibility-and-parity-testing.md` §3–§5; Deliverable: 覆盖矩阵 + pin/digest 守卫 + 缺口登记; deps: WI1, nop-compat-suite WI25)

### M2 — 套件扩容与 live 验证 carrier

- [x] WI4 Nop 侧套件扩容第一批（DSL/config/全量模型/ORM 面 driver 契约与 active cases；显式承载 xlang 求值、`.xrun` 可观测输出、XT/XPath、XLib impl 业务模型注册通道，以及模型面 `dsl:orm`/`dsl:api-model`/`dsl:xbiz` 需求单；Nop 参考侧 record/审核/SemVer 升版 + 重验基线 `reports/baseline-*.json` 追加，本仓只读镜像换钉与 digest 更新；不得在本仓改 suite/expected） (Owner: `docs/architecture/nop-compat-suite.md` §3–§7; Deliverable: Nop 侧套件/driver/cases 变更 + 本仓换钉证据; deps: WI1, WI3)
- [ ] WI5 Nop 侧套件扩容第二批（GraphQL/REST/JSON-RPC/`/px/`/typed RPC/HTTP/storage 面 driver 契约与 active cases；显式覆盖 GraphQL mutation/变量/命名 fragment 正向 case、REST `/p/` 二进制/contentType 响应形态、JSON-RPC bundled/notify 裁决 case、服务运行时语义（权限拒绝、租户隔离、mutation 回滚/afterCommit、`@BizLoader`、`@RequestBean`/多参数、`bo:` 动作）与宿主边界标记；`/px/` 的 Nop 侧 record 不依赖 `nop-api-compat` WI9 宿主落地，端口侧 `/px/` live 可观察性仍归其能力 WI（`nop-api-compat` WI7/WI9）；Nop 侧 record/审核/SemVer 升版 + 重验基线追加 + 本仓换钉） (Owner: `docs/architecture/nop-compat-suite.md` §3–§7; Deliverable: Nop 侧套件/driver/cases 变更 + 本仓换钉证据; deps: WI4)
- [ ] WI6 Nop 侧套件扩容第三批（规则/工作流/任务/调度/流/平台引擎/record/Excel/OOXML/PDF/协议字节等格式面 driver 契约与 active cases——`format`/`protocol` surface 当前无 driver 契约，契约本体在本 WI 于 Nop 侧新建；Nop 侧 record/审核/SemVer 升版 + 重验基线追加 + 本仓换钉） (Owner: `docs/architecture/nop-compat-suite.md` §3–§7; Deliverable: Nop 侧套件/driver/cases 变更 + 本仓换钉证据; deps: WI4)
- [ ] WI7 live 验证 carrier 与宿主机矩阵（H2 以外 real-db 方言 live CI/真实 schema/migrate 对照、HTTP/GraphQL/REST/RPC live server、进程隔离 HTTP+DB 宿主——与 `nop-data-service` WI19 已交付的「HTTP 进程 + DB 进程经 IPC/HTTP 桥接」形态衔接；缺宿主按 `not-run(host-unavailable)` 与唯一 carrier 登记） (Owner: `docs/architecture/nop-compatibility-and-parity-testing.md` §5; Deliverable: live carrier 配置/证据 + 后端/宿主矩阵; deps: WI2, nop-data-service WI19, nop-db-schema-compat WI5, nop-api-compat WI9)

### M3 — 扩容与换钉阶段审核与修复

- [ ] WI8 独立深度审核（阶段：M2 三批扩容/换钉/live carrier）：冷启动独立审计者核对 Nop 侧 record→审核→SemVer 升版证据链、本仓镜像换钉后 digest/只读性/字节恒等、新增 driver 契约与 case 的 Nop oracle 一致性、`reports/baseline-*.json` 追加基线与 pin 一致、live carrier 证据与 `not-run` reason/carrier 口径；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段深度审核报告与 findings 清单; deps: WI5, WI6, WI7)
- [ ] WI9 按阶段深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI8)
- [ ] WI10 独立开放式审核（同阶段）：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对扩容/换钉/live carrier 做对抗式审查（隐藏语义漂移、双源不一致、假通过路径、`not-run` 冒充、换钉漏面）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段开放式审核报告与 findings 清单; deps: WI9)
- [ ] WI11 按阶段开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI10)

### M4 — 覆盖审计与最终验收

- [ ] WI12 支持声明与 active cases 覆盖审计（逐能力核对 owner doc 支持声明、全部适用 active cases 与证据；无声明/无 active case/内部单测替代/单侧测试一律不得宣称兼容；登记缺口与重开条件） (Owner: `docs/architecture/nop-compatibility-and-parity-testing.md` §5; Deliverable: 覆盖审计报告 + 缺口/carrier 清单; deps: WI3, WI4, WI5, WI6, WI7, WI9, WI11)
- [ ] WI13 最终全边界 parity 验收（固定 suiteVersion 全部适用 active cases 为 `pass`；数据库层同时满足 162 ORM 全量 + 各声明方言等价 schema/DDL/迁移；生成含 suiteVersion/digest/后端矩阵/carrier/逐 case 结果的最终报告与声明收口，触及 digest/pin 的变更 verify 附 `digest-consistency` 守卫） (Owner: `docs/architecture/nop-compatibility-scope.md` §7; Deliverable: 最终兼容验收报告 + 声明收口文档; deps: WI12, nop-dsl-compat WI8, nop-model-compat WI7, nop-engine-compat WI8, nop-orm-compat WI8, nop-db-schema-compat WI6, nop-db-schema-compat WI13, nop-service-runtime-compat WI7, nop-api-compat WI9)

### M5 — 最终审核与修复

- [ ] WI14 独立深度审核（最终：adapter/矩阵/覆盖/换钉/最终验收交付）：冷启动独立审计者复核 suite digest/只读性、全部适用 active cases 真实通过、162 ORM 门槛、`not-run` 理由/carrier、报告证据链与后端矩阵；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 最终深度审核报告与 findings 清单; deps: WI13)
- [ ] WI15 按最终深度审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过；需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI14)
- [ ] WI16 最终独立开放式审核：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对抗式审查弱证明、假通过路径、覆盖漏洞与双源漂移；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 最终开放式审核报告与 findings 清单; deps: WI15)
- [ ] WI17 按最终开放式审核报告自动修复：AI 逐条消费 findings 修复并复跑验证、请求复审直至通过 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI16)

### M6 — 经验沉淀与代码清理

- [ ] WI18 复盘与行为保持清理：提炼可复用设计模式/工程经验写入 owner docs，评审完善后做行为保持代码清理并记录完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI17)

## Framework / Platform Reuse

- 已交付 `nop-compat` 套件 v1.0.0（canonical 在 `nop-entropy`，本仓 `nop-compat/suite/` 只读镜像）、runner 核心、Nop recorder/verify 工具与报告 schema；`nop-compat-suite-roadmap` WI20/WI25 的迁移与 digest 锚。
- 已交付的 MoonBit runner 核心资产（`nop-compat/runner/`：suite/case 解析校验、json-normalized 词面精确数值等四 comparator、8 类断言 + JSON Pointer、nop-compat-report/1 模型、Driver/FsReader SPI、embed 表与矩阵派生报告）与守卫工具（`nop-compat/tools/`：`validate-suite`/`embed-suite`/`gen-inventory`/`check-inventory`/`check-support-matrix`/`check-digest-consistency`/`ci-report.sh`）——本 roadmap 全部复用，不重造。
- 本仓各能力兼容 roadmap（`nop-dsl-compat`/`nop-model-compat`/`nop-engine-compat`/`nop-orm-compat`/`nop-db-schema-compat`/`nop-service-runtime-compat`/`nop-api-compat`）的模块扩展与证据。
- Nop 上游固定 pin 参考实现与现有 `_cases` 语义素材（只读；套件期望只由 Nop 侧 record 产生）。
- MoonBit 工具链、CI 环境与既有文档门禁脚本；live 数据库/服务宿主通过独立 CI carrier 提供，不新增 Java 运行时发布依赖。

## Current Baseline

- 套件 v1.1.0（WI4 batch-1 换钉，tag `nop-compat-v1.1.0` @ `cc59fa9ab0`）：232 active cases（`cli:db-migration` 173、`cli:convert` 4、`dsl` 23、`graphql` 8、`http:REST` 9、`rpc:jsonrpc` 5、`storage` 5、`config` 4）；Nop 参考基线 `reports/baseline-wi4.json`：59 pass / 0 fail / 0 error / 173 not-run(`host-unavailable`，carrier=ISS-0055)；digest `65e812b8…` 锁定且 `nop-compat/suite/` 为只读镜像（digest 溯源 `9d7f2fe7…`→`268726b6…`→`65e812b8…`，round-2 重钉根因=round-1 清单扫描 pin/HEAD 时序缺口，卫生规则=仅当 HEAD==被扫描状态时钉 pin；round-1「1 项 nop-ai sha 漂移」经复建证伪为临时构建污染红鲱鱼，round-2 终态 0 项 sha delta）。
- 固定 pin inventory（Nop pin `8d1d72abfe`）：10925 items / 49 families / 162 个 `*.orm.xml` / 21 项 `dialectRegistry`；`cli:db-migration` 中仅 `h2-migrate-observable` 有真实 JDBC 可观察 migrate case。
- `nop-compat/runner/support-matrix.json` 中 MoonBit 所有 surface 仍为 `not-run(missing-capability)`，`reports/latest.json` 为矩阵派生的 not-run 232 汇总（suiteVersion `1.1.0` / digest `65e812b8…`）；runner 核心（四 comparator/8 类断言/report 模型/SPI/矩阵派生报告，64 例四后端单测）已由 nop-compat-suite WI3/WI13 交付，MoonBit 侧尚无真实 driver 执行 adapter 与能力翻转；`suite/drivers/` 共 15 份契约，`format`/`protocol` surface 尚无 driver 契约。
- 能力缺口：`xlang` 0、`/px/` 0、typed RPC 0、`format` 0、`protocol` 0 active cases；`/px/` 单服务不可达全部 `not-run(host-unavailable)`；既有 module 单测与示例不能替代兼容证据。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 验收执行设施"] --> M2["M2 套件扩容与 live carrier"]
  M2 --> M3["M3 扩容与换钉阶段审核与修复"]
  M3 --> M4["M4 覆盖审计与最终验收"]
  M4 --> M5["M5 最终审核与修复"]
  M5 --> M6["M6 经验沉淀与代码清理"]
```

## Cross-Cutting

- **套件只读与单向 oracle**：本仓 `nop-compat/suite/` 为固定版本只读镜像，禁止手改 case/expected；扩容/换钉必须走 Nop 侧 record/审核/SemVer 流程并更新 digest。
- **验收口径**：兼容声明只由固定 `suiteVersion` 的全部适用 active cases 为 `pass` 成立；`not-run` 必须带合法 reason（`host-unavailable`/`unsupported-backend`/`missing-capability`）与唯一 carrier；空集合、无 active cases、内部单测/单侧测试不得算通过。
- **数据库层硬门槛**：162 个内置 `*.orm.xml` 及引用资源全量加载/校验，每个声明方言生成等价 schema/DDL/迁移可观察结果；real-db 缺宿主按 `not-run(host-unavailable)` 报告。
- **报告完整性**：最终报告必须含 suiteVersion/digest/后端矩阵/carrier/逐 case 结果与命令证据；与 Nop 参考基线对账；每批扩容的 Nop 侧重验基线 `reports/baseline-*.json` 按 append-only 证据链追加，旧基线保留原样。
- **审核与修复**：M3 阶段审核（扩容/换钉/live carrier）与 M5 最终审核各自走独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复；报告冻结在 `docs/audits/`，findings 单一 carrier，审计者不复用。
- **完成收口**：最后 WI 先沉淀经验再做行为保持清理；需行为变更的问题另立 WI/issue。

## Deep Audit Record
