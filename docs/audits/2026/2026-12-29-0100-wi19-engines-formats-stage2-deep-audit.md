# WI19 独立深度审核（阶段 2：累计 14 module）— nop-engines-formats

- 日期：2026-12-29（Asia/Shanghai，0100 档）· 审计者：nef19-deep-auditor（冷启动独立；非 nef1–nef18 任一 executor/reviewer/reverifier/closure-auditor，非其它 roadmap 审计者，非 lead）
- HEAD：`dfef487`（与预期一致）· 环境：`NOP_PG_LIVE_TESTS` unset · moon 0.1.20261207 · 上游探针仅只读
- 范围：规则/流程/任务 7（`nop-rule`/`nop-wf`/`nop-task`/`nop-job`/`nop-batch`/`nop-retry`/`nop-tcc`）+ 平台复用/数据 7（`nop-sys`/`nop-dyn`/`nop-metadata`/`nop-stream`/`nop-datav`/`nop-file`/`nop-credential`）+ 14 plan + module map §6.5 行 + guide 调研文档 + roadmap/log 证据口径
- 重点（相对 WI8 的新面）：跨模块契约（SHA-256 双实现、declared-unconsumed 形态一致性、error-face、探针钉/降级表全覆盖、payload fixed-point）
- 结论：**pass-with-findings（无 P0/P1；P2 ×1、P3 ×3）**

---

## Findings（按严重度，每条单一 carrier）

### P0
无。

### P1
无。

### P2

**F-1 module map §6.5 `nop-sys` 行（L189）是 14 行中唯一缺「已交付」状态与 WI11 declared-unconsumed 标记的交付行——本期 7 个平台/数据 module 的 6 个同侪行均有完整交付 cell（测试数/闭面摘要/WI 口径），唯 nop-sys 行仍停在「盘点」态：deps cell 只有裸 `nop-core`，status cell 只有 guide 指针 + 「盘点」。**
- 事实（实跑实读）：
  - `modules/nop-sys/moon.mod` 声明 `entropy-cloud/nop-core@0.1.0`；`src/sysm/moon.pkg`、`src/serial/moon.pkg` 均零 import；全包 `@core` 别名消费零命中——即 declared-unconsumed 实态成立，且 module README L53 已按 WI11 口径登记「本 module 两包纯逻辑面零 import」——map 行却未带该标记。
  - nop-sys 交付为真实存在：`src/{serial,sysm}` 两包 32 测试（机械 grep 实数），四后端绿（全树计数内含），plan `2026-12-28-3600-wi12-nop-sys-plan.md` delivery-ready——但 §6.5 行无「已交付 `modules/nop-sys`（32 测试…）」cell，与 L190–196（dyn/metadata/stream/datav/file/credential 六行完整交付摘要）不齐，也与 job/batch/tcc/retry 行（WI8 F-1 已修形）不齐。
- 影响：deps 单点对账面在 WI32 跨层对账时会再次踩到 nop-sys（lesson-11 族第三次实例：WI8 F-1 三行 → 本次 nop-sys 一行）；「已交付」状态面在 map 行缺位与「one fact, one surface」（状态权威=map）直接冲突。
- Carrier：本 roadmap WI20（修法：§6.5 nop-sys 一行——deps cell 补「声明未消费——两包实测零 import（WI11 口径登记，闭裁决 (f) 形）」；status cell 补「**已交付** `modules/nop-sys`（serial/sysm 两包 32 测试，四后端绿；{@var:options} 9 变量闭集模板渲染 + 序列段推进窗口 + Dict→DictOption + i18n 三元组 + Maker-Checker PENDING→APPROVED/REJECTED + SoD 守卫 + 锁租约/fencing 谓词；DB 原子分配/锁线程/资源加载/REST=宿主）；nop-engines-formats WI12」，与同侪行同形）。
- Why-new：WI8 阶段 1 审计的 F-1 清点对象是 WI2–WI7 交付行，WI12–WI18 六行在各自交付窗口同步更新，唯 WI12 交付时 map 行未同步（log L89 记「module map §6.5 行」为交付面之一，实际该行只落了盘点态；prior 报告/issue 无 nop-sys 行记录）。

### P3

