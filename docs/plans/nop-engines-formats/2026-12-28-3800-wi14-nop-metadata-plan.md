---
status: active
mission: nop-engines-formats
work-item: WI14
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-3800-wi14-nop-metadata-plan nop-metadata module（元数据语义层/血缘/数据质量对账、SQL 血缘抽取——纯逻辑面）

> Source: `docs/roadmaps/nop-engines-formats-roadmap.md` WI14；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.5（deps nop-core/nop-eql）；Evidence: `docs/moonbit-guide/05-nop-platform/reusable-modules.md`
> Related: deps roadmap 行=WI11 + nop-first-batch WI5（WI11 为流程前置已交付；nop-eql 消费面收窄——见 Closed Adjudication (e)）；moon.work 第 50 member

## Current Baseline

- moon.work 49 members；nop-rule/wf/task/job/batch/retry/tcc/sys/dyn（WI1-13）交付。
- 上游只读探针锚（实 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD `30179a04` 祖先（`git merge-base --is-ancestor` OK），ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-metadata/`（**实测订正：src/main java 300 + test java 187 = 487 全量**；8 maven 子模块 api 31/app 1/codegen 1/core 2/dao 125/meta 0/service 325/web 2 java；初稿「303」无实计数对应——以本清点为准。执行者探明 core 面：语义层模型/血缘图/数据质量对账规则/SQL 血缘抽取——逐文件引用见下方 Closed Adjudication (a)-(f)）。

## Goals

- 新 module `modules/nop-metadata/`（moon.mod §4.4，import 按裁决），子包划分（初版——评审后定稿）：
  - `src/lineage/`：SQL 血缘抽取（基于 nop-eql Select/Expr 列→源表列映射闭面）+ 血缘图模型（节点/边/传递闭包投影）。
  - `src/quality/`：数据质量对账规则模型（规则/阈值/比对）+ 对账判定纯函数 + 语义层模型最小面。
- 发布要件：INV ×2、README ×2 + module README（保真/降级表：元数据存储=宿主；血缘可视化=宿主；质量规则 DSL=宿主或后续；复杂 SQL 方言血缘=裁决范围）、`moon info` mbti；moon.work 第 50 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- 元数据存储/服务（宿主）；血缘可视化（宿主）；质量规则 DSL 解析（宿主或后续）；治理界面（宿主）。

## Task Route

- Type: `implementation`（新 module：元数据血缘/质量纯逻辑）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-metadata && moon test --target all` |
| `moon-info` | `cd modules/nop-metadata && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engines-formats/2026-12-28-3800-wi14-nop-metadata-plan.md` |

## Phase 1 — lineage/quality 包 + 全树验证

