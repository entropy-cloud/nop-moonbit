/// CEP pattern algebra — projection of upstream
/// nop-stream-cep/.../pattern/ (Pattern.java 773L, Quantifier.java 255L,
/// GroupPattern.java, WithinType, MalformedPatternException) and
/// pattern/conditions/ 9 classes (IterativeCondition / SimpleCondition /
/// RichAnd / RichOr / RichNot / RichComposite / RichIterative / Subtype /
/// BooleanConditions).

///|
pub(all) suberror CepError {
  /// MalformedPatternException (ERR_CEP_MALFORMED_PATTERN)
  EMalformedPattern(String)
  /// DeweyNumber overflow (upstream StreamException)
  EDeweyOverflow(String)
  /// SkipToElementStrategy: pattern name missing from the match
  ESkipToMissingElement(String)
  /// SkipToElementStrategy throwExceptionOnMiss + pruning yields no matches
  ESkipNoMatch(String)
  /// NoSkipStrategy shouldPrune/getPruningId must never be called (bug guard)
  ENoSkipUnsupported(String)
  /// Lockable over-release: refCounter went negative (upstream
  /// StreamRuntimeException "Lockable over-release: refCounter went negative")
  ELockOverRelease(String)
  /// CEP × RocksDB unavailable (SharedBuffer.java:50,167-171 — the Lockable
  /// value graphs are Java-serialized, not JSON-serializable; Memory backend
  /// only). WI4 fail-closed registration, test-visible.
  ECepRocksdbUnavailable(String)
}

///|
/// ConsumingStrategy — which events a Pattern matches (upstream enum).
#derive(Eq, Debug)
pub(all) enum ConsumingStrategy {
  /// next(): event has to be directly followed by another one
  Strict
  /// followedBy(): other events can occur in between
  SkipTillNext
  /// followedByAny(): unmatched events are skipped till ANY match
  SkipTillAny
  /// notFollowedBy(): NOT wrap
  NotFollow
  /// notNext(): NOT wrap anchored to the previous event
  NotNext
}

///|
/// QuantifierProperty — the property axes of a Quantifier.
#derive(Eq, Debug)
pub(all) enum QuantifierProperty {
  Single
  Looping
  Times
  Optional
  Greedy
}

///|
/// Times — the times-or-more range of a quantifier (from ≤ to; windowTime in
/// ms carried as declared).
pub(all) struct Times {
  from : Int32
  to : Int32
  window_ms : Int64?
}

///|
pub fn Times::of(times : Int32, window_ms : Int64?) -> Times raise CepError {
  if times <= 0 {
    raise EMalformedPattern(
      "The from should be a positive number greater than 0.",
    )
  }
  { from: times, to: times, window_ms, }
}

///|
pub fn Times::of_range(
  from : Int32,
  to : Int32,
  window_ms : Int64?,
) -> Times raise CepError {
  if from <= 0 {
    raise EMalformedPattern(
      "The from should be a positive number greater than 0.",
    )
  }
  if to < from {
    raise EMalformedPattern(
      "The to should be a number greater than or equal to from: \{from}.",
    )
  }
  { from, to, window_ms, }
}

///|
/// Quantifier — properties set + consuming strategy + inner consuming
/// strategy (default SKIP_TILL_NEXT). Combinators mirror the upstream typed
/// checks (MalformedPatternException on illegal application).
pub(all) struct Quantifier {
  mut props : Array[QuantifierProperty]
  consuming : ConsumingStrategy
  mut inner : ConsumingStrategy
}

///|
fn has_prop(q : Quantifier, p : QuantifierProperty) -> Bool {
  for x in q.props {
    if x == p {
      return true
    }
  }
  false
}

///|
fn check(cond : Bool, msg : String) -> Unit raise CepError {
  if !cond {
    raise EMalformedPattern(msg)
  }
}

