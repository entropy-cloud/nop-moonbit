# nop-model-compat WI10 独立开放式审核报告（对抗式：隐藏漏项 / 弱证明 / 全量清单漂移）

- 日期：2026-12-31
- 审计者：mwi10-open-auditor（冷启动独立，非 nmod1–nmod5 / model-wi6-* / mwi7-* / mwi8-* / mwi9-* / mwi13-* / mwi14-* / mwi15-* / mwi16-* / mwi17-* / lead 任一 actor）
- 审计对象：main @ `dab4e06`（工作树 clean，`git status --porcelain` 空）
- 方法：`docs/skills/common/open-ended-audit-prompt.md`（对抗式，不限于 WI8 深审的结构化清单——目标是找 WI8 漏掉的）
- 前置阅读：`docs/age-guides/audit-execution.md`、`docs/audits/2026/2026-12-31-model-compat-wi8-deep-audit.md`（不重复其结论，只找其盲区）
- 权威清单口径：inventory 镜像 pin `8d1d72abfe`（10925 items / 49 families，审计者独立重计确认）
- 结论（verdict）：**findings 9**（P0 0 / P1 2 / P2 4 / P3 3）——按 audit-execution.md 校准：P1 均为「合同/覆盖缺口将复现」级，未经裁定，**needs revision**（WI11 消费）；无 P0（无格式法违反、无行为面错误证据）

## 1. 结论概述

清单漂移面（本审计主探针之一）**基本干净**：31 个 corpus `EXPECTED_*` 常量逐一对照 live inventory 独立重算**全部恒等**（含 WI14/WI15/WI17 勘误后的 beans 506 / xmeta 1033 / xpl 190 / xlib 173 / asset-other 633 / asset-txt 20）；交付 corpus 文件头 pin 全部为 `8d1d72abfe`，无残留 pre-re-pin sha256/计数断言字面。冻结面干净：WI13/WI14/WI9 三计划 `git log --follow` 均为 add-draft → receipt → 交付序列，交付后零正文改写；suite 镜像近 5 commit 无本 roadmap 触碰；WI8 审计报告单 commit 未改。流程面：`check-plan-receipt-format` 13/13、WI17 `plan-status --check` delivery-ready；WI15/WI17 actor 集 spot-check 无身份碰撞（`mwi15-1-N` 为 exec run-id 非 actor）。

但对抗式探针在**分类诚实性与 carrier 可达性**上打开两个 WI8 未审的结构性缺口（OA-1/OA-2），并发现 WI9 修复后 roadmap 权威叙述面仍残留**六个 pre-re-pin 族计数**（OA-3，WI8 F-1 只锚了「11008」类实例，未锚家族规模叙述清单）。

## 2. Findings

### OA-1 — P1：WI16「WI16 登记」10 行的跨 roadmap carrier 以「checkbox 已勾」顶替「逐文件全量证据」——约 1300+ items 在全仓无任何逐文件兼容证据，登记可达性裁定把「勾」当「覆盖」

- **Anchor**：`nop-compat/runner/model_inventory_data.mbt` 10 行「（WI16 登记）」owner 标签；`docs/plans/nop-model-compat/2026-12-31-13200-wi16-model-family-adjudication-49-carrier-reconciliation-plan.md`（裁定 9：「其余『WI16 登记唯一 carrier』行的 carrier 实体由其 owner roadmap 已交付计划承载（对账核其可达性）」）；被引三计划 spot-check 实录（本报告 §RAW-1）。
- **Evidence**（三行抽样实证，非全量断言）：
  - action-auth 134 / data-auth 82 → `nop-service-runtime-compat` WI4 `[x]`：WI4 计划 DELTA 明细的「内置模型资源全量对账」实为**恰 4 个具名资源**（app.action-auth.xml / app.data-auth.xml / nop-auth.action-auth.xml / _nop-auth.action-auth.xml，「资源名/维度闭集」）——inventory 两族合计 **216 个 path item**（src 67+41），对账面是资源名闭集投影，不是逐文件加载。
  - migration 254 → `nop-db-schema-compat` WI1/WI3 `[x]`：WI3 交付 173 个 `cli:db-migration` case 覆盖「每个内置 ORM 的 gen-migration 投影」（roadmap 自述）——173 ORM 投影 case ≠ 254 个 migration 族 item 的逐文件加载/校验。
  - rule 500（+task 319 / xwf 170 / stream 102）→ `nop-engine-compat` WI1–WI4 `[x]`：WI1 计划交付 = `modules/nop-rule` 契约 25 test 块 + Excel 投影 + driver——**契约级语义面，零 rule 语料文件加载向量**（无任何 EXPECTED_RULE/corpus 载体，本审计全树 grep 实证）。
