/// NFACompiler projection — pattern chain → NFA state graph (upstream
/// nfa/compiler/NFACompiler.java 1123L + NFAStateNameHandler.java).
///
/// Compiled shapes per pattern step (Flink-derived semantics upstream ports):
/// - final state `$endState$`;
/// - each step's state: TAKE (its condition) → following state; looping
///   steps add a self TAKE loop;
/// - IGNORE edges implement the consuming strategy of the step: SKIP_TILL_NEXT
///   / SKIP_TILL_ANY ignore-to-self; STRICT (next) ignores only from the
///   begin state; NOT wraps add a Stop-state TAKE (malformed path discard).
/// Degraded (README): times(from..to) bounded counting states are collapsed
/// to looping + Times declaration face; timeout handling (Pending states) is
/// host-bound.

///|
let ending_state_name : String = "$endState$"

///|
/// Pattern chain (latest step → begin) → compiled NFA states.
pub fn[T] compile_nfa(
  last : Pattern[T],
  timeout_handling : Bool,
) -> Nfa[T] raise CepError {
  let states : Array[State[T]] = []
  let final_state : State[T] = State::new(ending_state_name, Final)
  states.push(final_state)
  // walk the chain from the latest step back to begin
  let chain : Array[Pattern[T]] = []
  let mut cursor : Pattern[T]? = Some(last)
  while cursor is Some(p) {
    chain.push(p)
    cursor = p.previous
  }
  // chain[0] is the latest step; compile backwards so each step's TAKE
  // targets the following step's state (or the final state)
  let mut following : String? = Some(ending_state_name)
  let mut window_time : Int64 = 0L
  let window_times : Map[String, Int64] = Map([])
  let mut i = 0
  while i < chain.length() {
    let pattern = chain[i]
    check_pattern_name(pattern.name)
    for other in states {
      if other.name == pattern.name {
        raise EMalformedPattern("Duplicate pattern name: \{pattern.name}")
      }
    }
    let state : State[T] = State::new(
      pattern.name,
      if i == chain.length() - 1 {
        Start
      } else {
        Normal
      },
    )
    let target_name = match following {
      Some(t) => t
      None => ending_state_name
    }
    // NOT wraps: TAKE with the negated condition into a Stop state kills the
    // path when the unwanted event occurs; TAKE to the target keeps going
    // when the condition does NOT match the unwanted shape
    match pattern.quantifier.consuming {
      NotNext | NotFollow => {
        // upstream createMiddleStates NOT_NEXT shape: the NOT state proceeds
        // to a Stop state on the unwanted condition (path discard) and
        // ignores onward on the negated condition. NOT_FOLLOW is converted
        // into edge conditions upstream; this projection keeps the same
        // stop-face shape (degradation noted in the module README).
        let stop_name = pattern.name + "-stop"
        let stop : State[T] = State::new(stop_name, Stop)
        states.push(stop)
        state.add_proceed(stop_name, pattern.condition)
        state.add_ignore(
          target_name,
          Some(
            CNot(
              match pattern.condition {
                Some(c) => c
                None => CTrue
              },
            ),
          ),
        )
      }
      _ => {
        state.add_take(target_name, pattern.condition)
        if has_prop(pattern.quantifier, Looping) {
          // looping: self TAKE loop + ignore-self (skip till next/any face)
          state.add_take(pattern.name, pattern.condition)
        }
        match pattern.quantifier.consuming {
          SkipTillNext | SkipTillAny =>
            state.add_ignore(pattern.name, pattern.condition)
          _ => ()
        }
      }
    }
    states.push(state)
    // within face: the latest step's window applies to the whole pattern
    match pattern.within_ms {
      Some(w) => {
        window_time = w
        let _ = window_times.set(pattern.name, w)
      }
      None => ()
    }
    following = Some(pattern.name)
    i += 1
  }
  Nfa::new(states, window_time, window_times, timeout_handling)
}

///|
/// NFAStateNameHandler.checkNameUniqueness projection: names must be
/// non-empty and not the reserved ending-state name.
fn check_pattern_name(name : String) -> Unit raise CepError {
  if name.is_empty() {
    raise EMalformedPattern("Pattern name must not be empty")
  }
  if name == ending_state_name {
    raise EMalformedPattern("Pattern name '\{name}' is reserved (ending state)")
  }
}

///|
/// canProduceEmptyMatches projection: a pattern whose begin step (or any
/// step with an optional/looping quantifier chained from begin) can match
/// without consuming an event.
pub fn[T] can_produce_empty_matches(last : Pattern[T]) -> Bool {
  let mut cursor : Pattern[T]? = Some(last)
  while cursor is Some(p) {
    if has_prop(p.quantifier, Optional) || has_prop(p.quantifier, Looping) {
      return true
    }
    cursor = p.previous
  }
  false
}
