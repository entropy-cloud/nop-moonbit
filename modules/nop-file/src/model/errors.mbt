// Error + constants face (Closed Adjudication (c)) — upstream
// nop-service-framework/nop-biz-file-core/src/main/java/io/nop/file/core/
// FileErrors.java (7 codes L32-55) + FileConstants.java.

///|
/// FileErrors 7-code closed face. Detail args are folded into message text
/// payloads (upstream ErrorCode .param(...) mechanism = host; README
/// degradation table):
///   ERR_FILE_LENGTH_EXCEED_LIMIT   -> ELengthExceedLimit(length, maxLength)
///   ERR_FILE_NOT_ALLOW_FILE_EXT    -> ENotAllowedFileExt(fileExt) — also
///     carries the store-local ERR_FILE_INVALID_FILE_EXT shape guard
///     (DaoResourceFileStore L82-83/L405)
///   ERR_FILE_NOT_ALLOW_ACCESS_FILE -> ENotAllowAccessFile(fileId)
///   ERR_FILE_NOT_EXISTS            -> ENotExists(fileId)
///   ERR_FILE_INVALID_BIZ_OBJ_NAME  -> EInvalidBizObjName(bizObjName) — also
///     the store-local same-named code (L80-81)
///   ERR_FILE_ATTACH_FILE_NOT_SAME_OBJ -> EAttachFileNotSameObj(bizObjName,
///     fileId) — fileObjName arg folded into message text
///   ERR_FILE_NO_ATTACH_PERMISSION  -> ENoAttachPermission(fileId) —
///     createdBy/userId args folded into message text
pub(all) suberror FileError {
  ELengthExceedLimit(Int64, Int64)
  ENotAllowedFileExt(String)
  ENotAllowAccessFile(String)
  ENotExists(String)
  EInvalidBizObjName(String)
  EAttachFileNotSameObj(String, String)
  ENoAttachPermission(String)
}

///|
/// FileConstants (upstream FileConstants.java, project-relevant subset).
pub const PATH_UPLOAD : String = "/f/upload"

///|
pub const PATH_DOWNLOAD : String = "/f/download"

///|
pub const BUCKET_PREFIX : String = "bkt_"

///|
/// Upstream TEMP_BIZ_OBJ_ID (FileConstants L20) — empty bizObjId marks the
/// record as a temp object that is auto-deleted if never committed.
pub const TEMP_BIZ_OBJ_ID : String = "__TEMP__"

///|
/// Upstream saveFile mime default (MediaType.APPLICATION_OCTET_STREAM,
/// DaoResourceFileStore L205-207).
pub const DEFAULT_MIME_TYPE : String = "application/octet-stream"
