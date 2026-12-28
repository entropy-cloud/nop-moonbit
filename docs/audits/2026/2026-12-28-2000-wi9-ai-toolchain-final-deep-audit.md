# WI9 最终深度审核报告 — nop-ai-toolchain（冷启动独立，全量复核）

- 日期：2026-12-28（Asia/Shanghai）
- 审计者：wi9at-deep-auditor（冷启动独立；非本 roadmap 任一 WI 执行者/前审者，非 lead，非 wi9/wi11/wi17/wi19/wi26/wi27/wi29/wi8-recon 任一前审者，非任何 wi*at 执行/复审 actor）
- HEAD：`7d9344fe4eb80302d3933356d636b5e1c33bd886`（工作树 clean，仅本报告新增）
- 工具链：`export PATH="$HOME/.moon/bin:$PATH"`；`NOP_PG_LIVE_TESTS` 全程 unset；全部门禁与计数为本次实跑（非引用回执）
- 范围：本 roadmap 交付的 6 个 module（`modules/{nop-codec,nop-http,nop-duckdb,nop-jq,nop-code,nop-ai}`）+ 工具链集成示例 `examples/nop-ai-toolchain` + 测试与文档
- Dedup 基线：docs/audits/2026/ 全部 24 份报告（重点 wi9/wi11/wi17/wi19 stage、wi26/wi27/wi29 final-chain、wi8-ai-toolchain-deps-reconciliation）、docs/issues/ ISS-0044..0048（含 addenda）、docs/lessons/ 01–10、各 roadmap Deep Audit Record

## Verdict

**pass-with-findings**（P0 = 0，P1 = 0；P2 1 + P3 1，均有 carrier，不阻塞）。全量门禁独立实跑逐位合基线；协议/AI 契约保真抽查全部在案；宿主边界、值/错误单一谱系、后端矩阵、证据口径成立。唯一 P2 是 owner-doc 状态面缺口（nop-codec 行未随交付同步），非交付缺陷。

---

## Findings

### F-1（P2）module map §6.7 nop-codec 行状态面未随交付同步——缺「已提升为正式 module」标记与测试计数

- **Anchor**：`docs/architecture/nop-moonbit-module-map.md` §6.7 `nop-codec` 行（L217）依据/状态列仍为「盘点（高）」结尾，无「已提升为正式 module」段、无包数/测试数/四后端状态。
- **Evidence**：实态为 `modules/nop-codec`（frames/prims 两包，实测测试声明 13 条，四后端成员级绿）；roadmap WI1 已勾 `[x]`、`git log` 载 `feat` 提交 `7d9344f` 链。同表其余 5 行（http/duckdb/jq/code/ai）均有完整「已提升为正式 module（…测试，四后端绿；…）」状态段，计数实测逐位一致（http 22 / duckdb 29 / jq 45 / code 15 / ai 45）。WI8 对账只编辑了该行 deps 列（「—」→声明未消费标注），状态列未随 WI1 交付补齐。
- **Severity**：P2 —— owner-doc 权威面（§6.7 行）与已交付实态漂移：读者按行状态会误判 nop-codec 未提升；与 WI27 F-1（ioc 计数 24≠20）同属「状态/证据面 ≠ 实态」族，但方向是整段缺失而非计数错写。非行为缺陷。
- **Why-new**：WI8 对账面仅覆盖 deps 列；5 行提升状态段由各 WI 交付时 coordinator 落，nop-codec（WI1，本 roadmap 首 WI）恰被跳过；前八审（kernel 面 + wi8-recon）均未覆盖本 roadmap 行的状态列完整性。
- **Carrier**：WI10（补 §6.7 nop-codec 行状态段，形如其余 5 行：「**已提升为正式 module** `modules/nop-codec`（frames/prims 两包 13 测试，四后端绿；长度前缀/varint 双形/CRC32/Adler-32 标准向量钉定、frames 契约面 `UNDETERMINED_LENGTH`(-1)/`CORRUPTED_FRAME`(-2) 逐字；prims 为 roadmap 行综合面非上游锚、压缩/ByteBuf=宿主降级，README 披露在案）；M1-WI1」，计数以实跑原始行为准，lesson 09）。
- Disposition: → WI10

### F-2（P3）roadmap「Current Baseline」节叙述与已交付态矛盾

