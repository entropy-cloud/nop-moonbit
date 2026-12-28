# WI26 · 依赖对账与状态更新记录（跨层依赖/契约一致性检查）

- Who: wi26-recon-auditor，冷启动独立对账审计（非 wi*kr/wiNN 执行者/审核者、非 lead）
- When: 2026-12-28（Asia/Shanghai）
- Scope: 16 个已交付 module（§6.1/§6.2 已提升行）+ `examples/nop-kernel`；只读探针 + 本记录；不改 module 文件与 module map
- Method: 逐 `moon.mod` import × 逐 `moon.pkg` import × 逐 `.mbt` `@alias.` 使用计数机械对账（alias = import 路径末段或显式 `@name`）；对照 `docs/architecture/nop-moonbit-module-map.md` §6.1/§6.2 规划依赖列。self-import（同 module 包间）不计入模块间边。
- 输入 findings: WI11 F-3（nop-core error 域规范无 owner）、F-5（声明未消费披露×README vs module map 权威面错位）；WI17 F-2/F-3 已修结（xdefs 行提升+deps、codegen deps 列——本次实测确认在位）。

## 1. 实测边表（moon.mod 声明 → 包级真实消费）

判定口径：**实消费** = 至少一个包的 `moon.pkg` import 该模块某包且 `.mbt` 有 `@alias.` 使用；**声明未消费** = `moon.mod` 有 import 但全部包级零使用。

| Module | moon.mod 声明（nop 边） | 实消费边（证据：@alias 使用计数） | 声明未消费边 | vs §6 规划依赖 |
| --- | --- | --- | --- | --- |
| nop-xdefs | core, serialization, validate | core/value(29), serialization/xml(67), validate/error(19) | — | ✅一致（三边全实消费） |
| nop-serialization | core | core/value(223, 五包) | — | ✅一致 |
| nop-vfs | core | —（五包仅 self-import path/store/delta/tenant） | **core** | ⚠️偏差（声明>消费） |
| nop-cache | core | core/value(98, 三包) | — | ✅一致 |
| nop-codegen | core, serialization, xdefs, validate | core/value(97), serialization/xml(5), xdefs/check+model+parse(16), validate/error(1) | — | ✅一致（WI17 F-3 deps 列修正确认） |
| nop-graph | — | —（algo/path 仅 self core） | — | ✅一致（规划「—」） |
| nop-dataset | core | core/value(243, 四包) | — | ✅一致 |
| nop-jpath | core, serialization | core/value(257) | **serialization**（README 披露「伴生依赖，保行一致」） | ⚠️偏差（声明>消费，serialization 一边） |
| nop-validate | core | core/error(10)+core/value(171) | — | ✅一致（含 nop-core **error 包**实消费——见 §4 F-3） |
| nop-xpl | core, serialization, xlang, codegen | core/value(68), serialization/xml(41), xlang(3+84+9), codegen/render(13) | — | ✅一致（WI15 codegen 边实消费确认） |
| nop-xpath | core, serialization, xlang | core/value(72), serialization/xml(100), xlang(66) | — | ✅一致 |
| nop-ioc | core, xdefs | core/value(28) | **xdefs**（README 披露「声明导入面」） | ⚠️偏差（声明>消费，WI21 偏差①确认） |
| nop-config | core, serialization | core/value(171), serialization/json(3) | — | ✅一致 |
| nop-plugin | core, state-machine, ioc, serialization | core/value(15), ioc/registry(2), serialization/xml(4) | **state-machine**（README 披露） | ⚠️×2：声明>消费（state-machine，WI23 偏差②确认）+ **规划行缺 serialization 实边** |
| nop-boot | core, ioc, config, plugin | core/value(7), ioc/meta+registry(31), config/source+dyn(11), plugin/sm+defn+eff(12) | — | ✅一致 |
| nop-security | core | —（keys/cert/sig 仅 self-import） | **core**（README 披露） | ⚠️偏差（声明>消费） |
| examples/nop-kernel | core, config, ioc, plugin, serialization, validate, xdefs, boot | 全部实消费（kernel: boot/app 24, config/source 12, core/value 7, ioc 19, plugin/sm 2；smokes: config 3, core 2, serialization 6, validate/error 2, xdefs 16） | — | （示例非 §6 行；规划/依赖面全对齐） |

