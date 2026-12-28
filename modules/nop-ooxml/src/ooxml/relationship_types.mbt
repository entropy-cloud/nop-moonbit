// PackageRelationshipTypes URI closed table, verbatim (Closed Adjudication
// (a)). Upstream citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2,
// HEAD ancestor; git merge-base --is-ancestor verified):
// nop-format/nop-ooxml/nop-ooxml-common/src/main/java/io/nop/ooxml/common/
// constants/PackageRelationshipTypes.java (132 lines, interface String
// constants). Zero behavior — the table IS the face.

///|
/// Upstream CORE_PROPERTIES (L36).
pub const CORE_PROPERTIES : String = "http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties"

///|
/// Upstream CORE_PROPERTIES_ECMA376 (L43; the case of 'officedocument'
/// matches the ECMA 376 pdf).
pub const CORE_PROPERTIES_ECMA376 : String = "http://schemas.openxmlformats.org/officedocument/2006/relationships/metadata/core-properties"

///|
/// Upstream CORE_PROPERTIES_ECMA376_NS (L48).
pub const CORE_PROPERTIES_ECMA376_NS : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"

///|
/// Upstream DIGITAL_SIGNATURE (L50).
pub const DIGITAL_SIGNATURE : String = "http://schemas.openxmlformats.org/package/2006/relationships/digital-signature/signature"

///|
/// Upstream DIGITAL_SIGNATURE_CERTIFICATE (L56).
pub const DIGITAL_SIGNATURE_CERTIFICATE : String = "http://schemas.openxmlformats.org/package/2006/relationships/digital-signature/certificate"

///|
/// Upstream DIGITAL_SIGNATURE_ORIGIN (L62).
pub const DIGITAL_SIGNATURE_ORIGIN : String = "http://schemas.openxmlformats.org/package/2006/relationships/digital-signature/origin"

///|
/// Upstream THUMBNAIL (L68).
pub const THUMBNAIL : String = "http://schemas.openxmlformats.org/package/2006/relationships/metadata/thumbnail"

///|
/// Upstream EXTENDED_PROPERTIES (L74).
pub const EXTENDED_PROPERTIES : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties"

///|
/// Upstream STRICT_EXTENDED_PROPERTIES (L80).
pub const STRICT_EXTENDED_PROPERTIES : String = "http://purl.oclc.org/ooxml/officeDocument/relationships/extendedProperties"

///|
/// Upstream CUSTOM_PROPERTIES (L86).
pub const CUSTOM_PROPERTIES : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/custom-properties"

///|
/// Upstream CORE_DOCUMENT (L92).
pub const CORE_DOCUMENT : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument"

///|
/// Upstream STRICT_CORE_DOCUMENT (L98).
pub const STRICT_CORE_DOCUMENT : String = "http://purl.oclc.org/ooxml/officeDocument/relationships/officeDocument"

///|
/// Upstream CUSTOM_XML (L104).
pub const CUSTOM_XML : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/customXml"

///|
/// Upstream IMAGE_PART (L110).
pub const IMAGE_PART : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/image"

///|
/// Upstream HDPHOTO_PART (L116).
pub const HDPHOTO_PART : String = "http://schemas.microsoft.com/office/2007/relationships/hdphoto"

///|
/// Upstream HYPERLINK_PART (L122).
pub const HYPERLINK_PART : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink"

///|
/// Upstream STYLE_PART (L128).
pub const STYLE_PART : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles"

///|
/// Upstream EXTERNAL_LINK_PATH (L134? textual L131-132 in the 132-line
/// file — external link to another document).
pub const EXTERNAL_LINK_PATH : String = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/externalLinkPath"

///|
/// Upstream VISIO_CORE_DOCUMENT (L131; Visio 2010 VSDX equivalent of
/// package CORE_DOCUMENT).
pub const VISIO_CORE_DOCUMENT : String = "http://schemas.microsoft.com/visio/2010/relationships/document"
