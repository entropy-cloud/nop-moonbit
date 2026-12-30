# nop-model-compat WI8 独立深度审核报告（全量清单 / 模型契约 / 生成物 / 工具通道）

- 日期：2026-12-31
- 审计者：mwi8-deep-auditor（冷启动独立，非 nmod1–nmod5 / model-wi6-* / mwi7-* / mwi13-* / mwi14-* / mwi15-* / mwi16-* / mwi17-* 任一 actor，非 lead）
- 审计对象：main @ `4a43348`（工作树 clean，`git status --porcelain` 空）
- Owner guide：`docs/age-guides/audit-execution.md`
- 审计范围：roadmap `nop-model-compat-roadmap.md` WI8 行全部复核面（清单全量性 / 哈希守卫 / 分类无漏项与边界不泄漏 / 跨 roadmap carrier 对账 / 模型面套件缺口登记 / erratum 链 / 冻结面）
- 权威清单口径：inventory 镜像 pin `8d1d72abfe`（**10925 items / 49 families / orm 162**，src 5515 + build 5410）——roadmap 行「11008 items」为 WI1 时代叙述面（见 F-1）
- 结论（verdict）：**pass**（P0 0 / P1 0；P2 2 + P3 2，全部带 carrier 或 watch 路由）

## 1. 结论

WI8 深度审核 **pass**。全部决定性门禁独立实跑：`check-inventory` exit 3（pinnedCommit drift，按裁定条件性收口，verbatim 在 §RAW）、`reconcile-model-families` exit 0、`check-model-hashes` exit 0、`check-orm-closure` exit 0、`check-digest-consistency` exit 0、tools 守卫测试 18/18 绿、runner 全量 native `2623 tests, 2621 passed, 0 failed, 2 unsupported`（合 WI17 后基线）、`modules/nop-xdefs` 全量 native 同绿。处置表 49 行三方恒等（审计者独立复算 0 失配）；kernel-cli [V] 锚两件 live 复现逐字吻合。finding 全部为叙述面/勘误类（P2 2 + P3 2），无行为面缺陷。

## 2. Findings

### F-1 — P2（erratum 类）：roadmap 叙述面残留 WI1 时代 pin-5b0e96ca 计数「11008 items」，勘误锚未覆盖全部实例

- **Anchor**：`docs/roadmaps/nop-model-compat-roadmap.md` 三处——目标行（L7「49 families、11008 items、162 个 `*.orm.xml`」）、Current Baseline（L53「固定 pin `5b0e96ca…` 的 inventory：11008 items」）、Framework/Platform Reuse（L46「固定 pin 清单（11008 items / …）」）。
- **Evidence**：inventory 镜像现值 `pinnedCommit 8d1d72abfe…`，items 10925（审计者独立计数，§RAW-2）。WI14 计划勘误锚（「WI1 行『11008 items』为叙述面偏差……本锚即为该行叙述面的勘误记录」）只具名覆盖 WI1 行；目标行 / Current Baseline / Framework 三处为同类叙述面残留，无逐处勘误锚。
- **Severity rationale**：P2——计数事实在 WI14 勘误锚 + inventory 镜像 + 处置表已权威订正（lesson 18 口径），无行为后果；但权威面（roadmap）仍有三处未锚定的旧值叙述，构成后读者误用风险。
- **Why-new**：与 WI14 勘误锚同根因，非重复立案——本 finding 只主张「锚覆盖面不全」这一增量。
- **Suggested carrier / Disposition**: → WI9

### F-2 — P2（erratum 类）：roadmap Current Baseline 对 suite 形态的现时态描述已漂移（「dsl surface 现仅四个 feature」「套件 v1.0.0」）

- **Anchor**：`docs/roadmaps/nop-model-compat-roadmap.md` L54（Current Baseline：「`nop-compat` 套件 v1.0.0 的 `cli:db-migration` 173 cases……`dsl` surface 现仅 xdef/xdsl/xmeta/xpl 四个 feature」）。
- **Evidence**：`suite.json` 现为 **v1.1.0**（parity WI4 batch-1，232 cases；commit `8212e73` re-pin），dsl feature 桶实测 8 个：xdef 5 / xdsl 5 / xmeta 2 / xpl 4 / xlang 2 / xt 4 / **orm 1 / api-model 1**（后者为 GAP 冻结形 carrier case）。`cli:db-migration` 173 与「尚无 dsl 全量加载/校验 case」两断言仍为真；漂移仅在「v1.0.0」「现仅四个 feature」两处现时态叙述。
- **Severity rationale**：P2——登记 ≠ 覆盖纪律未被破坏（两新 case 为冻结形快照，WI13 需求单 §1.3/§103 显式承认），但 roadmap 现时态叙述与 suite 权威面不一致。
- **Why-new**：WI13/WI14 勘误锚均未覆盖此行。
- **Suggested carrier / Disposition**: → WI9

