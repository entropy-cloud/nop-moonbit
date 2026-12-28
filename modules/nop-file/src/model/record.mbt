// Closed 17-field NopFileRecord face (Closed Adjudication (a)) — upstream
// nop-file/nop-file-dao/src/main/java/io/nop/file/dao/entity/_gen/
// _NopFileRecord.java, PROP_ID 1-17 exactly:
//   fileId(1, PK) / fileName(2) / filePath(3) / fileExt(4) / mimeType(5) /
//   fileLength(6, Int64) / fileLastModified(7) / bizObjName(8) / bizObjId(9) /
//   fieldName(10) / fileHash(11) / originFileId(12) / isPublic(13) /
//   delFlag(14) / createdBy(15) / createTime(16) / remark(17)
// DynamicOrmEntity / PROP_ID_TO_NAME mechanism face = host ORM (not ported).

///|
pub const PROP_ID_FILE_ID : Int32 = 1

///|
pub const PROP_ID_FILE_NAME : Int32 = 2

///|
pub const PROP_ID_FILE_PATH : Int32 = 3

///|
pub const PROP_ID_FILE_EXT : Int32 = 4

///|
pub const PROP_ID_MIME_TYPE : Int32 = 5

///|
pub const PROP_ID_FILE_LENGTH : Int32 = 6

///|
pub const PROP_ID_FILE_LAST_MODIFIED : Int32 = 7

///|
pub const PROP_ID_BIZ_OBJ_NAME : Int32 = 8

///|
pub const PROP_ID_BIZ_OBJ_ID : Int32 = 9

///|
pub const PROP_ID_FIELD_NAME : Int32 = 10

///|
pub const PROP_ID_FILE_HASH : Int32 = 11

///|
pub const PROP_ID_ORIGIN_FILE_ID : Int32 = 12

///|
pub const PROP_ID_IS_PUBLIC : Int32 = 13

///|
pub const PROP_ID_DEL_FLAG : Int32 = 14

///|
pub const PROP_ID_CREATED_BY : Int32 = 15

///|
pub const PROP_ID_CREATE_TIME : Int32 = 16

///|
pub const PROP_ID_REMARK : Int32 = 17

///|
/// Closed property-name face for PROP_ID 1-17 (upstream PROP_NAME_* chain,
/// _NopFileRecord.java L25-90).
pub fn prop_name_of_id(id : Int32) -> String? {
  match id {
    1 => Some("fileId")
    2 => Some("fileName")
    3 => Some("filePath")
    4 => Some("fileExt")
    5 => Some("mimeType")
    6 => Some("fileLength")
    7 => Some("fileLastModified")
    8 => Some("bizObjName")
    9 => Some("bizObjId")
    10 => Some("fieldName")
    11 => Some("fileHash")
    12 => Some("originFileId")
    13 => Some("isPublic")
    14 => Some("delFlag")
    15 => Some("createdBy")
    16 => Some("createTime")
    17 => Some("remark")
    _ => None
  }
}

///|
/// 17-field closed record face. file_hash carries the SHA-256 integrity
/// digest (adjudication (b)) — integrity metadata, NOT a dedup lookup key.
/// Timestamps are host-clock-injected (Int64 epoch millis / host datetime
/// text); file_last_modified/create_time mirror the nullable upstream Date
/// columns as Option.
pub(all) struct FileRecord {
  file_id : String
  file_name : String
  file_path : String
  file_ext : String
  mime_type : String
  file_length : Int64
  file_last_modified : Int64?
  biz_obj_name : String
  biz_obj_id : String
  field_name : String
  file_hash : String
  origin_file_id : String
  is_public : Bool
  del_flag : Int32
  created_by : String
  create_time : String?
  remark : String
}

///|
/// Upstream entity default state (nulls -> None/"" projection).
pub fn FileRecord::default() -> FileRecord {
  {
    file_id: "",
    file_name: "",
    file_path: "",
    file_ext: "",
    mime_type: "",
    file_length: 0L,
    file_last_modified: None,
    biz_obj_name: "",
    biz_obj_id: "",
    field_name: "",
    file_hash: "",
    origin_file_id: "",
    is_public: false,
    del_flag: 0,
    created_by: "",
    create_time: None,
    remark: "",
  }
}

///|
/// Dedup key face — reference sharing projection (Closed Adjudication (b)):
/// upstream saveFile sets originFileId = fileId (DaoResourceFileStore: the
/// first record IS the origin); copy shares the same originFileId/filePath.
/// This projection returns the copy record with new_file_id, sharing
/// origin_file_id / file_path / file_hash with the source record (byte
/// content NOT duplicated — dedup key is the shared originFileId reference).
pub fn FileRecord::share_origin(
  self : FileRecord,
  new_file_id : String,
) -> FileRecord {
  let origin = if self.origin_file_id == "" {
    self.file_id
  } else {
    self.origin_file_id
  }
  {
    file_id: new_file_id,
    file_name: self.file_name,
    file_path: self.file_path,
    file_ext: self.file_ext,
    mime_type: self.mime_type,
    file_length: self.file_length,
    file_last_modified: self.file_last_modified,
    biz_obj_name: self.biz_obj_name,
    biz_obj_id: self.biz_obj_id,
    field_name: self.field_name,
    file_hash: self.file_hash,
    origin_file_id: origin,
    is_public: self.is_public,
    del_flag: self.del_flag,
    created_by: self.created_by,
    create_time: self.create_time,
    remark: self.remark,
  }
}

///|
/// Dedup key face — two records reference the same stored physical file when
/// they carry the same originFileId (upstream dedup lookup is by
/// originFileId, never by fileHash).
pub fn shares_physical_file(a : FileRecord, b : FileRecord) -> Bool {
  a.origin_file_id != "" && a.origin_file_id == b.origin_file_id
}
