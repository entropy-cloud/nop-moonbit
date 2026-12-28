# WI32 跨层依赖/契约一致性对账记录（nop-engines-formats）

- 日期：2026-12-29 03:00（Asia/Shanghai）
- 审计者：nef32-dep-auditor（冷启动独立；非 nef1-nef31 任一角色、非 lead）
- HEAD：`ec025011a2c52e263ef979c184f0af730e3bce3a`（亲验 `git log -1`）
- 范围：本 roadmap 交付的 22 个 module（§6.5 引擎 15 + §6.6 格式 7）的 `moon.mod` 声明边 vs 每 `moon.pkg` 实际 import 边，对账 module map §6（对账点=§6.5/§6.6 deps 列，WI26 口径「deps 列 = moon.mod 声明边；包级零消费的边行内标『声明未消费（理由）』」）；嵌套 `examples/nop-report` 闭包；根 `moon.work` 成员完整性。
- 方法：逐 module 读 `moon.mod` import 块 + `find <module> -name moon.pkg` 全量 grep `entropy-cloud` 与外部库行；零消费声明逐包复 grep（MoonBit 源码 import 只经 `moon.pkg`，pkg 零行即包级零消费证成）。

## 结论（findings-first）

- **Verdict：pass（全部 22 行对账吻合，仅 1 处 MINOR map 行标注歧义，本 WI 内直接修齐）**。
- **F-1（MINOR，已修，载体=本 WI 直接编辑 module map §6.5 nop-report 行）**：nop-report deps 列把 `nop-record`/`nop-excel`/`nop-pdf`/`nop-ooxml` 列入依赖枚举且仅写「闭面零消费」，未明示这四者在 `modules/nop-report/moon.mod` **未声明**（moon.mod 实际仅声明 nop-core + nop-xlang）——按 WI26 口径「deps 列 = moon.mod 声明边」读会误判为 declared-unconsumed；narrowing 实态在 module README L61-65 有登记（亲验）。修法：deps 行内补「moon.mod 未声明」字样（本轮 diff，map 行唯一触碰点）。非 P 级 finding：不属代码/manifest 缺陷，moon.mod 无需改动。
- **代码/moon.mod 侧 findings：0 条**——22 个 module 的 `moon.mod` 声明边与地图行逐一吻合；无 moon.pkg import 未被 moon.mod 声明的「未声明层边」；无 stale 的 declared-unconsumed 标记（14 个零消费声明全部复 grep 证成）；无外部依赖偏差（22 个 moon.mod 均零 `moonbit-community`/非 stdlib 外部 import，与 §6.5/§6.6 行「无外部依赖」一致）。
- 契约面：格式 module（record-codec/excel/ooxml/pdf/svg/markdown-ext）与地图行口径一致——**不**消费 `nop-record/model`/`nop-core` faces（全部包级零 import，faces 为包内投影/注入闭包承载），即地图「声明未消费」标记如实；唯一直实消费链为 `examples/nop-report`（rule→record→report→excel→pdf，见 §3）。

## 1. Per-module 对账表（declared = moon.mod 声明边；actual = moon.pkg 实际 import 边；map = §6.5/§6.6 deps 列）