### F-3 — P3（观察，无仓内缺陷）：委派简报面与仓内权威面两处计数出入

- **Anchor**：本报告 §3/§5 复核记录。
- **Evidence**：(a) 简报称 WI13 需求单「19 GAP rows」，实数 **20** 条唯一 `GAP-*` 行（ORM 6 + API-MODEL 8 + XMETA 5 + XDEF 1，逐行表 20 行）；(b) 简报称语料聚合「1427/1351/1300/1187-era」——WI16 五族聚合正确值 **1191**（6+105+2+24+1054），「1187」即 WI16 计划已闭环的「勘误之勘误」算术笔误锚，各 family group 权威聚合实测 2929（WI6 四族）/ 1300（WI14 六族）/ 1351（WI15 八族）/ 1427（WI17 十三族）。
- **Severity rationale**：P3——简报面误差，仓内权威面自洽且勘误链完整；纯记录性。
- **Why-new**：非仓内 finding。
- **Disposition**: 记录性观察，无 carrier（P3 nit，audit-execution.md 允许）。

### F-4 — P3（watch-only）：inventory 镜像 pin `8d1d72abfe` vs nopDir HEAD `cc59fa9a` 漂移（已裁定的 parity 换钉 carrier）

- **Anchor**：`check-inventory.mjs` exit 3（verbatim §RAW-1）；`check-model-hashes` 输出「nopDir HEAD cc59fa9a… (drifted from pin, zero src-subset drift)」。
- **Evidence**：漂移归属 nop-api-compat WI4 round-2 重钉；src 子集零字节漂移由 check-model-hashes 实证；WI14 Deferred 已立案「镜像 inventory + suiteDigest + runner 派生面全套换钉 = parity 通道批次 carrier」，含可触达 reopening event。
- **Severity rationale**：P3——按设计红（never silently recompute 守卫），carrier 已登记且可达，非新缺陷。
- **Why-new**：WI14/WI15/WI16/WI17 交付态同一事实，非新实例。
- **Disposition**: watch-only → 既有 parity 换钉批次 carrier（WI14 Deferred 立案），不另立。

## 3. 分项复核记录（scope 逐条）

### 3.1 清单全量性（Scope 1）——verified

- `check-inventory` exit 3 verbatim（§RAW-1）；`reconcile-model-families` exit 0：「49 families three-way aligned (items 10925 = src 5515 + build 5410)…inventory pin 8d1d72abfe」（§RAW-1）；`check-model-hashes` exit 0：5515 src sha256 全验，5410 build copies skipped（registered carrier parity-wi4），「zero src-subset drift」（§RAW-1）。
- **审计者独立重计**（不经任何派生面）：`nop-builtin-models.json` items **10925**、families **49**、`orm.xml` **162**、`dialectRegistry` **21**、族计数和 = 总数；src/build 按 target/_tmp 段规则重分 **5515 / 5410**（§RAW-2）。
- 处置表三方对账（**全 49 行，超出 ≥10 行抽检义务**）：`model_inventory_data.mbt` 49 行 vs inventory 独立重算 **0 失配**；declared 49/10925/5515/5410/162 与行和恒等；class 覆盖 full-load 48 + out-of-scope-carrier 1（amis-page）、generate 3（api/orm/xbiz）、eval 6（rule/stream/task/xjs/xrun/xwf）；零空 classes、零 inventory-only family；amis-page 三字段核符（classes `out-of-scope-carrier` / carrier `out-of-scope:amis-page` / owner §6 前端排除登记）——即 WI16 §5.2 目标形，核符非重写。
- 分类无漏项 fail-closed：runner 侧 `model_inventory_tests.mbt` 未知 family typed Err 测试在案（L132 起，4 个负例测试：unknown family / tampered declared sums / tampered per-family split / unknown class + wrong schema）；tools 侧 `model-family-guards.test.mjs` 双向 ghost（表→inventory、inventory→表、renamed family）+ build-copy 篡改负例，**18/18 绿实跑**（§RAW-3）。两守卫脚本同款双向 fail-closed 文案在案（reconcile L128/L130/L144）。

### 3.2 哈希守卫（Scope 2）——verified