- **Severity rationale**：P1——roadmap Cross-Cutting「全量强制门槛」（内置模型文件不适用样例/子集裁剪）对这约 1300 items 的兑现方式是「登记给已勾 WI」，而勾住的 WI 交付的是契约/投影/语义面，不是逐文件证据。WI16 的「可达性核对」只核了 checkbox 勾选态（WI8 §3.5 同样只核 checkbox），未核被引计划证据形状与登记族 item 数的匹配。这是 will-resurface 的合同/覆盖缺口：后续任何按处置表「full-load + owner=engine WI1–WI4」引用的人会误认为 500 个 rule 文件已被全量加载验证。可辩护面：WI13 §1 判定口径「登记≠覆盖」在本仓有先例，若 coordinator 对这 10 行显式裁定为「登记≠覆盖、逐文件证据归 parity 通道扩容」，可降级为已裁定 P2——但该裁定现在**不存在于任何仓内权威面**。
- **Why-new**：WI8 §3.5 只核「被引 WI 全 [x]」即判 verified；本审计首次对被引计划的**证据形状 vs 登记族计数**做匹配审计。非 F-1–F-4 任一重复。
- **Suggested carrier / Disposition**: → WI11（三条路任一：① WI13 式缺口登记补记这 10 行的逐文件证据缺口；② coordinator 在 roadmap/需求单落显式「登记≠覆盖」裁定 + parity 通道 booking；③ 逐行降类为登记类新 class）。

### OA-2 — P1：WI16 自有四族（mapper 6 / register-model 105 / xdoc 2 / xpt 24 = 137 items）处置表 class=`full-load`，而 WI16 自己的裁定正文明确声明「不是加载兼容声明」且全仓零证据工件——class 标签与裁定相互矛盾，carrier 自指

- **Anchor**：`nop-compat/runner/model_inventory_data.mbt` 四行（classes 均 `["full-load"]`、owner 均「nop-model-compat WI16」、carrier 空）；WI16 计划 P1 裁定原文（L124）：「**本裁定是支持子集裁定与唯一 carrier 登记，不是加载兼容声明**……这四族的加载兼容声明只能由 owner 计划的 suite 通道 case 证据承载」。
- **Evidence**：① WI16 交付 = 计划内逐项裁定表，零 corpus、零 wbtest、零负例（`model_inventory_data.mbt` 零字节改动是 WI16 OQ1 明文裁定；全树无 register-model/xdoc/xpt/mapper 语料文件——grep 实证）；② 处置表 class 词汇封闭为 `full-load/eval/generate/out-of-scope-carrier`（`model_inventory.mbt`），四族只能标 `full-load`——机器可读权威面因此**声明了 WI16 正文明确拒绝做出的声明**；③ carrier 字段为空、owner 自指 WI16，而 WI16 已交付完毕——「由 owner 计划的 suite 通道 case 证据承载」的承诺无任何 booking 出口。
- **Severity rationale**：P1——这是封闭词汇表表达能力不足导致的**系统性 class 漂移**：`full-load` 在 49 行表里实际承载至少四种强度（真加载器逐文件 / 外部可观察文本面 / magic4 登记向量 / WI16 纯裁定），机器面一律报 full-load。WI15 语料注释诚实披露了强度，但权威数据面不携带。与 OA-1 同根（登记/标签 ≠ 证据），但四族连登记 carrier 都不可达，故单列。
- **Why-new**：WI8 §3.1 判「零空 classes、分类无漏项」只验字段形状与计数恒等，未验 class 语义与交付证据的一致性。
- **Suggested carrier / Disposition**: → WI11（扩处置类词汇，如 `adjudicated-subset`/`observable-face`，或补四族 harness/负例；同时让 class 语义与 WI15/WI17 语料注释的诚实强度对齐）。

### OA-3 — P2：roadmap Current Baseline 家族规模叙述残留**六个** pre-re-pin 计数（WI9 修复了 11008/pin/v1.1.0 但未触此清单；无勘误锚覆盖）

