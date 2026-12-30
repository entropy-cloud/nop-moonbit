---
audit-rounds: 0
---

# Nop 兼容性测试套件（nop-compat）Roadmap

> 目标：在 `nop-moonbit` 孵化语言中立的 `nop-compat` 测试套件（schema、runner、可复用输入/期望文件与语料、Nop 参考 record/verify 流程），持续把需要兼容的外部行为/测试整理成套件 case 并接受独立审核；成熟后迁移到 `nop-entropy` 的 `nop-compat` Maven 模块组，MoonBit 端口以只读 verify 方式消费固定套件版本。**通过固定版本套件的全部适用 active cases = 通过对应外部兼容性。**
> 来源：用户 2026-12-26 指令（套件先放 `nop-moonbit`，成熟后迁移 `nop-entropy`；输入/期望文件可复用，微妙内容在代码中补校验；套件持续完善纳入兼容测试）。
> Owner docs：`docs/architecture/nop-compat-suite.md`（套件设计/格式/子模块/目录/迁移）、`docs/architecture/nop-compatibility-scope.md`（外部兼容范围）、`docs/architecture/nop-compatibility-and-parity-testing.md`（使用/贡献/审计门）。
> 执行：计划隔离于 `docs/plans/nop-compat-suite/`。

## Work Item Status

### M1 — 套件内核与首期纵切

- [x] WI1 建立 `nop-compat/` 孵化模块骨架与目录契约（`suite/`、`runner/`、`recorder/nop/`、README、与已发布 `nop-*` runtime module 的隔离边界；当前仅文档骨架，补实际目录/manifest 落位与仓库路由） (Owner: `docs/architecture/nop-compat-suite.md` §2–§3; Deliverable: `nop-compat/` 骨架)
- [x] WI2 冻结 `nop-compat` 套件格式 v1 与校验：严格 JSON 的 `suite.json`/`case.json`（ID `<surface>:<feature>#<scenario>`、目录映射、steps/bindings、输入/期望、断言、codeChecks、driver 契约、报告）schema + validator（含 ID/路径/摘要校验与错误诊断）；元数据不使用 JSON5 特性，输入/期望保持原格式可复用 (Owner: `docs/architecture/nop-compat-suite.md` §4–§7; Deliverable: `nop-compat/suite/schema/` + validator/self-tests; deps: WI1)
- [x] WI3 实现 MoonBit suite runner 核心：读取/校验固定套件、执行步骤与显式绑定、json/text/bytes 比较器与声明式断言、结果/报告模型、adapter SPI；不支持运行期文件的 后端提供由同一 suite 生成的编译期嵌入/表并校验 hash/ID（不手改） (Owner: `docs/architecture/nop-compat-suite.md` §3.2、§5、§7; Deliverable: `nop-compat/runner/`; deps: WI2)
- [x] WI4 首个可用纵切与孵化期 Nop 参考 record/verify 工具：固定 Nop commit/命令/配置/时钟，实现 `nop-compat/recorder/nop/` 的 record（候选 expected 录制/暂存/摘要，不直接覆盖 active expected）与 verify（只读 suite，按统一 comparator/assertion 合约跑 Nop 基线并输出统一状态报告）两模式，均不进端口 runner；选取 1 个 `dsl`（如 XDef 继承加载）+ 1 个 `graphql` 外部 case，审核后落 `input/`、`expected/` 与声明式断言；MoonBit runner adapter 只读 verify；形成可复制的 record/审核/锁定操作说明 (Owner: `docs/architecture/nop-compat-suite.md` §2、§4–§6; Deliverable: `nop-compat/recorder/nop/`（record+verify）+ `nop-compat/suite/cases/{dsl,graphql}/...` + Nop record 流程记录; deps: WI3)

### M2 — 阶段审核与修复（内核/首期）

