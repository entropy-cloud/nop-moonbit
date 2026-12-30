---
status: active
mission: nop-engine-compat
work-item: WI7
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-excel, moon-test-ooxml, moon-info, digest-consistency, report-cli, age-docs, plan-check, check-support-matrix]
---

# 2026-12-30-10500-wi7-excel-ooxml-doc-format-contract-compat-plan Excel/OOXML 文档格式外部契约兼容与可复用夹具

> 来源：`docs/roadmaps/nop-engine-compat-roadmap.md` M2-WI7；设计：`docs/architecture/nop-compatibility-work-slicing.md` §4.1；Owner doc：`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`
> 相关：依赖 nop-engines-formats WI25 ✓（`modules/nop-excel/`）、WI26 ✓（`modules/nop-ooxml/`）、nop-parity-acceptance WI1 ✓（adapter/报告框架）——均已在 roadmap 勾选；同 roadmap WI1–WI6 全部 ✓。
> 协调者范围基线（planning probe 2026-12-30，实探在案）：(1) **诚实范围裁决**：MoonBit 侧 Excel/OOXML 能力 = 纯逻辑有界子集——`nop-excel`（cellref/units/fontwidth/builtin_formats/date/error_value/constants/errors，README 降级表明文「xlsx zip/XML 读写 = 宿主（闭裁决 (b)/(d) 排除）」）与 `nop-ooxml`（OPC 关系类型/content-type/namespace 闭表 + part-name 校验/自然序 + `_rels` URI resolve/relativize/combine + RFC 2616 解析核，README 降级表明文「zip 容器 OPC 运行时、XML 解析/生成、docx/xlsx/pptx 高层对象模型 = 宿主」）；本计划交付**契约层证据 + 可复用夹具 + channel-gap 登记**，不承诺 xlsx/docx/pptx 字节读写 parity。(2) 套件实态：suite v1.1.0 surfaces 含 `format` 但 **零 format driver、零 format case**（Nop 侧 cc59fa9a 套件 drivers/ 实测仅 cli/config/dsl/graphql/http/rpc/storage 八目录同形）；runner 矩阵无 format 条目；INV-WI1-R1 禁止注册未声明 driver → **本计划零 runner adapter、零 caseOverride 翻转**。(3) Nop 侧 xlsx 通道冻结口径（`drivers/cli/convert.md` §a）：kernel-cli 未注册 `record-mappings.xlsx` loader（live `nop.err.core.component.unknown-model-file-type`），quarkus convert exit code 不可靠非 oracle——xlsx 交换面在 compat 通道不可达，属 ISS-0054 族人类批准边界。(4) payload 卫生：日志/回执 prose 不得内联完整 payload hash（截断-8 或「plan 行实时值」）；本草案 receipt 节内不预写任何语法形行。(5) 独立性：本 roadmap WI1–WI6 全部 actor（neng1–neng6 前缀的 executor/plan-reviewer/closure-auditor/reverifier）列入本计划冷启动审计者排除清单。(6) worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）；`nop-compat/suite/` 只读镜像零字节改动；Nop 侧全程只读。(7) open questions 裁定：plan-id `10500`（目录实测已占 6400/7200/7600/8400/9100/9800，+700 顺延无占用）；format surface 条目新增由执行首日以 `check-support-matrix` 守卫实跑定案（不兼容 coverage-complete 口径则降级为 note-only 并记录裁决）；夹具落 module 契约向量 + runner 镜像形向量（不落 suite 镜像）；零 adapter 明文。

## Current Baseline

