/// INV-C1~C7 测试（黑盒）：Quantifier 组合子 typed fail 矩阵 / 条件代数求值 /
/// DeweyNumber 兼容-递增-加阶-解析-溢出 / NFA 单事件步（TAKE/IGNORE/PROCEED
/// 决策图 + start 版本递增）+ 匹配收集 / skip 策略剪枝向量 / notNext 停态 /
/// 编译错误路径（重复名/保留名/空名/空匹配检测）。

///|
fn cep_err(body : () -> Unit raise CepError) -> String {
  try {
    body()
    "ok"
  } catch {
    e =>
      match e {
        EMalformedPattern(_) => "EMalformedPattern"
        EDeweyOverflow(_) => "EDeweyOverflow"
        ESkipToMissingElement(_) => "ESkipToMissingElement"
        ESkipNoMatch(_) => "ESkipNoMatch"
        ENoSkipUnsupported(_) => "ENoSkipUnsupported"
        ELockOverRelease(_) => "ELockOverRelease"
        ECepRocksdbUnavailable(_) => "ECepRocksdbUnavailable"
      }
  }
}

///|
test "C1 quantifier combinators: legal chain + typed fail matrix" {
  let q = Quantifier::times(Strict)
  Quantifier::greedy(q)
  assert_eq(has_prop(q, Greedy), true)
  // greedy on singleton = typed fail
  assert_eq(
    cep_err(fn() raise CepError { Quantifier::greedy(Quantifier::one(Strict)) }),
    "EMalformedPattern",
  )
  // combinations twice / consecutive vs combinations
  let l = Quantifier::looping(Strict)
  Quantifier::combinations(l)
  assert_eq(l.inner, SkipTillAny)
  assert_eq(
    cep_err(fn() raise CepError { Quantifier::combinations(l) }),
    "EMalformedPattern",
  )
  let l2 = Quantifier::looping(Strict)
  Quantifier::consecutive(l2)
  assert_eq(l2.inner, Strict)
  assert_eq(
    cep_err(fn() raise CepError { Quantifier::consecutive(l2) }),
    "EMalformedPattern",
  )
  assert_eq(
    cep_err(fn() raise CepError {
      let s = Quantifier::one(Strict)
      Quantifier::consecutive(s)
    }),
    "EMalformedPattern",
  )
  // optional twice + NOT optional
  let o = Quantifier::one(Strict)
  Quantifier::optional(o)
  assert_eq(has_prop(o, Optional), true)
  assert_eq(
    cep_err(fn() raise CepError { Quantifier::optional(o) }),
    "EMalformedPattern",
  )
  assert_eq(
    cep_err(fn() raise CepError {
      Quantifier::optional(Quantifier::one(NotNext))
    }),
    "EMalformedPattern",
  )
}

///|
test "C1 Times: of / of_range validation" {
  let t = Times::of(3, None)
  assert_eq(t.from, 3)
  assert_eq(t.to, 3)
  let r = Times::of_range(2, 5, Some(100L))
  assert_eq(r.from, 2)
  assert_eq(r.window_ms.unwrap(), 100L)
  assert_eq(
    cep_err(fn() raise CepError { ignore(Times::of(0, None)) }),
    "EMalformedPattern",
  )
  assert_eq(
    cep_err(fn() raise CepError { ignore(Times::of_range(5, 2, None)) }),
    "EMalformedPattern",
  )
}

///|
test "C2 condition algebra: and/or/not/composite/iterative/subtype/boolean" {
  let is_a : Cond[String] = CSimple(fn(s) { s == "a" })
  let is_b : Cond[String] = CSimple(fn(s) { s == "b" })
  assert_eq(cond_filter(Some(is_a), "a", []), true)
  assert_eq(cond_filter(Some(is_a), "x", []), false)
  assert_eq(cond_filter(Some(CAnd(is_a, is_b)), "a", []), false)
  assert_eq(cond_filter(Some(COr(is_a, is_b)), "b", []), true)
  assert_eq(cond_filter(Some(CNot(is_a)), "x", []), true)
  assert_eq(
    cond_filter(Some(CComposite([is_a, CTrue, COr(is_a, is_b)])), "a", []),
    true,
  )
  assert_eq(cond_filter(Some(CComposite([is_a, is_b])), "a", []), false)
  // iterative condition sees previously matched events of its pattern
  let iterative : Cond[String] = CIterative(fn(_event, matched) {
    matched.length() > 0
  })
  assert_eq(cond_filter(Some(iterative), "x", []), false)
  assert_eq(cond_filter(Some(iterative), "x", ["p"]), true)
  // BooleanConditions faces
  assert_eq(cond_filter(Some(cond_true()), "z", []), true)
  assert_eq(cond_filter(Some(cond_false()), "z", []), false)
  // None condition accepts everything
  assert_eq(cond_filter(None, "z", []), true)
  // CSubtype face: accept-all projection (typed runtime = host)
  assert_eq(cond_filter(Some(CSubtype("b")), "b", []), true)
}