- [x] WI5 独立深度审核（阶段 1：M1 交付的格式/schema、runner、首期 case 与 Nop record 口径）：冷启动独立审计者（非本 roadmap 执行者）检查外部边界合规、输入/期望可复用性、comparator/断言语义、record/verify 单向性与 Nop order 事实；报告落 `docs/audits/{year}/`，回执记入本 roadmap `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段深度审核报告与 findings 清单; deps: WI4)
- [x] WI6 按深度审核报告自动修复：AI 逐条消费报告 findings，按 carrier 自动修代码/测试/文档并复跑验证，请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI5)
- [x] WI7 独立开放式审核（阶段 1）：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对格式/runner/首期 case 做对抗式审查，专找标准清单之外的风险（格式歧义、跨语言比较漂移、record 污染、input/expected 不可复用、code check 泄漏）；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段开放式审核报告与 findings 清单; deps: WI6)
- [x] WI8 按开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞，不静默降级 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI7)

### M3 — 兼容面语料扩展与端口接入

- [x] WI9 API 面语料与 driver 契约：`http`（`/r/`、`/p/` 及其 JSON/内容响应）、`graphql`（`/graphql` 的 schema/selection/variables/error envelope）、`rpc`（`/px/`、`/jsonrpc`/声明的 typed RPC）全走外部调用，覆盖正常/边界/拒绝与关键语义断言；expected 从固定 Nop 参考 record (Owner: `docs/architecture/nop-compat-suite.md` §3.1、§4; Deliverable: `nop-compat/suite/cases/{http,graphql,rpc}/` + `drivers/`; deps: WI8)
- [x] WI10 DSL 语法/求值面语料与 driver 契约：XDef/XDSL/XMeta、XLang 表达式/求值、XPL/XLib/XGen 模板等加载/校验/求值 case；直接复用原生 DSL 输入文件与 Nop record 的外部语义输出/错误；不记录 `XNode`/AST 内部方法 (Owner: `docs/architecture/nop-compat-suite.md` §1、§3–§5; Deliverable: `nop-compat/suite/cases/dsl/` + `drivers/`; deps: WI8)
- [x] WI11 模型与配置面语料：ORM/API/BizModel 等模型 DSL 的外部契约（GraphQL schema/REST 操作面/DDL 等）、配置/VFS 资源解析与覆盖优先级 case；能用外部输出文件/断言表达的不用代码 check (Owner: `docs/architecture/nop-compat-suite.md` §3–§5; Deliverable: `nop-compat/suite/cases/{dsl,config}/` + `drivers/`; deps: WI8)
- [x] WI12 存储、交换格式与协议面语料：数据库 schema/DDL/迁移与可观察效果、JSON/XML/YAML/Excel/OOXML/PDF/record 等格式、MQTT 等协议字节；含必须的边界/错误与可复用二进制夹具，真库/宿主依赖用例显式标 `requires` 并在报告中按 §7 reason 报 `not-run`（不算通过）（协议字节/OOXML/PDF/MQTT 面经实测不可达或确定性不可行，已在 plan/日志如实登记：xlsx 双 jar 加载面/活库迁移/服务端 Excel 导入导出为诚实豁免，余量按 WI14/后续 roadmap 携带） (Owner: `docs/architecture/nop-compat-suite.md` §3–§6; Deliverable: `nop-compat/suite/cases/{storage,format,protocol}/` + `drivers/`; deps: WI8)
- [x] WI13 MoonBit 端口侧 adapter/接入与 CI 报告：按声明支持面把固定套件 adapter 接入 MoonBit runner/测试；纯逻辑支持面覆盖声明的目标后端，I/O 支持面按支持矩阵；不可执行时只报 `not-run` + §7 reason（不冒充通过）；报告按 case/step 输出 suite 版本/commit/摘要与 `pass/fail/not-run/error` 计数 (Owner: `docs/architecture/nop-compat-suite.md` §3、§7; Deliverable: `nop-compat/runner/` 接入与 CI/报告夹具; deps: WI9, WI10, WI11, WI12, nop-first-batch WI9, nop-first-batch WI16, nop-first-batch WI17)
- [x] WI14 Nop 内置模型/DSL 全量语料与数据库层兼容基线：从固定 Nop commit 生成并校验全部内置 `*.orm.xml` 及其引用的 xdef/xmeta/字典/常量等模型清单与 SHA-256（不得只挑样例）；为每个内置 ORM 模型建立加载/校验 case，并对每个声明支持的数据库方言建立 `storage` DDL/schema/迁移可观察语义 case（同引擎实际 schema 归一化对照）；其他内置模型/DSL/配置/模板文件（api/xbiz/xdef/xdsl/xpl/xwf/rules/reports/views 等，按支持面）同清单化纳入；仅自写样例通过不得宣称数据库层兼容 (Owner: `docs/architecture/nop-compatibility-scope.md` §3、§4.5、`nop-compat-suite.md` §3–§7; Deliverable: `nop-compat/suite/inventories/` + `cases/{dsl,storage}/` + drivers; deps: WI8, WI9, WI10, WI11, WI12)

### M4 — 阶段审核与修复（全量语料）

- [x] WI15 独立深度审核（阶段 2：M3 语料/适配/报告与 Nop oracle 保真）：冷启动独立审计者检查覆盖的外部面与预期（含内置 ORM/模型清单全量性与数据库 schema 对照）、输入/期望可复用性、比较器/断言、record 溯源、`not-run`/reason 口径、是否泄漏内部类/方法约束；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record` (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段深度审核报告与 findings 清单; deps: WI9, WI10, WI11, WI12, WI13, WI14)
- [x] WI16 按深度审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI15)
- [x] WI17 独立开放式审核（阶段 2）：另派冷启动独立审计者按 `docs/skills/common/open-ended-audit-prompt.md` 对全量语料/adapter/报告/内置模型清单做对抗式审查，找隐藏语义漂移、未覆盖的外部边界、不稳定比较器/数据、伪造通过路径；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 阶段开放式审核报告与 findings 清单; deps: WI16)
- [x] WI18 按开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI17)

