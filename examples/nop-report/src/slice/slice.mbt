/// nop-report-example/slice — 报表竖切片（engines-formats WI31）：
/// ① rule 树判定（注入谓词 + Evidence）→ ② record FieldMapping 组装
/// （跨模块值域桥：nop-core/value Value → nop-record/model Value 显式
/// adapter，包内投影、逐字段）→ ③ report TableExpander 行/列展开
/// （求值器注入闭包，字段读取回落到 ② 的映射产物）→ ④ excel 单元格
/// 引用 + 序列日期输出投影 → ⑤ pdf 几何（Rectangle/Ruling 裁剪）+
/// TOC 目录行检测验证投影。错误面贯穿（测试覆盖 rule 不命中、转换
/// 失败、mandatory 缺源、展开上限、非法单元格引用）。
///
/// 纯 MoonBit 组装：零上游探针、零宿主 IO（真实 xlsx/PDF 二进制输出
/// 与 UI 属宿主，见计划 Non-Goals）。
///
/// 不变量面（INV）：
/// - INV-S1 值域桥逐变体显式投影，无静默丢失（VDec→字符串载体、
///   VMap→Xpt 域显式 VNull，均见 adapter note）。
/// - INV-S2 展开列表与规则输出同源——③ 字段闭包回落读取 ② 映射产物，
///   slice 内自证（field("tier") 实读断言）。
/// - INV-S3 错误面 typed 冒出：RuleError/MappingError/XptFail/ExcelFail/
///   SliceFail，无静默吞错（测试逐面覆盖）。
/// - INV-S4 module 限定消费：report 与 excel 同名 fn
///   `position_to_ab_string`（二参/四参分歧）由 @report/@excel 前缀钉定。
/// - INV-S5 根 moon.work 零触碰；嵌套 moon.work 成员为 up-tree 相对路径
///   （nop-kernel WI25 / nop-ai-toolchain WI7 先例形）。
/// - INV-S6 零宿主 IO、零上游探针（各 module 已复审语义为契约）。

///|
/// 跨模块值域桥（评审 REQUIRED② 钉定面）：rule 面值域
/// `entropy-cloud/nop-core/value` Value → record 面值域
/// `entropy-cloud/nop-record/model` Value。逐变体显式投影：
/// VDec 为 decimal 域，record 侧无 decimal 变体 → 字符串载体
/// （dec_to_string 规范形），有界投影选择、非静默丢失。

///|
pub fn rule_value_to_record(v : @vae.Value) -> @rmodel.Value {
  match v {
    @vae.VNull => @rmodel.VNull
    @vae.VBool(b) => @rmodel.VBool(b)
    @vae.VInt(i) => @rmodel.VInt(i)
    @vae.VDec(d) => @rmodel.VString(@vae.dec_to_string(d))
    @vae.VStr(s) => @rmodel.VString(s)
    @vae.VList(xs) => @rmodel.VList(xs.map(rule_value_to_record))
    @vae.VMap(m) => {
      let out : Map[String, @rmodel.Value] = Map([])
      for k, v in m {
        out.set(k, rule_value_to_record(v))
      }
      @rmodel.VMap(out)
    }
  }
}

///|
/// record 面值 → report Xpt 值投影（展开引擎求值闭包消费面）：
/// 标量三型直投；VInt(Int64) → VDouble（XptValue.VInt 为 Int32 域，
/// 报表数值展示面 double 足够）；VMap 不入本切片投影域 → VNull
/// 显式（不猜测展开语义）。
pub fn record_value_to_xpt(v : @rmodel.Value) -> @report.XptValue {
  match v {
    @rmodel.VNull => @report.VNull
    @rmodel.VBool(b) => @report.VBool(b)
    @rmodel.VInt(i) => @report.VDouble(i.to_double())
    @rmodel.VFloat(d) => @report.VDouble(d)
    @rmodel.VString(s) => @report.VStr(s)
    @rmodel.VList(xs) => @report.VList(xs.map(record_value_to_xpt))
    @rmodel.VMap(_) => @report.VNull
  }
}

///|
/// ① 规则阶段产物：命中位 + (输出名, rule 值域值) 对（RuleRuntime
/// outputs 闭面直接读回——pub(all) struct，WI31 评审钉定
/// RuleRuntime::get_output_list 消费面在 run 侧另证）。
pub(all) struct RuleStage {
  hit : Bool
  outputs : Array[(String, @vae.Value)]
}

