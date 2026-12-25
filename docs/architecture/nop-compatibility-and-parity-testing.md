# Nop 兼容与对照测试规范

> 定位：Nop 平台（Java/TS 参考实现）到 MoonBit 移植的横向技术标准：规定哪些规范面必须与 Nop 对齐，以及如何在本仓与 Nop 平台仓库维护同语义测试并做平行对照。
> 适用范围：`docs/architecture/nop-moonbit-module-map.md` 列出的全部 `nop-*` module 及后续移植工作；`nop-chaos-flux`、应用项目与宿主绑定面按各自 owner doc 另行立项时引用本规范。
> 依据：Nop 上游只读参考 `~/app/nop-entropy/docs-for-ai/02-core-guides/testing.md`、`~/app/nop-entropy/docs-for-ai/03-runbooks/write-tests.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/error-handling.md`、`~/app/nop-entropy/docs-for-ai/02-core-guides/code-style.md`；本仓 [nop-moonbit-module-map.md](nop-moonbit-module-map.md)、[nop-moonbit-naming-and-packaging.md](nop-moonbit-naming-and-packaging.md)、[测试策略与写法](../moonbit-guide/03-engineering/testing.md)、[测试迁移方案](../moonbit-guide/07-porting-difficulties/nop-chaos-flux/05-test-migration.md)。

## 1. 兼容性口径

**兼容 = 同一输入、上下文与外部条件下，两个实现产生相同的可观察结果；不是 Java 源码形态、包结构或 API 签名相同。** Nop 参考实现及其测试是 oracle（真值源），MoonBit 移植是实现方（受验方）。对照测试既验证行为，也暴露嫁接错误的“假兼容”。

### 1.1 必须与 Nop 对齐的规范面

| 规范面 | 必须对齐的内容 | 对照落点 |
| --- | --- | --- |
| 能力边界与操作集 | 与 module map §2/§6 和 Nop 源一致的职责、入口操作、参数语义；收窄或扩展必须按 owner doc 登记 | module 的公开操作/类型；上游接口与实现锚点 |
| 对外名称与契约标识 | 对外可见的 xdef/xmeta 名、GraphQL type/field/action 名、配置键、错误码、字典名/项编码、数据字段与别名、VFS 路径、协议/状态名；互操作方看到的名称不得自行改名 | 双仓同名测试输入；名称级快照/清单 |
| 值、数值与文本语义 | `Value`/`Dec` 的数值与定点语义、scale/舍入、null 与 undefined/missing 区分、空值、整数/浮点边界、NaN/±Infinity/-0、Unicode 码点与字节、日期时间/时区；locale 相关行为只在与上游一致时生效 | 值向量 + 规范化比较（§4） |
| 错误契约 | 公共/跨模块 API 的错误码、必需参数、错误分类/是否回滚、传播到边界的响应形态；模块内部错误按 owner doc 声明的错误类别/类型比较（上游两档：公共 API 用 `ErrorCode`，内部可用模块异常类 + 英文消息）；错误消息文本只在 owner doc 规定为契约时比较 | 上游 `NopException`/`ErrorCode` 或模块异常类对照 MoonBit checked error；按 §4 错误规则断言 |
| 序列化与编解码 | JSON/XML/YAML/record/DTO 的字段名、别名、默认值、未知字段策略、规范输出；二进制/协议报文的字节布局、校验、舍入/截断 | golden 向量或字节级比较；解/编码往返测试 |
| 查询/SQL | EQL/AST 与 `SqlDesc` 语义、参数绑定（值不进 SQL 文本）、方言能力矩阵、排序/平局、分页、NULL 顺序、聚合边界 | 规范化 `SqlDesc`/SQL 文本比较；或同引擎、同 schema/数据/事务下的执行结果对照 |
| 状态、流程与事务 | 状态集合与转移守卫、事件顺序、幂等、版本/并发冲突、提交/回滚结果、补偿、丢弃/背压计数 | 输入序列 → 状态/输出轨迹向量 |
| 时间、异步与并发 | 超时/取消/deadline 的可观察语义、异步结果顺序、有界队列/拒绝行为；时间源必须可注入以便复现 | 手动时钟/调度器 + 确定性向量；不靠真实 sleep |
| 配置、IoC 与生命周期 | 配置键、覆盖优先级、profile/动态变更语义、bean 作用域与生命周期事件、插件状态/coeffect 边界；实现机制可显式化，行为须对齐 | 配置输入 + 解析/生命周期轨迹对照 |
| 模型与生成物 | 元模型/ORM 模型语义、表/列/约束/DDL 与迁移 SQL 的可观察语义、codegen 输入输出的契约部分 | 模型输入 → 规范化产物/实际 DDL 执行对照 |

