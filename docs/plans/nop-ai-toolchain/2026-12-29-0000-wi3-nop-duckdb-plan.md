---
status: active
mission: nop-ai-toolchain
work-item: M1-WI3
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-29-0000-wi3-nop-duckdb-plan nop-duckdb module（DuckDB 分析层可移植面：SQL 文本生成、CSV 解析、结果集模型；引擎宿主）

> Source: `docs/roadmaps/nop-ai-toolchain-roadmap.md` M1-WI3；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7；Evidence: `docs/moonbit-guide/05-nop-platform/remaining-modules.md` §nop-duckdb（引擎 duckdb_jdbc 1.5.6.0=宿主；可移植=SQL 文本生成、CSV/Parquet 解析、结果集模型；范围硬边界：持久层=开放数据文件，.duckdb=任务级工作集单写者；无多源联邦；JSON 查询=nop-jq）
> Related: deps nop-kernel-runtime WI1 ✓；上游 `nop-duckdb/`（6 main 文件：IDuckDbEngine/DuckDbEngine/DuckDbFiles/DuckDbSqlTaskStep/NopDuckDbErrors/NopDuckDbException——执行层包装与任务步，引擎调用=宿主）；moon.work 第 29 member

## Current Baseline

- moon.work 28 members；nop-codec（WI1）/nop-http（WI2）交付。
- Parquet 解析范围风险（评审钉定项）：Parquet 为复杂二进制列存格式（Thrift 元数据+多压缩编解码）；Evidence 称生态有参考实现。本计划倾向=**降级钉定**：CSV 完整面 + Parquet 最小子集或显式降级（评审裁决后执行者按裁决落地，不得自扩范围）。

## Goals

- 新 module `modules/nop-duckdb/`（moon.mod §4.4 + import nop-core；**deps 偏差登记（评审 REQUIRED ⑤）**：owner §6.7 行列 nop-core+nop-serialization，实仅 nop-core——CSV/结果集/SQL 文本纯逻辑面无序列化需求，登记不补 import，README 披露），子包划分（初版——评审后定稿）：
  - `src/sqlgen/`（**derivation 拆分申报，评审 REQUIRED ②**）：上游锚定子集=标识符引用/转义（quoteIdentifier/escapePath）+ CTAS 信封 + COPY 信封 + SELECT count(*) + read_csv_auto/read_parquet 语句参考形（逐字对齐上游 5 形）；`SELECT/WHERE/ORDER BY/LIMIT/聚合表达式` 构建器=roadmap WI3 行**综合面**（module README prims-derivation 节分列两出处，不统称上游对齐）。
  - `src/tabular/`：CSV 解析（RFC4180：引号/转义/CRLF/表头/类型推断最小面）+ 结果集模型（列 schema + 行批/列批访问 + 空值面）+ **Parquet=显式降级（评审 REQUIRED ①裁决钉定）**：上游 readParquet 即引擎 read_parquet() 宿主调用，无 Java 侧解析锚；自研最小 reader（Thrift compact 元数据/footer/plain v1 数据页）为纯综合面，工作量与剩余 ~65 WI 不成比例 → 本期不实现，处置=「引擎读取 Parquet 走宿主 DuckDB；MoonBit 侧 Parquet 解析降级登记（候选后续 WI，需先立可行域）」。
- 发布要件：INV ×2、README ×2 + module README（保真/降级表：DuckDB 引擎执行=宿主；.duckdb 文件管理/任务级缓存=宿主；Parquet 面=评审裁决登记）、`moon info` mbti；moon.work 第 29 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- DuckDB 引擎执行/JDBC 桥（宿主）；多源联邦（Evidence 硬边界）；JSON 结构化查询（nop-jq WI4）；业务库写回（nop-dao/ORM 域）；Parquet 完整面（除非评审裁决最小子集在内）。

## Task Route

