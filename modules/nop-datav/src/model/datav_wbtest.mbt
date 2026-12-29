/// WI16 测试（黑盒）：模型构造向量 / 比较器算子矩阵（between 闭区间 +
/// 三错误变体）/ 大屏布局校验（出界/未知组件/显式失败，重叠不阻断）/
/// 快照投影（0=草稿，publishedVersion↔snapshot）/ 结构级校验错误路径。

///|
fn err_kind(f : () -> Unit raise DataError) -> String {
  try {
    f()
    "ok"
  } catch {
    e =>
      match e {
        EInvalidField(_) => "EInvalidField"
        EInvalidScreenLayout(_) => "EInvalidScreenLayout"
        EWidgetUnknownComponent(_, _) => "EWidgetUnknownComponent"
        EWidgetOutOfBounds(_) => "EWidgetOutOfBounds"
        EInvalidThreshold(_) => "EInvalidThreshold"
        EValueRequired(_) => "EValueRequired"
        EUnsupportedOperator(_) => "EUnsupportedOperator"
      }
  }
}

///|
test "model construction vectors: default field sets" {
  let dash = Dashboard::default()
  assert_eq(dash.dashboard_id, "")
  assert_eq(dash.published_version, 0)
  assert_eq(dash.published_time, None)
  assert_eq(dash.layout_config, "")
  assert_eq(dash.param_config, "")
  assert_eq(dash.audit.del_flag, 0)
  let widget = ScreenWidget::default()
  assert_eq((widget.x, widget.y, widget.w, widget.h, widget.z), (0, 0, 0, 0, 0))
  assert_eq(widget.component_type, "")
  let rule = AlertRule::default()
  assert_eq(rule.operator, "gt")
  assert_eq(rule.threshold_value, 0.0)
  assert_eq(rule.threshold_value2, None)
  assert_eq(rule.rearm_seconds, 0)
  let task = ReportTask::default()
  assert_eq(task.grace_minutes, 0)
  assert_eq(task.last_run_time, None)
  assert_eq(task.last_run_status, "")
  assert_eq(task.last_run_error, "")
  let snap = ScreenSnapshot::default()
  assert_eq(snap.snapshot_version, 0)
  assert_eq(snap.snapshot_content, "")
}

///|
test "model construction vectors: full dashboard field set" {
  // full adjudicated field set present (22 fields incl audit)
  let d = {
    dashboard_id: "d1",
    dashboard_name: "ops",
    display_name: "Ops Dashboard",
    description: "desc",
    dashboard_type: 1,
    dashboard_type_label: "运营",
    publish_status: 1,
    publish_status_label: "已发布",
    published_version: 3,
    published_by: "u1",
    published_time: Some("2026-12-28 10:00:00"),
    layout_config: "{\"panels\":[]}",
    param_config: "{\"params\":[]}",
    audit: {
      del_flag: 0,
      version: 3,
      created_by: "u1",
      create_time: Some("2026-12-01 08:00:00"),
      updated_by: "u2",
      update_time: Some("2026-12-28 09:00:00"),
      remark: "r",
    },
  }
  assert_eq(d.published_version, 3)
  assert_eq(d.layout_config, "{\"panels\":[]}")
  assert_eq(d.audit.version, 3)
  validate_dashboard(d)
  // adaptor-mode constant face (ScreenAdaptorMode.java)
  assert_eq(ADAPTOR_HEIGHT_FIRST, 0)
  assert_eq(ADAPTOR_FULL, 10)
  assert_eq(ADAPTOR_KEEP, 20)
  assert_eq(is_valid_adaptor_mode(0), true)
  assert_eq(is_valid_adaptor_mode(10), true)
  assert_eq(is_valid_adaptor_mode(20), true)
  assert_eq(is_valid_adaptor_mode(5), false)
}

