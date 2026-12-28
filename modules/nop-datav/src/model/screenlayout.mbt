/// ScreenLayoutParser pure-face projection (upstream
/// nop-datav-service/src/main/java/io/nop/datav/service/screen/
/// ScreenLayoutParser.java, 318L @5b0e96ca). Explicit-fail, no silent
/// degrade:
///   - JSON parse fail / non-object root / empty content / missing required
///     field / non-numeric field / canvas <= 0 / unknown adaptorMode /
///     widgets not an array / widget item not an object / widget missing
///     componentType or coord field -> EInvalidScreenLayout (reason text)
///   - componentType not registered -> EWidgetUnknownComponent
///   - negative coords / non-positive w,h / x+w > canvasWidth /
///     y+h > canvasHeight -> EWidgetOutOfBounds
///   - widget overlap NOT blocked (upstream design §7.3, decorative layering)
/// Component registry = the caller-supplied registered component-type set
/// (upstream PanelComponentRegistry is a runtime bean = host).

///|
pub(all) struct ScreenCanvas {
  width : Int32
  height : Int32
  adaptor_mode : Int32
  background_config : Json
}

///|
pub(all) struct LayoutWidget {
  widget_id : String
  widget_name : String
  display_name : String
  component_type : String
  dataset_ref_id : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
  z : Int32
  widget_config : Json
}

///|
pub(all) struct ScreenLayout {
  screen_id : String
  screen_name : String
  display_name : String
  /// Draft parse leaves 0 ("草稿/无版本"); published snapshot parse carries
  /// the actual snapshotVersion (upstream snapshot overload).
  snapshot_version : Int32
  canvas : ScreenCanvas
  widgets : Array[LayoutWidget]
}

/// snapshotVersion 0 = draft / no published version (ScreenLayoutParser
/// javadoc: "仅追加 snapshotVersion（已发布快照才有版本号）").

///|
pub fn is_draft_snapshot_version(version : Int32) -> Bool {
  version == 0
}

///|
fn invalid_layout(reason : String) -> DataError {
  EInvalidScreenLayout(reason)
}

///|
fn require_int_field(
  content : Json,
  key : String,
  screen_id : String,
) -> Int32 raise DataError {
  let raw = match json_get(content, key) {
    Some(raw) => raw
    None =>
      raise invalid_layout(
        "screen \{screen_id}: missing required field: \{key}",
      )
  }
  match json_int(raw) {
    Some(v) => v
    None =>
      raise invalid_layout("screen \{screen_id}: field \{key} is not numeric")
  }
}

///|
fn parse_widget(
  screen_id : String,
  item : Json,
  canvas_width : Int32,
  canvas_height : Int32,
  registered : Array[String],
) -> LayoutWidget raise DataError {
  let obj = match item {
    JObj(_) => item
    _ =>
      raise invalid_layout("screen \{screen_id}: widget is not a JSON object")
  }
  let widget_id = match json_get(obj, "widgetId") {
    Some(JStr(s)) => s
    _ => ""
  }
  let component_type = match json_get(obj, "componentType") {
    Some(JStr(s)) => s
    _ => ""
  }
  if component_type.is_empty() {
    raise invalid_layout(
      "screen \{screen_id}: widget missing componentType: \{widget_id}",
    )
  }
  let mut known = false
  for reg in registered {
    if reg == component_type {
      known = true
      break
    }
  }
  if !known {
    raise EWidgetUnknownComponent(component_type, widget_id)
  }
  let x = require_widget_int(obj, "x", widget_id, screen_id)
  let y = require_widget_int(obj, "y", widget_id, screen_id)
  let w = require_widget_int(obj, "w", widget_id, screen_id)
  let h = require_widget_int(obj, "h", widget_id, screen_id)
  let z = match json_get(obj, "z") {
    Some(_) => require_widget_int(obj, "z", widget_id, screen_id)
    None => 0
  }
  if x < 0 || y < 0 || w <= 0 || h <= 0 {
    raise EWidgetOutOfBounds(
      "widget \{widget_id}: negative coords or non-positive size at canvas \{canvas_width}x\{canvas_height}",
    )
  }
  if x + w > canvas_width || y + h > canvas_height {
    raise EWidgetOutOfBounds(
      "widget \{widget_id}: x+w=\{x + w},y+h=\{y + h} exceeds canvas \{canvas_width}x\{canvas_height}",
    )
  }
  {
    widget_id,
    widget_name: json_str_or(obj, "widgetName"),
    display_name: json_str_or(obj, "displayName"),
    component_type,
    dataset_ref_id: json_str_or(obj, "datasetRefId"),
    x,
    y,
    w,
    h,
    z,
    widget_config: match json_get(obj, "widgetConfig") {
      Some(cfg) => cfg
      None => JNull
    },
  }
}

