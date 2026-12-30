---
status: active
mission: nop-dsl-compat
work-item: WI9
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-record, moon-test-serialization, moon-test-datav, moon-info, digest-consistency, report-cli, age-docs, plan-check]
---

# 2026-12-30-9700-wi9-cli-external-channel-compat-plan CLI 外部通道兼容与 cli:convert 全量证据

> 来源：`docs/roadmaps/nop-dsl-compat-roadmap.md` M2-WI9；所有者：`docs/architecture/nop-compatibility-scope.md` §2（CLI/进程入口行 + PB6 后端参数偏移注记）
> 相关：依赖 WI3 ✓（validate 通道信封 `{exitCode, files, summary}` 已交付，`drivers/dsl/xdef.md` 契约）、WI7 ✓（gen 通道已交付：`modules/nop-xpl/src/gen` + `nop-compat/runner/driver_xpl.mbt`）、nop-parity-acceptance WI1 ✓（adapter/报告框架）。前置 WI1–WI8 全部 ✓。交付物：CLI 兼容层 + `cli:convert` 全量证据（roadmap 明文）。
> 协调者裁决（2026-12-30，lead）：(1) `work-item` 沿用裸 `WI9` 形（WI6/WI7/WI8 先例一致）；(2) plan-id `9700`（既有 6200–9500 顺延，目录实测无占用）；(3) **范围裁决**：roadmap 交付物「cli:convert 全量证据」的诚实口径 = 套件冻结 `cli:convert` case 族 **4/4 全量可执行化**（实测 suite v1.1.0 该族恰 4 case）；`cli:db-migration` 173 case 归 `nop-db-schema-compat` WI3/WI13 carrier，本计划不承载、不翻转、如实登记边界——不承诺 177-case parity；(4) validate/gen 通道信封已由 WI3/WI7 交付，本计划以交叉引用登记为已交付 CLI 通道面（不重实现、不重述 owner doc §10/§11/§12 表）；(5) payload 卫生：日志/回执 prose **不得内联完整 payload hash**——一律截断-8 或「plan 行实时值」措辞（WI6/WI7 先例）；(6) 执行者 Phase 1 必须逐个全读 4 份冻结 convert case 的 case.json/expected/checks/README.md 与 `drivers/cli/convert.md`（§c.1 per-face errorMessage 判据在案）；(7) errorMessage 口径：cli/convert face 按 driver §c.1 **可钉** errorMessage（CLI stderr/stdout 原样可观察 + checks/README 声明），adapter 错误文本映射沿 WI7 ruling 6 先例逐 case 显式表列进 owner doc 偏差清单续编；(8) `cli.convert` 错误映射与产物字节钉全部为**单进程纯函数执行面**（无 Nop jar 依赖），MoonBit 端外通道等价 = 同信封 + 产物字节命中；(9) suite 只读镜像零字节改动，Nop 侧全程只读，ISS-0054 items 1/2 OPEN 不触发本计划任何 gate；(10) owner doc 落位（open question 1）：四态裁决表落 `docs/architecture/nop-compatibility-scope.md` 新 §（WI9 roadmap 明文 owner 即该 doc）；(11) 错误文本形态（open question 4）：Phase 2 裁决——优先复现冻结 expected 的字面 FQCN 行（外部可观察 parity），如 MoonBit 侧无法确定性复现则 declared-equivalent 确定性行 + 逐 case 映射表入偏差清单；(12) 执行首日复核 suite 版本/计数/digest（open question 5）。

## Current Baseline