///|
test "comparator: op matrix gt/gte/lt/lte/eq/neq" {
  let v = ADec(5.0)
  let t = ADec(5.0)
  assert_eq(compare_alert_threshold(Some(v), "gt", Some(t), None), false)
  assert_eq(compare_alert_threshold(Some(v), "gte", Some(t), None), true)
  assert_eq(compare_alert_threshold(Some(v), "lt", Some(t), None), false)
  assert_eq(compare_alert_threshold(Some(v), "lte", Some(t), None), true)
  assert_eq(compare_alert_threshold(Some(v), "eq", Some(t), None), true)
  assert_eq(compare_alert_threshold(Some(v), "neq", Some(t), None), false)
  assert_eq(compare_alert_threshold(Some(ADec(6.0)), "gt", Some(t), None), true)
  assert_eq(
    compare_alert_threshold(Some(ADec(4.0)), "gt", Some(t), None),
    false,
  )
  assert_eq(compare_alert_threshold(Some(ADec(4.0)), "lt", Some(t), None), true)
  assert_eq(
    compare_alert_threshold(Some(ADec(6.0)), "eq", Some(t), None),
    false,
  )
  assert_eq(
    compare_alert_threshold(Some(ADec(7.0)), "neq", Some(t), None),
    true,
  )
  // case-insensitive operator (upstream toLowerCase)
  assert_eq(compare_alert_threshold(Some(v), "GTE", Some(t), None), true)
  // Int64/Double consistent numeric projection
  assert_eq(
    compare_alert_threshold(Some(AInt(5L)), "eq", Some(ADec(5.0)), None),
    true,
  )
  assert_eq(
    compare_alert_threshold(Some(ADec(5.5)), "gt", Some(AInt(5L)), None),
    true,
  )
  assert_eq(
    compare_alert_threshold(Some(AInt(5L)), "gte", Some(AInt(5L)), None),
    true,
  )
}

///|
test "comparator: between closed interval" {
  let t1 = ADec(2.0)
  let t2 = ADec(8.0)
  // closed interval: both boundaries included
  assert_eq(
    compare_alert_threshold(Some(ADec(2.0)), "between", Some(t1), Some(t2)),
    true,
  )
  assert_eq(
    compare_alert_threshold(Some(ADec(8.0)), "between", Some(t1), Some(t2)),
    true,
  )
  assert_eq(
    compare_alert_threshold(Some(ADec(5.0)), "between", Some(t1), Some(t2)),
    true,
  )
  assert_eq(
    compare_alert_threshold(Some(ADec(1.999)), "between", Some(t1), Some(t2)),
    false,
  )
  assert_eq(
    compare_alert_threshold(Some(ADec(8.001)), "between", Some(t1), Some(t2)),
    false,
  )
  // reversed bounds -> empty interval (compareTo projection parity)
  assert_eq(
    compare_alert_threshold(Some(ADec(5.0)), "between", Some(t2), Some(t1)),
    false,
  )
  // Int64 boundaries
  assert_eq(
    compare_alert_threshold(
      Some(AInt(3L)),
      "between",
      Some(AInt(2L)),
      Some(AInt(8L)),
    ),
    true,
  )
}

///|
test "comparator: error triple" {
  // null value / null threshold -> EValueRequired
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(compare_alert_threshold(None, "gt", Some(ADec(1.0)), None))
    }),
    "EValueRequired",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(compare_alert_threshold(Some(ADec(1.0)), "gt", None, None))
    }),
    "EValueRequired",
  )
  // between + null thresholdValue2 -> EInvalidThreshold
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        compare_alert_threshold(
          Some(ADec(1.0)),
          "between",
          Some(ADec(0.0)),
          None,
        ),
      )
    }),
    "EInvalidThreshold",
  )
  // unknown operator -> EUnsupportedOperator (explicit fail)
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        compare_alert_threshold(
          Some(ADec(1.0)),
          "modulo",
          Some(ADec(0.0)),
          None,
        ),
      )
    }),
    "EUnsupportedOperator",
  )
  // null operator normalizes to "" -> unknown -> EUnsupportedOperator
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        compare_alert_threshold(Some(ADec(1.0)), "", Some(ADec(0.0)), None),
      )
    }),
    "EUnsupportedOperator",
  )
  assert_eq(is_known_alert_operator("BETWEEN"), true)
  assert_eq(is_known_alert_operator("modulo"), false)
}

///|
fn registered() -> Array[String] {
  ["text", "line-chart", "pie-chart"]
}

