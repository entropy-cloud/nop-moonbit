/// Snapshot projection face (adjudication (e)): versioning IS the snapshot
/// row projection — upstream has NO separate resource-version service class.
/// Publishing a dashboard/screen bumps to the next positive version (0 is
/// reserved for draft) and produces the snapshot row; Dashboard.publishedVersion
/// <-> DashboardSnapshot.snapshotVersion correspondence is checkable.

///|
pub fn publish_dashboard_snapshot(
  dashboard : Dashboard,
  content : String,
  publisher : String,
  published_time : String?,
  next_version : Int32,
) -> (Dashboard, DashboardSnapshot) raise DataError {
  if next_version <= 0 {
    raise EInvalidField(
      "published snapshot version must be positive (0 = draft): \{next_version}",
    )
  }
  if content.is_empty() {
    raise EInvalidField("snapshot content must not be empty")
  }
  let dash = {
    ..dashboard,
    published_version: next_version,
    publish_status: 1,
    published_by: publisher,
    published_time,
  }
  let snap = {
    ..DashboardSnapshot::default(),
    snapshot_id: "",
    dashboard_id: dashboard.dashboard_id,
    snapshot_version: next_version,
    snapshot_content: content,
    published_by: publisher,
    published_time,
  }
  (dash, snap)
}

///|
pub fn publish_screen_snapshot(
  screen : Screen,
  content : String,
  publisher : String,
  published_time : String?,
  next_version : Int32,
) -> (Screen, ScreenSnapshot) raise DataError {
  if next_version <= 0 {
    raise EInvalidField(
      "published snapshot version must be positive (0 = draft): \{next_version}",
    )
  }
  if content.is_empty() {
    raise EInvalidField("snapshot content must not be empty")
  }
  let scr = {
    ..screen,
    published_version: next_version,
    publish_status: 1,
    published_by: publisher,
    published_time,
  }
  let snap = {
    ..ScreenSnapshot::default(),
    snapshot_id: "",
    screen_id: screen.screen_id,
    snapshot_version: next_version,
    snapshot_content: content,
    published_by: publisher,
    published_time,
  }
  (scr, snap)
}

/// Dashboard.publishedVersion <-> snapshot row projection check.

///|
pub fn snapshot_matches_dashboard(
  snapshot : DashboardSnapshot,
  dashboard : Dashboard,
) -> Bool {
  snapshot.dashboard_id == dashboard.dashboard_id &&
  snapshot.snapshot_version == dashboard.published_version &&
  !is_draft_snapshot_version(snapshot.snapshot_version)
}

///|
pub fn snapshot_matches_screen(
  snapshot : ScreenSnapshot,
  screen : Screen,
) -> Bool {
  snapshot.screen_id == screen.screen_id &&
  snapshot.snapshot_version == screen.published_version &&
  !is_draft_snapshot_version(snapshot.snapshot_version)
}

/// Struct-level validation (adjudication (f): required fields / dict value
/// domains / enum domains; upstream has no other standalone validator class
/// family — the rest rides host runtime).

///|
pub fn validate_dashboard(dashboard : Dashboard) -> Unit raise DataError {
  if dashboard.dashboard_id.is_empty() {
    raise field_required("dashboardId")
  }
  if dashboard.dashboard_name.is_empty() {
    raise field_required("dashboardName")
  }
  if dashboard.published_version < 0 {
    raise field_positive("publishedVersion")
  }
  if dashboard.audit.version < 0 {
    raise field_positive("version")
  }
}

///|
pub fn validate_panel(panel : Panel) -> Unit raise DataError {
  if panel.panel_id.is_empty() {
    raise field_required("panelId")
  }
  if panel.dashboard_id.is_empty() {
    raise field_required("dashboardId")
  }
}

///|
pub fn validate_dashboard_tab(tab : DashboardTab) -> Unit raise DataError {
  if tab.tab_id.is_empty() {
    raise field_required("tabId")
  }
  if tab.dashboard_id.is_empty() {
    raise field_required("dashboardId")
  }
}

///|
pub fn validate_dataset_ref(reference : DatasetRef) -> Unit raise DataError {
  if reference.dataset_ref_id.is_empty() {
    raise field_required("datasetRefId")
  }
  if reference.dashboard_id.is_empty() {
    raise field_required("dashboardId")
  }
  if reference.ref_dataset_id.is_empty() {
    raise field_required("refDatasetId")
  }
}

///|
pub fn validate_filter_state(state : FilterState) -> Unit raise DataError {
  if state.state_id.is_empty() {
    raise field_required("stateId")
  }
  if state.dashboard_id.is_empty() {
    raise field_required("dashboardId")
  }
}

///|
pub fn validate_screen(screen : Screen) -> Unit raise DataError {
  if screen.screen_id.is_empty() {
    raise field_required("screenId")
  }
  if screen.screen_name.is_empty() {
    raise field_required("screenName")
  }
  if screen.screen_width <= 0 {
    raise EInvalidField("field must be positive: screenWidth")
  }
  if screen.screen_height <= 0 {
    raise EInvalidField("field must be positive: screenHeight")
  }
  if !is_valid_adaptor_mode(screen.adaptor_mode) {
    raise EInvalidField("unknown adaptorMode: \{screen.adaptor_mode}")
  }
  if screen.published_version < 0 {
    raise field_positive("publishedVersion")
  }
}

///|
pub fn validate_alert_rule(rule : AlertRule) -> Unit raise DataError {
  if rule.alert_rule_id.is_empty() {
    raise field_required("alertRuleId")
  }
  if rule.rule_name.is_empty() {
    raise field_required("ruleName")
  }
  if rule.panel_id.is_empty() {
    raise field_required("panelId")
  }
  if !is_known_alert_operator(rule.operator) {
    raise EUnsupportedOperator("unknown operator: \{rule.operator}")
  }
  if rule.rearm_seconds < 0 {
    raise field_positive("rearmSeconds")
  }
}

///|
pub fn validate_report_task(task : ReportTask) -> Unit raise DataError {
  if task.report_task_id.is_empty() {
    raise field_required("reportTaskId")
  }
  if task.task_name.is_empty() {
    raise field_required("taskName")
  }
  if task.dashboard_id.is_empty() {
    raise field_required("dashboardId")
  }
  if task.grace_minutes < 0 {
    raise field_positive("graceMinutes")
  }
}

///|
pub fn validate_dashboard_snapshot(
  snapshot : DashboardSnapshot,
) -> Unit raise DataError {
  if snapshot.snapshot_id.is_empty() {
    raise field_required("snapshotId")
  }
  if snapshot.dashboard_id.is_empty() {
    raise field_required("dashboardId")
  }
  if snapshot.snapshot_version < 0 {
    raise field_positive("snapshotVersion")
  }
  if snapshot.snapshot_content.is_empty() {
    raise field_required("snapshotContent")
  }
}

///|
pub fn validate_screen_snapshot(
  snapshot : ScreenSnapshot,
) -> Unit raise DataError {
  if snapshot.snapshot_id.is_empty() {
    raise field_required("snapshotId")
  }
  if snapshot.screen_id.is_empty() {
    raise field_required("screenId")
  }
  if snapshot.snapshot_version < 0 {
    raise field_positive("snapshotVersion")
  }
  if snapshot.snapshot_content.is_empty() {
    raise field_required("snapshotContent")
  }
}