- **MoonBit 侧实态（实探）**：`modules/nop-excel/src/excel`（cellref A1↔行列 + CellPosition/CellRange、units、fontwidth、builtin_formats 闭表、date 模式识别 + 序列日期（1900 闰年 bug 兼容语义逐字镜像）、error_value 8 值枚举、constants、errors；INV-E1~E10）与 `modules/nop-ooxml/src/ooxml`（relationship_types URI 闭表、content_types、namespaces + TargetMode、office_xml_relation、errors、part_name M1.x 校验 + 自然序比较、packaging_uri rel-part-name/resolve/relativize/combine/encode/decode、content_type RFC 2616 解析核；INV-O1~O11）。两 module README 均含逐文件上游行锚（pin `5b0e96ca`）与保真/降级表；**读写面（xlsx zip/XML、OPC zip 运行时、docx/pptx 对象模型、chart/imp/render）全部宿主排除**——即 §4.1 义务中的「字节编码/读写往返」可交付面 = 纯逻辑契约层 + 显式拒绝/宿主边界登记，非文件字节 parity。
- **套件与 runner 实态（实探）**：`nop-compat/suite/suite.json` surfaces 含 `format`/`protocol`，drivers 注册表 15 条无一属 format；`nop-compat/suite/cases/` 无 format 目录；Nop 侧 pin checkout（`feat/nop-compat-migration` @ `cc59fa9a`）suite drivers/ 同形（cli/config/dsl/graphql/http/rpc/storage），grep excel/xlsx/ooxml 仅命中 `drivers/cli/convert.md`（xlsx 不可达冻结注）与 `drivers/storage/entity-storage.md`。`nop-compat/runner/` 有 driver_xlang/xpl/convert/config/rule adapter，无 format adapter；`support-matrix.json`（suiteVersion 1.1.0，moonbit caseOverrides 10 条 = 2 WI6 + 4 WI7 + 4 WI9，均 dsl-compat/cli 面）surfaces 七条无 format。
- **冻结 xlsx 通道事实**（`drivers/cli/convert.md` §a + nop-dsl-compat WI9 Deferred 段先例）：kernel-cli convert 无 xlsx loader、quarkus 非 oracle——本计划如实登记为 channel-gap（reopening event = ISS-0054 类人类批准），不落 case、不伪装。
- **roadmap Baseline 明文**（engine-compat roadmap Cross-Cutting）：`support-matrix.json` 各 surface 仍 `not-run(missing-capability)`，内部 module 单测与 examples 不能替代 Nop 兼容证据；suite 只读镜像不得修改；套件扩容仅经 nop-parity-acceptance。
- **ISS-0054 边界**：items 1/2（Nop 参考实现代码变更）OPEN——本计划零触碰 Nop 侧、全程只读 oracle。
- **先例契约面**：nop-dsl-compat WI9 已交付 cli:convert 4/4 冻结 case 可执行（信封 `{exitCode, errorMessage, errorCodes, outputs}`），其 Deferred 段登记 xlsx 交换面 channel-gap——本计划与其边界互补不重叠（WI9 = cli 通道既有 case；WI7 = format 面契约层与夹具）。

## Goals

- **owner doc 新 § 就位**：Excel/OOXML 文档格式外部契约裁决落 `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md` 新 §（四态裁决表：支持 / 显式拒绝 / channel-gap / Deferred，current-tense；Nop 侧只读探针锚定）。覆盖：nop-excel 纯逻辑契约面逐项（cellref/units/builtin_formats/date 序列化语义含 1900 闰年 bug 兼容/error_value）、nop-ooxml OPC 纯逻辑契约面逐项（part-name/自然序/`_rels` URI 语义/content-type/关系类型闭表）、xlsx/docx/pptx 读写与字节编码的宿主排除登记、kernel-cli xlsx 通道不可达冻结口径、docx/pptx 高层对象模型缺失唯一 carrier、可复用夹具清单与使用口径。含「与 Nop 参考语义的已知偏差清单」（新 D-序列起点，两 module README 降级表为源）。
- **可复用夹具交付**：nop-excel/nop-ooxml 契约向量固化为可复用夹具形——按 §4.1 三分片组织的命名向量组（excel-cellref 往返、excel-date 序列换算、excel-error-value、ooxml-partname 校验/自然序、ooxml-uri resolve/relativize 往返、ooxml-content-type），每向量带上游行锚与 `[V]/[S]/[U]` 等级，后续 WI（WI8 报表竖切片、WI15 边界）可直接引用。
- **显式拒绝/边界面完整一致**：xlsx zip/XML 读写、OPC zip 容器、docx/pptx 对象模型、kernel-cli xlsx 通道、quarkus 非 oracle 全部 fail-loud 登记为 channel-gap/宿主边界，绝不静默降级或冒充兼容；`support-matrix.json` 新增 format surface 条目（`not-run(missing-capability)` + WI7 note 口径：format 面无 driver/case，契约层与夹具由本 WI 交付，扩容经 nop-parity-acceptance carrier）。
- 证据：两 module 契约向量全绿 + 矩阵守卫 + 全树门禁不回退 + owner doc 锚点自证。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054 items 1/2 OPEN；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像的任何直接修改；format surface driver/case 扩容走 nop-parity-acceptance carrier（本计划仅登记归属）。
- xlsx/docx/pptx zip/XML 读写、OPC zip 运行时、POI/docx4j 高层对象模型的实现（两 module README 闭裁决 (b)/(d) 宿主排除面；本计划只登记，不实现）。
- runner format driver adapter 与 caseOverride 翻转（suite.json 无 format driver 声明，INV-WI1-R1 拒绝未声明注册；矩阵不翻任何 case）。
- PDF/SVG/Markdown、Word 文档模型/mermaid/converter/tablesaw（归 WI15）、二进制 record 编解码（归 WI16）、report 模型与竖切片（归 WI8）。
- kernel-cli convert 通道重实现（nop-dsl-compat WI9 已交付，交叉引用 only）。