///|
fn happy_layout() -> String {
  "{\"screenWidth\":1920,\"screenHeight\":1080,\"adaptorMode\":0," +
  "\"screenName\":\"s\",\"displayName\":\"大屏\"," +
  "\"widgets\":[{\"widgetId\":\"w1\",\"componentType\":\"text\",\"x\":10,\"y\":20,\"w\":100,\"h\":50}," +
  "{\"widgetId\":\"w2\",\"componentType\":\"line-chart\",\"x\":200,\"y\":200,\"w\":300,\"h\":200,\"z\":2}]," +
  "\"backgroundConfig\":{\"type\":\"color\"}}"
}

///|
test "screen layout: happy parse" {
  let layout = parse_screen_layout("sc1", happy_layout(), registered())
  assert_eq(layout.screen_id, "sc1")
  assert_eq(layout.screen_name, "s")
  assert_eq(layout.display_name, "大屏")
  // draft parse keeps snapshotVersion 0
  assert_eq(layout.snapshot_version, 0)
  assert_eq(is_draft_snapshot_version(layout.snapshot_version), true)
  assert_eq(layout.canvas.width, 1920)
  assert_eq(layout.canvas.height, 1080)
  assert_eq(layout.canvas.adaptor_mode, ADAPTOR_HEIGHT_FIRST)
  // z default 0 when absent
  assert_eq(layout.widgets[0].z, 0)
  assert_eq(layout.widgets[1].z, 2)
  assert_eq(layout.widgets.length(), 2)
  assert_eq(layout.widgets[0].component_type, "text")
}

///|
test "screen layout: snapshot overload carries published version" {
  let layout = parse_screen_snapshot_layout(
    "sc1",
    4,
    happy_layout(),
    registered(),
  )
  assert_eq(layout.snapshot_version, 4)
  assert_eq(is_draft_snapshot_version(layout.snapshot_version), false)
}

///|
test "screen layout: explicit-fail parse/canvas/adaptor errors" {
  // empty content
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(parse_screen_layout("sc1", "", registered()))
    }),
    "EInvalidScreenLayout",
  )
  // JSON parse fail (no silent degrade)
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(parse_screen_layout("sc1", "{not json", registered()))
    }),
    "EInvalidScreenLayout",
  )
  // root not a JSON object
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(parse_screen_layout("sc1", "[1,2]", registered()))
    }),
    "EInvalidScreenLayout",
  )
  // missing canvas height
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout(
          "sc1",
          "{\"screenWidth\":100,\"adaptorMode\":0}",
          registered(),
        ),
      )
    }),
    "EInvalidScreenLayout",
  )
  // non-positive canvas
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout(
          "sc1",
          "{\"screenWidth\":0,\"screenHeight\":100,\"adaptorMode\":0}",
          registered(),
        ),
      )
    }),
    "EInvalidScreenLayout",
  )
  // unknown adaptorMode (ScreenAdaptorMode.isValid)
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout(
          "sc1",
          "{\"screenWidth\":100,\"screenHeight\":100,\"adaptorMode\":5}",
          registered(),
        ),
      )
    }),
    "EInvalidScreenLayout",
  )
  // widgets not an array
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout(
          "sc1",
          "{\"screenWidth\":100,\"screenHeight\":100,\"adaptorMode\":0,\"widgets\":\"x\"}",
          registered(),
        ),
      )
    }),
    "EInvalidScreenLayout",
  )
  // widget missing componentType
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout(
          "sc1",
          "{\"screenWidth\":100,\"screenHeight\":100,\"adaptorMode\":0,\"widgets\":[{\"widgetId\":\"w1\",\"x\":0,\"y\":0,\"w\":1,\"h\":1}]}",
          registered(),
        ),
      )
    }),
    "EInvalidScreenLayout",
  )
  // widget missing coord field
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout(
          "sc1",
          "{\"screenWidth\":100,\"screenHeight\":100,\"adaptorMode\":0,\"widgets\":[{\"widgetId\":\"w1\",\"componentType\":\"text\",\"x\":0,\"y\":0,\"w\":1}]}",
          registered(),
        ),
      )
    }),
    "EInvalidScreenLayout",
  )
}