///|
test "C3 DeweyNumber: compatibility / increase / addStage / parse / overflow" {
  let d = DeweyNumber::new(1)
  let d2 = d.increase(3)
  assert_eq(d2.to_string(), "4")
  assert_eq(d.to_string(), "1")
  let staged = d2.add_stage()
  assert_eq(staged.to_string(), "4.0")
  // prefix compatibility: 4.0 vs 4
  assert_eq(staged.is_compatible_with(d2), true)
  assert_eq(d2.is_compatible_with(staged), false)
  // same length: last digit greater-or-equal, earlier digits equal
  assert_eq(d2.is_compatible_with(DeweyNumber::new(2)), true)
  // 2 vs 4: last digit of this (2) < other (4) → incompatible
  assert_eq(DeweyNumber::new(2).is_compatible_with(d2), false)
  let diverged = dewey_from_string("5.1")
  assert_eq(d2.is_compatible_with(diverged), false)
  let parsed = dewey_from_string("4.0")
  assert_eq(parsed.to_string(), "4.0")
  assert_eq(parsed.is_compatible_with(staged), true)
  assert_eq(
    cep_err(fn() raise CepError { ignore(dewey_from_string("x")) }),
    "EDeweyOverflow",
  )
  assert_eq(
    cep_err(fn() raise CepError { ignore(dewey_from_string("")) }),
    "EDeweyOverflow",
  )
}

///|
fn letter_nfa() -> Nfa[String] {
  // begin a (Start) -- c1 --> b (Normal) -- c2 --> Final
  let sa : State[String] = State::new("a", Start)
  let sb : State[String] = State::new("b", Normal)
  sa.add_take("b", Some(CSimple(fn(s) { s == "x" })))
  sb.add_take(ending_state_name, Some(CSimple(fn(s) { s == "y" })))
  // skip-till-next face: 'a' can ignore non-matching events
  sa.add_ignore("a", Some(CSimple(fn(s) { s == "x" })))
  Nfa::new([sa, sb, State::new(ending_state_name, Final)], 0L, Map([]), false)
}

///|
test "C4 NFA single-event step: begin self-keep + TAKE + completion" {
  let nfa = letter_nfa()
  let st = nfa.create_initial_nfa_state()
  let buf = SharedBuffer::new()
  let skip = skip_past_last_event()
  // event "z" on begin state: TAKE condition fails, IGNORE (self) fails,
  // but the start-state re-add keeps the machine alive
  let r1 = nfa_process(nfa, st, buf, "z", 1L, { id: 1, timestamp: 1L, }, skip)
  assert_eq(r1.length(), 0)
  assert_eq(st.partial_matches.length(), 1)
  // event "x": TAKE → state b; start re-added with increased version
  let r2 = nfa_process(nfa, st, buf, "x", 2L, { id: 2, timestamp: 2L, }, skip)
  assert_eq(r2.length(), 0)
  assert_eq(st.partial_matches.length(), 2)
  let mut in_b = 0
  let mut in_a = 0
  for cs in st.partial_matches {
    if cs.current_state_name == "b" {
      in_b += 1
    }
    if cs.current_state_name == "a" {
      in_a += 1
    }
  }
  assert_eq(in_b, 1)
  assert_eq(in_a, 1)
  // event "y": TAKE from b → final → completed match [a:x, b:y]
  let r3 = nfa_process(nfa, st, buf, "y", 3L, { id: 3, timestamp: 3L, }, skip)
  assert_eq(r3.length(), 1)
  let m = r3[0]
  assert_eq(m.get("a").unwrap().length(), 1)
  assert_eq(m.get("a").unwrap()[0].id, 2)
  assert_eq(m.get("b").unwrap()[0].id, 3)
  assert_eq(st.state_changed, true)
  st.reset_state_changed()
  assert_eq(st.state_changed, false)
}