- **冻结 driver 契约**（`nop-compat/suite/drivers/cli/convert.md`，suite v1.1.0）：`cli.convert` action = `convert <input> -o <output>`；输入/输出 fileType 按**文件名第一个点之后**的剩余部分解析（`demo.record-mappings.xml` → `record-mappings.xml`；`out.yaml` → `yaml` 未注册）；无 loader/saver 组合 → `java.lang.IllegalArgumentException: unsupported transformation from <from> to <to>`、exit 1、无产物；同输入重复转换字节级确定；**xlsx 形态在本通道不可达**（kernel-cli 未注册 `record-mappings.xlsx` loader）、quarkus `nop-cli` convert 失败 exit code 不可靠不作 oracle——xlsx 交换面不落 case（冻结口径，如实登记不实现）；`xdef` 仅 DSL XML 形态（→ 非 xml 目标 = 确定性 unsupported）。expected 信封 `{exitCode, errorMessage, errorCodes, outputs:[{file, sha256, text}...]}`、comparator `json-normalized`、outputs 按相对路径排序自动捕获、`errorMessage` = 输出中首个行首 `<fqcn>(Exception|Error): <msg>` 确定性异常行。**§c.1 per-face 判据**：cli/convert face 可钉 errorMessage；db-migration face 排除 errorMessage（宿主日志通道，非本计划面）。
- **冻结 case 族**（`nop-compat/suite/cases/cli/convert/`，恰 4 个 active case，实测目录）：`record-mapping-xml-to-yaml`（exit 0，产物 `out.record-mappings.yaml` bytes-exact：`xmlns:x:` 首行、camelCase 键、`false` 默认值显式产出、`schema: { }` flow 形）、`record-mapping-yaml-to-xml`（exit 0，产物 `out.record-mappings.xml` bytes-exact：`<?xml version="1.0" encoding="UTF-8" ?>` 声明头、属性序、空行形态）、`dict-yaml-to-xml`（exit 0，`export-status.dict.yaml` → `out.dict.xml` bytes-exact：dict label/locale/valueType + option 序列）、`error-unsupported-target-format`（exit 1，`code-semantics.xdef` → json 目标，errorMessage 钉 `java.lang.IllegalArgumentException: unsupported transformation from xdef to json`、空产物）。4 份 checks/README 均声明 bytes-exact 钉 + 多段后缀注记。
- **MoonBit 侧实态（实探）**：`nop-compat/runner/` 无 cli/convert driver adapter（现有 `driver_xlang`/`driver_xpl`/`driver_config`/`driver_rule`）；`support-matrix.json` cli surface = `not-run(missing-capability)`（note「needs a Nop cli executor … none exists yet」）。`modules/nop-record/src/mapping` 已交付 record-mapping **变换 face**（apply/patternFields/flattenFrom/flattenTo/reverse 命名，README 在案）但 **XML/XDSL mapping 解析 = host（未交付）**；`modules/nop-serialization/src/yaml` 实探为 **parse-only**（`yaml_to_value` 面，无 writer）——Nop lexeme-faithful YAML/XML 产出面今日不存在；`modules/nop-datav/src/model` dict 为 label 投影、无 dict.yaml/dict.xml 序列化 face。即：**convert 通道 MoonBit 端今日零可执行面**，4 case 全部解析为 `not-run(missing-capability)`。
- **已交付 CLI 通道面（交叉引用，不重述）**：validate 信封（WI3，`drivers/dsl/xdef.md` + runner dsl:xdef 执行路径）、gen 通道（WI7，`drivers/dsl/xpl.md` + `modules/nop-xpl/src/gen` + `driver_xpl.mbt`，信封 `{exitCode, errorCodes, outputs}`）。WI6/WI7/WI8 owner doc 四态裁决表与 D-1~D-12 偏差清单为既成契约面（`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md` §10/§11/§12）。
- **ISS-0054 边界**：items 1/2（Nop 参考实现代码变更）OPEN——本计划零触碰 Nop 侧、全程只读 oracle（且 convert 通道行为钉为纯函数面，无 jar 依赖）；套件扩容仅经 nop-parity-acceptance carrier，`nop-compat/suite/` 只读镜像零字节改动。
- **分工边界**（roadmap Cross-Cutting）：CLI gen-migration/db-migration 通道归 `nop-db-schema-compat`；record/record-mapping 数据交换执行语义归 `nop-engine-compat` WI6——本计划只对齐 **convert 通道信封与往返字节形态**。

## Goals