///|
test "screen layout: unknown component fails loud" {
  let content = "{\"screenWidth\":100,\"screenHeight\":100,\"adaptorMode\":0," +
    "\"widgets\":[{\"widgetId\":\"w9\",\"componentType\":\"gauge-3d\",\"x\":0,\"y\":0,\"w\":10,\"h\":10}]}"
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(parse_screen_layout("sc1", content, registered()))
    }),
    "EWidgetUnknownComponent",
  )
  // direct component check (validateComponentType projection)
  assert_eq(validate_component_type("text", "w1", registered()), ())
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_component_type("nope", "w1", registered()))
    }),
    "EWidgetUnknownComponent",
  )
}

///|
test "screen layout: out-of-bounds variants" {
  fn layout_with(x : Int32, y : Int32, w : Int32, h : Int32) -> String {
    "{\"screenWidth\":100,\"screenHeight\":100,\"adaptorMode\":0," +
    "\"widgets\":[{\"widgetId\":\"w1\",\"componentType\":\"text\",\"x\":\{x},\"y\":\{y},\"w\":\{w},\"h\":\{h}}]}"
  }
  // negative coords
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout("sc1", layout_with(-1, 0, 10, 10), registered()),
      )
    }),
    "EWidgetOutOfBounds",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout("sc1", layout_with(0, -5, 10, 10), registered()),
      )
    }),
    "EWidgetOutOfBounds",
  )
  // non-positive size
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(parse_screen_layout("sc1", layout_with(0, 0, 0, 10), registered()))
    }),
    "EWidgetOutOfBounds",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout("sc1", layout_with(0, 0, 10, -1), registered()),
      )
    }),
    "EWidgetOutOfBounds",
  )
  // x+w / y+h overflow
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout("sc1", layout_with(95, 0, 10, 10), registered()),
      )
    }),
    "EWidgetOutOfBounds",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        parse_screen_layout("sc1", layout_with(0, 95, 10, 10), registered()),
      )
    }),
    "EWidgetOutOfBounds",
  )
  // exact fit at the boundary is legal
  let ok = parse_screen_layout("sc1", layout_with(90, 90, 10, 10), registered())
  assert_eq(ok.widgets.length(), 1)
  // widget overlap NOT blocked (design §7.3 decorative layering)
  let overlapped = "{\"screenWidth\":100,\"screenHeight\":100,\"adaptorMode\":0,\"widgets\":[" +
    "{\"widgetId\":\"a\",\"componentType\":\"text\",\"x\":0,\"y\":0,\"w\":50,\"h\":50}," +
    "{\"widgetId\":\"b\",\"componentType\":\"pie-chart\",\"x\":10,\"y\":10,\"w\":50,\"h\":50}]}"
  let layout = parse_screen_layout("sc1", overlapped, registered())
  assert_eq(layout.widgets.length(), 2)
}

///|
test "snapshot projection: dashboard publish <-> snapshot row" {
  let dash = {
    ..Dashboard::default(),
    dashboard_id: "d1",
    dashboard_name: "ops",
  }
  let (published, snap) = publish_dashboard_snapshot(
    dash,
    "{\"panels\":[]}",
    "publisher1",
    Some("2026-12-28 12:00:00"),
    7,
  )
  assert_eq(published.published_version, 7)
  assert_eq(published.publish_status, 1)
  assert_eq(published.published_by, "publisher1")
  assert_eq(published.published_time, Some("2026-12-28 12:00:00"))
  assert_eq(snap.snapshot_version, 7)
  assert_eq(snap.dashboard_id, "d1")
  assert_eq(snap.snapshot_content, "{\"panels\":[]}")
  assert_eq(snapshot_matches_dashboard(snap, published), true)
  // draft version 0 never matches a published row
  let draft = { ..snap, snapshot_version: 0, }
  assert_eq(is_draft_snapshot_version(draft.snapshot_version), true)
  assert_eq(snapshot_matches_dashboard(draft, published), false)
  let other = { ..snap, dashboard_id: "d2", }
  assert_eq(snapshot_matches_dashboard(other, published), false)
  // version must be positive (0 reserved for draft) and content non-empty
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(publish_dashboard_snapshot(dash, "x", "p", None, 0))
    }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(publish_dashboard_snapshot(dash, "", "p", None, 1))
    }),
    "EInvalidField",
  )
}

