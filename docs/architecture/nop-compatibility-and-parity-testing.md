# Nop 兼容与对照测试规范

> 定位：规定如何用 [nop-compat 兼容性测试套件](nop-compat-suite.md) 验证 [Nop 兼容性范围设计](nop-compatibility-scope.md) 定义的外部边界，以及如何持续贡献、录制和审计套件。套件的模块划分、case 格式、目录结构、比较器与版本以 [nop-compat-suite.md](nop-compat-suite.md) 为唯一 owner；本规范不重复定义格式。
> 适用：`nop-moonbit` 的 `nop-*` module、`nop-compat` 套件的贡献者及后续迁移到 `nop-entropy` 后的维护者；`nop-chaos-flux`、应用项目与宿主面按各自 owner doc 引用。
> 依据：Nop 上游只读参考 `~/app/nop-entropy/docs-for-ai/02-core-guides/testing.md`、`~/app/nop-entropy/docs-for-ai/03-runbooks/write-tests.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/api-and-graphql.md`；本仓 [nop-moonbit-module-map.md](nop-moonbit-module-map.md)、[nop-moonbit-naming-and-packaging.md](nop-moonbit-naming-and-packaging.md)、[测试策略与写法](../moonbit-guide/03-engineering/testing.md)、[测试迁移方案](../moonbit-guide/07-porting-difficulties/nop-chaos-flux/05-test-migration.md)。

## 1. 判定口径

**通过 Nop 兼容性 = 在声明支持的外部界面/DSL 子集上，通过固定版本 `nop-compat` 套件的全部 active cases。** 套件是唯一验收权威；对应外部范围见 [nop-compatibility-scope.md](nop-compatibility-scope.md)（HTTP/REST/GraphQL/RPC、加载的 DSL/模型/模板/配置文件、持久化与交换格式、声明的 CLI；不包含内部类/方法 API、`XNode` 方法集或内部单测）。数据库层兼容另有全量门槛：固定 Nop 版本的全部内置 `*.orm.xml`（及引用内置模型）与其他内置模型/DSL 文件必须全量纳入套件与支持（见范围设计 §4.5），不能以自写/示例模型替代。

对照必须满足：

- **INV-C1 Nop oracle**：Nop 参考实现及其固定版本产生的外部行为是唯一真值；`expected/` 与关键期望只能来自 Nop 参考侧在固定 commit、固定配置/时钟/种子下的实际运行，经审核后进入套件。
- **INV-C2 边界级数据**：case 只通过外部边界或设计允许的语义投影输入/观察；输入/期望/声明式断言以可复用文件为默认，不把内部类/方法、AST/XNode 节点形状或未公开接口作为兼容证据。
- **INV-C3 单一套件**：兼容性 case/expected/断言只在 `nop-compat/suite/`（迁移后为 `nop-entropy` 的 `nop-compat-suite`）中定义一次；各语言 runner/adapter 消费固定套件版本，不各自维护 expected/第二套 case 语义。内部单元测试可以自由存在，但不算兼容性通过证据。
- **INV-C4 端口只 verify**：只有 Nop 参考侧 adapter 允许 record/更新 expected；任何 port/MoonBit runner 只读 verify，不得改写 expected、删除断言或静默跳过失败 case；失败/未运行项必须保留在报告中。
- **INV-C5 持续纳入**：被认定需要兼容的行为（来自 Nop 现有外部测试、接口/DSL 语义、缺陷回归、边界与审计发现）必须整理成套件格式持续加入并在 Nop 参考侧通过；端口在实现/修复同一能力时同步提供 adapter/验证，不以私有测试替代套件通过。
- **INV-C6 仲裁**：Nop 当前行为与上游测试/文档有歧义或缺陷时按 §4 登记上游问题与本地 carrier；不得猜测新语义写进 expected，也不得用 MoonBit 实现反向刷新 Nop 期望。

## 2. 套件与参考基线