- 5515 src items sha256 全验 exit 0（实跑）；tools 负例红路（missing src item exit 1、build copies never hash-asserted、drift 下仍红）在 `model-family-guards.test.mjs` 内实跑绿（负例断言即红路预期）。篡改负例四类（declared sums / per-family split / unknown class / wrong schema）在 runner wbtest 在案。
- inventory static-edge caliber（orm `x:extends`+dict 静态一跳边、传递闭包归加载器 record/verify）声明在 inventory `caliber` 字段与 roadmap WI2 行，口径一致；`check-orm-closure` exit 0（defaults face entities 349 / with-default-props 202 / slots 9，xdef contracts mounted，§RAW-4）。

### 3.3 契约 / 生成物 / 工具通道交付（Scope 3）——verified

- WI3：api family 4 项全量（inventory `api:4`，处置表 api 行 classes [full-load, generate]）；交付 commit `439c470`（「corpus-wide 4/4 validation」）。
- WI5：codegen 八家族契约向量在 `modules/nop-codegen/src/contract/`（contract.mbt + contract_test.mbt + pkg.generated.mbti，46 处契约/族锚引用）。
- WI7：`modules/nop-xdefs/src/check/model_tool_compat_wbtest.mbt` **恰 12 测试**（compat-validate v1–v3 / compat-reject r1–r4 / compat-diff d1–d3 / compat-gen-face g1–g2，四族形态）；等级诚实——kernel-cli 实跑锚标 `[V]`、ddl/diff 派生面显式 `[S]`（d1–d3 逐条声明「kernel-cli 零 diff 子命令」）、无 `[U]` 冒充。
- **live 锚复现（本审计亲测，§RAW-5）**：kernel-cli jar（@ nop-compat-migration 构建产物）validate 最小 orm.xml → **exit 1 + `[FAIL]` + `nop.err.core.component.unknown-model-file-type`（params fileType=orm.xml）**——与 v1 [V] 锚逐字吻合；真实语料 xlib（ai-coder.xlib）→ **exit 0 + `[OK]` + `Validation completed: All 1 file(s) passed.`**——与 v2 [V] 锚逐字吻合。ISS-0054 channel-gap（orm/xbiz `[OK]` validate = 人类批准点未批）冻结边界在 plan / 需求单 / §9 三面一致，零新 channel-gap 行。
- `modules/nop-xdefs` 全量 native 测试实跑绿（2623/2621 passed/0 failed/2 unsupported，§RAW-6）。

### 3.4 语料 harness（Scope 4）——verified

- 四 corpus wbtest EXPECTED_* 守卫 + 三方处置行恒等断言在案（xml/config/template/asset）；聚合数复核：WI6 四族 947+581+368+1033=**2929**、WI14 六族 311+252+506+108+99+24=**1300**、WI15 八族 190+282+173+461+63+6+28+148=**1351**、WI17 十三族（含 asset-other 633 / asset-txt 20 现值）=**1427**——与 inventory 逐族独立重算全部恒等。
- tamper-red 聚合测试块在四 corpus wbtest + inventory tests 均在案（grep 计数 5/6/11/8/2）；负例类（fail-closed 负锚、ghost 通道、未知 c: 标签）在案且随全量套件绿。
- 零生产代码改动主张：`git status --porcelain` 全树空（modules/ 无 diff @ HEAD 4a43348）。
- runner 全量 native 实跑：`Total tests: 2623, passed: 2621, failed: 0, unsupported: 2`（§RAW-6）——与 WI17 后基线 2623 native 恒合。

### 3.5 跨 roadmap carrier 对账完备（Scope 5）——verified

- 10 行「WI16 登记」逐行核符（§RAW-2 尾三行输出）：action-auth 134 / data-auth 82 → service-runtime **WI4 [x]**；dialect 42 / migration 254 → db-schema **WI1 [x] / WI3 [x]**；rule 500 / stream 102 / task 319 / xwf 170 → engine **WI1–WI4 全 [x]**；sql-lib 37 → orm **WI7 [x]**（登记唯一 carrier）；record-mappings 9 → dsl **WI8 [x]**（convert 往返，登记唯一 carrier）。九个被引 roadmap WI 逐一直读 checkbox 全勾（本节实读记录）。
- out-of-scope carrier：唯一 out-of-scope-carrier 行 = amis-page，carrier `out-of-scope:amis-page` 可达（nop-compatibility-scope §6 前端排除）。
- WI14/WI15/WI17-owned carriers：WI16 核心 exit 实证 **670/670 forward-booking 裁决 0 未决**（adopted 93 + boundary-attribution 346 + successor 231，WI16 计划 L291/L309 + 复审 L428 独立复算在案）；WI17 自有 NEW adjudications 独立裁定（asset-other 633 逐件 annex 在 WI17 计划）。全部 0 未决、reopening event 可达（F-4 parity 换钉批次）。