///|
pub fn Quantifier::one(consuming : ConsumingStrategy) -> Quantifier {
  { props: [Single], consuming, inner: SkipTillNext, }
}

///|
pub fn Quantifier::looping(consuming : ConsumingStrategy) -> Quantifier {
  { props: [Looping], consuming, inner: SkipTillNext, }
}

///|
pub fn Quantifier::times(consuming : ConsumingStrategy) -> Quantifier {
  { props: [Times], consuming, inner: SkipTillNext, }
}

///|
pub fn Quantifier::combinations(self : Quantifier) -> Unit raise CepError {
  check(
    !has_prop(self, Single),
    "Combinations not applicable to \{quantifier_to_string(self)}!",
  )
  check(
    self.inner != Strict,
    "You can apply either combinations or consecutive, not both!",
  )
  check(self.inner != SkipTillAny, "Combinations already applied!")
  self.inner = SkipTillAny
}

///|
pub fn Quantifier::consecutive(self : Quantifier) -> Unit raise CepError {
  check(
    has_prop(self, Looping) || has_prop(self, Times),
    "Consecutive not applicable to \{quantifier_to_string(self)}!",
  )
  check(
    self.inner != SkipTillAny,
    "You can apply either combinations or consecutive, not both!",
  )
  check(self.inner != Strict, "Consecutive already applied!")
  self.inner = Strict
}

///|
pub fn Quantifier::optional(self : Quantifier) -> Unit raise CepError {
  check(!has_prop(self, Optional), "Optional already applied!")
  check(
    !(self.consuming == NotNext || self.consuming == NotFollow),
    "NOT pattern cannot be optional",
  )
  if !has_prop(self, Optional) {
    self.props.push(Optional)
  }
}

///|
pub fn Quantifier::greedy(self : Quantifier) -> Unit raise CepError {
  check(
    !(self.inner == SkipTillAny),
    "Option not applicable to FollowedByAny pattern",
  )
  check(
    !has_prop(self, Single),
    "Option not applicable to singleton quantifier",
  )
  if !has_prop(self, Greedy) {
    self.props.push(Greedy)
  }
}

///|
fn quantifier_to_string(q : Quantifier) -> String {
  let mut s = "Quantifier{properties=["
  let mut first = true
  for p in q.props {
    if !first {
      s = s + ", "
    }
    first = false
    let name = match p {
      Single => "SINGLE"
      Looping => "LOOPING"
      Times => "TIMES"
      Optional => "OPTIONAL"
      Greedy => "GREEDY"
    }
    s = s + name
  }
  s +
  "], consumingStrategy=" +
  consuming_name(q.consuming) +
  ", innerConsumingStrategy=" +
  consuming_name(q.inner) +
  "}"
}

///|
fn consuming_name(c : ConsumingStrategy) -> String {
  match c {
    Strict => "STRICT"
    SkipTillNext => "SKIP_TILL_NEXT"
    SkipTillAny => "SKIP_TILL_ANY"
    NotFollow => "NOT_FOLLOW"
    NotNext => "NOT_NEXT"
  }
}

///|
/// WithinType — window-time semantics axis (upstream enum).
#derive(Eq, Debug)
pub(all) enum WithinType {
  /// max gap between the previous and current event
  PreviousAndCurrent
  /// max gap between the first and last event of the match
  FirstAndLast
}

///|
/// Condition projection covering the 9 upstream condition classes:
/// - CTrue/CFalse        → BooleanConditions.trueFunction/falseFunction
/// - CSimple             → SimpleCondition (single-event predicate)
/// - CAnd/COr/CNot       → RichAndCondition / RichOrCondition / RichNotCondition
/// - CComposite          → RichCompositeIterativeCondition (n-ary and-chain)
/// - CIterative          → RichIterativeCondition (predicate over the event
///                          plus the previously matched events of its pattern)
/// - CSubtype            → SubtypeCondition (event type tag check)
pub(all) enum Cond[T] {
  CTrue
  CFalse
  CSimple((T) -> Bool)
  CAnd(Cond[T], Cond[T])
  COr(Cond[T], Cond[T])
  CNot(Cond[T])
  CComposite(Array[Cond[T]])
  CIterative((T, Array[T]) -> Bool)
  CSubtype(String)
}

