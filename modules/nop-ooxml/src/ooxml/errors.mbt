// OfficeErrors error face (Closed Adjudication (a)): verbatim ARG_*
// parameter names + verbatim error-code strings; the ErrorCode.define
// registration mechanism = host (projected to a typed OoxmlFail enum with
// code() recovery). Upstream citation (pin
// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD ancestor):
// nop-format/nop-ooxml/nop-ooxml-common/src/main/java/io/nop/ooxml/common/
// OfficeErrors.java (52 lines; codes at L34-51).

///|
/// Upstream ARG_MSG.
pub const ARG_MSG : String = "msg"

///|
/// Upstream ARG_TARGET.
pub const ARG_TARGET : String = "target"

///|
/// Upstream ARG_LABEL.
pub const ARG_LABEL : String = "label"

///|
/// Upstream ARG_NODE.
pub const ARG_NODE : String = "node"

///|
/// Upstream ARG_SOURCE.
pub const ARG_SOURCE : String = "source"

///|
/// Upstream ARG_NAME.
pub const ARG_NAME : String = "name"

///|
/// Upstream ARG_CELL_POS.
pub const ARG_CELL_POS : String = "cellPos"

///|
/// Upstream ARG_ALLOWED_NAMES.
pub const ARG_ALLOWED_NAMES : String = "allowedNames"

///|
/// Upstream ARG_NS.
pub const ARG_NS : String = "ns"

///|
/// Upstream ARG_NS_LIST.
pub const ARG_NS_LIST : String = "nsList"

///|
/// Upstream ARG_LIB_PATH.
pub const ARG_LIB_PATH : String = "libPath"

///|
/// Upstream ARG_PATH.
pub const ARG_PATH : String = "path"

///|
/// Upstream ARG_FILE_EXT.
pub const ARG_FILE_EXT : String = "fileExt"

///|
/// Upstream ERR_OOXML_INVALID_FORMAT (L34).
pub const ERR_OOXML_INVALID_FORMAT : String = "nop.err.ooxml.invalid-format"

///|
/// Upstream ERR_OOXML_LINK_SOURCE_NOT_XML (L36).
pub const ERR_OOXML_LINK_SOURCE_NOT_XML : String = "nop.err.ooxml.link-source-not-xml"

///|
/// Upstream ERR_EXPORT_INVALID_CONFIG_NAME (L39).
pub const ERR_EXPORT_INVALID_CONFIG_NAME : String = "nop.err.excel.export.invalid-config-name"

///|
/// Upstream ERR_OOXML_LIB_NAMESPACE_CONFLICT_WITH_INTERNAL_NAMESPACE (L43).
pub const ERR_OOXML_LIB_NAMESPACE_CONFLICT_WITH_INTERNAL_NAMESPACE : String = "nop.err.ooxml.lib-namespace-conflict-with-internal-namespace"

///|
/// Upstream ERR_OOXML_FILE_PATH_MUST_HAS_EXT (L47).
pub const ERR_OOXML_FILE_PATH_MUST_HAS_EXT : String = "nop.err.ooxml.file-path-no-ext"

///|
/// Upstream ERR_OOXML_INVALID_PART_PATH (L49).
pub const ERR_OOXML_INVALID_PART_PATH : String = "nop.err.ooxml.invalid-part-path"

///|
/// Upstream ERR_OOXML_UNSUPPORTED_CONTENT_TYPE (L51).
pub const ERR_OOXML_UNSUPPORTED_CONTENT_TYPE : String = "nop.err.ooxml.unsupported-content-type"

///|
/// Typed error face projecting the upstream NopException/InvalidFormat-
/// Exception throws of the closed face: the payload carries the offending
/// text for the corresponding ARG (upstream ErrorCode .param() payloads
/// are folded into a single String; message templates stay upstream-side).
#derive(Eq, Debug)
pub enum OoxmlFail {
  /// ERR_OOXML_INVALID_FORMAT — malformed package/XML-free face input
  /// (upstream OfficeErrors.java L34).
  FailInvalidFormat(String)
  /// ERR_OOXML_INVALID_PART_PATH — illegal OPC part path (L49), e.g. the
  /// PackagePartName M1.x validation failures or a relationship part fed
  /// to getRelationshipPartName.
  FailInvalidPartPath(String)
  /// ERR_OOXML_UNSUPPORTED_CONTENT_TYPE — unsupported content type (L51).
  FailUnsupportedContentType(String)
  /// IllegalArgumentException-family face of PackagingURIHelper
  /// (decodeURI invalid escape, null args) projected under
  /// ERR_OOXML_INVALID_FORMAT.
  FailInvalidUri(String)
}

///|
/// Upstream ErrorCode id for a typed failure.
pub fn OoxmlFail::code(self : OoxmlFail) -> String {
  match self {
    FailInvalidFormat(_) => ERR_OOXML_INVALID_FORMAT
    FailInvalidPartPath(_) => ERR_OOXML_INVALID_PART_PATH
    FailUnsupportedContentType(_) => ERR_OOXML_UNSUPPORTED_CONTENT_TYPE
    FailInvalidUri(_) => ERR_OOXML_INVALID_FORMAT
  }
}

///|
/// Constructor face for ERR_OOXML_UNSUPPORTED_CONTENT_TYPE (upstream
/// OfficeErrors.java L51; ARG_PATH payload).
pub fn unsupported_content_type_fail(path : String) -> OoxmlFail {
  FailUnsupportedContentType(path)
}
