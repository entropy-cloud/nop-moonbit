---
status: active
mission: nop-orm-compat
work-item: WI6
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-9700-wi6-orm-eql-compat-plan EQL 全语法与语义兼容

> Source: `docs/roadmaps/nop-orm-compat-roadmap.md` WI6；Owner: `docs/moonbit-guide/05-nop-platform/persistence-and-orm.md`
> Related: deps first-batch WI5 ✓（nop-eql lexer/parser/AST 已提升）+ data-service WI1 ✓ + parity WI1 ✓；Deliverable：EQL 兼容证据 + 语义面扩展。评审须对账已交付 modules/nop-eql（lexer/parser/AST 面）与 data-service WI1 nop-dao Driver 面并锚上游 EQL 语义实名文件（EqlAstBuilder/GenSqlHelper 等）。

## Current Baseline

- moon.work 64 members；first-batch WI5 ✓（nop-eql EQL lexer/parser/AST/初版 sqlgen 面——方言两族分页与标识符引用）；data-service WI1 ✓（nop-dao Driver/Session/事务边界）；orm WI1-WI5 ✓；runner adapter ✓。
- 契约锚（ISS-0045 形 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，祖先已验）：EQL 全语法与语义（词法/语法/优先级与结合性、实体属性导航自动 LEFT JOIN、窗口/LATERAL/CROSS-RIGHT-FULL JOIN/`FROM (VALUES ...)`/INTERVAL/子查询/分析函数、SQL-92 标准函数与日期时间族、NULL 三值谓词、`ROWNUM`/limit-offset 方言投影面等——以 roadmap WI6 行全文为准）。评审者逐文件实名锚定并对账 nop-eql 既有面。

## Goals

- 增量落位（评审对账后定 DELTA——nop-eql lexer/parser 既有面零重做）：
  - EQL 语义面投影缺口：属性导航自动 LEFT JOIN、高级 JOIN 族、VALUES/INTERVAL/子查询/分析函数、标准函数与日期时间族、NULL 三值谓词、方言投影面（评审实测清单钉定）。
  - 证据：语义契约测试族（GenSqlHelper 形投影对账）。
- 发布要件：INV/README 更新、mbti；四后端全绿+全树门禁不回退；Nop 侧零触碰。

## Non-Goals

- sql-lib 执行面（orm WI7）；真实 DB（宿主）；XLang 表达式求值引擎（dsl WI6 载体）。

## Task Route