### 3.6 模型面套件缺口登记（Scope 6）——verified

- WI13 需求单 `docs/requirements/nop-model-dsl-surface-gap-requirements.md`：**20 条唯一 GAP 行**（简报「19」系简报面出入，F-3），§1 判定口径五条在案（覆盖以 active case 为准 / 登记≠覆盖 / channel-gap 冻结形 / inventory 唯一权威 @ 8d1d72abfe / 逐行 [V]/[S]）。
- suite 侧零 case 事实核符：dsl 桶实测 orm 1 / api-model 1（均为冻结形 carrier case）+ xdef 5 / xdsl 5 / xmeta 2 / xpl 4 / xlang 2 / xt 4；`dsl:orm` `[OK]` 形 0 例——需求单 GAP-ORM-01「仅 1 例冻结形、[OK] 形 0 例」与 suite.json 实态逐字一致；232 cases / suiteDigest 在案。
- 「登记 ≠ 覆盖」纪律：非 GAP 族（WI14/WI15/WI17 Deferred 项）在 corpus wbtest 内均为登记计数（EXPECTED_*_BUILD_COUNT 只登记不宣称）＋需求单 §1.2 逐行「不得视为已覆盖」；gap-registry 反映真实 suite 态（GAP 行与 suite 桶零矛盾）。

### 3.7 Erratum 链（Scope 7）——verified

- 重钉级联链完整：WI14 计划裁定 7（处置表 49 行 additive 再生 @ 8d1d72abfe + nopDir 字段对齐 + WI1 守卫字面再生 + WI6 语料再生级联，计划正文在案）；WI14 O-2 勘误锚覆盖 roadmap WI1 行「11008」叙述面（其余实例见 F-1）。
- §2.2/§2.3/§2.5 旧计数勘误锚三链在案：WI14（beans 529→506、1323→1300）、WI15（xpl 191→190、xlib 171→173、1350→1351，L30/L178）、WI17（1450→1427、asset-other 648→633、asset-txt 28→20）；slice owner doc `nop-compatibility-work-slicing.md` 旧值（11008/1450/1221/mapper 36）为历史叙述面，各节勘误锚分别覆盖。
- 「勘误之勘误」链（WI16）：§2.4 原文 1221（mapper 36 时代）→勘误 mapper 36→6/1221→1187（笔误）→执行期独立复算 **1191** 为正确值，链条 L289/L420 + 复审 L428 三面闭环，历史 prose 未回改（lesson 18 口径）。本审计独立复算 6+105+2+24+1054=1191 恒等。
- 权威面现值纪律：inventory 镜像、处置表、需求单、wbtest 字面全部携带 10925/8d1d72abfe 现值（本审计逐一实读）。

### 3.8 冻结面（Scope 8）——verified

- `check-digest-consistency` exit 0（「all digest/pin/branch references consistent」，§RAW-7）；suite v1.1.0（232 cases，suiteDigest 在案），只读镜像 `nop-compat/suite/` 近三次 commit 为 v1.1.0 re-pin（8212e73）与其前冻结记录，无本 roadmap 触碰。
- 计划体冻结抽检：WI3 / WI16 / WI17 三计划 `git log` 各自为 add-draft → receipt → 交付 commit 序列，交付后无正文改写 commit（§RAW-8）。
- roadmap 勾选态：WI1–WI7 + WI13–WI17 全 [x]，WI8–WI12 未勾（勾选归 coordinator，本审计零 roadmap 改动）。

## 4. Verdict

**pass** —— P0 0 / P1 0 / P2 2（F-1、F-2，均 erratum 类，carrier WI9）/ P3 2（F-3 观察、F-4 watch-only 既有 carrier）。门禁全绿、三方恒等、负例红路在案、live 锚复现、冻结面无篡改。

## RAW（决定性证据 verbatim）

### RAW-1 三门禁实跑（2026-12-31，本审计亲测）

```
=== check-inventory ===  (stderr 唯一输出行)
check-inventory: HEAD cc59fa9ab0484d3faea0dfe3242ea2e708196667 != pinnedCommit 8d1d72abfed097be5f79d31a076950ad9a54b8fc — regenerate the inventory at the new pin (never silently recompute)
exit=3

=== reconcile-model-families ===
[reconcile-model-families] ok: 49 families three-way aligned (items 10925 = src 5515 + build 5410); nopDir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration (read-only); build copies = registered carrier parity-wi4 (parity WI3 adjudication, not re-litigated); inventory pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc.
exit=0

=== check-model-hashes ===
[check-model-hashes] ok: 5515 src items sha256-verified against the inventory declaration (5410 build copies skipped — registered carrier parity-wi4); nopDir HEAD cc59fa9ab0484d3faea0dfe3242ea2e708196667 (drifted from pin, zero src-subset drift).
exit=0
```