///|
test "snapshot projection: screen publish + matches" {
  let screen = {
    ..Screen::default(),
    screen_id: "sc1",
    screen_name: "s",
    screen_width: 1920,
    screen_height: 1080,
  }
  let (published, snap) = publish_screen_snapshot(
    screen,
    happy_layout(),
    "p",
    None,
    2,
  )
  assert_eq(published.published_version, 2)
  assert_eq(snap.screen_id, "sc1")
  assert_eq(snapshot_matches_screen(snap, published), true)
  // parse published content back through the snapshot overload
  let layout = parse_screen_snapshot_layout(
    snap.screen_id,
    snap.snapshot_version,
    snap.snapshot_content,
    registered(),
  )
  assert_eq(layout.snapshot_version, 2)
  assert_eq(layout.canvas.width, 1920)
}

///|
test "struct-level validation error paths" {
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_dashboard(Dashboard::default()))
    }),
    "EInvalidField",
  )
  let dash = {
    ..Dashboard::default(),
    dashboard_id: "d",
    dashboard_name: "n",
    published_version: -1,
  }
  assert_eq(
    err_kind(fn() raise DataError { ignore(validate_dashboard(dash)) }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError { ignore(validate_screen(Screen::default())) }),
    "EInvalidField",
  )
  let scr = {
    ..Screen::default(),
    screen_id: "s",
    screen_name: "n",
    screen_width: 100,
    screen_height: 50,
    adaptor_mode: 99,
  }
  assert_eq(
    err_kind(fn() raise DataError { ignore(validate_screen(scr)) }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_alert_rule(AlertRule::default()))
    }),
    "EInvalidField",
  )
  let rule = {
    ..AlertRule::default(),
    alert_rule_id: "a",
    rule_name: "r",
    panel_id: "p",
    operator: "modulo",
  }
  assert_eq(
    err_kind(fn() raise DataError { ignore(validate_alert_rule(rule)) }),
    "EUnsupportedOperator",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_report_task(ReportTask::default()))
    }),
    "EInvalidField",
  )
  let task = {
    ..ReportTask::default(),
    report_task_id: "t",
    task_name: "n",
    dashboard_id: "d",
    grace_minutes: -5,
  }
  assert_eq(
    err_kind(fn() raise DataError { ignore(validate_report_task(task)) }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError { ignore(validate_panel(Panel::default())) }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_dashboard_tab(DashboardTab::default()))
    }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_dataset_ref(DatasetRef::default()))
    }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_filter_state(FilterState::default()))
    }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_dashboard_snapshot(DashboardSnapshot::default()))
    }),
    "EInvalidField",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(validate_screen_snapshot(ScreenSnapshot::default()))
    }),
    "EInvalidField",
  )
  // happy struct-level paths
  let good_rule = {
    ..AlertRule::default(),
    alert_rule_id: "a",
    rule_name: "r",
    panel_id: "p",
  }
  ignore(validate_alert_rule(good_rule))
  let good_task = {
    ..ReportTask::default(),
    report_task_id: "t",
    task_name: "n",
    dashboard_id: "d",
    grace_minutes: 10,
  }
  ignore(validate_report_task(good_task))
  let good_snap = {
    ..DashboardSnapshot::default(),
    snapshot_id: "s1",
    dashboard_id: "d1",
    snapshot_version: 1,
    snapshot_content: "{}",
  }
  ignore(validate_dashboard_snapshot(good_snap))
  let draft_snap = { ..good_snap, snapshot_version: 0, }
  ignore(validate_dashboard_snapshot(draft_snap))
}