### M5 — 成熟、版本化与迁移

- [x] WI19 套件 v1.0 冻结与迁移就绪：稳定 schema/driver/report 契约与语义规则、套件 SemVer 与内容摘要、`suiteVersion` 发布产物/消费说明、用孵化期 `recorder/nop` verify 跑通全量 active cases（含全部内置 ORM/模型清单与适用 runtime/host 矩阵）形成 Nop 参考基线、迁移清单/目标 Maven 子模块映射（`nop-compat-core`/`junit`/`suite`/`nop`）审查通过 (Owner: `docs/architecture/nop-compat-suite.md` §2、§7; Deliverable: `nop-compat` v1.0 套件/tag/digest 与迁移清单; deps: WI4, WI18)
- [x] WI20 迁移至 `nop-entropy` 并切换 canonical 归属：按迁移清单在 Nop 仓新增 `nop-compat` Maven 模块组与四个子模块（core/junit/suite/nop）；迁入 canonical `suite/` 语料、格式契约与 Nop 参考 adapter/基线；更新 Nop 侧设计/roadmap/module-groups 与本仓指针，使本仓保留固定版本只读 suite 消费与 MoonBit adapter（只 verify），不保留第二套 canonical expected (Owner: `docs/architecture/nop-compat-suite.md` §2; Deliverable: `nop-entropy/nop-compat/` + 两仓文档/配置更新 + digest 锁定; deps: WI19)

### M6 — 迁移后最终审核与修复

- [x] WI21 独立深度审核（最终：M5 的 v1.0 冻结、迁移至 `nop-entropy` 的 Maven 模块/canonical 切换与参考基线）：冷启动独立审计者核对设计契约/迁移清单/双仓 canonical 唯一性、module-groups/设计/roadmap 同步、nop-compat-nop 基线与全部 active cases、本仓消费固定版本无镜像分叉；报告落 `docs/audits/{year}/`，回执记入 `## Deep Audit Record`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 最终深度审核报告与 findings 清单; deps: WI20)
- [x] WI22 按最终深度审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI21)
- [x] WI23 独立开放式审核（最终）：另派冷启动独立审计者（不得复用深度审核的审计者）按 `docs/skills/common/open-ended-audit-prompt.md` 对套件、迁移产物与双仓消费做对抗式审查，寻找隐藏漂移、双源/镜像不一致、遗留的旧路径或不充分的验证证据；报告落 `docs/audits/{year}/`，findings 按 carrier 规则落位 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 最终开放式审核报告与 findings 清单; deps: WI22)
- [x] WI24 按最终开放式审核报告自动修复：AI 逐条消费报告 findings 自动修复并复跑验证、请求复审直至通过；受保护区或需人类裁决项转 `docs/issues/` 或显式阻塞 (Owner: `docs/age-guides/audit-execution.md`; Deliverable: 修复 diff + 验证记录 + 复审回执; deps: WI23)

### M7 — 经验沉淀与代码清理

- [x] WI25 复盘 MoonBit 设计模式与开发经验并清理代码：提炼套件/runner/adapter 开发与审核中可复用的 MoonBit 设计模式、语言陷阱与工程经验，去重后写入 `docs/lessons/` 与 `docs/moonbit-guide/` 对应主题（必要时 `docs/architecture/moonbit-dev-guide.md`）；总结评审完善后再按 `docs/skills/common/code-refactor-discovery-prompt.md` → `docs/skills/common/code-refactor-prompt.md` 做一次行为保持的代码清理，复跑全量验证与适用的发布门禁，记录 roadmap 完成总结 (Owner: `docs/moonbit-guide/index.md`、`docs/lessons/README.md`; Deliverable: 经验总结更新 + 清理 diff + 验证记录 + `docs/logs/` 完成总结; deps: WI24)