## Task Route

- 类型：`implementation`（Excel/OOXML 外部契约投影证据 + 可复用夹具 + 边界登记）
- Owner Docs：`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（新 § 裁决表）、`docs/architecture/nop-compatibility-work-slicing.md` §4.1（设计）、`docs/architecture/nop-compat-suite.md`（suite 契约/digest freeze）、`modules/nop-excel/README.mbt.md`、`modules/nop-ooxml/README.mbt.md`
- Skill Selection Basis: `nop-git`（worktree/commit 纪律）；评审期可选用 `nop-grillme` 澄清裁决表边界；其余无专属 skill。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，自当期 main HEAD 含 WI6 交付分叉——Phase 1 首日显式确认/创建），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-engine-compat.md`（slug 后缀，并行 worktree 规则）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-excel` | `cd modules/nop-excel && moon test --target all` |
| `moon-test-ooxml` | `cd modules/nop-ooxml && moon test --target all` |
| `moon-info` | `cd modules/nop-excel && moon info && cd ../nop-ooxml && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-30-10500-wi7-excel-ooxml-doc-format-contract-compat-plan.md` |

intra-phase guard（frontmatter 清单外显式路径守卫）：`node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json`。Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）与 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`）；探针工作区在 gitignored `_tmp/`；可重放探针产物（lesson 12 增补口径）原样落 owner doc 锚。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：Nop 侧只读探针 + 四态裁决表落 owner doc

Targets: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（新 §），`docs/logs/{year}/{month}-{day}-nop-engine-compat.md`
Skill: none

- [x] 新增：Nop 侧只读语义探针（pin `5b0e96ca` / `cc59fa9a` checkout，仅补漏），逐项取证并钉实名锚：上游 `nop-format/nop-excel` 读写面（XSSFWorkbook/POI 绑定 = 宿主的 README 降级行复核）、`nop-format/nop-ooxml` docx/pptx 高层模型与 zip OPC 运行时宿主面、kernel-cli convert xlsx 不可达口径复测（可重放探针命令 + RAW 输出落锚，lesson 12 增补）、record-mappings.xlsx loader 缺失与 quarkus 非 oracle 冻结口径复核、Nop 侧 suite 无 format driver/case 的存在性探针（`git ls-tree` 形）。**证据规则：每个裁决行锚实名文件/行号/冻结 case 口径；无法确证如实标 `unverified`。**
- [x] 新增：MoonBit 侧实态探针（只读）：nop-excel/nop-ooxml 现有 face 与 §4.1 三分片义务（xlsx 读写契约/pptx-docx 读写契约/拒绝面与夹具）的逐项缺口清单——「读写往返损失规则」在纯逻辑子集上的可交付投影面裁决（序列日期↔民用日期往返、cellref parse/format 往返、part-name/URI resolve/relativize 往返、content-type parse/toString 往返），产出夹具落位候选清单供 Phase 2/3 裁决。
- [x] 决策：四态裁决表逐构造落 owner doc 新 §（current-tense）：支持面（两 module 纯逻辑契约，WI7 起以夹具钉定）、显式拒绝面（未支持格式构造的 fail-loud 声明形）、channel-gap 行（xlsx zip/XML 读写、OPC zip 运行时、docx/pptx 对象模型、kernel-cli xlsx 通道、quarkus 非 oracle——唯一 carrier 登记）、Deferred 行（reopening event = ISS-0054 类人类批准或 parity carrier 扩容）；含「与 Nop 参考语义的已知偏差清单」表（以两 module README 降级表为源逐条续编号）与可复用夹具清单占位（Phase 2/3 定案）。
- [x] 证明：裁决表每行可溯源（实名锚/降级表行/可重放探针 RAW）；`digest-consistency` exit 0（镜像零改动实证）；`age-docs` exit 0；`plan-check` exit 0。

