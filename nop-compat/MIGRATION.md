# nop-compat → `nop-entropy` Maven 迁移清单（WI19 / v1.0 冻结基线）

Owner: [docs/architecture/nop-compat-suite.md](../architecture/nop-compat-suite.md) §2（迁移形态）、§7（版本/消费/CI）。本文件是逐目录/逐文件的迁移映射与执行顺序清单；迁移执行本体属 WI20，本清单是其验收输入。冻结基线：`suite/suite.json` **v1.0.0**、digest `bbd87ae8b111e5fc68de34d1dc7ef9eabc623e5d213f003d21172211e373f999`、220 active case、Nop 参考基线 `reports/baseline-wi18.json`（220/220 pass @ Nop 录制 pin `820abc8e1334f98dc75c79c91aa8daf3e5806f22`，tag `nop-compat-v1.0.0` 指向本仓冻结 commit，WI24 已重锚至现行 digest 语料）。

## 1. 迁移目标形态（对照真实 nop-entropy 布局）

在 `nop-entropy`（`io.github.entropy-cloud:nop-entropy`，`2.0.0-SNAPSHOT`，JDK 21，聚合 pom 以 `<module>` 列出 `nop-kernel`/`nop-persistence`/`nop-autotest`/`nop-runner` 等顶层模块组）新增顶层模块组 `nop-compat/`，四子模块：

| 子模块 | artifactId | 职责 | 依赖边界 |
| --- | --- | --- | --- |
| `nop-compat/nop-compat-core` | `io.github.entropy-cloud:nop-compat-core` | 套件模型 + schema 校验、case/step 加载执行、占位值解析、normalizer/comparator（json-normalized/text-exact/bytes-exact/numeric-close）、声明式断言、codeCheck 注册/调度、报告模型（`nop-compat-report/1`） | 只依赖通用 JSON/schema 库（对齐 `nop-kernel` 组内 `nop-api-core`/`nop-commons` 的通用件选取口径）；零 Nop 运行时依赖 |
| `nop-compat/nop-compat-junit` | `io.github.entropy-cloud:nop-compat-junit` | JUnit 5 动态测试入口：suite case → 动态测试映射、失败/差异附件、verify/record 控制 | `nop-compat-core` + JUnit 5；无 Nop 运行时依赖。仓内既有先例：`nop-autotest` 模块组的 `nop-autotest-core` / `nop-autotest-junit` core+junit 拆分模式 |
| `nop-compat/nop-compat-suite` | `io.github.entropy-cloud:nop-compat-suite` | 纯资源模块：`suite.json` + `schema/` + `drivers/` + `inventories/` + `cases/` + `templates/` 打包为带版本资源 artifact | 无 Java 代码；不依赖 Nop 或 MoonBit 运行时 |
| `nop-compat/nop-compat-nop` | `io.github.entropy-cloud:nop-compat-nop` | Nop 参考实现 adapter（HTTP/GraphQL/DSL/config/storage/format/protocol driver）与权威基线测试；接管孵化期 `recorder/nop` 的 record/verify，是迁移后唯一允许 record 的实现 | 测试范围依赖 core/junit/suite + Nop 平台模块（`nop-persistence:nop-orm`、`nop-runner:nop-cli` 等按 driver 实际调用面选取）；平台运行时不得依赖任何 compat 模块 |

平台侧运行时宿主按 `nop-runner/nop-cli` 打包形态（kernel-cli + quarkus nop-cli 双 jar 口径，与本仓 recorder 的 driver-cli pin 一致）。

## 2. 逐目录/逐文件映射

孵化仓 `nop-compat/` 当前布局 → 目标：