## Framework / Platform Reuse

- **MoonBit 工具链**：`moon check --deny-warn`、`moon test --target all`、`moon fmt --check`；scope 内 runner 不自造语言工具链。
- **Nop AutoTest 资产（语义借鉴）**：`JunitAutoTestCase`/`_cases` 的 input/output 快照、record/check 模式和显式断言三层验证（快照保护结构、断言保护语义）；不照搬其 Java/JUnit API、`@var:` 或测试类组织作为跨语言格式。
- **既有 Nop 文档/测试**：Nop 上游 `docs-for-ai/` 的 API/GraphQL/测试/DSL owner docs 与测试源码仅作为外部语义/record 依据（只读；跨仓修改遵循 `nop-git` 的 Cross-Repo Fixes）。
- **本仓既有规范**：`docs/architecture/nop-compatibility-scope.md`、`nop-compat-suite.md`、`nop-compatibility-and-parity-testing.md`、`docs/moonbit-guide/03-engineering/testing.md`。
- **本仓工具**：文档检查 `tools/check-doc-references.mjs`、`tools/check-doc-timeliness.mjs`、`tools/plan-status.mjs`；不新增对 Nop Java 运行时模块的发布依赖；`nop-compat` 为测试资产，不加入 `nop-*` 发布 module 清单。

## Current Baseline

- **套件 v1.1.0（冻结现状，WI4 batch-1 换钉）**：232 active case，digest `65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1` @ Nop pin `8d1d72abfe`（tag `nop-compat-v1.1.0` @ `cc59fa9ab0`，inventory items 10925 / orm 162，round-2 重钉后内部一致）；canonical 语料居 `nop-entropy` 仓未合并分支 `feat/nop-compat-migration` @ `cc59fa9ab0`（前序：WI4 Phase 2 `814066199f`、Phase 3 `8d1d72abfe`/round-2 `cc59fa9ab0`、WI25 F5 `1bcb9c91f6…`）（合并进 master、分支 rebase/删除或镜像换钉任一发生即按 WI21 A1 重开触发条件重审双仓 canonical 唯一性）；`nop-moonbit` 的 `nop-compat/suite/` 为固定版本（v1.1.0）只读镜像（digest 锁定，字节零变化）并承载 MoonBit adapter；`nop-record-verify` 基线为 `reports/baseline-wi4.json`（232 case：59 pass / 173 not-run host-unavailable，carrier=ISS-0055；committed；v1.0.0 时代 220/220 pass 基线 `baseline-wi18.json` 为历史锚点）。
- 常设约定（WI24 起）：任何触及 suite digest / inventory pin / canonical 分支事实的计划，verify 清单必须含 `digest-consistency`（`nop-compat/tools/check-digest-consistency.mjs`）；消费 tag 现为 `nop-compat-v1.1.0`（WI4 纯加法 minor 升版后锚定 `cc59fa9ab0`，现行 digest `65e812b8…`；WI24 重锚判定记录 owner §7）。
- `nop-compat/` 已在 `nop-moonbit` 冻结套件格式 v1：`suite/schema/{suite-1,case-1,report-1}.json`（draft-07 规范文档）、`suite/suite.json`（v0.1.1 + 内容摘要，含 2 个 driver 契约条目与 2 case 注册清单）与孵化期校验器 `nop-compat/tools/validate-suite.mjs`（严格 JSON 诊断、结构/ID/路径/摘要/双向一致性校验 + `node --test` 自测）已落地；M1-WI3 已交付 MoonBit runner 核心（`nop-compat/runner/` 单包：suite/case 解析校验、json-normalized 词面精确数值等四 comparator、8 类断言 + JSON Pointer、report 模型、driver/FsReader SPI、embed 表校验 + `tools/embed-suite.mjs` 生成器，57 例四后端单测）；M1-WI4 已交付孵化期 Nop 参考 record/verify 工具（`nop-compat/recorder/nop/`：record 只写 staging、verify 只读出统一报告 + record→审核→锁定操作手册）与首批 2 个 active case（`dsl:xdef#extends-basic` 经 nop-kernel-cli validate 通道、`graphql:Query#introspection-auth-gate` 经已 boot dev server 的 /graphql 通道；Nop commit 7154bbd9516a，Nop 基线 verify 全 pass）+ `drivers/dsl/xdef.md`、`drivers/graphql/Query.md` 两份 §a–§d 契约；MoonBit adapter 对首批 case 按裁决输出 not-run(missing-capability)（测试固化），真实能力归后续 roadmap；`drivers/README.md` 已冻结契约文档格式（§a–§d），其余 driver 内容归后续 WIs。
- `docs/architecture/nop-compat-suite.md` 已定义格式/目录/子模块/持续演进/迁移目标；`nop-compatibility-and-parity-testing.md` 已将验收权威切到 `nop-compat` 套件；`nop-compatibility-scope.md` 定义了只测外部边界（不含 `XNode`/内部类方法）。
- 当前现有 Nop 参考实现/原型资产见 `docs/moonbit-guide/` 与 `examples/`；兼容性 case 必须以固定 Nop 参考版本的 record 为准，不能把示例测试直接当兼容证据。
- `nop-moonbit` 已建立 `moon.work` 工作区与 `modules/` 正式发布布局（nop-first-batch 交付，10 个发布 module 在位）；`nop-compat` 不依赖该布局即可独立迭代。

