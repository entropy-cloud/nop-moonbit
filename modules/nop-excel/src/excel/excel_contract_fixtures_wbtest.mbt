// WI7 named contract fixture groups (nop-engine-compat WI7, plan
// 2026-12-30-10500). Referenceable by group name for WI8/WI15; every vector
// carries an upstream line anchor (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2)
// and an evidence grade: [V] = verified against the pinned upstream source in
// this worktree's probes, [S] = upstream source citation only, [U] = honest
// unverified/derived note.
//
// Host-boundary fail-loud declaration (group FG-E0): xlsx file byte
// read/write (zip container + XML parts, POI XSSFWorkbook runtime) is a HOST
// capability and is deliberately NOT implemented in this module — there is no
// xlsx reader/writer face to call, so the failure mode is "absent API"
// (fail-loud by absence), never a silent degradation. Closed adjudication
// (b)/(d); channel-gap carrier: owner doc
// docs/moonbit-guide/05-nop-platform/data-formats-and-records.md § WI7.
//
// Fixture roster (authoritative list lives in modules/nop-excel/README.mbt.md
// "Contract fixture roster"):
//   FG-E0 host-boundary declaration      (README + this header; no code face)
//   FG-E1 excel-cellref-roundtrip        A1<->(row,col) roundtrip incl. +1 display
//   FG-E2 excel-date-serialization       serial<->civil both ways incl. 1900 leap bug
//   FG-E3 excel-error-value              8-value closed set roundtrip
//   FG-E4 excel-units                    EMU/pt/px conversion vectors
//   FG-E5 excel-builtin-formats          id<->format-string closed table spots

///|
/// FG-E1 excel-cellref-roundtrip — upstream util/ExcelCellRef.java L14/L73 +
/// nop-core CellReferenceHelper.java L38/L71/L92 + CellPosition.java L44-53/
/// L131-155. Roundtrip law: parse(format(x)) == x. Display semantics: AB
/// strings are 1-based (rowIndex+1) while the stored index is 0-based. [V]
test "FG-E1 excel-cellref-roundtrip" {
  // bijective base-26 over the boundary lattice [V: CellReferenceHelper.java
  // L38/L71]
  for c in [0, 1, 25, 26, 51, 52, 701, 702, 16383] {
    assert_eq(col_letters_to_index(index_to_col_letters(c)), c)
  }
  // AB-string roundtrip incl. absolute markers [V: CellPosition.java L131-155]
  for
    pos in [{ row_index: 0, col_index: 0, }, { row_index: 10, col_index: 701, }] {
    let ab = position_to_ab_string(pos.row_index, pos.col_index, false, false)
    assert_eq(parse_position_ab_string(ab), Ok(pos))
  }
  // A1 +1 display semantics: internal row_index=0 renders as "A1"; parse
  // maps the 1-based text back to 0 [V: CellPosition.java toABString
  // rowIndex+1 / parsePositionABString parse-1]
  assert_eq(position_to_ab_string(0, 0, false, false), "A1")
  assert_eq(parse_position_ab_string("A1"), Ok({ row_index: 0, col_index: 0, }))
  assert_eq(parse_position_ab_string("C2"), Ok({ row_index: 1, col_index: 2, }))
  // cell-ref face with sheet: to_ref_string is the canonical format [V:
  // ExcelCellRef.java L73]
  let r = match parse_cell_ref("Sheet1!$C$2:$D$5") {
    Ok(v) => v
    Err(_) => abort("unreachable")
  }
  assert_eq(r.cell_range.to_ab_string_rel(), "C2:D5")
  assert_eq(r.to_ref_string(), "Sheet1!C2:D5")
  // typed fail-loud reject face (no silent fallback) [S: ExcelCellRef.parse
  // null return -> typed Result projection]
  assert_eq(parse_position_ab_string(""), Err(FailInvalidCellRef("")))
}