///|
test "json face: escapes, numbers, nested access" {
  let v = parse_json(
    "{\"a\":{\"b\":[1,2.5,-3e2,\"x\\u4e2d\",true,null]},\"empty\":\"\"}",
  )
  let a = json_get(v, "a").unwrap()
  let b = json_get(a, "b").unwrap()
  match b {
    JArr(items) => {
      assert_eq(json_int(items[0]), Some(1))
      assert_eq(json_num(items[1]), Some(2.5))
      assert_eq(json_num(items[2]), Some(-300.0))
      assert_eq(json_str(items[3]), Some("x中"))
      match items[4] {
        JBool(true) => ()
        _ => fail("items[4] should be true")
      }
      match items[5] {
        JNull => ()
        _ => fail("items[5] should be null")
      }
    }
    _ => assert_eq(true, false)
  }
  assert_eq(json_str(json_get(v, "empty").unwrap()), Some(""))
  match json_get(v, "missing") {
    None => ()
    Some(_) => fail("missing key should be None")
  }
  // non-integral double does not project to Int32
  assert_eq(json_int(JNum(2.5)), None)
  assert_eq(json_int(JStr("1")), None)
  // whitespace tolerance + trailing garbage rejection
  let n = parse_json(" 42 ")
  assert_eq(json_int(n), Some(42))
  assert_eq(
    err_kind(fn() raise DataError { ignore(parse_json("{} x")) }),
    "EInvalidScreenLayout",
  )
}

///|
test "json number: exponent forms positive and negative" {
  // positive exponent
  assert_eq(json_num(parse_json("1e2")), Some(100.0))
  assert_eq(json_num(parse_json("1E2")), Some(100.0))
  assert_eq(json_num(parse_json("1e+2")), Some(100.0))
  assert_eq(json_num(parse_json("2.5e1")), Some(25.0))
  // negative exponent (WI33 F-1: sign was dropped pre-WI34)
  assert_eq(json_num(parse_json("1e-2")), Some(0.01))
  assert_eq(json_num(parse_json("2.5e-1")), Some(0.25))
  assert_eq(json_num(parse_json("1E-3")), Some(0.001))
  assert_eq(json_num(parse_json("-2e-2")), Some(-0.02))
  // mantissa forms
  assert_eq(json_num(parse_json("0.5")), Some(0.5))
  assert_eq(json_num(parse_json("-3.25")), Some(-3.25))
  assert_eq(json_num(parse_json("123")), Some(123.0))
  assert_eq(json_num(parse_json("0e0")), Some(0.0))
}

///|
test "json number: exponent saturation bounds (WI35 F-1)" {
  let inf = 1.0e300 * 1.0e300
  // Int32 wraparound faces (probe-verified silent 1.0 pre-WI36): truth +Inf
  assert_eq(json_num(parse_json("1e2147483648")), Some(inf))
  // f64 overflow boundary: 1e309 saturates to ±Inf (1e308 stays finite up to
  // per-step rounding: the stepwise loop gives 9.999999999999998e307)
  assert_eq(json_num(parse_json("1e309")), Some(inf))
  assert_eq(json_num(parse_json("-1e309")), Some(-inf))
  let e308 = json_num(parse_json("1e308"))
  let mut e308_ok = false
  match e308 {
    Some(v) => e308_ok = v > 9.9e307 && v < inf
    None => ()
  }
  assert_eq(e308_ok, true)
  // negative wraparound + WI34 esign second wrap: truth 0.0 (was silent 1.0)
  assert_eq(json_num(parse_json("1e-2147483648")), Some(0.0))
  // subnormal/underflow: 1e-320 stays a nonzero subnormal, deeper underflows
  let sub = json_num(parse_json("1e-320"))
  assert_eq(
    match sub {
      Some(v) => v > 0.0 && v < 1.0e-319
      None => false
    },
    true,
  )
  assert_eq(json_num(parse_json("1e-400")), Some(0.0))
  // near-hang face (WI35 residual unknown 1): digit loop bounded, saturates
  assert_eq(json_num(parse_json("1e99999999999")), Some(inf))
  // zero mantissa with huge exponent stays zero (no 0 * Inf NaN face)
  assert_eq(json_num(parse_json("0e2147483648")), Some(0.0))
}

///|
test "json number: accepted-divergence negatives pinned (WI21 F-3)" {
  // leading zeros accepted (upstream rejects) — divergence pinned, not fixed
  assert_eq(json_num(parse_json("007")), Some(7.0))
  assert_eq(json_num(parse_json("007.5")), Some(7.5))
  assert_eq(json_num(parse_json("-007e2")), Some(-700.0))
  // raw control character inside a string literal accepted (upstream rejects)
  assert_eq(json_str(parse_json("\"a\u{0001}b\"")), Some("a\u{0001}b"))
}