**F-2 guide 调研文档「已交付指针」不对称（非漂移，非 stale claim）。**
- 事实：`remaining-modules.md` 已按 duckdb 先例带「已交付实现：…已落 `modules/nop-duckdb`（状态权威：module map §6.7）」指针注记；而 `reusable-modules.md`（覆盖 sys/dyn/metadata/file/credential/stream 交付面）与 `stream-engine.md`（nop-stream）通篇为上游调研面，无任何已交付 module 指针行，也未声明「状态权威在 module map §6.5」。实读未发现两文档含与交付现实矛盾的 stale 断言（无「未移植/计划中」类话术指已交付面）。
- 影响：弱——调研文档本以 Nop 上游为对象，状态权威在 map（one-fact-one-surface）；但 remaining-modules.md 先例已确立「调研文档带交付指针注记」的形态，三文档形态不齐构成 sibling-parity 缺口（WI8 F-4 预留的 checklist 项再次实例）。
- Carrier：WI复盘（WI31）裁决：要么给 reusable-modules.md / stream-engine.md 各补一行同形指针注记，要么显式登记「调研文档不带交付指针」为口径——二选一，不双记。
- Why-new：duckdb 指针注记先例属 remaining-modules.md 自身（prior 报告未对 reusable/stream 两文档做过交付指针清点）。

**F-3 nop-datav `compare_alert_threshold` 对程序化 NaN 输入 fail-silent（不可达路径，观察级）。**
- 事实：`num_cmp`（alert.mbt L27-37）经 Double `<`/`>` 比较两臂皆 false → 归 0，即 `NaN` 对任意值判「eq」。包内不可达：src/model 手写 JSON 数字解析（json.mbt L243-330）纯数字机械，不可能产出 NaN；上游 BigDecimal compareTo 无 NaN 语义，投影注册（README「Int64→Double 2^53 精确」降级登记）不涉 NaN。唯一入口=宿主以 `ADec(Double::NaN)` 程序化注入——无守卫、无测试钉定该行为。
- 影响：语义保真面无损（不可达）；若后续 WI 将 comparator 暴露给宿主直调面，NaN 判「eq」是静默错判。
- Carrier：登记即可（nop-datav README 降级表补一行「NaN/非有限输入未守卫——宿主侧禁注」或在 WI31 复盘随手补一个负例测试；不必单独 WI）。
- Why-new：WI16 plan/README 只登记了精度投影降级，未触及非有限值；prior 报告无此面。

**F-4 WI复盘 preview（14 module 全扫 + 抽查）：无行为变更项；lesson 候选裁决。**
- 实测：14 module src/ 全 grep 无 TODO/FIXME/未实现残留（命中均为 dead-letter 等业务词汇）；命名体系统一（INV-E*/INV-S*/INV-C*/INV-J*/INV-* 各 module 前缀 + `E*`/`DataError`/`CepError` suberror 形 + `errors.mbt` 独立文件形逐 module 一致）。
- SHA-256 双实现（nop-stream/src/model/sha256.mbt vs nop-file/src/model/sha256.mbt）：核心压缩体同构、上游一致；nop-file 侧为 **显式声明的先例移植**（文件头注释钉定「ported from nop-stream precedent @ WI15」+ README L66-67 同记 + FIPS 四向量测试两侧在案且向量集一致）+ 接口面按各自上游契约分叉（`sha256_hex(String)` vs `compute_file_hash(bytes)`；nop-file 复用 nop-stream 的 UTF-8 编码路径无必要）——**复制有据、无需抽公共包**（抽包将给两个 declared-unconsumed module 引入真消费边，违背 WI11 口径），本审裁决为豁免项。
- Lesson 候选：①「§6.5 行随交付同步」族第三次复发（WI8 F-1 三行 + 本次 nop-sys 一行）+ 调研文档指针不对称（F-2）——WI8 F-4 已将 sibling-parity 留为 WI复盘 checklist 一行；**本次复发强化其晋级理由**：建议 WI31 将「交付 WI 必须在交付窗口内同步 map 行 + README/plan/日志三面计数」升为 checklist 硬行，暂不晋独立 lesson/guard（lesson-11 已覆盖措辞面，缺的是同步时机面）。②lesson-10（payload fixed-point 续期流）：本审 14 plan `plan-status --check` 全 delivery-ready、无 payload 漂移复发——无晋级事由。③ISS-0045 探针钉：14/14 module README 均带 ISS-0045 path@commit 节（WI8 F-2 修复后在位）；ISS-0044 计数转录族：机械复数 14/14 与 map/plan 声明吻合（见下表），无复发。④ISS-0053（Array::sort 规避）：nop-stream 规避形在位（`insertion_sort` 包内排序 6 处消费点 + 显式移位守卫），nop-file 无排序合同面不需规避——口径未被两个新 module 违反。

---