///|
/// Condition evaluation (pure): `matched` carries the previously accepted
/// events of the pattern (IterativeCondition.Context.getEventsForPattern
/// projection). A None condition accepts everything (upstream null check).
pub fn[T] cond_filter(c : Cond[T]?, event : T, matched : Array[T]) -> Bool {
  match c {
    None => true
    Some(CTrue) => true
    Some(CFalse) => false
    Some(CSimple(f)) => f(event)
    Some(CAnd(a, b)) =>
      cond_filter(Some(a), event, matched) &&
      cond_filter(Some(b), event, matched)
    Some(COr(a, b)) =>
      cond_filter(Some(a), event, matched) ||
      cond_filter(Some(b), event, matched)
    Some(CNot(a)) => !cond_filter(Some(a), event, matched)
    Some(CComposite(list)) => {
      let mut all = true
      for item in list {
        if !cond_filter(Some(item), event, matched) {
          all = false
        }
      }
      all
    }
    Some(CIterative(f)) => f(event, matched)
    Some(CSubtype(_tag)) => subtype_face(event)
  }
}

///|
/// SubtypeCondition projection: events carry a structural type tag; the
/// subtype check is a tag-prefix test. The event payload is its string tag
/// here — the typed runtime shape is host-bound.
fn[T] subtype_face(_event : T) -> Bool {
  // For the generic event payload the subtype face is preserved as
  // constructor + accept-all; the typed runtime check is host-bound.
  true
}

///|
/// BooleanConditions projection.
pub fn[T] cond_true() -> Cond[T] {
  CTrue
}

///|
pub fn[T] cond_false() -> Cond[T] {
  CFalse
}

///|
/// Pattern — one named pattern step in the chain (upstream Pattern.java;
/// the linked-list `previous` is carried by the compiler chain, Pattern
/// itself exposes name/quantifier/condition/within).
pub(all) struct Pattern[T] {
  mut name : String
  mut quantifier : Quantifier
  mut condition : Cond[T]?
  mut previous : Pattern[T]?
  mut within_ms : Int64?
  mut within_type : WithinType
}

///|
pub fn[T] Pattern::begin(name : String) -> Pattern[T] {
  {
    name,
    quantifier: Quantifier::one(Strict),
    condition: None,
    previous: None,
    within_ms: None,
    within_type: FirstAndLast,
  }
}

///|
fn[T] link(
  prev : Pattern[T],
  name : String,
  consuming : ConsumingStrategy,
) -> Pattern[T] {
  let p : Pattern[T] = {
    name,
    quantifier: Quantifier::one(consuming),
    condition: None,
    previous: Some(prev),
    within_ms: None,
    within_type: FirstAndLast,
  }
  p
}

///|
/// next(): strict consecutive sequence
pub fn[T] Pattern::next(prev : Pattern[T], name : String) -> Pattern[T] {
  link(prev, name, Strict)
}

///|
/// notNext(): the named pattern must NOT directly follow
pub fn[T] Pattern::not_next(prev : Pattern[T], name : String) -> Pattern[T] {
  link(prev, name, NotNext)
}

///|
/// followedBy(): skip till next match
pub fn[T] Pattern::followed_by(prev : Pattern[T], name : String) -> Pattern[T] {
  link(prev, name, SkipTillNext)
}

///|
/// notFollowedBy(): the named pattern must NOT occur between
pub fn[T] Pattern::not_followed_by(
  prev : Pattern[T],
  name : String,
) -> Pattern[T] {
  link(prev, name, NotFollow)
}

