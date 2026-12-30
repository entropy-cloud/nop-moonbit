# Nop 兼容性测试套件（nop-compat）设计

> 定位：定义兼容性测试套件的资产所有权、模块/目录划分、case 格式、输入输出与校验方式，以及从 `nop-moonbit` 孵化后迁移到 `nop-entropy` 的路径。
> 兼容范围：[nop-compatibility-scope.md](nop-compatibility-scope.md)；测试/贡献流程：[nop-compatibility-and-parity-testing.md](nop-compatibility-and-parity-testing.md)；交付状态：[nop-compat-suite-roadmap.md](../roadmaps/nop-compat-suite-roadmap.md)。
> 依据：Nop AutoTest 的 `_cases` 输入/输出目录、录制/校验与显式断言模式（Nop 上游 `~/app/nop-entropy/docs-for-ai/02-core-guides/testing.md`、`~/app/nop-entropy/docs-for-ai/03-runbooks/write-tests.md`）与本仓 [测试策略与写法](../moonbit-guide/03-engineering/testing.md)。

## 1. 套件定位与通过口径

**`nop-compat` 是唯一的跨实现 Nop 兼容性验收套件。通过 Nop 兼容性 = 在声明支持的外部界面/DSL 子集上，通过固定版本套件的全部 active cases。**

- **套件是持续演进的活资产**：任何被认定“需要兼容”的行为/测试，应整理为套件格式持续加入；套件格式、driver 契约、断言与用例也在迭代中优化完善。兼容性验收始终按固定 `suiteVersion` 的 active cases 判定，不把尚未纳入/审核的草稿算作通过。
- 套件只测外部可见行为（[nop-compatibility-scope.md](nop-compatibility-scope.md) §2）：`http`（`/r/`、`/p/` 等 REST 调用面）、`graphql`（`/graphql`）、`rpc`（`/px/`、`/jsonrpc`、声明支持的 typed RPC）、`dsl`（加载的 DSL/模型/模板文件）、`config`、`storage`、`format`、`protocol`、`cli`。不测 `XNode`/AST 方法集、内部 Java/库 API、内部单测或宿主界面。
- **数据优先**：可复用的输入文件、期望输出文件和声明式断言构成验收主体；各语言只实现薄 runner 与外部边界 adapter。只有无法用输出文件/声明式断言表达的微妙不变量才加代码级 check（§5）。
- 套件本身不是通用测试框架，不替代各仓内部单元测试、回归测试与宿主集成测试；内部测试不能作为兼容性通过证据，也不要求与上游单测一一对应。
- 未在套件中立项/覆盖的能力不得宣称“已通过兼容性”；某实现/后端无法执行的 case 只能标 `not-run`（附 §7 的 reason），不能算通过。

## 2. 托管位置与迁移路径

**Canonical 归属（WI20 迁移后现状）**：套件语料的 canonical 所在地是 `nop-entropy` 仓 `nop-compat` Maven 模块组的 `nop-compat-suite` 纯资源子模块（`src/main/resources/nop/compat/suite/`，分支 `feat/nop-compat-migration` @ `cc59fa9ab0`（tag `nop-compat-v1.1.0`；前序基点：WI4 Phase 2 语料扩容 `f26c21bd42`/`814066199f`、Phase 3 基线+清单再生 `8d1d72abfe`、Phase 3 round-2 清单重钉+digest 重钉 `cc59fa9ab0`、更早 WI25 F5 `1bcb9c91f6…`），digest `65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1` 锁定）。canonical 切换门 = digest 恒等 + 独立复审（WI20 评审裁决，替代 MIGRATION.md §3 第 5 步的 adapter-baseline 先决门）。本仓 `nop-compat/suite/` 是固定版本（v1.1.0）**只读镜像**：字节与 canonical 逐字节恒等、digest 锁定校验、禁改；语料演进只在 Nop 侧按 §7 SemVer 升版，本仓消费侧显式换钉。本仓保留 MoonBit runner/adapter（`nop-compat/runner/` + `report-cli/`）与孵化期 `recorder/nop`——在 `nop-compat-nop` Java adapter 落地前，recorder/nop 保持 record 权威（WI21 终审核对双仓 canonical 唯一性）。

### 2.1 历史承载位置：`nop-moonbit` 孵化

套件孵化于 `nop-moonbit` 仓库根 `nop-compat/` 目录，作为独立测试资产模块；canonical 源已随迁移切至 Nop 侧（见节首声明），本仓 `nop-compat/suite/` 为只读镜像。目录按迁移形态组织，语料与 schema 不依赖 MoonBit 语法或 Java API。