- **Anchor**：`docs/roadmaps/nop-ai-toolchain-roadmap.md` §Current Baseline。
- **Evidence**：「§6.7 的 6 个 module 目前只有『盘点』级依据……尚无方案、原型或实现」「仓库尚无 `moon.work`/`modules/` 布局」——HEAD 实态为 6 module 全部已提升 + `examples/nop-ai-toolchain` 落地、根 `moon.work` 含 31 member；「`nop-http`/`nop-duckdb`/`nop-jq`/`nop-ai` 依赖 `nop-serialization`」亦已被 WI2/WI3 偏差裁决推翻（http→codec、duckdb→core、jq 实双_edge、ai→core）。节头为现时态表述，与同文件 checkbox 权威面矛盾（规则 6 单一事实面）。
- **Severity**：P3 —— 叙述面陈旧，状态权威（checkbox）未漂移。WI27 F-3（kernel roadmap 同族）的直接复发模式；本 roadmap 未消费该先例教训。
- **Why-new**：dedup WI27 F-3——同族新实例（不同 roadmap 文件），非重复登记。
- **Carrier**：WI10（随 F-1 一并改写 Current Baseline 为已交付现时态，或按 WI27/WI28 处理先例改「规划期基线」过去式锚定）。
- Disposition: → WI10

### 观察项（非 findings，登记以免重复发现）

- **ISS-0048 第二实例已在案**：`examples/nop-ai-toolchain` 嵌套独立 workspace（14 up-tree member），不在根 workspace CI 覆盖内；示例 README L80 已显式注记「后续自动化覆盖候选见 ISS-0048（nop-kernel 同注）」——dedup ISS-0048，建议 WI10/ISS-0048 addendum 追记本示例路径，无需新 issue。
- **WI8 README 披露收敛 4 处仍 pending**（http L26-31 / code L41 / ai L23-30 / duckdb L65-67 复述偏差理由正文、未收敛为 map 行单点引用）——WI8 §3 已裁决「非阻塞，留后续文档轮」，本审实测确认仍在原状。carrier = 后续文档轮（WI13 或 WI10 一并），不新立 finding。
- **nop-codec→core 声明未消费标注已落地**（map L217 deps 列「nop-core（声明未消费——两包零消费其面，预留边；WI8 对账实测登记）」）——WI8 复审 3f7a9c21 pass 结论实测复核在位，WI8 载体已结清。

---

## 逐维度审计结论（①–⑥）

### ① Post-WI8 状态一致性

- nop-codec 声明未消费 marker 在位（见上观察项）；4 处 README 披露收敛建议 pending（预期态）；WI8 对账 7 面 ✅5/⚠️1 与实测一致：本审逐 module 重做 `moon.mod`×`moon.pkg`×`@alias` 对账（codec→core 声明未消费；http→codec 实消费 `@prims` 1 处 + core 零消费；duckdb 零 nop import；jq→core/value+serialization/json 双边实消费；code→graph/xlang/xpl 实消费 + core 声明未消费；ai→core/value 仅 contract 包 9 处；示例 7 边全实消费、jq test-only import）——与 WI8 报告边表逐边一致，**无行矛盾**。除 F-1 状态列缺口外 §6.7 六行无其他漂移。

### ② 全量门禁独立复跑（实跑，exit 0）

- `moon check --deny-warn`、`moon check --deny-warn --target all`、`moon fmt --check` 全 exit 0。
- `moon test --target all`：**wasm 1200/1200、wasm-gc 1161（1157+4 unsupported）、js 1163/1163、native 1205（1203+2 unsupported）**——与给定基线逐位一致；unsupported 6 处全在 `examples/`（concurrency/prototypes async 面），6 module + 示例内零 unsupported。
- `node tools/check-test-counts.mjs 1200,1161,1163,1205` exit 0，四行逐位一致。
- age-docs 三检：`check-doc-references`（167 docs，0 blocking）、`check-doc-timeliness`（64 docs，0 findings）、`check-docs-garbled --blocking` exit 0。
- 成员级抽查：`modules/nop-codec`、`modules/nop-ai` 各 `moon test --target all` 四后端全绿；包级计数（grep `^test` 机械）：codec 13（frames/prims）、http 22、duckdb 29、jq 45（syntax 10+eval 35）、code 15（index/analysis）、ai 45（gateway/contract）——map 行有计数的 5 行逐位一致（F-1 即 codec 行缺此记录）。
- 示例成员级：`cd examples/nop-ai-toolchain && moon test --target all` **383×4 全绿**（嵌套 workspace 14 member 全树口径，含被引 6 module；slice 包自身 10 测试声明，`slice_test.mbt` 多断言实质面）。
- plan 卫生：`docs/plans/nop-ai-toolchain/` 7 份 plan（WI1–WI7）逐份 `plan-status --check` exit 0；receipt pairing/Independence 行抽查在案（WI1 closure 回执载初判 FAIL→补正细节，链路完整）。

