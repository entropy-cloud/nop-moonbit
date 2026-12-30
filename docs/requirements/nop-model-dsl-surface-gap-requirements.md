# nop-model-dsl-surface-gap-requirements 模型面 dsl surface 套件缺口登记与扩容需求单

> 权威面: `docs/roadmaps/nop-model-compat-roadmap.md` WI13（勾选权威）；Owner: `docs/architecture/nop-compatibility-and-parity-testing.md` §3–§5。本文为 WI13 内容权威（stable name，current-tense）：逐行 `GAP-*` 编号可被 `nop-model-compat` WI8 深审与 parity 后续批次计划按行号引用。消费来源: `nop-compat/suite/` 只读镜像 v1.1.0、`nop-compat/suite/inventories/nop-builtin-models.json`（pin `8d1d72abfe`）、`docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md` §9、`nop-compat/runner/README.md` model-channel note、`docs/issues/ISS-0054-nop-reference-channel-extensions-human-approval.md`。

## §1 判定口径

1. **覆盖判定以 active case 为准**：一个能力点只有在 suite 存在可 record 且 `[OK]` 形态的 active case 时才视为 suite 侧覆盖。MoonBit 侧契约向量（WI1–WI7：inventory 哈希守卫、ORM 162 闭包、api 结构校验、xbiz 加载/投影契约、codegen 家族向量、核心族守卫、`model-tool-compat` 四族向量）是契约层证据，**不构成 suite 侧模型面覆盖**。
2. **登记 ≠ 覆盖**：本文登记的每一行缺口在 support-matrix 与报告中保持 `not-run(missing-capability)` / 唯一 carrier 口径，**永不计 pass**；每行均携带「登记项不得视为已覆盖」。
3. **channel-gap 冻结形**：`dsl:orm`/`dsl:api-model` 的 cli 校验口径当前唯一合法 record 形态 = 冻结 `[FAIL]` + `nop.err.core.component.unknown-model-file-type`（确定性 fail oracle）；`[OK]` validate/gen 形态阻塞于 ISS-0054 第 2 批准点（kernel-cli pom 注册 orm/xbiz 模型类型 = Nop 参考实现代码变更，需人类显式批准）。冻结形 case 是外部事实快照，不是覆盖。
4. **inventory 为全量唯一权威**：族规模一律以镜像 inventory pin `8d1d72abfe`（`pinnedCommit 8d1d72abfed097be5f79d31a076950ad9a54b8fc`）现值为准——10925 items / 49 families / `orm` 162 / `xbiz` 912 / `xmeta` 1033 / `xdef` 368 / `api` 4。WI1 早期 pin（`5b0e96ca` 时代 11008/5511/5497）计数已废弃，不得沿用。
5. **证据等级**：逐行标注 `[V]`（实跑/实读锚）或 `[S]`（守卫/闭包派生锚）；本文不出现 `[U]` 项。

## §2 缺口清单

### §2.1 矩阵总览（scenario 维 × feature 键）

| scenario 维 | `dsl:orm` | `dsl:api-model`（xbiz 名下） | `dsl:xmeta` | `dsl:xdef` |
| --- | --- | --- | --- | --- |
| 加载 | GAP-ORM-01 | GAP-API-MODEL-01 / -02 | GAP-XMETA-01 | GAP-XDEF-01 |
| 校验 | GAP-ORM-02 | GAP-API-MODEL-03 / -04 / -05 | GAP-XMETA-02 | GAP-XDEF-01 |
| Delta | GAP-ORM-03 | GAP-API-MODEL-06 | GAP-XMETA-03 | —（无独立诉求，见 §2.6 说明） |
| 继承 | GAP-ORM-04 | GAP-API-MODEL-07 | GAP-XMETA-04 | —（既有 `extends-basic` 承载基础面） |
| 默认值 | GAP-ORM-05 | —（无独立诉求，见 §2.3 说明） | GAP-XMETA-05 | —（无独立诉求） |
| 投影 | GAP-ORM-06 | GAP-API-MODEL-08 | —（无独立诉求） | —（无独立诉求） |

