# WI8 · 依赖对账与状态更新记录（nop-ai-toolchain 六 module + 示例）

- Who: wi8-recon-auditor，冷启动独立对账审计（非本 roadmap 任一 WI 执行者/审核者、非 lead、非 wi26-recon-auditor）
- When: 2026-12-28（Asia/Shanghai）
- Scope: `modules/{nop-codec, nop-http, nop-duckdb, nop-jq, nop-code, nop-ai}` + `examples/nop-ai-toolchain`；只读探针 + 本记录；不改 module 文件与 module map（行编辑交 coordinator）
- Method: 逐 `moon.mod` import × 逐 `moon.pkg` import × 逐 `.mbt` `@alias.` 使用计数机械对账（alias = import 路径末段或显式 `@name`；计数为逐行出现次数，含 `*_test.mbt`/`*_wbtest.mbt`，单列注明）；对照 `docs/architecture/nop-moonbit-module-map.md` §6.7 规划依赖列与 WI26 建立的 deps 列口径（§6 导语规则行：列 = moon.mod 声明边；包级零消费的边行内标「声明未消费（理由）」；README 披露以表行为权威对账点）。self-import（同 module 包间）不计入模块间边。
- Precedent: `docs/audits/2026/2026-12-28-1600-wi26-deps-reconciliation.md`（口径与行编辑格式沿用）。

## 1. 实测边表（moon.mod 声明 → 包级真实消费）

判定口径同 WI26：**实消费** = 至少一个包的 `moon.pkg` import 该模块某包且 `.mbt` 有 `@alias.` 使用；**声明未消费** = `moon.mod` 有 import 但全部包级零使用。

| Module | moon.mod 声明（nop 边） | 实消费边（证据：@alias 使用计数） | 声明未消费边 | vs §6.7 规划依赖 |
| --- | --- | --- | --- | --- |
| nop-codec | core | —（frames→prims 为 intra-module；`@prims` 21 处全在 frames 包：contract.mbt 16 + contract_wbtest.mbt 5） | **core**（README L20-22 披露在案） | ⚠️偏差（声明>规划）：规划行 deps = **「—」**，但 moon.mod 声明 nop-core 边且包级零消费——§6.7 唯一未按 WI26 口径标注的新行 |
| nop-http | core, codec | codec/prims(1，transfer/checksum.mbt)；`@model` 4 处为 intra-module（transfer→model） | **core**（README L26-31 披露在案） | ✅一致（行已带「声明未消费」标注 + nop-codec 偏差裁决登记；实测确认在位） |
| nop-duckdb | core | —（sqlgen 零 import、tabular 仅 debug） | **core**（README L65-67 偏差登记在案） | ✅一致（行已带偏差裁决标注：实仅 import nop-core；实测确认在位） |
| nop-jq | core, serialization | core/value(353：eval 336 + syntax 17，含测试)，serialization/json(2，eval builtins/eval.mbt 各 1) | — | ✅一致（owner 行 nop-core+nop-serialization 双边实消费确认——候选疑点排除） |
| nop-code | core, graph, xlang, xpl | graph/algo(3)+graph/core(7)（analysis.mbt），xlang(30：calladapt 4 + index 2 + index_test 24)，xpl/parse(2，calladapt.mbt)；`@index` 为 intra-module | **core**（README L41 WI26 口径披露在案） | ✅一致（行已带「声明未消费」标注；xlang/xpl 新增实边与行记载四方一致） |
| nop-ai | core | core/value(9：tool.mbt 1 + contract_wbtest 8)；gateway 包零 import | — | ✅一致（行已带偏差裁决标注：serialization/xlang 不 import；实测确认在位） |
| examples/nop-ai-toolchain | core, code, jq, ai, serialization, codec, http（7 边） | 全 7 边实消费（slice 包：core/value 46 + code/index 17 + code/analysis 6 + ai/contract 14 + ai/gateway 5 + serialization/json 2 + codec/prims 4 + http/model 3；jq 经 `for "test"` import：eval 6 + syntax 1，全在 slice_test.mbt） | — | （示例非 §6 行）✅依赖/消费面全对齐；嵌套独立 workspace 形态与 nop-kernel 先例同形 |

汇总：**对账 7 面（6 module + 示例），✅ 5，⚠️ 1（nop-codec）+ 示例面全对齐**。方向统计：边级偏差 1 = 声明>消费且>规划行记载（nop-codec→core）；其余 4 个已裁决标注行（http/duckdb/code/ai）与 jq 双边均为「规划行（含行内标注）= moon.mod 声明 = 包级消费」三方一致，WI8 实测复核在位。

## 2. 逐行裁决