- Type: `implementation`（新 module：SQL 文本生成 + 表格数据面纯逻辑）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-duckdb && moon test --target all` |
| `moon-info` | `cd modules/nop-duckdb && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-ai-toolchain/2026-12-29-0000-wi3-nop-duckdb-plan.md` |

## Phase 1 — sqlgen/tabular 包 + 全树验证

Targets: `modules/nop-duckdb/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 29 member + SQL 文本生成 + CSV 解析/结果集模型/Parquet 面（评审裁决）+ 错误面 + README/INV + mbti + 测试（SQL 组装矩阵、CSV RFC4180 向量、结果集访问/空值、裁决面）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 两包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照 Evidence 契约逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi3at-1-1 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass moon-check-all exec-wi3at-1-2 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass moon-fmt exec-wi3at-1-3 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass moon-test-all exec-wi3at-1-4 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass moon-test-member exec-wi3at-1-5 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass moon-info exec-wi3at-1-6 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass age-docs exec-wi3at-1-7 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass check-plan-receipt-format exec-wi3at-1-8 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass plan-check exec-wi3at-1-9 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- pass check-test-counts exec-wi3at-1-10 exit=0 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3
- payload 03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3 base=af78bdc35409cdf8b09aecaed52a44b09f1c4a32 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-ai-toolchain/2026-12-29-0000-wi3-nop-duckdb-plan.md","modules/nop-duckdb/moon.mod","modules/nop-duckdb/README.mbt.md","modules/nop-duckdb/src/sqlgen/moon.pkg","modules/nop-duckdb/src/sqlgen/README.mbt.md","modules/nop-duckdb/src/sqlgen/sqlgen_wbtest.mbt","modules/nop-duckdb/src/sqlgen/sqlgen.mbt","modules/nop-duckdb/src/tabular/moon.pkg","modules/nop-duckdb/src/tabular/README.mbt.md","modules/nop-duckdb/src/tabular/tabular_wbtest.mbt","modules/nop-duckdb/src/tabular/tabular.mbt","moon.work"]


（注记：moon-test-all RAW 尾行——wasm `Total tests: 1095, passed: 1095, failed: 0.` ·
wasm-gc `Total tests: 1056, passed: 1052, failed: 0, unsupported: 4.` ·
js `Total tests: 1058, passed: 1058, failed: 0.` ·
native `Total tests: 1100, passed: 1098, failed: 0, unsupported: 2.`
（对 WI2 基线 1066/1027=1023+4/1029/1071=1069+2 为各后端一致 +29 全绿不回退）。moon-test-member
（cd modules/nop-duckdb）RAW 尾行与全树四 target 逐位一致；包级 -p 计数 = sqlgen 12 +
tabular 17 = 29 新增（各后端一致，lesson 09 口径）。`moon info` 两包 pkg.generated.mbti 生成
（gitignored 生成面，二次运行零 diff）；check-test-counts 以新基线 `1095,1056,1058,1100`
实跑 exit 0（新基线 doc 侧注记归 coordinator）；plan-check = plan-status --check 在 Execution
executor 回执落盘后实跑，pending-reverify 符合预期（Phase 2 复审不自签）。

## Independence Record

- Plan author: lead · Plan review: wi3at-plan-reviewer · Executor: wi3at-executor · 复审: wi3at-reverifier · Closure audit: wi3at-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261229-0000-wi3-nop-duckdb-plan-1-2d8e61c4 to wi3at-plan-reviewer

### 2026-12-29 冷启动独立评审（wi3at-plan-reviewer）——裁决：修正后通过（5 项 REQUIRED）

探针复核：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 对 worktree HEAD `ba7f7075abc4…` 经 `git merge-base --is-ancestor` 证实为祖先；`nop-duckdb/src/main/java/io/nop/duckdb/` 实为 6 main 文件 1284 行，与计划一致；moon.work 实数 28 member（+`.`），第 29 member 表述成立。

上游 SQL 组装实态（裁定依据）：`DuckDbSqlTaskStep` 以任务参数逐字接收 `sql`（inputs.requireText，非模板生成）；上游全部 SQL 组装面 = `DuckDbFiles.quoteIdentifier`/`escapePath` + CTAS 信封 `CREATE TABLE <q> AS (<sql>)` + COPY 信封 `COPY (<sql>) TO '<escaped>' (FORMAT CSV, HEADER|FORMAT PARQUET)` + `SELECT count(*) FROM <q>` + readExternal 参照形 `CREATE TABLE <q> AS SELECT * FROM read_csv_auto('<escaped>')|read_parquet('<escaped>')`。上游**没有** SELECT/WHERE/ORDER BY/LIMIT/聚合表达式构建器；`readCsv`/`readParquet` 走引擎函数（宿主），Java 侧零 CSV/Parquet 解析实现。sqlgen 中 select-builder 与 tabular 中 CSV 解析器均为 **roadmap 综合面**，须按 WI1 prims/ 先例诚实申报 derivation。

