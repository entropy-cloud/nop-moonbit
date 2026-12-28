/// RecordError suberror face — mirrors the upstream nop-record error family
/// (RecordErrors.java: ERR_RECORD_FIELD_IS_MANDATORY mandatory-field guard /
/// record type dispatch failure / invalid field value from the
/// StdDataType.convert path / IO-backed read & write failures). The record
/// error-message catalog mechanics (NopException / error codes registry) =
/// host; the closed variant set is the ported face.

///|
pub(all) suberror RecordError {
  /// ERR_RECORD_FIELD_IS_MANDATORY — mandatory field missing / empty.
  EFieldMandatory(String)
  /// ERR_RECORD_UNKNOWN_RECORD_TYPE — switchOnField/switchOnRule resolved no
  /// record type for the observed key.
  EUnknownRecordType(String)
  /// Invalid field value from the conversion path (field name, offending
  /// text).
  EFieldValueType(String, String)
  /// Read side failure (host IO adapted).
  EReadFailed(String)
  /// Write side failure (host IO adapted).
  EWriteFailed(String)
}
