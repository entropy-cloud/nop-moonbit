# nop-metadata

`entropy-cloud/nop-metadata` 是 nop 平台 MoonBit 移植的元数据语义层/SQL 血缘/
数据质量对账纯逻辑 core module（scoped SQL-subset AST 血缘抽取 + 边集投影 +
标签传播闭包 + 质量规则四态判定 + 对账四态判定 + 语义层最小面）：上游
`nop-metadata/`（8 maven 子模块 api/app/codegen/core/dao/meta/service/web，
src/main java 300 + test java 187 = 487 全量）可移植面为 service 内 lineage/
quality/reconciliation 纯逻辑闭面与 dao 内 _gen 实体最小闭面
（Closed Adjudication (a)-(d)），其余为宿主面（(f) 排除面确认）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，为上游 HEAD `30179a04f564` 祖先，`git merge-base --is-ancestor` OK）。
逐文件探针钉定：

- `nop-metadata-service/.../lineage/SqlColumnLineageExtractor.java`（604 行，
  列级血缘语义合同——闭裁决 (a)）
- `nop-metadata-service/.../lineage/SqlSourceEntityExtractor.java` +
  `SqlTableReference.java`（表级抽取）
- `nop-metadata-service/.../lineage/ColumnLineageCandidate.java`（候选载体）
- `nop-metadata-dao/.../entity/_gen/_NopMetaLineageEdge.java`（边闭字段集，
  闭裁决 (b)）
- `nop-metadata-service/.../entity/LineageTagPropagationProcessor.java`
  （标签传播）
- `nop-metadata-service/.../quality/QualityRuleJudgment.java`（四态判定，
  闭裁决 (c)）
- `nop-metadata-dao/.../entity/_gen/_NopMetaQualityRule.java`（规则闭面）
- `nop-metadata-service/.../reconciliation/ReconciliationExecutor.java`
  （对账四态 + DEFAULT_CANDIDATE_LIMIT=50，闭裁决 (d)）
- `nop-metadata-dao/.../entity/_gen/_NopMetaEntityMeasure.java` /
  `_NopMetaEntityDimension.java` / `_NopMetaSemanticType.java`（语义层最小面）

**关键发现（闭裁决逐项）**：

- **上游血缘解析器 = nop-orm-eql 而非 nop-eql**（(e) 关键裁决）：
  `grep io.nop.eql` 全 nop-metadata 零命中；AST 面为 io.nop.orm.eql.ast 经
  EqlASTParser.parseFromText（无 session 纯句法）。已交付 modules/nop-eql
  Select 面为单实体最小闭集（无 join/别名/表达式投影/聚合/CTE），承载不了
  列级血缘——src/lineage **自建镜像上游 orm.eql 形状的 scoped SQL-subset AST**
  （Expr 五形态 + SelectStmt 五字段闭集）+ 同构解析器。
- **nop-eql 声明未消费**（(e)）：moon.mod 按 owner 行（module map §6.5 deps=
  nop-core、nop-eql）声明 nop-core+nop-eql；src/lineage 与 src/quality 两包
  实测**零 import**——按 WI11「声明未消费」口径登记（零消费先例 WI12/WI13
  成立），module map 行交付订正同落。
- **无内存图**（(b)）：上游血缘图=边集合投影（NopMetaLineageEdge 闭字段，
  无内嵌图结构）；闭包/传播=LineageTagPropagationProcessor 标签传播——
  本 module 投影为 `LineageEdge` struct + `tag_propagation` 定点迭代闭包，
  边存储=注入接口（宿主）。
- **unresolved 显式不伪造**（(a)）：SELECT */未限定多表列/未匹配列 →
  unresolved 清单显式保留（ColumnLineageCandidate 可解析+unresolved 均保留
  语义）；空/不可解析/多语句/非 SELECT/WITH RECURSIVE → 显式错误五变体。