### ③ 协议/AI 契约保真（强声明抽查）

- **nop-http**：header 常量 `x-file-name/x-file-length/x-file-sha256/x-file-mode` 与上游 `HttpApiConstants.java`:70-76 逐字核一致（本审直读上游 worktree 实证）；`CONTENT_TYPE_OCTET_STREAM`/`multipart/form-data`/`FILE_MODE_BINARY="binary"`/默认 `PUT` 在案；续传决策表分支（INV-T3：`.part`→`Range bytes=N-`、206 Content-Range start==offset 否则硬错不写盘、416 删 .part 重试一次、非 fileMode 直写零回滚 C6-013）在 `transfer.mbt`/`sink.mbt` 注记与测试面逐分支落形。
- **nop-ai**：错误分类矩阵（Timeout→TRANSIENT 等映射 + Unknown 透传面）在 `classify.mbt`；三态熔断 CLOSED/OPEN/HALF_OPEN 迁移（连续失败→OPEN 冷却计时、冷却期满惰性迁移 HALF_OPEN 首任探活、探活独占 PROBE_REJECTED、成功→CLOSED 清零/失败→OPEN 重启冷却）在 `circuit.mbt` 逐式落形；流式窗口 `DEFAULT_BUFFER_SIZE=10`/`DEFAULT_BUFFER_TIME_MS=1000` 常量逐字。
- **nop-jq**：13 条评审锚定向量逐字在 `eval_test.mbt`（锚1–锚13 抽验 8 条在案）；全序 `jq_cmp`（列表逐元素、对象键值序复合比较）在 `eval.mbt`；闭集 28 内建、排序族显式降级 `EUnknownBuiltin`（README 表在案）。
- **nop-duckdb**：上游锚定 SQL 信封 8 形（quote_identifier 双引号翻倍/escape_path 单引号翻倍/COPY 双 format/countRows/CTAS read_csv_auto/CTAS read_parquet/tableExists 常量逐字）README 锚表与上游 `DuckDbFiles.java` 探针文件实存（本审 `find` 实证 Test 系文件同树）——综合面（SelectBuilder/SqlValue/agg）如实申报「上游无对应实现」。
- **nop-code**：ECall 回填适配器偏差面在案（`calladapt.mbt`：nop-xpl 封闭文法无调用产生式 → `parse_call_text` 回退适配器 + 测试向量 `ECall("a.b",[])` 等）；显式入口 BFS 可达性/死代码补集/SCC 环+拓扑序在 `analysis.mbt` 落形。
- **nop-codec**：varint 双形（`ac02`/`ffffffff0f`/`ffffffff07`/边界 127/128/16383）、CRC32 `CBF43926`、Adler-32 `11E60398` 标准向量在测试面与包 README 双处钉定；frames 契约常量 `-1/-2`/`MAX_FRAME_LENGTH` 在案；prims 出处「roadmap 行综合面非上游锚」诚实申报。
- 上游 pin：6 module README 均载 path@pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`；本审在上游 worktree 实测 `git merge-base --is-ancestor` 双 pin（5b0e96ca、43705cac）均 ANCESTOR-OK——ISS-0045 口径成立（ISS-0045 M1-8-unpinned 先例仅 kernel-runtime 面，本 roadmap 6 module 自交付即 pinned，无复发）。

### ④ 宿主边界

grep 六 module + 示例全 src：无 TCP/HTTP-client/TLS/LLM-transport 实现命中（唯一 "openai" 命中为测试内 provider 字符串与指标键投影文本）；压缩算法本体（GZip/Deflate）、ByteBuf 载体、DuckDB 引擎、LLM HTTP/凭据/MCP 服务端/XDef 文法均为 README 显式宿主降级——**边界成立，无宿主能力混入**。

### ⑤ 值/错误单一谱系

动态值出口唯一：jq 值域 = `nop-core/value` 的 `Value`（eval/builtins 全 `@value.`）；ai 契约 parameters = `Map[String, Value]`；serialization/json 仅文本边界。`nop-duckdb` 的 `SqlValue`/`CsvValue` 为封闭字面量/行文本形（README 申报 roadmap 行综合面，非第二动态值模型）；`nop-jq` `Node` 为语法 AST 非值域。错误为各域 suberror（CodecError/TransferError 五层链错误/DuckDbError/JqError EArity·EUnknownBuiltin·EUnknown/AI 域错误分类/CodeIndex 面）——**单一谱系成立，无第二值/错误模型**。

### ⑥ 后端矩阵与证据口径

四后端全绿且 delta 全可归因（js−wasm +3、wasm-gc−js −2−4 unsupported、native−wasm +5+2 unsupported 均为已知 examples async/宿主面）；`moon.work` 第 31 member 在案；README 记载基线（jq 交付时 1140/1101+4/1103/1145）与本审实态差恰为后续 code +15 / ai +45——证据链算术闭合。6 module README 均 pinned path@commit；7 plan receipt hygiene exit 0；roadmap WI1–WI8 勾选与 git 提交链一致；WI8 回执行已落 Work Item Status（Deep Audit Record 空待本审回执，coordinator 落行）。

### WI13 preview（轻扫，候选清单）

- `get_header_ignore_case` 自由函数 + `HttpRequest`/`HttpResponse` 同名方法双包装（投影先例、注释在案）——可评估收敛注记；`SqlValue`/`CsvValue` 两封闭枚举如有可合并字面量形可评估；nop-codec 契约常量在包 README 与测试注释双处复述（one-fact-one-surface 弱化形态）；jq `builtins.mbt` 700+ 行单文件为后续拆分候选。均 P3 级清理候选，无行为面。

## Provenance

- 门禁实跑：本文 §② 全部命令（HEAD 7d9344f，`NOP_PG_LIVE_TESTS` unset）；上游 worktree `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 只读探针（HEAD `43705cac`，双 pin ancestor 实测）。
- 对账方法：逐 module `moon.mod`/`moon.pkg` import + `.mbt` `@alias.` 计数（沿用 WI26/WI8 口径）；计数 = `grep -rc '^test '` 机械面；`tools/check-test-counts.mjs`、`tools/plan-status.mjs --check`（7 plan）、age-docs 三检实跑。
- 本报告为冻结记录；disposition 状态只活在各 finding 的 carrier，不回写本报告。