- 套件当前在 `nop-moonbit` 的 `nop-compat/` 孵化，成熟后迁移到 `nop-entropy` 的 `nop-compat/` Maven 模块组；目录、子模块、格式与迁移条件见 [nop-compat-suite.md](nop-compat-suite.md)。
- 每个 active case 有稳定的 `<surface>:<feature>#<scenario>` ID、输入文件、Nop 参考侧期望输出和声明的比较器/断言组；格式、ID、目录映射、比较器与报告规则由套件 schema 和设计文档定义，不在本规范另立一份。
- 参考侧使用自动或半自动 record 流程生成 expected；expected 变更必须在套件版本/审核中可见并说明原因。端口侧记录其验证所用的 `suiteVersion`、来源 commit、运行命令、支持后端矩阵和逐 case 结果摘要。
- 迁移前 Nop 参考侧的 `record` 与只读 `verify` 由 `nop-compat/recorder/nop/` 临时工具承担（record 候选先写暂存目录经审核才进 `expected/`；verify 跑固定 Nop 参考基线并输出统一状态报告）；迁移后由 `nop-compat-nop` 接管。
- 套件之外的私有/本地测试属于实现质量与开发反馈，不作为兼容性证明；也不要求把 Nop 所有内部类/DTO/私有方法测试逐条迁移。

## 3. 持续贡献与验证流程

每当出现新的需要兼容的测试/行为（修复缺陷、补齐支持面、扩展 DSL 子集、审计发现、上游新增外部契约等），按以下顺序落套件而不是只加私有测试：

1. **确认外部范围**：按 [nop-compatibility-scope.md](nop-compatibility-scope.md) 判断是否外部可见行为；外部场景则继续，纯内部方法/类结构/测试辅助 API 不进入兼容套件。
2. **提取/整理外部语义**：从 Nop 文档、源与已有测试中提炼同一外部输入/输出语义；能复用输入文件与期望输出时优先，不按 JUnit 方法或 Java 类逐行翻译。
3. **Nop 参考侧先行**：缺少外部 case 时先在 Nop 参考实现/其测试中补同语义外部行为并由 Nop 参考 adapter 运行；按套件格式 record 输入、expected、必要断言/代码 check，审核 diff 并提交 active case（必要时 bump suiteVersion）。
4. **端口实现并 verify**：同一 case ID、同一输入/expected 在端口 adapter 上运行；修复差异到全部受检验 case 通过；不能通过时保留 `fail` 或按套件 §7 报 `not-run` + reason（不计通过），不能用修改 expected、跳过/删除 case 或切到内部断言规避。
5. **复核与报告**：plan/审计记录包含套件版本/commit、声明支持的外部面、active case 的 `pass/fail/not-run/error` 计数、`not-run` reasons、code checks、后端/宿主矩阵与偏差 carrier；独立审核核对套件、runner、adapter 和结果口径一致。

对复杂/微妙内容：先尽量外部化为输出文件或标准声明式断言；只有确实无法外部化、且同一语义在 Nop 参考 adapter 和端口 adapter 均可执行时，才按套件设计加入同名 `codeChecks`。代码 check 不取代主输出比较，不能断言内部 `XNode`/AST 方法或私有结构。

## 4. 差异、未运行与例外

兼容 finding 只存在于外部兼容面的失败/偏差：

| 类别 | 判据 | 处置 |
| --- | --- | --- |
| `port-defect` | Nop 外部行为由 oracle 确认，端口未通过套件 case | 修端口/adapter；补必要实现测试；重跑套件并记录证据；carrier 为 roadmap WI/fixing plan/issue |
| `suite-case-defect` | case 的输入/expected/断言/比较规则本身有误或含糊 | 修套件（优先在 Nop 参考侧重新验证/record 并审核）；端口不能自行改 expected；carrier 为套件/问题 WI/issue |
| `upstream-ambiguous` / `upstream-defect` | Nop 行为歧义、不确定或疑似上游缺陷 | 先在上游确认/补测试或开 issue；未裁决前不猜结果、不写进 active expected；上游 issue 是外部依赖引用，本地唯一 audit carrier 为 roadmap WI/fixing plan/issue |
| `not-run` | 外部 case 在当前运行环境/支持矩阵未执行：缺宿主/服务（`host-unavailable`）、后端不支持（`unsupported-backend`）或缺适配能力（`missing-capability`） | 报告状态按套件设计 §7 统一为 `not-run` 并附 `reason`（枚举值见套件设计），不计通过；由套件/适配器的需求标签与 carrier/重开条件约束；不把未运行算作通过 |
| `platform-difference` | 语言/宿主导致、无法满足某外部 case 语义或执行后结果不同 | 不算该 case 通过、不能据此声称对应外部能力兼容；若未执行按 `not-run`+reason，若执行不一致则 `fail`；记录为端口限制（owner doc + issue/WI carrier），只有套件版本显式裁决排除的 case 才不计入该范围 |