| 本仓路径 | 目标 | 说明 |
| --- | --- | --- |
| `nop-compat/suite/suite.json` | `nop-compat-suite` 资源根 | 原样迁移；`suiteVersion`/`suiteDigest` 字段是消费一致性锚点 |
| `nop-compat/suite/schema/*.json` | `nop-compat-suite` 资源 `schema/` | 五契约（suite-1/case-1/report-1/support-matrix-1/inventory-1）；core 的 Java 校验器以这些 schema 为权威 |
| `nop-compat/suite/cases/**`（220 case） | `nop-compat-suite` 资源 `cases/` | 输入/expected/assertions 原样；case ID 不变 |
| `nop-compat/suite/drivers/**/*.md`（14 份契约） | `nop-compat-suite` 资源 `drivers/` | driver 契约文档随资源走；`nop-compat-nop` 按 §a–§d 契约实现 Java driver |
| `nop-compat/suite/inventories/nop-builtin-models.json` | `nop-compat-suite` 资源 `inventories/` | `nop-compat-inventory/1` 全量内置模型清单（11008 items / orm 162 / 49 族 @ 清单再生钉 `5b0e96ca2489`；录制证据 pin `820abc8e1334` 不变）；gen/check 工具（`tools/gen-inventory.mjs`、`tools/check-inventory.mjs`）逻辑迁入 `nop-compat-core` 校验面 |
| `nop-compat/suite/templates/` | `nop-compat-suite` 资源 `templates/` | record 模板随资源走 |
| `nop-compat/tools/validate-suite.mjs` | `nop-compat-core`（Java 重写） | schema/registry/digest/报告校验逻辑；`E-*` 诊断词汇与 exit code 语义保持（`E-REPORT-SUITE-VERSION` 等规则逐条对齐） |
| `nop-compat/tools/embed-suite.mjs` | 不迁移 | MoonBit 编译期嵌入专用；迁移后 Java 消费走 classpath 资源，无需嵌入 |
| `nop-compat/tools/ci-report.sh` | `nop-compat-nop` CI（Maven/Failsafe 等价链） | 报告捕获/校验/固化 latest.json 的链条改为 Maven 生命周期内校验 + 报告 artifact；`--self-test` 负例集并入 core 单测 |
| `nop-compat/tools/gen-orm-cases.mjs`、`check-support-matrix.mjs`（+.test） | `nop-compat-core`（Java 重写）/一次性生成脚本 | matrix 校验进 core；orm case 生成器留作维护脚本随资源仓 |
| `nop-compat/runner/`（MoonBit runner、registry_generated.mbt、support-matrix.json、runner_tests） | 不迁移；本仓保留 | 本仓 MoonBit 消费方（见 §4 收敛形态）；`support-matrix.json` 是端口能力声明，每端口自持 |
| `nop-compat/report-cli/` | 不迁移；本仓保留 | MoonBit 端报告出口；Java 侧报告由 junit/core 报告模型直接产出 `nop-compat-report/1` |
| `nop-compat/recorder/nop/`（record.mjs、verify.mjs、record-batch、compare/core/driver-*、fs-util） | `nop-compat-nop`（Java 重写） | record/verify 逻辑本体；driver-cli/config/http 的调用面（双 jar pin、相对 `--nop-dir` 归一、declarative bindings）逐条转写为 Java driver；迁移后 `nop-compat-nop` 是唯一允许 record 的实现 |
| `nop-compat/recorder/nop/staging/` | 不迁移 | 临时录制暂存，gitignored 工作面 |
| `nop-compat/reports/`（baseline-wi18.json、latest.json） | `nop-compat-nop` 测试基线 + CI 报告位 | baseline 报告作为迁移验收对照（v1.0.0/digest/pin 三锚）；runs/ gitignored 不迁 |
| `nop-compat/README.md` | 保留并改指针 | 迁移完成后指向 Nop 侧 canonical 套件 |
| `nop-compat/MIGRATION.md`（本文件） | WI20 执行完毕后归档/删除 | 迁移清单是过程资产 |

## 3. 迁移顺序（WI20 执行口径）

1. **资源先行**：`nop-compat-suite` 纯资源模块落地（suite.json/schema/drivers/inventories/cases/templates 原样拷贝自 tag `nop-compat-v1.0.0`），artifact 版本对齐 `2.0.0-SNAPSHOT` 流水，资源包内 digest 断言不变。
2. **core 次之**：`nop-compat-core` Java 化 validate/comparator/assertion/report 模型，负例集（validate-suite/embed-suite/check-support-matrix/ci-report self-test 的全部拒收场景）逐条转写为单测；与 Node 校验器对本仓 corpus 双跑对齐（exit code 与诊断词汇一致）后才算迁移合格。
3. **junit 挂接**：`nop-compat-junit` 动态测试入口按 `nop-autotest-core/junit` 先例接线，suite 资源经 classpath 消费。
4. **nop adapter 收口**：`nop-compat-nop` 重写 record/verify + 三 driver，跑全量 220 active case，产出与 `baseline-wi18.json` 同构的报告并逐 case 对齐（220/220 pass @ 同一 Nop 基线）。
5. **canonical 切换（WI20 canonical switch point）**：`nop-compat-nop` 基线测试通过并通过独立复审后，canonical 归属从本仓 `nop-compat/suite/` 切至 `nop-entropy` `nop-compat-suite`；本仓 `nop-compat/README.md` 指针改写，`nop-compat/suite/` 退为固定版本只读镜像（不再在本仓新增/修改 case）。（WI24 切换门裁决注记：canonical 切换门 = digest 恒等 + 独立复审（WI20 评审裁决）；本清单第 5 步原「adapter-baseline 先决门」已被该裁决替代——record 权威在 `nop-compat-nop` Java adapter 落地前仍属本仓 `nop-moonbit` recorder/nop（owner §2）。）

## 4. 本仓收敛形态（迁移后）

- 本仓不再维护 canonical cases；以固定 `nop-compat-v1.0.x` tag/digest 只读消费 Nop 侧 `nop-compat-suite` 资源（升版 = 显式换钉 + 门禁复跑，遵循 owner §7 SemVer 语义）。
- MoonBit adapter（`nop-compat/runner/` + `report-cli/`）保留：声明本端口支持矩阵，从固定版本资源实现 runner，产出 `nop-compat-report/1` 报告回提交。
- `recorder/nop` 退役：record 权威随迁移移交 `nop-compat-nop`；本仓仅保留消费侧 verify 抽样能力（如需）。

## 5. 验收口径

- 迁移后 `nop-compat-nop` 全量 active suite（220 case @ v1.0.0/digest `bbd87ae8…`）在 Nop 参考实现上 220/220 pass，且报告与 `baseline-wi18.json` 逐 case 对齐。
- `nop-compat-core` 校验器对本仓 corpus 与 Java corpus 双跑一致（220 case、digest、`E-*` 拒收负例全数复现）。
- 五 schema + 14 driver 契约 + report 词汇零语义变化；任何差异按 owner §7 SemVer 判定升版并记录。