- **Anchor**：`docs/roadmaps/nop-model-compat-roadmap.md` Current Baseline 首行：「家族规模包括 xmeta 1028、view 947、xbiz 912、beans 529、rule 500、xdef 358、task 319、dict 311、xgen 282、xpl 191、xwf 168、xjs 461、xml-model 582、migration 254、i18n 252、action-auth 134、data-auth 82、amis-page 1054 等」。
- **Evidence**：审计者 live inventory 独立重算 vs 该行：**xmeta 1028→1033、beans 529→506、xdef 358→368、xpl 191→190、xwf 168→170、xml-model 582→581**（其余 12 项恒等）。WI14/WI15 勘误锚（beans 529→506、xpl 191→190 等）只落在各自冻结计划正文；WI9 修复 commit `7890565`（「4x11008→10925, pin swap, suite v1.1.0 refresh」）未触家族规模清单。
- **Severity rationale**：P2——与 WI8 F-1 同类（叙述面残留旧值），但实例集不同且**同一行内在混合新旧值**（同句 10925 pin 配 1028 xmeta），后读者最易误用的形态。F-1 的锚覆盖面主张未包含此清单。
- **Why-new**：F-1 具名三处（目标行/Current Baseline pin 句/Framework 段）；本 finding 是 Current Baseline 同段**家族规模清单**的独立实例集，WI9 修复后仍红。
- **Suggested carrier / Disposition**: → WI11。

### OA-4 — P2：诚实面重贴标签（弱证明面）——yaml/xlib 整族 0 绿负锚被裁为「声明子集边界 adopted / boundary-attribution」，无一件 Nop oracle 侧证据证明「Nop 也不接受」

- **Anchor**：WI16 计划 §P3 裁定表 L296–L307（prompt 74「adopted：block/folded 标量子集边界」、json-config `.json5` ×5「严格 JSON 子集边界」、xlib 87「boundary-attribution → nop-dsl-compat WI7 `[x]`」）；WI15 计划 OQ3 定案（「prompt 74 件全族 block/folded 标量子集外（0 绿 + 74 逐件负锚）」）。
- **Evidence**：① prompt 族 148 items **0 件在 MoonBit 侧加载成功**，整族 class=`full-load`；block/folded scalar（`template: |`）是 YAML 核心语法，Nop 侧 SnakeYAML 面几乎必然接受——「方言子集边界」的语义前提（Nop 同样子集化）无任何 Nop oracle 实证（无 kernel-cli/SnakeYAML 对照锚）；② xlib 87 件 `<tags>` 包裹 + 标签实现体负锚 boundary-attribution 给已勾的 dsl WI7，WI7 交付面是 c: 标签库/模板渲染通道，无 xlib impl 逐件 Nop 对照证据（WI8 live 锚仅验证 1 件 ai-coder.xlib [OK]）；③ 「adopted」分类语义 = 子集边界终裁，实际承载的是**移植能力缺口**（port yaml 解析器不支持块标量）。
- **Severity rationale**：P2——不破坏「登记≠覆盖」的字面纪律（负锚逐件 carrier 在案），但把「port 做不到」贴成「Nop 方言边界」是充数形态：负锚被计数为边界证据，而真实兼容结论（Nop 接受、port 拒绝 = 兼容偏差）被分类名词掩盖。零行为面错误，故 P2 非 P1。
- **Why-new**：WI8 §3.4 验了「负例红路在案」；WI8 复审行明确载「prompt 0 绿 + 74 block-scalar 整族 carrier 子集」并判 pass——本审计首次质疑该 adjudication 的 oracle 依据。
- **Suggested carrier / Disposition**: → WI11（对整族 0 绿载体族补 Nop oracle 对照锚：至少 1 件/族 kernel-cli 或 Java 侧加载实证，证明「Nop 同样不接受」或改判为兼容偏差 + parity booking）。

### OA-5 — P2：WI16 successor/boundary booking 指向已勾选 WI = 不可达 carrier（xjs eval 面 231 items）