任何开放 action、失败 case 或未运行项必须有审计允许的唯一 carrier（未勾选 roadmap WI、fixing plan 或 `docs/issues/` 的 `ISS-NNNN`）；owner doc 只记录已接受真值/限制，不充当 finding carrier。报告是冻结证据，进度只在 carrier 更新（见 [audit-execution.md](../age-guides/audit-execution.md)）。内部类/方法/AST 表示差异不是兼容 finding。

## 5. 交付与审计门

**每个声明支持外部兼容面的 module/plan 必须：**

1. 按 [nop-compatibility-scope.md](nop-compatibility-scope.md) 声明已支持的外部面/入口/DSL 子集/格式版本；无外部兼容声明则明确写“无 Nop 兼容声明”，内部测试按普通实现质量验收。
2. 通过固定 `nop-compat` 套件中该支持范围的全部 active cases（含成功、边界、拒绝/错误与声明的外部状态效果；若套件尚无对应 active cases，需先按 §3 纳入 case，不能以无 case 视为通过）。
3. 用 `nop-compat` 指定的 runner/adapter 产出逐 case 报告，状态只用套件设计 §7 的 `pass | fail | not-run | error`；未执行统一 `not-run` + `reason`（`host-unavailable`/`unsupported-backend`/`missing-capability`），不得算通过或用自造词（如 host-only/unsupported）混写。MoonBit 纯逻辑支持面按声明覆盖目标后端（如四后端），I/O 支持面按声明矩阵（如 native + classic wasm）。测试数据、case ID、错误码/响应名称取自套件原文件，不在本地分叉。
4. 在 plan Verification/Closure 或审计记录给出：套件 `suiteVersion`/来源 commit、支持范围、active case 的 `pass/fail/not-run/error` 计数、code checks、后端矩阵、carrier、not-run reasons 与失败复现命令。
5. 独立深度审核、自动修复、独立开放式审核与闭环审计均核对：兼容范围边界、套件 case/expected 与 Nop oracle 一致性、端口 verify 未改 expected、所有开放项有 carrier、未用内部测试冒充兼容。

**完成口径**：对应外部能力可宣称“通过 Nop 兼容”当且仅当套件固定版本的适用 active cases 全部为 `pass`，且所有未解决差异/`not-run`/`error` 项有 carrier；没有 active cases、只跑一侧、仅内部测试对照或把 `not-run`/`error` 算通过，均不得宣称。内部单测及 Nop 原始测试数量不构成兼容证据；不要求 Nop 每个类/方法都有 MoonBit 对应物。宣称**数据库层兼容**时还必须通过内置 ORM/模型全量清单与各声明数据库方言的实际 schema/DDL/迁移对照 cases。

## 6. 版本与迁移

- 套件格式/schema、driver 契约、比较器与 `suiteVersion` 归 [nop-compat-suite.md](nop-compat-suite.md)；本规范只约束使用/贡献/审查流程。
- 迁移前后保持同一套件 ID/输入/expected/断言语义；由套件迁移 WI 切换 canonical 归属并在本仓保留固定版本消费者；两仓不得并行维护两个 authoritative suite。
- 迁移后 `nop-entropy` 持有 `nop-compat` 模块组与参考 record 能力；`nop-moonbit` 保留 MoonBit runner/adapter，消费固定版本套件并把报告回填到对应 plan/CI。

## 7. 最小检查清单

- [ ] 外部范围及声明支持面已写清；没有把 `XNode`/内部类方法/内部单测当兼容对象
- [ ] 需要兼容的行为已在 Nop 侧以外部场景验证并整理进 `nop-compat/suite/`（稳定 case ID、输入、Nop record expected、必要声明式断言）
- [ ] 端口实现/修复使用同一输入/expected/断言 verify；未改 expected、未跳过/删除失败 case；需要时补同名 code check（仅最后手段）
- [ ] 套件版本/commit、逐 case 状态（`pass/fail/not-run/error`）、`not-run` reason、后端/宿主矩阵、失败/未运行项与 carrier 进入 plan/audit 证据
- [ ] 新增/修改 expected 经过 Nop 参考侧重新验证与审核；没有静默重录或放宽比较
- [ ] 套件/schema/driver 的持续优化有版本记录、无重复事实源与未经审核的语义变化
