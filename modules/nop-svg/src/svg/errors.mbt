// SVGErrors error-code face (upstream SVGErrors.java L14; pin 5b0e96ca).
// ErrorCode.define mechanism = host — projected as an enum face with the
// upstream code strings verbatim + typed payload (nop-excel precedent:
// ARG_LINE/ARG_COL/ARG_CUR/ARG_EXPECTED folded into variant fields).

///|
/// ARG_LINE = "line" / ARG_COL = "col" / ARG_CUR = "cur" /
/// ARG_EXPECTED = "expected" / ARG_TYPE = "type" (SVGErrors.java L16-L34).
/// Char payloads carry charcode Ints (UTF-16 unit, -1 = EOF), as scanned.
#derive(Eq, Debug)
pub(all) suberror SvgError {
  /// nop.err.svg.parse-fail — 解析SVG文本失败 (low-level IO wrapper upstream;
  /// in-memory parsing cannot raise IO, kept for code-face completeness).
  EParseFail
  /// nop.err.svg.parse-path-not-end — SVG的路径表达式没有正常结束
  /// (ERR_SVG_PARSE_PATH_NOT_END, trailing garbage after a path).
  EPathNotEnd(line~ : Int32, col~ : Int32)
  /// nop.err.svg.parse-transform-not-end — SVG的矩阵变换表达式没有正常结束
  /// (ERR_SVG_PARSE_TRANSFORM_NOT_END + ARG_CUR).
  ETransformNotEnd(line~ : Int32, col~ : Int32, cur~ : Int32)
  /// nop.err.svg.unexpected-char — 解析SVG文本失败，不是期待的字符
  /// (ERR_SVG_PARSE_UNEXPECTED_CHAR; reportUnexpectedCharacterError carries
  /// ARG_CUR, reportCharacterExpectedError adds ARG_EXPECTED).
  EUnexpectedChar(line~ : Int32, col~ : Int32, cur~ : Int32)
  EExpectedChar(line~ : Int32, col~ : Int32, expected~ : Int32, cur~ : Int32)
  /// nop.err.svg.matrix-invert-fail — 转换矩阵求逆失败
  /// (ERR_SVG_MATRIX_INVERT_FAIL; NopException carrier = host).
  EMatrixInvertFail
  /// nop.err.svg.unrecognised-segment-type — 无法识别的路径段类型:{type}
  /// (ERR_SVG_UNRECOGNISED_SEGMENT_TYPE + ARG_TYPE).
  EUnrecognisedSegmentType(seg~ : Int32)
  /// nop.err.svg.clone-not-supported — SVGPath不支持clone (clone mechanism =
  /// host; code-face completeness only).
  ECloneNotSupported
}

///|
/// Upstream error code string (SVGErrors.java define() first argument).
pub fn SvgError::code(self : SvgError) -> String {
  match self {
    EParseFail => "nop.err.svg.parse-fail"
    EPathNotEnd(..) => "nop.err.svg.parse-path-not-end"
    ETransformNotEnd(..) => "nop.err.svg.parse-transform-not-end"
    EUnexpectedChar(..) => "nop.err.svg.unexpected-char"
    EExpectedChar(..) => "nop.err.svg.unexpected-char"
    EMatrixInvertFail => "nop.err.svg.matrix-invert-fail"
    EUnrecognisedSegmentType(..) => "nop.err.svg.unrecognised-segment-type"
    ECloneNotSupported => "nop.err.svg.clone-not-supported"
  }
}

///|
/// Upstream message text (define() second argument), current-tense mirror.
pub fn SvgError::message(self : SvgError) -> String {
  match self {
    EParseFail => "解析SVG文本失败"
    EPathNotEnd(..) => "SVG的路径表达式没有正常结束"
    ETransformNotEnd(..) => "SVG的矩阵变换表达式没有正常结束"
    EUnexpectedChar(..) => "解析SVG文本失败，不是期待的字符"
    EExpectedChar(..) => "解析SVG文本失败，不是期待的字符"
    EMatrixInvertFail => "转换矩阵求逆失败"
    EUnrecognisedSegmentType(..) => "无法识别的路径段类型"
    ECloneNotSupported => "SVGPath不支持clone"
  }
}