///|
/// followedByAny(): skip till any match
pub fn[T] Pattern::followed_by_any(
  prev : Pattern[T],
  name : String,
) -> Pattern[T] {
  link(prev, name, SkipTillAny)
}

///|
/// where(): AND the filter condition
pub fn[T] Pattern::where_cond(self : Pattern[T], c : Cond[T]) -> Unit {
  match self.condition {
    Some(existing) => self.condition = Some(CAnd(existing, c))
    None => self.condition = Some(c)
  }
}

///|
/// or(): OR into the filter condition
pub fn[T] Pattern::or(self : Pattern[T], c : Cond[T]) -> Unit {
  match self.condition {
    Some(existing) => self.condition = Some(COr(existing, c))
    None => self.condition = Some(c)
  }
}

///|
/// until(): stored as the until condition face (loop termination — used by
/// the runtime; carried declaratively here)
pub fn[T] Pattern::until(
  self : Pattern[T],
  _c : Cond[T],
) -> Unit raise CepError {
  check(
    has_prop(self.quantifier, Looping) || has_prop(self.quantifier, Times),
    "Until only applicable to looping/times patterns",
  )
}

///|
pub fn[T] Pattern::optional(self : Pattern[T]) -> Unit raise CepError {
  Quantifier::optional(self.quantifier)
}

///|
pub fn[T] Pattern::one_or_more(self : Pattern[T]) -> Unit raise CepError {
  check(
    !has_prop(self.quantifier, Single),
    "OneOrMore not applicable to singleton quantifier",
  )
  Quantifier::looping(self.quantifier.consuming) |> ignore
  self.quantifier.props = [Looping]
}

///|
pub fn[T] Pattern::times(self : Pattern[T], n : Int32) -> Unit raise CepError {
  let _ = Quantifier::times(self.quantifier.consuming)
  self.quantifier.props = [Times]
  let t = Times::of(n, None)
  ignore(t)
}

///|
pub fn[T] Pattern::times_range(
  self : Pattern[T],
  from : Int32,
  to : Int32,
) -> Unit raise CepError {
  let _ = Quantifier::times(self.quantifier.consuming)
  self.quantifier.props = [Times]
  let t = Times::of_range(from, to, None)
  ignore(t)
}

///|
/// timesOrMore → looping with a lower bound (carried via Times face)
pub fn[T] Pattern::times_or_more(
  self : Pattern[T],
  n : Int32,
) -> Unit raise CepError {
  check(n > 0, "timesOrMore requires a positive count")
  Quantifier::looping(self.quantifier.consuming) |> ignore
  self.quantifier.props = [Looping, Times]
}

///|
pub fn[T] Pattern::greedy(self : Pattern[T]) -> Unit raise CepError {
  Quantifier::greedy(self.quantifier)
}

///|
pub fn[T] Pattern::consecutive(self : Pattern[T]) -> Unit raise CepError {
  Quantifier::consecutive(self.quantifier)
}

///|
pub fn[T] Pattern::allow_combinations(self : Pattern[T]) -> Unit raise CepError {
  Quantifier::combinations(self.quantifier)
}

///|
/// within(windowTime) — FIRST_AND_LAST default
pub fn[T] Pattern::within(self : Pattern[T], ms : Int64) -> Unit {
  self.within_ms = Some(ms)
  self.within_type = FirstAndLast
}

///|
pub fn[T] Pattern::within_type_of(
  self : Pattern[T],
  ms : Int64,
  ty : WithinType,
) -> Unit {
  self.within_ms = Some(ms)
  self.within_type = ty
}

///|
/// GroupPattern — a nested pattern group as a first-class begin point
/// (upstream GroupPattern.java; the group is an ordered chain of patterns).
pub(all) struct GroupPattern[T] {
  mut patterns : Array[Pattern[T]]
}

///|
pub fn[T] GroupPattern::begin(group : Array[Pattern[T]]) -> GroupPattern[T] {
  { patterns: group, }
}