- **Anchor**：WI16 计划 L303：「xjs 231 整族文本面 successor-classified……eval 面 successor = nop-dsl-compat WI8（`[x]` 已交付……）；JS 解析底座缺口的通道扩容归 parity 通道」；处置表 xjs 行「eval → nop-dsl-compat WI8」。
- **Evidence**：dsl WI8 已勾交付面 = record convert 往返 4 case + CLI 信封（本审计读 registry_generated.mbt caseOverrides 与 WI9 行实证）——不含任何 JS/xjs 求值能力；booking 一个「已关闭的 WI」作为 successor，新工作（JS 解析底座）只以无 WI 名的「归 parity 通道」短语存在，parity roadmap 无对应已登记 work item 被 WI16 指名。
- **Severity rationale**：P2——booking 不可达 = 静默降级风险的教科书形态（audit-execution.md 明文警告的 finding 死账模式的前身）；xjs 461 items 的 eval 半边实际无出口。
- **Why-new**：WI8 §3.5 核了 10 行被引 WI 全勾并判「可达」——勾选态核对恰好掩盖了「勾了但不含该能力」的错配（与 OA-1 同机理，实例不同）。
- **Suggested carrier / Disposition**: → WI11（改为具名 parity work item / docs/issues/ 登记，或在 roadmap 落显式「eval 面 out-of-scope」裁定）。

### OA-6 — P2：切片 owner doc `nop-compatibility-work-slicing.md` 现时态规范面仍断言 11008/1450/1323/1350/1221/mapper 36，文件内零勘误锚——WI8 F-1 对该 doc「历史叙述面、各节锚已覆盖」的裁定应予推翻

- **Anchor**：`docs/architecture/nop-compatibility-work-slicing.md` L10（「总数**保持** 49 families / 11008 items」——现时态动词）、L18/L27（「固定 pin 重核：49 families / 11008 items」「无遗漏（合计 49 families / 11008 items）」）、§2.0 族表逐族计数（asset-* 1450 时代值）、L244（切片 items 2915/1323/1350/1221/1450）、§2.0 bullet（「mapper 36 / register-model 105 / xdoc 2 / xpt 24 由 WI16 完成支持子集声明」）。
- **Evidence**：全文件 grep `勘误|erratum|8d1d72abfe|10925|重钉` 零命中——勘误锚全部只存在于 WI14/WI15/WI16/WI17 冻结计划正文；该 doc 是 normative owner doc（受 check-doc-timeliness 现时态纪律管辖），不是历史记录面。
- **Severity rationale**：P2——WI8 报告 §3.7 明文裁定「slice owner doc 旧值为历史叙述面，各节勘误锚分别覆盖」，本审计实证该裁定与文件实态不符：doc 内无任何锚，且「保持」「无遗漏」是现时态断言（timeliness 规则下 normative doc 不允许漂移计数）。audit-of-audit：WI8 的 verified 判定有误。
- **Why-new**：F-1 只主张 roadmap 锚覆盖面不全；本 finding 主张 WI8 对**另一文件**的 verified 判定本身错误，并给出 grep 反证。
- **Suggested carrier / Disposition**: → WI11（owner doc 勘误锚或计数现值化，同 lesson 18 口径）。

### OA-7 — P3：WI1 勾选行仍书「11008 items」，其勘误锚只存在于冻结计划（WI14 O-2），roadmap 权威面内无指针——同页与 Current Baseline 10925 直接矛盾

- **Anchor**：`docs/roadmaps/nop-model-compat-roadmap.md` L17（WI1 行「固定 pin、11008 items 全量」）。
- **Evidence**：WI14 勘误锚在 `docs/plans/.../11800-wi14-...plan.md`（已冻结）；roadmap 读者无路径发现该锚；L17 与 L53 同页并存新旧两值。
- **Severity rationale**：P3——叙述面 nit；F-1 已把 WI1 行判为「锚具名覆盖」，本 finding 只主张锚的可发现性。
- **Why-new**：F-1 未主张可发现性维度。
- **Suggested carrier / Disposition**: → WI11（随 OA-3 一并现值化或行内注记锚指针）。

### OA-8 — P3（watch-only）：xml 语料 wbtest 的「实测锚」注释仍署「pin 5b0e96ca live 亲测」，而语料本体已再生 @ 8d1d72abfe——形状锚未声明在新 pin 复测

