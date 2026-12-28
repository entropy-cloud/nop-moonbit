///|
/// INV-Q1 数据质量对账包：NopMetaQualityRule 闭面 + QualityRuleJudgment
/// 四态判定（每态携 actual/expected/message）+ 对账四态判定纯函数
/// （DEFAULT_CANDIDATE_LIMIT=50 上限）+ 语义层最小三面。
/// 契约来源（path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 下
/// nop-metadata/：
/// nop-metadata-dao/.../entity/_gen/_NopMetaQualityRule.java（规则闭面，
/// 闭裁决 (c)）、_NopMetaEntityMeasure.java / _NopMetaEntityDimension.java /
/// _NopMetaSemanticType.java（语义层最小面，闭裁决 (d)）、
/// nop-metadata-service/src/main/java/io/nop/metadata/service/quality/
/// QualityRuleJudgment.java（四态 PASS/FAIL/ERROR/SKIP 全路径显式填充）、
/// nop-metadata-service/.../reconciliation/ReconciliationExecutor.java
/// （MATCHED/UNMATCHED/MULTIPLE/MANUAL 钉死规则 +
/// DEFAULT_CANDIDATE_LIMIT=50 硬编码，闭裁决 (d)）。
///
/// 判定/对账=纯函数（actualValue 由宿主检测 SQL 执行注入——闭裁决 (c)/(d)）。

///|
/// 规则类型闭集（上游 NopMetaQualityRule.ruleType 投影）。
#derive(Eq, Debug)
pub(all) enum RuleType {
  /// 非空（actual=违规计数，阈值比较）。
  NotNull
  /// 唯一（actual=重复计数）。
  Unique
  /// 值域（actual=越界计数）。
  ValueRange
  /// 正则（首版方言不支持 → SKIP——闭裁决 (c)）。
  Regex
  /// 自定义 SQL（需 sqlExpression，缺失 → ERROR）。
  CustomSql
}

///|
/// 质量规则闭面（闭裁决 (c)：_NopMetaQualityRule PROP 投影——id/审计/结果
/// 关联面=宿主存储）。
#derive(Eq, Debug)
pub(all) struct NopMetaQualityRule {
  quality_rule_id : String
  entity_id : String
  rule_name : String
  rule_type : RuleType
  /// 严重级别（原文携带：如 "MAJOR"）。
  severity : String
  /// 检测 SQL 表达式（执行=宿主；actualValue 注入）。
  sql_expression : String
  /// 阈值（违规计数上限）。
  threshold : Double
  params : Map[String, String]
}

///|
/// 判定四态（闭裁决 (c)：QualityRuleJudgment 全路径显式填充）。
#derive(Eq, Debug)
pub(all) enum JudgmentStatus {
  /// 执行成功且通过。
  Pass
  /// 执行成功不通过（违规计数超阈值）。
  Fail
  /// 配置错误或执行异常。
  Error
  /// 方言不支持/首版排除面。
  Skip
}

///|
/// 判定结果（四态全携 actual/expected/message，不静默不伪造）。
#derive(Eq, Debug)
pub(all) struct QualityRuleJudgment {
  status : JudgmentStatus
  actual_value : String
  expected_value : String
  message : String
}

///|
/// 规则判定纯函数（闭裁决 (c) 四态全路径投影）：
/// - Regex → SKIP（方言不支持，首版排除面）；
/// - CustomSql 且 sql_expression 空 → ERROR（配置不完整）；
/// - actual 缺失（宿主检测 SQL 执行失败/未注入）→ ERROR；
/// - 其余违规计数型：actual ≤ threshold → PASS，> threshold → FAIL。
pub fn judge(
  rule : NopMetaQualityRule,
  actual : Double?,
) -> QualityRuleJudgment {
  let expected = "violations <= \{rule.threshold}"
  if rule.rule_type == Regex {
    return {
      status: Skip,
      actual_value: "",
      expected_value: "n/a",
      message: "regex rule not supported in first version (dialect)",
    }
  }
  if rule.rule_type == CustomSql && rule.sql_expression == "" {
    return {
      status: Error,
      actual_value: "",
      expected_value: "non-empty sqlExpression",
      message: "custom_sql rule missing sqlExpression (configuration error)",
    }
  }
  match actual {
    None =>
      return {
        status: Error,
        actual_value: "",
        expected_value: expected,
        message: "detection SQL execution failed or produced no value",
      }
    Some(v) => {
      let actual_text = "\{v}"
      if v <= rule.threshold {
        {
          status: Pass,
          actual_value: actual_text,
          expected_value: expected,
          message: "rule passed",
        }
      } else {
        {
          status: Fail,
          actual_value: actual_text,
          expected_value: expected,
          message: "violation count exceeds threshold",
        }
      }
    }
  }
}