汇总：**对账 17 面，✅ 11，⚠️ 5（6 处边级偏差）**。方向统计：声明>消费 5 边（vfs→core、jpath→serialization、security→core、ioc→xdefs、plugin→state-machine）；消费>规划行记载 1 边（plugin→serialization：moon.mod 有声明且实消费，但 §6.2 规划依赖列漏记——WI17 F-2「消费多于 deps 记载」反向漂移同族，本审首次在 §6.2 复核到）。

## 2. 逐行裁决

- ✅ 11 行：§6.1 nop-xdefs / nop-serialization / nop-cache / nop-codegen / nop-graph / nop-dataset / nop-validate / nop-xpl / nop-xpath；§6.2 nop-config / nop-boot。规划依赖列与 moon.mod 声明、包级消费三方一致，无需改动。
- ⚠️ nop-vfs：`nop-core` 名义边。改法见 §3 裁决（保留边 + 行内标「声明未消费」）。
- ⚠️ nop-jpath：`nop-serialization` 名义边（`nop-core` 实消费）。同上。
- ⚠️ nop-security：`nop-core` 名义边。同上。
- ⚠️ nop-ioc（WI21 偏差①确认）：`nop-xdefs` 名义边，语义是 bean XML 模型族对接 WI 的 xdef 校验前置——属**前置声明**，保留 + 标注。
- ⚠️ nop-plugin（WI23 偏差②确认）：双偏差。`nop-state-machine` 名义边（六态为专用单层机，非数据驱动 StateTable——该边**无对接 WI 前景**，属规划误配，建议标注为待收敛/复核项）；`nop-serialization` 实消费边漏记（defn 包 `@xml` 4 处，plugin.xdef XNode 解析），deps 列须补。

## 3. F-5 裁决：权威面 vs 披露面

**裁决：module map §6 deps 行为权威对账点，行内显式标「声明未消费」；README 披露句保留但收敛为指向 module map 行的单点引用（不再各自复述理由全文）。**

理由：5 处名义边全部有正当的**前置声明**语义（对接 WI 前置或图谱一致性保留），删除 import 会破坏 WI21/23 记录的规划语义并需改 moon.mod（超出本 WI 只读范围且非必要）；而「声明未消费」这一事实当前活在 6 个 surface（module map 行×5 隐含 + README×5 披露），权威面（map）反而无标记——方向反了。行内加标记后，事实的单点权威落位，README 句子降级为「见 module map §6.x 行标注」。

## 4. F-3 裁决：nop-core error 域规范 owner 落点

**现状复核**：`grep "error 域规范" modules/*/src` 仍命中 serialization 五包 + vfs path；`modules/nop-core/src/error/` 仅 error.mbt + moon.pkg + mbti，无 README、无规范文本；docs/architecture 无跨模块错误契约面（naming doc 仅一行「错误类型用 `*Error`/`suberror`」）。缺口在案。

**裁决：最小正确载体 = `docs/issues/` 新记录（ISS-0047，paste-ready 见 §6-B），owner 落点裁决为 `docs/architecture/module-boundaries.md` 增设跨模块契约节（或 module map 新 §「错误域契约」二选一，由落地 WI 定）。**

理由：(a) 写规范本体是设计工作，超出 WI26 对账范围，不该在本审临时落一节残缺规范；(b) 该契约是**跨模块边界契约**（suberror 形态、raise 受检、ErrCtx 同形桥接被 6+ module 引用），归属 boundaries 契约面比 naming doc（单行约定）或 nop-core 包 README（代码面镜像）更符合「one fact, one surface」；(c) 无 issue 记录则缺口无 reopen trigger，违反规则 9。建议挂后续 WI（如 WI27 深审后的修复轮）落地规范文本。

## 5. 推荐的 module map 精确行编辑（paste-ready，coordinator 应用）

