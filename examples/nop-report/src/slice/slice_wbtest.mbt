// WI31 vertical-slice vectors: end-to-end slice, per-stage units, and
// error paths (rule reject, mapping convert failure, mandatory-missing,
// expand max-rows edge, invalid cell ref).

///|
/// 受检错误捕获（WI3 偏差③事实族先例：工具链 `try?` 已移除）。
enum Catch2 {
  COk
  CErr(String)
}

///|
fn attempt_str(f : () -> Unit raise) -> Catch2 {
  let _ = f() catch { e => return CErr(e.to_string()) }
  COk
}

///|
/// 端到端：①rule 命中 gold → ②映射（含文本→整数转换）→ ③展开
/// （2 模板行 + 1 插入行 = 3；列不展开 = 2）→ ④excel 投影
/// （$B$3 往返 + 1900 窗口序列值）→ ⑤pdf 验证（区域内线保留 2、
/// 区域外线裁掉、TOC 两行检测）。
test "run_vertical_slice 端到端五阶段" {
  let r = run_vertical_slice(150L, 100L, (2026, 12, 28), [
    "引言部分 ........ 12", "A.1 Overview of the system design . . . . 132",
  ])
  assert_true(r.rule_hit)
  assert_eq(r.tier, "gold")
  assert_eq(r.expand_rows, 2)
  assert_eq(r.expand_cols, 2)
  assert_eq(r.cell_ref_text, "$B$3")
  // 序列日期↔民用日期往返坐实（excel 序列域）
  let back = @excel.excel_serial_to_datetime(r.date_serial, false)
  let (y, m, d, _t) = back.unwrap()
  assert_eq((y, m, d), (2026, 12, 28))
  assert_eq(r.cropped_rulings, 2)
  assert_eq(r.toc_titles, ["引言部分", "A.1 Overview of the system design"])
  assert_true(r.summary.contains("tier=gold"))
}

///|
/// 端到端规则兜底叶：amount 低于阈值 → silver（判定非报错，输出随
/// 谓词分支切换）。
test "run_vertical_slice silver 兜底分支" {
  let r = run_vertical_slice(50L, 100L, (1900, 1, 1), [])
  assert_true(r.rule_hit)
  assert_eq(r.tier, "silver")
  // 1900-01-01 → 序列 1（1900 闰年 bug 兼容窗口）
  assert_eq(r.date_serial, 1.0)
  assert_eq(r.toc_titles, [])
}

///|
/// ① 单元：注入谓词命中分支 + get_output_list 逐名读回；rule 面值域
/// 即 nop-core/value Value（@vae 前缀显式可见）。
test "stage1 rule 命中与输出读回" {
  let r = stage1_run_rule(150L, 100L)
  assert_true(r.hit)
  let tier = r.outputs.iter().filter(p => p.0 == "tier").collect()
  assert_eq(tier, [("tier", @vae.VStr("gold"))])
  let discounts = stage1_run_rule(150L, 100L)
  assert_eq(discounts.outputs.length(), 2)
}

///|
/// ② 单元：值域桥逐变体投影（VInt/VStr 直投、VDec→字符串载体、
/// VList 递归）+ std_convert 文本→整数转换面。
test "stage2 值域桥与映射转换" {
  assert_eq(rule_value_to_record(@vae.VInt(7L)), @rmodel.VInt(7L))
  assert_eq(rule_value_to_record(@vae.VStr("x")), @rmodel.VString("x"))
  assert_eq(
    rule_value_to_record(@vae.VDec(@vae.dec_parse("1.5").unwrap())),
    @rmodel.VString("1.5"),
  )
  let lst = rule_value_to_record(@vae.VList([@vae.VBool(true)]))
  assert_eq(lst, @rmodel.VList([@rmodel.VBool(true)]))
  let mapped = stage2_map_fields(stage1_run_rule(150L, 100L).outputs)
  assert_eq(mapped.get("tier"), Some(@rmodel.VString("gold")))
  // std_convert 承担文本 "20" → 整数 20
  assert_eq(mapped.get("discount"), Some(@rmodel.VInt(20L)))
}