内部 Java 类与 MoonBit 类型的对应关系登记在 module 的源映射/parity manifest 中；**只有对外名称与语义必须同名同义**，内部实现可遵循 MoonBit 命名与包布局规范。

### 1.2 不要求兼容、不得冒充对照的差异

以下属于**实现形态或宿主职责**，不计为不兼容，也不能拿它们充当行为等价的证明：

- Java 类层次/包名/注解/反射/字节码/JVM 对象同一性、线程池或 executor 的具体实现、异常栈、日志文案与顺序、Java 序列化内部形态。
- Spring/JDBC/Netty/Quarkus、浏览器/React/Chrome e2e、真实外部服务连接等宿主绑定面（module map §6.8）。上游这类测试保留为宿主侧 oracle；其中可下移的纯内核语义才按本规范迁成向量，其余显式标 `host-only`，不得计为已迁 parity。
- MoonBit 侧按 [nop-moonbit-naming-and-packaging.md](nop-moonbit-naming-and-packaging.md) 采用的函数命名、包目录、错误类型/装饰语法；对应的行为契约仍受 §1.1 约束。
- 原文没有契约承诺的 Java 细节（如未声明的 map 迭代顺序、默认格式化空白、异常 prose 文本）。若实际被外部依赖，先补 owner doc 证据，再升格为兼容约束。

## 2. Oracle、版本与双仓修改规则

- Nop 仓库、被对照 module/path、**完整 commit**、上游测试类/方法与命令必须固定记录在 parity manifest；禁止用“最新 Nop”代替固定版本。上游参考仅作事实取证，本仓的修改不得回写或篡改上游测试来对齐 MoonBit。
- **上游先行的单向权威**：预期行为以 Nop 为准。需要新用例时，先在 Nop 平台仓库新增/修订同语义 JUnit 测试并证明通过，再在本仓以相同语义实现测试/向量。MoonBit 实际输出不能反向写入 Nop 期望；不得通过 `--update`/刷新 golden 把移植偏差洗成新基线。
- 需要编辑 Nop 平台仓库时遵循 [nop-git](../../.agents/skills/nop-git/SKILL.md) 的 Cross-Repo Fixes 纪律：在独立的上游工作区/分支（`wt/<topic>`）修改并发布到下游可拉取的提交，记录 upstream commit、测试命令与结果；不得直接修改本仓的只读上游参考 checkout。未获上游写入授权时，只登记上游 issue/clarify 与本仓 blocker carrier，不伪造上游验证。
- Nop 侧新增或修改测试遵循上游 `docs-for-ai/`：纯逻辑用 `BaseTestCase` + `CoreInitialization`，需要容器/DB 时按上游规则用 `@NopTestConfig`/基类；快照测试按 `JunitAutoTestCase`/`_cases` 使用；**每个测试必须触及 SUT 且有显式断言**，快照必须配业务语义断言；时间由冻结/可推进时钟控制，异步测试带超时，禁止 `sleep` 当同步。上游 `_cases`/`@var:` 是 Nop 自己的录制机制，不是跨语言契约，不能原样搬进 MoonBit 向量。
- Nop 侧修改同时遵守 Nop 仓库自己的 AGENTS、生成文件与工作流规则；本规范只定义兼容与对照契约，不授权越权修改。
- 上游行为变更先落 Nop 测试，再更新共享向量/parity manifest；对应 module 的 MoonBit 测试重新对照后按新结果验收。上游测试被删除/改名时同步处置 manifest 与孤儿向量，不能静默丢失覆盖面。