- `nop-compat/suite/`：语言中立的套件语料（manifest、schema、cases、driver 契约），未来整体迁入 `nop-entropy` 的 `nop-compat-suite` 资源模块。
- `nop-compat/runner/`：当前 MoonBit runner/adapter 消费实现（读取 suite、驱动 MoonBit 实现、输出报告）；属于本仓消费方，不随资源语料原样迁入 Nop Java 模块。
- `nop-compat/recorder/nop/`：孵化期临时 Nop 参考 `record/verify` 工具。`record` 在固定 Nop checkout/命令下从外部边界生成候选 `expected/` 与语义摘要（写到暂存目录，由套件维护者审核后拷入 `suite/cases/.../expected/`）；`verify` 只读 `suite/` 的输入/期望/断言，驱动 Nop 参考实现并按同一 comparator/assertion/codeCheck 合约核对，产出统一状态报告（用于迁移前 Nop 参考基线）。两者都不是端口 runner；迁移后其逻辑由 `nop-compat-nop` 接管。
- [nop-compat/README.md](../../nop-compat/README.md) 是消费侧入口并声明 canonical 归属（现指向 Nop 侧 canonical 套件）与只读镜像禁改规则。
- **现行冻结状态（WI4 batch-1 换钉，2026-12-30）**：套件语料处于 `suiteVersion` `1.1.0`（digest `65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1`，232 active case；driver 契约 15 注册 / 16 文件——`nop-compat/suite/drivers/rpc/px.md` 在文件系统存在但未注册进 `suite.json` `drivers` 数组，唯一 carrier=nop-api-compat WI9）。Nop 参考基线 baseline-wi4.json（canonical 侧，`nop-entropy` 仓 `feat/nop-compat-migration` @ `cc59fa9ab0` 的 `nop-compat/reports/` 目录）：59 pass / 0 fail / 0 error / 173 not-run（`host-unavailable`，cli:db-migration 面，唯一 carrier=ISS-0055）；镜像清单 `nop-compat/suite/inventories/nop-builtin-models.json` items 10925 / orm 162。前一冻结 v1.0.0（digest `bbd87ae8…`，220 case，基线 baseline-wi18 220/220 pass）为历史锚点。冻结含义与消费口径见 §7；逐目录 Maven 映射与迁移顺序见 [nop-compat/MIGRATION.md](../../nop-compat/MIGRATION.md)。

### 2.2 成熟后迁移至 `nop-entropy`

迁移触发条件：格式/schema 稳定、Nop 参考侧 recording 流程与至少 `dsl` + `graphql`/`http` 纵切通过、MoonBit adapter 能消费并验证、迁移就绪 WI 关闭（见 [nop-compat-suite-roadmap.md](../roadmaps/nop-compat-suite-roadmap.md)）。

迁移后在 `nop-entropy` 新增 Maven 顶层模块组 `nop-compat/`，子模块划分：

| 目标子模块 | 职责 | 依赖/边界 |
| --- | --- | --- |
| `nop-compat-core` | 套件模型/schema 校验、case/step 加载与执行、占位值解析、normalizer/comparator、声明式断言、代码 check 注册/调度、结果与报告模型 | 只依赖通用 JSON/schema 库；零 Nop 运行时依赖；不承载领域语义 |
| `nop-compat-junit` | JUnit 5 动态测试入口：把 suite cases 映射为测试、挂载失败/差异附件、提供 verify/record 控制 | 依赖 `nop-compat-core` + JUnit 5；无 Nop 运行时依赖 |
| `nop-compat-suite` | 纯资源模块：承载 `suite/`（`suite.json`、`schema/`、`drivers/`、`inventories/`、`cases/`、`templates/`）；打包为带版本的资源 zip/artifact | 无 Java 代码；不得依赖 Nop 或 MoonBit 运行时 |
| `nop-compat-nop` | Nop 参考实现 adapter（HTTP/GraphQL/DSL/config/storage/format/protocol 等 driver）与权威基线测试；接管孵化期 `recorder/nop` 的 record/verify 逻辑，是迁移后唯一允许 record 的实现 | 测试范围依赖 core/junit/suite 与 Nop 平台模块；平台运行时不得依赖任何 compat 模块 |

`nop-moonbit` 保留 MoonBit runner 与 adapter（`nop-compat/runner/`）并按固定套件版本/摘要消费 Nop 侧语料；`nop-compat/suite/` 为固定版本只读镜像，不在两仓各维护一套 canonical cases。

## 3. 目录划分

### 3.1 套件资源目录（`nop-compat/suite/`，未来 `nop-compat-suite`）

```text
suite/
├── suite.json                    # schema/套件版本、支持的 surface 与 comparators、驱动入口清单（不含 case 状态）
├── schema/                       # JSON Schema（case、checks/assertions、report 等）
├── drivers/                      # 每个 surface/feature 的跨语言 driver 语义契约（非实现代码）
├── inventories/                  # 固定 Nop commit 的全量内置模型/DSL 清单（来源路径 + SHA-256）
├── cases/
│   └── <surface>/<feature>/<scenario>/
│       ├── case.json             # 本 case 的唯一 manifest
│       ├── input/                # 原始输入：DSL/配置树、请求 JSON、字节/文件、DB seed 等
│       ├── expected/             # Nop 参考实现录制的期望输出文件
│       └── checks/               # 可选：复杂不变量说明/代码 check ID 清单（纯数据）
└── templates/
    └── case/                     # 新 case 的空白模板（不计入 active cases）
```