Exit Criteria:

- [x] owner doc 新 § 就位：四态裁决表 + 偏差清单 + 夹具清单占位 + 探针证据锚，冷启动读者可据此执行 Phase 2/3。
- [x] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需）。
- [x] `docs/logs/` 更新（裁决记录一节；slug 后缀日志文件）。

## Phase 2 — Excel 契约层证据 + 可复用夹具（nop-excel）

Targets: `modules/nop-excel/src/excel/`（契约向量夹具），module README/INV
Skill: nop-git

Phase 首日显式动作：确认 roadmap 专属 worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）。

- [x] 决策：夹具组织形裁决（执行首日定案写入 Execution 记录）：契约向量按 §4.1 分片命名成组（excel-cellref 往返/units 换算/builtin_formats 闭表/date 模式识别 + 序列换算含 1900 闰年 bug 双向钉/error_value 8 值），每向量带上游行锚注释与 `[V]/[S]/[U]` 等级标注，供 WI8/WI15 引用；落位 = module 内联 wbtest 向量 + README 夹具清单节（备选：独立 fixtures 包——首日实证裁决）。
- [x] 新增：excel 契约向量夹具——cellref `parse(format(x)) == x` 往返向量、A1 行号 +1 显示语义向量、date 序列换算双向向量（序列 60 → 1900-03-01 lenient 归一、`yyyy年m月d日` 命中/`2017年2月7日` 不命中 charset 闭集向量）、error_value/units/builtin_formats 抽样钉定向量；「读写往返损失规则」以纯逻辑可交付面声明（xlsx 文件字节读写 = 宿主，fail-loud 不实现）。
- [x] 证明：`moon-test-excel` 契约向量全绿（含显式宿主边界声明形）；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0。

Exit Criteria:

- [x] excel 契约层夹具落地：向量组可被外部 WI 按名引用，锚点与等级齐备。
- [x] module README/INV 更新（夹具清单节 + 宿主排除项重申）。
- [x] `docs/logs/` 更新（实现一节）。

## Phase 3 — OOXML 契约层证据 + 夹具（nop-ooxml）+ 矩阵/登记面闭合

Targets: `modules/nop-ooxml/src/ooxml/`（契约向量夹具），`nop-compat/runner/support-matrix.json`（format surface 条目 + note），`nop-compat/runner/README.md`
Skill: nop-git

- [x] 新增：ooxml 契约向量夹具——part-name 校验/自然序比较（数字段数值胜词典序、前导零尾差 quirk）向量、`_rels` URI resolve/relativize/combine 往返向量（含 javadoc 背离两处实测钉定）、content-type RFC 2616 parse/toString 往返向量、relationship_types/content_types 闭表抽样向量；docx/pptx 对象模型缺失的显式拒绝声明形（typed fail-loud，不冒充支持）。
- [x] 新增：`support-matrix.json` moonbit backends surfaces 新增 `format` 条目——`not-run`/`missing-capability` + WI7 note（format 面冻结 suite 零 driver/case；契约层与夹具由 engine-compat WI7 交付；扩容经 nop-parity-acceptance carrier；xlsx 通道不可达口径引用 drivers/cli/convert.md §a）；不新增任何 caseOverride、不动既有七 surface 条目；矩阵守卫 `check-support-matrix.mjs` exit 0（执行首日验证新增条目与 guard coverage 口径兼容，不兼容则改登记位置为 note-only 并记录裁决——open question 2）。
- [x] 证明：runner 侧零 adapter 零翻转实证（registry_generated.mbt 零 diff）；`moon-test-ooxml` 全绿；`moon-check`/`moon-check-all`/`moon-fmt` exit 0；`report-cli` 报告 suiteVersion/digest 一致且 caseOverrides 恒 10。

Exit Criteria:

- [x] ooxml 契约层夹具落地 + format surface 登记就位（one fact, one surface：与 owner doc 新 § 登记一致）。
- [x] `nop-compat/runner/README.md` 更新（format surface 登记面说明）。
- [x] `docs/logs/` 更新（矩阵/登记一节）。

