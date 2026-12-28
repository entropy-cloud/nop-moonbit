// Closed-face vector tests (Phase 1 Proof): cell-ref parse/format roundtrip
// + boundaries, column bijectivity, units, builtin-format spot vectors,
// serial-date arithmetic (epoch + 1900 leap bug), date-pattern recognition,
// error-value face, error paths.

///|
test "cellref: col bijectivity A1/AA1/XFD1 boundaries" {
  assert_eq(index_to_col_letters(0), "A")
  assert_eq(index_to_col_letters(25), "Z")
  assert_eq(index_to_col_letters(26), "AA")
  assert_eq(index_to_col_letters(51), "AZ")
  assert_eq(index_to_col_letters(52), "BA")
  assert_eq(index_to_col_letters(701), "ZZ")
  assert_eq(index_to_col_letters(702), "AAA")
  assert_eq(index_to_col_letters(16383), "XFD")
  // bijectivity over the upstream-supported domain head + around boundaries
  for c in [0, 1, 25, 26, 27, 701, 702, 728, 16383] {
    assert_eq(col_letters_to_index(index_to_col_letters(c)), c)
  }
  assert_eq(col_letters_to_index("A"), 0)
  assert_eq(col_letters_to_index("$A"), 0)
  assert_eq(col_letters_to_index("XFD"), 16383)
  assert_eq(col_letters_to_index(""), -1)
}

///|
test "cellref: parse_position_ab_string C2/$C$2/none" {
  assert_eq(parse_position_ab_string("C2"), Ok({ row_index: 1, col_index: 2, }))
  assert_eq(
    parse_position_ab_string("$C$2"),
    Ok({ row_index: 1, col_index: 2, }),
  )
  assert_eq(
    parse_position_ab_string("$C2"),
    Ok({ row_index: 1, col_index: 2, }),
  )
  assert_eq(parse_position_ab_string("C"), Ok({ row_index: -1, col_index: 2, }))
  assert_eq(
    parse_position_ab_string("12"),
    Ok({ row_index: 11, col_index: -1, }),
  )
  assert_eq(parse_position_ab_string("none"), Ok(CellPosition::none()))
  assert_eq(parse_position_ab_string(""), Err(FailInvalidCellRef("")))
  assert_eq(parse_position_ab_string("AB$x1"), Err(FailBadColRef("AB$x1")))
  assert_eq(
    parse_position_ab_string("Ax"),
    // upstream parsePositionABString uppercases the col part without
    // validating (isABString is the strict face) — mirror the lax behavior
    Ok({ row_index: -1, col_index: 49, }),
  )
}