- **cases 只按外部界面组织**：`surface` 固定为 `http|graphql|rpc|dsl|config|storage|format|protocol|cli`；`dsl` 的 `feature` 为 DSL 类型（如 `xdef`、`xpl`、`xlang`、`orm`、`api-model`，后续按 owner doc 增加），其余 `feature` 为公开操作/格式/协议名；`scenario` 为小写 kebab-case 场景名。目录路径必须与 case ID 一一对应。
- Case ID 统一为 `<surface>:<feature>#<scenario>`（例：`dsl:xdef#extends-basic`、`graphql:NopAuthUser__findPage#default-page`、`format:json#roundtrip-dec`）。ID 一旦进入 active suite 不改名、不复用；废弃通过套件版本与 roadmap/log 记录，不能悄悄换含义。
- `cases/` 仅放 active、完整（input+expected 可验证）的 case；进行中的草稿/模板放 `templates/` 或分支/PENDING 清单，不参与通过与覆盖率统计。`suite.json` 不维护每一 case 的执行状态；运行结果只进报告/plan/audit。
- **输入/输出可复用**：`input/` 与 `expected/` 中的文件按原格式逐字节复用（原 DSL/模板/配置/二进制不改写成某语言格式）；`case.json`、`expected/*.json` 使用严格 JSON（UTF-8、无注释、不用 JSON5 特性）；测试输入文件本身可以是 Nop 支持的 JSON5/YAML/XML/二进制等原格式。文件路径相对 case 目录，不写绝对路径；固定测试时钟/随机种子，避免不可复现的 ID/时间戳进入 expected。
- **内置模型/ORM 全量语料（数据库层兼容门槛）**：`inventories/` 保存从固定 Nop commit 生成的全量清单（来源路径 + SHA-256），至少覆盖全部内置 `*.orm.xml` 及被其引用的内置 xdef/xmeta/字典/常量等模型资源，以及其他按支持面内置 DSL/模型/模板/配置文件（如 API/BizModel/xdef/xdsl/xpl/xwf/rules/reports/views 等，具体以 loader owner doc 与 Nop 源为准）。`cases/dsl/orm/...` 必须为每个内置 ORM 模型建立加载/校验 case；`cases/storage/...` 对每个声明支持的数据库方言建立 DDL/schema/迁移可观察语义对照（同引擎实际 schema 归一化或等价契约）；清单缺失/哈希不符即验证失败。只用手写/示例模型通过不得宣称数据库层兼容。输入文件保留原格式与原字节，case manifest 记录固定 Nop commit 与上游路径。WI14 落地口径：清单文件为 `nop-compat/suite/inventories/nop-builtin-models.json`（格式 `nop-compat-inventory/1`，含 `pinnedCommit`/`families` 计数/逐项 `path`+`relPath`+`family`+`sha256`/orm 项静态引用边 `x:extends`+`dict`/声明方言注册表 `dialectRegistry`）；「内置」边界 = 固定 Nop worktree 中所有 `_vfs` 路径段下的文件（含 `_delta` 覆盖与 `_vfs` 测试夹具；`_vfs` 之外的非 VFS 资源排除）；清单由 `nop-compat/tools/gen-inventory.mjs` 生成、`nop-compat/tools/check-inventory.mjs` 守卫校验（先断言 HEAD==pin 且被扫描路径干净——排除并行工作流的已登记他人脏路径——再全量重算比对，pin 漂移即失败并要求再生清单，绝不静默重算）；每个内置 ORM 模型由 `cases/cli/db-migration/orm-<slug>` gen-migration case 全量承载（脚本机械生成，逐模型字节副本，无子集/合并裁剪）；每个声明支持的数据库方言按 `dialectRegistry` 分类登记，real-db 方言无宿主时为 `requires` + `not-run(host-unavailable)`，H2 由真实 JDBC migrate case 承载。

### 3.2 Runner 目录（孵化阶段 `nop-compat/runner/`）

`runner/` 是 MoonBit 侧消费方：实现文件读取/嵌入（按后端能力）、case 解析/schema 校验、MoonBit adapter 到外部边界、比对与报告。它不定义套件格式（以 `suite/` 下 schema 与上层设计为准），也不写回 `expected/`。未来迁移后对应关系为：Nop 侧 Java runner 落 `nop-compat-core`/`nop-compat-junit`/`nop-compat-nop`；MoonBit runner 留在本仓作为 port adapter。

### 3.3 端口支持矩阵与报告目录（孵化阶段 `nop-compat/runner/`、`nop-compat/reports/`）