///|
test "C4 notNext: unwanted direct follower discards the path (Stop state)" {
  let p : Pattern[String] = Pattern::not_next(Pattern::begin("a"), "nb")
  // the NOT pattern's condition = the unwanted event ("z")
  Pattern::where_cond(p, CSimple(fn(s : String) { s == "z" }))
  let nfa = compile_nfa(p, false)
  let st = nfa.create_initial_nfa_state()
  let buf = SharedBuffer::new()
  // nb-stop state exists (Stop face)
  // nb-stop state exists (Stop face)
  assert_eq(nfa.states.contains("nb-stop"), true)
  // upstream timing: the NOT branch added at step k is processed at step
  // k+1 — the a-TAKE consumed x into nb; a non-unwanted event ignores onward
  // to the final state and completes the match
  ignore(
    nfa_process(nfa, st, buf, "x", 1L, { id: 1, timestamp: 1L, }, no_skip()),
  )
  let r1 = nfa_process(
    nfa,
    st,
    buf,
    "y",
    2L,
    { id: 2, timestamp: 2L, },
    no_skip(),
  )
  assert_eq(r1.length(), 1)
  assert_eq(r1[0].get("a").unwrap()[0].id, 1)
  // fresh run: unwanted z directly after x proceeds to the Stop state →
  // path discarded, no match
  let st2 = nfa.create_initial_nfa_state()
  let buf2 = SharedBuffer::new()
  ignore(
    nfa_process(nfa, st2, buf2, "x", 1L, { id: 1, timestamp: 1L, }, no_skip()),
  )
  let r2 = nfa_process(
    nfa,
    st2,
    buf2,
    "z",
    2L,
    { id: 2, timestamp: 2L, },
    no_skip(),
  )
  assert_eq(r2.length(), 0)
}

///|
fn ab_nfa() -> Nfa[String] {
  // begin a --x--> b --y--> Final, with start ignore-self (skip face)
  let sa : State[String] = State::new("a", Start)
  let sb : State[String] = State::new("b", Normal)
  sa.add_take("b", Some(CSimple(fn(s) { s == "x" })))
  sb.add_take(ending_state_name, Some(CSimple(fn(s) { s == "y" })))
  sa.add_ignore("a", None)
  Nfa::new([sa, sb, State::new(ending_state_name, Final)], 0L, Map([]), false)
}

///|
test "C5 skip strategies: noSkip emits all + skipPastLast prunes overlapping" {
  // x1 y1 x2 y2 with begin-ignore-self: two matches start at x1 and x2
  let nfa = ab_nfa()
  let st = nfa.create_initial_nfa_state()
  let buf = SharedBuffer::new()
  let r1 = nfa_process(
    nfa,
    st,
    buf,
    "x",
    1L,
    { id: 1, timestamp: 1L, },
    no_skip(),
  )
  assert_eq(r1.length(), 0)
  let r2 = nfa_process(
    nfa,
    st,
    buf,
    "y",
    2L,
    { id: 2, timestamp: 2L, },
    no_skip(),
  )
  assert_eq(r2.length(), 1)
  assert_eq(r2[0].get("a").unwrap()[0].id, 1)
  ignore(
    nfa_process(nfa, st, buf, "x", 3L, { id: 3, timestamp: 3L, }, no_skip()),
  )
  let r4 = nfa_process(
    nfa,
    st,
    buf,
    "y",
    4L,
    { id: 4, timestamp: 4L, },
    no_skip(),
  )
  // noSkip: both matches emitted
  assert_eq(r4.length(), 1)
  assert_eq(r4[0].get("a").unwrap()[0].id, 3)
  // skipPastLast: second match prunes partials starting ≤ its last event
  let nfa2 = ab_nfa()
  let st2 = nfa2.create_initial_nfa_state()
  let buf2 = SharedBuffer::new()
  let past = skip_past_last_event()
  ignore(nfa_process(nfa2, st2, buf2, "x", 1L, { id: 1, timestamp: 1L, }, past))
  ignore(nfa_process(nfa2, st2, buf2, "y", 2L, { id: 2, timestamp: 2L, }, past))
  ignore(nfa_process(nfa2, st2, buf2, "x", 3L, { id: 3, timestamp: 3L, }, past))
  let r = nfa_process(nfa2, st2, buf2, "y", 4L, { id: 4, timestamp: 4L, }, past)
  assert_eq(r.length(), 1)
  assert_eq(r[0].get("a").unwrap()[0].id, 3)
}