## 3. 双仓同语义对照测试

### 3.1 对照类型

| 类型 | 做法 | 适用 |
| --- | --- | --- |
| `ported` 迁移测试 | 把 Nop 既有测试的语义（输入、场景、断言、边界）迁为 MoonBit 测试；Nop 原测试保留/补充并作为同一 parity id 的另一侧 | 上游已有、无语义歧义的单元/契约测试 |
| `differential` 差分向量 | 用同一份输入向量分别驱动 Nop 与 MoonBit 实现，按声明的比较器规范化后逐项比对 | 表驱动用例、解析/求值/编解码/golden 数据、批量行为 |
| `contract` 契约补充 | 上游没有或表达不清的行为，先在 Nop 侧新增同语义测试并跑绿，再在 MoonBit 侧加同语义测试与向量 | 边界、错误路径、回归锚点 |

`ported` 测试不等于逐行翻译：允许用 MoonBit 表驱动/黑盒测试形态（见 [测试策略与写法](../moonbit-guide/03-engineering/testing.md)），但必须保持同一输入、同一可观察断言与同一错误分类。`contract` 测试在没有 Nop 侧同语义测试/向量前不算 parity 完成。

### 3.2 标识与文件位置（默认契约）

```text
docs/registries/nop-parity.json         # parity manifest：AGE 权威机器可读注册表（schema + validator 在 tools/）
parity/vectors/<module-short>/<feature>.json
```

- manifest 归入 `docs/registries/`（人工维护的权威映射/分类数据，不是状态台账）；首次落地时按 [doc-organization.md](../age-guides/doc-organization.md) 建目录、schema 与 validator，并在 `docs/index.md` 登记。向量文件归入根 `parity/vectors/` 作为测试数据，不复制到 `docs/`。
- `Parity ID`：`<moonbit-module-short>:<upstream-test-FQCN>#<method>`（例如 `nop-eql:io.nop.orm.eql.parse.TestEqlParser#testParse`）。`contract` 类型使用上游新增测试实际的 FQCN#method。MoonBit 测试名或紧邻注释携带该 ID；manifest 同时记录实际文件/测试名，作为唯一映射源。
- 向量用例 ID 在 `<module-short>/<feature>` 内稳定唯一；manifest 把 `parity_id`、向量文件、用例 ID、Nop 侧锚点、MoonBit 侧测试位置绑定在一起。
- manifest 是**定义台账**（映射与分类），不是执行状态台账；每次运行结果写入 plan 的 Verification/Closure、审计报告或 CI 记录，不在 manifest 中维护绿/红状态。
- 共享向量用严格 JSON（UTF-8、无注释、文件名 `<feature>.json`），其 expected 必须来自 Nop 侧实际测试运行/上游断言（记录上游 commit）；Nop 侧按其测试资源布局放同内容副本，manifest/脚本记录 SHA-256 校验一致性。`parity/vectors/` 是跨语言**编写/交换源**，不是 MoonBit 测试运行期读取路径。
- MoonBit 侧的 `portable` 向量测试必须自包含：由生成器把 JSON 转成随包提交的内联表/编译期常量测试数据（或经宿主构建显式编译期嵌入），生成物记录生成器、源向量 SHA-256 与用例 ID；提交前用生成/校验命令确认生成物与 JSON 同步；不得假设测试能从 repo 根或其它 module 目录读文件。只有真实数据库、网络、二进制夹具等无法编译期化的用例才走运行期夹具，且必须标 `backend-limited` 或 `host-only`，只在声明的支持后端执行，其余后端标 unsupported，不冒充通过。