///|
test "cellref: position/range format mirrors upstream toABString" {
  assert_eq(position_to_ab_string(1, 2, false, false), "C2")
  assert_eq(position_to_ab_string(1, 2, true, true), "$C$2")
  assert_eq(position_to_ab_string(-1, -1, false, false), "none")
  assert_eq(position_to_rc_string(1, 2), "R2C3")
  assert_eq(position_to_rc_string(-1, -1), "R-1C-1")
  let r = match CellRange::from_ab_string("A1:B2") {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(r.first_row_index, 0)
  assert_eq(r.first_col_index, 0)
  assert_eq(r.last_col_index, 1)
  assert_eq(r.to_ab_string_rel(), "A1:B2")
  let single = match CellRange::from_ab_string("C2") {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(single.to_ab_string_rel(), "C2")
  assert_eq(single.change_size(3, 2).to_ab_string_rel(), "C2:D4")
  assert_eq(CellRange::from_ab_string(""), Err(FailInvalidCellRef("")))
}

///|
test "cellref: ExcelCellRef.parse sheet!range + quoted sheets" {
  let r1 = match parse_cell_ref("Sheet1!$C$2:$D$5") {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(r1.sheet_name, Some("Sheet1"))
  assert_eq(r1.cell_range.to_ab_string_rel(), "C2:D5")
  assert_eq(r1.to_ref_string(), "Sheet1!C2:D5")
  let r2 = match parse_cell_ref("'My Sheet'!A1") {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(r2.sheet_name, Some("My Sheet"))
  let r3 = match parse_cell_ref("C2") {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(r3.sheet_name, None)
  assert_eq(r3.cell_range.to_ab_string_rel(), "C2")
  // escaped quote roundtrip: O''Brien -> O'Brien
  let r4 = match parse_cell_ref("'O''Brien'!A1") {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(r4.sheet_name, Some("O'Brien"))
  assert_eq(r4.to_ref_string(), "'O''Brien'!A1")
  // error paths: empty, none marker, empty sheet, bad range
  assert_eq(parse_cell_ref(""), Err(FailInvalidCellRef("")))
  assert_eq(parse_cell_ref("none"), Err(FailInvalidCellRef("none")))
  assert_eq(parse_cell_ref("!A1"), Err(FailInvalidCellRef("A1")))
  assert_eq(parse_cell_ref("Sheet1!ZZZZ1"), Err(FailInvalidCellRef("ZZZZ1")))
  // safe sheet name projection
  assert_eq(safe_sheet_name(""), "''")
  assert_eq(safe_sheet_name("Sheet1"), "Sheet1")
  assert_eq(safe_sheet_name("My Sheet"), "'My Sheet'")
}

///|
test "units: EMU/point/pixel conversion vectors" {
  assert_eq(points_to_emu(1.0), 12700)
  assert_eq(points_to_emu(0.5), 6350)
  // rint half-to-even: 12700*0.0005=6.35 no; use values exercising halves:
  // 12700*1.00005 -> 127001.27 no half. Direct halves: points_to_emu over
  // x.5 EMU unreachable via points (12700*points integral halves occur at
  // points=n/2540); 2540/2540*12700/2 = 6350.0+... keep rint projection
  // vector: rint(0.5)=0, rint(1.5)=2
  assert_eq(points_to_emu(0.5 / 12700.0 * 2.0), 1)
  assert_eq(pixel_to_emu(1), 9525)
  assert_eq(pixel_to_emu(100), 952500)
  assert_eq(emu_to_points(12700), 1.0)
  assert_eq(emu_to_points(0), 0.0)
  assert_eq(emu_to_points(6350), 0.5)
  assert_eq(DEFAULT_CHARACTER_WIDTH_IN_PT, 6.5)
  assert_eq(EMU_PER_POINT, 12700)
}

///|
test "fontwidth: registered width + default 6.5 fallback" {
  let t = default_font_width_table()
  assert_eq(t.get_width("Calibri", 11.0, "western"), 6.5)
  t.register("SimSun", 48.0, "song", 32.0)
  assert_eq(t.get_width("SimSun", 48.0, "song"), 32.0)
  assert_eq(t.get_width("SimSun", 12.0, "song"), 6.5)
  t.register("SimSun", 48.0, "song", 40.0)
  assert_eq(t.get_width("SimSun", 48.0, "song"), 40.0)
}

///|
test "builtin formats: id->string and string->id spot vectors" {
  assert_eq(get_builtin_format(0), Some("General"))
  assert_eq(get_builtin_format(1), Some("0"))
  assert_eq(get_builtin_format(9), Some("0%"))
  assert_eq(get_builtin_format(14), Some("m/d/yy"))
  assert_eq(get_builtin_format(49), Some("@"))
  assert_eq(get_builtin_format(164), None)
  assert_eq(get_builtin_format(-1), None)
  assert_eq(FIRST_USER_DEFINED_FORMAT_INDEX, 164)
  assert_eq(get_builtin_format_index("General"), 0)
  assert_eq(get_builtin_format_index("0.00"), 2)
  assert_eq(get_builtin_format_index("@"), 49)
  assert_eq(get_builtin_format_index("TEXT"), 49)
  assert_eq(get_builtin_format_index("text"), 49)
  assert_eq(get_builtin_format_index("yyyy-mm"), -1)
  assert_eq(builtin_formats_all().length(), 50)
}

///|
test "date: isInternalDateFormat closed switch" {
  assert_true(is_internal_date_format(0x0e))
  assert_true(is_internal_date_format(0x16))
  assert_true(is_internal_date_format(0x2d))
  assert_true(is_internal_date_format(0x2f))
  assert_false(is_internal_date_format(0x0d))
  assert_false(is_internal_date_format(0x31))
}

///|
test "date: isADateFormat pattern vectors" {
  assert_true(is_a_date_format_str("m/d/yy"))
  assert_true(is_a_date_format_str("yyyy-mm-dd"))
  assert_true(is_a_date_format_str("yyyy年m月d日"))
  // literal digits are outside the upstream date_ptrn3b charset (POI bug
  // mirrored): "2017年2月7日" does NOT match upstream
  assert_false(is_a_date_format_str("2017年2月7日"))
  assert_true(is_a_date_format_str("[h]:mm:ss"))
  assert_true(is_a_date_format_str("[DBNum1]m\"月\"d\"日\""))
  assert_true(is_a_date_format_str("[$-409]mmmm d;@"))
  assert_true(is_a_date_format_str("[Black]hh:mm"))
  assert_true(is_a_date_format_str("mm:ss AM/PM"))
  assert_false(is_a_date_format_str("General"))
  assert_false(is_a_date_format_str("0.00"))
  assert_false(is_a_date_format_str("#,##0"))
  assert_false(is_a_date_format_str("\\g"))
  assert_false(is_a_date_format_str(""))
}

///|
test "date: serial arithmetic epoch + 1900 leap bug" {
  // serial 1 -> 1900-01-01 (setCalendar dayAdjust=0 face)
  assert_eq(serial_whole_days_to_ymd(1, false), (1900, 1, 1))
  assert_eq(serial_whole_days_to_ymd(59, false), (1900, 2, 28))
  // serial 60: Excel's fictitious 1900-02-29 -> upstream normalizes to
  // 1900-03-01 (comment L251-253 face)
  assert_eq(serial_whole_days_to_ymd(60, false), (1900, 3, 1))
  // serial 61 -> 1900-03-01 (dayAdjust=-1)
  assert_eq(serial_whole_days_to_ymd(61, false), (1900, 3, 1))
  assert_eq(serial_whole_days_to_ymd(62, false), (1900, 3, 2))
  // forward: epoch day
  assert_eq(excel_serial_from_ymd(1900, 1, 1, 0.0, false), 1.0)
  assert_eq(excel_serial_from_ymd(1900, 2, 28, 0.0, false), 59.0)
  assert_eq(excel_serial_from_ymd(1900, 3, 1, 0.0, false), 61.0)
  // 1904 windowing: dayAdjust=+1, value--
  assert_eq(serial_whole_days_to_ymd(1, true), (1904, 1, 2))
  assert_eq(excel_serial_from_ymd(1904, 1, 1, 0.0, true), 0.0)
  // pre-epoch -> BAD_DATE
  assert_eq(excel_serial_from_ymd(1899, 12, 31, 0.0, false), -1.0)
  // fraction-of-day ride-along (internalGetExcelDate L116-119)
  assert_eq(excel_serial_from_ymd(1900, 1, 1, 0.5, false), 1.5)
  // millisecond split (getJavaCalendar L346-348 +0.5 truncation)
  let dt = match excel_serial_to_datetime(59.5, false) {
    Some(v) => v
    None => abort("unreachable")
  }
  assert_eq(dt.0, 1900)
  assert_eq(dt.1, 2)
  assert_eq(dt.2, 28)
  assert_eq(dt.3, 43200000)
  assert_eq(excel_serial_to_datetime(-1.0, false), None)
  assert_eq(is_valid_excel_date(0.0), true)
  assert_eq(is_valid_excel_date(-1.0), false)
}

///|
test "error value: texts + fromText map" {
  assert_eq(EvDiv0.get_text(), "#DIV/0!")
  assert_eq(EvNull.get_text(), "#NULL!")
  assert_eq(EvRef.get_text(), "#REF!")
  assert_eq(EvNum.get_text(), "#NUM!")
  assert_eq(EvNa.get_text(), "#N/A")
  assert_eq(EvName.get_text(), "#NAME?")
  assert_eq(EvValue.get_text(), "#VALUE!")
  assert_eq(EvError.get_text(), "#ERROR!")
  assert_eq(excel_error_value_from_text("#DIV/0!"), Some(EvDiv0))
  assert_eq(excel_error_value_from_text("#N/A"), Some(EvNa))
  assert_eq(excel_error_value_from_text("n/a"), None)
}

///|
test "errors face: code strings + typed failure carrier" {
  assert_eq(ARG_CELL_REF, "cellRef")
  assert_eq(ERR_EXCEL_INVALID_CELL_REF, "nop.err.excel.invalid-cell-ref")
  assert_eq(ERR_EXCEL_UNKNOWN_SHEET, "nop.err.excel.unknown-sheet")
  let f : ExcelFail = FailInvalidCellRef("A1B2")
  assert_eq(f.code(), ERR_EXCEL_INVALID_CELL_REF)
  assert_eq(
    (FailBadColRef("AB$1") : ExcelFail).code(),
    ERR_EXCEL_INVALID_CELL_REF,
  )
}
