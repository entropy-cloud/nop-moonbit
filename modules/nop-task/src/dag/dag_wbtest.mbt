/// INV-D1 dag 包测试：fail-fast 校验五守卫、环检测（_start 虚源）、确定性
/// 拓扑序（声明优先）、三通道就绪矩阵、choose/if/selector 路由、错误路径。

///|
fn graph_err_tag(e : Error) -> String {
  match e {
    EDuplicateStep(n) => "dup(\{n})"
    EMissingEnter => "missing_enter"
    EMissingExit => "missing_exit"
    EUnknownRef(a, b) => "unknown(\{a},\{b})"
    ELoop(n) => "loop(\{n})"
    EEnterWaitOverlap(n) => "enter_wait(\{n})"
    _ => "other"
  }
}

///|
fn expect_graph_err(
  f : () -> Unit raise GraphError,
  want : GraphError,
) -> Unit raise Error {
  try {
    f()
    assert_true(false)
  } catch {
    e => assert_eq(graph_err_tag(e), graph_err_tag(want))
  }
}

///|
fn ok_graph(f : () -> Unit raise GraphError) -> Unit raise Error {
  f() catch {
    _ => assert_true(false)
  }
}

///|
fn def(
  name : String,
  waits~ : Array[String] = [],
  wait_err~ : Array[String] = [],
  wait_comp~ : Array[String] = [],
  next~ : Array[String] = [],
  next_on_error~ : Array[String] = [],
) -> GraphStepDef {
  {
    name,
    wait_steps: waits,
    wait_error_steps: wait_err,
    wait_complete_steps: wait_comp,
    next,
    next_on_error,
  }
}

///|
fn graph(
  enter~ : Array[String],
  exit~ : Array[String],
  steps~ : Array[GraphStepDef],
) -> GraphTaskStepModel {
  { enter_steps: enter, exit_steps: exit, steps, }
}

///|
test "validate_graph: dup name fail-fast (ERR_TASK_DUPLICATE_STEP_IN_GRAPH)" {
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(graph(enter=["a"], exit=["a"], steps=[def("a"), def("a")]))
    },
    EDuplicateStep("a"),
  )
}

///|
test "validate_graph: missing enter / missing exit" {
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(graph(enter=[], exit=["a"], steps=[def("a")]))
    },
    EMissingEnter,
  )
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(graph(enter=["a"], exit=[], steps=[def("a")]))
    },
    EMissingExit,
  )
}

///|
test "validate_graph: unknown ref in steps and enter/exit sets" {
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(
        graph(enter=["a"], exit=["a"], steps=[def("a", next=["ghost"])]),
      )
    },
    EUnknownRef("a", "ghost"),
  )
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(graph(enter=["ghost"], exit=["a"], steps=[def("a")]))
    },
    EUnknownRef(START_NAME, "ghost"),
  )
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(graph(enter=["a"], exit=["ghost"], steps=[def("a")]))
    },
    EUnknownRef("_exit", "ghost"),
  )
}

///|
test "validate_graph: enter∩wait overlap hard fail (ERR_TASK_GRAPH_ENTER_WAIT_OVERLAP)" {
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(
        graph(enter=["a"], exit=["b"], steps=[def("a", waits=["b"]), def("b")]),
      )
    },
    EEnterWaitOverlap("a"),
  )
  // 三通道任一非空均算 wait（waitCompleteSteps 同判）
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(
        graph(enter=["a"], exit=["b"], steps=[
          def("a", wait_comp=["b"]),
          def("b"),
        ]),
      )
    },
    EEnterWaitOverlap("a"),
  )
}

///|
test "detect_loop: two-node cycle via wait channel (_start virtual source)" {
  let g = graph(enter=["a"], exit=["a"], steps=[
    def("a", waits=["b"]),
    def("b", waits=["a"]),
  ])
  assert_true(detect_loop(g) != None)
  // 菱形无环
  let diamond = graph(enter=["a"], exit=["d"], steps=[
    def("a"),
    def("b", waits=["a"]),
    def("c", waits=["a"]),
    def("d", waits=["b", "c"]),
  ])
  assert_eq(detect_loop(diamond), None)
  ok_graph(fn() raise GraphError { validate_graph(diamond) })
}

///|
test "topo_order: deterministic declaration-priority order (diamond)" {
  let diamond = graph(enter=["a"], exit=["d"], steps=[
    def("a"),
    def("b", waits=["a"]),
    def("c", waits=["a"]),
    def("d", waits=["b", "c"]),
  ])
  assert_eq(topo_order(diamond), ["a", "b", "c", "d"])
  // 声明序重排（c 先声明）→ 拓扑序随之（同层声明优先）
  let reordered = graph(enter=["a"], exit=["d"], steps=[
    def("a"),
    def("c", waits=["a"]),
    def("b", waits=["a"]),
    def("d", waits=["b", "c"]),
  ])
  assert_eq(topo_order(reordered), ["a", "c", "b", "d"])
  // next 引用同样构成边（无条件名称引用，闭裁决 (a)）
  let chained = graph(enter=["a"], exit=["b"], steps=[
    def("b"),
    def("a", next=["b"]),
  ])
  assert_eq(topo_order(chained), ["a", "b"])
}