- **端口支持矩阵** `nop-compat/runner/support-matrix.json`（`nop-compat-support-matrix/1`）：端口能力声明，**不是套件语料**——放在 runner 目录而不进 `suite/`，因此不影响 `suiteDigest`，也不会随资源包迁入 Nop。矩阵按 backend × surface（可加显式 case override）声明 `pass | not-run`；`not-run` 必带 §7 reason 与 capability note（指明缺失的执行器），`pass` 不得带 reason；declared surface 不得越出九枚举，override 的 case ID 不得悬空（registry 内必须存在），registry 全量 case 必须可解析（default > surface > override）。
- **生成物** `nop-compat/runner/registry_generated.mbt`：`nop-compat/tools/embed-suite.mjs --matrix` 产出的嵌入 registry + 矩阵表（suiteVersion/suiteDigest/case IDs/矩阵 JSON），不手改，由 `nop-compat/tools/ci-report.sh` 的再生同步检查防漂移。
- **报告入口** `nop-compat/report-cli/`：runner 专用机器可读报告入口（`moon run nop-compat/report-cli` 打印完整 `nop-compat-report/1` JSON），报告逐 case 状态由矩阵派生；不依赖 `moon test` stdout。
- **报告目录** `nop-compat/reports/`：`nop-compat/reports/latest.json` 为 committed 汇总报告（runner 报告的完整 `nop-compat-report/1` 内容，随 corpus/矩阵变化由 `nop-compat/tools/ci-report.sh` 重新生成并入库）；`nop-compat/reports/runs/` 为逐次捕获的明细运行产物，gitignore 不入库——committed 汇总足以复核逐 case/step 状态、reason 与四态计数。
- **钉定基线报告（recorder）** `nop-compat/reports/baseline-*.json` 为 committed 的 recorder 重钉基线 artifact 类：每次全量 `nop-record-verify` 重验（或含据实重录的 31 FAIL 形态重审）产出一份 `baseline-<wi>.json`，逐 case 状态 + summary 之外**显式钉 `pinnedCommit`（Nop `git rev-parse HEAD`）、`suiteDigest`（钉定时刻的冻结语料 digest）与 `mtime`**——live-verify 证据的身份由报告自身锚定，不再依赖 `/tmp` 替代文件（该形态无归属、无 digest 纪律，已废弃）。新基线取代旧基线时旧文件保留原样（append-only 证据链），matrix evidence note 引用与之一致。

## 4. Case 格式（`nop-compat-case/1`）

结构示意（字段级 schema 与校验器由 roadmap WI2 冻结；本设计的约束优先）：

```json
{
  "schema": "nop-compat-case/1",
  "id": "dsl:xdef#extends-basic",
  "title": "xdef x:extends inherits base attributes",
  "surface": "dsl",
  "feature": "xdef",
  "scenario": "extends-basic",
  "steps": [
    {
      "id": "load",
      "action": "load",
      "input": { "root": "input", "entry": "child.xdef", "params": { "vfsMode": "workspace" } },
      "expected": { "file": "expected/load-result.json", "comparator": "json-normalized" },
      "assertions": [
        { "type": "json-pointer-equals", "pointer": "/accepted", "value": true }
      ],
      "codeChecks": []
    }
  ]
}
```

- `id` 与 `surface`/`feature`/`scenario` 必须与目录一致；`title` 说明外部场景（不是内部类/方法名）。
- `steps` 按顺序执行，每步是一个外部操作：`action` 由 `drivers/<surface>/<feature>.md` 定义（例如 `http.request`、`dsl.load`/`dsl.validate`/`dsl.evaluate`、`format.decode`、`format.encode`、`protocol.decode`）；`input`/`expected` 的路径相对 case 目录，不能逃逸目录。
- HTTP/GraphQL/RPC 步骤的请求文件 `request.json`（位于 `input/` 下）是通用请求信封（`method`、`path`、可选 `headers`、`query`、`body`；GraphQL body 为 `{query,variables,operationName}`），响应文件 `response.json`（位于 `expected/` 下）是通用响应信封（`status`、可选择的 `headers`、`body`）。请求路径与 operationName 等外部名称保持 Nop 原样。
- `config` 步骤的输入是同一份配置树/来源叠加（`bootstrap.yaml`、`application.yaml`、`application-{profile}.yaml`、环境变量/启动覆盖映射等，按支持面声明）加可选的操作请求；`expected/` 是解析后的配置键值/注入结果、可观察启动/生命周期行为或拒绝错误。平台公开配置键须覆盖其默认值、显式值、覆盖/优先级、可接受枚举与非法值边界；应用自定义键只以代表性嵌套/列表/空值/占位符值验证通用解析与传递，不在套件中预定义全部业务键或固定部署取值。
- 多步场景允许在 `case.json` 中声明从前面 step 输出抽取 JSON Pointer 并绑定到下一步输入的显式映射；不对 `input/` 原始文件做通用字符串模板替换，不支持表达式/脚本，确保所有语言用同一确定性规则。无变量传递需要时优先拆成单步 case，保持 input/expected 可直接复用。
- `expected` 至少一个主输出文件；`assertions` 是可选的声明式断言（用于在完整输出之外钉住关键业务语义，防快照漂移）；`codeChecks` 只在 §5 条件下使用。

