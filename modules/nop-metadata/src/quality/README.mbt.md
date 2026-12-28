# quality 包

数据质量对账闭面投影包：NopMetaQualityRule 闭面（INV-Q1）+
QualityRuleJudgment 四态判定（INV-Q2）+ 对账四态判定纯函数与 50 候选上限
（INV-Q3）+ 语义层最小三面（INV-Q4）。契约来源：
`nop-metadata/nop-metadata-dao/.../entity/_gen/` 下 _NopMetaQualityRule.java、
_NopMetaEntityMeasure.java、_NopMetaEntityDimension.java、
_NopMetaSemanticType.java；`nop-metadata-service/.../quality/` 下
QualityRuleJudgment.java；`nop-metadata-service/.../reconciliation/` 下
ReconciliationExecutor.java（探针
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。

- 规则闭面（INV-Q1）：`NopMetaQualityRule` 八字段（qualityRuleId/entityId/
  ruleName/ruleType/severity/sqlExpression/threshold/params）——id 关联/
  审计/结果存储=宿主。
- 四态判定（INV-Q2）：`judge` 全路径携 actual/expected/message——PASS
  （违规计数 ≤ 阈值）/ FAIL（超阈值）/ ERROR（CustomSql 缺 sqlExpression、
  actual 缺失=检测 SQL 执行失败）/ SKIP（Regex 方言首版不支持）；检测 SQL
  实际执行=宿主（actualValue 注入，闭裁决 (c)）。
- 对账判定（INV-Q3）：`reconcile` 钉死规则——候选空→Unmatched；候选 ≥2 →
  Multiple（最高分仍列出）；恰 1 候选：autoMatch=false→Multiple，
  score ≥ autoMatchThreshold→Matched，否则 Multiple；候选序列化上限
  `DEFAULT_CANDIDATE_LIMIT=50` 硬编码截断；MANUAL 四态保留
  （`reconcile_manual` 人工判定入口）；候选匹配处理器=宿主（闭裁决 (d)）。
- 语义层最小面（INV-Q4）：`NopMetaEntityMeasure`（11 字段）/`NopMetaEntityDimension`
  （11 字段）/`NopMetaSemanticType`（5 字段）struct 闭面——语义查询翻译
  （measure/dimension→SQL）=宿主或后续。

零 import（闭裁决 (e)：moon.mod 按 owner 行声明 nop-core+nop-eql，实测零
消费——按 WI11 口径登记「声明未消费」）。