- ✅ nop-http：owner 行裁决（nop-core 声明未消费预留 + nop-codec 替代 nop-serialization）与实测完全一致——`@prims` 仅 1 处（checksum.mbt hex 面），nop-core 两包零 import。WI2 偏差裁决在位。
- ✅ nop-duckdb：owner 行偏差裁决标注（实仅 import nop-core）与实测一致——sqlgen/tabular 零 nop import。WI3 裁决⑤在位。
- ✅ nop-jq：`nop-core/value` 353 处 + `nop-serialization/json` 2 处双边实消费，owner 行无需改动。JSON codec 仅 builtins/eval 两处出入文本（值域本体是 nop-core Value）——消费薄但真实，不属「声明未消费」。
- ✅ nop-code：owner 行已按 WI26 口径标注 nop-core 声明未消费；graph/algo+core、xlang、xpl/parse 均实消费（xlang 24 处在测试，主面 calladapt 4 + index 2）。四方一致。
- ✅ nop-ai：owner 行偏差裁决标注（serialization/xlang 不 import，唯一消费点 = contract 包 parameters 的 nop-core Value）与实测一致——`@value` 9 处全在 contract 包，gateway 零 import。WI5 裁决在位。
- ⚠️ nop-codec：**方向是声明>规划**（WI26 家族的反向变体之一：规划行写「—」零依赖，但 moon.mod 实际声明了 nop-core 边，且包级零消费——比 plugin→serialization 的「漏记实边」更轻：该边连消费都没有）。属 §6.7 唯一未落 WI26 deps 列口径的新行。修法二选一（coordinator 裁决）：(a) 保留 moon.mod import 作预留边，规划行补标注（推荐，与 vfs/security/ioc 先例同形，README 已披露）；(b) 删 moon.mod import 归零依赖（需改 module 文件，超出本审只读范围）。
- ✅ example：非 §6 行，7 声明边全实消费（jq 面为 test-only import，冒烟职责所在，不算偏差）；嵌套独立 module（root moon.work 不含）与 nop-kernel/registry 先例同形，map 无需行。

## 3. WI26 规则行适用性复核

§6 导语 deps 列口径规则行对本批 6 行**全部可干净适用**：4 行（http/duckdb/code/ai）已按口径行内标注并经本次实测确认；jq 双边实消费无标记需求；唯一缺口是 nop-codec 行（规划「—」但实存声明未消费边）——规则行本身无需修改，补齐该行标注即闭合。

README 披露收敛复核（WI26 F-5 单点引用口径）：`modules/nop-http/README.mbt.md` L26-31、`modules/nop-code/README.mbt.md` L41、`modules/nop-ai/README.mbt.md` L23-30、`modules/nop-duckdb/README.mbt.md` L65-67 仍在各自复述偏差理由正文，仅 nop-http L29 与 nop-duckdb L65 显式指向 map 行。建议 coordinator 在后续文档轮把 4 处披露句收敛为「权威对账点 = module map §6.7 行标注」单点引用（非阻塞，事实已单点落位 map 行）。

## 4. 推荐的 module map 精确行编辑（paste-ready，coordinator 应用）

§6.7 仅 1 行：

| 行 | 现 deps 列 | 改为 |
| --- | --- | --- |
| nop-codec | `—` | `nop-core（声明未消费——两包零消费其面，预留边；WI8 对账实测登记）` |

（可选同步：该行依据/状态列末尾追加「；WI8 依赖对账 ✅（报告 docs/audits/2026/2026-12-28-1900-wi8-ai-toolchain-deps-reconciliation.md）」；http/duckdb/jq/code/ai 五行无需改动。）

## 5. Paste-ready 载体记录

### A. Roadmap WI8 回执行（lead 应用）

`- 2026-12-28：WI8 依赖对账（wi8-recon-auditor 冷启动独立，非本 roadmap 任一 WI 执行者/前审者、非 lead；报告 docs/audits/2026/2026-12-28-1900-wi8-ai-toolchain-deps-reconciliation.md）7 面（6 module + examples/nop-ai-toolchain）moon.mod×moon.pkg×@alias 使用机械对账：✅5 / ⚠️1；边级偏差 1 = nop-codec→core 声明未消费且规划行「—」漏记（paste-ready 行编辑已交 coordinator，本审不改 module map）；已裁决标注行 4（http/duckdb/code/ai）+ jq 双边实消费三方一致复核在位；示例 7 声明边全实消费、嵌套 workspace 同形先例；WI26 deps 列口径规则行对新行全部适用，README 披露收敛 4 处建议留后续文档轮。报告冻结。`

### B. 已验证状态更新（供 coordinator 核签）

- `modules/nop-codec`：deps 边 nop-core 声明未消费（见 §4 行编辑）；其余状态不变。
- `modules/nop-http` / `nop-duckdb` / `nop-jq` / `nop-code` / `nop-ai`：依赖面经 WI8 独立复核，状态可标记为已验证（各自 owner 行无需改动）。
- `examples/nop-ai-toolchain`：7 依赖边全实消费，示例状态可标记为已验证。

## 6. Provenance

- 探针（只读）：逐 module `moon.mod` import 提取；`modules/*/src/**/moon.pkg` 与 `examples/nop-ai-toolchain/src/**/moon.pkg`（剔除 `_build`/`.mooncakes`）import + 显式别名解析；逐包 `.mbt` `@alias.` 正则计数（self-import 单列、test/wbtest 单列）。未跑 `moon` 命令（对账为静态源面，本审未改动任何可编译面）。
- 交叉引用：WI26 对账先例（口径继承）、WI2 偏差裁决（http/ai/duckdb README 登记）、WI5（nop-code 声明未消费披露）、各 module README.mbt.md 依赖节。
