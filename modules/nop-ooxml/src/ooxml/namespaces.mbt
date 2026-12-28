// PackageNamespaces OPC namespace URI closed table (Closed Adjudication
// (a)). Upstream citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2,
// HEAD ancestor): nop-format/nop-ooxml/nop-ooxml-common/src/main/java/io/
// nop/ooxml/common/constants/PackageNamespaces.java (51 lines, L30-50).

///|
/// Upstream CONTENT_TYPES (L30).
pub const NS_CONTENT_TYPES : String = "http://schemas.openxmlformats.org/package/2006/content-types"

///|
/// Upstream CORE_PROPERTIES (L35).
pub const NS_CORE_PROPERTIES : String = "http://schemas.openxmlformats.org/package/2006/metadata/core-properties"

///|
/// Upstream DIGITAL_SIGNATURE (L40).
pub const NS_DIGITAL_SIGNATURE : String = "http://schemas.openxmlformats.org/package/2006/digital-signature"

///|
/// Upstream RELATIONSHIPS (L45; prefixed PKG_NS_ to stay distinct from OfficeConstants.NS_RELATIONSHIPS).
pub const PKG_NS_RELATIONSHIPS : String = "http://schemas.openxmlformats.org/package/2006/relationships"

///|
/// Upstream MARKUP_COMPATIBILITY (L50).
pub const NS_MARKUP_COMPATIBILITY : String = "http://schemas.openxmlformats.org/markup-compatibility/2006"

///|
/// Upstream TargetMode enum (constants/TargetMode.java L11):
/// External/Internal relationship target modes.
#derive(Eq, Debug)
pub enum TargetMode {
  External
  Internal
}

///|
/// Text -> TargetMode face (closed two-value table; other texts -> None).
pub fn parse_target_mode(text : String) -> TargetMode? {
  if text == "External" {
    Some(External)
  } else if text == "Internal" {
    Some(Internal)
  } else {
    None
  }
}