（`--nop-dir /Volumes/data2/app/nop-entropy-wt/nop-compat-migration`，与 inventory 头 / 处置表 nopDir 字段一致。）

### RAW-2 审计者独立重计（node 直读 inventory + 处置表 JSON，不经派生面）

```
total items: 10925 | families: 49 | pinnedCommit: 8d1d72abfe… | dialectRegistry: 21 | orm.xml: 162
src/build (target/_tmp rule): 5515 / 5410 | family-sum==total: true
table rows: 49 | inventory families: 49 | count mismatches: 0 | inventory-only families: []
declared: {"families":49,"items":10925,"src":5515,"build":5410,"orm":162}
row sums total/src/build: 10925 5515 5410
class coverage: {"full-load":48,"out-of-scope-carrier":1,"generate":3,"eval":6}
out-of-scope rows: ["amis-page"] | rows with empty classes: []
WI16-登记 rows: [action-auth→service-runtime WI4, data-auth→service-runtime WI4, dialect→db WI1/WI3, migration→db WI1/WI3, record-mappings→dsl WI8（唯一 carrier）, rule→engine WI1–WI4, sql-lib→orm WI7（唯一 carrier）, stream→engine WI1–WI4, task→engine WI1–WI4, xwf→engine WI1–WI4]
WI16 五族独立复算: 6+105+2+24+1054 = 1191
```

### RAW-3 tools 守卫测试

```
node --test model-family-guards.test.mjs check-inventory.test.mjs
[info] tests 18 | [info] pass 18 | [info] fail 0
（含：missing src item exits 1 even under drift ✔ / build copies are never hash-asserted ✔ /
reconcile: unknown family in table fail-closed ✔ / renamed family fail-closed ✔ /
unknown family observed in items fail-closed ✔）
```

### RAW-4 check-orm-closure

```
[check-orm-closure] defaults face: entities 349 (with default-props 202, slots 9), column-default 0
[check-orm-closure] xdef contracts mounted: /nop/schema/orm/orm.xdef
exit=0
```

### RAW-5 kernel-cli live 锚复现（jar @ nop-compat-migration 构建产物，只读）

```
$ java -jar nop-kernel-cli-2.0.0-SNAPSHOT.jar validate in/app.orm.xml
exit=1
[FAIL] in/app.orm.xml
io.nop.api.core.exceptions.NopException: NopException[seq=1,status=-1,errorCode=nop.err.core.component.unknown-model-file-type,params={resourcePath=file:…/in/app.orm.xml, fileType=orm.xml},desc=未知的模型文件类型:orm.xml]

$ java -jar nop-kernel-cli-2.0.0-SNAPSHOT.jar validate in/<corpus xlib ai-coder.xlib>
exit=0
[OK] in/dingflow-tran.xlib
Validation completed: All 1 file(s) passed.
```

（与 `model_tool_compat_wbtest.mbt` v1/v2 [V] 锚逐字吻合；探针目录 /tmp/mwi8-probe，仓内零写入。）

### RAW-6 测试实跑

```
cd nop-compat/runner && moon test --target native
Total tests: 2623, passed: 2621, failed: 0, unsupported: 2.   (exit 0)
cd modules/nop-xdefs && moon test --target native
Total tests: 2623, passed: 2621, failed: 0, unsupported: 2.   (exit 0)
```

### RAW-7 digest 一致性

```
[check-digest-consistency] all digest/pin/branch references consistent.  (exit 0)
```

### RAW-8 计划体冻结抽检（git log --follow 头 3 行）

```
2026-12-29-7700-wi3…:  439c470 feat … WI3 | 7f59d13 docs(roadmap) tick engine WI4 | （仅交付期 commit）
2026-12-31-13200-wi16…: 67243ab docs(adjudication) … 670/670 closed | f446a5a fix dispatch grammar | a494ae0 add draft
2026-12-31-13900-wi17…: 2a03cb4 feat … (1427 items) | 074c33a round-1 pass receipt | 1d4d024 add draft
```

（各计划交付后无正文改写 commit。）

---

报告冻结。findings 处置状态只存在于各自 carrier（F-1/F-2 → WI9；F-4 → 既有 parity 换钉批次 carrier），本报告不做后续状态维护。
