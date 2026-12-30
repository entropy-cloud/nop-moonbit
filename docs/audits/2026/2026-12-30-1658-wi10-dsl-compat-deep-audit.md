# WI10 深度审核报告 — nop-dsl-compat（冷启动独立，六维全量复核）

- 日期：2026-12-30
- 审计者：dsl-wi10-deep-auditor（冷启动独立子代理；排除清单实证——WI1–WI5 五方 ndsl1/ndsl2/ndsl3/ndsl4/ndsl5-{plan-reviewer,executor,reverifier,closure-auditor} + ndsl1-plan-reviewer，WI6–WI9 各 dsl-wi6/7/8/9-{planner,plan-reviewer,executor,reverifier,closure-auditor}，逐计划 `## Independence Record`/`## Execution`/`## Closure`/accepted 行提取；本审身份与全部列名零匹配，亦非本计划 executor/coordinator）
- HEAD：`44e6769`（44e67694e007f0454b7963ae17ff3970c6fc074b，报告 prose 只用截断-8）
- 工具链：moon 0.1.20261207 (454d7df 2026-12-07)、moonc v1.0.0-rc2+ca74ebe6d (2026-12-04)；`NOP_PG_LIVE_TESTS` 未设；oracle 只读 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration` @ `cc59fa9a`（实测 HEAD 逐位一致）
- 范围：WI1–WI9 全交付面——六 driver faces（dsl:xdef/xdsl/xmeta/xlang/xpl/xt + cli:convert）、runner adapters（driver_xlang/driver_xpl/driver_convert/driver_xt_posture）、两份 owner 裁决表（nop-compatibility-scope.md §8、xlang-xpl-xpath.md §10/§11/§12）、support-matrix 姿态、诚实性纪律
- Dedup 基线：docs/issues/ ISS-0044（计数转写族）、ISS-0045/0050/0052/0053/0054、docs/lessons/09、WI27/WI29 finding 族、九份计划 receipt 节内全部 round-1/round-2 findings（逐份读取：WI1 例数拆分笔误、WI2/3/4/5 漂移归因链、WI6 日志截断 token minor、WI7 latest.json 误覆盖自披露、WI8 P1 fixed-point 闭合、WI9 Phase-1 勾选遗漏闭合——均已在案闭合，无开放项与本审 findings 重叠）

## Verdict

**pass**（P0 = 0，P1 = 0；P2 1 + P3 1，carrier 均 → WI11）。九键门禁冷启动独立实跑逐位合 WI9 收口 RAW 基线；10 冻结 case 钉值逐字节复核命中（含 2 处 sha256 独立重算）；六 face 拒绝面探针全数与裁决表一致、零静默降级；后端四 backend 逐位；channel-gap 登记无一伪装；裁决表抽 12 锚全数在 oracle 实名命中。唯一实质发现 = validate 通道 fileType 解析规则与上游两段 dot 语义分歧（F-1，P2）。

---

## Findings

### F-1（P2）`dsl:xdef` validate 通道 `model_file_type` 单 dot 解析 ≠ 上游 `StringHelper.fileType` 两段 dot 语义——多段模型名的拒绝面类型计算分歧

- **Anchor**：`modules/nop-xdefs/src/check/validate_channel.mbt` `pub fn model_file_type`（「最后一个 '.' 后的段」实现 + 「上游 StringHelper.fileType 面」注释）；对照 `modules/nop-record/src/convert/convert.mbt` `pub fn convert_file_type`（正确两段 dot 实现）。
- **Evidence**：oracle `StringHelper.java`（`nop-kernel/nop-commons/src/main/java/io/nop/commons/util/StringHelper.java:2808-2811`）javadoc 逐字「它在 fileName 中查找**最后两个 dot**…例如 a.orm.xml 对应 fileType=**orm.xml**」；`KernelCliValidateCommand.java:41` 实调 `StringHelper.fileType(path)`。MoonBit `model_file_type` 只取最后一个 dot 后段：`model_file_type("a.orm.xml")` = `"xml"` ≠ 上游 `"orm.xml"`；本审探针实测（scratch 副本 /tmp/wi10-probe，零落地）：对 `a.orm.xml` 型路径该 face 永远无法产出 `orm.xml` 类型——而 ISS-0054 项 1 冻结 oracle 证据恰为「最小 `orm.xml` → `[FAIL]` + `unknown-model-file-type`（**fileType=orm.xml**）」，即本 face 的结构化拒绝结果（`UnknownModelFileType(file, file_type)` 第二元）对多段名携带与 oracle 不一致的 fileType 值，且按「注 last-dot 规则注释自称上游投影」形成 doc-vs-code 误归属。同仓 `convert_file_type`（WI9 face）已正确实现两段 dot（pos3 次末 dot 逻辑，实测探针通过）——两 face 规则分裂并存。冻结 case 与既有测试全为单后缀名（`.xdef`/`.xmeta`/`.xwf`/`.xbiz`），故现交付 case 面零漂移、门禁全绿。
- **Severity**：P2 —— 已交付兼容 face 内对 Nop 常见多段模型类型（orm.xml、mapper.xml、record-mappings.xml 等平台常态命名）的确定性类型误算 + 源注释对上游规则的错误归属声明；非行为级缺陷（现冻结面不触发），但属「face 内部一致性/保真」缺口，留待扩面时将复现。
- **Why-new**：dedup 全对照——ISS-0044 为计数转写族（不同面）；ISS-0045 为 pin 卫生；ISS-0050/52/53 与 fileType 无关；ISS-0054 是通道扩容人审载体（本条不改其登记，仅为其 orm.xml 证据在 MoonBit 侧可复现性提供修正输入）；WI27/WI29 族为计数/payload 恒等；九计划 receipt 内 findings 无一触及 fileType 解析语义。本审六维③/⑥复核首次覆盖该函数实现 vs oracle javadoc。
- **Carrier**：WI11（收敛 `model_file_type` 至两段 dot 语义或显式改注记声明单段子集裁决 + 对齐 ISS-0054 登记口径；修复时与 `convert_file_type` 语义统一评估）。
- Disposition: → WI11

### F-2（P3）WI9 收口回执 `StringHelper.fileType:2808` 锚行漂移——oracle 实测声明行 :2811

- **Anchor**：`docs/plans/nop-dsl-compat/2026-12-30-9700-wi9-cli-external-channel-compat-plan.md` `## Closure` accepted 行（「StringHelper.fileType:2808」）；oracle @ `cc59fa9a` `StringHelper.java` 实测 `public static String fileType` 声明在 **:2811**（:2808 为空行）。owner doc §8.3（nop-compatibility-scope.md:150）正确地只引文件路径未引行号，权威面无漂移。
- **Evidence**：本审 oracle 直读 grep/sed 实测行号 2811；WI9 回执 prose 记 2808。3 行偏差属 lesson 09 转写卫生族在手写锚上的复发（非计数、非 payload）。
- **Severity**：P3 —— 回执 prose 锚行漂移，权威 owner doc 未漂移，非正确性。
- **Why-new**：lesson 09 族既有实例均为计数/payload 面；锚行漂移在 WI1–WI9 receipt 内首次发现（WI9 同行其余锚 KernelCliConvertCommand:50、RegisterModelDiscovery warn:190、CoreErrors.java:382、XLangErrors 各码行本审逐一实测全命中）。
- **Carrier**：WI11（回执 prose 属冻结记录不改写，在 WI11 修复日志/记录中注明锚行现值即可，不回写已冻结 receipt）。
- Disposition: → WI11