## Paste-ready 载体记录（Deep Audit Record，供 coordinator 核签）

`- dispatch audit #audit-2026-12-28-wi9-deep-audit-1 to wi9at-deep-auditor`
`- accepted #audit-2026-12-28-wi9-deep-audit-1 findings=items: P2 1（F-1 module map §6.7 nop-codec 行状态列未随交付同步——缺「已提升为正式 module」段与 13 测试计数，WI8 只编辑 deps 列 → carrier WI10）+ P3 1（F-2 roadmap Current Baseline 现时态叙述与已交付态矛盾，WI27 F-3 同族新实例 → carrier WI10）；verdict pass-with-findings（P0 0 / P1 0），报告冻结；WI9 按 accept-then-tick 勾选`
`  > Provenance: docs/audits/2026/2026-12-28-2000-wi9-ai-toolchain-final-deep-audit.md（wi9at-deep-auditor 冷启动独立，非本 roadmap 任一执行/前审 actor，非 lead）。门禁独立复跑 exit 0 且计数逐位合基线（wasm 1200 / wasm-gc 1161=1157+4 / js 1163 / native 1205=1203+2；check-test-counts 1200,1161,1163,1205 pass；示例成员级 383×4）；契约保真抽查全在案（http header 常量对上游 HttpApiConstants.java:70-76 直读一致 + 续传决策表分支、ai 分类矩阵+三态熔断迁移、jq 13 锚向量+全序、duckdb 8 信封形、code ECall 回填偏差面、codec 标准向量）；双 pin ancestor 实测 ANCESTOR-OK（ISS-0045 口径成立，本 roadmap 无 unpinned 复发）；宿主边界/值错误单一谱系/依赖对账三方一致复核在位；ISS-0048 本示例第二实例已在示例 README 披露（建议 addendum 追记）。WI10 修复范围预判：F-1 nop-codec 行状态段 + F-2 Current Baseline 改写；ISS-0048 addendum 与 README 披露收敛 4 处可一并消费。`