///|
/// 对账候选（上游 ReconciliationExecutor 候选载体投影；候选匹配处理器=宿主，
/// 本面只消费已产出候选+分数——闭裁决 (d)）。
#derive(Eq, Debug)
pub(all) struct ReconciliationCandidate {
  candidate_key : String
  score : Double
}

///|
/// 对账四态（闭裁决 (d)：MATCHED/UNMATCHED/MULTIPLE/MANUAL 钉死）。
#derive(Eq, Debug)
pub(all) enum ReconciliationStatus {
  /// 恰 1 候选且 score >= autoMatchThreshold。
  Matched
  /// 候选空。
  Unmatched
  /// autoMatch=false 有候选 / 恰 1 候选 score<阈值 / 候选 >=2。
  Multiple
  /// 人工判定入口保留（上游四态之一）。
  Manual
}

///|
/// 对账决策结果（候选列表按分数降序、上限截断后携带）。
#derive(Eq, Debug)
pub(all) struct ReconciliationDecision {
  status : ReconciliationStatus
  candidates : Array[ReconciliationCandidate]
}

///|
/// 候选序列化上限（上游 ReconciliationExecutor DEFAULT_CANDIDATE_LIMIT=50
/// 硬编码投影）。
pub const DEFAULT_CANDIDATE_LIMIT : Int32 = 50

///|
/// 候选按分数降序排序（稳定：同分保持原序）。
fn sort_candidates_desc(
  candidates : Array[ReconciliationCandidate],
) -> Array[ReconciliationCandidate] {
  let arr : Array[ReconciliationCandidate] = []
  for c in candidates {
    arr.push(c)
  }
  for i in 1..<arr.length() {
    let key = arr[i]
    let mut j = i - 1
    while j >= 0 && arr[j].score < key.score {
      arr[j + 1] = arr[j]
      j = j - 1
    }
    arr[j + 1] = key
  }
  arr
}

///|
/// 对账判定纯函数（闭裁决 (d) 钉死规则）：候选空 → Unmatched；候选 >=2 →
/// Multiple（最高分仍列出）；恰 1 候选：auto_match=false → Multiple，
/// score >= threshold → Matched，否则 Multiple。候选列表上限 50 截断。
pub fn reconcile(
  candidates : Array[ReconciliationCandidate],
  auto_match : Bool,
  auto_match_threshold : Double,
) -> ReconciliationDecision {
  let sorted = sort_candidates_desc(candidates)
  let capped : Array[ReconciliationCandidate] = []
  for i in 0..<sorted.length() {
    if i < DEFAULT_CANDIDATE_LIMIT {
      capped.push(sorted[i])
    }
  }
  let status = if candidates.length() == 0 {
    Unmatched
  } else if candidates.length() >= 2 {
    Multiple
  } else if !auto_match {
    Multiple
  } else if sorted[0].score >= auto_match_threshold {
    Matched
  } else {
    Multiple
  }
  { status, candidates: capped, }
}

///|
/// 人工判定入口（MANUAL 四态保留——闭裁决 (d)；候选列表同样上限截断）。
pub fn reconcile_manual(
  candidates : Array[ReconciliationCandidate],
) -> ReconciliationDecision {
  let sorted = sort_candidates_desc(candidates)
  let capped : Array[ReconciliationCandidate] = []
  for i in 0..<sorted.length() {
    if i < DEFAULT_CANDIDATE_LIMIT {
      capped.push(sorted[i])
    }
  }
  { status: Manual, candidates: capped, }
}

///|
/// 语义层度量最小面（闭裁决 (d)：_NopMetaEntityMeasure PROP 投影；语义查询
/// 翻译=宿主或后续）。
#derive(Eq, Debug)
pub(all) struct NopMetaEntityMeasure {
  measure_id : String
  measure_name : String
  display_name : String
  /// 聚合函数（SUM/COUNT/…）。
  agg_func : String
  expression : String
  format : String
  currency_unit : String
  side : String
  entity_field_id : String
  meta_entity : String
  business_domain_id : String
}

///|
/// 语义层维度最小面（闭裁决 (d)：_NopMetaEntityDimension PROP 投影）。
#derive(Eq, Debug)
pub(all) struct NopMetaEntityDimension {
  dimension_id : String
  dimension_name : String
  display_name : String
  dimension_type : String
  granularity : String
  format : String
  sort_order : Int32
  side : String
  entity_field_id : String
  meta_entity : String
  business_domain_id : String
}

///|
/// 语义类型最小面（闭裁决 (d)：_NopMetaSemanticType PROP 投影）。
#derive(Eq, Debug)
pub(all) struct NopMetaSemanticType {
  semantic_type_id : String
  type_name : String
  display_name : String
  description : String
  applicable_to : String
}