「—」格 = 该维度在 roadmap 行文与本需求单裁决下无独立诉求或已由既有 case 承载基础面，非已覆盖宣称。

### §2.2 `dsl:orm`（inventory `orm` 族 162 项）

现状: suite `dsl:orm` 仅 1 例 `orm-minimal-cli-gap`（channel-gap 冻结形 `[FAIL]` + `unknown-model-file-type`），`[OK]` 形 0 例；ORM→GraphQL 投影由 graphql surface 既有两例（`orm-user-findpage` / `orm-user-type-introspection`）部分承载。MoonBit 侧 WI2 闭包守卫 162/162（82 src 全量 + 80 build 同 sha 配对）不构成 suite 覆盖。裁决（OQ3）: **全量口径**——WI2 闭包守卫背书 162 项全量语料的全量性；suite case 落地时钉定代表形样本（实名 + sha256），全量对账由闭包守卫链持续背书。

| 编号 | scenario 维 | 现状 | 目标形态 | 阻塞条件 | 唯一 carrier | 等级 | 裁决 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GAP-ORM-01 | 加载 | 162 项全量加载在 suite 侧 0 例 `[OK]`（仅 1 例冻结形） | 162 项实名语料逐文件加载 case（语料实名 + inventory sha256 钉定） | ISS-0054 第 2 批准点 | parity WI4/WI6 Nop 侧通道（后续批次归属待裁，见 §4） | [V] | 全量（闭包守卫背书）+ suite 代表形钉定 |
| GAP-ORM-02 | 校验 | `orm.validate` 词汇位保留、当前对 orm.xml 确定性 `[FAIL]` | `orm.validate` `[OK]` 形逐文件校验（status/summary/exit 形对账，沿 `xdef.validate` 形） | ISS-0054 第 2 批准点 | 同上 | [V] | 全量语料 + suite 代表形钉定 |
| GAP-ORM-03 | Delta | `_vfs`/`_delta` 覆盖无独立 suite case（WI2 闭包 delta 覆盖×12 为 MoonBit 侧证据） | `_vfs/_delta` 覆盖关系 case（delta 覆盖生效形） | ISS-0054 第 2 批准点（`[OK]` 形） | 同上 | [S] | 代表形钉定 |
| GAP-ORM-04 | 继承 | `x:extends` 继承链（`app.orm.xml` → `_app.orm.xml`）无独立 suite case（WI2 extends 边 dict×278 + extends×64/98 为 MoonBit 侧证据） | 继承链加载/校验 case | ISS-0054 第 2 批准点（`[OK]` 形） | 同上 | [S] | 代表形钉定 |
| GAP-ORM-05 | 默认值 | ORM 默认值语义对账无 suite case（WI2 默认值面 entities 349 / 带默认属性 202 / `*Prop` 九槽为 MoonBit 侧证据） | 默认值语义对账 case | ISS-0054 第 2 批准点（`[OK]` 形） | 同上 | [S] | 代表形钉定 |
| GAP-ORM-06 | 投影 | ORM→GraphQL 投影仅 2 例（findpage / introspection）；ORM→codegen 投影不越 WI5/WI7 已裁决边界 | 投影 case 扩容（实体 CRUD 面/过滤行为） | 无（通道可达，dev/H2 boot） | 同上 | [V] | 代表形钉定 |

每行均声明: **登记项不得视为已覆盖**。

### §2.3 `dsl:api-model`（xbiz 名下；inventory `api` 族 4 项 + `xbiz` 族 912 项）

现状: suite `dsl:api-model` 仅 1 例 `xbiz-minimal-cli-gap`（channel-gap 冻结形）；xbiz 投影由 graphql/http 各 1 例（`xbiz-active-findpage`）承载。**无独立 `dsl:xbiz` feature 键**（parity WI4 通道裁决: xbiz 外部面由 api-model 契约承载，不新建契约，912 项诉求逐项落本契约名下）。WI3/WI4 MoonBit 侧 api 结构校验与 xbiz 闭包证据不构成 suite 覆盖。裁决（OQ3）: `api` 族 4 项 = **全量**（inventory pin 背书全数逐项）；`xbiz` 族 912 项 = **全量口径**（WI4 xbiz 闭包背书全量性）+ suite 代表形钉定。