| # | module | declared（moon.mod） | actual（moon.pkg 跨 module import） | map 行 | verdict |
| --- | --- | --- | --- | --- | --- |
| 1 | nop-rule | core, xlang | tree→core/value, xlang；matrix→core/value | core, xlang（实消费注记） | OK |
| 2 | nop-wf | core, xlang | exec→core/value, xlang | core, xlang（实消费注记） | OK |
| 3 | nop-task | core, xlang | exec→core/value, xlang | core, xlang | OK |
| 4 | nop-job | core | 零（cron/exec 仅 intra） | core 声明未消费（标记在行） | OK |
| 5 | nop-batch | core | 零（shard/chk 仅 intra） | core 声明未消费（标记在行） | OK |
| 6 | nop-retry | 无 import 块 | 零 | 「无」（WI6 registered deviation） | OK |
| 7 | nop-tcc | core | 零（exec 仅 intra） | core 声明未消费（标记在行） | OK |
| 8 | nop-sys | core | 零 | core 声明未消费（标记在行） | OK |
| 9 | nop-dyn | core, xdefs | 零（val 仅 intra） | core, xdefs（WI13 实态零 import 已登记） | OK |
| 10 | nop-metadata | core, eql | 零 | core, eql（WI14 实态零 import 已登记） | OK |
| 11 | nop-stream | core | 零（normalize 仅 intra） | core（WI15 实态零 import 已登记） | OK |
| 12 | nop-datav | core | 零 | core（WI16 实态零 import 已登记） | OK |
| 13 | nop-file | core | 零 | core（WI17 实态零 import 已登记） | OK |
| 14 | nop-credential | core | 零 | core（WI18 实态零 import 已登记） | OK |
| 15 | nop-record | core, xlang | 零（mapping 仅 intra model） | core, xlang（WI23 实态零 import 已登记） | OK |
| 16 | nop-record-codec | core, record | 零 | core, record（WI24 实态零 import 已登记） | OK |
| 17 | nop-excel | core, record | 零 | core, record（WI25 实态零 import 已登记） | OK |
| 18 | nop-ooxml | core | 零 | core（WI26 实态零 import 已登记） | OK |
| 19 | nop-pdf | core | 零 | core（WI27 实态零 import 已登记） | OK |
| 20 | nop-svg | core | 零 | core（WI28 实态零 import 已登记） | OK |
| 21 | nop-markdown-ext | core | 零 | core（WI29 实态零 import 已登记） | OK |
| 22 | nop-report | core, xlang | 零（单包） | core, xlang（WI30 实消费语义投影零 package import 已登记）+ record/excel/pdf/ooxml narrowing（F-1 修齐「moon.mod 未声明」明示） | OK（F-1 已修） |

计数：rows checked 22 / ok 21 / fixed-in-map 1（nop-report 标注） / code-or-manifest findings 0。

## 2. 声明未消费标记复 grep（14 处零消费声明，逐包证成）

`grep -H 'entropy-cloud' <module>/**/moon.pkg` 对 job/batch/retry/tcc/sys/dyn/metadata/stream/datav/file/credential/record/record-codec/excel/ooxml/pdf/svg/markdown-ext/report 逐包执行：除 intra-module import（如 `entropy-cloud/nop-<self>/<pkg>`）外零跨 module 行 → 各地图行「声明未消费/零 import」标记全部如实，无 stale。nop-retry `moon.mod` 无 import 块 =「无」行如实。

## 3. 嵌套 `examples/nop-report` 闭包

- `moon.work` 成员：`.` + core/xlang/rule/record/report/excel/pdf（7 module，亲验）。
- `moon.mod` import 与成员一一对应（7 边全声明）。
- 传递闭包完整：rule→{core,xlang}✓、record→{core,xlang}✓、report→{core,xlang}✓、excel→{core,record}✓（record 在成员内）、pdf→{core}✓ → **闭包完备，无缺失成员**。
- `src/slice` moon.pkg 实际 import（core/value, excel, pdf, record/mapping+model, report, rule/tree）全部落在成员集内，无越闭包边。

## 4. 根 `moon.work` 完整性

- 成员总数 62 = `.` + 61 `modules/` 条目；`ls modules | wc -l` = 61，逐一对应 → **无缺失/多余成员**。

## 5. 跨层契约检查（第 3 项方法）

- 未声明层边扫描：22 module 全部 moon.pkg 的跨 module import ∈ 各自 moon.mod import 集（逐行比对，§1 表 actual 列）→ **零未声明边**。
- 格式 module 对 nop-record/nop-core faces 的消费：地图行口径为「包内投影/注入承载、包级零 import」——实测 record-codec/excel/ooxml/pdf/svg/markdown-ext 六 module 零跨 module import，与地图一致（ nop-record 的 mapping 求值器为注入闭包、README 在案）。
- 实消费链仅示例层：`examples/nop-report/src/slice` 五 module 消费链与地图 §6.5 nop-report 行 narrowing 叙事一致。

## 6. 本 WI 触碰面

- `docs/architecture/nop-moonbit-module-map.md` §6.5 nop-report 行 deps 标注修齐（F-1）。
- 本记录、roadmap WI32 勾选 + Deep Audit Record 行、`docs/logs/2026/12-28.md` WI32 节。
- 零代码/manifest 改动；未 commit（交付归 coordinator）。
