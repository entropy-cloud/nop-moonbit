# nop-datav

`entropy-cloud/nop-datav` 是 nop 平台 MoonBit 移植的数据可视化纯逻辑 core
module（Dashboard/Screen/AlertRule/ReportTask 四配置模型 + 快照投影 +
AlertThresholdComparator 比较器语义 + ScreenLayoutParser 布局校验语义）：
上游 `nop-datav/`（8 maven 子模块 api/app/chart/codegen/core/dao/meta/service/
web，main java 152，不含测试）可移植面为闭裁决圈定的纯数据/纯校验面
（`docs/plans/nop-engines-formats/2026-12-28-4000-wi16-nop-datav-plan.md`
Closed Adjudication (a)-(g)：模板元模型字段面 17 取 8 + service/ 下 2 个
无状态纯类），其余为宿主面。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-datav@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，为上游 HEAD `c2f1d097` 祖先，`git merge-base --is-ancestor` OK，
本执行亲验）。逐文件探针钉定（均在上述 pin 下，路径 `nop-datav/` 前缀）：

| 探针文件 | 圈定面 |
| --- | --- |
| `nop-datav-meta/_templates/_NopDatavDashboard.json` | Dashboard 字段面（(a)） |
| `nop-datav-meta/_templates/_NopDatavPanel.json` | Panel 复合（(a)） |
| `nop-datav-meta/_templates/_NopDatavDashboardTab.json` | DashboardTab 复合（(a)） |
| `nop-datav-meta/_templates/_NopDatavDatasetRef.json` | DatasetRef 复合（(a)） |
| `nop-datav-meta/_templates/_NopDatavFilterState.json` | FilterState 复合（(a)） |
| `nop-datav-meta/_templates/_NopDatavScreen.json` | Screen 字段面（(b)） |
| `nop-datav-meta/_templates/_NopDatavScreenWidget.json` | ScreenWidget 复合（(b)） |
| `nop-datav-meta/_templates/_NopDatavAlertRule.json` | AlertRule 字段面（(c)） |
| `nop-datav-meta/_templates/_NopDatavReportTask.json` | ReportTask 字段面含 graceMinutes/lastRun*（(d)） |
| `nop-datav-meta/_templates/_NopDatavDashboardSnapshot.json` | Dashboard 快照面（(e)） |
| `nop-datav-meta/_templates/_NopDatavScreenSnapshot.json` | Screen 快照面（(e)） |
| `nop-datav-service/src/main/java/io/nop/datav/service/alert/AlertThresholdComparator.java` | 比较器纯语义 + 错误三元组（(c)） |
| `nop-datav-service/src/main/java/io/nop/datav/service/screen/ScreenAdaptorMode.java` | adaptorMode 字典 0=HEIGHT_FIRST/10=FULL/20=KEEP（(b)） |
| `nop-datav-service/src/main/java/io/nop/datav/service/screen/ScreenLayoutParser.java` | 布局解析显式失败校验 318L（(f)） |

**关键发现（闭裁决逐项）**：

- **比较器无状态纯函数**（(c)）：`AlertThresholdComparator` javadoc 自述
  「本类为无状态纯函数，便于单元测试直接覆盖」——operator ∈
  {gt,gte,lt,lte,eq,neq,between}（字典 `datav/alert-operator`），BigDecimal
  compareTo 投影为一致的 Int64/Double 数值比较（`AlertNum::to_dec`；Int64
  在 2^53 内精确——降级登记）；operator 大小写不敏感（上游
  `toLowerCase()`），null operator 归一 `""` 走未知算子错误；between 为
  闭区间 [thresholdValue, thresholdValue2]（compareTo >= 0 && <= 0）；错误
  三元组显式失败：null value/threshold → EValueRequired、between +
  null threshold2 → EInvalidThreshold、未知 operator →
  EUnsupportedOperator（非静默）。
- **ScreenLayoutParser 显式失败，无静默降级**（(f)）：JSON 解析失败/根非
  对象/内容空/画布缺失或非正/adaptorMode 非法（`ScreenAdaptorMode.isValid`）/
  widgets 非数组/widget 项非对象/componentType 缺失/坐标字段缺失或非数值 →
  全部 ERR_DATAV_INVALID_SCREEN_LAYOUT；组件类型未注册 →
  ERR_DATAV_SCREEN_WIDGET_UNKNOWN_COMPONENT（经 PanelComponentRegistry
  requireComponent，rule #24 无静默跳过——本 port 投影为调用方传入的注册
  组件类型集）；出界（负坐标/非正宽高/x+w>画布宽/y+h>画布高）→
  ERR_DATAV_SCREEN_WIDGET_OUT_OF_BOUNDS；**widget 重叠不阻断**（设计 §7.3
  装饰层叠合法场景）。z 缺省 0；快照 overload 仅追加 snapshotVersion，
  草稿 overload 保留 0（无双路径漂移）。