**典型目录示例：**

```text
cases/
├── graphql/NopAuthUser__findPage/default-page/{case.json,input/request.json,expected/response.json}
├── http/NopAuthUser__get/get-by-id/{case.json,input/request.json,expected/response.json}
├── dsl/xdef/extends-basic/{case.json,input/child.xdef,input/base.xdef,expected/load-result.json}
├── dsl/xpl/escape-dollar/{case.json,input/template.xpl,input/vars.json,expected/rendered.txt}
├── format/json/roundtrip-dec/{case.json,input/input.json,expected/output.json}
└── protocol/mqtt/publish-qos1/{case.json,input/packet.bin,expected/frame.json}
```

## 5. 校验模型：文件、声明式断言与代码 check

**优先级 1——期望输出文件（默认、可复用）**：每个 step 的主结果落 `expected/` 文件，由 suite 通用 comparator 比较。输入文件与期望文件完全跨语言复用，是“不同语言校验一致”的主保障。

**优先级 2——声明式断言（可选的同一数据面）**：在 `case.json` 的 `assertions` 中声明，由 `nop-compat-core` 的通用断言器按固定语义求值，不写语言代码。初始断言词汇保持小集合并可版本化，例如：
- `http-status`（HTTP 状态码等于指定值）
- `json-pointer-equals` / `json-pointer-exists` / `json-pointer-absent`（对 step 输出 JSON 的 JSON Pointer 断言）
- `error-code`（对外错误码等于指定值；可附带规定参数子集）
- `array-length`、`unordered-set-equals`（仅当契约声明顺序无关）
- `numeric-close`（只对浮点/数值结果显式声明 ULP 或绝对误差，不使用全局容差）

新增断言类型必须更新套件 schema/规范（及所有 runner 实现）后再使用；禁止某语言私有的断言语义写进共享 suite。

**优先级 3——代码级校验（最后手段）**：仅当不变量无法由外部输出文件或标准断言表达时（例如不可见的副作用/回滚/状态机内部不变式/跨步因果），在 step 的 `codeChecks` 声明 check ID，由各实现 adapter 以相同 ID 实现并返回结构化结果。约束：

- 代码 check 只能观察外部边界/设计允许的语义投影（按 [nop-compatibility-scope.md](nop-compatibility-scope.md)），**不得断言 `XNode`/AST 节点方法、内部类/接口或实现结构**；
- 每个 code check ID 必须在 `checks/` 中有语义说明或由 driver 契约定义，Nop 侧 adapter 与各 port adapter 必须实现同名 check；报告按 `step/codeCheckId` 汇总；
- 能用 expected 文件或声明式断言表达的，不引入 code check；code check 不能替代主输出对照；无法两侧实现的微妙断言先登记问题，不能宣称该 case 通过。

**Comparator 约定（数值/结构/文本/错误）**：

- `json-normalized`：对象键序无关、数组顺序保留、`null`/缺失键/空串/空数组互不等价、布尔/字符串/数字不隐式互转、字符串按 Unicode 码点序列精确比较；仅当契约声明为无序集合时用显式无序比较。
- 数字默认按**精确有理数**比较（从 JSON 数字词法转任意精度有理数，不经二进制浮点）：数值相等即相等，尾随零/指数写法不影响（`1`、`1.0`、`1e0` 相等）；若 API 契约区分整数/定点/scale，必须改用 `text-exact` 测其序列化或显式断言/类型包装，不能在 `json-normalized` 中静默忽略类型。溢出/精度不得截断为机器浮点。
- 严格 JSON 不能表示 NaN/±Infinity；若 API 把它们作为字符串/包装字段暴露，按普通 `json-normalized` 精确比较。`numeric-close` 仅用于显式声明的 IEEE-754 浮点结果：有限值按声明 absolute/ULP/relative 容差；`NaN` 默认不等于任何值（除非 profile 显式 `nanEqualsNan: true`）；±Infinity 仅同号相等；`-0.0` 与 `0` 默认相等，只有契约要求符号零时 profile 显式 `signedZero: true`。二进制/文本浮点序列化本身是契约时用 `text-exact`/`bytes-exact`。
- 错误期望以外层响应文件中的状态/错误码/参数结构为准（`error-code` 可作为附加断言）；内部异常类名/栈不比较，错误消息文本仅在契约规定时比较。
- `text-exact`/`bytes-exact` 要求一致编码/字节；仅契约声明可忽略的路径/空白/容差才可进入 case profile 并记录理由；禁止全局容差。比较器语义与断言词汇由 suite 规范/核心单点定义，各语言 runner 必须按同一实现规则并有自测。

