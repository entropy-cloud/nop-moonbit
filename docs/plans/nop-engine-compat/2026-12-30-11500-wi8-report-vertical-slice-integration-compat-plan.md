---
status: active
mission: nop-engine-compat
work-item: WI8
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-report, moon-test-record, moon-test-record-codec, moon-test-rule, moon-info, digest-consistency, report-cli, age-docs, plan-check, check-support-matrix]
---

# 2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan 报表模型与引擎-格式集成竖切片兼容

> 来源：`docs/roadmaps/nop-engine-compat-roadmap.md` M2-WI8；Owner doc：`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`；依赖切片设计：`docs/architecture/nop-compatibility-work-slicing.md` §4（WI7/WI15/WI16 契约口径，本 WI 为其集成顶石，不新增切片义务）。
> 相关：deps WI1 ✓（`modules/nop-rule` rule 兼容 + runner driver_rule 交付）、WI6 ✓（`nop-record` model/mapping/convert）、WI7 ✓（nop-excel FG-E0–E5 / nop-ooxml FG-O0–O5 契约夹具）、WI15 ✓（pdf/svg/markdown 契约夹具 + 缺失 module 边界）、WI16 ✓（nop-record-codec codec 六组）、nop-engines-formats WI30 ✓（`modules/nop-report` 交付）——全部已勾选，本计划为 M2 集成收口片。
> 协调者范围基线（planning probe 2026-12-30，实探在案）：(1) **诚实范围裁决（集成竖切片证据模式）**：MoonBit 侧报表能力 = `nop-report` src/report 单包闭面（层次坐标 CellCoordinate/CellLayerCoordinate + resolve 全家、展开布局 ExpandedTable/Sheet/Row/Col/Cell、TableExpander r/c/null 展开引擎、XptRuntime 注入闭包表达式面、XptErrors/Constants/param/auth 码表；module README 降级表在案，renderer 五族/chart/dataset/record/imp/build/functions/ReportEngine|ExpandedSheetEvaluator 编排/pdf/docx/api/service/dao/web = 宿主）。本计划交付**竖切片集成证据**：rule→record→report→输出投影的纯逻辑端到端可观察结果（确定性 JSON 文本产物 + typed 状态），不承诺 xlsx/pdf/docx 文件字节 parity。上游**无**单一 rule→record→report oracle 文件——端到端锚 = 逐段上游行锚（rule 段 RuleDecider/ExecutableRule 行锚、record 段 record-mapping/codec 行锚、report 段 ExpandedTable/TableExpander 行锚）+ 全链确定性产物与状态断言；此「分段锚 + 全链产物」即竖切片证据模式，如实声明，不虚构上游端到端文件。(2) **通道冻结口径**：冻结 suite v1.1.0 零 report/vertical-slice driver/case（实探在案）；上游 kernel-cli 子命令族 gen/convert/validate（quarkus nop-cli-core 族另含 watch/watch-zip/dbmigration 家族，WI16 P2-1 勘误口径）——两棵 cli 树均无 report/xpt 可达通道（ISS-0054 族）；上游报表渲染面 = 宿主（`nop-report-pdf` 57 java 全量（31 main + 26 test）、`nop-report-docx` 16 java 全量（10 main + 6 test）——main 计数与 module README 降级表一致、Excel 渲染经 nop-excel POI 绑定，@pin 实测（评审 P1-1 勘误口径））——文件级输出通道不可达，如实登记 channel-gap，不落 case、不伪装。(3) **夹具消费而非重交付**：本计划按名消费既有命名夹具组——nop-excel FG-E0–E5、nop-ooxml FG-O0–O5（owner doc §6 roster）、nop-pdf/nop-svg/nop-markdown-ext 九组（§7 roster）、nop-record-codec codec 六组（§9 roster）——本计划**零新增**这些组的向量，只在集成夹具中按名引用其导出面；新交付物仅一个命名集成组（`report-slice`）。(4) **值域桥裁决**：三 module 值域互异——rule 用 `nop-core` value 包 `Value`/`Dec`（WI1 交付实态）、record-codec 用 `RecordValue`/`FieldValue`（StdDataType 闭集）、report 用 `XptValue`。竖切片 = 显式桥接函数（Value→FieldValue、FieldValue/record-mapping 产物→XptValue）+ 逐项损失规则登记（Dec 精度、Int64 承载、FixedStr 裁尾、f64 位投影、列表/嵌套投影）；桥 = 本计划新增集成面，偏差自 D-37 续号。(5) 套件实态：runner 矩阵 surfaces 均登记 note、caseOverrides 恒 10、零 report adapter——本计划零 runner adapter、零 caseOverride 翻转；format surface note 由本计划续写 WI8 carrier 句（WI7/WI15/WI16 先例同形；注意：dsl surface note 中的「WI8」字样属 nop-dsl-compat WI8 口径，本计划不触碰 dsl 条目）。(6) payload 卫生：日志/回执 prose 不得内联完整 payload hash；receipt 节内不预写任何语法形行。(7) 独立性：本 roadmap WI1–WI16 全部历史 actor（neng1–neng6 前缀五元组 + eng-wi7 四 actor + eng-wi15 四 actor + eng-wi16 四 actor）列入本计划冷启动审计者排除清单。(8) worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）；`nop-compat/suite/` 只读镜像零字节改动；Nop 侧全程只读。(9) open questions 裁定：plan-id `11500`（实探空位）；owner doc 新 § 编号 = **§10**（§9 已被 WI16 占用；执行首日显式确认无冲突）；**值域桥落位 = 选项 (i)**（open question 2 裁定：向 `modules/nop-report/moon.mod` 追加声明消费依赖——对 WI30 已交付闭裁决 (c)「声明未消费」面的 additive 修订，执行首日裁决 + module README 闭裁决段与 module map nop-report 行同步回写；WI11 仅承载「声明未消费」记法家族口径；声明已消费翻转 = first-of-kind 首日裁决）；偏差续号权威源 = owner doc §10 首段显式钉定（open question 3）；上游报表测试资源若有按「衍生向量 + 行锚、不字面拷贝」裁定（open question 4）；dsl surface note 的 WI8 字样属 nop-dsl-compat（open question 5，零触碰）。