- **判定全路径显式**（(c)/(d)）：QualityRuleJudgment 四态全携
  actual/expected/message；对账四态钉死规则 + DEFAULT_CANDIDATE_LIMIT=50
  硬编码——检测 SQL 执行/候选匹配处理器/取数比对=宿主。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/lineage` | scoped SQL-subset AST + 解析器 + 血缘抽取（direct/aggregated/derived）+ 边集投影 + 标签传播闭包 + LineageError 五变体 | INV-ML1~ML7 |
| `src/quality` | NopMetaQualityRule 闭面 + 四态判定 + 对账四态判定（50 上限）+ 语义层最小三面 | INV-Q1~Q4 |

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| SqlColumnLineageExtractor 列级血缘（604 行） | scoped SQL-subset AST + alias 作用域解析 + extract_lineage 边集投影 | 保真（受限闭集：单/别名表、WHERE、列表达式；子查询派生表/UNION/GROUP BY 等闭集外=EUnparseable） |
| AST 载体 nop-orm-eql EqlASTParser | 自建镜像 AST + tokenize/parse_lineage | 形状投影（解析器自建，闭裁决 (e)） |
| transformType direct/aggregated/derived | TransformType 三值 + 置信度 1.0/0.8/0.6（本项目投影） | 保真（置信度数值为本投影） |
| CTE/NamedSourceMap 递归穿透 + 环守卫 | build_cte_maps（嵌套+兄弟穿透，resolving 名集合守卫） | 保真 |
| WITH RECURSIVE unsupported | EWithRecursiveUnsupported 显式抛 | 保真 |
| SELECT */未匹配列 unresolved 显式 | LineageResult.unresolved 清单（不伪造不静默） | 保真 |
| SqlSourceEntityExtractor/SqlTableReference 表级抽取 | 本 WI 不单独投影（表级=边集 target_entity 承载） | 形状投影（闭裁决 (a) 列级为主面） |
| NopMetaLineageEdge 边实体闭字段 | LineageEdge 九字段 struct（id/审计/存储=宿主） | 保真 |
| LineageTagPropagationProcessor 标签传播 | tag_propagation 定点迭代闭包 | 保真（传播算法语义投影） |
| QualityRuleJudgment 四态 PASS/FAIL/ERROR/SKIP | judge 纯函数（四态全携 actual/expected/message） | 保真（检测 SQL 执行=宿主注入 actualValue） |
| NopMetaQualityRule 规则闭面 | NopMetaQualityRule 八字段 struct | 保真（实体关联/审计=宿主） |
| ReconciliationExecutor 对账四态 + 候选上限 50 | reconcile/reconcile_manual 纯函数 + DEFAULT_CANDIDATE_LIMIT=50 | 保真（候选匹配处理器/取数比对=宿主） |
| NopMetaEntityMeasure/Dimension/SemanticType 语义层 | 三 struct 最小闭面 | 形状投影（语义查询翻译=宿主或后续） |
| **元数据存储/服务**（dao 125 实体+crud、catalog/datasource/manifest 等服务族、Biz 壳、web/app） | **不存在**——宿主 | 宿主（闭裁决 (f)） |
| **血缘可视化** | **不存在**——宿主 | 宿主 |
| **质量规则 DSL 解析 / 调度调度器/告警/评分**（MetaQualityCheckpointScheduler/AlertWorkflow/Scorer 族） | **不存在**——宿主或后续 | 宿主（闭裁决 (f)） |
| **WITH RECURSIVE/复杂方言血缘**（多语句/非 SELECT/UNION） | 显式错误（裁决范围外） | 排除（闭裁决 (a)⑥/(f)） |
| 治理界面 / profiling/search/connection/security 服务族 | **不存在**——宿主 | 宿主 |
| WI5 DELTA 残留：SqlColumnLineageExtractor SQL 血缘抽取；调度/checkpoint | 本 WI 增 QualityRuleJudgment 判定面注入闭包块（quality_wbtest） | 宿主（SQL 解析依赖）/宿主 |

**deps 口径（(e)）**：moon.mod 按 owner 行声明 `nop-core`、`nop-eql`；
上游血缘实消费 nop-orm-eql（未移植模块），两包纯逻辑面实测**零 import**——
按 WI11「声明未消费」口径登记（零消费先例 WI12/WI13 成立）。
