# nop-report-example — 报表竖切片样例（engines-formats WI31）

单样例集成已交付的五个引擎/格式 module：**rule 树判定（注入谓词）→
record FieldMapping 组装（跨模块值域桥）→ report TableExpander 行/列展开
→ excel 单元格引用/序列日期输出投影 → pdf 几何/TOC 检测验证投影**——全链
纯 MoonBit 组装、单样例内可运行可断言，错误面贯穿（typed 错误显式冒出）。

## 模块形态（standalone 嵌套独立 module）

本目录是**独立嵌套 moon module**（`entropy-cloud/nop-report-example`），
**不入根 moon.work**（nop-kernel WI25 / nop-ai-toolchain WI7 先例形）——根
`moon` 命令跳过它，全树四后端测试计数零变化（1828/1789=1785+4/1791/
1833=1831+2 基线不变）；验证走成员级门禁，在本目录执行：

```bash
export PATH="$HOME/.moon/bin:$PATH"
cd examples/nop-report
moon check --deny-warn --target all && moon test --target all
```

依赖解析：entropy-cloud 各 module 尚未发布到 mooncakes registry，故本模块自带
嵌套 `moon.work`，以 up-tree 相对路径把兄弟 module（core/xlang/rule/record/
report/excel/pdf——含传递闭包 core+xlang）列为本地 member；根 moon.work 零触碰。

## 竖切片叙事（rule → record → report → excel → pdf）

- **① rule 判定**（`stage1_run_rule`）：注入谓词 `Compare(OpGe,"amount",…)`
  分级树（gold 阈值叶 + silver 兜底叶），`@rule.execute_tree` 驱动，
  `RuleRuntime::get_output_list` 逐名读回输出（tier/discount，nop-core
  value 域）。
- **② record 组装**（`stage2_map_fields`）：**跨模块值域桥**
  `rule_value_to_record`（见下）逐字段投影成源 map，`@mapping.apply_fields`
  （FieldMapping from/mandatory 面）+ `std_convert` 文本→整数转换
  产出目标 map。
- **③ report 展开**（`stage3_expand`）：模板 2×2 表，(1,0) 行展开器
  （expand 列表与规则输出同源），(1,1) 行后代格随 duplicate 携带；
  `XptRuntime::make` 求值/字段双注入闭包（字段读取回落到 ② 映射产物），
  `TableExpander::expand` 驱动，展开后行/列数断言。
- **④ excel 投影**（`stage4_excel_projection`）：`parse_cell_ref`
  解析 `Invoice!$B$3` → 0 基 (row,col) 经 `position_to_ab_string`
  （**excel 四参形**——与 report 同名二参形分歧，module 限定防误接）
  重构绝对引用文本；`excel_serial_from_ymd` 产序列日期（测试含
  `excel_serial_to_datetime` 往返）。
- **⑤ pdf 验证**（`stage5_pdf_verification`）：`Rectangle`/`Ruling`
  几何 + `crop_rulings_to_area` 区域裁剪（区域内线保留、区域外裁掉）+
  `toc_detect_all` 目录行检测（物理页/逻辑页两形）。

## 跨模块值域桥（adapter note）

rule 面值域为 `entropy-cloud/nop-core/value` Value（`@vae`），record 面值域
为 `entropy-cloud/nop-record/model` 自有 Value struct——切片不可隐式互通，
显式包内 adapter `rule_value_to_record` 逐变体投影：VNull/VBool/VInt/VStr
直投；**VDec → VString（dec_to_string 规范形）**——record 侧无 decimal
变体的有界投影选择，非静默丢失；VList 递归、VMap 递归。下游
`record_value_to_xpt`（record → report XptValue）同形声明：标量直投、
VInt(Int64)→VDouble（XptValue.VInt 为 Int32 域）、VMap 显式 VNull 不猜测
展开语义。

## 错误面

- rule：根谓词拒绝 → `hit=false`、零输出（判定非报错语义）。
- mapping：`std_convert` 非数值文本→整数 → `EConvertFailed`；
  mandatory 映射缺源 → `EFieldMandatory`。
- report：展开上限 `max_expand_rows` → `MaxExpandRowsExceeded` typed 冒出。
- excel：非法单元格引用 → `parse_cell_ref` `Err(ExcelFail)` 分支显式面。
- 切片级收敛点：`SliceFail::EExcelRef`（错误码 `nop.err.slices.excel-ref`，
  示例域命名，非上游契约）。

## 各 module 契约引用（状态权威）

| module | 消费面 | 契约权威 |
| --- | --- | --- |
| `modules/nop-rule` | `execute_tree`/`eval_predicate`/`Evidence::set`/`RuleRuntime::get_output_list` | module map §6.5 行 + module README |
| `modules/nop-record` | `FieldMapping::apply_fields`/`apply_field`/`std_convert` | module map §6.6 行 + module README |
| `modules/nop-report` | `ExpandedTable::make_empty`/`TableExpander::make`+`expand`/`XptRuntime::make` | module map §6.5 行 + module README |
| `modules/nop-excel` | `parse_cell_ref`/`position_to_ab_string`/`excel_serial_from_ymd`/`excel_serial_to_datetime` | module map §6.6 行 + module README |
| `modules/nop-pdf` | `Rectangle`/`Ruling`/`crop_rulings_to_area`/`toc_detect_all` | module map §6.6 行 + module README |

## 降级表（宿主域，本样例零触碰）

真实 xlsx/PDF 二进制输出（宿主 IO）、UI（宿主）、xlsx zip/XML 管线、
PDFBox 解析渲染、报表 renderer 五族——均宿主，本样例只消费已交付纯逻辑面。
