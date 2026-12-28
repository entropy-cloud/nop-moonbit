// PdfErrors error-code face (Closed Adjudication (a), 错误面). Upstream
// citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2): core/PdfErrors.java
// (L10 ErrorCode.define, io.nop.api.core 口径) — ErrorCode.define mechanism =
// host (nop-core error registry), projected to code-string constants + a
// typed PdfFail enum carrier (nop-excel ExcelFail precedent).

///|
/// Upstream PdfErrors.ARG_PAGE.
pub const ARG_PAGE : String = "page"

///|
/// Upstream PdfErrors.ARG_PAGE_COUNT.
pub const ARG_PAGE_COUNT : String = "pageCount"

///|
/// Upstream PdfErrors.ARG_MAX_PAGES.
pub const ARG_MAX_PAGES : String = "maxPages"

///|
/// Upstream PdfErrors.ARG_TEXT_SAMPLE.
pub const ARG_TEXT_SAMPLE : String = "textSample"

///|
/// Upstream PdfErrors.ARG_FAILED_CHAR.
pub const ARG_FAILED_CHAR : String = "failedChar"

///|
/// Upstream PdfErrors.ARG_FFFD_COUNT.
pub const ARG_FFFD_COUNT : String = "fffdCount"

///|
/// Upstream PdfErrors.java L18 ERR_PDF_PAGE_OUT_OF_RANGE define(...) first arg.
pub const ERR_PDF_PAGE_OUT_OF_RANGE : String = "nop.err.pdf.page-out-of-range"

///|
/// Upstream PdfErrors.java L22 ERR_PDF_CJK_REQUIRES_FONT.
pub const ERR_PDF_CJK_REQUIRES_FONT : String = "nop.err.pdf.cjk-requires-font"

///|
/// Upstream PdfErrors.java L26 ERR_PDF_TEXT_NOT_ENCODABLE.
pub const ERR_PDF_TEXT_NOT_ENCODABLE : String = "nop.err.pdf.text-not-encodable"

///|
/// Upstream PdfErrors.java L30 ERR_PDF_IMAGE_INVALID.
pub const ERR_PDF_IMAGE_INVALID : String = "nop.err.pdf.image-invalid"

///|
/// Upstream PdfErrors.java L33 ERR_PDF_SCANNED_PAGE.
pub const ERR_PDF_SCANNED_PAGE : String = "nop.err.pdf.scanned-page"

///|
/// Upstream PdfErrors.java L37 ERR_PDF_GARBLED_TEXT.
pub const ERR_PDF_GARBLED_TEXT : String = "nop.err.pdf.garbled-text"

///|
/// Upstream PdfErrors.java L41 ERR_PDF_PAGE_EXTRACT_IO.
pub const ERR_PDF_PAGE_EXTRACT_IO : String = "nop.err.pdf.page-extract-io"

///|
/// Upstream PdfErrors.java L46 ERR_PDF_PAGE_COUNT_EXCEEDED.
pub const ERR_PDF_PAGE_COUNT_EXCEEDED : String = "nop.err.pdf.page-count-exceeded"

///|
/// Typed error face: PdfErrors.java 8-code table carried as enum variants
/// (payload = the code's ARG_* parameters).
#derive(Eq, Debug)
pub enum PdfFail {
  FailPageOutOfRange(Int32, Int32)
  FailCjkRequiresFont(String, String)
  FailTextNotEncodable(String, String)
  FailImageInvalid
  FailScannedPage(Int32)
  FailGarbledText(Int32, Int32)
  FailPageExtractIo(Int32, String)
  FailPageCountExceeded(Int32, Int32)
}

///|
/// Face exemplars (keeps every upstream code constructible in the portable
/// face; ErrorCode.define mechanism itself = host).
pub fn PdfFail::all_face_examples() -> Array[PdfFail] {
  [
    FailPageOutOfRange(99, 10),
    FailCjkRequiresFont("中", "样"),
    FailTextNotEncodable("é", "sam"),
    FailImageInvalid,
    FailScannedPage(3),
    FailGarbledText(3, 42),
    FailPageExtractIo(3, "io"),
    FailPageCountExceeded(20, 10),
  ]
}

///|
/// Upstream ErrorCode id for a typed failure.
pub fn PdfFail::code(self : PdfFail) -> String {
  match self {
    FailPageOutOfRange(_, _) => ERR_PDF_PAGE_OUT_OF_RANGE
    FailCjkRequiresFont(_, _) => ERR_PDF_CJK_REQUIRES_FONT
    FailTextNotEncodable(_, _) => ERR_PDF_TEXT_NOT_ENCODABLE
    FailImageInvalid => ERR_PDF_IMAGE_INVALID
    FailScannedPage(_) => ERR_PDF_SCANNED_PAGE
    FailGarbledText(_, _) => ERR_PDF_GARBLED_TEXT
    FailPageExtractIo(_, _) => ERR_PDF_PAGE_EXTRACT_IO
    FailPageCountExceeded(_, _) => ERR_PDF_PAGE_COUNT_EXCEEDED
  }
}
