/// Error face: upstream NopDatavErrors codes projected to one suberror.
/// ERR_DATAV_ALERT_VALUE_REQUIRED -> EValueRequired,
/// ERR_DATAV_ALERT_INVALID_THRESHOLD -> EInvalidThreshold,
/// ERR_DATAV_ALERT_UNSUPPORTED_OPERATOR -> EUnsupportedOperator,
/// ERR_DATAV_INVALID_SCREEN_LAYOUT -> EInvalidScreenLayout (reason text,
/// upstream ARG_REASON), ERR_DATAV_SCREEN_WIDGET_UNKNOWN_COMPONENT ->
/// EWidgetUnknownComponent(componentType, widgetId),
/// ERR_DATAV_SCREEN_WIDGET_OUT_OF_BOUNDS -> EWidgetOutOfBounds(widgetId,
/// canvas dims folded into the message — degradation registered in README).
/// Struct-level validation uses EInvalidField(reason).

///|
pub(all) suberror DataError {
  EInvalidField(String)
  EInvalidScreenLayout(String)
  EWidgetUnknownComponent(String, String)
  EWidgetOutOfBounds(String)
  EInvalidThreshold(String)
  EValueRequired(String)
  EUnsupportedOperator(String)
}

///|
fn field_required(name : String) -> DataError {
  EInvalidField("missing required field: \{name}")
}

///|
fn field_positive(name : String) -> DataError {
  EInvalidField("field must be >= 0: \{name}")
}