必需修正：

1. REQUIRED——Parquet 裁决钉定（选 b）：**显式降级 + 登记处置**。理由：上游 `readParquet` 即引擎 `read_parquet()` 调用（宿主域），无 Java 侧解析可移植锚；自研最小 reader（Thrift compact 元数据 + footer + plain v1 数据页 + 无压缩平面 schema）为纯综合面，工作量与剩余 ~65 WI 预算不成比例；四后端离线可测虽成立但不改变 effort 结论。落地：Non-Goals/降级表钉死“Parquet 解析=宿主/引擎域降级”，删除“最小子集或显式降级”二选措辞，执行者不得自扩；降级登记在计划 Deferred 节（保真/降级表同步），不留无 carrier 悬置。
2. REQUIRED——sqlgen derivation 拆分申报：上游锚定子集=标识符引用/转义 + CTAS/COPY/count/read_* 语句信封组装（逐字对齐上列 5 形）；`SELECT/WHERE/ORDER BY/LIMIT/聚合表达式` 构建器=roadmap WI3 行综合面，module README prims-derivation 节如实分列两出处，不得统称“对齐上游”。
3. REQUIRED——CSV 面钉定：RFC4180 **完整面**（引号/转义引号/CRLF·LF/表头可选/空白语义钉定）+ 类型推断闭合集（string/int/float/bool/null，禁自扩）；derivation 申报=roadmap 综合面（上游 read_csv_auto 为宿主引擎函数）。
4. REQUIRED——探针锚行补全：Current Baseline 增 WI1/WI2 同形行——上游只读探针锚（path@commit，pin `5b0e96ca…` 存在且为 HEAD 祖先，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-duckdb/src/main/java/io/nop/duckdb/`（6 main 文件逐字列出）。
5. REQUIRED——deps 偏差登记：module map §6.7 行 deps=`nop-core`、`nop-serialization`，计划仅 import nop-core；按 WI2 裁决⑤先例在计划显式登记偏差及理由（CSV/结果集纯逻辑面不需 serialization），或补 import，二者择一落定。

确认项：moon.work 第 29 member（modules/ 一律入 member 先例，Proof 记 RAW 计数+paths 含 moon.work）；keys/Non-Goals（引擎执行/JDBC、联邦、jq、dao 域）合 Evidence 硬边界；Independence 五方互异；Phase 2 log 归 `docs/logs/2026/12-28.md` 节与 WI1/WI2 一致。


- 2026-12-29：iteration 1，共识 pass #review-20261229-0000-wi3-nop-duckdb-plan-1-2d8e61c4
  （5 项 REQUIRED 全部落地：①Parquet 显式降级裁决钉定（宿主 read_parquet 无解析锚，自研不成比例）；②sqlgen derivation 拆分申报（上游 5 形锚定子集 + 综合构建器分列）；③CSV RFC4180 完整面 + 类型推断闭合集，综合面申报；④探针锚行 WI1/WI2 同形补全；⑤deps 偏差登记不补 import。确认项：29 member/keys/Non-Goals 合 Evidence 硬边界/independence 五方互异。评审者 wi3at-plan-reviewer 亲写评审记录于上。）

## Execution

- Executor: wi3at-executor

- 2026-12-29：iteration 1，wi3at-executor 冷启动执行 Phase 1 全量。上游探针复核：pin
  `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 经 `git merge-base --is-ancestor` 证实为
  worktree HEAD 祖先；6 main 文件逐一读取，sqlgen 上游锚定子集按源拼接形逐字落地并在
  测试中断言精确字符串（quoteIdentifier/escapePath 翻倍语义、CTAS/COPY 信封、countRows、
  readExternal 两参照形、tableExists 形）。落地物：`modules/nop-duckdb/`（moon.mod §4.4
  形态，import `entropy-cloud/nop-core@0.1.0`，deps 偏差按裁决⑤披露不补 serialization）；
  `src/sqlgen/`（上游锚定子集 + 综合构建器/占位符/聚合 + DuckDbError 三枚举 +
  12 测试）；`src/tabular/`（RFC4180 完整解析 + 闭合集推断 + ResultSet 行/列批访问与
  CSV 写出往返 + ParseError 四枚举 + 17 测试）；moon.work 第 29 member；module README
  （保真/降级表含 Parquet 显式降级裁决①行 + derivation 拆分申报② + deps 偏差⑤）+
  两包 README + 两包 INV 头注；`moon info` 两包 mbti 生成（二次运行零 diff）。
  工具链偏差记录：本 moonc 的 `String::replace` 对模式相邻的翻倍替换有错位缺陷
  （`"x"` 翻倍实测产出 `""x"`，scratch 复核后删除探针），转义改经 `double_char`
  逐字符 StringBuilder 实现（形状与上游逐字等价，测试钉定）。门禁：moon-check /
  moon-check-all / moon-fmt / moon-test-all（四后端 +29 一致全绿）/ moon-test-member /
  包级 -p（sqlgen 12 + tabular 17）/ moon-info / age-docs 三件套 /
  check-plan-receipt-format / plan-check（pending-reverify 预期）/ check-test-counts
  新基线 `1095,1056,1058,1100` 全 exit 0；owner doc module map §6.7 nop-duckdb 行状态
  同步 + deps 偏差登记。Nop 侧（nop-entropy worktree）零触碰；未提交（交付归
  coordinator/auditor 流程）。Phase 2 复审留给 wi3at-reverifier（不自签）。


