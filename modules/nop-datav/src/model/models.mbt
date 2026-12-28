/// Shared audit field family (upstream template delFlag/version/createdBy/
/// createTime/updatedBy/updateTime/remark, present on every config entity).

///|
pub(all) struct AuditFields {
  del_flag : Int32
  version : Int32
  created_by : String
  create_time : String?
  updated_by : String
  update_time : String?
  remark : String
}

///|
pub fn AuditFields::default() -> AuditFields {
  {
    del_flag: 0,
    version: 0,
    created_by: "",
    create_time: None,
    updated_by: "",
    update_time: None,
    remark: "",
  }
}

/// Upstream dict datav/dashboard-type etc. labels are projected as the
/// `*_label` sibling fields of the JSON templates (dictionary text, opaque).

/// (a) Dashboard face — _templates/_NopDatavDashboard.json.
/// layoutConfig/paramConfig = opaque JSON text. layoutConfigComponent /
/// paramConfigComponent EXCLUDED (host). publishedVersion <-> snapshot row
/// (adjudication (e)).

///|
pub(all) struct Dashboard {
  dashboard_id : String
  dashboard_name : String
  display_name : String
  description : String
  dashboard_type : Int32
  dashboard_type_label : String
  publish_status : Int32
  publish_status_label : String
  published_version : Int32
  published_by : String
  published_time : String?
  layout_config : String
  param_config : String
  audit : AuditFields
}

///|
pub fn Dashboard::default() -> Dashboard {
  {
    dashboard_id: "",
    dashboard_name: "",
    display_name: "",
    description: "",
    dashboard_type: 0,
    dashboard_type_label: "",
    publish_status: 0,
    publish_status_label: "",
    published_version: 0,
    published_by: "",
    published_time: None,
    layout_config: "",
    param_config: "",
    audit: AuditFields::default(),
  }
}

/// (a) composite _NopDatavPanel.json (panelConfigComponent excluded).

///|
pub(all) struct Panel {
  panel_id : String
  dashboard_id : String
  panel_name : String
  display_name : String
  panel_type : Int32
  panel_type_label : String
  dataset_ref_id : String
  tab_id : String
  sort_order : Int32
  panel_config : String
  audit : AuditFields
}

///|
pub fn Panel::default() -> Panel {
  {
    panel_id: "",
    dashboard_id: "",
    panel_name: "",
    display_name: "",
    panel_type: 0,
    panel_type_label: "",
    dataset_ref_id: "",
    tab_id: "",
    sort_order: 0,
    panel_config: "",
    audit: AuditFields::default(),
  }
}

/// (a) composite _NopDatavDashboardTab.json (tabConfigComponent excluded).

///|
pub(all) struct DashboardTab {
  tab_id : String
  dashboard_id : String
  tab_name : String
  display_name : String
  sort_order : Int32
  tab_config : String
  audit : AuditFields
}

///|
pub fn DashboardTab::default() -> DashboardTab {
  {
    tab_id: "",
    dashboard_id: "",
    tab_name: "",
    display_name: "",
    sort_order: 0,
    tab_config: "",
    audit: AuditFields::default(),
  }
}

/// (a) composite _NopDatavDatasetRef.json (paramMappingComponent excluded).

///|
pub(all) struct DatasetRef {
  dataset_ref_id : String
  dashboard_id : String
  ref_dataset_id : String
  ref_dataset_name : String
  param_mapping : String
  audit : AuditFields
}

///|
pub fn DatasetRef::default() -> DatasetRef {
  {
    dataset_ref_id: "",
    dashboard_id: "",
    ref_dataset_id: "",
    ref_dataset_name: "",
    param_mapping: "",
    audit: AuditFields::default(),
  }
}

/// (a) composite _NopDatavFilterState.json (stateContent = opaque JSON text,
/// stateContentComponent excluded).

///|
pub(all) struct FilterState {
  state_id : String
  user_name : String
  dashboard_id : String
  state_content : String
  audit : AuditFields
}

///|
pub fn FilterState::default() -> FilterState {
  {
    state_id: "",
    user_name: "",
    dashboard_id: "",
    state_content: "",
    audit: AuditFields::default(),
  }
}

/// ScreenAdaptorMode.java constants (dict datav/screen-adaptor):
/// 0 = HEIGHT_FIRST (scale by height, width scrolls), 10 = FULL,
/// 20 = KEEP (no scaling).

///|
pub const ADAPTOR_HEIGHT_FIRST : Int32 = 0

///|
pub const ADAPTOR_FULL : Int32 = 10

///|
pub const ADAPTOR_KEEP : Int32 = 20

///|
pub fn is_valid_adaptor_mode(mode : Int32) -> Bool {
  mode == ADAPTOR_HEIGHT_FIRST || mode == ADAPTOR_FULL || mode == ADAPTOR_KEEP
}

/// (b) Screen face — _templates/_NopDatavScreen.json
/// (backgroundConfigComponent excluded).

///|
pub(all) struct Screen {
  screen_id : String
  screen_name : String
  display_name : String
  description : String
  screen_width : Int32
  screen_height : Int32
  adaptor_mode : Int32
  adaptor_mode_label : String
  background_config : String
  thumbnail : String
  publish_status : Int32
  publish_status_label : String
  published_version : Int32
  published_by : String
  published_time : String?
  audit : AuditFields
}

