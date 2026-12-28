// ContentTypes MIME defaults + extension map (Closed Adjudication (a)).
// Upstream citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD
// ancestor): nop-format/nop-ooxml/nop-ooxml-common/src/main/java/io/nop/
// ooxml/common/constants/ContentTypes.java (138 lines; OPC Annex F
// standard content types, defaults L34-86; getContentTypeFromFileExtension
// L118-136).

///|
/// Upstream CORE_PROPERTIES_PART (L34).
pub const CORE_PROPERTIES_PART : String = "application/vnd.openxmlformats-package.core-properties+xml"

///|
/// Upstream DIGITAL_SIGNATURE_CERTIFICATE_PART (L40).
pub const DIGITAL_SIGNATURE_CERTIFICATE_PART : String = "application/vnd.openxmlformats-package.digital-signature-certificate"

///|
/// Upstream DIGITAL_SIGNATURE_ORIGIN_PART (L46).
pub const DIGITAL_SIGNATURE_ORIGIN_PART : String = "application/vnd.openxmlformats-package.digital-signature-origin"

///|
/// Upstream DIGITAL_SIGNATURE_XML_SIGNATURE_PART (L52).
pub const DIGITAL_SIGNATURE_XML_SIGNATURE_PART : String = "application/vnd.openxmlformats-package.digital-signature-xmlsignature+xml"

///|
/// Upstream RELATIONSHIPS_PART (L58).
pub const RELATIONSHIPS_PART : String = "application/vnd.openxmlformats-package.relationships+xml"

///|
/// Upstream CUSTOM_XML_PART (L64).
pub const CUSTOM_XML_PART : String = "application/vnd.openxmlformats-officedocument.customXmlProperties+xml"

///|
/// Upstream PLAIN_OLD_XML (L70) — OOXML uses application/xml, not text/xml.
pub const PLAIN_OLD_XML : String = "application/xml"

///|
/// Upstream IMAGE_JPEG (L72).
pub const IMAGE_JPEG : String = "image/jpeg"

///|
/// Upstream IMAGE_PNG (L78).
pub const IMAGE_PNG : String = "image/png"

///|
/// Upstream IMAGE_EMF (L80).
pub const IMAGE_EMF : String = "image/emf"

///|
/// Upstream IMAGE_GIF (L84).
pub const IMAGE_GIF : String = "image/gif"

///|
/// Upstream IMAGE_SVG (L92).
pub const IMAGE_SVG : String = "image/svg+xml"

///|
/// Upstream IMAGE_TIFF (L104).
pub const IMAGE_TIFF : String = "image/tiff"

///|
/// Upstream IMAGE_PICT (L114).
pub const IMAGE_PICT : String = "image/x-pict"

///|
/// Upstream XML (L126) — text/xml for the XML extension entry.
pub const XML : String = "text/xml"

///|
/// Extension constants (upstream EXTENSION_* L73-129 range).
pub const EXTENSION_JPG_1 : String = "jpg"

///|
pub const EXTENSION_JPG_2 : String = "jpeg"

///|
pub const EXTENSION_PNG : String = "png"

///|
pub const EXTENSION_GIF : String = "gif"

///|
pub const EXTENSION_EMF : String = "emf"

///|
pub const EXTENSION_SVG : String = "svg"

///|
pub const EXTENSION_TIFF : String = "tiff"

///|
pub const EXTENSION_PICT : String = "pict"

///|
pub const EXTENSION_XML : String = "xml"

///|
/// ASCII-lowercase projection of the upstream toLowerCase(Locale.ROOT)
/// normalization (locale-dependent Turkish-i case folded outside the
/// closed ASCII face).
fn ascii_lower(s : String) -> String {
  let buf = StringBuilder()
  for i in 0..<s.length() {
    let v = s.get_char(i).unwrap().to_int()
    if v >= 'A'.to_int() && v <= 'Z'.to_int() {
      buf.write_char(Int32::unsafe_to_char(v + 32))
    } else {
      buf.write_char(Int32::unsafe_to_char(v))
    }
  }
  buf.to_string()
}

///|
/// Upstream getContentTypeFromFileExtension (ContentTypes.java L118-136):
/// extension taken after the last '.', lowercased, mapped through the
/// closed extension table; unknown -> None (upstream null). The upstream
/// input is a filename; the extension face mirrors the lastIndexOf('.')
/// + 1 substring semantics (no dot -> whole string treated as extension).
pub fn content_type_from_file_extension(filename : String) -> String? {
  let mut dot_idx = -1
  for i in 0..<filename.length() {
    if filename.get_char(i).unwrap() == '.' {
      dot_idx = i
    }
  }
  let ext = ascii_lower(substr_from(filename, dot_idx + 1))
  if ext == EXTENSION_JPG_1 || ext == EXTENSION_JPG_2 {
    Some(IMAGE_JPEG)
  } else if ext == EXTENSION_GIF {
    Some(IMAGE_GIF)
  } else if ext == EXTENSION_PICT {
    Some(IMAGE_PICT)
  } else if ext == EXTENSION_PNG {
    Some(IMAGE_PNG)
  } else if ext == EXTENSION_TIFF {
    Some(IMAGE_TIFF)
  } else if ext == EXTENSION_XML {
    Some(XML)
  } else if ext == EXTENSION_EMF {
    Some(IMAGE_EMF)
  } else if ext == EXTENSION_SVG {
    Some(IMAGE_SVG)
  } else {
    None
  }
}