> 以下 JSON 仅示意字段结构，不是可直接入库的上游断言；实际用例的 expected 必须来自固定上游 commit 的实际测试运行。

```json
{
  "schema": "nop-parity-vector/1",
  "module": "entropy-cloud/nop-eql",
  "feature": "eql-parser",
  "cases": [
    {
      "id": "select-basic",
      "input": { "sql": "select o.id from NopOrder o where o.status = 1" },
      "expected": { "ok": { "ast": "…canonical projection…" } },
      "comparison": "normalized-json"
    },
    {
      "id": "unknown-alias",
      "input": { "sql": "select x.id from NopOrder o" },
      "expected": { "error": { "code": "nop.err.eql.unknown-alias", "params": { "alias": "x", "propPath": "x.id" } } },
      "comparison": "exact"
    }
  ]
}
```

- manifest 每条至少含：`parity_id`、`kind`（ported/differential/contract）、`upstream`（repo、commit、module path、test FQCN#method、command）、`moonbit`（module、test file/name 或 null）、`comparator`（profile + 任何 tolerance）、`boundary`；测试执行状态不入 manifest。
- `boundary`（每条必填）取值及必填字段：
  - `portable`：`moonbit` 必填；纯逻辑向量以生成的内联/编译期测试在 module 声明的全部支持后端执行；
  - `backend-limited`：`moonbit` 必填，并写 `supported_backends` 与不支持面/原因；只在声明矩阵内算通过；
  - `host-only`：不能在 MoonBit 侧执行，保留上游测试为 oracle；`moonbit` 可为 null；必须含 `carrier`（审计允许的载体：未勾选 roadmap WI、fixing plan 或 `docs/issues/` 的 `ISS-NNNN`）与 `reopen_trigger`；不运行不算通过；
  - `not-applicable`：无对应可移植语义的 Java/UI/e2e 等；`moonbit` 可为 null，同样必须含 `carrier`、`reopen_trigger` 与理由；
- `deviation` 是独立的可选字段，不属于 `boundary`：`{owner_doc, reason}` 记录已接受的平台差异真值（`platform-difference` 记录必填，并按其执行面选 `portable`/`backend-limited`/`host-only` 作为 `boundary`；`host-only` 时按上条带 `carrier`/`reopen_trigger`）。若该 deviation 仍有开放 action，必须另带 `carrier`/`reopen_trigger`；owner doc 只记录接受的偏差，不充当 finding carrier。
- `moonbit` 在 `portable`/`backend-limited` 必填，在 `host-only`/`not-applicable` 可为 null。

### 3.3 覆盖与断言密度

- 每个 module 的每条行为验收条款至少绑定一个 parity 用例，或显式登记为 `host-only`/`not-applicable`（带 `carrier` + `reopen_trigger`）或 `platform-difference`（owner doc + manifest `deviation`，有开放 action 时另带 `carrier`）；无登记即缺口。
- 至少覆盖该行为面 Nop 侧已定义的正常、边界、错误与空/缺失状态；Nop 测试没有覆盖的已知边界，按 §3.1 `contract` 先补 Nop 测试。只有成功路径的对照不能宣称行为一致。
- 测试必须断言 SUT 的可观察契约；日志打印、仅结构快照、只断言 JDK/标准库行为均不算 parity。长快照必须有核心字段的显式断言锚点（承袭 Nop 测试规范的“快照保护结构，断言保护语义”）。
- 不得把 `examples/` 级旧原型/示例测试或宿主 live 测试的通过数充当新 module 的 parity 覆盖（测试归因以 module map §7 为准）；同一语义重复实现之间的对拍必须注明哪一侧是 Nop oracle、哪一侧是 MoonBit 待验实现。

## 4. 规范化与比较器

比较器按行为面显式选择，并在 manifest/向量用例中声明；不得用“看起来差不多”的默认规则。