- **owner doc 新 § 就位**：CLI 外部通道兼容裁决落 `docs/architecture/nop-compatibility-scope.md` 新 §（四态裁决表：支持 / 显式拒绝 / channel-gap / Deferred，current-tense；Nop 侧只读探针锚定，不发明规则；§10/§11/§12 交叉引用零重述）。覆盖：三通道信封对照（validate `{exitCode, files, summary}` / gen `{exitCode, errorCodes, outputs}` / convert `{exitCode, errorMessage, errorCodes, outputs}`）、convert fileType 后缀解析规则、record-mappings/dict 往返字节确定性、`unsupported transformation` 显式拒绝、xlsx 不可达与非 XML 目标拒绝的冻结登记面、errorMessage per-face 判据（driver §c.1 引用）、PB6 后端参数偏移注记的适配说明。含「与 Nop 参考语义的已知偏差清单」（沿 D-序列续编）与逐 case 错误文本映射表（ruling 7）。
- **`cli:convert` 4/4 冻结 case 在 MoonBit 端可执行化**：convert 执行面落盘（record-mappings XML 解析 + lexeme-faithful YAML/XML 产出、dict YAML 解析 + lexeme-faithful XML 产出、fileType 后缀解析、unsupported transformation 拒绝、信封组装）+ runner `cli:convert` driver adapter + `flip_override` 机器派生矩阵翻转（恰 4 条 caseOverride，NotRun→Pass 按 adapter 实测判定），不手改 report。
- **validate/gen 通道登记**：owner doc 新 § 以交叉引用登记 WI3/WI7 已交付的 validate/gen 信封为 CLI 兼容层的已交付通道面；`support-matrix.json` cli surface note 更新为 WI9 口径（convert 可执行化 + db-migration 缺口归 sibling roadmap carrier）；`dsl:xt` 4 case 与 `xlang.evaluate` 维持既有口径不动。
- **显式拒绝面完整一致**：已交付子集外构造（未注册 fileType、xlsx、非 XML 目标）fail-loud 显式拒绝并按冻结形态报告，绝不静默降级；xlsx/quarkus-oracle 不可达事实按 driver §a 口径登记为 channel-gap。
- 证据：`cli:convert` 契约形镜像测试（4 冻结 case 形内联回归基线：3 成功形逐产物 sha256/text bytes-exact + 1 拒绝形 exit 1 + errorMessage 精确断言）+ 矩阵翻转证据 + 全树门禁不回退。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054 items 1/2 OPEN；Nop 侧全程只读；oracle jar 仅只读探针）。
- `nop-compat/suite/` 只读镜像的任何直接修改（expected/断言/case/digest）；套件扩容走 nop-parity-acceptance carrier。
- `cli:db-migration` 173 case 与 gen-migration 通道（carrier = `nop-db-schema-compat` WI3/WI13；本计划仅在 owner doc/矩阵 note 登记归属，不实现不翻转）。
- xlsx 交换面（driver §a 冻结不可达口径：kernel-cli 未注册 `record-mappings.xlsx` loader；quarkus convert exit code 不可靠不作 oracle——登记不落 case）。
- record-mapping **变换执行**语义扩展（flatten/patternFields/reverse 的执行面已由 nop-record 交付，本计划只消费其解析/产出所需子集；数据交换执行语义归 `nop-engine-compat` WI6）。
- validate/gen 通道信封的任何重实现（WI3/WI7 已交付，交叉引用登记 only）。
- quarkus `nop-cli` 通道（失败 exit 不可靠，driver §a 冻结非 oracle）。

## Task Route

