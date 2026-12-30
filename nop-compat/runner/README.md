# nop-compat runner（MoonBit 侧消费实现）

本目录承载孵化期的 MoonBit suite runner 核心（`entropy-cloud/nop-moonbit/nop-compat/runner`，M1-WI3 落地）。它按 `docs/architecture/nop-compat-suite.md` §3.2/§4/§5/§7 的 step/comparator/assertion/report 契约解析与消费 `../suite/` 固定版本语料；外部边界的真实 driver 执行（HTTP/GraphQL/DSL 等 adapter）由后续 work item（WI4/WI13）通过本包定义的 SPI 接入。

## 边界

- 只 verify 套件，不生成或改写 `suite/expected`（expected 由 Nop 参考侧 record）；
- 不定义套件格式或第二套 case ID；格式以 `suite/schema/*.json` 与设计文档为准；
- 仅 `moonbitlang/core/json`（stdlib）+ 仓内 `entropy-cloud/nop-*` module（`nop-config/source`、`nop-core/value`、`nop-rule/*`、`nop-serialization/xml`，各 WI 增量引入）；不引第三方 MoonBit 依赖；
- 库代码无 panic/failfast，全部诊断走 `Result[T, String]`，错误消息带 `suite.json:<json path>` / `case.json:<json path>` 位置上下文；
- 不把兼容性测试混入已发布的 MoonBit `nop-*` 运行时 module；迁移到 `nop-entropy` 后，Nop 侧 Java runner/core 在 `nop-compat-core`/`nop-compat-junit`/`nop-compat-nop`，本目录保留为 MoonBit adapter 消费方。
- format surface 登记（WI7）：`support-matrix.json` moonbit surfaces 含 `format` 条目 `not-run(missing-capability)`——冻结 suite v1.1.0 零 format driver/case（INV-WI1-R1 禁止未声明注册），本 runner 零 format adapter；Excel/OOXML 契约层证据与可复用夹具由 `modules/nop-excel`（FG-E0–E5）/`modules/nop-ooxml`（FG-O0–O5）承载，format 面 driver/case 扩容经 nop-parity-acceptance carrier；xlsx 通道 kernel-cli 不可达（`drivers/cli/convert.md` §a）。
- format surface note 续写（WI15）：PDF/SVG/Markdown 契约层证据与可复用夹具由 `modules/nop-pdf`（pdf-toc/pdf-backfill/pdf-geom/pdf-cmp/pdf-census）/`modules/nop-svg`（svg-path/svg-transform/svg-matrix）/`modules/nop-markdown-ext`（markdown-fence/markdown-normalize/markdown-serialize）承载，五缺失 module（office-model/office-doc-model/mermaid/converter/tablesaw）以 `not-run(missing-capability)` 唯一 carrier 登记于 owner doc `data-formats-and-records.md` § WI15（含 main java 计数锚与重开条件）；本续写零 runner adapter、零 caseOverride 翻转（`registry_generated.mbt` 零 diff），`check-support-matrix` 3 参 guard 实跑 exit 0（首日定案：note 续写与 guard coverage 口径兼容，未走 owner-doc-only 回落）。
- format surface note 续写（WI16）：二进制 record 编解码契约层证据与可复用夹具由 `modules/nop-record-codec`（codec-frame/codec-buffer/codec-scalar/codec-field/codec-record/codec-convert 命名组）承载，owner doc `data-formats-and-records.md` §9（四态裁决表 + wire 通道唯一 carrier 行 + 重开条件：ISS-0054 类人类批准 / nop-parity-acceptance binary driver/case carrier / nop-record-codec 扩面 WI）；binary wire parity 通道不可达（冻结 suite 零 binary/record-encoding driver/case；kernel-cli 子命令族 gen/convert/validate + quarkus watch/watch-zip/dbmigration 族均无 binary-record 通道，探针 @ pin 5b0e96ca）；本续写零 runner adapter、零 caseOverride 翻转（恒 10），`check-support-matrix` 3 参 guard 实跑 exit 0。
- format surface note 续写（WI8）：报表竖切片集成证据由 `modules/nop-report/src/report/report_slice_fixtures_wbtest.mbt` 命名组 `report-slice`（slice-bridge/slice-e2e/slice-reject/slice-consume 四族）承载，主链按名声明消费 nop-rule/nop-record/nop-record-codec（WI11 家族 first-of-kind「声明已消费」翻转）；owner doc `data-formats-and-records.md` §10（四态裁决表 + 偏差 D-37–D-41）；xlsx/pdf/docx 文件字节输出、报表 dataset/record IO 与 kernel-cli/quarkus report/xpt 通道不可达（ISS-0054 族，探针 @ pin 5b0e96ca；nop-report-pdf 31 main / nop-report-docx 10 main = 宿主渲染）；本续写零 runner adapter、零 caseOverride 翻转（恒 10），`check-support-matrix` 3 参 guard 实跑 exit 0。
- protocol surface 条目首建（WI9）：`support-matrix.json` moonbit surfaces 含 `protocol` 条目 `not-run(missing-capability)`——冻结 suite v1.1.0 零 protocol driver/case（本地镜像与上游 cc59fa9a 逐面同口径；INV-WI1-R1 禁止未声明注册），本 runner 零 protocol adapter、零 caseOverride 翻转（恒 10）；MQTT 字节面契约层证据与可复用夹具由 `modules/nop-mqtt-codec/src/mqtt_compat_fixtures_wbtest.mbt` 命名组 `mqtt-compat`（compat-frame/compat-reject/compat-topic/compat-acl 四族）承载，owner doc `docs/moonbit-guide/05-nop-platform/network-and-protocols.md` §8（四态裁决表 + 宿主边界声明 + 偏差 D-1–D-3）；MQTT 网络传输/连接生命周期/QoS 重传 = 宿主面（kernel-cli/quarkus 零 MQTT 通道，ISS-0054 族）；driver 契约消费重开条件 = nop-parity-acceptance WI6 落 protocol driver/case（唯一 carrier）；`check-support-matrix` 3 参 guard 实跑 exit 0（首日兼容性定案：protocol 在 SURFACES 合法清单内，未走 owner-doc-only 回落）。
- model-channel note（WI7）：模型工具外部通道契约向量承载于 `modules/nop-xdefs/src/check/model_tool_compat_wbtest.mbt` 命名组 `model-tool-compat`（compat-validate/compat-reject/compat-diff/compat-gen-face 四族，kernel-cli oracle 锚 + `[V]/[S]` 等级；owner doc `docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md` §9 四态裁决表 + 偏差 D-1/D-2 doc-scoped）。cli surface 现状 = 2 drivers / 177 cases（4 convert + 173 db-migration）、零模型 validate/gen case；缺口唯一 carrier = model-compat WI13 缺口单 `docs/requirements/nop-model-dsl-surface-gap-requirements.md` + parity WI4/WI6 Nop 侧扩容通道（`cli:validate`/`dsl:orm`/`dsl:api-model`/`dsl:xbiz` 登记项不视为已覆盖）；通用 CLI 信封/退出码/record-mappings 往返 = dsl WI9 已交付（`driver_convert.mbt` 面，零重做）；本续写零 runner adapter、零 caseOverride 翻转（`registry_generated.mbt` 零 diff，恒 10）；kernel-cli orm/xbiz `[OK]` validate/gen = ISS-0054 第 2 批准点未批 channel-gap（重开条件 = 获批后经 parity/Nop 侧通道另立计划）；orm diff = kernel-cli 零 diff 子命令（上游 Java 内部工具通道），MoonBit 契约 face 复用 `nop-orm-model` ddl/diff 派生锚。