| 对象 | 默认比较 | 允许的规范化 / 禁止的伪装 |
| --- | --- | --- |
| JSON/结构体 | 规范化 JSON 值相等 | 对象键顺序/无意义空白可忽略；数组顺序保留；仅当契约声明为无序集合/映射时才按规范编码排序；`null`、缺失键、空串/空数组必须是不同值 |
| 整数/定点/浮点 | 整数与定点精确；浮点按 IEEE 值比较 | 十进制保留 scale/舍入语义；NaN 按 NaN 类比较、禁止 NaN 直等；`-0.0`、±Infinity 按契约区分；容差（ULP/绝对）只允许用例级显式声明，禁止全局放宽 |
| 字符串/字节 | Unicode 码点序列或字节序列精确 | 不做 locale/case-fold/换行/编码归一化，除非上游契约规定了该归一化；Java UTF-16 索引/长度若对外可见，必须作为独立用例对照或登记偏差 |
| 错误 | 公共/跨模块错误契约比较 `errorCode` + 规定参数；模块内部错误按 owner doc 声明的异常类/类别比较；分类/回滚一致（上游两档：公共 API 用 ErrorCode，内部可用模块异常类 + 英文消息） | 错误 prose、异常栈、本地化文案不作契约断言（除非 owner doc 明确规定其为契约）；禁止只断言“抛了错误”而丢失已有的错误码/分类/参数 |
| 时间/随机 | 注入固定时钟/种子后精确 | 禁止真实墙钟、时区环境、UUID/序号自动生成进入预期；无注入能力时先补可注入接口或登记 host-only/deviation |
| SQL/SqlDesc | 语义投影 + 参数绑定 + 方言能力位 | 若 `SqlDesc`/SQL 文本本身是公开契约则做文本比较（仅允许声明的空白/关键字大小写归一化）；否则在**相同数据库引擎、版本、schema、初始数据与隔离级别**执行对照，结果集保持契约顺序 |
| 快照/golden | 作为输入或结构证据 | 仅作辅助；必须另有语义断言；禁止从 MoonBit 实际输出重录 Nop 期望；禁止用通配符/掩码吞掉差异字段（非确定性字段应消除，或显式登记排除及理由） |

比较器的输入/输出摘要（每次对照的向量计数、差异项）必须进入 plan 验收记录或审计报告，不以口头“对拍通过”代替。

## 5. 差异处置与例外

每个发现按以下类别之一处置；任何开放的修复/确认/未运行项必须有审计允许的唯一 carrier（未勾选 roadmap WI、fixing plan 或 `docs/issues/` 的 `ISS-NNNN`）；owner doc 只记录已接受的真值/偏差，不充当可关闭的 finding carrier。不允许 `skip`/删除断言/改 golden 了事。

| 类别 | 判据 | 处置 |
| --- | --- | --- |
| `port-defect` | Nop 行为已由上游测试/源确认，MoonBit 不一致 | 修 MoonBit；重跑双仓与比较器；记录修复证据；carrier 为 roadmap WI/fixing plan/issue |
| `upstream-ambiguous` / `upstream-defect` | Nop 测试与源/文档冲突、上游非确定性或疑似缺陷 | 先在上游确认/补测试或建 issue；未裁决前不用猜测结果，不把 MoonBit 的猜测写成预期；上游 issue/PR 是外部依赖引用，唯一 audit carrier 为本仓 roadmap WI/fixing plan/issue（并在该 carrier 中链接上游 issue） |
| `platform-difference` | 语言/运行时/宿主造成、且需要在 MoonBit 侧保持差异 | 写入 module owner doc（语义、影响、理由、重开条件）+ parity manifest `deviation`；若有公共契约影响，按 autonomy policy 需人工确认；若仍有开放 action，另由 roadmap WI/fixing plan/issue 承载 |
| `host-only` / `not-applicable` | 依赖不可用的宿主面（如 wasm-gc/js 无 socket/TLS、真实数据库/浏览器/外部服务、Java 专有机制）或无对应可移植语义 | manifest 标 `boundary: host-only`/`not-applicable` 并写 `carrier`、`reopen_trigger`；保留上游测试为 oracle 或登记排除；不运行不算通过；不得在 owner doc 写成 parity |

