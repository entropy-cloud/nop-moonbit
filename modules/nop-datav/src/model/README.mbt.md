# src/model — 四配置模型闭面 + 快照投影 + 纯校验面

上游只读探针锚：`nop-datav/nop-datav-meta/_templates/`（8 模板）+
`nop-datav/nop-datav-service/src/main/java/io/nop/datav/service/`（2 纯类）
@5b0e96ca。

- 四配置模型闭面（INV-D1）：Dashboard/Screen/AlertRule/ReportTask，字段集
  逐一镜像上游模板（(a)-(d)）；layoutConfig/paramConfig/stateContent/
  widgetConfig/snapshotContent 均为不透明 JSON 文字符串；全部
  `*Component` 表单组件字段排除（宿主）。
- 复合面（INV-D1）：Panel/DashboardTab/DatasetRef/FilterState/ScreenWidget
  + AuditFields 审计族（delFlag/version/createdBy/createTime/updatedBy/
  updateTime/remark）。
- adaptorMode 投影（INV-D2）：ScreenAdaptorMode.java 常量
  HEIGHT_FIRST=0/FULL=10/KEEP=20 + `is_valid_adaptor_mode`。
- 比较器（INV-D3）：`compare_alert_threshold(value, operator, threshold,
  threshold2)` 纯函数——七算子、大小写不敏感、Int64/Double 一致数值投影、
  between 闭区间、错误三元组（EValueRequired/EInvalidThreshold/
  EUnsupportedOperator）显式失败（INV-D4）。
- 布局校验（INV-D5）：`parse_screen_layout`/`parse_screen_snapshot_layout`
  显式失败语义——解析失败/画布非法/adaptorMode 非法 →
  EInvalidScreenLayout（reason 文本投影上游 ARG_REASON）；未注册组件 →
  EWidgetUnknownComponent(componentType, widgetId)；负坐标/非正宽高/
  x+w、y+h 越界 → EWidgetOutOfBounds；**重叠不阻断**；z 缺省 0；
  `validate_component_type` 直查面。
- 快照投影（INV-D6）：snapshotVersion 整数、**0 = 草稿/无版本**
  （`is_draft_snapshot_version`）；`publish_dashboard_snapshot`/
  `publish_screen_snapshot` 发布投影（版本必须为正、内容非空）+
  `snapshot_matches_*` publishedVersion↔snapshot 行可校验投影。
- 结构级校验（INV-D7）：必填标识符/adaptorMode 值域/告警算子字典值域/
  rearmSeconds/graceMinutes/publishedVersion/snapshotVersion 非负 + 快照
  内容非空；错误统一 DataError suberror（EInvalidField 承载结构级面）。
- 零 import（闭裁决 (g)）：moon.mod 声明 nop-core 按 owner 行，包级实测
  零消费（WI11「声明未消费」登记）；JSON 解析为包内手写最小面
  （`parse_json`/`json_get`/`json_int`/`json_num`/`json_str`）。