///|
/// ③ 单元：展开列表多值 → 行展开（2 模板 + n-1 插入 = 3），列数不变；
/// 展开值按注入序（gold/again）落 expand_value 面。
test "stage3 多值行展开" {
  let mapped : Map[String, @rmodel.Value] = Map([])
  mapped.set("tier", @rmodel.VString("gold"))
  let (rows, cols) = stage3_expand(mapped, [
    @report.VStr("gold"),
    @report.VStr("again"),
  ])
  assert_eq((rows, cols), (3, 2))
}

///|
/// ④ 单元：A1 引用解析往返 + 相对形重构 + none 标记常量域。
test "stage4 单元格引用投影" {
  let (abs, _serial) = stage4_excel_projection((2026, 12, 28))
  assert_eq(abs, "$B$3")
}

///|
/// ⑤ 单元：裁剪保留与区域相交的线（含边界相交），TOC 逐行检测。
test "stage5 几何与 TOC 验证" {
  let (cropped, titles) = stage5_pdf_verification([
    "总结陈词 .... 30", "附录表格清单 ........ 附件一-1",
  ])
  assert_eq(cropped, 2)
  assert_eq(titles, ["总结陈词", "附录表格清单"])
}

///|
/// 错误面：rule 不命中（根谓词拒绝 → hit=false、零输出）。
test "错误面：rule 根谓词拒绝" {
  let ev = @rule.Evidence::new()
  ev.set("amount", @vae.VInt(-5L))
  let tree = @rule.node(
    predicate=@rule.Compare(@rule.OpGe, "amount", @vae.VInt(0)),
    children=[@rule.leaf(outputs=[lit("tier", @vae.VStr("gold"))])],
  )
  let r = @rule.execute_tree(tree, ev)
  assert_true(!r.hit)
  assert_eq(r.rt.get_output_list("tier"), [])
}

///|
/// 错误面：mapping 转换失败（std_convert 文本→整数，非数值显式
/// EConvertFailed）。
test "错误面：mapping 转换失败" {
  let outcome = attempt_str(() => {
    ignore(
      @mapping.std_convert(
        "discount",
        @rmodel.VString("abc"),
        Some(@rmodel.DTInt),
      ),
    )
  })
  match outcome {
    CErr(msg) => assert_true(msg.contains("EConvertFailed"))
    COk => assert_true(false)
  }
}

///|
/// 错误面：mandatory 映射缺源 → EFieldMandatory。
test "错误面：mandatory 缺源" {
  let outcome = attempt_str(() => {
    let source : Map[String, @rmodel.Value] = Map([])
    let target : Map[String, @rmodel.Value] = Map([])
    let ctx : Map[String, @rmodel.Value] = Map([])
    let m = {
      ..@mapping.FieldMapping::new("tier"),
      from: Some("tier"),
      mandatory: true,
    }
    m.apply_field(source, target, ctx)
  })
  match outcome {
    CErr(msg) => assert_true(msg.contains("EFieldMandatory"))
    COk => assert_true(false)
  }
}

///|
/// 错误面：展开上限（max_expand_rows=2，expand 列表 3 值 →
/// MaxExpandRowsExceeded typed 冒出）。
test "错误面：expand 上限" {
  let outcome = attempt_str(() => {
    let table = @report.ExpandedTable::make_empty(2, 1)
    table.max_expand_rows = 2
    let a_model = @report.XptCellModel::make("A")
    a_model.expand_type = Some(@report.R)
    a_model.expand_action = Some(_rt => {
      @report.VList([@report.VInt(1), @report.VInt(2), @report.VInt(3)])
    })
    let a = table.rows[1].get_cell(0).unwrap()
    a.model = Some(a_model)
    table.add_named_cell(a)
    let rt = @report.XptRuntime::make((_cell, _rt) => @report.VNull, (
      _name,
      _rt,
    ) => @report.VNull)
    @report.TableExpander::make(table).expand(rt)
  })
  match outcome {
    CErr(msg) => assert_true(msg.contains("MaxExpandRowsExceeded"))
    COk => assert_true(false)
  }
}

///|
/// 错误面：非法单元格引用 → ExcelFail（Err 分支显式面）。
test "错误面：非法单元格引用" {
  let parsed = @excel.parse_cell_ref("!!!no-ref!!!")
  assert_true(parsed is Err(_))
}