---

## 复核证据（全量）

### 1. 门禁独立实跑（HEAD 44e6769，主 checkout 只读，前后 `git status` 零变化）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` | exit 0（15 tasks） |
| `moon check --deny-warn --target all` | exit 0（111 tasks） |
| `moon fmt --check` | exit 0 |
| `moon test --target all` | exit 0；RAW 尾行：wasm `Total tests: 2474, passed: 2474, failed: 0` · wasm-gc `Total tests: 2417, passed: 2413, failed: 0, unsupported: 4` · js `Total tests: 2419, passed: 2419, failed: 0` · native `Total tests: 2479, passed: 2477, failed: 0, unsupported: 2` —— 与 WI9 收口基线逐位一致 |
| `node tools/check-test-counts.mjs 2474,2417,2419,2479` | exit 0，四行逐位复现 |
| `digest-consistency` | exit 0（all digest/pin/branch references consistent——镜像零改动） |
| `report-cli` 再生 | exit 0；再生 `latest.json` 与 tracked 记录 **diff 为空（字节恒等）**，truncated sha 前 8 `4be784cd`，零 checkout 恢复需求 |
| `check-support-matrix`（三实参形） | exit 0（232 case，moonbit coverage complete） |
| age-docs 三检 | references / timeliness / garbled --blocking 全 exit 0 |
| `plan-status --check`（本计划） | exit 0 |
| 成员级抽验 | nop-compat/runner js 187/187（合 WI9 声明）；nop-xdefs/src/check 33、src/xmeta 9（合 WI5「xmeta 9 向量」）、nop-record/src/convert 6、nop-datav/src/dict 2 全绿 |

九份计划 `## Verification` pass 行抽验：WI1（10 pass 行在案）、WI6（11 行）、WI8（11 行）抽读与门禁实态一致；WI9 RAW 四计数与本审实跑逐位合。

### 2. 冻结面字节级复核（⑤维）