| 编号 | scenario 维 | 现状 | 目标形态 | 阻塞条件 | 唯一 carrier | 等级 | 裁决 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GAP-API-MODEL-01 | 加载（api 族） | `api` 族 4 项在 suite 侧无逐项加载 case | `*.api.xml` 4 项逐项加载 case（全数，实名钉定） | kernel-cli api 模型类型可达性同 ISS-0054 族裁决 | parity WI4/WI6 Nop 侧通道（后续批次归属待裁） | [V] | 全量（4 项全数） |
| GAP-API-MODEL-02 | 加载（xbiz 族） | 912 项在 suite 侧 0 例 `[OK]`（仅 1 例冻结形） | 912 项实名语料加载 case（api-model 契约名下） | ISS-0054 第 2 批准点 | 同上 | [V] | 全量口径（xbiz 闭包背书）+ 代表形钉定 |
| GAP-API-MODEL-03 | 校验（xbiz validate） | `xbiz.validate` 词汇位保留、当前确定性 `[FAIL]` | `xbiz.validate` `[OK]` 形逐文件校验 | ISS-0054 第 2 批准点 | 同上 | [V] | 全量语料 + 代表形钉定 |
| GAP-API-MODEL-04 | 校验（语义面） | 必需 `ext` 属性 / 方法与消息字段属性 / API vs SPI 校验无 suite case（WI3 MoonBit 侧结构校验为契约层证据） | api 模型语义校验 case | ISS-0054 族可达性裁决 | 同上 | [S] | 代表形钉定 |
| GAP-API-MODEL-05 | 校验（声明面） | `bo:` 内置动作 / 自定义动作 / action·auth 声明校验无独立 case（WI11 投影例仅承载 active_findPage 语义一例） | 声明校验 case | 无/ISS-0054 族（按形） | 同上 | [S] | 代表形钉定 |
| GAP-API-MODEL-06 | Delta | xbiz delta 覆盖（同目录基文件覆盖机制）无独立 case | delta 覆盖 case | ISS-0054 第 2 批准点（`[OK]` 形） | 同上 | [S] | 代表形钉定 |
| GAP-API-MODEL-07 | 继承 | `x:extends=_<Entity>.xbiz` + gen-extends/post-extends 机制无独立 case | 继承机制 case | ISS-0054 第 2 批准点（`[OK]` 形） | 同上 | [S] | 代表形钉定 |
| GAP-API-MODEL-08 | 投影 | GraphQL/REST 投影各 1 例（`xbiz-active-findpage`） | 投影 case 扩容（多动作/多实体面） | 无（通道可达，dev/H2 boot + 认证态） | 同上 | [V] | 代表形钉定 |

`xbiz` 族默认值维无独立诉求（orm 面默认值语义由 GAP-ORM-05 承载）；此为诉求裁决，非覆盖宣称。每行均声明: **登记项不得视为已覆盖**。

### §2.4 `dsl:xmeta`（inventory `xmeta` 族 1033 项）

现状: suite `dsl:xmeta` 2 例（`file-record-extends` / `file-record-delta`），覆盖继承/Delta 基础形；1033 项族规模 vs 2 例 case。xmeta 是 kernel-cli registered type（validate 进入装载链，WI7 实锚），`[OK]` 形不被 ISS-0054 阻塞。WI6 core-xml-model 守卫（MoonBit 侧全量加载/校验）不构成 suite 覆盖。裁决（OQ3）: **代表性钉定**（WI6 守卫为 MoonBit 侧证据面，suite 不追全量枚举）。