///|
pub fn Screen::default() -> Screen {
  {
    screen_id: "",
    screen_name: "",
    display_name: "",
    description: "",
    screen_width: 0,
    screen_height: 0,
    adaptor_mode: ADAPTOR_HEIGHT_FIRST,
    adaptor_mode_label: "",
    background_config: "",
    thumbnail: "",
    publish_status: 0,
    publish_status_label: "",
    published_version: 0,
    published_by: "",
    published_time: None,
    audit: AuditFields::default(),
  }
}

/// (b) composite _NopDatavScreenWidget.json (widgetConfig = opaque JSON text,
/// widgetConfigComponent excluded). x/y/w/h/z drive the bounds validation
/// (adjudication (f)).

///|
pub(all) struct ScreenWidget {
  widget_id : String
  screen_id : String
  widget_name : String
  display_name : String
  component_type : String
  dataset_ref_id : String
  x : Int32
  y : Int32
  w : Int32
  h : Int32
  z : Int32
  widget_config : String
  audit : AuditFields
}

///|
pub fn ScreenWidget::default() -> ScreenWidget {
  {
    widget_id: "",
    screen_id: "",
    widget_name: "",
    display_name: "",
    component_type: "",
    dataset_ref_id: "",
    x: 0,
    y: 0,
    w: 0,
    h: 0,
    z: 0,
    widget_config: "",
    audit: AuditFields::default(),
  }
}

/// (c) AlertRule face — _templates/_NopDatavAlertRule.json. thresholdValue2
/// is nullable (template placeholder 0.0 but comparator semantics demand a
/// null path for between). params = opaque JSON text; notifyChannelsComponent
/// / recipientsComponent / paramsComponent EXCLUDED (host). AlertEvaluator /
/// AlertAggregator / AlertScheduler / AlertState = host.

///|
pub(all) struct AlertRule {
  alert_rule_id : String
  rule_name : String
  display_name : String
  panel_id : String
  value_field : String
  aggregation : String
  aggregation_label : String
  operator : String
  operator_label : String
  threshold_value : Double
  threshold_value2 : Double?
  rearm_seconds : Int32
  notify_channels : String
  recipients : String
  cron_expr : String
  params : String
  template_key : String
  status : Int32
  status_label : String
  audit : AuditFields
}

///|
pub fn AlertRule::default() -> AlertRule {
  {
    alert_rule_id: "",
    rule_name: "",
    display_name: "",
    panel_id: "",
    value_field: "",
    aggregation: "",
    aggregation_label: "",
    operator: "gt",
    operator_label: "",
    threshold_value: 0.0,
    threshold_value2: None,
    rearm_seconds: 0,
    notify_channels: "",
    recipients: "",
    cron_expr: "",
    params: "",
    template_key: "",
    status: 0,
    status_label: "",
    audit: AuditFields::default(),
  }
}

/// (d) ReportTask face — _templates/_NopDatavReportTask.json including
/// graceMinutes / lastRunTime / lastRunStatus / lastRunError. report/ 7
/// classes + ReportDelivery + ExportTask = host.

///|
pub(all) struct ReportTask {
  report_task_id : String
  task_name : String
  display_name : String
  dashboard_id : String
  cron_expr : String
  format : String
  format_label : String
  recipients : String
  notify_channels : String
  params : String
  status : Int32
  status_label : String
  grace_minutes : Int32
  template_key : String
  last_run_time : String?
  last_run_status : String
  last_run_error : String
  audit : AuditFields
}

///|
pub fn ReportTask::default() -> ReportTask {
  {
    report_task_id: "",
    task_name: "",
    display_name: "",
    dashboard_id: "",
    cron_expr: "",
    format: "",
    format_label: "",
    recipients: "",
    notify_channels: "",
    params: "",
    status: 0,
    status_label: "",
    grace_minutes: 0,
    template_key: "",
    last_run_time: None,
    last_run_status: "",
    last_run_error: "",
    audit: AuditFields::default(),
  }
}

/// (e) Snapshot faces — _NopDatavDashboardSnapshot.json /
/// _NopDatavScreenSnapshot.json. snapshotVersion: 0 = draft/no version
/// (ScreenLayoutParser javadoc "已发布快照才有版本号"); snapshotContent =
/// opaque JSON text. Storage/read services = host; upstream has NO separate
/// resource-version service class — versioning IS the snapshot row projection.

///|
pub(all) struct DashboardSnapshot {
  snapshot_id : String
  dashboard_id : String
  snapshot_version : Int32
  snapshot_content : String
  published_by : String
  published_time : String?
  audit : AuditFields
}

///|
pub fn DashboardSnapshot::default() -> DashboardSnapshot {
  {
    snapshot_id: "",
    dashboard_id: "",
    snapshot_version: 0,
    snapshot_content: "",
    published_by: "",
    published_time: None,
    audit: AuditFields::default(),
  }
}

///|
pub(all) struct ScreenSnapshot {
  snapshot_id : String
  screen_id : String
  snapshot_version : Int32
  snapshot_content : String
  published_by : String
  published_time : String?
  audit : AuditFields
}

///|
pub fn ScreenSnapshot::default() -> ScreenSnapshot {
  {
    snapshot_id: "",
    screen_id: "",
    snapshot_version: 0,
    snapshot_content: "",
    published_by: "",
    published_time: None,
    audit: AuditFields::default(),
  }
}
