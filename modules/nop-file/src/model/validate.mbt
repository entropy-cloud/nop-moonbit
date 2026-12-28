// Pure validation face (Closed Adjudication (c)) — upstream
// DaoResourceFileStore.newPath guards L400-406 + checkMaxSize L254-258 +
// saveFile mime/TEMP defaults L200-207 + FileConstants L20.

///|
/// Upstream checkMaxSize: maxFileSize > 0 && length > maxFileSize ->
/// ERR_FILE_LENGTH_EXCEED_LIMIT (params length/maxLength).
pub fn check_max_size(
  length : Int64,
  max_length : Int64,
) -> Unit raise FileError {
  if max_length > 0L && length > max_length {
    raise ELengthExceedLimit(length, max_length)
  }
}

///|
/// Upstream StringHelper.isValidSimpleVarName projection: non-empty
/// identifier-shaped name (letter or '_' start, then letters/digits/'_'),
/// guarding bizObjName path concatenation (defense-in-depth against ../).
pub fn is_simple_var_name(name : String) -> Bool {
  if name.char_length() == 0 {
    return false
  }
  for i in 0..<name.char_length() {
    let c = name.get_char(i).unwrap()
    let code = c.to_int()
    let is_letter = (code >= 0x41 && code <= 0x5A) ||
      (code >= 0x61 && code <= 0x7A)
    let is_digit = code >= 0x30 && code <= 0x39
    if i == 0 {
      if !(is_letter || code == 0x5F) {
        return false
      }
    } else if !(is_letter || is_digit || code == 0x5F) {
      return false
    }
  }
  true
}

///|
/// Upstream newPath fileExt rule L400-406: only non-empty ext is checked,
/// must match [A-Za-z0-9]+ (empty ext stays legal — no suffix appended).
pub fn is_valid_file_ext(ext : String) -> Bool {
  if ext.char_length() == 0 {
    return true
  }
  for i in 0..<ext.char_length() {
    let code = ext.get_char(i).unwrap().to_int()
    let is_letter = (code >= 0x41 && code <= 0x5A) ||
      (code >= 0x61 && code <= 0x7A)
    let is_digit = code >= 0x30 && code <= 0x39
    if !(is_letter || is_digit) {
      return false
    }
  }
  true
}

///|
/// Upstream saveFile default: empty mimeType -> application/octet-stream
/// (MediaType.APPLICATION_OCTET_STREAM).
pub fn default_mime_type(mime_type : String) -> String {
  if mime_type == "" {
    DEFAULT_MIME_TYPE
  } else {
    mime_type
  }
}

///|
/// Upstream saveFile default: empty bizObjId -> TEMP_BIZ_OBJ_ID "__TEMP__"
/// (FileConstants L20; temp records are auto-deleted when never committed).
pub fn effective_biz_obj_id(biz_obj_id : String) -> String {
  if biz_obj_id == "" {
    TEMP_BIZ_OBJ_ID
  } else {
    biz_obj_id
  }
}

///|
/// fileHash shape check: 64 lowercase hex chars — mirrors the upstream test
/// assertion `hash.matches("[0-9a-f]{64}")`
/// (TestDaoResourceFileStoreFileHash.java L46-48 semantics).
pub fn is_hex_hash_64(hash : String) -> Bool {
  if hash.char_length() != 64 {
    return false
  }
  for i in 0..<64 {
    let code = hash.get_char(i).unwrap().to_int()
    let is_digit = code >= 0x30 && code <= 0x39
    let is_lower_hex = code >= 0x61 && code <= 0x66
    if !(is_digit || is_lower_hex) {
      return false
    }
  }
  true
}

///|
/// Pure date-dir path projection (Closed Adjudication (a)) — upstream
/// DaoResourceFileStore.newPath L405-425 with DateHelper.currentDate()
/// REPLACED by an injected date (host clock = caller). Format:
/// /{bizObjName}/{yyyy}/{MM}/{dd}/{fileId}[.{fileExt}] (keepFileExt default
/// true upstream; bucket face getBucketName = host config, returns null in
/// upstream base impl). Raises the newPath guard errors: invalid bizObjName
/// -> EInvalidBizObjName, invalid fileExt -> ENotAllowFileExt... the upstream
/// ERR_FILE_INVALID_FILE_EXT projects to EInvalidFileExt.
pub fn date_dir_path(
  biz_obj_name : String,
  file_id : String,
  file_ext : String,
  keep_file_ext : Bool,
  year : Int32,
  month : Int32,
  day : Int32,
) -> String raise FileError {
  if !is_simple_var_name(biz_obj_name) {
    raise EInvalidBizObjName(biz_obj_name)
  }
  if !is_valid_file_ext(file_ext) {
    // upstream throws store-local ERR_FILE_INVALID_FILE_EXT (L405); projected
    // onto the FileErrors ENotAllowedFileExt variant (7-code closed face)
    raise ENotAllowedFileExt(file_ext)
  }
  let buf = StringBuilder()
  buf.write_char('/')
  buf.write_string(biz_obj_name)
  buf.write_char('/')
  buf.write_string(left_pad4(year))
  buf.write_char('/')
  buf.write_string(left_pad2(month))
  buf.write_char('/')
  buf.write_string(left_pad2(day))
  buf.write_char('/')
  buf.write_string(file_id)
  if keep_file_ext && file_ext != "" {
    buf.write_char('.')
    buf.write_string(file_ext)
  }
  buf.to_string()
}

///|
fn left_pad4(v : Int32) -> String {
  let s = v.to_string()
  let mut pad = ""
  for _ in 0..<(4 - s.char_length()) {
    pad = pad + "0"
  }
  pad + s
}

///|
fn left_pad2(v : Int32) -> String {
  let s = v.to_string()
  if s.char_length() < 2 {
    "0" + s
  } else {
    s
  }
}