## 全量门禁复跑（实跑 RAW，HEAD dfef487，NOP_PG_LIVE_TESTS unset）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` | exit 0（增量缓存 pass，"no work to do"——与 WI8 审计同口径） |
| `moon check --deny-warn --target all` | exit 0 |
| `moon fmt --check` | exit 0 |
| `moon test --target all` | wasm **1672**/1672 · wasm-gc **1633**（1629 passed + 4 unsupported）· js **1635**/1635 · native **1677**（1675 + 2 unsupported）——与预期逐位一致，零失败零回退 |
| `node tools/check-test-counts.mjs 1672,1633,1635,1677` | exit 0 |
| 成员级抽检（nop-stream、nop-credential，`cd modules/<m> && moon test --target all`） | 均走 moon.work 全树口径，四后端数值同上，全绿 |
| 机械 per-module 测试计数（grep `test "` 实数，全 14 module） | rule **25** / wf **28** / task **34** / job **13** / batch **35** / retry **13** / tcc **27** / sys **32** / dyn **18** / metadata **32** / stream **41** / datav **14** / file **12** / credential **22** = **346** ——与任务书基线及 map §6.5 各行声明逐条吻合 |
| age-docs 三检（check-doc-references / check-doc-timeliness / check-docs-garbled --blocking） | 全 exit 0（references 168 active docs / timeliness 64 docs / garbled 458 files 0 命中） |
| `check-log-order.mjs` | exit 0（日期组单调连续） |
| `check-plan-receipt-format.mjs docs/plans/nop-engines-formats` | **14 plans scanned · 14 Draft Review Record · 0 malformed** · exit 0 |
| `plan-status.mjs --check`（14 份逐份） | 全部 **delivery-ready**（Git payload check still required 提示为只读证明门，符合口径） |

## 跨模块契约复核（本期新重点）

- **探针钉覆盖**：14/14 module README 均带 ISS-0045 path@commit 契约来源节（含平台 7：sys/dyn/metadata/stream/datav/file/credential）——WI9 F-2 先例形无新缺口。
- **降级表/宿主边界覆盖**：14/14 module README 含宿主/降级表节（grep「降级/宿主」计数 6–17 行/module）；平台 7 的宿主面逐条为：DB 原子分配与锁线程（sys）、动态 ORM 运行时/租户缓存（dyn）、元数据存储/调度告警（metadata）、runtime/checkpoint/threads/backpressure（stream）、渲染/调度/存储服务（datav）、上传下载 IO/清理调度/流式分块哈希（file）、OAuth/令牌/KMS/存储（credential）——与 moon.mod description 及 map 行一致，无意外实现。
- **WI11 declared-unconsumed 形态一致性**：7 个声明 nop-core 的平台/数据 module 全部实测包级零 import（moon.pkg 无 import + `@alias` 零命中）；其中 6 个 map 行带 WI11 口径标记，**nop-sys 行缺标记 = F-1**；dyn 的 nop-xdefs、metadata 的 nop-eql 声明同样零消费且已登记。形态收敛于 README 登记 + map 行标记双面——唯 sys 缺 map 半边。
- **error-face 约定**：suberror enum `E*` 变体镜像上游错误名 + per-module `errors.mbt`（datav/file）或模块内 error 域（stream CepError/credential CredentialError 十变体）+ `.param()` 参数折叠统一降级登记——跨 module 形态一致。
- **payload fixed-point**：14 plan 状态面 delivery-ready，status surface 无漂移。

## 语义面复核（深抽 2 + 其余 spot）