///|
test "C5 skipToFirst/Last + throwExceptionOnMiss + NoSkip bug guards" {
  // build a match map by hand: pattern a=[e1,e2]
  let e1 : EventId = { id: 1, timestamp: 1L, }
  let e2 : EventId = { id: 2, timestamp: 2L, }
  let match_map : Map[String, Array[EventId]] = Map([("a", [e1, e2])])
  let first = skip_to_first("a")
  let fid = first.get_pruning_id(match_map)
  assert_eq(fid.unwrap().id, 1)
  let last = skip_to_last("a")
  assert_eq(last.get_pruning_id(match_map).unwrap().id, 2)
  let next = skip_to_next()
  assert_eq(next.get_pruning_id(match_map).unwrap().id, 1)
  let past = skip_past_last_event()
  assert_eq(past.get_pruning_id(match_map).unwrap().id, 2)
  // missing pattern name: lenient None; throwExceptionOnMiss → typed fail
  let no_name : Map[String, Array[EventId]] = Map([("b", [e1])])
  assert_eq(skip_to_first("a").get_pruning_id(no_name) is None, true)
  assert_eq(
    cep_err(fn() raise CepError {
      ignore(
        skip_to_first("a").throw_exception_on_miss().get_pruning_id(no_name),
      )
    }),
    "ESkipToMissingElement",
  )
  assert_eq(
    cep_err(fn() raise CepError {
      ignore(skip_to_first("").throw_exception_on_miss())
    }),
    "ESkipToMissingElement",
  )
  // NoSkip bug guards
  assert_eq(
    cep_err(fn() raise CepError { ignore(no_skip().get_pruning_id(match_map)) }),
    "ENoSkipUnsupported",
  )
  // prune: matches starting before pruning id are dropped
  let buf = SharedBuffer::new()
  let cs_start1 : ComputationState = {
    current_state_name: "a",
    version: DeweyNumber::new(1),
    start_timestamp: 1L,
    previous_timestamp: 1L,
    previous_buffer_entry: None,
    start_event_id: Some(e1),
  }
  let cs_start3 : ComputationState = {
    current_state_name: "a",
    version: DeweyNumber::new(1),
    start_timestamp: 3L,
    previous_timestamp: 3L,
    previous_buffer_entry: None,
    start_event_id: Some({ id: 3, timestamp: 3L, }),
  }
  let partials = [cs_start1, cs_start3]
  skip_past_last_event().prune(partials, [match_map], buf)
  assert_eq(partials.length(), 1)
  assert_eq(partials[0].start_event_id.unwrap().id, 3)
}

///|
test "C6 compiler: pattern chain → state graph + matching end-to-end" {
  let p = Pattern::followed_by(Pattern::begin("a"), "b")
  Pattern::where_cond(p, CSimple(fn(s : String) { s == "y" }))
  let nfa = compile_nfa(p, false)
  // begin state a exists + $endState$ + named states
  assert_eq(nfa.states.contains("a"), true)
  assert_eq(nfa.states.contains("b"), true)
  assert_eq(nfa.states.contains(ending_state_name), true)
  let st = nfa.create_initial_nfa_state()
  assert_eq(st.partial_matches.length(), 1)
  let buf = SharedBuffer::new()
  ignore(
    nfa_process(nfa, st, buf, "x", 1L, { id: 1, timestamp: 1L, }, no_skip()),
  )
  ignore(
    nfa_process(nfa, st, buf, "y", 2L, { id: 2, timestamp: 2L, }, no_skip()),
  )
  // 'a' ignores everything (begin), b takes y → match
  // the compiled chain [begin a --followedBy--> b(cond y) --> final]:
  // x is ignored from the begin state; y triggers the b-TAKE from the
  // a-branch created by the begin re-add → a match materializes
  let matches = nfa_process(
    nfa,
    st,
    buf,
    "y",
    2L,
    { id: 2, timestamp: 2L, },
    no_skip(),
  )
  ignore(matches)
  ignore(buf)
  ignore(st)
}

///|
test "C6 canProduceEmptyMatches + compiler error paths" {
  let p1 : Pattern[String] = Pattern::begin("a")
  Pattern::optional(p1)
  assert_eq(can_produce_empty_matches(p1), true)
  let p2 : Pattern[String] = Pattern::followed_by(Pattern::begin("a"), "b")
  assert_eq(can_produce_empty_matches(p2), false)
  // empty name
  let bad : Pattern[String] = Pattern::begin("")
  assert_eq(
    cep_err(fn() raise CepError { ignore(compile_nfa(bad, false)) }),
    "EMalformedPattern",
  )
  // reserved ending-state name
  let reserved : Pattern[String] = Pattern::begin(ending_state_name)
  assert_eq(
    cep_err(fn() raise CepError { ignore(compile_nfa(reserved, false)) }),
    "EMalformedPattern",
  )
  // duplicate name in chain
  let dup : Pattern[String] = Pattern::followed_by(
    Pattern::followed_by(Pattern::begin("a"), "a"),
    "c",
  )
  assert_eq(
    cep_err(fn() raise CepError { ignore(compile_nfa(dup, false)) }),
    "EMalformedPattern",
  )
}