## Dependency Graph

节点为里程碑；工作项级依赖以各行 `deps:` 为准（冲突时以 Work Item Status 为准）。

```mermaid
graph LR
  M1["M1 套件内核与首期纵切"] --> M2["M2 阶段审核与修复（内核/首期）"]
  M2 --> M3["M3 兼容面语料扩展与端口接入"]
  M3 --> M4["M4 阶段审核与修复（全量语料）"]
  M4 --> M5["M5 成熟、版本化与迁移"]
  M5 --> M6["M6 迁移后最终审核与修复"]
  M6 --> M7["M7 经验沉淀与代码清理"]
```

## Cross-Cutting

- **外部边界限定**：case 只能是 HTTP/REST/GraphQL/RPC、加载的 DSL/模型/模板/配置文件、持久化/交换格式或声明的 CLI 外部场景；`XNode`/AST/内部类/内部单测不进入套件。
- **数据复用 & 单向 oracle**：输入/期望文件逐字节共享，严格 JSON 仅用于 metadata/expected JSON，不使用语言特有特性；expected 仅由固定 Nop 参考 record 产生并审核；端口只 verify，不改 expected/不删断言；覆盖的外部面/版本用 suiteVersion + 摘要记录。
- **持续完善**：任何需要兼容的测试/行为都整理成套件格式加入（稳定 ID、input/expected/必要声明式断言；code check 最后手段），suite/schema/driver 优化通过修订与审核持续进行，不降期望语义。
- **审计与修复**：M2/M4/M6 独立深度审核 → 自动修复 → 独立开放式审核 → 自动修复（M6 覆盖 v1.0 冻结与迁移后的双仓收口）；报告冻结、findings 单 carrier、不静默降级。
- **内置模型/ORM 全量门槛**：固定 Nop 版本的全部内置 `*.orm.xml` 及其引用模型、其他内置模型/DSL 文件按支持面全量纳入（`inventories/` + case），数据库层兼容必须在每个声明方言的 schema/DDL/迁移对照通过；自写样例不能替代全量。
- **最终复盘与清理**：最后 WI 先把可复用的 MoonBit 设计模式/开发经验写入 owner docs 并完善总结，再做行为保持的代码清理；发现需行为变更的问题另立 WI/issue。
- **迁移不双源**：孵化期 canonical 是本仓 `nop-compat/suite/`；WI19 后 canonical 归 `nop-entropy`，本仓只保留固定版本消费/adapter；端口/语言差异不得另建第二套 expected。
- **迁移后演进边界**：本 roadmap 收口（v1.0.0 冻结 + WI20 迁移）后，套件扩容/换钉/SemVer 升版与覆盖矩阵、最终 parity 验收由 `nop-parity-acceptance-roadmap.md` 按 Nop 侧流程承载（`docs/architecture/nop-compat-suite.md` §7–§8）；本 roadmap 状态面不再重开，仅保留固定版本消费与此口径链接。

## Deep Audit Record