- 类型：`implementation`（cli.convert 通道外部契约投影 + MoonBit 侧 convert 执行面 + runner adapter 执行面）
- 所有者文档：`docs/architecture/nop-compatibility-scope.md`（§2 owner + 新 § 裁决表）、`docs/architecture/nop-compat-suite.md`（suite 契约）、`nop-compat/suite/drivers/cli/convert.md`（driver 冻结契约）、`docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md`（§10/§11/§12 交叉引用）
- 技能选择依据：`nop-git`（worktree/commit 纪律）；评审期可选用 `nop-grillme` 澄清裁决表边界；其余无专属 skill。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`，自当期 main HEAD 含 WI8 交付分叉——Phase 1 首日显式确认/创建），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`（slug 后缀，并行 worktree 规则）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-record` | `cd modules/nop-record && moon test --target all` |
| `moon-test-serialization` | `cd modules/nop-serialization && moon test --target all` |
| `moon-test-datav` | `cd modules/nop-datav && moon test --target all` |
| `moon-info` | `cd modules/nop-record && moon info && cd ../nop-serialization && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-30-9700-wi9-cli-external-channel-compat-plan.md` |

Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（branch `feat/nop-compat-migration` @ `cc59fa9ab0`）与既有 master checkout；oracle jar 仅作只读探针（补漏探针按需），不得重建/修改 Nop 源；探针工作区在 gitignored `_tmp/`（不写 Nop 仓受控路径）。convert 行为钉以冻结 expected bytes-exact 文本为唯一字节 oracle（driver §a WI12 实测 record + 4 case expected）。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：Nop 侧只读探针 + 四态裁决表落 owner doc

Targets: `docs/architecture/nop-compatibility-scope.md`（新 §），`docs/logs/{year}/{month}-{day}-nop-dsl-compat.md`
Skill: none

- [x] 新增：Nop 侧只读语义探针（pin `cc59fa9ab0` checkout / oracle jar，仅补漏），逐项取证并钉实名锚：`convert` 全链（`KernelCliConvertCommand` 实名文件）、fileType 按**第一个点之后**解析的注册表机制（register-model.xml loaders：record-mappings/dict/xdef 的 loader/saver 组合实名行）、`unsupported transformation` 抛出点与 exit 1 形态、record-mappings XML loader 与 YAML/XML saver 的序列化器实名类（`xml` 声明头/缩进/属性序/空行形态来源；`yaml` camelCase 键/`false` 默认值/`schema: { }` flow 形来源）、dict YAML loader/XML saver 实名类、字节确定性（同输入双转 sha256 一致的已冻结 record 锚）、xlsx 不可达与 quarkus 非 oracle 冻结口径复核。**证据规则：每个裁决行锚 Nop 实名文件/冻结 case expected/实测 record；无法确证如实标 `unverified`。**
- [x] 新增：MoonBit 侧实态探针（只读）：`nop-record/src/mapping` 现有 face 与 convert 所需解析子集的缺口清单（XML 解析 = host 的 README 声明行实锚）、`nop-serialization` yaml/xml 包 parse/writer 面 inventory（yaml writer 缺失实证；xml 面已有通用 `xnode_to_text` writer——inventory 如实记录该事实与「无 record-mappings lexeme-faithful writer」的差距，评审 minor-2）、`nop-datav` dict 模型与 dict.yaml 面距离、`nop-xdefs` parse 面 XML 解析可复用性评估（record-mappings.xdef 属 xdsl 家族，WI3 已交付 XML 加载链）——产出落位候选清单供 Phase 2 裁决。
- [x] 决策：四态裁决表逐构造落 owner doc 新 §（current-tense）——以 Phase 2 预期落地面为「支持（WI9 起）」、以冻结不可达口径为「channel-gap」、以显式拒绝构造为「显式拒绝」逐行落表：三通道信封对照行（交叉引用 WI3/WI7 交付，不重述 §10/§11/§12 表）、convert fileType 解析行、record-mappings/dict 往返字节确定性行、`unsupported transformation`/非 XML 目标/xlsx 行、errorMessage per-face 判据行（driver §c.1 引用）、PB6 后端参数偏移适配注记行；含「与 Nop 参考语义的已知偏差清单」续编（D-13 起）与逐 case 错误文本映射表占位（Phase 2 定案，ruling 7）。
- [x] 证明：裁决表每行可溯源（实名锚/冻结 case expected/实测 record/退出码）；4 份冻结 convert case 的 case.json/expected/checks-README 全读并逐条对照裁决表行（ruling 6）；`digest-consistency` exit 0（镜像零改动实证）；`age-docs` exit 0；`plan-check` exit 0。

退出标准：

- [x] owner doc 新 § 就位：四态裁决表 + 偏差清单续编 + validate/gen 已交付面交叉引用登记 + xlsx/db-migration 归属登记 + 探针证据锚，冷启动读者可据此执行 Phase 2/3；§10/§11/§12 交叉引用零重述。
- [x] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需）。
- [x] `docs/logs/` 更新（裁决记录一节；slug 后缀日志文件）。

## Phase 2 — convert 执行面落位裁决 + MoonBit 侧实现（解析/产出/信封）

Targets: `modules/nop-record/`（mapping XML 解析 + 序列化产出面，或执行首日裁决的落位 module——含 `nop-serialization`/`nop-datav`/`nop-xdefs` 候选）、module README/INV
Skill: nop-git

Phase 首日显式动作：确认 roadmap 专属 worktree `../worktrees/nop-moonbit-nop-dsl-compat`（branch `nop-dsl-compat`）。

- [x] 决策：convert 执行面落位裁决（执行首日定案写入 Execution 记录）：候选 (a) `nop-record` 内新增 mapping 解析/产出包（变换 face 同 module 归属，依赖方向干净）vs (b) `nop-serialization` 扩 writer + `nop-record` 薄组合 vs (c) 其他执行首日实证裁决的落位。裁决依据：record-mappings.xdef XML 解析可否复用 `nop-xdefs`/既有 XML 加载链、YAML/XML writer 的 lexeme-faithful 归属层次（模板语义 vs 序列化语义）、沿 WI7「不重建第二套语义」判据；落位理由实写，README 降级/能力表如实同步更新。
- [x] 决策：错误文本映射裁决（执行首日定案，ruling 7/11 口径）：`error-unsupported-target-format` 冻结 expected 钉 `java.lang.IllegalArgumentException: unsupported transformation from xdef to json`——MoonBit 侧确定性失败类（未注册 fileType 组合）映射为外部对等 errorMessage 形（`<fqcn>(Exception|Error): <msg>` 确定性行），优先复现冻结字面行（外部可观察 parity）——偏差表行显式声明：文本复现仅为外部可观察信封 parity，非 Java 异常语义声明（评审 minor-3，沿 WI7 D-6 措辞）；不可确定性复现则 declared-equivalent + 逐 case 映射表进 owner doc 偏差清单续编、锚冻结 case 依据；不全局推断、`[U]` 项不宣称已验证；成功形态恒 errorMessage null / errorCodes 空数组。
- [x] 新增：convert 执行面——record-mappings.xml 解析（复用裁决的 XML 加载链）→ lexeme-faithful YAML 产出（对 `record-mapping-xml-to-yaml` expected 逐字节命中）与 record-mappings.yaml 解析 → lexeme-faithful XML 产出（对 `record-mapping-yaml-to-xml` expected 逐字节命中，含声明头/属性序/空行形态）；dict.yaml 解析 → lexeme-faithful dict.xml 产出（对 `dict-yaml-to-xml` expected 逐字节命中）；fileType 后缀解析（第一个点之后、多段完整后缀注册表）与未注册组合 → `unsupported transformation from <from> to <to>` 确定性拒绝（exit 1、无产物）；`{exitCode, errorMessage, errorCodes, outputs:[{file, sha256, text}]}` 信封组装（outputs 排序、二进制产物 text null 只留 sha256 的契约面预留）；同输入双转字节确定性断言（driver §a）。逐项对 4 冻结 case 的 expected 断言形；比较/信封复用 WI6/WI7 已交付语义（`json_normalized_excluding`），零重实现。
- [x] 证明：`moon-test-record`/`moon-test-serialization`/`moon-test-datav`（按实际落位 module 取舍，未触碰的 key 在 Verification 行如实标注 scoped/skip 理由）契约向量全绿（4 冻结 case 形内联镜像：3 成功形逐产物 sha256/text bytes-exact 断言、1 拒绝形 exit 1 + errorMessage 精确断言；正例对照 + 显式拒绝形各覆盖；双转确定性向量）；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0。

退出标准：

- [x] convert 执行面行为落地：4 冻结 case 形确定性判定，产物字节命中冻结 expected；已交付子集外构造 fail-loud 零静默。
- [x] module README/INV 更新（能力表登记新增解析/产出面与宿主排除项；落位裁决理由可溯源）。
- [x] `docs/logs/` 更新（实现一节）。

## Phase 3 — runner `cli:convert` adapter + 矩阵翻转

Targets: `nop-compat/runner/`（新 `driver_convert.mbt` + tests + registry 再生）、`nop-compat/runner/support-matrix.json`（矩阵翻转 + cli surface note）
Skill: nop-git

- [x] 新增：`driver_convert.mbt` adapter——`cli.convert` action 词汇解析（`input.entry`/`input.params.to`）、fileType 解析与注册表校验、委托 Phase 2 执行面、信封对照冻结 expected（`json_normalized_excluding` 复用）、`cli.convert` 拒绝面（未注册组合 exit 1 + errorMessage 形）；沿 `driver_xpl.mbt` 先例注册（suite.json 声明面 → INV-WI1-R1 合法路径），`registry_generated.mbt` 经既有再生链更新。
- [x] 新增：矩阵翻转——经 `flip_override` 机器派生对恰 4 条 `cli:convert#*` 落 caseOverride（NotRun→Pass 按 adapter 实测判定；cli surface 条目维持 not-run 口径仅更新 note 为 WI9 措辞：convert 可执行化 + db-migration 归 `nop-db-schema-compat` carrier 缺口）；矩阵守卫 `node nop-compat/tools/check-support-matrix.mjs` exit 0（intra-phase guard，frontmatter verify 清单外的显式路径守卫——沿 WI7 评审 P2-1 先例）；`xlang.evaluate`/`dsl:xt` 既有口径零改动。
- [x] 证明：runner 契约向量全绿（`cli:convert` 4 冻结 case 形内联镜像 + 拒绝形负例）；`moon-check`/`moon-check-all`/`moon-fmt` exit 0；runner 测试覆盖随 `moon-test-all` 与 `ci-report.sh` step4 双通道实跑并记 NOTE（沿 WI6/WI7 caveat 形）。

