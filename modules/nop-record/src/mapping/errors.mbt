/// MappingError suberror face — mirrors the upstream record-mapping error
/// family (RecordMappingErrors.java ERR_RECORD_FIELD_IS_MANDATORY /
/// ERR_RECORD_FIELD_NOT_COLLECTION_TYPE) plus the transform-face projections:
/// conversion failures surface the StdDataType.convert error path
/// (errorFactory lambda -> typed error), peek-rule parse failures surface the
/// PeekMatchRuleParser IllegalArgumentException channel, and the host-bound
/// sub-mapping traversal (mapObjectField/mapMapField/mapCollectionField via
/// RecordMappingTool) fails closed instead of being silently dropped.

///|
pub(all) suberror MappingError {
  /// ERR_RECORD_FIELD_IS_MANDATORY — mandatory field missing / empty.
  EFieldMandatory(String)
  /// ERR_RECORD_FIELD_NOT_COLLECTION_TYPE — collection shape expected,
  /// scalar found.
  EFieldNotCollectionType(String, String)
  /// StdDataType.convert failure (field name, offending text).
  EConvertFailed(String, String)
  /// PeekMatchRuleParser parse failure (input position context).
  EPeekParse(String)
  /// Sub-mapping reference (`mapping` / itemMapping) = host traversal;
  /// fail-closed in the pure face.
  ESubMappingHost(String)
  /// ERR_RECORD_INVALID_FLATTEN_LIST_FIELD_NAME — flatten key without an
  /// int index segment (FlattenListProcessor.parseField guard).
  EFlattenBadFieldName(String)
  /// Mapping-level unknown source fields with ignoreUnknownFields=false.
  EUnknownFields(Array[String])
}
