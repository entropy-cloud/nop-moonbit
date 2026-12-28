// OfficeXmlRelation struct + OfficeConstants prefixes (Closed Adjudication
// (a)). Upstream citations (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2,
// HEAD ancestor): nop-format/nop-ooxml/nop-ooxml-common/src/main/java/io/
// nop/ooxml/common/constants/OfficeXmlRelation.java (34 lines, L13-27
// type/rel/defaultName struct — the common pure shape of the docx/xlsx/
// pptx relation registries) and OfficeConstants.java (42 lines,
// relationship subtypes/prefixes L11-28 + XPL variable names L33-42).

///|
/// Upstream OfficeXmlRelation: immutable (type, rel, defaultName) triple.
/// `rel_type` carries the upstream `type` field (renamed: `type` is a
/// MoonBit keyword; semantics unchanged).
#derive(Eq, Debug)
pub struct OfficeXmlRelation {
  rel_type : String
  rel : String
  default_name : String
}

///|
/// Upstream OfficeXmlRelation constructor projection.
pub fn OfficeXmlRelation::make(
  rel_type : String,
  rel : String,
  default_name : String,
) -> OfficeXmlRelation {
  { rel_type, rel, default_name, }
}

///|
/// Upstream getType().
pub fn OfficeXmlRelation::get_type(self : OfficeXmlRelation) -> String {
  self.rel_type
}

///|
/// Upstream getRelation().
pub fn OfficeXmlRelation::get_relation(self : OfficeXmlRelation) -> String {
  self.rel
}

///|
/// Upstream getDefaultName().
pub fn OfficeXmlRelation::get_default_name(self : OfficeXmlRelation) -> String {
  self.default_name
}

///|
/// Upstream OfficeConstants.NS_LINK (L11).
pub const NS_LINK : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink"

///|
/// Upstream OfficeConstants.NS_IMAGE (L13).
pub const NS_IMAGE : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/image"

///|
/// Upstream OfficeConstants.NS_CHART (L15).
pub const NS_CHART : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/chart"

///|
/// Upstream OfficeConstants.NS_STYLES (L17).
pub const NS_STYLES : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles"

///|
/// Upstream OfficeConstants.NS_FONT_TABLE (L19).
pub const NS_FONT_TABLE : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/fontTable"

///|
/// Upstream OfficeConstants.NS_HEADER (L21).
pub const NS_HEADER : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/header"

///|
/// Upstream OfficeConstants.NS_FOOTER (L23).
pub const NS_FOOTER : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer"

///|
/// Upstream OfficeConstants.NS_RELATIONSHIPS (L25).
pub const NS_RELATIONSHIPS : String = "http://schemas.openxmlformats.org/package/2006/relationships"

///|
/// Upstream OfficeConstants.EXPR_PREFIX (L27).
pub const EXPR_PREFIX : String = "expr:"

///|
/// Upstream OfficeConstants.NS_EXT_PREFIX (L28).
pub const NS_EXT_PREFIX : String = "ext:"

///|
/// Upstream OfficeConstants.VAR_OFC_PKG (L33 — "对应于officePackage对象").
pub const VAR_OFC_PKG : String = "ofcPkg"

///|
/// Upstream OfficeConstants.VAR_FILE_PASSWORD.
pub const VAR_FILE_PASSWORD : String = "filePassword"

///|
/// Upstream OfficeConstants.VAR_ZIP_ENTRY_TIME.
pub const VAR_ZIP_ENTRY_TIME : String = "zipEntryTime"

///|
/// Upstream OfficeConstants.VAR_XPL_GEN_CONFIG.
pub const VAR_XPL_GEN_CONFIG : String = "xplGenConfig"

///|
/// Upstream OfficeConstants.VAR_HEADERS.
pub const VAR_HEADERS : String = "headers"
