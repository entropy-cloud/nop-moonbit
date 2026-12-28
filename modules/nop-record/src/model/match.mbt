/// Peek-match predicate face (Closed Adjudication (c) — OWN restricted
/// predicate DSL, no xlang dependency): upstream
/// nop-format/nop-record/src/main/java/io/nop/record/match/ IPeekMatchRule /
/// IPeekMatchCondition / IPeekMatchConditionChecker with the node shapes
/// from PeekMatchRuleParser (Condition / LogicalExpr / NotExpr / Rule /
/// MatchRule). The AST + evaluator live here (switchOnRule hangs off
/// _RecordFieldMeta._switchOnRule); the DSL text parser + text-buffer
/// checker live in src/mapping.

///|
/// Condition value literal: string ('value') or hex bytes (0x..).
pub(all) enum PeekValue {
  PVStr(String)
  PVBytes(Array[Int32])
}

///|
/// GET(offset,length) == value condition node (PeekMatchRuleParser.Condition;
/// upstream operator is the tokenized `==` equality only).
pub(all) struct PeekCondition {
  offset : Int32
  length : Int32
  value : PeekValue
}

///|
/// Expression tree: condition / and / or / not / wildcard.
pub(all) enum PeekExpr {
  PCond(PeekCondition)
  PAnd(PeekExpr, PeekExpr)
  POr(PeekExpr, PeekExpr)
  PNot(PeekExpr)
  PWildcard
}

///|
/// Evaluate one expression against the injected condition predicate —
/// short-circuit semantics ported from PeekMatchRuleParser.LogicalExpr.
/// evaluate (or: left true -> true; and: left false -> false; NotExpr ->
/// negation). The upstream IPeekMatchConditionChecker port is projected as a
/// first-class predicate closure (toolchain limitation: readonly traits
/// cannot be implemented across packages — README key findings).
pub fn PeekExpr::eval(self : PeekExpr, check : (PeekCondition) -> Bool) -> Bool {
  match self {
    PCond(c) => check(c)
    PAnd(l, r) => if l.eval(check) { r.eval(check) } else { false }
    POr(l, r) => if l.eval(check) { true } else { r.eval(check) }
    PNot(e) => !e.eval(check)
    PWildcard => true
  }
}

///|
/// One rule: condition => resultType; cond=None is the `*` wildcard rule
/// (always matches).
pub(all) struct PeekRule {
  cond : PeekExpr?
  result_type : String
}

///|
/// MatchRule face: ordered rules, first match wins (PeekMatchRuleParser.
/// MatchRule.match — wildcard or satisfied condition returns resultType,
/// no match returns None).
pub(all) struct PeekMatchRule {
  rules : Array[PeekRule]
}

///|
/// First-match dispatch over the injected condition predicate.
pub fn PeekMatchRule::match_rule(
  self : PeekMatchRule,
  check : (PeekCondition) -> Bool,
) -> String? {
  for rule in self.rules {
    match rule.cond {
      None => return Some(rule.result_type)
      Some(cond) => if cond.eval(check) { return Some(rule.result_type) }
    }
  }
  None
}