退出标准：

- [x] `cli:convert` 4 case 经 adapter 确定性判定，恰 4 条 caseOverride 翻转有 machine-derived 证据（`report-cli` 逐 case 判定，`digest-consistency` exit 0——镜像零改动实证）。
- [x] cli surface note 更新为 WI9 口径（convert 可执行化 + db-migration 缺口归属），与 owner doc 新 § 登记一致（one fact, one surface）。
- [x] `nop-compat/runner/README.md` 更新（adapter 面登记）。
- [x] `docs/logs/` 更新（矩阵翻转一节）。

## Phase 4 — `cli:convert` 证据固化 + 全树验证 + 独立复审收口

Targets: 契约测试向量（Phase 2/3 已落），`nop-compat/reports/latest.json`（由 `ci-report.sh` 再生，如矩阵变化则入库），本计划
Skill: none

- [x] 证明：`moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0，新基线计数实记）；`report-cli` 报告 `suiteVersion=1.1.0`/digest `65e812b8…` 一致（`E-REPORT-SUITE-VERSION` 守卫）；`digest-consistency` exit 0。
- [x] 证明：证据等级 `[V]/[S]/[U]` 逐条标注于契约测试注释与 owner doc 裁决表；channel-gap 事实（xlsx、quarkus 非 oracle、db-migration 173 case 归属）与「无 case 通道不宣称兼容」写入 owner doc § 与执行记录；`cli:convert 全量证据` 口径声明 = 冻结 4/4 case 全量可执行（ruling 3）。
- [x] 独立复审（冷启动子代理 dsl-wi9-closure-auditor，≠ 起草者/执行者）：复核 4 冻结 case 判定面（逐 sha256/text diff 字节命中）、矩阵翻转（恰 10 caseOverrides + note 口径）、owner doc 裁决表（锚点 ≥8 自证）、payload 不动点卫生（三跑复现、prose 零完整 hash）、GenReverseMappings 生成面诚实性（自解析推导无内嵌捷径）→ 复审回执（Draft Review Record iteration 2）。
- [x] Follow-up（晋升触发器：ISS-0054 获批使通道扩容，或 nop-parity-acceptance 落 convert 面扩容 case 载体，或 `nop-db-schema-compat` 承载的 db-migration 通道推进）：登记触发条件于 Deferred 段与 owner doc §；本计划内仅登记，不动 suite。
- [x] 证明：复审 pass（conditional pass，P1=Phase 1 勾选遗漏由协调者闭合）；`plan-check` exit 0；`node tools/check-plan-receipt-format.mjs` 0 malformed（210 plans）。

退出标准：

- [x] 全部门禁 key（frontmatter `verify` 全清单）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注（nop-serialization 零触碰 scoped 注记）。
- [x] `nop-compat/suite/` 只读镜像零字节改动（`digest-consistency` + git 状态实证，审计者复核）。
- [x] closure audit 由独立第三方（dsl-wi9-closure-auditor，合并复审+closure 授权）出具 accepted 回执；record-note 评估完成：结论=零新 bug note/lesson（GenReverseMappings 装载期执行发现为首次语义点、非重复模式，已锚 owner doc §8/D-13~D-14）——显式否定判定，随交付落主 checkout 日志。
- [x] `docs/logs/` 更新（验证收口一节，slug 后缀文件）。

## Execution

- Executor: dsl-wi9-executor
- 2026-12-30 执行首日裁决（cold-start executor，worktree `../worktrees/nop-moonbit-nop-dsl-compat` @ `2903573`）：
  - **(a) 落位裁决 = 候选 (a) 变体**：convert 执行面按 family 归属落两包——`modules/nop-record/src/convert`（record-mappings 双向：有序 XML 解析 + 作用域 YAML 解析 + lexeme-faithful YAML/XML 产出 + fileType 注册表 + 拒绝面 + 信封组装）与 `modules/nop-datav/src/dict`（dict.yaml → dict.xml face）。裁决依据：既有复用链实测均不成立——`nop-serialization/xml` `xnode_from_text` 属性为 `Map`（无序，字节钉不成立）且其 `xnode_to_text` 为单行通用 writer（无声明头/缩进/换行/空行 = 评审 minor-2 记录的「无 record-mappings lexeme-faithful writer」差距）；`nop-serialization/yaml` Y1 裁决显式拒绝 flow 集合（冻结 yaml 含 `schema: {⏎}`/`fields: [⏎]`）且 `Value` 出口不保键序；`nop-xdefs/parse` 为元模型 struct 面，非 record-mapping 模型面（WI3 XML 加载链可复用性 = 否）。候选 (b)（nop-serialization 扩 writer + nop-record 薄组合）否决理由：现有 XNode/Value 公共类型不保序，改造将波及 nop-xdefs/nop-metadata 既有消费者；lexeme-faithful 归属层次按 family 分域（record ↔ nop-record、dict ↔ nop-datav），统一序列化层下沉登记为 D-18 重开事件。README 能力表如实更新（两包新 README）。
  - **(b) 错误文本映射裁决（ruling 7/11，评审 minor-3 口径）**：取**字面 FQCN 行复现**优先案——MoonBit fileType 注册表拒绝面确定性产出 `java.lang.IllegalArgumentException: unsupported transformation from <from> to <to>`，对冻结 `error-unsupported-target-format` expected 逐字节命中；偏差表 D-17 显式声明该复现仅为外部可观察信封 parity（driver §c.1 CLI stderr/stdout 判据），非 Java 异常语义声明。无 declared-equivalent fallback 触发（字面复现确定性成立）。逐 case 映射表落 owner doc §8.3；成功形态恒 errorMessage null / errorCodes 空数组。

## Independence Record

- 计划作者：dsl-wi9-planner（冷启动起草）· 计划评审：待 dispatch · 执行者：待 dispatch · 复审：待 dispatch · 结项审计：待 dispatch（五方互异，回执以实际 dispatch 为准）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-9700-wi9-cli-external-channel-compat-plan-2-92c47ab3 to dsl-wi9-closure-auditor
- 2026-12-30：iteration 2，共识 pass #review-20261230-2026-12-30-9700-wi9-cli-external-channel-compat-plan-2-92c47ab3
  （Phase-4 独立复审 + closure 合并审计 dsl-wi9-closure-auditor——复验：§8 锚点 ≥8 自证全命中（KernelCliConvertCommand:50、StringHelper.fileType:2808、xlsx-loader drop warn:190、CollectXmlHandler 202/220、record-mapping.xdef !boolean=false ×10 等）；行为核心 4 冻结 case 逐 sha256/text diff 命中（41721c58/bd047866/6237e430）+ 往返恒等（case2 输入 ≡ case1 expected）；**GenReverseMappings 诚实性 PASS**（自解析前向 mapping 推导生成、无内嵌名/无 expected 捷径）；矩阵恰 10 caseOverrides + embed moonfmt 字节稳定 + report-cli 再生字节恒等；13 门禁 RAW 全符（2474/2413+4/2419/2477+2）；payload 三跑复现 8abd8893（P1=Phase 1 勾选遗漏经协调者重钉闭合至现值）；26 路径恰等、prose 零完整 hash；交付完整、Deferred 非阻塞复核通过。）
- dispatch review #review-20261230-2026-12-30-9700-wi9-cli-external-channel-compat-plan-1-e6a4b3d9 to dsl-wi9-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-9700-wi9-cli-external-channel-compat-plan-1-e6a4b3d9
  （冷启动独立评审：机械门禁 receipt PASS；deps 三项 [x] 复证；ruling 3 范围诚实性对 roadmap Baseline L54 逐字确认（cli:convert 4 / db-migration 173→sibling carrier，无 177 parity 承诺、无 WI6 语义吸收）；driver 契约 §c.1/fileType 解析/xlsx 不可达/quarkus 非 oracle 逐字核实；4 冻结 case 全读（bytes-exact 钉形逐项比对）；MoonBit 侧零可执行面 baseline 诚实（runner 无 convert adapter、yaml parse-only、nop-record host 声明、dict 仅投影）；WI3/WI7 交叉引用与 D-13 续编锚正确；ruling 7/11 errorMessage 字面复现判定为外部信封 parity 非伪造（guardrails 齐备 + honest fallback）；verify key 全部真实；4 phase 单结果面无拆分违规；3 Deferred 项均带重开事件。minor×3 已折叠：① moon-info 未覆盖 nop-datav（落地时补或 Verification scoped 注记）；② xml 通用 writer 已存在的事实表述（Phase 1 inventory 如实记录差距）；③ 错误映射行显式化「外部可观察 parity 非异常语义」。评审方按 guide 于接受时翻 status → active。）

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内；payload 完整 hash 只出现在 plan 回执行实时值，日志 prose 一律截断-8 或「plan 行实时值」措辞；本节起始为空，append-only。）
- payload 9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8 base=2903573c6efe9584d3a5496c6ea69d5ccd596ea9 paths=["docs/architecture/nop-compatibility-scope.md","docs/logs/2026/12-30-nop-dsl-compat.md","docs/plans/nop-dsl-compat/2026-12-30-9700-wi9-cli-external-channel-compat-plan.md","modules/nop-datav/src/dict/README.mbt.md","modules/nop-datav/src/dict/dict.mbt","modules/nop-datav/src/dict/dict_wbtest.mbt","modules/nop-datav/src/dict/moon.pkg","modules/nop-record/src/convert/README.mbt.md","modules/nop-record/src/convert/convert.mbt","modules/nop-record/src/convert/convert_wbtest.mbt","modules/nop-record/src/convert/emit.mbt","modules/nop-record/src/convert/moon.pkg","modules/nop-record/src/convert/oxml.mbt","modules/nop-record/src/convert/record_model.mbt","modules/nop-record/src/convert/xml_writer.mbt","modules/nop-record/src/convert/yaml_lexeme.mbt","moon.mod","nop-compat/reports/latest.json","nop-compat/runner/README.md","nop-compat/runner/driver_convert.mbt","nop-compat/runner/driver_convert_tests.mbt","nop-compat/runner/driver_xt_posture_tests.mbt","nop-compat/runner/moon.pkg","nop-compat/runner/registry_generated.mbt","nop-compat/runner/runner_tests.mbt","nop-compat/runner/support-matrix.json"]
- pass moon-check wi9-exec-g1 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass moon-check-all wi9-exec-g2 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass moon-fmt wi9-exec-g3 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass moon-test-all wi9-exec-g4 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass moon-test-record wi9-exec-g5 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass moon-test-serialization wi9-exec-g6 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass moon-test-datav wi9-exec-g7 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass moon-info wi9-exec-g8 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass digest-consistency wi9-exec-g9 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass report-cli wi9-exec-g10 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass age-docs wi9-exec-g11 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8
- pass plan-check wi9-exec-g12 exit=0 payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8

（RAW 尾行：`moon test --target all` — wasm `Total tests: 2474, passed: 2474, failed: 0` · wasm-gc `Total tests: 2417, passed: 2413, failed: 0, unsupported: 4` · js `Total tests: 2419, passed: 2419, failed: 0` · native `Total tests: 2479, passed: 2477, failed: 0, unsupported: 2`——对 WI8 收口基线 2461/2404/2406/2466 增量 +13/+13/+13/+13（convert face + dict face 契约向量 6 + runner cli:convert 向量 5 + posture/计数断言更新 2）；`check-test-counts.mjs 2474,2417,2419,2479` exit 0。成员级：nop-record / nop-datav 全绿（contract 向量随包实跑）、nop-serialization 全绿（本计划零触碰，scoped：gate 实跑以证未回退）。`moon info`（nop-record + nop-serialization + **nop-datav**——评审 minor-① 落地补覆盖）tracked `.mbti` 零 diff。`report-cli`：suiteVersion=1.1.0 / digest `65e812b8…` / summary pass=10 fail=0 not-run=222 error=0 / moonbit caseOverrides=10（6 既有 + 4 新 `cli:convert#*`）；`latest.json` 经 ci-report step6 同链再生入库；`validate-suite --report` + `check-support-matrix --report` exit 0。intra-phase guard：`check-support-matrix.mjs`（suite + matrix 显式路径）exit 0（232 case moonbit coverage complete）。runner 包四后端 187/187。payload 不动点双跑复现见下方 NOTE；日志 prose 零完整 payload hash（ruling 5 卫生）。）