///|
/// 字面输出构造便捷面。
fn lit(name : String, v : @vae.Value) -> @rule.RuleOutputValue {
  { name, source: @rule.OLit(v), }
}

///|
/// ① rule 树判定：注入谓词（amount >= threshold 分级，silver 兜底叶），
/// `execute_tree` 驱动，命中后 `RuleRuntime::get_output_list` 逐名读回。
pub fn stage1_run_rule(
  amount : Int64,
  threshold : Int64,
) -> RuleStage raise @rule.RuleError {
  let ev = @rule.Evidence::new()
  ev.set("amount", @vae.VInt(amount))
  let tree = @rule.node(
    predicate=@rule.Compare(@rule.OpGe, "amount", @vae.VInt(0)),
    children=[
      @rule.leaf(
        predicate=@rule.Compare(@rule.OpGe, "amount", @vae.VInt(threshold)),
        outputs=[
          lit("tier", @vae.VStr("gold")),
          lit("discount", @vae.VStr("20")),
        ],
      ),
      @rule.leaf(outputs=[
        lit("tier", @vae.VStr("silver")),
        lit("discount", @vae.VStr("5")),
      ]),
    ],
  )
  let result = @rule.execute_tree(tree, ev)
  let outputs : Array[(String, @vae.Value)] = []
  for name in ["tier", "discount"] {
    for v in result.rt.get_output_list(name) {
      outputs.push((name, v))
    }
  }
  { hit: result.hit, outputs, }
}

///|
/// ② record 组装：值域桥逐字段投影成源 map，`FieldMapping::apply_fields`
/// （含 `std_convert` 文本→整数转换面）产出目标 map。
pub fn stage2_map_fields(
  outputs : Array[(String, @vae.Value)],
) -> Map[String, @rmodel.Value] raise @mapping.MappingError {
  let source : Map[String, @rmodel.Value] = Map([])
  for pair in outputs {
    source.set(pair.0, rule_value_to_record(pair.1))
  }
  let tier = { ..@mapping.FieldMapping::new("tier"), from: Some("tier"), }
  let discount = {
    ..@mapping.FieldMapping::new("discount"),
    from: Some("discount"),
    data_type: Some(@rmodel.DTInt),
  }
  let target : Map[String, @rmodel.Value] = Map([])
  let ctx : Map[String, @rmodel.Value] = Map([])
  @mapping.apply_fields([tier, discount], source, target, ctx)
  target
}

///|
/// ③ report 展开：模板 2×2 表，(1,0) 行展开器（expand 列表 = ② 映射
/// 产物的 tier 值承载），(1,1) 为行后代格（随 duplicate 携带）；
/// `XptRuntime::make` 字段闭包回落读取映射产物；`TableExpander::expand`
/// 驱动。返回展开后行/列数。
pub fn stage3_expand(
  mapped : Map[String, @rmodel.Value],
  expand_values : Array[@report.XptValue],
) -> (Int32, Int32) raise @report.XptFail {
  let tier = match mapped.get("tier") {
    Some(@rmodel.VString(s)) => s
    _ => ""
  }
  let table = @report.ExpandedTable::make_empty(2, 2)
  let a_model = @report.XptCellModel::make("A")
  a_model.expand_type = Some(@report.R)
  a_model.expand_action = Some(_rt => @report.VList(expand_values))
  let a = table.rows[1].get_cell(0).unwrap()
  a.model = Some(a_model)
  table.add_named_cell(a)
  let b = table.rows[1].get_cell(1).unwrap()
  b.model = Some(@report.XptCellModel::make("B"))
  table.add_named_cell(b)
  b.row_parent = Some(a)
  a.row_descendants = Some((Map([]) : Map[String, Array[@report.ExpandedCell]]))
  a.row_descendants.unwrap().set("B", [b])
  let rt = @report.XptRuntime::make((_cell, _rt) => @report.VNull, (name, _rt) => {
    match mapped.get(name) {
      Some(v) => record_value_to_xpt(v)
      None => @report.VNull
    }
  })
  let expander = @report.TableExpander::make(table)
  expander.expand(rt)
  // 字段闭包实读坐实（展开值与映射产物同源）
  let read_back = rt.field("tier")
  if read_back.to_text() != tier {
    abort("slice: field closure tier mismatch")
  }
  (table.rows.length(), table.cols.length())
}