///|
test "ready_set: three-channel wait arrival matrix" {
  // wait_steps=成功通道；wait_error_steps=错误通道；wait_complete_steps=完成通道
  let g = graph(enter=["a"], exit=["z"], steps=[
    def("z", waits=["ok"], wait_err=["bad"], wait_comp=["any"]),
  ])
  let ok : Set[String] = Set([])
  let bad : Set[String] = Set([])
  let any : Set[String] = Set([])
  // 三通道均未到达 → 不就绪
  assert_eq(ready_set(g, ok, bad, any, Set([])), [])
  // 仅成功通道 → 不就绪（错误/完成通道缺）
  ok.insert("ok")
  assert_eq(ready_set(g, ok, bad, any, Set([])), [])
  // 成功+错误 → 仍缺完成通道
  bad.insert("bad")
  assert_eq(ready_set(g, ok, bad, any, Set([])), [])
  // 三通道齐 → z 就绪
  any.insert("any")
  assert_eq(ready_set(g, ok, bad, any, Set([])), ["z"])
  // done 排除
  let done : Set[String] = Set::from_array(["z"])
  assert_eq(ready_set(g, ok, bad, any, done), [])
}

///|
test "ready_set: wait_error_steps satisfied only by error channel" {
  let g = graph(enter=["try"], exit=["handler"], steps=[
    def("handler", wait_err=["try"]),
  ])
  let ok : Set[String] = Set::from_array(["try"])
  let bad : Set[String] = Set([])
  // try 成功 ≠ 错误通道到达
  assert_eq(ready_set(g, ok, bad, ok, Set([])), [])
  bad.insert("try")
  assert_eq(ready_set(g, ok, bad, ok, Set([])), ["handler"])
}

///|
test "ready_set: non-enter wait-free node is immediately ready" {
  let g = graph(enter=["a"], exit=["free"], steps=[def("free"), def("a")])
  assert_eq(ready_set(g, Set([]), Set([]), Set([]), Set([])), ["free", "a"])
}

///|
test "route_choose: decider key matches case map else default (ConvertHelper String key)" {
  let step : ChooseTaskStep = {
    cases: [
      // 数值键 String 化匹配 / 布尔键 String 匹配（评审遗留注意项）
      { match_key: "1", to: "int_case", },
      { match_key: "true", to: "bool_case", },
      { match_key: "big", to: "str_case", },
    ],
    default_step: "fallback",
  }
  assert_eq(route_choose(step, "1"), "int_case")
  assert_eq(route_choose(step, "true"), "bool_case")
  assert_eq(route_choose(step, "big"), "str_case")
  assert_eq(route_choose(step, "missing"), "fallback")
  // 重复 match 键 → 首个声明命中
  let dup : ChooseTaskStep = {
    cases: [{ match_key: "x", to: "first", }, { match_key: "x", to: "second", }],
    default_step: "fallback",
  }
  assert_eq(route_choose(dup, "x"), "first")
}

///|
test "route_if: boolean branch projection" {
  let step : IfTaskStep = { then_step: "yes", else_step: "no", }
  assert_eq(route_if(true, step), "yes")
  assert_eq(route_if(false, step), "no")
}

///|
test "route_selector: sequential try, exception ignored, first success wins" {
  let step : SelectorTaskStep = { candidates: ["a", "b", "c"], }
  assert_eq(route_selector(step, [false, false, true]), Some("c"))
  assert_eq(route_selector(step, [true, false, false]), Some("a"))
  assert_eq(route_selector(step, [false, false, false]), None)
  // outcomes 缺项按最短截断（防御面）
  assert_eq(route_selector(step, [false]), None)
}

///|
test "error paths: refs cover all channels in unknown-ref validation" {
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(
        graph(enter=["a"], exit=["a"], steps=[
          def("a", wait_err=["ghost1"], wait_comp=["ghost2"], next_on_error=[
            "ghost3",
          ]),
        ]),
      )
    },
    EUnknownRef("a", "ghost1"),
  )
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(
        graph(enter=["a"], exit=["a"], steps=[
          def("a", wait_comp=["ghost2"], next_on_error=["ghost3"]),
        ]),
      )
    },
    EUnknownRef("a", "ghost2"),
  )
  expect_graph_err(
    fn() raise GraphError {
      validate_graph(
        graph(enter=["a"], exit=["a"], steps=[
          def("a", next_on_error=["ghost3"]),
        ]),
      )
    },
    EUnknownRef("a", "ghost3"),
  )
}

///|
test "loop detection covers next/next_on_error channels too" {
  let g = graph(enter=["a"], exit=["a"], steps=[
    def("a", next=["b"]),
    def("b", next_on_error=["a"]),
  ])
  assert_true(detect_loop(g) != None)
}

///|
test "START_NAME constant pinned to upstream _start" {
  assert_eq(START_NAME, "_start")
}