- Type: `implementation`（EQL 语义契约扩展）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-eql && moon test --target all` |
| `moon-info` | `cd modules/nop-eql && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-orm-compat/2026-12-29-9700-wi6-orm-eql-compat-plan.md` |

## Phase 1 — 语义契约 + 证据 + 全树验证

Targets: modules/nop-eql, owner doc 状态同步, 本计划

- [x] Add: EQL 语义投影缺口 + 证据测试族 + README/INV 更新。——`modules/nop-eql/src/semantic.mbt`（九语义族投影面：`SqlDialect` 三方言 + `Capability` 能力位 + `EntityModel` 注入闭包 + `Triage` 3VL）+ `semantic_contract.mbt` 10 test 块逐族证据；README.mbt.md/module map 行 2 同步。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行 wasm 2329 / wasm-gc 2290=2286+4 / js 2292 / native 2334=2332+2）；`node tools/check-test-counts.mjs 2329,2290,2292,2334` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 语义契约就位、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。——日志一节已落（本执行者）；复审归 norm6-reverifier（执行者不自签）。
- [x] Proof: 复审 pass（归 norm6-reverifier）；`plan-check` exit 0（实跑）。

Exit Criteria:

- [x] 复审 pass（复审回执归 norm6-reverifier）；全树门禁不回退（本执行者实跑四后端零回退）；`plan-check` exit 0。

## Review Adjudication（评审闭裁决——norm6-plan-reviewer 迭代 1 共识 pass 摘要重锚）

> 注：本节为收口修复重锚（原评审/执行节内容在会话层丢失，由 coordinator 依 actor 报告逐字重建，重建事实链见 ## Execution）。

- (a) 逐族上游实名锚：GenSqlHelper.java（1000L, nop-orm/sql）+EqlASTBuilder.java（125L）；SQL 生成核=AstToSqlGenerator.java（1252L）+AstToEqlGenerator.java（1238L）+NullsOrderRewriter.java（100L）；JOIN/VALUES/INTERVAL/window 语法=model/antlr/{Eql,DMLStatement,BaseRule,SQL92Keyword,Keyword}.g4；AST 改写/datetime/3VL=EQLASTOptimizer.java（2193L）+SqlDateTimeLiteral.java+EqlASTKind/SqlOperator；ROWNUM/limit-offset 方言=nop-dao _vfs oracle/h2/dm XML；测试 oracle=TestEqlParser/TestGenSqlHelper/TestGenSqlHelperNullsOrderGate。
- (b) DELIVERED：nop-eql 单包 lexer 268/parser 515/ast 71/sqlgen 178/contract 174 行+10 测试块（contract 7+parser 3）零重做；nop-dao 92 块；orm WI5 tenant GenSqlHelper 投影 consume-only。
- (c) DELTA 本 WI 九族：nav auto LEFT JOIN；LATERAL/CROSS/RIGHT/FULL JOIN；FROM (VALUES)；INTERVAL；子查询；window/analytic；SQL-92+datetime 函数；NULL 三值谓词；ROWNUM/limit-offset Oracle 形。Deferred：ROLLUP/CUBE/GROUPING、upsert/returning、DML 别名归一、FOR UPDATE 变体、sql-lib 路径→orm WI7；可搜索加密→WI8；表达式求值→dsl WI6。
- (d) 证据形：SQL 形投影向量（EQL 入→SQL 出）+注入 Dialect/Capability 闭包离线零 DB。
- (e) 单工作项两阶段单结果面 modules/nop-eql。

## Independence Record

- Plan author: lead · Plan review: norm6-plan-reviewer · Executor: norm6-executor · 复审: norm6-reverifier · Closure audit: norm6-closure-auditor（互异、冷启动；与 norm5/napi1/nmod5/nmod4/nmod3/nmod2/nmod1/neng5/neng4/nsr2/nsr1/ndb4/norm4/norm3/ndsl5/ndsl4/neng3/npar3/neng2/ndb3/norm2/ndsl3/norm1/npar2/ndb2/ndsl2/ndb1/ndsl1/neng1/npar1 全部互异）

## Draft Review Record

- dispatch review #review-20261229-9700-wi6-orm-eql-compat-plan-1-7df17bb4 to norm6-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-9700-wi6-orm-eql-compat-plan-1-7df17bb4
  - 注：闭裁决 (a)-(e) 上文为迭代 1 内容重锚（收口修复）；机器对 id 端止于 id。

## Execution

- Executor: norm6-executor
- 2026-12-29 执行叙事（norm6-executor 冷-start）：DELTA 九族落位 modules/nop-eql/src/semantic.mbt（~740L）+semantic_contract.mbt（10 测试块）——①nav auto LEFT JOIN join_of 闭包+末两段 alias.column+dedup+unknown relation fail-closed Err 无半截 SQL；②JOIN 七族 CROSS/LATERAL 无 ON；③VALUES 双形 Capability.values_form 值全绑定 INV-S6；④INTERVAL/datetime 族；⑤子查询无分页包裹；⑥window 空 OVER ()；⑦3VL 真值表+VNull 通道；⑧ROWNUM 三方言互斥（offset=0 单层/offset>0 三层包裹值序 inner→upper→lower）；⑨NULLS gate 原生 vs IS NOT NULL 改写键。README 5→7 文件/10→20 块+module-map §2 同步+log WI6 节。偏差①保留字改名（Capability::of/alias→as_name/where→where_cond）②LATERAL=SQL 形投影（执行→WI7）③复审未自签归 norm6-reverifier。
- 2026-12-29：复审 pass #reverify-norm6-reverifier-1-a9bcf0aa（norm6-reverifier 冷启动独立，零编辑）：九族逐项源检全过（细节：3VL 真值表 FALSE 吸收 AND/TRUE 吸收 OR/UNKNOWN 传播 semantic.mbt:704-752；ROWNUM 三层包裹值序 inner→upper(offset+limit)→lower(offset) :627-651 测试 [30,20]；nav fail-closed :246-252/:684-694 负例；NULLS gate :380-425 对 NullsOrderRewriter (asc,nullsFirst) 翻转核验；deferred 族 grep 缺位实证；五文件零重做）；P2×1 README 计数（coordinator 交付提交修正 9→10）+P3×2（MySQL RowConstructor 外层括号声明形+semantic.mbt:41 注释 nit→orm WI7 备查）；门禁复跑全 exit 0（2329/2290=2286+4/2292/2334=2332+2 零回退、counts/log-order）；snapshot（当时态）payload=a9bcf0aa160b894eac3ecd11bc6424015d39d74c6e70454615a78be3b42f2b97 base=f1e3f39 零漂移。
- **收口修复登记**：原 Review Adjudication/Independence/Draft Review/Execution 节内容在 coordinator 会话层丢失（文件仅存模板骨架+Verification 占位；e579c73b 定点即在占位态被复审者复现）——本节由 coordinator 依 actor 报告逐字重建；重建后新定点由 commit-plan --snapshot 输出为准（见 Verification payload 行与 Closure accepted 行）。

## Verification
- pass moon-check exec-norm6-1-1 exit=0 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec
- pass moon-check-all exec-norm6-1-2 exit=0 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec
- pass moon-fmt exec-norm6-1-3 exit=0 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec
- pass moon-test-all exec-norm6-1-4 exit=0 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec
- pass moon-test-member exec-norm6-1-5 exit=0 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec
- pass moon-info exec-norm6-1-6 exit=0 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec
- pass age-docs exec-norm6-1-7 exit=0 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec
- pass plan-check exec-norm6-1-8 exit=0 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec
- payload c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec base=f1e3f399d40b955845525ecab2fb50ee9613362d paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-29.md","docs/plans/nop-orm-compat/2026-12-29-9700-wi6-orm-eql-compat-plan.md","modules/nop-eql/README.mbt.md","modules/nop-eql/src/semantic.mbt","modules/nop-eql/src/semantic_contract.mbt"]

## Closure
- dispatch audit #audit-norm6-closure-auditor-1-c4e4aca1 to norm6-closure-auditor

- accepted #audit-norm6-closure-auditor-1-c4e4aca1: 2026-12-29 WI6 EQL 全语法与语义兼容 冷启动独立收口审计 pass（norm6-closure-auditor 冷启动零编辑，norm6 五方互异且与 31 名单全异，HEAD f1e3f39）+ 收口修复重锚（复审/审计在占位态完成 hash=e579c73b 复现一致；原评审/执行节在会话层丢失由 coordinator 依 actor 报告逐字重建——见 ## Execution 修复登记；重建+Pair 归位后本节 payload 为新定点 ce46c9dbf1d79ffac5396ea60a9539a90007b22037da7ace2f4af20b3db535be，豁免面续期链在案）：commit-plan --snapshot 6 声明路径复现 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec base==["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-29.md","docs/plans/nop-orm-compat/2026-12-29-9700-wi6-orm-eql-compat-plan.md","modules/nop-eql/README.mbt.md","modules/nop-eql/src/semantic.mbt","modules/nop-eql/src/semantic_contract.mbt"]；实质抽检 pass（复审者九族全项：3VL Triage 真值表 FALSE 吸收 AND/TRUE 吸收 OR/UNKNOWN 传播 semantic.mbt:704-752/ROWNUM 三方言互斥三层包裹值序 inner→upper(offset+limit)→lower(offset) :627-651 测试 [30,20]/nav join_of fail-closed 负例 :246-252/:684-694/NULLS gate 改写键 :380-425 对 NullsOrderRewriter (asc,nullsFirst) 翻转核验/deferred 族 grep 缺位/五文件零重做；审计者复检一致）；回执形 pass（Draft Review 7df17bb4 配对（重建）、Executor 行、reverifier 回执 #reverify-norm6-reverifier-1-a9bcf0aa 在 Execution（重建）、Independence 五向互异、log WI6 节、plan-status exit 0、receipt-format 6/6 0 malformed）；复跑 exit 0（moon check --deny-warn 247 tasks、nop-eql scoped fmt、age-docs 三检、nop-eql js 2292/2292 含 semantic 10）；登记：P2 README 计数 10 已修正入树、P3 MySQL RowConstructor 外层括号声明形+semantic.mbt:41 注释 nit→orm WI7 备查。roadmap WI6 勾选 post-commit payload 排除面。 payload=c4e4aca14250f9f2478eaaf9fe8d39861f6ebcf46fb1ad4af474532d6f2ad0ec ownership=whole-files

## Deferred But Adjudicated

（sql-lib 执行面 → orm WI7；真实 DB → 宿主；表达式求值引擎 → dsl WI6）