///|
/// 切片级 typed 错误载体（跨模块错误面收敛点）。
pub(all) suberror SliceFail {
  EExcelRef(String)
}

///|
/// SliceFail 错误码面（nop.err.slices.* 示例域命名，verbatim 非上游契约）。
pub fn SliceFail::code(self : SliceFail) -> String {
  match self {
    EExcelRef(_) => "nop.err.slices.excel-ref"
  }
}

///|
/// ④ excel 输出投影：`parse_cell_ref` 解析 sheet!$B$3 引用 → 0 基
/// (row, col) 经 `position_to_ab_string`（excel 四参形——与 report
/// 同名二参形分歧，module 限定防误接）重构绝对引用文本；
/// `excel_serial_from_ymd` 产报告日期序列值。引用非法 → SliceFail
/// typed 冒出。返回投影行。
pub fn stage4_excel_projection(
  report_date : (Int32, Int32, Int32),
) -> (String, Double) raise SliceFail {
  let parsed = @excel.parse_cell_ref("Invoice!$B$3")
  let cell = match parsed {
    Ok(c) => c
    Err(e) => raise EExcelRef(e.code())
  }
  let row = cell.cell_range.first_row_index
  let col = cell.cell_range.first_col_index
  let text = @excel.position_to_ab_string(row, col, true, true)
  let serial = @excel.excel_serial_from_ymd(
    report_date.0,
    report_date.1,
    report_date.2,
    0.0,
    false,
  )
  (text, serial)
}

///|
/// ⑤ pdf 验证投影：Ruling 集对 Rectangle 区域裁剪（`crop_rulings_to_area`）
/// + TOC 目录行检测（`toc_detect_all`）。返回 (裁剪后线数, TOC 标题集)。
pub fn stage5_pdf_verification(
  toc_lines : Array[String],
) -> (Int32, Array[String]) {
  let area = @pdf.Rectangle::new(0.0, 100.0, 200.0, 150.0)
  let rulings = [
    @pdf.Ruling::new(0.0, 10.0, 200.0, 10.0),
    @pdf.Ruling::new(150.0, 0.0, 150.0, 100.0),
    @pdf.Ruling::new(500.0, 0.0, 500.0, 100.0),
  ]
  let cropped = @pdf.crop_rulings_to_area(rulings, area)
  let titles = @pdf.toc_detect_all(toc_lines).map(t => t.get_title())
  (cropped.length(), titles)
}

///|
/// 端到端竖切片报告（五阶段产物 + 汇总文本，发布/断言两用面）。
pub(all) struct SliceReport {
  rule_hit : Bool
  tier : String
  expand_rows : Int32
  expand_cols : Int32
  cell_ref_text : String
  date_serial : Double
  cropped_rulings : Int32
  toc_titles : Array[String]
  summary : String
}

///|
/// run_vertical_slice——`examples/nop-report` 竖切片总入口：
/// ①→②→③→④→⑤ 全链组装，任意阶段 typed 错误显式冒出。
pub fn run_vertical_slice(
  amount : Int64,
  threshold : Int64,
  report_date : (Int32, Int32, Int32),
  toc_lines : Array[String],
) -> SliceReport raise {
  let r1 = stage1_run_rule(amount, threshold)
  let mapped = stage2_map_fields(r1.outputs)
  let tier = match mapped.get("tier") {
    Some(@rmodel.VString(s)) => s
    _ => ""
  }
  // 展开列表与规则输出同源：每命中一行 tier 值展开一行
  let (rows, cols) = stage3_expand(mapped, [@report.VStr(tier)])
  let (cell_ref_text, serial) = stage4_excel_projection(report_date)
  let (cropped, titles) = stage5_pdf_verification(toc_lines)
  {
    rule_hit: r1.hit,
    tier,
    expand_rows: rows,
    expand_cols: cols,
    cell_ref_text,
    date_serial: serial,
    cropped_rulings: cropped,
    toc_titles: titles,
    summary: "slice: tier=\{tier} rows=\{rows} cols=\{cols} ref=\{cell_ref_text} serial=\{serial} rulings=\{cropped} toc=\{titles.length()}",
  }
}