///|
/// FG-E2 excel-date-serialization — upstream format/ExcelDateHelper.java
/// L105-134 (internalGetExcelDate) + L245-263 (setCalendar dayAdjust) +
/// L251-253 comment (fictitious 1900-02-29 -> lenient 1900-03-01) + L448-531
/// (date_ptrn3b charset regex, no digits). Both-way vectors. [V]
test "FG-E2 excel-date-serialization" {
  // serial -> civil: the 1900 leap-bug lenient normalization row 60 ->
  // 1900-03-01 [V: L245-263 + comment L251-253]
  assert_eq(serial_whole_days_to_ymd(60, false), (1900, 3, 1))
  assert_eq(serial_whole_days_to_ymd(59, false), (1900, 2, 28))
  assert_eq(serial_whole_days_to_ymd(61, false), (1900, 3, 1))
  assert_eq(serial_whole_days_to_ymd(1, false), (1900, 1, 1))
  // civil -> serial: value >= 60 -> value++ (the mirror-side bug compat) [V:
  // L105-134]
  assert_eq(excel_serial_from_ymd(1900, 2, 28, 0.0, false), 59.0)
  assert_eq(excel_serial_from_ymd(1900, 3, 1, 0.0, false), 61.0)
  // roundtrip law over the non-ambiguous zone (serial 61+)
  for (s, y, m, d) in [(61, 1900, 3, 1), (62, 1900, 3, 2), (44927, 2023, 1, 1)] {
    assert_eq(serial_whole_days_to_ymd(s, false), (y, m, d))
    assert_eq(excel_serial_from_ymd(y, m, d, 0.0, false), s.to_double())
  }
  // 1904 windowing vector [V: L245-263 dayAdjust=+1 / value--]
  assert_eq(serial_whole_days_to_ymd(1, true), (1904, 1, 2))
  assert_eq(excel_serial_from_ymd(1904, 1, 1, 0.0, true), 0.0)
  // date-pattern charset is a CLOSED set: literal digits are outside
  // date_ptrn3b (POI bug mirrored) [V: L448-531]
  assert_true(is_a_date_format_str("yyyy年m月d日"))
  assert_false(is_a_date_format_str("2017年2月7日"))
  // internal date-format closed switch (0x0e-0x16 + 0x2d/0x2e/0x2f) [V:
  // L538-561]
  assert_true(is_internal_date_format(14))
  assert_false(is_internal_date_format(0))
  // invalid serial -> typed absence (upstream null) [V: is_valid_excel_date]
  assert_eq(excel_serial_to_datetime(-1.0, false), None)
}

///|
/// FG-E3 excel-error-value — upstream model/constants/ExcelErrorValue.java
/// L14-63/L75-82/L91-98: 8-value closed set, get_text/from_text roundtrip.
/// [V]
test "FG-E3 excel-error-value" {
  let values = [EvNull, EvRef, EvDiv0, EvNum, EvNa, EvName, EvValue, EvError]
  assert_eq(values.length(), 8)
  for v in values {
    assert_eq(excel_error_value_from_text(v.get_text()), Some(v))
  }
  assert_eq(EvDiv0.get_text(), "#DIV/0!")
  assert_eq(EvNa.get_text(), "#N/A")
  // unknown text -> typed absence (upstream fromText null) [V: L91-98]
  assert_eq(excel_error_value_from_text("#FOO!"), None)
}

///|
/// FG-E4 excel-units — upstream util/UnitsHelper.java L46-48/L68/L97/L107/
/// L117 (subset face). [V]
test "FG-E4 excel-units" {
  assert_eq(points_to_emu(1.0), 12700)
  assert_eq(points_to_emu(0.5), 6350)
  assert_eq(pixel_to_emu(100), 952500)
  assert_eq(emu_to_points(12700), 1.0)
  assert_eq(emu_to_points(6350), 0.5)
  assert_eq(EMU_PER_PIXEL, 9525)
  assert_eq(EMU_PER_POINT, 12700)
  assert_eq(EMU_PER_CENTIMETER, 360000)
  assert_eq(DEFAULT_CHARACTER_WIDTH_IN_PT, 6.5)
}

///|
/// FG-E5 excel-builtin-formats — upstream format/BuiltinFormats.java L64/
/// L68-79/L111/L125: closed table, id<->string face, first user-defined
/// index 164. [V]
test "FG-E5 excel-builtin-formats" {
  assert_eq(get_builtin_format(0), Some("General"))
  assert_eq(get_builtin_format(14), Some("m/d/yy"))
  assert_eq(get_builtin_format(49), Some("@"))
  assert_eq(get_builtin_format(164), None)
  assert_eq(get_builtin_format_index("General"), 0)
  assert_eq(get_builtin_format_index("0.00"), 2)
  assert_eq(FIRST_USER_DEFINED_FORMAT_INDEX, 164)
  assert_eq(builtin_formats_all().length(), 50)
}