## Current Baseline

- **MoonBit 侧实态（实探）**：`modules/nop-report`（src/report 单包 33 测试，四后端绿；INV-R1~R8；module README 逐文件探针锚表 @ pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` nop-report-core 路径 + 降级表）——**无**「Contract fixture roster」命名集成组（仅 report_wbtest.mbt 常规测试）。`modules/nop-rule`（src/tree 12 + src/matrix 13 + src/model 11 测试；WI1 交付 + runner driver_rule；值域 = nop-core value `Value`/`Dec`）。`modules/nop-record`（src/model + src/mapping + src/convert；WI23/WI6 交付）。`modules/nop-record-codec`（src/codec；`encode_packet/decode_packet(RecordSchema, ..., FrameConfig)`、`RecordValue/FieldValue/RecordSchema` 导出面实探在 pkg.generated.mbti）。格式 module 夹具 roster 权威表在 owner doc §6/§7 与各 src 包 README。
- **上游实态（实探，pin `5b0e96ca`）**：`nop-report/` 13 个 Maven 子模块（pom `<module>` 实测——评审 P2-1 勘误）；`nop-report-core` core 下 coordinate/dataset/engine/expr/functions/imp/model/params/record/util + errors/constants——`core/record/`（数据集 IO）与 renderer 面 = 宿主；`nop-report-pdf` 31 main java（PDFBox 渲染；57 全量含 26 test）、`nop-report-docx` 10 main java（POI/ooxml 渲染；16 全量含 6 test）= 宿主输出通道实锚（评审 P1-1 勘误）。**无 kernel-cli/quarkus report 通道**（子命令族实探在案）。Xpt 模板语义上游在 `nop-format/nop-excel` model/Xpt*Model（展开语义在 nop-report-core engine/expand，README 关键发现在案）。
- **套件与 runner 实态（实探）**：suite.json 232 cases，dsl 面 = api/orm/xdef/xdsl/xlang/xmeta/xpl/xt，零 report/xpt case；`support-matrix.json` format 条目 note 已含 WI7/WI15/WI16 三段 carrier 口径（本计划续写第四段）；caseOverrides 恒 10；runner 无 report adapter。INV-WI1-R1 禁止注册未声明 driver。
- **owner doc 实态（实探）**：现有 §1–§9（§6 WI7 + D-1–D-12、§7 WI15 + D-13–D-27、§8 证据、§9 WI16 + D-28–D-36）。偏差 D 序号现至 **D-36**，本计划自 **D-37** 续号。新 § = **§10**（执行首日显式确认无冲突）。
- **ISS-0054 边界**：items 1/2 OPEN——report 输出文件通道不可达与 binary wire 通道同族；本计划零触碰 Nop 侧、全程只读 oracle。
- **先例契约面**：WI7（§6）/WI15（§7）/WI16（§9）同 doc 兄弟节 + WI16 计划回执语法全先例——本计划在其上叠加**集成竖切片**维度：多 module 交付面按名组合为端到端可观察产物。

## Goals

- **owner doc 新 §10 就位**：报表竖切片集成契约裁决落 owner doc §10（四态裁决表：支持 / 显式拒绝 / channel-gap / Deferred，current-tense；Nop 侧只读探针锚定），与 §6/§7/§9 同形。覆盖：竖切片逐段契约面（rule 段：决策树 first-match/multiMatch、决策矩阵行列交叉/缺格 NULL_ACTION、聚合 8 法、双钩子/复合键/日志可观察状态；record 段：record-mapping 字段变换/条件/嵌套/flatten + codec 闭面 encode/decode 往返；report 段：Xpt 模板展开 r/c/null、ExpandedTable 布局/merge/span/expandIndex、坐标 resolve 全家、表达式注入闭包求值面）、**值域桥**（Value→FieldValue→XptValue 逐项投影与损失规则）、**端到端可观察结果**（输入构造 → 确定性 JSON 文本产物 + typed 状态/错误码 → 逐段上游行锚 + [V]/[S]/[U] 等级）、显式拒绝面（各段 typed 拒绝形贯穿全链：RuleError/CodecError 十变体/XptFail/mapping Err 逐码）、channel-gap 行（xlsx/pdf/docx 文件字节输出、报表 dataset/record IO 宿主、kernel-cli/quarkus report 通道不可达——唯一 carrier 登记与重开条件）、宿主排除登记；含偏差清单（自 D-37 续号，权威源在 §10 首段钉定）与集成夹具清单。
- **竖切片集成夹具交付**：新命名组 `report-slice`（落位于 `modules/nop-report/src/report/` 内独立 `report_slice_fixtures_wbtest.mbt` + moon.mod 声明消费依赖追加，口径见 ruling 9 选项 (i)）——向量四族：(a) slice-bridge（值域桥逐项往返 + 损失点）；(b) slice-e2e（rule→record→report→JSON 产物/状态主链：规则模型求值 → 值桥 → record-mapping/RecordValue → XptValue → Xpt 模板 → TableExpander 展开 → ExpandedTable 确定性 JSON 文本 + 状态行，含多行/列展开、merge/span、expandIndex 复用、空展开删除形）；(c) slice-reject（全链 typed 拒绝传播：各段注入非法输入，断言终态错误码 + 阶段标识）；(d) slice-consume（FG-E*/FG-O*/pdf-*/svg-*/markdown-*/codec-* 各按名引用其导出面作分段断言锚）。沿用 WI15/WI16 内联 wbtest 命名组先例，每向量带上游行锚与等级。
- **显式拒绝/边界面完整一致**：宿主输出通道、dataset/record IO 宿主、cli 通道不可达、桥面损失点全部 fail-loud 登记，绝不静默降级或冒充兼容；format surface note 续写 WI8 carrier 句。
- 证据：report-slice 集成向量全绿 + 既有夹具组零回退 + 矩阵守卫 + 全树门禁不回退 + owner doc 锚点自证。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054 items 1/2 OPEN；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像的任何直接修改；report/vertical-slice driver/case 扩容走 nop-parity-acceptance carrier。
- xlsx/pdf/docx 文件字节读写、PDFBox/POI 渲染、报表 dataset/record IO、chart/dataset/functions/renderer 五族、ReportEngine|ExpandedSheetEvaluator 编排、api/service/dao/web 面的实现（宿主；只登记，不实现）。
- 既有命名夹具组的向量新增或改写（FG-E0–E5/FG-O0–O5/pdf-*/svg-*/markdown-*/codec-* 零触碰；按名引用 only）。
- 新 MoonBit module 立项（桥落位于既有 `modules/nop-report` 包内集成夹具 + moon.mod 声明消费追加；扩面 WI 归 nop-engines-formats carrier）。
- runner report adapter 与 caseOverride 翻转（INV-WI1-R1）；dsl surface 条目触碰（其 note 内「WI8」属 nop-dsl-compat WI8 口径，零关联）。
- 上游测试资源字面拷贝入仓——只作只读推导锚。
- DSL 求值引擎本体（nop-xlang/XLang 求值 = dsl-compat 载体；report 表达式面 = 注入闭包声明面，WI23/WI30 先例）、record-mapping 语义重复实现（WI6 交付，交叉引用 only）。

## Task Route

- 类型：`implementation`（竖切片集成契约投影证据 + 值域桥 + 可复用集成夹具 + 通道边界登记）
- Owner Docs：`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（新 §10 裁决表）、`docs/architecture/nop-compatibility-work-slicing.md` §4、`docs/architecture/nop-compat-suite.md`、`modules/nop-report/README.mbt.md`、`modules/nop-rule/README.mbt.md`、`modules/nop-record/README.mbt.md`、`modules/nop-record-codec/src/codec/README.mbt.md`、`docs/architecture/nop-moonbit-module-map.md`（nop-report 行回写）
- Skill Selection Basis: `nop-git`；评审期可选用 `nop-grillme`。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，自含 WI16 交付的头分叉——Phase 1 首日显式确认），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-engine-compat.md`（slug 后缀）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-report` | `cd modules/nop-report && moon test --target all` |
| `moon-test-record` | `cd modules/nop-record && moon test --target all` |
| `moon-test-record-codec` | `cd modules/nop-record-codec && moon test --target all` |
| `moon-test-rule` | `cd modules/nop-rule && moon test --target all` |
| `moon-info` | `cd modules/nop-report && moon info && cd ../nop-rule && moon info && cd ../nop-record && moon info && cd ../nop-record-codec && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan.md` |
| `check-support-matrix` | `node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json` |

Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）与 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`）；探针工作区在 gitignored `_tmp/wi8-probe/`（lesson 12 增补口径：可重放探针产物原样落 owner doc 锚）。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：Nop 侧只读探针 + 四态裁决表落 owner doc §10

Targets: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（新 §10），`docs/logs/{year}/{month}-{day}-nop-engine-compat.md`
Skill: none

- [ ] 新增：Nop 侧只读语义探针（pin `5b0e96ca` / `cc59fa9a` checkout，仅补漏），逐项取证并钉实名锚：`nop-report-core` engine/expand 判定链（TableExpander r/c 分派、父格回队、expandInplaceCount 复用）与 expr 注入面复核、`core/record/` dataset IO 宿主面复核、`nop-report-pdf`（31 main）/`nop-report-docx`（10 main）宿主渲染计数复核（57/16 为含 test 全量——评审 P1-1 勘误口径）、`nop-format/nop-excel` Xpt*Model 模板消费面行锚、kernel-cli/quarkus 子命令族 report 通道缺失存在性探针、上游 xpt/报表测试资源存在性探针（衍生锚，不拷贝）。**证据规则：每个裁决行锚实名文件/行号/冻结口径；无法确证如实标 `unverified`。**
- [ ] 新增：MoonBit 侧实态探针（只读）：四个交付 module（nop-rule/nop-record/nop-record-codec/nop-report）导出面对读——值域三态（`Value/Dec` vs `FieldValue/RecordValue` vs `XptValue`）逐构造桥投影清单与损失点清单；端到端主链可组合性裁决（每段输入/输出形、错误类型贯通形）；产出夹具落位候选清单供 Phase 2/3 裁决。
- [ ] 决策：四态裁决表逐构造落 owner doc §10（current-tense）：支持面、显式拒绝面（各段 typed 拒绝形 + 全链错误传播形——RuleError/CodecError 十变体/XptFail/mapping Err 逐码贯通）、channel-gap 行（xlsx/pdf/docx 文件字节输出宿主、dataset/record IO 宿主、kernel-cli/quarkus report 通道不可达——唯一 carrier 登记 + 重开条件）、Deferred 行；含偏差清单表（自 D-37 续号，权威源在 §10 首段钉定）与集成夹具清单占位。
- [ ] 证明：裁决表每行可溯源；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。

Exit Criteria:

- [ ] owner doc §10 就位：四态裁决表 + 偏差清单 + 夹具清单占位 + 探针证据锚，冷启动读者可据此执行 Phase 2/3。
- [ ] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需）。
- [ ] `docs/logs/` 更新（裁决记录一节）。

## Phase 2 — 竖切片集成夹具 + 值域桥（nop-report 集成面）

Targets: `modules/nop-report/src/report/`（集成向量夹具 `report_slice_fixtures_wbtest.mbt`）+ `modules/nop-report/moon.mod`（声明消费依赖追加）+ module README + `docs/architecture/nop-moonbit-module-map.md` nop-report 行回写
Skill: nop-git

Phase 首日显式动作：确认 roadmap 专属 worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）；确认 §10 编号无冲突；裁决 moon.mod 声明消费依赖口径（ruling 9 选项 (i)）写入 Execution 记录。

- [ ] 决策：夹具组织形裁决（执行首日定案写入 Execution 记录）：`report-slice` 命名组四族——slice-bridge/slice-e2e/slice-reject/slice-consume；每向量带上游行锚注释与 `[V]/[S]/[U]` 等级，供 WI10 深度审核按名引用。
- [ ] 新增：集成夹具落位——slice-e2e 端到端主链向量（含多行/列展开、merge/span、expandIndex 复用、空展开删除形）；slice-bridge 值域桥逐项损失向量（Dec 精度、Int64 承载、FixedStr 裁尾、f64 位投影、列表/嵌套/空投影）；slice-reject 全链拒绝传播向量（每段注入非法输入，断言终态错误码 + 阶段标识）；slice-consume 消费向量（FG-E*/FG-O*/pdf-*/svg-*/markdown-*/codec-* 各按名引用导出面作分段断言）。宿主面显式拒绝声明形。moon.mod 声明消费追加 + module README 闭裁决段与 module map 行同步回写（偏差对齐 §10）。
- [ ] 证明：`moon-test-report` 集成向量全绿（既有 33 测试零回退）；`moon-test-rule`/`moon-test-record`/`moon-test-record-codec` 全绿；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0。

Exit Criteria:

- [ ] `report-slice` 集成夹具落地：向量组可被外部 WI 按名引用，锚点与等级齐备。
- [ ] module README 更新（集成夹具清单节 + 宿主排除项重申 + 值域桥损失规则表，偏差自 D-37 续号对齐 owner doc §10）；moon.mod/module map 回写一致。
- [ ] `docs/logs/` 更新（实现一节）。

## Phase 3 — 通道边界登记 + 矩阵口径闭合

Targets: `nop-compat/runner/support-matrix.json`（format surface note 续写），`nop-compat/runner/README.md`
Skill: nop-git

- [ ] 新增：通道边界登记——owner doc §10 内 channel-gap 唯一 carrier 行（ISS-0054 族行锚；重开条件在案）；`support-matrix.json` format surface note 续写 WI8 carrier 句（零 caseOverride、零 runner adapter、不动既有条目与 WI7/WI15/WI16 三段；guard 实跑 exit 0——执行首日验证兼容，不兼容则登记位置改 owner-doc-only 并记录裁决）。
- [ ] 新增：`nop-compat/runner/README.md` 续写 format surface note 说明（WI8 段：竖切片集成证据 + `report-slice` 夹具组指针）。
- [ ] 证明：runner 侧零 adapter 零翻转实证（registry_generated.mbt 零 diff）；`report-cli` 报告 suiteVersion/digest 一致且 caseOverrides 恒 10。

Exit Criteria:

- [ ] 通道边界登记就位（one fact, one surface）。
- [ ] `nop-compat/runner/README.md` 更新。
- [ ] `docs/logs/` 更新（矩阵/登记一节）。

## Phase 4 — 证据固化 + 全树验证 + 冷启动独立审计收口

Targets: 集成测试向量（Phase 2/3 已落），`nop-compat/reports/latest.json`（如再生则入库），本计划
Skill: none

- [ ] 证明：`moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0，新基线计数实记）；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。
- [ ] 证明：证据等级 `[V]/[S]/[U]` 逐条标注；channel-gap 事实与「无 case 面不宣称兼容」「竖切片 = 分段锚 + 全链产物，非上游端到端文件 oracle」写入 owner doc §10 与执行记录；交付口径声明 = 值域桥 + 集成夹具 + 通道边界登记（非文件字节 parity）。
- [ ] 独立复审（冷启动子代理，命名排除 neng1–neng6 全部前缀 actor、eng-wi7 四 actor、eng-wi15 四 actor、eng-wi16 四 actor 及本计划起草者/执行者）：复核 `report-slice` 向量锚点自证、值域桥损失规则逐项、既有夹具组零触碰 diff、moon.mod/module map 回写一致性、矩阵 format note 口径、owner doc §10 与通道边界登记行、payload 不动点卫生、suite 镜像零改动 → 复审回执。
- [ ] Follow-up（晋升触发器：ISS-0054 获批解锁 report/format 通道，或 parity carrier 落 format/report driver/case，或 nop-report 扩面 WI 立项）：登记触发条件于 Deferred 段与 owner doc §10。
- [ ] 证明：复审通过（re-audit-until-pass；cold-start auditor 须异于本 roadmap WI1–WI16 全部历史 actor）；`node tools/check-plan-receipt-format.mjs` 0 malformed。