- **Anchor**：`nop-compat/runner/model_xml_corpus_wbtest.mbt` L17/L137/L256/L350（「语料实测锚（执行期 live 亲测，pin 5b0e96ca…）」+ 分布计数如「带 schema 276 / 无 schema 15」）。
- **Evidence**：`model_xml_corpus.mbt` 头 pin 为 `8d1d72abfe`（WI14 再生级联），wbtest 注释仍署旧 pin 实测；测试全绿说明分布恰巧未变（与 check-model-hashes「src 子集零漂移」一致），但注释未声明锚在新 pin 复测过——弱证明叙述面。
- **Severity rationale**：P3——纯注释面，测试面 fail-closed 在案；watch：下次换钉时旧署名锚会掩盖「未复测」事实。
- **Why-new**：WI8/勘误链均未触测试注释署名。
- **Suggested carrier / Disposition**: watch-only → 随 parity 换钉批次 carrier 一并处理（换钉时同步刷新锚署名）；不另立。

### OA-9 — P3（观察）：asset-other 128 个零字节文件的「加载绿」为空真值；xlsx/html magic4-only 为在场检查——均已在语料注释诚实披露，但处置表 class 仍 `full-load`

- **Anchor**：`nop-compat/runner/model_asset_corpus_wbtest.mbt` 头注（「text 318（190 非空 + 128 零字节）」「xlsx/html = 登记向量面：sha256 + byte_len + magic4」）；处置表三行 class `full-load`。
- **Evidence**：零字节文件加载成功是空真值（vacuous）；magic4 前缀检查 = 格式在场检查非兼容声明。注释面披露诚实（本审计核），但 OA-2 的 class 词汇问题使机器面把这些也报成与「真加载器逐文件」同强度的 full-load（同根，归 OA-2 carrier 一并消费）。
- **Severity rationale**：P3——披露在案、字节保真有 sha256 + live-disk 双闸，剩余风险仅 class 语义强度。
- **Why-new**：WI8 未单独审 asset 语料强度分层。
- **Disposition**: 记录性观察，随 OA-2 carrier；无独立 carrier（P3 nit）。

## 3. 分项复核记录（mandate 四探针逐条）

### 3.1 清单漂移 hunt——mostly clean（反证记录）

- 31 个 `EXPECTED_*_COUNT` 常量 vs live inventory 逐族重算：**全部恒等**（beans 506 / css 4 / csv 10 / dict 311 / flux 28 / graphql 6 / html 12 / java 394 / js 97 / json-config 108 / md 74 / orm 162 / other 633 / prompt 148 / properties 2 / sql 16 / ts 14 / txt 20 / view 947 / xdef 368 / xgen 282 / xjs 461 / xlib 173 / xlsx 145 / xmeta 1033 / xml-model 581 / xpl 190 / xrun 63 / xtask 6 / yaml-config 99 / yml-config 24）。ORM 经 `EXPECTED_ORM_COUNT` 闭包 fail-closed 在案（wbtest 直测 0 但 `model_inventory_tests.mbt` + orm_closure 双路径钉定）。
- corpus 文件头 pin：全部 `8d1d72abfe`；全树 grep `11008|1187|1221|1450` 在 nop-compat 生产/测试面零残留（仅历史叙述注释与跨 roadmap 旧计划）。
- 漂移实锤仅在 roadmap 叙述面（OA-3/OA-7）与 owner doc（OA-6）。

### 3.2 弱证明 hunt——见 §2 OA-2/OA-4/OA-5/OA-9

判定摘要：xjs 461「文本可观察面」= 诚实披露但 class 过强（归 OA-2）；prompt 74 整族 0 绿 = 最弱一档（OA-4）；xlib 87 `<tags>` 负锚 = 无 Nop oracle 依据的边界重贴标签（OA-4）；xgen 135 分类负锚 = 有产物对账形态背书，较强，不立案；asset-other 零字节 / xlsx/html magic4 = 已披露的登记向量（OA-9）。

### 3.3 漏项 hunt——见 §2 OA-1/OA-2

49 族覆盖形状三层：①真逐文件 corpus harness（约 31 族，EXPECTED 在案）；②契约/投影级跨 roadmap carrier（10 行 WI16 登记族，OA-1：证据形状与族计数不匹配）；③纯裁定零工件（WI16 四族 + amis-page out-of-scope，OA-2）。inventory 完备性：全 items 路径分布复核（src/build target/_tmp 规则 5515/5410 恒等；10925 = 族和恒等）；gen-inventory caliber 的 `_vfs` 段规则探针：inventory 实为 src/build 双段全收（10925 项无一在 `_vfs` 专属规则下被滤——样点 `nop/ai/...`、`test/lint/...` 均在案），pin 后上游新增文件风险由 check-inventory exit 3（pinnedCommit drift）fail-closed 承载，watch 与 F-4 同 carrier。

