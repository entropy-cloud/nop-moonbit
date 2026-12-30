/// WI9 convert face — fileType registry (first-dot full multi-segment
/// suffix rule) + the deterministic unsupported-transformation reject +
/// the three delivered conversion edges.
///
/// Registry anchors [S]: `StringHelper.fileType` (second-segment rule:
/// `out.record-mappings.yaml` -> `record-mappings.yaml`, `out.yaml` ->
/// `yaml` unregistered) and `KernelCliConvertCommand` (loader/saver
/// combination check -> `java.lang.IllegalArgumentException: unsupported
/// transformation from <from> to <to>`, exit 1, no artifact). Delivered
/// edges = the frozen-case-reachable face [V]:
///   record-mappings.xml -> record-mappings.yaml
///   record-mappings.yaml -> record-mappings.xml
/// Same-type / dict / xlsx / db-migration edges are NOT here (owner doc
/// §8.1 channel-gap rows + D-16/D-19); the dict family lives in
/// nop-datav/src/dict (first-day landing adjudication (a)-variant).

///|
/// fileType = the remainder after the FIRST dot of the basename
/// (multi-segment form kept verbatim). Java projection of
/// `StringHelper.fileType`.
pub fn convert_file_type(path : String) -> String {
  let mut pos = -1
  for i in 0..<path.length() {
    if path.get_char(i) == Some('/') {
      pos = i
    }
  }
  let mut pos2 = -1
  for i in 0..<path.length() {
    if path.get_char(i) == Some('.') {
      pos2 = i
    }
  }
  if pos2 < pos || pos2 < 0 {
    return ""
  }
  let mut pos3 = -1
  for i in 0..<pos2 {
    if path.get_char(i) == Some('.') {
      pos3 = i
    }
  }
  if pos3 < pos || pos3 < 0 {
    path[pos2 + 1:path.length()].to_owned()
  } else {
    path[pos3 + 1:path.length()].to_owned()
  }
}

///|
/// Registered loader fileTypes of this face (record-mappings xdsl family
/// + the xdef DSL-XML loader).
fn registered_loader(file_type : String) -> Bool {
  file_type == "record-mappings.xml" ||
  file_type == "record-mappings.yaml" ||
  file_type == "xdef"
}

///|
/// Registered saver fileTypes of this face.
fn registered_saver(file_type : String) -> Bool {
  file_type == "record-mappings.xml" || file_type == "record-mappings.yaml"
}

///|
/// Pinned reject message form (D-17: literal FQCN line = external
/// observable envelope parity, NOT a Java exception semantics claim).
pub fn unsupported_transformation_message(from : String, to : String) -> String {
  "java.lang.IllegalArgumentException: unsupported transformation from \{from} to \{to}"
}

///|
/// Conversion outcome of one edge (byte outputs; the runner driver adds
/// sha256/envelope shape — WI7 envelope precedent, driver-side assembly).
pub(all) struct ConvertSuccess {
  file : String
  text : String
}

///|
/// Execute `convert <entry> -o <to>` for the record-mappings family.
/// Deterministic: same input bytes -> same output bytes (driver §a).
pub fn convert_entry(
  entry : String,
  input : String,
  to : String,
) -> ConvertSuccess raise ConvertError {
  let from_type = convert_file_type(entry)
  let to_type = convert_file_type(to)
  if !registered_loader(from_type) || !registered_saver(to_type) {
    raise ConvertError::CUnsupportedTransformation(from_type, to_type)
  }
  if from_type == "xdef" {
    // kernel-cli xdef has only the DSL XML loader/saver; any non-xdef
    // target is unsupported (driver §a) — the saver registry above never
    // admits xdef, so every xdef edge lands in the explicit reject.
    raise ConvertError::CUnsupportedTransformation(from_type, to_type)
  }
  if from_type == "record-mappings.xml" && to_type == "record-mappings.yaml" {
    let model = record_model_from_xml(oelem_from_text(input))
    let text = record_model_to_yaml(model)
    return ConvertSuccess::{ file: to, text, }
  }
  if from_type == "record-mappings.yaml" && to_type == "record-mappings.xml" {
    let model = record_model_from_yaml(yaml_model_from_text(input))
    let out = record_model_to_xml(
      model, "/nop/schema/record/record-mappings.xdef",
    )
    let text = oelem_to_text(out)
    return ConvertSuccess::{ file: to, text, }
  }
  // loader+saver combination outside the delivered edges (e.g. same-type
  // roundtrip): declared-unsupported in this face (D-19), fail-loud.
  raise ConvertError::CUnsupportedTransformation(from_type, to_type)
}