> 规则行（建议加在 §6 开头导语末尾）：「deps 列口径（WI26）：列 = `moon.mod` 声明边；包级零消费的边行内标『声明未消费（理由）』；README 披露以本表行为权威对账点。」

§6.1：

| 行 | 现规划依赖列 | 改为 |
| --- | --- | --- |
| nop-vfs | `nop-core` | `nop-core`、`nop-core`（**声明未消费**——五包零消费其面，WI10 披露；对接 WI 消费或立项复核时收敛）→ 实际写法：`nop-core（声明未消费——本期五包零消费其面）` |
| nop-jpath | `nop-core`、`nop-serialization` | `nop-core`、`nop-serialization（声明未消费——伴生依赖，包级零消费）` |

§6.2：

| 行 | 现规划依赖列 | 改为 |
| --- | --- | --- |
| nop-ioc | `nop-core`、`nop-xdefs` | `nop-core`、`nop-xdefs（声明未消费——bean XML 模型族对接 WI 的 xdef 校验前置）` |
| nop-plugin | `nop-core`、`nop-state-machine`、`nop-ioc` | `nop-core`、`nop-ioc`、`nop-serialization`、`nop-state-machine（声明未消费——六态为专用单层机，非数据驱动 StateTable；无对接前景，立项复核候选删除）`（serialization 为 WI26 实测新增实边：defn 包 @xml） |
| nop-security | `nop-core` | `nop-core（声明未消费——本期三包零消费其面）` |

同步收敛（README，5 处各一句）：`modules/nop-vfs/README.mbt.md`、`nop-jpath`（L3 括注）、`nop-security`（L39-40）、`nop-ioc`（L49）、`nop-plugin`（L64 行）——披露句改为「权威对账点 = module map §6.x 行『声明未消费』标注」，删除各自复述的保留理由正文。

## 6. Paste-ready 载体记录

### A. Roadmap WI26 回执行（lead 应用）

`- 2026-12-28：WI26 依赖对账（wi26-recon-auditor 冷启动独立，非执行者/前审者；报告 docs/audits/2026/2026-12-28-1600-wi26-deps-reconciliation.md）17 面（16 module + examples/nop-kernel）moon.mod×moon.pkg×@alias 使用机械对账：✅11 / ⚠️5；边级偏差 6 = 声明未消费 5（vfs→core、jpath→serialization、security→core、ioc→xdefs[WI21①]、plugin→state-machine[WI23②]）+ 规划行漏记实边 1（plugin→serialization）；F-5 裁决 = module map deps 行行内标「声明未消费」为权威面、README×5 收敛单点引用；F-3 裁决 = → docs/issues/ISS-0047（error 域规范 owner 缺口登记，落点建议 module-boundaries.md 契约节，挂后续 WI）；paste-ready 行编辑 5 行 + §6 导语规则行已交 coordinator（本审不改 module map）；实消费侧 11 行三方一致，WI17 F-2/F-3 修结复核在位。报告冻结。`

### B. docs/issues/ISS-0047（lead/修复轮应用）

`# ISS-0047: nop-core error 域规范无 owner 落点` / `open · 2026-12-28 · 来源：WI11 F-3 → WI26 对账裁决` / 正文要点：serialization 五包 + vfs path 引「域 suberror，nop-core error 域规范」，该规范不存在为可引用文本（nop-core error 包无 README、architecture 无契约节）；实际约定靠仿写传播。落地：module-boundaries.md 增跨模块错误契约节（或 module map 新节），载 suberror 形态/受检 raise/ErrCtx 同形桥接三条；reopen trigger = 新 module error 面与已传播约定漂移且无规范可对。

## 7. Provenance

- 探针（只读）：逐 module `moon.mod` import 提取；`modules/*/src/**/moon.pkg`（剔除 `_build`/`.mooncakes`）import+显式别名解析；逐包 `.mbt` `@alias.` 正则计数（self-import 单列）。未跑 `moon` 命令（对账为静态源面；WI9 已独立复跑全量门禁，本审未改动任何可编译面）。
- 交叉引用：WI9 F-1、WI10 披露修法、WI11 F-3/F-5、WI17 F-2/F-3、WI21 README L49、WI23 README L64。