## 6. Recording / verify 与权威方向

- **Nop 参考实现是唯一 oracle**。`expected/` 由 Nop 参考 adapter 的 **record** 模式在固定版本（Nop 仓库 commit、模块/版本、测试时钟/种子、配置/方言）下生成；写回后由人工/独立审核语义 diff 再冻结提交。`record` 模式在任何 port runner 中禁止使用/禁用写入。
- 孵化期在迁移前的临时 Nop 参考工具为 `nop-compat/recorder/nop/`，提供两个模式：**record** 读取 `suite/` 中该 case 的 `input/`，驱动固定 Nop 参考实现，把候选期望输出写到暂存目录（非直接覆盖 `expected/`），经维护者语义审核后再进入 `suite/cases/.../expected/` 并提交候选摘要；**verify**（只读）读取 `suite/` 的 `input/`/`expected/`/断言，驱动固定 Nop 参考实现并按与端口 runner 相同的 comparator/assertion/codeCheck 合约核对，产出统一状态词汇报告，用作迁移前的 Nop 参考基线。两者都不定义第二套输入/期望格式。迁移后该职责只归 `nop-compat-nop`，孵化期 record/verify 逻辑随迁移归档/移除。
- **port 侧只运行 verify**：对照固定 suite 版本的输入/期望/断言，差异只能修 port、登记明确阻塞/不支持，不能改 expected 或删除断言；任何上游行为变化先在 Nop 参考实现/套件侧更新 expected（附变更原因与审核）再 bump 套件版本并通知端口重跑。
- 快照/输出文件是完整结构证据，但必须用 §5 的关键字段断言钉住业务不变量（承袭 AutoTest 的“快照保护结构、断言保护语义”）；重录后必须同时检查断言仍失败/通过的预期，禁止静默重录掩盖回归。
- 复杂/微妙的语义优先转成外部输出（例如把数据库副作用导出为 expected 表数据、把调用 effect 暴露为可观察结果），再写 comparator/断言；只有无法外部化的才用 code check。

## 7. 版本、消费与 CI