Exit Criteria:

- [ ] 全部门禁 key（frontmatter `verify` 全清单 13 项（评审 P1-2 勘误：实际键数 13））实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [ ] `nop-compat/suite/` 只读镜像零字节改动（实证 + 审计者复核）。
- [ ] closure audit 由冷启动独立第三方出具 accepted 回执；record-note 评估完成（显式判定随交付落日志）。
- [ ] `docs/logs/` 更新（验证收口一节）。

## Execution

- Executor: <actual-session-id>
- （执行期记录：首日裁决（§10 编号/moon.mod 口径/矩阵 note 兼容性）落此处。）

## Independence Record

- 计划作者：eng-wi8-planner · 计划评审：<待派 reviewer> · 执行者：<待派 executor> · 复审/收口审计：<待派 fix-auditor>（五方互异；均排除 neng1–neng6 全部历史 actor、eng-wi7 四 actor、eng-wi15 四 actor 与 eng-wi16 四 actor）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan-1-b7e24c1a to eng-wi8-plan-reviewer
- 2026-12-30：iteration 1，共识 needs-changes #review-20261230-2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan-1-b7e24c1a
  （冷启动复核：结构/义务读法/裁决 1–9/反懈怠/范围诚实全部核实成立；4 处事实修正——P1-1 pdf/docx「57/16 main java」实为含 test 全量（main=31/10，与 module README 一致，已折叠 3 处）；P1-2 verify 清单实为 13 键非 14（已折叠）；P2-1 pom modules=13 非 14（已折叠）；P2-2 WI11 仅承载「声明未消费」记法家族，「声明已消费」翻转记 first-of-kind 首日裁决（已折叠措辞）。修正后可翻 active。）
  （needs-changes iteration 1：4 处修正已按评审 findings 落位；P2-2 首轮仅落注记未改正文——评审 delta 复核抓出残留。）