- **深抽 1：nop-stream CEP NFA**（src/cep/nfa.mbt 968 行亲读 L600-968 + 面 grep）：`create_decision_graph` 沿 PROCEED 链栈式收集 TAKE/IGNORE 边（visited 去重）；Dewey 版本预算逐分支镜像上游 handleTakeEdge/handleIgnoreEdge（take 取 `total-1` 下限 0、ignore 递减、self-loop 走 `calculate_increasing_self_state`）；start 态每事件自重加（版本增预算，事件可开新 match）；Take 后经 `find_final_state_after_proceed` 沿 PROCEED 补发终态发射；stop 态到达即弃路径并释放 buffer 分支引用；`process_matches_according_to_skip_strategy` 先按 state@version@start 键去重，skip 策略启用时以 `is_earlier`（timestamp→event id 字典序，缺省 MAX 哨兵）守卫「无更早 partial 未决」再 extract/prune/materialize——与 README「DeweyNumber 版本化 + SharedBuffer 纯内存投影 + NFA 单事件步 + AfterMatchSkipStrategy 族」声明一致；ISS-0053 规避形（包内 insertion_sort 排序 states）在 runtimeface L125 在位。
- **深抽 2：nop-datav AlertThresholdComparator**（src/model/alert.mbt 123 行全读）：七算子闭集 + `ascii_lower` 大小写不敏感（上游 toLowerCase 投影）；between 闭区间 `[t, t2]` 双比较；错误三元组显式失败（value/threshold null → EValueRequired、between 缺 threshold2 → EInvalidThreshold、未知算子 → EUnsupportedOperator 不静默缺省）；Int64/Double 经 `to_dec` 一致 Double 投影（2^53 内精确，降级已登记）——与上游 BigDecimal compareTo 语义逐算子对齐；唯一非有限值缺口 = F-3（不可达）。
- **spot（其余 12 module，面级）**：job cron 触发就绪谓词、batch int 常量梯 + execCount fencing、retry 三态投影、tcc 16 值 enum 路由（WI8 已深抽，本期面复确认零改动）、rule/wf/task `@xlang` 真消费实锚在位、sys Maker-Checker SoD 守卫、dyn m2m 两槽冲突 ERR_DYN_MIDDLE_ENTITY_CONFLICT、metadata CTE 环路守卫 + 50 候选截断、file originFileId 共享 + PendingDedupCleanup 四态、credential 归属判定注入参数化（admin-roles CSV parse 保首现序）——README/plan/map 三面声明互相咬合，无矛盾。

## Owner-doc 漂移复核

- module map §6.5：14 行中 13 行交付态/计数/标记与实态吻合（job/batch/tcc/retry 四行 WI8 F-1 修复形在位——declared-unconsumed/registered deviation 标记齐全）；**nop-sys 行漂移 = F-1**。
- guide 调研文档：无 stale 断言；指针形态不齐 = F-2。
- log 证据：`docs/logs/2026/12-28.md` 含 WI12–WI18 各执行节（含 WI15/17/18 门禁 RAW 与逐行 Closed Adjudication 记录；worktree 并行作业按主日志落位，12-28.md 尾部 WI18 节日期戳 2026-12-29 属跨零点追加，`check-log-order` exit 0 无违例）。
- roadmap：WI1–WI18 勾选与 log/plan 证据链一致；`## Deep Audit Record` 为空——本报告回执由 coordinator 落入。

## Dedup（why-new 汇总）

- prior `docs/audits/2026/`：WI8 stage-1 深审（7 引擎 module，本报告接力对象）；WI10 open（同 roadmap，M1 面）；其余全部为其它 roadmap（kernel-runtime wi9/11/17/19、guide、ai-toolchain、data-service、foundation、compat-suite）——平台/数据 7 module 无先期独立阶段审计，本报告为该组首个深度审计；1500 号「wi19-stage2-open-audit」系 nop-kernel-runtime roadmap 同名 WI，与本期零重叠（已逐文件核验对象为 xdefs/codegen/xpl/xpath）。
- ISS-0044/0045/0050/0051：本期全部未复发（计数吻合/钉齐全/payload 稳定/log 落位正确）。ISS-0052：无未授权面触碰（本审声明面=一份报告 + roadmap 回执行）。ISS-0053：规避口径延续，无违反实例。
- lessons 01–13：lesson-09/10/11/12/13 均为既有规则的消费面复核，F-1/F-2 分别是 lesson-11 族与 sibling-parity checklist 的**新实例**（非复读）；无新 lesson 晋级（F-4 裁决，sibling-parity 晋 checklist 一行的建议留 WI31）。

## 抽查文件锚（复核可复现）

- `modules/nop-stream/src/cep/nfa.mbt` L607-643（decision graph）/L684-694（increasing self state）/L701-884（nfa_process）/L890-944（skip strategy）/L947-967（is_earlier）
- `modules/nop-datav/src/model/alert.mbt` L27-37（num_cmp）/L89-123（comparator）；`json.mbt` L243-330（数字解析不可达 NaN）
- `modules/nop-stream/src/model/sha256.mbt` vs `modules/nop-file/src/model/sha256.mbt`（diff：接口面分叉 + nop-file 头注释先例移植声明）；两侧 `model_wbtest.mbt` FIPS 向量（empty/abc/448-bit/896-bit 同集）
- `modules/nop-sys/moon.mod` + `src/{serial,sysm}/moon.pkg`（零 import 实测）+ `README.mbt.md` L53（登记）vs `docs/architecture/nop-moonbit-module-map.md` L189（F-1）
- `docs/moonbit-guide/05-nop-platform/{reusable-modules,stream-engine,remaining-modules}.md`（F-2 三文档形态）