| 编号 | scenario 维 | 现状 | 目标形态 | 阻塞条件 | 唯一 carrier | 等级 | 裁决 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GAP-XMETA-01 | 加载 | 2 例 vs 1033 项族；加载面仅 file-record 形 | 实名语料加载 case 扩容（schema 挂载形多样本） | 无（通道可达） | parity WI4/WI6 Nop 侧通道（后续批次归属待裁） | [V] | 代表形钉定 |
| GAP-XMETA-02 | 校验 | `[OK]` validate 形无 case（WI7 实锚: xmeta validate 进入装载链，确定性 fail 形逐码） | `[OK]`/装载链确定性 fail 形校验 case | 无（registered type） | 同上 | [V] | 代表形钉定 |
| GAP-XMETA-03 | Delta | 仅 `file-record-delta` 1 例 | delta 覆盖形扩容 | 无 | 同上 | [V] | 代表形钉定 |
| GAP-XMETA-04 | 继承 | 仅 `file-record-extends` 1 例（根级 `x:extends` 面 248 例为 MoonBit 侧实测锚） | 继承形扩容 | 无 | 同上 | [V] | 代表形钉定 |
| GAP-XMETA-05 | 默认值 | 默认值语义无 suite case | 默认值语义 case | 无 | 同上 | [S] | 代表形钉定 |

每行均声明: **登记项不得视为已覆盖**。

### §2.5 `dsl:xdef`（inventory `xdef` 族 368 项）

现状: suite `dsl:xdef` 5 例（`extends-basic` / `coder-record-file` / `coder-prompts` / `error-malformed-xml` / `error-unknown-schema`），已覆盖继承基础形与两类显式拒绝形；368 项族 vs 5 例 case。WI6 xdef 全量守卫（MoonBit 侧 183 src well-formed 面）不构成 suite 覆盖。裁决（OQ3）: **代表性钉定**。

| 编号 | scenario 维 | 现状 | 目标形态 | 阻塞条件 | 唯一 carrier | 等级 | 裁决 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| GAP-XDEF-01 | 校验（含加载） | 校验场景 5 例 vs 368 项族；装载链确定性 fail 形仅 2 例拒绝形 | 校验场景扩容（装载链 fail 形逐码 / 混合多文件逐文件形等，沿 WI7 kernel-cli oracle 锚） | 无（xdef registered type） | parity WI4/WI6 Nop 侧通道（后续批次归属待裁） | [V] | 代表形钉定 |

继承/Delta/默认值/投影维无独立诉求（`extends-basic` 承载继承基础面；其余维在 roadmap WI13 行文下无独立诉求）。此为诉求裁决，非覆盖宣称。本行声明: **登记项不得视为已覆盖**。

### §2.6 矩阵裁决汇总

- 命名规则: `GAP-<FEATURE>-nn`，`FEATURE ∈ {ORM, API-MODEL, XMETA, XDEF}`（feature 键去 `dsl:` 前缀、大写连字）；编号在本文内稳定且只增不改义。
- 全量 vs 代表性逐 feature 裁决（OQ3）: `orm` 162 = 全量口径（WI2 闭包守卫背书）+ suite 代表形钉定；`xbiz` 912 = 全量口径（WI4 xbiz 闭包背书）+ 代表形钉定；`api` 4 = 全量（pin 背书全数）；`xmeta` 1033 / `xdef` 368 = 代表性钉定（WI6 守卫为 MoonBit 侧证据面）。全量口径下 suite 仍只落代表形 case——全量性由闭包/守卫链背书，不伪装为 suite 覆盖。
- 每行（含「—」格说明）均声明: **登记项不得视为已覆盖**；登记状态只随 roadmap 勾选与后续批次交付改变，本文不改写覆盖状态。

## §3 driver 契约需求

扩容 case 落地时逐 feature 遵守以下契约口径（复用既有词汇，零新 action）:

1. **action 词汇**: 复用 `nop-compat/suite/drivers/dsl/orm.md` §b `orm.validate`、`nop-compat/suite/drivers/dsl/api-model.md` §b `xbiz.validate`（形态沿 `nop-compat/suite/drivers/dsl/xdef.md` §b: 工作区复制 + `validate <work-rel-paths>`）；投影 case 复用 `graphql.request` / `http.request`。零新增 action、零 runner adapter 新增。
2. **expected 形**: validate 类 expected = 结构化 `{exitCode, files:[{file,status}], summary}`，comparator `json-normalized`；投影类 expected = 响应信封 `{status, headers:{content-type}, body}`（graphql）或 REST 信封（http），冻结断言只钉稳定字段（per-boot 易变值不入断言或按 excludePointers 机制剔除）。
3. **语料选取口径**: 语料实名 + inventory sha256 钉定（WI7 先例: 四实名样本 `nop/wf/orm/app.orm.xml`、`nop/ai/schema/coder/resource.xdef`、`NopDatavChatSession.xmeta`、`dingflow-tran.xlib`，inventory pin `8d1d72abfe` 逐字节对账）。§2.2/§2.3 全量口径 feature 的代表形样本由此口径选取；全量对账由 WI2/WI4 闭包守卫链背书。
4. **record 通道**: 全部经 Nop 侧 recorder（`nop-compat/recorder`，nop-parity-acceptance 载体）record；本仓 `nop-compat/suite/` 为只读镜像，本仓禁改 suite/expected。
5. **验收规则**: 登记项在 support-matrix 与报告中保持 `not-run(missing-capability)` / 唯一 carrier 口径；`not-run`/carrier 形态**永不计 pass**；channel-gap 冻结形 case fail（如注册发生后的行为变化）如实 fail 并触发 expected 重审（`nop-compat/suite/drivers/dsl/xdsl.md` §d 同口径）。

## §4 扩容通道与批次归属

- **通道**: 模型面扩容与 record 走 nop-parity-acceptance 的 Nop 侧通道（Owner `docs/architecture/nop-compat-suite.md` §3–§7）；本仓不建 machine-readable registry，消费方按 `GAP-*` 行号读本文（OQ2 备选留档不采纳）。
- **已交付**: parity WI4 batch-1 已勾——Nop 侧首批 12 case（220→232）含 `dsl:orm#orm-minimal-cli-gap` 与 `dsl:api-model#xbiz-minimal-cli-gap` 两冻结形 carrier，并显式承载模型面 `dsl:orm`/`dsl:api-model`/`dsl:xbiz` 需求单职责（本文即该需求单的内容权威落位）。
- **未勾**: parity WI6 未勾（scope = format/protocol 面），不在本文下静默承接模型面扩容项。
- **后续批次归属（OQ1，如实登记）**: parity WI4 batch-1 已交付；模型面扩容项的后续认领批次归属待 coordinator 裁定，本文不静默指派到任何未勾 WI。认领批次计划按 §2 行号逐项引用本文行。

## §5 重开条件

1. **ISS-0054 第 2 批准点获批**（kernel-cli pom 注册 orm/xbiz 模型类型）: `dsl:orm`/`dsl:api-model`（xbiz 名下）的 `[OK]` validate/gen 形态解锁；获批后经 parity Nop 侧通道批次化立项，channel-gap 冻结形 case 的 expected 须同步重审（冻结形会如实 fail）。
2. **ISS-0054 第 1 批准点获批**（quarkus `nop-cli` 确定性求值输出通道）: 解锁 `dsl:xlang` 可执行 action——归 `nop-dsl-compat` 面，此处仅索引不重复登记。
3. **WI8 深审 findings** 裁定本文增补: 按 `GAP-*` 行号增补/修订，编号只增不改义。
4. **上游外部通道变化**（如 kernel-cli 出现 orm diff 子命令）: 按既有 carrier 规则登记，见 `model-first-and-codegen.md` §9。

## §6 消费方索引

| 消费方 | 消费口径 |
| --- | --- |
| `nop-model-compat` WI8 深审 | 按 §2 `GAP-*` 行号逐行引用核对（登记 ≠ 覆盖逐行携带） |
| parity 后续批次计划 | 按 §2 行号逐项认领（归属裁见 §4） |
| `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md` §9 Deferred 行（「模型通道 suite case」行） | 具名指针指向本文路径；登记锚互证 |
| `nop-compat/runner/README.md` model-channel note（WI7 行） | 具名指针指向本文路径；登记锚互证 |
| roadmap `nop-model-compat-roadmap.md` WI13 行 | 勾选权威；本文为内容权威 |
| `docs/issues/ISS-0054-…md` | §5 重开条件的权威源 |