- **冻结语义（§7 演进规则）**：`suiteVersion` 以 `1.0.0` 为首个冻结版本。自 `1.0.0` 起契约面按 SemVer 语义演进：`minor` bump = 纯加法（新增 case/driver/schema 字段/comparator，既有 case 语义不变）；`major` bump = 破坏性变更（改/废 case 语义、schema 不兼容、comparator 语义变化）；`patch` = 纯元数据修正。`suiteDigest` 是内容不变量：摘要计算排除 `suite.json`（collectFiles），因此 `suiteVersion` bump 不改变 digest——任何 digest 变化都意味着套件语料语义发生变化，必须伴随对应的 SemVer major/minor 判定与审核，不得作为元数据变更静默通过。`suite.json` 的 `suiteDigest` 字段始终等于按同一算法重算的值，`validate-suite` 守卫此一致性。
- **固定版本消费口径**：消费方（端口 runner/adapter、迁移后的 Nop Maven 模块）以固定 digest + tag 消费套件——本仓以 git tag `nop-compat-v<MAJOR>.<MINOR>.<PATCH>`（当前 `nop-compat-v1.1.0`，锚定 Nop 仓 `feat/nop-compat-migration` @ `cc59fa9ab0`）指向冻结 commit，语料 digest 以 tag 指向 commit 中 `suite.json` 的 `suiteDigest` 字段为准。**tag 重锚判定记录（WI24，2026-12-27）**：WI21 交付门前 inventory 再生使 digest 由 `3b07d385…` 重算为 `df0e242aca0fdd09eed65244036f1ae94707438df2cfe06e9d21e2762d9bd8a3`（220 case 语义不变，仅清单元数据 sha256/pin 字节漂移）——按本节 SemVer 语义判定为纯元数据修正（patch=metadata），`suiteVersion` 保持 `1.0.0` 不 bump，tag↔版本恒等维持单一 `nop-compat-v1.0.0` 名下唯一 digest；该资产尚未对外发布（消费者仅本仓 + nop-entropy 两仓，同批同 change 更新），故 `nop-compat-v1.0.0` 于 WI24 自 `23cddc2b48b2` 重锚至交付 HEAD `e3c9d2c8e941761d8e7460c36daa8c3e55630e5b`，当前消费口径 = tag `nop-compat-v1.1.0` 锚定现行唯一 digest `65e812b832271bd2946aa063aa65dae1a6d991e9f170ffc3f51449e92e9db5b1`（历史锚点链 `3b07d385…`→`df0e242a…`→`bbd87ae8…`→`9d7f2fe7…`→`268726b6…`→现行值分别记录于 `docs/logs/2026/12-27.md` 与 parity WI4 Phase 2/3（含 round-2 重钉）执行记录；round-2 重钉根因 = round-1 清单扫描 pin/HEAD 时序缺口（pinnedCommit 记 814066199f 而扫描面已随 HEAD 前移，语料字节零漂移），卫生规则 = 仅当 HEAD==被扫描状态时钉 pin；上述 WI24 重锚叙述为历史判定记录，非现行值）。**常设约定**：任何触及 suite digest / inventory pin / canonical 分支事实的计划，其 verify 清单必须包含 `digest-consistency`（`nop-compat/tools/check-digest-consistency.mjs`）。迁移后 `nop-compat-suite` 以带版本 Maven artifact 等价承载。报告/矩阵校验口径：端口报告 `nop-compat-report/1` 的 `suiteVersion` 必须与所消费 [suite.json](../../nop-compat/suite/suite.json) 的 `suiteVersion` 一致（`E-REPORT-SUITE-VERSION`），`suiteDigest` 必须与该版本的 digest 一致；支持矩阵 `suiteVersion` 同样必须一致。版本不匹配的报告一律拒绝，不得解释性放行。
- `suite.json` 声明 `suiteVersion`（独立 SemVer）、case schema 版本、支持的 surface/driver 与 comparator 目录；case ID 稳定；新增/废弃 active case、改变 schema/driver 契约或语义/expected 必须 bump 套件版本并保留变更记录（git + log/plan）。端口必须记录其验证所用的 suiteVersion 与内容摘要（commit/digest）到验证报告。每次 suiteVersion 升级应记录相对于上一版的 active case/契约差异，便于端口重跑。
- **报告状态词汇**统一为 case/step 级 `pass | fail | not-run | error`：`pass` 表示实际执行且 expected/assertions/codeChecks 全通过；`fail` 表示执行后不满足期望；`not-run` 表示未执行，必须附 `reason` ∈ `host-unavailable | unsupported-backend | missing-capability`（并可带 detail）；`error` 表示 runner/adapter/schema 异常，无法得出有效判定。`not-run` 与 `error` 均不得计为通过。多 step case 的汇总优先级：任一 `fail` → `fail`；否则任一 `error` → `error`；否则任一 `not-run` → `not-run`；全 `pass` → `pass`。
- 当前孵化阶段（`nop-moonbit`）：suite 作为仓库内资源；MoonBit runner 读文件（或为了避免 wasm/js 后端无运行期文件系统，将同一 suite 数据编译期嵌入测试并带 case ID/摘要；嵌入物必须由 suite 生成且不可手改）。test 结果按 case/step 汇总，报告遵循 `schema/` 下的 report 约定。
- **端口支持矩阵与矩阵驱动报告（端口侧义务）**：每个端口维护机器可读支持矩阵（见 §3.3；MoonBit 端为 `nop-compat/runner/support-matrix.json`），runner 由嵌入 registry + 矩阵逐 case 派生报告状态——not-run 清单由矩阵生成，不手改；后续落地能力时只需实现执行器并翻转矩阵条目。报告经专用入口（`nop-compat/report-cli`）输出与 recorder 侧同构的 `nop-compat-report/1` JSON（suiteVersion/suiteDigest + 逐 case/step 状态 + 四态计数），由 `nop-compat/tools/ci-report.sh` 捕获、校验（schema/计数/聚合/矩阵↔registry 一致性/not-run 词汇）并固化到 `nop-compat/reports/latest.json`（committed 汇总；明细 runs gitignored）。CI remote 接入前（ISS-0042）workflow 只以 disabled 模板落位。
- 迁移后（`nop-entropy`）：`nop-compat-suite` 以带版本资源包/classpath 发布；`nop-compat-nop` 的测试证明所有 active cases 在 Nop 参考实现上通过（baseline）；其它语言实现从固定的套件版本/commit 拉取资源并实现自己的 runner/adapter。运行套件需要的外部服务（HTTP server、DB、可注入时钟等）由 adapter 声明并在 case/step 中显式标注；缺失依赖只能报 `not-run`，不算通过。
- CI 门禁：`nop-compat` 自身构建与 suite schema/ID/路径/摘要校验；`nop-compat-nop` 全量 active suite 通过；端口仓按声明能力子集跑对应 cases 并提交机器可读报告。任何 expected 变更、删除/改名 case 或断言都必须在 PR 中可见并经过独立审核。

## 8. 持续纳入与演进规则

兼容性不是一次性项目，套件按“发现需要兼容的行为 → 整理为套件 case → 在 Nop 参考实现验证 → 端口实现/修复并用同一套件验证 → 复审优化”的循环持续完善：