- caseOverrides **恰 10 条**（`support-matrix.json` backends.moonbit.caseOverrides 实测 len=10：2 xlang + 4 xpl + 4 cli:convert），全部 `status: pass` 且每条 note 携带机器派生 adapter 判定证据（WI6/WI7/WI9 落位口径 + ISS-0054 gate 注记）。
- 10 可执行 case 钉值逐字节 diff：driver 测试内嵌钉 vs `suite/cases/*/expected/*` 全命中——`709c9c22`/`99585c11`（render-text-loop）、`527419cf`/`a81d3907`（render-xml-interp）、`41721c58`/`bd047866`（record-mapping 双向）、`6237e430`（dict-yaml-to-xml）、error 信封字面（unsupported-target-format 全 envelope 逐字）；xlang 2 case frozen envelope（`{exitCode:1, files:[FAIL], summary:"1 of 1 file(s) failed."}`）与 expected 文件恒等。本审另独立重算 2 处 payload sha256（`a1a2`→`709c9c22`、xml prolog 输出→`527419cf`）命中。

### 3. 显式拒绝面探针（②维，六 face 各一「Nop 可接受但本仓不支持」构造，scratch 副本实跑）

| face | 探针 | 实测拒绝形态 | 与裁决表 |
| --- | --- | --- | --- |
| dsl:xlang | `xlang.evaluate` action | `supports`=false + dispatch typed Err（零执行零降级） | §10.3/ISS-0054 gate ✓ |
| dsl:xpl | `c:script`（Nop 合法标签，本仓 gen 通道未实现） | exit 1 + `nop.err.xlang.xpl.not-allow-unknown-tag` + 0 产物（D-6a 类型化，非静默拷贝） | §11 D-6a ✓ |
| dsl:xt | 契约已声明、driver 缺位 | registry slot `None` typed 缺席 + 4 冻结 case `not-run(missing-capability)` 无 override 翻转 | §12.2/xt.md §d ✓ |
| dsl:xdef | `.xbiz`（上游已注册类型）入未注册集 | `[FAIL]` + `nop.err.core.component.unknown-model-file-type`（CoreErrors.java:382 逐字面）+ 混合 `[OK]`/`[FAIL]` summary 形 | xdef.md §b ✓（类型计算分歧另记 F-1） |
| dsl:xmeta | `xmeta` 词未注册预拒 | 同 unknown-model-file-type 形 + `model_file_type("m/NopDemo.xmeta")="xmeta"` | WI5 预拒口径 ✓ |
| cli:convert | `xdef → out.json`（上游有 xdef loader） | exit 1 + 字面 `java.lang.IllegalArgumentException: unsupported transformation from xdef to json` + 0 产物 | §8.3/D-17 ✓ |

探针套件 191/191（runner）+ 35/35（check）全绿——含全部既有向量无回归。

### 4. 边界不泄漏（③维）

- runner 断言面 grep 内部 AST/类 API（`Expr::`/`XNode`/`GTemplate`/`EBadCallTarget`/`PUnsupportedTag`/`@parse.`/`@ast.`）：**零命中**——断言全部走外部信封（exitCode/errorCodes/outputs/summary + `json_normalized_excluding` 复用，零比较器重实现）。
- sibling 分工：db-migration(173)/gen-migration → `nop-db-schema-compat` WI3/WI13、record 交换语义 → `nop-engine-compat` WI6、模型族全量 → `nop-model-compat`——roadmap L54/L75 与 matrix notes 三面同口径，零越界认领。

### 5. 后端矩阵（④维）

四 backend（wasm/wasm-gc/js/native）全绿且 RAW 计数逐位合 WI9 基线（见 §1）；unsupported 4/2 分布与基线一致。

### 6. 诚实性纪律（⑥维）

- channel-gap 五项登记全在且不伪装：xlang evaluate（ISS-0054 gate，matrix dsl note + 探针实证结构性拒绝）、XT/XPath 无独立通道（§12.7 间接 pinning 裁决 + posture 向量）、XLib impl（§11 channel-gap 行 + 「无 case 通道不宣称兼容」）、xlsx convert（§8 :155 行；oracle `RegisterModelDiscovery.java:190` warn 锚实名字面命中）、`.xrun` 观测不可达（gen 通道仅 reject/丢弃面入 case）。
- `[V]/[S]/[U]` 抽验：driver 文件内 `[V]` 标注全部经本审字节级独立复算成立；`[S]` 锚 12 处 oracle 实名命中：KernelCliConvertCommand.java:50、StringHelper.java:2811（WI9 回执 :2808 漂移 → F-2）、CoreErrors.java:382、XLangErrors.java:431/473/698（not-allow-output / not-allow-unknown-tag / scope-var-is-undefined 三码逐字面）、xpl.register-model.xml:7（`xrun`→`NoneXplModelLoader`）、xmeta.register-model.xml:5（`fileType="xmeta" schemaPath="/nop/schema/xmeta.xdef"` 逐字）、record-mapping-gen.xlib 与 dict.register-model.xml 在案、RegisterModelDiscovery.java:190。
- payload 卫生：本报告 prose 零完整 64-hex（全截断-8）；主 checkout 全程零写入。

## 结论

WI1–WI9 交付在门禁、冻结钉值、拒绝面、边界、后端矩阵、诚实性六维上成立；F-1（fileType 两段 dot 分歧，P2）与 F-2（锚行漂移，P3）均非阻塞，carrier 单指针 → WI11。报告冻结。