## Closure

- dispatch audit #audit-20261230-2026-12-30-9700-wi9-cli-external-channel-compat-plan-1-3e7f5a21 to dsl-wi9-closure-auditor
- accepted #audit-20261230-2026-12-30-9700-wi9-cli-external-channel-compat-plan-1-3e7f5a21: final closure audit PASS by dsl-wi9-closure-auditor（独立子代理，冷启动，合并复审+closure 授权）——cli:convert 4/4 冻结 case MoonBit 端 bytes-exact 可执行（含 GenReverseMappings 装载期生成面确定性移植）；owner doc §8 四态表/D-13~D-18/§8.3 映射表锚点自证；矩阵恰 10 caseOverrides（2 WI6 + 4 WI7 + 4 WI9）、cli surface note WI9 口径、suite 镜像零触碰；13 门禁 RAW 全符；payload fixed point 审计者三跑复现（P1 勾选遗漏闭合后重钉现值）；record-note 显式否定（首次语义点非重复模式，锚 §8/D-13）。payload=9ba3830979fcbf9c9dc1eb7db83431a727a2c64e079df88955b8bc36903866c8 ownership=whole-files

## Deferred But Adjudicated

### xlsx 交换面（record-mappings.xlsx loader）

- 分类：`channel-gap`（driver `cli/convert.md` §a 冻结不可达口径：kernel-cli 未注册 `record-mappings.xlsx` loader；quarkus `nop-cli` convert 失败 exit code 不可靠不作 oracle）
- 未阻塞结项的原因：本通道 xlsx 形态无确定性外部 oracle；冻结口径如实登记，不落 case，不伪装成 DSL 语义失败。
- 需要后续计划：`no`（reopening event：ISS-0054 类人类批准使 kernel-cli 注册 xlsx loader 或 Nop 侧提供确定性失败形态后，经 parity carrier 另立计划）

### cli:db-migration 通道（173 case）

- 分类：`out-of-scope improvement`（sibling roadmap carrier）
- 未阻塞结项的原因：roadmap Cross-Cutting 明文归 `nop-db-schema-compat` WI3/WI13 承载；本计划仅在 owner doc 新 § 与 cli surface note 登记归属（one fact, one surface），不实现不翻转。
- 需要后续计划：`no`（由 carrier roadmap 自行承载；本仓 WI9 范围以 convert 通道为界）

### convert 面扩容 case（record-mapping 变换执行/更多 fileType 组合）

- 分类：`watch-only residual`
- 未阻塞结项的原因：冻结 suite v1.1.0 的 cli:convert 族恰 4 case，全量已交付；扩容需 Nop 侧套件流程（nop-parity-acceptance carrier）。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-parity-acceptance 落 convert 面扩容 case 载体或 ISS-0054 类批准解锁新 fileType 组合后另立计划）