Targets: `modules/nop-metadata/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 50 member + 血缘抽取/血缘图 + 质量对账规则/判定 + 语义层最小面 + 错误面 + README/INV + mbti + 测试（血缘抽取向量、闭包投影、对账判定矩阵、错误路径）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 两包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游血缘/对账语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nef14-1-1 exit=0 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e
- pass moon-check-all exec-nef14-1-2 exit=0 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e
- pass moon-fmt exec-nef14-1-3 exit=0 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e
- pass moon-test-all exec-nef14-1-4 exit=0 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e
- pass moon-test-member exec-nef14-1-5 exit=0 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e
- pass moon-info exec-nef14-1-6 exit=0 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e
- pass age-docs exec-nef14-1-7 exit=0 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e
- pass plan-check exec-nef14-1-8 exit=0 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e
- payload 7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e base=2313c1e79b2b0e0e00dbd5209ba52b68e1dfa247 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-engines-formats/2026-12-28-3800-wi14-nop-metadata-plan.md","modules/nop-metadata/moon.mod","modules/nop-metadata/README.mbt.md","modules/nop-metadata/src/lineage/lineage_wbtest.mbt","modules/nop-metadata/src/lineage/lineage.mbt","modules/nop-metadata/src/lineage/moon.pkg","modules/nop-metadata/src/lineage/README.mbt.md","modules/nop-metadata/src/quality/moon.pkg","modules/nop-metadata/src/quality/quality_wbtest.mbt","modules/nop-metadata/src/quality/quality.mbt","modules/nop-metadata/src/quality/README.mbt.md","moon.work"]

## Independence Record

- Plan author: lead · Plan review: nef14-plan-reviewer · Executor: nef14-executor · 复审: nef14-reverifier · Closure audit: nef14-closure-auditor（互异、冷启动）

## Draft Review Record
- dispatch review #review-20261228-3800-wi14-nop-metadata-plan-1-f06c31a8 to nef14-plan-reviewer

- 2026-12-28：iteration 1，共识 pass #review-20261228-3800-wi14-nop-metadata-plan-1-f06c31a8
  （评审者亲写闭裁决 (a)-(f) 入计划（WI13 先例形），零 REQUIRED，触碰面仅本计划文件。关键钉定：**(a)** SQL 血缘闭面=SqlColumnLineageExtractor.java 604 行；AST=上游 **nop-orm-eql** io.nop.orm.eql.ast 经 EqlASTParser.parseFromText（无会话纯语法）；列→源映射=手建 alias→simpleTableName 作用域；resolution 字段（getTableSource/getResolvedOwner）禁用（parse 后为 null）；无别名多表→unresolved；transformType=direct/aggregated/derived 三值（instanceof 驱动）；CTE/派生表递归穿透（NamedSourceMap+环守卫）、WITH RECURSIVE 不支持；SELECT * →unresolved；空/不可解析/多语句/非 SELECT→显式异常；表级=SqlSourceEntityExtractor+SqlTableReference；候选=ColumnLineageCandidate；测试在 service/src/test/.../lineage/。**(b)** 血缘边实体 NopMetaLineageEdge 闭字段集（source/target Entity/Column、transformType/Expr、lineageSource、confidence、pipeline/Id+ids）；无内存图——边集投影；闭包=LineageTagPropagationProcessor 标签传播；度量级血缘=TestMeasureLineage 面。**(c)** 质量判定 QualityRuleJudgment 四态 PASS/FAIL/ERROR/SKIP 全路径携 actualValue/expectedValue/message/details；规则闭集 NopMetaQualityRule（ruleType/severity/sqlExpression/threshold/params）。**(d)** 对账 ReconciliationExecutor 钉定 MATCHED/UNMATCHED/MULTIPLE/MANUAL（autoMatch=false→MULTIPLE；score≥autoMatchThreshold→MATCHED；≥2 候选→MULTIPLE；DEFAULT_CANDIDATE_LIMIT=50 硬编码）；语义层最小面=NopMetaEntityMeasure（aggFunc/expression/format/currencyUnit/side/entityFieldId）/NopMetaEntityDimension（dimensionType/granularity/sortOrder/side/entityFieldId）/NopMetaSemanticType（typeName/applicableTo）；查询翻译=宿主。**(e) 关键修正：上游血缘用 nop-orm-eql 而非 nop-eql**（grep io.nop.eql 零命中）；已交付 modules/nop-eql Select 面为最小单实体（无 join/别名/表达式投影/聚合/CTE/union），承载不了 (a)——裁决：moon.mod 按 owner 行声明 nop-core+nop-eql；src/lineage 自建镜像上游 orm.eql 形状的受限于集 SQL AST；nop-eql 实消费收窄到单源子集或零 import→WI11「声明未消费」登记（WI12/WI13 先例）；Baseline 行订正：src/main java 300+test 187=487（计划「303」无实数依据），分子模块计数钉定。**(f)** 排除面确认（api DTO/dao ORM 运行时/Biz 壳/catalog/datasource/manifest service 族/质量 scheduler-alert-scorer/对账候选匹配/WITH RECURSIVE 与复杂方言/可视化/存储/治理）。moon.work 49 members→第 50 槽正确；## Verification 直置注记保留。）

- 2026-12-28 冷启动独立评审（nef14-plan-reviewer）——裁决：pass（评审者亲写闭裁决 (a)-(f) 入下方 Closed Adjudication 节 + Baseline java 清点实测订正 + Related 行 WI11/nop-eql 收窄注记，零 REQUIRED）

- 评审实测（nef14-plan-reviewer，冷启动）：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 为上游 HEAD `30179a04f564` 祖先（merge-base --is-ancestor OK）；nop-metadata src/main java 300 + test 187（api 31/dao 125/service 325 含 test/web 2/core 2/app 1/codegen 1/meta 0）。闭裁决 (a)-(f) 逐文件引用写入：**(a)** 列级血缘=SqlColumnLineageExtractor（604 行，service/lineage/）：AST 面=上游 `io.nop.orm.eql.ast`（EqlASTParser.parseFromText 无 session 纯句法；SqlSelect/SqlExprProjection/SqlColumnName/SqlAggregateFunction/SqlSingleTableSource/SqlSubqueryTableSource/SqlSelectWithCte/SqlUnionSelect）；列→源映射=手建 alias→simpleTableName 作用域（禁用 resolution 字段——getTableSource/getResolvedOwner 纯 parse 后为 null）；无别名多表→unresolved；transformType=direct（expr instanceof SqlColumnName）/aggregated（SqlAggregateFunction）/derived（其余），表达式 walk 出 N 列产 N 边；CTE/派生表递归穿透（NamedSourceMap：cte 名(lower)→输出列→List<SourceRef(源表,源列,transformType)>）+ 环路守卫 + WITH RECURSIVE 整体 unsupported；SELECT */未匹配列→unresolved 显式（不伪造）；空/不可解析/多语句/非 SELECT→抛 NopException；表级=SqlSourceEntityExtractor + SqlTableReference；列级候选=ColumnLineageCandidate。**(b)** 血缘图=NopMetaLineageEdge 实体（_gen/_NopMetaLineageEdge.java PROP 闭集）：sourceEntity/sourceColumn/targetEntity/targetColumn/transformType/transformExpr/lineageSource/confidence/pipeline/pipelineId(+sourceEntityId/targetEntityId) + version/审计——边=无内嵌图结构；标签传播=LineageTagPropagationProcessor（service/entity/）；测试面 TestMeasureLineage（指标级血缘）。**(c)** 质量判定=QualityRuleJudgment 四态 PASS/FAIL/ERROR/SKIP（status/actualValue/expectedValue/message/details 全路径显式填充）：PASS=执行成功且通过；FAIL=执行成功不通过（nullCount 超阈值）；ERROR=配置错误/执行异常（缺 timestampColumn、custom_sql 非单值、SQL 失败）；SKIP=方言不支持 regex/entityType=database 首版；规则闭面=NopMetaQualityRule（ruleType/severity/sqlExpression/threshold/params/entityType）。**(d)** 对账判定=ReconciliationExecutor 四态 MATCHED/UNMATCHED/MULTIPLE/MANUAL 钉死规则：候选空→UNMATCHED；autoMatch=false 有候选→MULTIPLE；恰 1 候选 score≥autoMatchThreshold→MATCHED；恰 1 候选 score<阈值→MULTIPLE；候选≥2→MULTIPLE（最高分仍列出）；候选序列化上限 DEFAULT_CANDIDATE_LIMIT=50 硬编码；配置闭面=NopMetaReconciliationConfig（columnName/matchStrategy/autoMatch/autoMatchThreshold/identifierSpace/targetEntityType）；实际取数比对=宿主（rows 由 BizModel queryData 注入，执行器纯组件）。语义层最小面=NopMetaEntityMeasure（measureName/aggFunc/expression/format/currencyUnit/entityFieldId/side/metaEntity）+ NopMetaEntityDimension（dimensionName/dimensionType/granularity/format/sortOrder/entityFieldId/side/metaEntity）+ NopMetaSemanticType（typeName/applicableTo/description）——指标级血缘沿 measure→entityFieldId→列级边投影（TestMeasureLineage 面）。**(e)** nop-eql 消费面收窄（关键裁决）：上游 SQL 血缘解析器=nop-orm-eql `EqlASTParser`（io.nop.orm.eql.ast/parse），**非** nop-eql 模块；已交付 `modules/nop-eql` Select 面实测为单实体最小闭集（pkg.generated.mbti：`Select{distinct,columns:Array[String],entity,where_cond:Cond?,order_by,limit}` + `Expr{Col,Lit}`）——**无 join/别名/表达式投影/聚合/CTE/union 形态**，不足以承载 (a) 列级血缘语义。裁决：moon.mod 按 owner 行（module map §6.5 deps=nop-core、nop-eql）声明 nop-core+nop-eql；src/lineage 在模块内自建镜像上游 io.nop.orm.eql.ast 形状的 scoped SQL-subset AST（SqlSelect/投影/表源/列引用/聚合五闭集形态）+ 解析器，nop-eql 实消费限于单源无 join 子集 Select/Cond 面（或零 import——交付实测按 WI11 口径登记「声明未消费」README 注记 + module map 行订正，零消费先例 WI12/WI13 成立）。**(f)** 排除面确认（api 31 DTO/beans、dao 125 实体+crud 运行时、Biz 壳+BizModel、web/app/deploy/meta(0 java)/codegen、目录/catalog/datasource/connection/manifest/security/search/profiling/query/cleanup/contract 服务族、质量调度 MetaQualityCheckpointScheduler/CheckpointActionDispatcher/QualityAlertWorkflowProcessor/QualityResultWriter/MetaQualityScorer（评分聚合）、对账候选处理器宿主侧=宿主或不移植；ExtractionResultDTO/RecordLineageDTO 等传输壳不移植）。moon.work 实测 49 members→第 50 份额正确；## Verification 直置注记保留（WI1-WI13 先例）。ISS-0052 在案：本评审触碰面=本计划文件，零 roadmap/index/上游触碰。

（机读回执配对行 `dispatch review`/`iteration N 共识 pass` 缺——归 coordinator 补齐，WI13 同形。）

## Execution

- Executor: nef14-executor

- 2026-12-28（nef14-executor，冷启动独立执行；Phase 2 复审不自签，留 nef14-reverifier）：Closed Adjudication (a)-(f) 逐项落地：(a) scoped SQL-subset AST 自建（Expr 五形态 Column/Lit/Func/BinOp/Star + SelectStmt{distinct/select_items/from_tables/where_cond/ctes} 镜像上游 io.nop.orm.eql 闭集形态）+ tokenize/parse_lineage（上游 getTableSource()/getResolvedOwner() 禁用语义保留——手建 alias|表名(lower)→simpleTableName 作用域；未限定多表 unresolved 不猜测；SELECT */纯字面量 unresolved 显式清单不伪造；空/多语句/非 SELECT/闭集外子句（FROM 子查询/GROUP BY/ORDER BY/HAVING/LIMIT/OFFSET/UNION）→ LineageError 五变体显式抛；WITH RECURSIVE 整体 EWithRecursiveUnsupported）+ transformType direct/aggregated/derived 三值（aggregated=COUNT/SUM/AVG/MIN/MAX 内，derived=其余表达式；表达式列 walk N 列产 N 边）+ CTE NamedSourceMap 递归穿透（嵌套+兄弟 CTE，resolving 名集合环路守卫）；(b) LineageEdge 九字段边集投影（source/target Entity/Column、transformType/Expr、lineageSource、confidence、pipelineId——无内存图，上游无内嵌图结构）+ tag_propagation 定点迭代标签传播闭包；(c) NopMetaQualityRule 八字段闭面 + judge 四态 PASS/FAIL/ERROR/SKIP（每态携 actual/expected/message：违规计数 ≤ 阈值 PASS / 超 FAIL / CustomSql 缺 sqlExpression 或 actual 缺失 ERROR / Regex 方言首版 SKIP；检测 SQL 执行=宿主注入）；(d) reconcile 四态钉死（候选空 Unmatched；≥2 Multiple 最高分仍列出；恰 1：autoMatch=false→Multiple、score≥阈值→Matched、否则 Multiple）+ DEFAULT_CANDIDATE_LIMIT=50 硬编码截断 + reconcile_manual MANUAL 四态保留 + 语义层 NopMetaEntityMeasure/NopMetaEntityDimension/NopMetaSemanticType 三 struct 最小面（候选匹配处理器/取数比对=宿主）；(e) moon.mod 按 owner 行（module map §6.5）声明 nop-core+nop-eql，两包实测零 import——上游血缘解析器=nop-orm-eql 非 nop-eql（grep io.nop.eql 零命中），自建 AST 承载，WI11「声明未消费」口径登记 + module map §6.5 行交付订正；(f) 排除面 module README 保真/降级表 15 行（存储/可视化/DSL+调度告警评分/治理界面=宿主）。上游只读探针亲验：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 为上游 HEAD `30179a04f564` 祖先；SqlColumnLineageExtractor.java 604 行在位（wc -l 实测）。交付物：modules/nop-metadata/（moon.mod §4.4 + module README + src/lineage（INV-ML1~ML7 头+包 README+19 测试）+ src/quality（INV-Q1~Q4 头+包 README+13 测试））+ moon.work 第 50 member + `moon info` mbti ×2（幂等二次零 diff 已验）。工具链事实：`alias`/`where` 保留字→字段名 alias_name/where_cond；`try?` 已移除→局部 `Result` 标注 + `try Ok(..) catch { e => Err(e) }`；`Map::new()` deprecated→`Map([])`；方法定义须 `Type::name(self)` 形；布尔链不可跨行 `||` 起行。验证门禁（runId exec-nef14-1，实跑）：moon check --deny-warn / --deny-warn --target all / moon fmt --check exit 0；moon test --target all RAW tails **1583 / 1544=1540+4 / 1546 / 1588=1586+2**（基线 1551/1512=1508+4/1514/1556=1554+2 均匀 **+32** 零回退）；成员级 cd modules/nop-metadata 四后端同数全绿；counts 1583,1544,1546,1588 exit 0；age-docs 三检 exit 0；check-plan-receipt-format（docs/plans/nop-engines-formats，10 plans）exit 0；plan-status --check exit 0（pending-reverify/未 delivery-ready 符合预期——Phase 2 复审与机读回执配对归 coordinator/复审者）；check-log-order exit 0；`git status` 仅本 WI 授权面（module+moon.work+计划+日志+module map §6.5 行）——Nop 侧零触碰，未 commit（交付归 coordinator）。偏差：①`SELECT 1` 无 FROM 形态解析面放开（多语句检测面需要——闭集内 SELECT 主体允许省略 FROM，README 登记）；②置信度 1.0/0.8/0.6 与 lineage_source="sql" 为本项目投影（上游无固定数值），README 登记；③Phase 2 复审不自签——复审回执留 nef14-reverifier；④snapshot payload 见 Verification pass 行（fixed-point 收敛面——log 不内嵌哈希以闭自指环）。


- 2026-12-28：复审 pass #reverify-nef14-reverifier-1-1778c193（nef14-reverifier 冷启动独立，零编辑）：闭裁决 (a)-(f) 逐项上游锚亲验全 pass（scoped AST 五形态镜像 orm.eql；alias 作用域手建 build_scope:724+未限定多表 unresolved 不猜测+resolution 禁用语义保留；transform 三值 aggregated 闭集 :154；CTE 递归穿透+环路守卫 build_cte_maps:739+WITH RECURSIVE→EWithRecursiveUnsupported；SELECT */字面量 unresolved 显式；LineageError 五变体；表达式 walk N 列 N 边；LineageEdge 九字段无内存图+tag_propagation 定点闭包 :976；判定四态携 actual/expected/message；reconcile 四态与 judgeStatus 逐条对齐+DEFAULT_CANDIDATE_LIMIT=50 与上游 :52 一致+**阈值 null 回落=1.0 非 0.5 亲读 :163-166——交付无默认常量故无偏差**；nop-eql 零 import 实测（唯一命中为注释）+WI11 登记在案/§6.5 行同步）；偏差①-④ pass；实质抽查 pass；门禁复跑全 exit 0（1583/1544=1540+4/1546/1588=1586+2 全中预期、lineage 19+quality 13 声明计数精确匹配、moon info 幂等零 diff、counts/log-order exit 0）；观察（非阻塞）：上游 WITH RECURSIVE 实为空 wildcard NamedSourceMap 产 unresolved 不抛错——移植面显式错误为闭裁决 (a)/(f) 明文钉定在合同内；**snapshot flag**：计划原 payload 集含 gitignored *.mbti 不可复算（commit-plan 拒绝）——有效集重算 payload=1778c193c202b298460348d674363dea73e2dd165c09909976219d17d85f6b1d base=2313c1e7（13 路径=声明集去 mbti+补 plan 文件），收口期以本集重钉 fixed point
## Closure
- dispatch audit #audit-nef14-closure-auditor-1-31c0d005 to nef14-closure-auditor
- accepted #audit-nef14-closure-auditor-1-31c0d005: 2026-12-28 WI14 nop-metadata 收口审计（nef14-closure-auditor 冷启动独立零编辑，HEAD 2313c1e7）：初判 FAIL 单项——snapshot 期望失配（coordinator 94ef36af 时点后计划非豁免散文仍有编辑），按 lesson-10 决策规则重锚至审计者两次确定性复现的 31c0d005 稳定定点（豁免面回执编辑不动它）；实质抽检全 pass（scoped AST 五形态/alias 作用域+unresolved 显式不猜测/transform 三值 :705/CTE NamedSourceMap 递归+环路守卫 :739/LineageEdge 边集投影+tag_propagation 定点 :976/judge 四态携三字段/reconcile 四态+DEFAULT_CANDIDATE_LIMIT=50 :168/零 import grep 实证+WI11 登记/§6.5 行同步）；回执面 pass（8 pass 行、复审回执 #reverify-nef14-reverifier-1-1778c193、Independence 五方互异、log WI14 节、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、js quality 13/13。重锚后 delivery-ready 复核由 coordinator 执行。roadmap WI14 勾选 post-commit（payload 外）。 payload=7866427dba7007ce8a99059f28d2004e7e17fe0729e31f60104317ed9e25b09e ownership=whole-files



## Closed Adjudication

（评审者亲写闭裁决 (a)-(f) 入本节（WI1-WI13 先例形）。实测：pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 为上游 HEAD `30179a04f564d9e191cd7242159bf0f409445bd4` 祖先（merge-base --is-ancestor OK）；nop-metadata src/main java 300 + test 187 清点（见 Baseline 订正）；moon.work 现值 49 members（第 50 份额正确）。）

- **(a) SQL 血缘抽取闭面**：核心类 `nop-metadata-service/src/main/java/io/nop/metadata/service/lineage/SqlColumnLineageExtractor.java`（604 行，类注释即语义合同）。输入 AST 形状：上游复用 `nop-orm-eql` 的 `io.nop.orm.eql.parse.EqlASTParser.parseFromText`（无 ORM session 纯句法），AST 节点闭集=SqlProgram/SqlStatement/SqlStatementKind/SqlSelect/SqlQuerySelect/SqlUnionSelect/SqlSelectWithCte/SqlCteStatement/SqlFrom/SqlTableSource/SqlSingleTableSource/SqlSubqueryTableSource/SqlTableName/SqlProjection/SqlExprProjection/SqlAllProjection/SqlColumnName/SqlAggregateFunction。列→源映射语义（仅句法字段）：(i) FROM/JOIN 手建 `alias|表名(lower)→simpleTableName` 作用域；(ii) 投影表达式内 SqlColumnName 以 getOwner().getName() 查归属——**禁用 getTableSource()/getResolvedOwner()**（纯 parse 后 null，NPE 面）；(iii) 无限定别名且 FROM 多表→unresolved（不可归属，不猜测）；(iv) transformType 三值=direct（expr 为 SqlColumnName）/aggregated（expr instanceof SqlAggregateFunction）/derived（其余表达式），表达式列 walk 子树收集全部 SqlColumnName，一输出列引 N 源列产 N 候选；(v) CTE/派生表递归穿透：CTE 名/派生表 alias(lower)→NamedSourceMap{输出列(lower)→List<SourceRef(sourceEntity, sourceColumn, transformType)>}，引用命中按列名查映射产 resolved 候选，嵌套递归带已解析名集合环路守卫，WITH RECURSIVE 自引用整体 unsupported；(vi) SELECT * 通配/未匹配列→unresolved（不伪造不静默丢弃）；SQL 空/不可解析/多语句/非 SELECT→显式抛 NopException。表级抽取=`SqlSourceEntityExtractor.java`+`SqlTableReference.java`（entityKind=sql 视图 sourceSql→源表引用）；候选载体=`ColumnLineageCandidate.java`（可解析+unresolved 均保留，目录匹配上移 BizModel）；错误面=`LineageErrors.java`。测试向量锚=service/src/test/.../lineage/（TestSqlColumnLineageExtractor/TestSqlSourceTableExtractor/TestLineageSourceTablesContract/TestSqlParseLineageStaleEdgeCleanup/TestMeasureLineage）。
- **(b) 血缘图模型**：边实体闭面 `nop-metadata-dao/.../entity/_gen/_NopMetaLineageEdge.java`：**lineageEdgeId(PK)/sourceEntity(+Id)/sourceColumn/targetEntity(+Id)/targetColumn/transformType/transformExpr/lineageSource/confidence/pipeline/pipelineId** + version/审计/remark/extConfig——上游无内存图结构，图=边集合投影；闭包/传播=标签传播 `service/entity/LineageTagPropagationProcessor.java`（沿边扩散 tag）+ 查询面 `NopMetaLineageEdgeQueryAction.java`/`NopMetaLineageEdgeBizModel.java`；指标级血缘=measure→entityFieldId→列级边投影（TestMeasureLineage 面）。MoonBit 裁决：src/lineage 携带边记录 struct + 传递闭包投影纯函数（transitive closure over edge set）+ 标签传播纯函数；边存储=注入接口（宿主）。
- **(c) 质量对账规则模型 + 判定语义**：规则闭面 `_gen/_NopMetaQualityRule.java`：**qualityRuleId(PK)/entityId/entityType/ruleName/displayName/ruleType/severity/sqlExpression/threshold/params** + version/审计/remark/results。判定=`service/quality/QualityRuleJudgment.java` 四态：PASS（执行成功且通过）/FAIL（执行成功不通过，如 nullCount 超阈值）/ERROR（配置错误或执行异常：缺 timestampColumn、custom_sql 非单值、SQL 执行失败）/SKIP（方言不支持 regex、entityType=database 首版）——status/actualValue/expectedValue/message/details 全路径显式填充，不静默不伪造。MoonBit 裁决：src/quality 携带规则记录 + 阈值比较判定纯函数（actualValue vs threshold → PASS/FAIL；配置不完整→ERROR 变体；方言不支持→SKIP 变体）；检测 SQL 实际执行=宿主（actualValue 注入）。
- **(d) 语义层最小面 + 对账判定**：语义层三实体最小闭面——`_gen/_NopMetaEntityMeasure.java`：**measureId(PK)/measureName/displayName/aggFunc/expression/format/currencyUnit/side/entityFieldId/metaEntity(+Id)/businessDomainId** + version/审计；`_gen/_NopMetaEntityDimension.java`：**dimensionId(PK)/dimensionName/displayName/dimensionType/granularity/format/sortOrder/side/entityFieldId/metaEntity(+Id)/businessDomainId** + version/审计；`_gen/_NopMetaSemanticType.java`：**semanticTypeId(PK)/typeName/displayName/description/applicableTo** + version/审计。语义层查询翻译（measure/dimension→SQL）=宿主或后续。对账判定=`service/reconciliation/ReconciliationExecutor.java` 钉死规则（status 单一事实源）：候选空→UNMATCHED；autoMatch=false 有候选→MULTIPLE；恰 1 候选且 score≥autoMatchThreshold→MATCHED；恰 1 候选且 score<阈值→MULTIPLE；候选≥2→MULTIPLE（最高分仍列出）；MANUAL 四态保留；候选序列化上限 DEFAULT_CANDIDATE_LIMIT=50 硬编码；失败路径显式抛（行缺 columnName 键、候选数据异常）；空候选→UNMATCHED 体现在结果非异常。配置闭面=`_gen/_NopMetaReconciliationConfig.java`：**configId(PK)/configName/displayName/columnName/matchStrategy/autoMatch/autoMatchThreshold/identifierSpace/targetEntityType/metaEntity(+Id)/metaModule(+Id)** + version/审计。MoonBit 裁决：判定为纯函数（candidates+score+config→status），候选匹配处理器=宿主。
- **(e) deps vs owner 行裁决**：owner 行（module map §6.5）声明 deps=`nop-core`、`nop-eql`。上游实态：SQL 血缘解析器来自 **nop-orm-eql**（io.nop.orm.eql）非 nop-eql 模块；`grep -rl "io.nop.eql|EqlSelect|SelectStatement"` 全 nop-metadata 零命中。已交付 `modules/nop-eql` Select 面实测（pkg.generated.mbti）：`Select{distinct, columns: Array[String], entity, where_cond: Cond?, order_by, limit}` + `Expr{Col(String), Lit}`——单实体最小闭集，**无 join/别名/表达式投影/聚合/CTE/union**，不能承载 (a) 列级血缘闭面。裁决：moon.mod 按 owner 行声明 nop-core+nop-eql（WI6/WI7/WI12/WI13 先例形）；src/lineage **自建镜像上游 io.nop.orm.eql.ast 形状的 scoped SQL-subset AST 闭集**（select/投影/表源含别名/列引用含 owner 限定/聚合四类节点）+ 同构解析器（无 session、仅句法、unresolved 显式）；nop-eql 实消费收窄为单源无 join 子集（Select/Cond 面）或零 import——交付实测 import 零则按 WI11 口径登记「声明未消费」README 注记 + module map 行交付订正（零消费先例 WI12/WI13 成立）；「SQL 血缘抽取复用 nop-eql Select/Expr 面」原表述按本裁决收窄，Goals 措辞「基于 nop-eql Select/Expr 列→源表列映射闭面」读作「基于镜像上游 EQL AST 形状的 scoped AST（nop-eql 声明消费面见 (e)）」。
- **(f) 排除面确认**：宿主或不移植——api 31 DTO/beans 传输壳、dao 125 实体+crud/ORM 运行时、Biz 接口+BizModel 壳、web/app/deploy/meta（0 java）/codegen、目录 catalog/datasource/connection/manifest/security/search/profiling/query/cleanup/contract/field/entity/method/join 服务族、质量调度与告警（MetaQualityCheckpointScheduler/CheckpointActionDispatcher/QualityAlertWorkflowProcessor/QualityResultWriter）、评分聚合 MetaQualityScorer、对账候选匹配（IReconciliationProcessor/LocalReconciliationProcessor 宿主取数侧）、复杂方言血缘（WITH RECURSIVE/多语句/非 SELECT=显式 unsupported，裁决范围外）、血缘可视化、元数据存储、治理界面。

## Deferred But Adjudicated

（元数据存储 → 宿主；血缘可视化 → 宿主；质量 DSL → 宿主或后续；复杂方言血缘 → 裁决范围外；治理界面 → 宿主）