## 模块（单包，lower_snake_case）

| 文件 | 职责 |
| --- | --- |
| `suite_model.mbt` | `suite.json`（nop-compat-suite/1）解析 + 校验：schema/caseSchema 常量、suiteVersion SemVer、surface 九枚举子集（unique + canonical 顺序）、comparator 四集目录（unique）、drivers/cases 注册清单（contract 路径形态、ID↔path 派生一致性）、`suiteDigest` hex64。共享字符级 pattern 助手（semver/kebab/feature/action/check-id/hex64/安全相对路径）与 case ID 分解 `decompose_case_id`。 |
| `case_model.mbt` | `case.json`（nop-compat-case/1）解析 + 校验：ID↔surface/feature/scenario 一致、steps 顺序执行（id 唯一、kebab）、dotted 外部 action 名、input（root/entry/params，路径不得逃逸 case 目录——绝对路径、`..`、反斜杠、空段全拒绝）、expected（file + comparator 词表）、8 类断言词汇及参数形态（闭词汇，词表外拒绝）、codeChecks ID 形态、bindings 仅可引用严格更早 step。 |
| `compare.mbt` | 四 comparator：`json-normalized`（键序无关、数组有序、null≠缺失≠""≠[]、布尔/字符串/数字不隐式互转；数字按**源词面精确有理数比较**——`normalize_number_lexeme` 把任意长度词面规范为 `<sign><digits>e<exp>` 三元组，`1`/`1.0`/`1e0` 相等，不经 Double）；`text-exact`/`bytes-exact`（码点/码元序列精确相等）；`numeric-close`（唯一 Double 域：absolute/ULP/relative 容差，`nan_equals_nan` 默认 false、`signed_zero` 默认 false，±Inf 仅同号相等；ULP 距离按 IEEE 邻步逐走，上限 65536 步——超出应改用 absolute/relative）。 |
| `assert.mbt` | RFC 6901 子集 JSON Pointer 解析（`/` 分隔、`~0`/`~1`、无前导零的数组下标；`Found` vs `Missing` 区分显式 null 与缺失）+ 8 类断言求值（`http-status` 认裸数字或响应信封 `status`；`error-code` 认顶层 `code` 或 `error.code`；`unordered-set-equals` 贪心双射匹配；求值返回 `Passed/Failed/NotEvaluable`，输出形态不可求值时报 Err 而非 fail）。 |
| `report.mbt` | nop-compat-report/1 模型：`Status`（pass/fail/not-run/error）与 `Reason`（host-unavailable/unsupported-backend/missing-capability）闭词汇严格解析；`not-run` 必带 reason、其它状态禁带；聚合优先级冻结 fail > error > not-run > pass（空集 = pass）；`step_result`/`case_result` 构造器强制 reason 规则与 step 聚合一致性；`Report` 携带 suiteVersion + digest，`report_summary` 出逐状态计数与聚合状态。 |
| `adapter_spi.mbt` | driver 执行 SPI：`Driver` trait（`supports`/`execute`，按 surface/feature/action 分发，结构化 `DriverRequest`/`DriverOutput`）+ suite 文件读取抽象 `FsReader` trait（`read_file`/`exists`）——文件模式与 embed 模式共用同一接口；`dispatch` 对不支持的 action 返回类型化 Err（由调用方映射为 `unsupported-backend`）；`EmbedReader` 为 embed 表内存实现；泛型助手 `read_suite_file`/`suite_file_exists`。 |
| `adapter_registry.mbt` | adapter 注册面（WI1 执行框架）：`DriverRegistry` 按 `<surface>:<feature>` 键控（镜像 case-id 前缀形态）；driver 契约清单只从解析后的 `suite.json` drivers 列表声明（钉定 v1.0.0 镜像的 14 份契约），驱动实现经泛型 `register` 注册（闭包捕获，异构 driver 共表，无 trait object）；未声明契约注册/重复注册一律拒绝（INV-WI1-R1/R2）。 |
| `adapter_exec.mbt` | adapter 执行循环（WI1 执行框架）：三层分发 = 注册层（registry lookup）→ SPI 层（`Driver::supports`/`execute` 按 action）→ 比较层（四 comparator + 8 类断言全部复用 compare/assert 核心，零重实现）；套件 pin（v1.0.0 digest `bbd87ae8…f999` 失配即 error）；`run_step`/`run_case` 产出既有 `report.mbt` 状态模型（INV-WI1-E2 降级表）；WI2 独占矩阵 override/carrier/report CI 不在面内（INV-WI1-E4）。 |
| `driver_xlang.mbt` | `dsl:xlang` adapter（WI6 `.xrun` reject face）：`xlang.validate` 经 `nop-serialization/xml` 良构扫描 + 冻结词汇裁决（`InternalTagCompilers.java` 全注册表 29 条 = 24 `c:*` 含 c:break + 5 `macro:*`，未知根标签按全表裁决）——未知根标签 → `nop.err.xlang.xpl.not-allow-unknown-tag`、`c:script` 未知属性 → `nop.err.xlang.xpl.unknown-tag-attr`（allowedNames=[lang, args, returnType]），信封 `{exitCode, files:[{file,status}], summary}` 逐字对齐两份冻结 expected（比较复用 `json_normalized_excluding`，零重实现）；合法 `<c:script>` 形接受（exitCode 0）；`xlang.evaluate` 结构性不支持（gate=ISS-0054）；落位裁决与 Nop 探针锚见文件头注与 owner doc §10。 |
| `driver_xlang_tests.mbt` | WI6 契约向量 8 例（白盒内联夹具，四后端全绿）：bad-root/bad-attr 冻结形镜像（信封对冻结 expected `json-normalized` 相等 + 逐 verdict 错误码断言、双码 per-case 不混用）、合法形正例对照、malformed XML fail-loud 不发明码 `[U]` 标注、`xlang.evaluate` 拒绝、声明契约注册路径（INV-WI1-R1 满足 + 重复注册拒绝）、嵌入矩阵翻转解析（2 冻结 case → pass 无 reason；未翻转 dsl case 仍 surface not-run(missing-capability)；`report_from_registry` 全量派生一致）。 |
| `driver_convert.mbt` | `cli:convert` adapter（WI9 convert 通道面）：薄 adapter 壳——entry 文件解析（`params.entry` 显式形 / 单文件歧义 typed Err）、`params.to` 目标、family 路由（dict.yaml → `modules/nop-datav/src/dict`，其余 → `modules/nop-record/src/convert`；module 层落位裁决，零第二套转换语义）、冻结 `{exitCode, errorMessage, errorCodes, outputs}` 信封（outputs 相对路径排序 + `sha256_hex` 复用；二进制产物 `text: null` 契约预留）；D-17 字面 FQCN 拒绝行 = 外部可观察信封 parity 非异常语义（owner doc §8.3）；fileType 注册表与 GenReverseMappings/默认值语义均落 family module（文件头注与 owner doc §8）。 |
| `driver_xpl.mbt` | `dsl:xpl` adapter（WI7 `xpl.render` gen 通道面）：薄 adapter 壳——`params.template`（`out=/tpl` 形）/`params.files` 模板目录装载、`-i`/`-P` scope 注入（`-P` 胜 `-i`，Nop probe [V]）、冻结 `{exitCode, errorCodes, outputs}` 信封（outputs 词法序 + `sha256_hex` 复用零重实现）；gen 通道模板语义（`.xgen`/`.xrun` 执行、逐字节复制、`@` 忽略、空产物删除、c:include 内联、html 输出模式 prolog）落 `modules/nop-xpl/src/gen`（module 层落位裁决，零第二套模板语义）；D-6 逐 case 错误码映射（仅对应真实 MoonBit 失败类发码，owner doc §11.4）。落位裁决与探针锚见文件头注与 owner doc §11。 |
| `driver_convert_tests.mbt` | WI9 契约向量 5 例（四后端全绿）：4 冻结 case 形内联镜像（信封经 `json_normalized_excluding` 复用比较 + sha256 钉值 41721c58…/bd047866…/6237e430…/字面 FQCN 拒绝行精确断言）、entry 歧义 typed Err 负例、双转确定性信封一致断言。 |
| `driver_xpl_tests.mbt` | WI7 契约向量 9 例（四后端全绿）：4 冻结 case 形内联镜像（exit/产物数/sha256/text/errorCodes 逐字节钉值）、D-6d 负例对照（EDivZero 不发码）、通道边界面（`.xrun` 丢弃/`not-allow-output` 拒绝、空产物删除、`@` 忽略、任意后缀复制）、scope 注入正例对照（-P 胜 -i / 仅 -i）、supports 边界、声明契约注册路径（INV-WI1-R1 + 双注册拒绝）。 |
| `driver_xt_posture_tests.mbt` | WI8 口径守卫向量 3 例（零行为扩展、零矩阵翻转，四后端全绿）：4 份冻结 `dsl:xt` case 经嵌入 registry 派生 = not-run(missing-capability) 且无 flip_override（无 MoonBit XT 加载器，不静默降级）、翻转集恰为 WI6/WI7 既有 6 条 caseOverrides（pass 无 reason）、dsl surface note 载 WI8 口径（xt missing-capability 依据、xpath 无独立契约 + xpl.render 间接覆盖裁决、xlang.evaluate gate=ISS-0054 不变）。`xlang.evaluate` 结构性拒绝沿 `driver_xlang_tests.mbt` 既有向量；XPath 子集边界 fail-loud 语义归 module 测试面（`modules/nop-xpath/src/path/path_test.mbt`），本文件仅 posture 注释不重实现（owner doc §12）。 |
| `support_matrix.mbt` | 端口支持矩阵 + 嵌入 registry 表（WI13）：`RegistryTable{suite_version, suite_digest, case_ids, matrix_json}`（由 `tools/embed-suite.mjs --matrix` 生成到 `registry_generated.mbt`，不手改）；`parse_support_matrix`（nop-compat-support-matrix/1：backend default/surfaces/caseOverrides，声明仅 `pass|not-run`，not-run 必带 §7 reason，pass 禁带）、`matrix_entry_for`（override > surface > default）、`check_matrix_registry`（surface 九枚举内、override 不悬空、registry 全覆盖）、`validate_registry_table` + `report_from_registry`（逐 case 状态由矩阵派生，registry 序，单 `run` step 镜像 case 状态）。WI2 增补：条目可选 `carrier` 字段（WI3 缺口登记认领）；`parse_support_matrix` 内 carrier 守卫——caseOverrides 中非 host-unavailable 的 fail/error/not-run 覆盖项必带 carrier，且每 backend 内一个 carrier id 至多被一条 caseOverride 认领（跨 backend 允许；typed Err，与 `check_matrix_registry` 的 dangling-override 守卫同层自洽、但 registry 无关故驻 parse 层）；翻转工具 `serialize_support_matrix`（canonical 稳定写出）+ `flip_override`（经 caseOverride 写回同一 parse/serialize 路径，pass↔not-run，翻转至 not-run 必须有 carrier 供给）+ `matrix_backend_columns`（report-cli 的逐 backend 加法性证据列）。`support-matrix.json` 为端口能力声明，不入 suite/、不影响 suiteDigest。 |
| `embed.mbt` | embed 表装载 + 校验（embed doctrine，owner §7）：`EmbedTable{ suite_digest, case_ids, files }`（由 `nop-compat/tools/embed-suite.mjs` 生成，不手改）；`validate_embed_table` 校验 digest 形态、case ID 形态/唯一/有对应 `cases/.../case.json`、文件路径安全唯一且按码点字典序（生成器确定性顺序）。校验失败 = `error` 报告，绝不静默通过。 |
| `coverage_matrix.mbt` | parity 覆盖矩阵三方对账 + 基线锁定（WI3）：join key `<surface>:<feature>` 上 drivers[]（14 契约）↔ active cases（嵌入 registry，220）↔ 能力 roadmap 交付状态归约（`declared_supported` = 有 driver ∧ 有 case ∧ 能力 delivered；api blocked 不入集合）；零 case 契约必带唯一 carrier——恰 `dsl:orm`/`dsl:api-model`/`dsl:xlang` → `parity-wi4`（orm 今日仅 inventory 背书并入 `dsl:orm` 行，不重复登记），`/px/` 为 deferred carrier `parity-wi5/nop-api-compat-wi9` 绝不计 pass；孤儿 case/重复契约/缺 carrier/计数漂移一律 typed Err；`codechecks_reconcile` 做 codeChecks 全清单 ↔ MoonBit 同名符号逐名双侧核对（misses 返回为待登记缺口）；`baseline_lock_verify`/`baseline_lock_check_embedded` 为 WI3 基线锁定面——镜像自身声明 pin/digest（嵌入 registry digest + dialect 矩阵 pinnedCommit）对记录常量核对，只读镜像不改写、共享 worktree 移动的 HEAD 不是锁定面。 |
| `coverage_matrix_data.mbt` | WI3 对账输入的单载体数据面（沿 dialect-matrix 派生面先例）：14 个 driver 契约键（suite.json 序）、能力交付行（今日 dsl/db-schema/engine/model/orm/service-runtime + parity WI1/WI2 ✓、api ✗）、零 case carrier 表、钉定逐键 active 计数（cli 177/dsl 12/http 9/graphql 8/storage 5/rpc 5/config 4）、codeChecks 双侧清单（今日双侧皆空——220 case 的 `codeChecks` 字段全为空数组，冷启动实测）、记录 pin `5b0e96ca…` + suiteDigest `bbd87ae8…3f999`。 |
| `model_inventory_data.mbt` | WI1 内置模型清单 49 family 处置表单载体（沿 dialect/coverage 派生面先例，冻结镜像 `suite/inventories/nop-builtin-models.json` 冷启动实测，现钉 pin `8d1d72abfe…`——WI14 重钉，原 WI1 pin `5b0e96ca…` 时代 11008 计数已废，数据面头注勘误在案）：逐族 `total/src/build` 计数（现值 src 首类源 5515、构建副本 5410、合计 10925；src=无 `target`/`_tmp` 路径段）、逐族处置类 `full-load/eval/generate/out-of-scope-carrier` 与能力 roadmap 归属（Closed Adjudication ③：orm/api/xbiz=full-load+generate、xjs/xrun/rule/xwf/task/stream=+eval、恰 `amis-page`=out-of-scope carrier `out-of-scope:amis-page`）、orm 语料地板 162。构建副本族=parity WI3 裁决登记 carrier（parity-wi4），不参与哈希重算断言。 |
| `model_inventory.mbt` | WI1 分类 harness typed 对账面：`parse_model_inventory` 封闭校验（schema/49 行字典序唯一/逐族 total=src+build/全局求和闭包现值 10925/5515/5410（WI14 重钉前 11008/5511/5497）/处置类封闭词汇非空且 out-of-scope 唯类必带 carrier/owner 全非空/orm=162 地板）、`classify_family` **未知 family fail-closed**（枚举外一律 typed Err，无静默漏项——裁决⑤）、`model_inventory_check` 守卫入口（runner 测试 + ci-report 链可达）。 |
| `model_inventory_tests.mbt` | WI1 守卫测试 10 例（全内联 fixture 零宿主读取）：内嵌表全对账、49 行闭包+求和闭包、裁决② spot 行钉定（amis-page 1054/527/527、orm 162/82/80、xdoc 2/2/0、mapper 6/3/3——WI14 重钉前 36/3/33）、owner 全覆盖+恰一 out-of-scope、generate/eval 组合恰 `{api,orm,xbiz}`/`{rule,stream,task,xjs,xrun,xwf}`、未知 family fail-closed 负例（含空值/大小写近碰撞）、篡改 declared/逐族拆分/out-of-scope 混类/杂散 carrier/未知类值/错 schema/重复类值全 typed Err 负例、封闭词汇冻结。 |
| `model_orm_closure_data.mbt` | WI2 ORM 闭包证据单载体（**GENERATED** by `nop-compat/tools/check-orm-closure.mjs --emit-mbt`，regenerate never hand-edit）：`nop-compat-orm-closure/1` 内嵌 JSON——162=82 src（全量加载/xdef 校验）+80 build（在盘同 sha 逐 path 配对背书）、一跳边 dict×278+extends×64/98（清单重数断言）、booted-VFS 闭包解析计数（extends/super、delta 覆盖、template/lint 夹具载体、`ext:dict` 码面分区、unresolved=0）、默认值面（逐实体 `*Prop` 默认属性族 + 列 default）、逐 module 分面。 |
| `model_orm_closure.mbt` | WI2 ORM 闭包 typed 对账面：`parse_orm_closure` 封闭校验（schema/EXPECTED_ORM_COUNT=162 语料闭包/ormTotal=src+build/**pairedEndorsed=buildTotal** 配对缺口 fail-closed（裁决②，背书≠语义重算）/一跳边 278+64/98 钉定/unresolved=0 且 srcCovered=82 无静默漏项（裁决⑥，无 skip 降级）/xdef 挂载契约面非空/模块面字典序唯一且求和闭包）、`orm_closure_check` 守卫入口（runner 测试 + ci-report 链可达）。模型侧证据面——不宣称套件侧 dsl:orm 覆盖（裁决⑤，缺口 carrier=parity-wi4）。 |
| `model_orm_closure_tests.mbt` | WI2 守卫测试 13 例（全内联 fixture 零宿主读取）：内嵌证据全对账、162/82/80/80/12 spot 计数钉定、一跳边 278+64/98、闭包生产语义分区（super×12/delta 覆盖×12/template×1/lint×4/ext-dict×269）、默认值面（entities 349、带默认属性 202、`*Prop` 九槽冻结）、模块面排序+求和闭包、ormTotal/pairedEndorsed/srcCovered/unresolved/inventoryEdges/xdefContracts/模块乱序/模块超计/错 schema 全 typed Err 负例。 |

## 精确数值机制（repr 实测结论）

`@json.parse(text, preserve_number_repr=true)` 在四个后端把源词面保留进 `Json::Number(d, repr~)`（nop-core `value.mbt` 同款先例）；`json-normalized` 因此完全不触碰 Double：两侧取 repr 词面 → 规范化（剥符号/前导零/分数尾零/指数归并）→ 三元组相等即数值相等，任意长度无溢出截断。`numeric-close` 是规范明示的 IEEE-754 域，才将词面经 `double_from_lexeme`（整数累加 ≤2^53 内精确 + 单次除以精确可表示的 10^k）转 Double。

## embed doctrine

wasm/js 后端无运行期文件系统：同一 suite 由 `nop-compat/tools/embed-suite.mjs` 编译期生成 `@runner.EmbedTable`（含 suiteDigest + case ID 清单 + 全部文件内容），生成物不手改；runner 侧先 `validate_embed_table`（digest/ID/路径一致性，失配即 error 报告），再经 `EmbedReader`（`FsReader` 实现）与文件模式同接口读取。生成器与 `validate-suite.mjs` 的摘要算法同源（duplicate-in-verified-sync，`embed-suite.test.mjs` 每次实跑断言两工具 digest 一致）。

## 降级表（WI1 执行循环，frozen report model）

| 情形 | 状态 | reason |
| --- | --- | --- |
| 未注册契约 / 不支持 action（SPI 类型化 Err） | `not-run` | `unsupported-backend` |
| suite 输入/expected 文件缺失（宿主 FS / embed 缺口） | `not-run` | `host-unavailable` |
| 输出/expected 形态不可求值（比较或断言 Err） | `error` | — |
| comparator 失配 / 声明断言失败 | `fail` | — |
| 真实外部系统调用（HTTP/DB/CLI 真跑） | 宿主 | 本包不实现，宿主经 `Driver` SPI 接入 |

case 级聚合沿用冻结优先级 `fail > error > not-run > pass`（`report.mbt`）；矩阵 override/carrier/report CI 为 WI2 独占，本包不含。

## 测试

`runner_tests.mbt`（白盒内联字符串夹具，零运行期 FS 读取）64 例，四后端全绿：

`adapter_exec_tests.mbt`（WI1 执行循环，白盒内联夹具，四后端全绿）15 例：14 契约声明/注册/查重/未声明拒绝/全量注册、pin digest/版本镜像与漂移拒绝、happy-path 两步聚合 pass、按 step 序 action 分发、输出失配 fail、不支持 action 与未注册契约 not-run(unsupported-backend)、缺输入文件 not-run(host-unavailable)、expected 文件损坏 error、断言失败 fail、text-exact 缺 raw 输出 error、裸 slot execute 分发。

- WI4 裁决固化 + WI13 矩阵驱动：220 个注册 case 的 `not-run(missing-capability)` 报告由真实嵌入 registry + `support-matrix.json` 经 `report_from_registry` 逐 case 派生（digest `9f89b472…`/v0.6.0/summary not-run=220 断言（WI4/WI13 时代的历史摘要口径，版本/摘要随冻结推进，不随 v1.0.0 更新）；WI14 全量内置 ORM corpus），手改 not-run ID 清单已移除；矩阵解析/一致性（覆盖、悬空 override、词汇、pass+reason 拒绝、suiteVersion 失配）内联夹具负例；

- suite/case 合法解析 + 逐类拒绝（schema 常量、semver、surface 枚举/顺序、comparator、ID↔path、digest 形态、未知键、ID↔目录不一致、路径逃逸/绝对路径、断言词表外、numeric-close 无容差、binding 引用非更早 step、重复 step id、非法 Pointer）；
- comparator 正/负例：`1`=`1.0`=`1e0`、大整数词面区分、键序无关、数组有序负例、null/缺失/""/[] 互不等、bool vs `"true"` 等严格类型负例、numeric-close absolute/relative/ULP/Nan-Inf 语义；
- JSON Pointer：根/嵌套/`~1` 转义/数组下标/越界/缺键/前导零拒绝、非法 pointer；
- 8 类断言正/负/不可求值；
- report 词汇/聚合优先级/reason 规则/summary；
- SPI dispatch 路由 + embed reader；
- embed 表校验正/负例（digest、缺 case.json、重复 ID、乱序/逃逸路径）。

## 运行

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test -p entropy-cloud/nop-moonbit/nop-compat/runner --target all
```