- dispatch audit #audit-20261227-2026-12-27-2600-wi23-final-open-audit-plan-1-8f3c2d61 to wi23cs-open-auditor
- accepted #audit-20261227-2026-12-27-2600-wi23-final-open-audit-plan-1-8f3c2d61 findings=items: P2 3（F-1 v1.0.0 tag 锚仍指旧 digest 3b07d385… 与 live df0e242a… 双 digest 同版本、§7 tag 消费口径失锚 → carrier WI24；F-2 owner doc §2 canonical 行仍钉 295db82da5 与 df0e242a 拼接——从未真实存在过的状态（WI22 漏改面）→ carrier WI24；F-3 Nop 分支自身 docs-for-ai（module-groups 行 + 03-modules stub）仍述 3b07d385…——canonical 仓自述与语料矛盾 → carrier WI24/docs/issues/ 跨仓）+ P3 4（MIGRATION.md 3× 旧 digest（WI21 F-5 豁免前提漂移）；WI21 计划 Verification 模板行 ×2 残留（编辑事故族首个冻结面残留）；遗留豁免零恶化维持；F-7 裁决：F5 再生 ≥3 轮且每轮经手工清单泄漏 stale digest/pin 引用 → 升级为一致性检查脚本 → WI24/docs/issues/）；verdict passes open-ended audit（P0 0 / P1 0，accept-then-tick），报告冻结；WI23 勾选
  > Provenance: docs/audits/2026/2026-12-27-2600-wi23-final-open-audit.md（wi23cs-open-auditor 冷启动对抗式，异于深度审核审计者 wi21cs-auditor 及 wi15-wi22 全体 actor）。字节面全过（diff -r 恒等、双侧 digest df0e242a…、master 零 nop-compat、inventory-check exit 0 @74cb4db6）；失败集中在引用面（tag 锚/owner §2/Nop 侧 docs 旧 digest）。门禁独立实跑全 exit 0（wasm 551 / js 514 / wasm-gc 508+4 / native 554+2；validate-suite+4 自测、recorder 59/59、ci-report、dual-repo-uniqueness、age-docs、receipt-format、plan-status）。live verify SKIP 声明（WI18/WI21 口径）。残留观察 5 项在报告 §Residual Unknowns（Java port 前最高风险：tag 锚与 Nop 侧 docs digest 矛盾窗口）。
- dispatch audit #audit-20261227-2026-12-27-2400-wi21-final-deep-audit-plan-1-4d9e2b7a to wi21cs-auditor
- accepted #audit-20261227-2026-12-27-2400-wi21-final-deep-audit-plan-1-4d9e2b7a findings=items: P2 2（F-1 WI19 计划 frontmatter 仍 active 且缺 Closure 节——状态面不一致 → carrier WI22；F-2 roadmap Current Baseline 仍述 v0.4.0/38 case 与 WI20 [x] 自相矛盾 → carrier WI22）+ P3 4（F-3 仓根游离空目录 undefined/suite.json/（工具路径拼接副作用）→ WI22 清理；F-4 根 README.mbt.md 缺 canonical 指针 → WI22；F-5 MIGRATION.md §3 步骤 5 未注记切换门裁决 → 记录性豁免（裁决在 owner §2/WI20 计划清晰）；F-6 WI16/18 遗留三处终核零恶化 → 豁免维持）；verdict pass（P0 0 / P1 0，accept-then-tick），报告冻结；WI21 勾选
  > Provenance: docs/audits/2026/2026-12-27-2400-wi21-final-deep-audit.md（wi21cs-auditor 冷启动独立，异于既往全部审计/复审 actor）。六维审核独立复算：dual-repo-uniqueness 三要素全过（diff -r exit 0、双侧 --digest 恒等 3b07d385…、master ls-tree 零 nop-compat @ worktree 295db82da5）；④ 链三方 ID 集 220=220=220 差集空、baseline 220/220 @ pin 820abc8e13；⑤ live pins 全锁无镜像分叉；A1 未合并分支状态 + 重开触发条件、A2 placement/anchor 口径声明均在报告显式记录。门禁独立实跑全 exit 0（wasm 551 / js 514 / wasm-gc 508+4 / native 554+2；32 工具自测+recorder 59/59+ci-report；inventory-check exit 3 = HEAD bef81328ff ≠ pin 820abc8e13 共享 worktree 漂移守卫正确行为，scoped 如实记录）。live verify SKIP（WI18 基线口径，声明）。