- 2026-12-28：复审 pass #reverify-wi3at-reverifier-1-3b79464d（wi3at-reverifier 冷启动独立，零编辑）：①-⑤ 绑定全 pass（Parquet 降级 grep 零解析代码、上游 5 形逐字比对 pin 5b0e96ca…HEAD 祖先实测、derivation 拆分两出处分列、RFC4180 完整面+闭合推断集、探针 6 文件同形、deps 偏差三处披露）；偏差三裁决 sound（String::replace 翻倍缺陷→double_char 形状等价注入向量钉定/where_ 保留字/工具链适配）；实质抽查（注入安全/CSV 向量/推断边界/ResultSet 往返）全实测；门禁复跑全 exit 0（1095/1056=1052+4/1058/1100=1098+2 四后端一致 +29、sqlgen 12+tabular 17、moon info 零 diff、test-counts exit 0）；snapshot payload=3b79464d… base=af78bdc 无 divergence（复审时点）；小瑕疵非阻塞——sqlgen.mbt 头注上游行号引用错位已按复审授权收口前修正（:222-224/:226-228），门禁复验 check=0
## Closure
- dispatch audit #audit-20261229-0000-wi3-nop-duckdb-plan-1-9c3f52b1 to wi3at-closure-auditor
- accepted #audit-20261229-0000-wi3-nop-duckdb-plan-1-9c3f52b1: 2026-12-29 acceptance pass（wi3at-closure-auditor 冷启动独立，零编辑，异于 plan author/reviewer/executor/reverifier）：审计抽样 pass——上游 5 形逐字比对 pin 5b0e96ca… 实测（含 :222-224/:226-228 行号修正落地确认）；注入翻倍向量/RFC4180 完整面/闭合推断集/Parquet 零解析代码 grep/deps 偏差三处披露全 pass；回执语法 + 复审回执 #reverify-wi3at-reverifier-1-3b79464d + Independence 五方互异 + 日志 WI3 节齐；snapshot 复算 payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3 base=af78bdc35409cdf8b09aecaed52a44b09f1c4a32 paths=[14] 与 proof 行逐位一致零 divergence；复跑 moon check --deny-warn/moon fmt --check/age-docs 三件套/plan-check/check-plan-receipt-format 全 exit 0，抽样 moon test --target js -p sqlgen 12/12。裁决 accept：payload=03e94de3e6b98c517bd3adc4930812bfaee0e75f417a628639b3ce1c445afdd3 ownership=whole-files（roadmap WI3 勾选 post-commit，payload-excluded）



## Deferred But Adjudicated

（DuckDB 引擎执行/JDBC → 宿主；.duckdb 任务级缓存 → 宿主；多源联邦 → 硬边界排除；JSON 查询 → nop-jq WI4；业务写回 → nop-dao 域；Parquet 完整面 → 评审裁决处置）