- **快照 0=草稿**（(e)）：snapshotVersion 整数，0 = 草稿/无版本
  （ScreenLayoutParser javadoc「仅追加 snapshotVersion（已发布快照才有
  版本号）」）；内容 = 不透明 JSON 文字符串；Dashboard.publishedVersion ↔
  对应 snapshot 行（本 port 落 `snapshot_matches_*` 可校验投影 + 发布时
  版本必须为正、0 保留草稿）。
- **上游无独立 resource-version 服务类**（(e)）：版本管理即快照行投影；
  快照存储/读取服务 = 宿主。
- **零 import（(g)）**：moon.mod 按 owner 行（module map §6.5）声明
  nop-core；模型面无 XNode/serialization 消费——两包级实测零 import，
  按 WI11「声明未消费」口径登记（先例 WI12/WI13/WI14/WI15）。布局内容
  JSON 解析为包内手写最小解析器（对象/数组/字符串含 \uXXXX/数字/布尔/
  null；数值投影 [-]int[.frac][eE±exp] 手写累加）。

## 包布局

| 包 | 面 | INV |
| --- | --- | --- |
| `src/model` | 四配置模型闭面 + 复合（Panel/DashboardTab/DatasetRef/FilterState/ScreenWidget）+ adaptorMode 常量投影 + 比较器 + 布局校验 + 快照投影 + 结构级校验 + 错误面 + 最小 JSON 面 | INV-D1~D7 |

## 保真 / 降级表

| 上游面 | 本 port 形态 | 状态 |
| --- | --- | --- |
| chart 渲染（nop-datav-chart，无 main java） | 不落（渲染宿主） | 宿主 |
| AlertEvaluator(515L)/AlertAggregator/NopDatavAlertScheduler/NopDatavAlertStateValue/NopDatavAlertType/`_NopDatavAlertState.json` | 不落（评估/调度/状态运行时） | 宿主 |
| report/ 全 7 类 + `_NopDatavReportDelivery.json`/`_NopDatavExportTask.json` | 不落（cron 调度/导出交付/通知/stuck 恢复运行时） | 宿主 |
| 快照存储/读取服务、资源版本管理服务 | 不落（版本=快照行投影，见上文） | 宿主或后续 |
| BigDecimal compareTo | 一致 Int64/Double 数值投影（Int64 超 2^53 精度有损） | 降级声明 |
| NaN 数值（compare_alert_threshold） | 程序化 NaN fail-silent（num_cmp 双臂 false 归 0 判 eq）——包内不可达（手写 JSON 数字解析产不出 NaN），上游 BigDecimal 亦无 NaN | 登记不修（WI19 F-3 勘误落地（WI20 回执不实之勘误）） |
| JSON 解析器与上游 JSON 库的接受面分歧（逐分支定性，不作全称概括） | ①代理对（\uD834\uDD1E）不合并——接受面放宽；②指数累加——WI36 已修复 fail-silent 错值面：指数累加按 400 饱和钳制 + 逐乘/除应用，"1e2147483648"→+Inf、"1e-2147483648"→0.0（WI35 F-1 探针实测原为静默 1.0——Int32::MIN 回绕 + WI34 esign 二次回绕；钳制同时消解 "1e99999999999" 近挂起循环），超界结果与上游 f64 饱和语义一致（该分支的接受面放宽残余：超界指数值上游亦接受）；③接受前导零（"007"→7.0）与裸控制字符（上游拒绝）——接受面放宽，负例测试已钉（WI21 F-3 欠账兑付于 WI36）；④负指数符号曾丢弃（`1e-2` → 100.0 静默错值，WI33 F-1）——WI34 已修复：num_from_token 应用 esign | 分歧登记（②④ fail-silent 错值面已修复；①③ 为接受面放宽） |
| PanelComponentRegistry（运行时 bean） | 调用方传入注册组件类型集参数 | 投影声明 |
| EWidgetOutOfBounds 的 ARG_CANVAS_WIDTH/HEIGHT 参数 | 并入错误消息文本 | 投影声明 |
| ScreenThemeParser/ScreenThemeConfig（主题解析） | 不落（闭裁决 (g) 排除面） | 宿主或后续 |
| chatbi/component/filter/linkage/query/export/layout/recovery/share/entity/service 根类 | 不落（闭裁决 (g) 排除面） | 宿主或后续 |
| nop-datav-app/web/dao/codegen/api/meta | 不落（app 入口装配/ORM 载体/生成面） | 宿主 |
| 布局内容 JSON 解析（上游 JsonTool） | 包内手写最小解析器（零 import 面） | 投影声明 |
| WI5 DELTA 残留：调度/通知/导出/stuck 扫描/ChatBI executor | 本 WI 增 AlertThresholdComparator 边界真值表 + 错误门序块（datav_wbtest） | 宿主 |