- dispatch audit #audit-20261227-2026-12-27-2000-wi17-stage2-open-audit-plan-1-b7e03a2c to wi17cs-auditor
- accepted #audit-20261227-2026-12-27-2000-wi17-stage2-open-audit-plan-1-b7e03a2c findings=items: P2 2（F-1 recorder verify 相对 --nop-dir 下 driver-cli workRoot 按 cwd 拼接 vs CLI 自身 cwd 解析 -o → 产物落错目录、同 case 相对 fail/绝对 pass 实跑复现——下次再生/重录 177 cli case 全量假 fail 风险，方向保守非假 pass → carrier WI18；F-4【对抗复核新发现】/tmp/nop-baseline-report.json suiteDigest=759a596a… 与 WI15 终态 c0ae83fe… 及现冻结 1437144fc9… 双失配且 mtime 早于 WI10-14 语料 commit、失配未披露——recorder-nop pass note 的 oracle 身份悬空 → 全量重录/重验+重钉一致基线归 WI18，31 FAIL 重审义务同轮）+ P3 3（F-2 inventory yaml-config 族异质混合桶但后缀级对账无整族漏项 → WI18 顺手拆桶；F-3 WI15 报告「59 case excludePointers」不可复现（实测 41 case/71 指针）→ 记录性豁免；F-5 遗留观察复核（runner_tests 注记粘连、report-cli stdout、core.mjs:560 过期注释）→ 记录性豁免）；verdict pass-with-findings（P0 0 / P1 0，accept-then-tick），报告冻结；WI17 勾选
  > Provenance: docs/audits/2026/2026-12-27-2000-wi17-stage2-open-audit.md（wi17cs-auditor 冷启动对抗式审计，异于 wi7cs/wi15cs 审计者及 wi16cs 全体 actor）。WI15 处置对抗复核：F-1/F-2/F-3/F-6 fixed-verified 源码级核实（含 EISDIR/空文件 loud 对抗推演）、豁免维持；WI16 reverify scoped 声明以 --nop-dir override 实跑再现 exit 3 证实诚实；not-run 词汇诚实（220/220 无冒充）。偏差声明：live verify 完成 scoped 子集实跑（pinned jars：dict-convert/error-unsupported/orm-diff/h2-migrate 真实 H2 JDBC 全 pass、jar pin 相符），全量 220 超窗未完成归 WI18。门禁独立实跑全 exit 0（wasm 551 / js 514 / wasm-gc 508+4 / native 554+2；digest 1437144fc9…；32 工具自测+recorder 58/58+ci-report；inventory-check exit 3 = HEAD 820abc8e ≠ pin 1efa1c25 守卫正确行为）。