每个不通过的对照或未运行的用例必须有唯一 carrier；同一差异不在多个报告里重复维护状态。报告是冻结证据，处置状态只在 carrier 上更新（见 [audit-execution.md](../age-guides/audit-execution.md)）。

## 6. 交付门与工作流

**每个实现 Nop module 的 work item/plan 必须执行以下闭环：**

1. **盘点上游**：固定 Nop commit，列出该 module 的既有测试、源锚点、测试基类/依赖和可迁移性；按 `ported` / `differential` / `contract` / `host-only` / `not-applicable` 分类，无遗漏地建立清单。
2. **先补 Nop 侧**：缺失的语义用例先加到 Nop 测试并跑绿；记录上游测试命令与结果。对宿主依赖 test 按上游规则跑或归 `host-only`（归 host-only 不写通过）。
3. **建立 parity 定义**：登记 parity ID、manifest 条目（含 `boundary`/必要时的 `carrier`/`reopen_trigger`/`deviation`）、共享向量/比较器；注明 backend 口径与任何 tolerance。
4. **加入 MoonBit 同语义测试**：优先黑盒公共 API 测试；`portable` 向量用生成的内联/编译期测试数据执行 `moon test --target all`（纯算法 module 覆盖四个默认后端；I/O module 只按其声明支持矩阵，如 native + classic wasm）。需要运行期夹具或数据库/网络连接的用例按 `supported_backends` 声明矩阵执行，不支持面标 unsupported/host-only，不得冒充实测。测试中引用与 Nop 相同的用例 ID/错误码/字段名。
5. **平行运行并比较**：运行 Nop 测试与 MoonBit 测试/向量，汇总逐项比较结果；差异按 §5 处置并复审。修复后重跑两侧，保留新旧证据的版本对应。
6. **交付与审计**：在 plan Verification/Closure 或审计记录中给出 parity 报告摘要：上游 commit、对照条数、通过/差异/未运行项、carrier 指针、支持后端矩阵。独立深度审核/开放式审核/闭环审计必须核对 parity manifest、两侧测试存在性与结果口径；缺少对照、只跑一侧或把 host-only 算通过，均不得勾选为完成。

**完成口径**：一个 module 只有在 §1.1 的适用规范面都有双侧同语义对照（或显式登记的例外）、所有未解决差异都有 carrier、且 MoonBit 支持后端矩阵全部真实通过时，才可声称达到 Nop 兼容/行为一致。原始上游测试总数不能直接当作“已迁移数”：必须报告 `ported + differential + contract` 与 `host-only/not-applicable` 的分类对账。

## 7. 最小检查清单

- [ ] 上游 repo/commit、module path、测试类/方法、运行命令已固定
- [ ] 需要的新语义用例先在 Nop 侧添加并跑绿（`contract`/缺失面）
- [ ] 每个适用行为条款有 parity ID 与向量/测试；每条不适用项有 carrier 与理由
- [ ] 对外名称、错误码/参数（或 owner doc 规定的错误类/分类）、数值/空值/顺序/编码等规范面按 §1.1 断言，而非只比字数或快照
- [ ] 比较器已声明；归一化未吞掉语义差异，容差仅用例级显式声明
- [ ] `portable` 向量已生成随包内联/编译期测试数据并通过校验脚本；没有假设测试可读 repo 根/其它 module 文件
- [ ] 两侧测试代码存在且可独立运行；MoonBit 后端矩阵真实通过，unsupported/host-only 不冒充通过
- [ ] 差异/未运行项均有唯一 carrier，parity 报告进入 plan/audit 证据
- [ ] 没有为了变绿而刷新 golden、放宽断言或删除两侧测试