1. **纳入触发**：Nop 既有测试/示例所表达的外部行为、新增/修复的对外接口或 DSL 行为、回归缺陷、边界/错误场景、审计/用户发现需要兼容的点。优先从 Nop 现有测试与文档提取语义，但只保留外部可观察部分；内部实现/类方法测试不纳入。
2. **整理格式**：每个需要兼容的行为落成稳定 `<surface>:<feature>#<scenario>`、输入文件、Nop 参考 record 的期望输出和必要声明式断言；只有无法外部化的不变量才附 `codeChecks`。任何新增/变更用例先保证在 Nop 参考实现上通过且经过独立/人工审核，再进入 active suite 并 bump 套件版本（若语义/预期变更）。
3. **实现即验收**：端口新增功能、修复缺陷或补齐支持面时，同步将对应测试整理进套件并让 adapter 通过；仅本地 private 测试通过不能称兼容。回归修复必须补同语义 case（同一 suite 版本下可复跑），避免只修实现不留可复用的验收资产。
4. **持续优化**：定期对套件做去重/合并/拆分、driver 契约和 comparator 收敛、文件精简与可读性改进、过期/被取代 case 的显式废弃（保留 ID 历史，不复用）；优化不得降低期望语义或偷偷刷新 expected。每次套件优化按项目流程记录、审核并版本化。
5. **协作/归属**：孵化期 canonical 为本仓 `nop-compat/suite/`，见 §2；成熟迁移后由 Nop 平台 `nop-compat` 维护。任何端口/adapter 提交只贡献 case 或通过报告，不自行改 expected；需要新兼容语义时走“参考实现/record + 审核”路径。

## 9. 关键决策与被拒方案

| 决策 | 采用 | 拒绝的方案及理由 |
| --- | --- | --- |
| 主机位置 | 先放 `nop-moonbit` 的 `nop-compat/`；成熟后迁入 `nop-entropy` 的 `nop-compat/` Maven 模块组 | 一开始就在 Nop 平台建模块：当前迭代最快在 MoonBit 仓内，且尚未形成可迁移的稳定格式；成熟后迁移保留同一目录/ID/格式，避免双仓双写 |
| 语料归属 | 单一 canonical `suite/`（纯资源、严格 JSON 元数据 + 原始 I/O 文件） | 把 cases 散落在各模块 `src/test` 或各语言测试代码中：无法跨语言复用，期望易漂移；让 ports 自己维护副本：校验结果不一致 |
| 结构分层 | `nop-compat-core` / `junit` / `suite` / `nop` 四子模块（迁移后） | 单一大模块混合 runner、JUnit 和 Nop 运行时：端口无法只依赖语言中立契约；`nop-compat-junit` 并入 core 会让纯语言中立模型依赖 JUnit |
| 校验载体 | 输入/期望文件 + 标准声明式断言为主，代码 check 为最后手段 | 全部靠 JUnit/assert 代码：输入输出不能复用、跨语言验证不一致；全部靠自动快照：掩盖回归、无业务不变量锚点 |
| 参考权威 | Nop 参考 adapter 单向 record；port 只 verify | 双向同步/golden 刷新：端口实现反向污染 oracle；port 提交 expected 变更不可审核 |
| 目录分组 | 以外部 surface/feature/scenario 分目录与 ID | 按 Java module/类分层：把内部结构变成兼容契约，违背兼容性只覆盖外部边界的范围设计；按语言分目录：case 无法共享 |
| 与 AutoTest 关系 | 借鉴 `_cases` 的 input/output、录制/校验与“快照+显式断言”模式；独立格式与跨语言 runner | 直接复用 `JunitAutoTestCase`/`@var:` 作为跨语言格式：绑定 Java/JUnit 运行时与语言行为，不能作为可移植数据契约 |

## 10. 验收标准

- [ ] `nop-compat/suite/` 的结构、`suite.json`、schema、case ID/目录映射、`input/expected/checks` 约定与 `drivers/` 契约可实现、无歧义；`templates/case/` 可复制生成新 case。
- [ ] Nop 参考侧 record 产出的任意 active case 在 Nop 参考实现上 verify 通过；port runner 对同一 suite 版本只读 verify，能报告逐 case/step 结果。
- [ ] 同一 case 的输入/期望/断言文件在不同语言 runner 中逐字节/按声明 comparator 一致地判定通过/失败；`codeChecks` 仅出现在必需处、两侧同名且语义一致。
- [ ] 固定 Nop 版本的内置 ORM/模型/DSL 全量清单（`inventories/`）与哈希校验通过；全部内置 ORM 均完成加载/校验，并在每个声明支持的数据库方言上完成实际 schema/DDL/迁移可观察语义对照；没有用自写/示例模型替代全量。
- [ ] `nop-moonbit` 孵化阶段可独立运行 suite 校验与 MoonBit adapter；成熟后迁移到 `nop-entropy` 的 `nop-compat` 模块组并切换 canonical 归属，nop-moonbit 保留固定版本消费/适配且不复制两套 canonical suite。
