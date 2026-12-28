// Excel pure-logic bounded subset — package README (INV + upstream
// citations). See module README for the closed adjudication map and the
// fidelity/degradation table. Zero import (Closed Adjudication (c): the
// module's declared nop-core/nop-record deps are consumed nowhere — WI11
// 「声明未消费」 registration; reviewer grep-proven zero `nop.record` hits
// upstream at pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2).

// INV-E1: cell-ref face mirrors ExcelCellRef.parse (util/ExcelCellRef.java
// L73-108) — SheetName!ABString, quoted sheets with '' un-doubling, $C$2/C2
// forms, CellRange.fromABString single/pair, "none" marker, empty-sheet
// typed failure.
// INV-E2: column letters are bijective base-26 (convertNumToColString L38:
// remainder 0 -> 26, prepend order; convertColStringToIndex L71: leading-$
// only, case-insensitive).
// INV-E3: parse_position_ab_string splits col/row at the first digit and
// mirrors the upstream CellPosition constructor guards (both-negative /
// row >= MAX_ROWS=1048576 / col >= MAX_COLS=65536 -> typed failure); row
// part empty -> whole col (-1); "none" -> NONE.
// INV-E4: position_to_ab_string mirrors CellPosition.toABString L131-155
// ($ markers + rowIndex+1 display); safe_sheet_name mirrors ExcelCellRef
// L40-52 (empty -> "''", word-safe bare, quote-doubling).
// INV-E5: units face is the closed conversion subset (UnitsHelper.java
// L46-48/L68/L70/L97/L107/L117): points_to_emu rint(12700*p), pixel_to_emu
// x9525, emu_to_points /12700.0 — the 299-line file is NOT carried whole.
// INV-E6: font width = registered-font table with DEFAULT fallback 6.5 pt
// (ExcelFontWidth.java L22/L26); ExcelFont/ExcelFontKey closed into a key
// struct projection.
// INV-E7: builtin format id↔format-string closed table verbatim
// (BuiltinFormats.java L64/L68-79/L111/L125), incl. reserved-0x17..0x24
// placeholder rows and the case-insensitive "TEXT" -> "@" alias.
// INV-E8: date-pattern recognition mirrors isADateFormat L448-531
// hand-written (escape stripping, ";@" skip, [h]/[m]/[s] short-circuit,
// [DBNum]/[$-]/[color] prefix removal, first-';' split, date-letter
// requirement, closed charset ptrn3b — digits outside the charset are NOT
// matched, POI bug mirrored) + isInternalDateFormat L538-561 closed switch
// (0x0e-0x16, 0x2d-0x2f).
// INV-E9: serial-date arithmetic mirrors setCalendar L245-263 +
// getJavaCalendar L280-306 + internalGetExcelDate L105-134: 1900 windowing
// dayAdjust (0 for wholeDays<61 else -1; 1904 -> startYear 1904, +1),
// Java-lenient normalization via proleptic-Gregorian day arithmetic,
// value >= 60 -> value++ (the 1900 leap bug), pre-epoch -> BAD_DATE.
// INV-E10: ExcelErrorValue 9-value enum face with exact texts + fromText
// (model/constants/ExcelErrorValue.java); ExcelConstants pure-constant face
// (ExcelConstants.java); ExcelErrors ARG/code face + typed ExcelFail
// carrier (ExcelErrors.java).