- dispatch audit #audit-20261227-2026-12-27-1800-wi15-stage2-open-audit-plan-1-c91e4b6d to wi15cs-auditor
- accepted #audit-20261227-2026-12-27-1800-wi15-stage2-open-audit-plan-1-c91e4b6d findings=items: P3 7（F-1 清单 nopDir 宿主绝对路径 → WI16+ 下次 pin 再生时 repo-relative；F-2 loadRecordMeta catch-all null 使损坏 meta 静默绕过 H-4 jar-pin 门（新危害链）→ WI16+ 仅捕 ENOENT；F-3 全文档指针 "" JS/MBT 分歧（WI9 遗留，语料未用）→ WI16+ 对齐或契约禁用；F-4 record-meta 逐时刻 suiteDigest vs 终态（WI12 遗留）→ 记录性豁免（WI16+ 可选注记）；F-5 WI14 日志自测计数措辞 → 记录性豁免；F-6【新】cli convert error-face 把 java.lang.IllegalArgumentException 异常类名 prose 钉进断言 vs 31 个 db-migration FAIL 形态刻意排除 errorMessage——批量内错误面教义不一致（宿主异常类名耦合风险）→ WI16+ 在 drivers/cli/convert.md 记 per-face 判据；F-7【新】plan「82 重复 relPath」措辞不当（实为 171 物理文件/82 唯一 relPath/89 重复拷贝，corpus 与文档自洽）→ 记录性豁免）；verdict pass-with-findings（P0 0 / P1 0 / P2 0，无 P0/P1 即 accept 规则），报告冻结；WI15 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-27-1800-wi15-stage2-deep-audit.md（wi15cs-auditor 冷启动独立，≠ wi5cs-auditor/wi7cs-auditor）。八维审计独立重算全吻合：orm 171/82/89 三元组、-copyN slug 覆盖 171/171、输入字节哈希 221/221 命中清单 SHA 集、FAIL 形态分形 ×10/×19/×2/×1 与断言精确吻合且教义裁决成立（exitCode+errorCodes 强于 not-run）、dialectRegistry 21=18+3 完整、13 方言 requires+not-run 诚实、泄漏 grep 干净、矩阵 7 面 not-run 无冒充。门禁独立复跑全 exit 0（wasm 550 / js 513 / wasm-gc 507+4 / native 553+2；digest c0ae83fe…；55/55+4 validator 自测；ci-report+--self-test）；inventory-check exit 3 = HEAD 漂移守卫正确行为（a45a6a9c ≠ pin ec71fe49，清单再生为 WI16+ carrier 动作）。live verify 以 /tmp 报告 pass=220 + 自测替代并声明。
- dispatch audit #audit-20261227-2026-12-27-0800-wi5-stage1-deep-audit-plan-1-60a9d317 to wi5cs-auditor
- accepted #audit-20261227-2026-12-27-0800-wi5-stage1-deep-audit-plan-1-60a9d317 findings=items: P2 1（F-1 recorder compare.mjs 经 JSON.parse Double 丢失数字词面——>2^53 词面在 Nop verify 路径违反 owner §5 词面精确口径 → carrier WI6）+ P3 4（断言短名 vs owner 全名（WI2）；numeric-close NaN/signed-zero/多容差分支未直测（WI3）；>9 位指数词面两实现均报 invalid（WI3）；record/verify exit-code 约定差异无 README 对照（WI4）——均既有登记现实确认，无新 carrier）；verdict pass（P0 0 / P1 0），报告冻结；WI5 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-27-0800-wi5-stage1-deep-audit.md（wi5cs-auditor 冷启动独立审计，未复用本仓其他审核 actor）。七面清单全绿：外部边界无泄漏（XNode 仅出现在 driver 契约禁止条款）；input xdef 与 Nop 上游逐字节一致（sha256 8acbb808…）；两实现 comparator/断言语义逐行比对除 F-1 外一致、自测抽样非 tautology；record 只写 staging（gitignored）、verify 只读 + digest 交叉核对、runner 零写路径；Nop 事实链真实（HEAD 7154bbd951、jar 在位、/tmp 基线报告 pass=2 + digest 628cd713… 一致、graphql 401 信封无时间戳/jwt/随机字段）；格式四面（suite.json/schema/validator/README）同口径、embed digest 同源实测；门禁独立复跑全 exit 0（wasm 543 / js 506 / wasm-gc 500+4 / native 546+2）。WI6 修复范围预判：recorder 词面保留解析（或显式裁决子范围 + 全测试注记）。
- dispatch audit #audit-20261227-2026-12-27-1000-wi7-stage1-open-audit-plan-1-7a1b4e02 to wi7cs-auditor
- accepted #audit-20261227-2026-12-27-1000-wi7-stage1-open-audit-plan-1-7a1b4e02 findings=items: P1 1（H-1 live defect：WI6 parseJsonLexeme 使 corpus 读入的断言值变 JsonNumber，evalAssertion 的 http-status/array-length 分支 `Number(a.value)`→NaN→两 active case 必然误判 failed——node 探针实证；自测盲区=只喂 plain-object 断言值 → carrier WI8）+ P2 3（H-2 F-1 修复未覆盖 driver actual 输出侧——JSON.stringify 塌缩 >2^53/1e400/-0 → WI8；H-3 record-meta 缺 suiteDigest/input 文件 pin，staging→active 人工审核无机械防错 → WI8；H-4 cli oracle pin 仅 git HEAD、jar 无 SHA-256 → WI8）+ P3 4（H-5 safeCaseDirName 非单射；H-6 record --out 可写 suite/ 内；H-7 parseJsonLexeme 重复键 last-wins vs validator 拒绝（digest 字节守卫掩盖）；H-8 mock 驱动绕过 resolveCliJar/work-root/exit-code 路径 + \u 转义/代理对边界两实现均未测）——全部 carrier WI8；verdict needs revision（P0 0），报告冻结；WI7 按 accept-then-tick 勾选
  > Provenance: docs/audits/2026/2026-12-27-1000-wi7-stage1-open-audit.md（wi7cs-auditor 冷启动开放式审计，≠ wi5cs-auditor）。门禁独立复跑全 exit 0（wasm 543 / js 506 / wasm-gc 500+4 / native 546+2；digest 628cd713… 重确认；16/16+7/7+19/19 自测）。WI8 修复范围预判：H-1 词面感知断言求值 + corpus 读入形态自测；H-2 actual 输出侧词面保留；H-3 record-meta 加 digest/input pin；H-4 jar SHA-256；P3 酌情顺手。