- dispatch review #review-20261230-2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan-2-5cf08d24 to eng-wi8-plan-reviewer
- 2026-12-30：iteration 2，共识 needs-changes #review-20261230-2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan-2-5cf08d24
  （delta 复核：P1-1 三处/P1-2/P2-1 逐字核实命中实测值 3/4 折叠；P2-2 残留——ruling 9 正文仍引「WI11 声明已消费口径先例」，仅注记层修正。一句修正后即可翻 active。）
- dispatch review #review-20261230-2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan-3-a91d47c6 to eng-wi8-plan-reviewer
- 2026-12-30：iteration 3，共识 pass #review-20261230-2026-12-30-11500-wi8-report-vertical-slice-integration-compat-plan-3-a91d47c6
  （delta 复核：ruling 9 残留句已按勘误措辞替换（WI11 记法家族 + first-of-kind 首日裁决），全计划 4 处事实修正正文在案核实；结构/义务读法/裁决 1–9/反懈怠/范围诚实均成立，status 可翻 active。）

## Verification

（全部门禁 RAW pass 行 + payload 行落此处；草案态零预写。）

## Closure

（草案态零预写；dispatch audit 行 + accepted 回执由收口审计实时落此，`payload=` + `ownership=whole-files` 实时值，行内禁 `findings=`。）