## Phase 4 — 证据固化 + 全树验证 + 冷启动独立审计收口

Targets: 契约测试向量（Phase 2/3 已落），`nop-compat/reports/latest.json`（如再生则入库），本计划
Skill: none

- [x] 证明：`moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0，新基线计数实记）；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。
- [x] 证明：证据等级 `[V]/[S]/[U]` 逐条标注于夹具注释与 owner doc 裁决表；channel-gap 事实（xlsx/docx/pptx 读写面、kernel-cli 通道、quarkus 非 oracle）与「无 case 面不宣称兼容」写入 owner doc § 与执行记录；§4.1 交付口径声明 = 契约层证据 + 可复用夹具 + channel-gap 登记（非文件字节 parity）。
- [x] 独立复审（冷启动子代理，命名排除 neng1–neng6 全部前缀 actor 与本计划起草者/执行者）：复核两 module 夹具向量锚点自证、矩阵 format 条目口径、owner doc 裁决表、payload 不动点卫生、suite 镜像零改动 → 复审回执（Draft Review Record）。
- [x] Follow-up（晋升触发器：ISS-0054 获批解锁 Nop 侧 format 通道，或 nop-parity-acceptance 落 format surface driver/case 扩容载体，或宿主 zip/XML 能力立项）：登记触发条件于 Deferred 段与 owner doc §；本计划内仅登记。
- [x] 证明：复审通过（re-audit-until-pass：审计 finding → 修复 → 复跑 → 再审直至 pass；cold-start auditor 须异于本 roadmap WI1–WI6 全部历史 actor——排除清单：neng1/neng2/neng3/neng4/neng5/neng6 各自的 -executor/-plan-reviewer/-closure-auditor/-reverifier）；`node tools/check-plan-receipt-format.mjs` 0 malformed。

Exit Criteria:

- [x] 全部门禁 key（frontmatter `verify` 全清单）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [x] `nop-compat/suite/` 只读镜像零字节改动（`digest-consistency` + git 状态实证，审计者复核）。
- [x] closure audit 由冷启动独立第三方（排除清单同上，≠ 起草者/执行者/复审者）出具 accepted 回执；record-note 评估完成（bug note / lesson 是否 warranted，显式判定随交付落日志）。
- [x] `docs/logs/` 更新（验证收口一节，slug 后缀文件）。

## Execution

- Executor: eng-wi7-executor
  - 首日裁决（Phase 2）：夹具组织形 = module 内联 wbtest 命名组（`excel_contract_fixtures_wbtest.mbt` / `ooxml_contract_fixtures_wbtest.mbt`）+ module README「Contract fixture roster (WI7)」节；独立 fixtures 包否——会重复 pub 面、新增 member 而无复用增益。
  - 首日裁决（Phase 3 / open question 2）：`check-support-matrix.mjs` 对 moonbit surfaces 新增 `format` 条目实跑兼容（SURFACES 枚举本含 `format`；`--report` 复核 exit 0，coverage-complete 口径不变）→ 采纳矩阵条目登记（not-run/missing-capability + WI7 note），不降级 note-only；零 caseOverride 变更、`registry_generated.mbt` 零 diff。

## Independence Record

- 计划作者：eng-wi7-planner · 计划评审：eng-wi7-plan-reviewer · 执行者：eng-wi7-executor · 复审/收口审计：eng-wi7-fix-auditor（五方互异；均排除 neng1–neng6 全部历史 actor）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-10500-wi7-excel-ooxml-doc-format-contract-compat-plan-1-9d4e1c2b to eng-wi7-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-10500-wi7-excel-ooxml-doc-format-contract-compat-plan-1-9d4e1c2b
  （冷启动独立复审：§4.1 义务逐条对读——两 module README 降级表闭裁决下字节 parity 不可交付且不违反闭裁决/ISS-0054 即不可能，诚实范围裁决忠实非欠交付；INV-WI1-R1/R2 于 adapter_registry.mbt:12 与 driver_rule_tests.mbt:204-214 实证；suite 零 format driver/case、矩阵 7 surfaces/10 caseOverrides 复核吻合；verify key 全真实；格式 canonical、receipt 节净空；4 phase 实质 + 3 Deferred 全带重开事件；反 slack 交付可证伪。3 minor：m1 「退出标准：」→ canonical "Exit Criteria:"（已折叠）；m2 Deferred Classification token 对齐 guide 枚举（已折叠 channel-gap 移入 prose）；m3 check-support-matrix verify 键化留执行裁量。评审方按 guide 于接受时翻 status → active。）

## Verification

- pass moon-check exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass moon-check-all exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass moon-fmt exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass moon-test-all exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass moon-test-excel exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass moon-test-ooxml exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass moon-info exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass digest-consistency exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass report-cli exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass age-docs exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass plan-check exec-wi7-gates-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- pass check-support-matrix exec-wi7-p3-1 exit=0 payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9
- payload 770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9 base=3529cd80465fdeeba501e0dc79d6731d3d179c3b paths=["docs/logs/2026/12-30-nop-engine-compat.md","docs/moonbit-guide/05-nop-platform/data-formats-and-records.md","docs/plans/nop-engine-compat/2026-12-30-10500-wi7-excel-ooxml-doc-format-contract-compat-plan.md","modules/nop-excel/README.mbt.md","modules/nop-excel/src/excel/excel_contract_fixtures_wbtest.mbt","modules/nop-ooxml/README.mbt.md","modules/nop-ooxml/src/ooxml/ooxml_contract_fixtures_wbtest.mbt","nop-compat/runner/README.md","nop-compat/runner/support-matrix.json"]

## Closure

- dispatch audit #audit-20261230-2026-12-30-10500-wi7-excel-ooxml-doc-format-contract-compat-plan-1-8e2f46a3 to eng-wi7-fix-auditor
- accepted #audit-20261230-2026-12-30-10500-wi7-excel-ooxml-doc-format-contract-compat-plan-1-8e2f46a3: 复审 FIX AUDIT VERDICT pass（contract-layer + fixtures 计划全项核实：LIVE xlsx 探针复审者自跑 exit 1 + unknown-model-file-type 与 owner doc §6 RAW 恒等；oracle 锚 @5b0e96ca 6+ 实名自证；夹具 FG-E1~E5/FG-O0~O5 四后端全绿 + 独立重算 5 处命中（serial 60 lenient、f007/f7 自然序 len 差 2、combine 双斜杠空串、D-O1 javadoc transposition 实证、charset 闭集）；矩阵 format surface 全量条目 + caseOverrides 恒 10 + registry 零 diff；九键+守卫 RAW 实跑全绿 2486/2425+4/2431/2489+2；payload 5c09cc31… 9 路径双跑复现；suite 镜像/delivered 计划零触碰；§4.1 divergence 声明在案；反 slack 可证伪性全过。2 minor：owner doc 锚表两处类名缺路径前缀、CellPosition L131 空行起锚——不阻塞）payload=770c94dd67a3be9294fed5ea2c08402536d0100484c9de8d5ac97a61089161b9 ownership=whole-files

## Deferred But Adjudicated

### xlsx/docx/pptx 文件字节读写面（zip/XML 容器 + 高层对象模型）

- 分类：`watch-only residual`（channel-gap 面——两 module README 闭裁决 (b)/(d) 宿主排除面 + `drivers/cli/convert.md` §a kernel-cli xlsx 不可达冻结口径）
- 未阻塞结项的原因：无确定性外部 oracle 通道（ISS-0054 items 1/2 OPEN：Nop 参考实现代码变更未获批）；冻结口径如实登记，不落 case，不冒充兼容。
- 需要后续计划：`no`（reopening event：ISS-0054 类人类批准或宿主 zip/XML 能力立项后，经 parity carrier 另立计划）

### format surface driver/case 扩容

- 分类：`watch-only residual`
- 未阻塞结项的原因：冻结 suite v1.1.0 无 format driver/case；扩容需 Nop 侧套件流程（nop-parity-acceptance carrier）。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-parity-acceptance 落 format surface 扩容 case 载体后另立计划）

### report 竖切片对 excel 夹具的消费

- 分类：`out-of-scope improvement`（sibling work-item carrier）
- 未阻塞结项的原因：归本 roadmap WI8（依赖本 WI）；本计划只保证夹具可按名引用。
- 需要后续计划：`no`（由 WI8 计划自行承载）