### 3.4 流程漂移 + 冻结面——verified clean

- `check-plan-receipt-format docs/plans/nop-model-compat` → 13/13，0 malformed（本审计实跑）；WI17 `plan-status --check` → delivery-ready。
- 冻结面 git log 抽检（WI13/WI14/WI9 三计划 + WI8 报告 + suite 镜像）：交付后零正文改写；WI14 的 receipt-grammar 修正在交付 commit 之前，序列合法。WI8 Deep Audit Record 回执 findings=4 与报告 F-1–F-4 恒等。
- actor 身份 spot-check（WI15/WI17 Independence/receipt 面）：四 actor 套（planner/reviewer/executor/fix-auditor）逐计划前缀互异，排除清单具名全部前序集；`mwi15-1-N` 系 exec run-id 非 actor，无同人多名的实锤。

## 4. RAW（决定性证据 verbatim）

### RAW-1 跨 roadmap carrier 证据形状 spot-check（本审计亲读三计划原文）

```
sr WI4 plan L17 DELTA③：「内置模型资源全量对账投影——`...app.action-auth.xml` +
  `app.data-auth.xml`、`...nop-auth.action-auth.xml` + `_nop-auth.action-auth.xml`
  （资源名/维度闭集，fail-closed）」            ← 4 个具名资源 vs inventory 134+82=216 path items
db WI1 plan L17-19：dialect 21 = 18 生产 + 3 测试逐文件 ✓（与族 src 21 恒等——此行无 gap）
engine WI1 plan L17：「tree 12 + matrix 13 = 25 test 块」契约面，零 rule 语料加载向量
inventory 独立重算：rule 500 / task 319 / xwf 170 / stream 102 / action-auth 134 /
  data-auth 82 / migration 254 / sql-lib 37 / record-mappings 9 / dialect 42
全树 grep：无 EXPECTED_RULE|TASK|XWF|STREAM|AUTH|MIGRATION|SQLLIB corpus 载体
```

### RAW-2 清单恒等重算（node 直读，不经派生面）

```
total 10925 | families 49 | pin 8d1d72abfe… | src/build 5515/5410 | 族和==total true
31/31 EXPECTED_*_COUNT == live family counts（逐族对照表见 §3.1）
漂移实锤：roadmap baseline 行 xmeta 1028/beans 529/xdef 358/xpl 191/xwf 168/xml-model 582
          vs live 1033/506/368/190/170/581
```

### RAW-3 门禁实跑（2026-12-31 本审计）

```
node tools/check-plan-receipt-format.mjs docs/plans/nop-model-compat
→ Scanned 13 plan file(s); 0 malformed
node tools/plan-status.mjs --check docs/plans/nop-model-compat/2026-12-31-13900-wi17-…plan.md
→ delivery-ready
git status --porcelain → (empty)
```

## 5. Verdict

**findings 9**（P0 0 / P1 2 / P3 3 中 P1×2 未经裁定）→ **needs revision**：OA-1/OA-2 必须由 WI11 逐条消费（裁定或补证据二选一，不许静默降级）；OA-3–OA-6 P2 全部带 carrier WI11；OA-7–OA-9 P3 已按规则路由。清单/哈希/守卫/冻结面/流程面本身零新缺陷——WI8 的结构化清单在这些面上是可靠的；本审计的增量全部在「登记/标签 ↔ 证据形状」的语义一致性层，正是结构化清单的盲区。

残余 watchfulness：① parity 换钉批次落地时，OA-8 的旧署名锚与 31 个 EXPECTED 常量需级联复测；② WI16 四族/10 行若走「显式登记≠覆盖裁定」路线，裁定必须落在 roadmap 或需求单权威面（不得只进冻结计划）；③ support-matrix recorder-nop note 携带另一 pin（820abc8e/11168）属 parity 通道自有 inventory，与本 roadmap 8d1d72abfe/10925 并存合法，但换钉批次应一次说清两 inventory 的 pin 关系。

---

报告冻结。findings 处置状态只存在于各自 carrier（OA-1–OA-7 → WI11；OA-8 → parity 换钉批次既有 carrier；OA-9 随 OA-2），本报告不做后续状态维护。