## Deferred But Adjudicated

### 报表文件级输出 parity（xlsx/pdf/docx 字节；宿主渲染 + cli 通道不可达）

- 分类：`watch-only residual`（channel-gap 面——kernel-cli/quarkus 无 report 可达通道，ISS-0054 族；宿主渲染面 nop-report-pdf/docx/excel-POI）
- 未阻塞结项的原因：无确定性外部 oracle 通道；冻结口径如实登记，不落 case，不冒充兼容。
- 需要后续计划：`no`（reopening event：ISS-0054 类人类批准或宿主渲染能力立项后，经 parity carrier 另立计划）

### 宿主报表面（dataset/record IO、chart/dataset/functions/renderer、ReportEngine 编排、api/service/dao/web）

- 分类：`watch-only residual`（missing-capability 面——module README 降级表已钉定；唯一 carrier 已登记）
- 未阻塞结项的原因：无 MoonBit carrier 且无兼容通道；显式登记 + 重开条件满足「不静默裁剪」义务。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-report 扩面 WI 经 nop-engines-formats 立项交付后承接）

### report/vertical-slice driver/case 扩容

- 分类：`watch-only residual`
- 未阻塞结项的原因：冻结 suite v1.1.0 无 report driver/case；扩容需 Nop 侧套件流程（nop-parity-acceptance carrier）。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-parity-acceptance 落 format/report surface 扩容 case 载体后另立计划）

### 值域桥扩面（Dec 精度全保真、多类型 XptValue 投影扩展）

- 分类：`out-of-scope improvement`
- 未阻塞结项的原因：本计划桥面 = 竖切片闭面所需最小投影 + 损失规则显式登记；全保真 = nop-report 扩面载体。
- 需要后续计划：`no`（归 nop-report 扩面 WI 载体）