///|
/// WI5 DELTA（闭裁决 (b) 切片，对 AlertThresholdComparator）：告警阈值
/// 比较器边界真值表——恰在边界（v == t / v == t2）逐操作符真值行 +
/// Int/Dec 混合数值投影边界（真实度量值由 AlertNum 注入）。
test "comparator boundary truth table: exact-equality row per operator, mixed AInt/ADec bounds (WI5 DELTA)" {
  let v = Some(AInt(5L))
  let t = Some(ADec(5.0))
  // 边界 v == t 真值行（Int 值 vs Dec 阈值，混合投影）
  assert_eq(compare_alert_threshold(v, "gt", t, None), false)
  assert_eq(compare_alert_threshold(v, "gte", t, None), true)
  assert_eq(compare_alert_threshold(v, "lt", t, None), false)
  assert_eq(compare_alert_threshold(v, "lte", t, None), true)
  assert_eq(compare_alert_threshold(v, "eq", t, None), true)
  assert_eq(compare_alert_threshold(v, "neq", t, None), false)
  assert_eq(compare_alert_threshold(v, "between", t, Some(AInt(5L))), true)
  // 边界单侧偏移反向验证
  assert_eq(compare_alert_threshold(Some(ADec(4.5)), "gte", t, None), false)
  assert_eq(compare_alert_threshold(Some(AInt(6L)), "lte", t, None), false)
  assert_eq(compare_alert_threshold(Some(AInt(6L)), "neq", t, None), true)
  // between 上界闭：恰在 t2 处 true，越界 0.001 即 false（Dec t2 vs Int t1）
  assert_eq(
    compare_alert_threshold(
      Some(ADec(8.0)),
      "between",
      Some(AInt(5L)),
      Some(ADec(8.0)),
    ),
    true,
  )
  assert_eq(
    compare_alert_threshold(
      Some(ADec(8.001)),
      "between",
      Some(AInt(5L)),
      Some(ADec(8.0)),
    ),
    false,
  )
}

///|
/// WI5 DELTA（闭裁决 (b) 切片，对 AlertEvaluator 阈值比较前置门）：错误门
/// 序钉死——value/threshold 缺失先于操作符分派（未知操作符 + 阈值缺失
/// 报 EValueRequired）；between 单点区间（t1 == t2）恰在点处 true。
test "comparator error precedence: value/threshold gates before operator dispatch; single-point between (WI5 DELTA)" {
  // 未知操作符 + value 缺失 / 阈值缺失 → EValueRequired（门先于分派）
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(compare_alert_threshold(None, "modulo", Some(ADec(1.0)), None))
    }),
    "EValueRequired",
  )
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(compare_alert_threshold(Some(ADec(1.0)), "modulo", None, None))
    }),
    "EValueRequired",
  )
  // between + thresholdValue（t1）缺失（非 t2）→ EValueRequired
  assert_eq(
    err_kind(fn() raise DataError {
      ignore(
        compare_alert_threshold(
          Some(ADec(1.0)),
          "between",
          None,
          Some(ADec(2.0)),
        ),
      )
    }),
    "EValueRequired",
  )
  // 单点区间 t1 == t2：恰在该点 true，两侧 false
  assert_eq(
    compare_alert_threshold(
      Some(ADec(3.0)),
      "between",
      Some(ADec(3.0)),
      Some(ADec(3.0)),
    ),
    true,
  )
  assert_eq(
    compare_alert_threshold(
      Some(ADec(2.999)),
      "between",
      Some(ADec(3.0)),
      Some(ADec(3.0)),
    ),
    false,
  )
  assert_eq(
    compare_alert_threshold(
      Some(ADec(3.001)),
      "between",
      Some(ADec(3.0)),
      Some(ADec(3.0)),
    ),
    false,
  )
  // 大小写不敏感混合写法走同一比较面（upstream toLowerCase）
  assert_eq(
    compare_alert_threshold(
      Some(AInt(3L)),
      "BETWEEN",
      Some(AInt(2L)),
      Some(AInt(4L)),
    ),
    true,
  )
}