///|
fn json_str_or(obj : Json, key : String) -> String {
  match json_get(obj, key) {
    Some(JStr(s)) => s
    _ => ""
  }
}

///|
fn require_widget_int(
  obj : Json,
  key : String,
  widget_id : String,
  screen_id : String,
) -> Int32 raise DataError {
  let raw = match json_get(obj, key) {
    Some(raw) => raw
    None =>
      raise invalid_layout(
        "screen \{screen_id}: widget missing field \{key}: \{widget_id}",
      )
  }
  match json_int(raw) {
    Some(v) => v
    None =>
      raise invalid_layout(
        "screen \{screen_id}: widget field \{key} is not numeric: \{widget_id}",
      )
  }
}

/// Parse content JSON (draft or published) into a validated ScreenLayout
/// with snapshotVersion left at 0 (draft semantics).

///|
pub fn parse_screen_layout(
  screen_id : String,
  content : String,
  registered : Array[String],
) -> ScreenLayout raise DataError {
  if content.is_empty() {
    raise invalid_layout("screen \{screen_id}: snapshotContent is empty")
  }
  let root = parse_json(content)
  let obj = match root {
    JObj(_) => root
    _ =>
      raise invalid_layout(
        "screen \{screen_id}: snapshotContent root is not a JSON object",
      )
  }
  let canvas_width = require_int_field(obj, "screenWidth", screen_id)
  let canvas_height = require_int_field(obj, "screenHeight", screen_id)
  if canvas_width <= 0 || canvas_height <= 0 {
    raise invalid_layout(
      "screen \{screen_id}: canvas dimension must be positive: \{canvas_width}x\{canvas_height}",
    )
  }
  let adaptor_mode = require_int_field(obj, "adaptorMode", screen_id)
  if !is_valid_adaptor_mode(adaptor_mode) {
    raise invalid_layout(
      "screen \{screen_id}: unknown adaptorMode: \{adaptor_mode}",
    )
  }
  let widgets : Array[LayoutWidget] = []
  match json_get(obj, "widgets") {
    Some(JArr(items)) =>
      for item in items {
        widgets.push(
          parse_widget(screen_id, item, canvas_width, canvas_height, registered),
        )
      }
    Some(_) =>
      raise invalid_layout("screen \{screen_id}: widgets is not a JSON array")
    None => ()
  }
  {
    screen_id,
    screen_name: json_str_or(obj, "screenName"),
    display_name: json_str_or(obj, "displayName"),
    snapshot_version: 0,
    canvas: {
      width: canvas_width,
      height: canvas_height,
      adaptor_mode,
      background_config: match json_get(obj, "backgroundConfig") {
        Some(cfg) => cfg
        None => JNull
      },
    },
    widgets,
  }
}

/// Snapshot overload: parse published snapshot content, overlaying the
/// actual snapshotVersion (draft parse keeps 0 — no dual-path drift,
/// upstream parse(screenId, snapshot)).

///|
pub fn parse_screen_snapshot_layout(
  screen_id : String,
  snapshot_version : Int32,
  content : String,
  registered : Array[String],
) -> ScreenLayout raise DataError {
  let layout = parse_screen_layout(screen_id, content, registered)
  { ..layout, snapshot_version, }
}

/// Direct widget component-type check (upstream validateComponentType via
/// PanelComponentRegistry.requireComponent — unknown type fails loud).

///|
pub fn validate_component_type(
  component_type : String,
  widget_id : String,
  registered : Array[String],
) -> Unit raise DataError {
  if component_type.is_empty() {
    raise EWidgetUnknownComponent(component_type, widget_id)
  }
  for reg in registered {
    if reg == component_type {
      return
    }
  }
  raise EWidgetUnknownComponent(component_type, widget_id)
}
