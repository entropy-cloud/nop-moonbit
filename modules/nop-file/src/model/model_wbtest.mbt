// WI17 tests (black-box): SHA-256 FIPS vectors + lowercase 64-hex contract /
// 17-field record closed face + share-origin dedup projection / date-dir
// pure path projection (injected date) / PendingDedupCleanup refcount
// re-verify decisions (grace/cancel/retry/give-up) / validation matrix
// (max-size, simple-var name, ext, mime/bizObjId defaults, hash shape) /
// FileError paths.

///|
fn bytes_of(s : String) -> Array[Int32] {
  let out : Array[Int32] = []
  for i in 0..<s.char_length() {
    out.push(s.get_char(i).unwrap().to_int())
  }
  out
}

///|
fn err_name(e : FileError) -> String {
  match e {
    ELengthExceedLimit(_, _) => "ELengthExceedLimit"
    ENotAllowedFileExt(_) => "ENotAllowedFileExt"
    ENotAllowAccessFile(_) => "ENotAllowAccessFile"
    ENotExists(_) => "ENotExists"
    EInvalidBizObjName(_) => "EInvalidBizObjName"
    EAttachFileNotSameObj(_, _) => "EAttachFileNotSameObj"
    ENoAttachPermission(_) => "ENoAttachPermission"
  }
}

///|
fn err_kind(f : () -> Unit raise FileError) -> String {
  try {
    f()
    "ok"
  } catch {
    e => err_name(e)
  }
}

///|
fn path_err_kind(f : () -> String raise FileError) -> String {
  try {
    let _ = f()
    "ok"
  } catch {
    e => err_name(e)
  }
}

///|
test "sha256 fips vectors: empty / abc / 448-bit / 896-bit" {
  assert_eq(
    compute_file_hash(bytes_of("")),
    "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
  )
  assert_eq(
    compute_file_hash(bytes_of("abc")),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  )
  assert_eq(
    compute_file_hash(
      bytes_of("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"),
    ),
    "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1",
  )
  let long_msg = "abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu"
  assert_eq(
    compute_file_hash(bytes_of(long_msg)),
    "cf5b16a778af8380036ce59e7b0492370b249b11e8f07a51afac45037afee9d1",
  )
}

///|
test "compute_file_hash: upstream content contract + lowercase 64-hex shape" {
  // upstream TestDaoResourceFileStoreFileHash CONTENT_A contract: same
  // content -> same hash, changed content -> changed hash
  let a = compute_file_hash(bytes_of("nop-file-hash-content-A"))
  let a2 = compute_file_hash(bytes_of("nop-file-hash-content-A"))
  let b = compute_file_hash(bytes_of("nop-file-hash-content-B"))
  assert_eq(a, a2)
  assert_true(a != b)
  assert_eq(a.char_length(), 64)
  assert_true(is_hex_hash_64(a))
  assert_true(!is_hex_hash_64("nop-file-hash-content-A"))
  assert_true(
    !is_hex_hash_64(
      "E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855",
    ),
  )
  assert_true(!is_hex_hash_64("abc"))
}

///|
test "file record: 17-field closed face + prop id/name chain" {
  let r = FileRecord::default()
  assert_eq(r.file_id, "")
  assert_eq(r.file_length, 0L)
  assert_eq(r.file_last_modified, None)
  assert_eq(r.is_public, false)
  assert_eq(r.del_flag, 0)
  assert_eq(r.create_time, None)
  let full : FileRecord = {
    file_id: "f1",
    file_name: "a.txt",
    file_path: "/TestObj/2026/12/28/f1.txt",
    file_ext: "txt",
    mime_type: "text/plain",
    file_length: 23L,
    file_last_modified: Some(1799999999999L),
    biz_obj_name: "TestObj",
    biz_obj_id: "o1",
    field_name: "fileField",
    file_hash: "aa",
    origin_file_id: "f1",
    is_public: true,
    del_flag: 0,
    created_by: "u1",
    create_time: Some("2026-12-28 10:00:00"),
    remark: "r",
  }
  assert_eq(full.file_name, "a.txt")
  assert_eq(full.file_last_modified, Some(1799999999999L))
  assert_eq(full.is_public, true)
  assert_eq(full.remark, "r")
  // PROP_ID 1-17 chain exactly
  assert_eq(prop_name_of_id(PROP_ID_FILE_ID), Some("fileId"))
  assert_eq(prop_name_of_id(PROP_ID_FILE_HASH), Some("fileHash"))
  assert_eq(prop_name_of_id(PROP_ID_ORIGIN_FILE_ID), Some("originFileId"))
  assert_eq(prop_name_of_id(PROP_ID_REMARK), Some("remark"))
  assert_eq(prop_name_of_id(PROP_ID_FILE_LENGTH), Some("fileLength"))
  assert_eq(prop_name_of_id(0), None)
  assert_eq(prop_name_of_id(18), None)
}

///|
test "share_origin: save-origin then copy shares originFileId/filePath/fileHash" {
  let origin : FileRecord = {
    ..FileRecord::default(),
    file_id: "f1",
    file_path: "/TestObj/2026/12/28/f1.txt",
    file_hash: "aa11",
    origin_file_id: "f1",
  }
  let copy = origin.share_origin("f2")
  assert_eq(copy.file_id, "f2")
  assert_eq(copy.origin_file_id, "f1")
  assert_eq(copy.file_path, "/TestObj/2026/12/28/f1.txt")
  assert_eq(copy.file_hash, "aa11")
  // copy of a copy keeps the ORIGINAL origin (no chain)
  let copy2 = copy.share_origin("f3")
  assert_eq(copy2.origin_file_id, "f1")
  assert_true(shares_physical_file(origin, copy))
  assert_true(shares_physical_file(copy, copy2))
  let unrelated : FileRecord = {
    ..FileRecord::default(),
    file_id: "x",
    origin_file_id: "x",
  }
  assert_true(!shares_physical_file(origin, unrelated))
  // upstream save semantics: record without origin carries file_id as origin
  let bare : FileRecord = { ..FileRecord::default(), file_id: "b1", }
  assert_eq(bare.share_origin("b2").origin_file_id, "b1")
}

///|
test "date_dir_path: pure projection with injected date" {
  assert_eq(
    date_dir_path("TestObj", "f1", "txt", true, 2026, 12, 28),
    "/TestObj/2026/12/28/f1.txt",
  )
  // keepFileExt=false / empty ext
  assert_eq(
    date_dir_path("TestObj", "f1", "txt", false, 2026, 12, 28),
    "/TestObj/2026/12/28/f1",
  )
  assert_eq(
    date_dir_path("TestObj", "f1", "", true, 2026, 12, 28),
    "/TestObj/2026/12/28/f1",
  )
  // zero-padded yyyy/MM/dd
  assert_eq(
    date_dir_path("Obj", "f2", "png", true, 7, 3, 9),
    "/Obj/0007/03/09/f2.png",
  )
  // the projection is pure: same injected date -> same path, no host clock
  assert_eq(
    date_dir_path("TestObj", "f1", "txt", true, 2026, 12, 28),
    date_dir_path("TestObj", "f1", "txt", true, 2026, 12, 28),
  )
}

///|
test "date_dir_path error paths: invalid bizObjName / invalid fileExt" {
  assert_eq(
    path_err_kind(() => date_dir_path("../etc", "f1", "txt", true, 2026, 12, 28)),
    "EInvalidBizObjName",
  )
  assert_eq(
    path_err_kind(() => {
      date_dir_path("Test Obj", "f1", "txt", true, 2026, 12, 28)
    }),
    "EInvalidBizObjName",
  )
  assert_eq(
    path_err_kind(() => {
      date_dir_path("TestObj", "f1", "tx/t", true, 2026, 12, 28)
    }),
    "ENotAllowedFileExt",
  )
  assert_eq(
    path_err_kind(() => {
      date_dir_path("TestObj", "f1", "t.txt", true, 2026, 12, 28)
    }),
    "ENotAllowedFileExt",
  )
  // empty ext stays legal (upstream only checks non-empty)
  assert_eq(
    path_err_kind(() => date_dir_path("TestObj", "f1", "", true, 2026, 12, 28)),
    "ok",
  )
}

///|
test "check_max_size: limit face" {
  assert_eq(err_kind(() => check_max_size(5L, 10L)), "ok")
  assert_eq(err_kind(() => check_max_size(10L, 10L)), "ok")
  assert_eq(err_kind(() => check_max_size(11L, 10L)), "ELengthExceedLimit")
  // maxFileSize <= 0 disables the limit (upstream guard)
  assert_eq(err_kind(() => check_max_size(999999999L, 0L)), "ok")
  let payload = try {
    check_max_size(11L, 10L)
    ""
  } catch {
    ELengthExceedLimit(length, max) => "length=\{length},max=\{max}"
    _ => "?"
  }
  assert_eq(payload, "length=11,max=10")
}

///|
test "validation matrix: simple-var name / file ext" {
  assert_true(is_simple_var_name("TestObj"))
  assert_true(is_simple_var_name("_private"))
  assert_true(is_simple_var_name("a1_b2"))
  assert_true(!is_simple_var_name(""))
  assert_true(!is_simple_var_name("1abc"))
  assert_true(!is_simple_var_name("Test Obj"))
  assert_true(!is_simple_var_name("../etc"))
  assert_true(!is_simple_var_name("a-b"))
  assert_true(is_valid_file_ext(""))
  assert_true(is_valid_file_ext("txt"))
  assert_true(is_valid_file_ext("PNG"))
  assert_true(is_valid_file_ext("tar9"))
  assert_true(!is_valid_file_ext("tx/t"))
  assert_true(!is_valid_file_ext("t.txt"))
  assert_true(!is_valid_file_ext("a-b"))
  assert_true(!is_valid_file_ext("a b"))
}

///|
test "validation matrix: mime default + TEMP bizObjId + constants" {
  assert_eq(default_mime_type(""), "application/octet-stream")
  assert_eq(default_mime_type("text/plain"), "text/plain")
  assert_eq(effective_biz_obj_id(""), "__TEMP__")
  assert_eq(effective_biz_obj_id("o1"), "o1")
  assert_eq(TEMP_BIZ_OBJ_ID, "__TEMP__")
  assert_eq(DEFAULT_MIME_TYPE, "application/octet-stream")
  assert_eq(BUCKET_PREFIX, "bkt_")
  assert_eq(PATH_UPLOAD, "/f/upload")
  assert_eq(PATH_DOWNLOAD, "/f/download")
}

///|
test "dedup: grace predicate" {
  let e = PendingDedupCleanup::default(
    "/TestObj/2026/12/28/f1.txt", "f1", 1_000_000L,
  )
  // within the 600_000ms grace: not yet due (scheduler would not fire)
  assert_true(!grace_expired(e, 1_000_000L + 599_999L))
  // at/after registration + grace interval: due
  assert_true(grace_expired(e, 1_000_000L + 600_000L))
  assert_true(grace_expired(e, 1_000_000L + 1_200_000L))
  // re-verify before the grace elapses reschedules (Retry), not delete
  assert_eq(refcount_reverify(e, 0L, true, 1_000_000L + 599_999L), Retry)
}

///|
test "dedup refcount re-verify: cancel / delete / retry / give-up" {
  let e = PendingDedupCleanup::default("/p", "f1", 0L)
  // refs > 0 (concurrent copy committed or delete tx rolled back) -> cancel
  assert_eq(refcount_reverify(e, 1L, false, 600_000L), Cancelled)
  assert_eq(e.attempts, 0)
  // refs == 0 and physical delete succeeded -> deleted
  assert_eq(refcount_reverify(e, 0L, true, 600_000L), Deleted)
  // refs == 0, delete failed -> attempts++ then retry (3-step ladder)
  assert_eq(refcount_reverify(e, 0L, false, 600_000L), Retry)
  assert_eq(e.attempts, 1)
  assert_eq(refcount_reverify(e, 0L, false, 1_200_000L), Retry)
  assert_eq(e.attempts, 2)
  // attempts reaches DEDUP_CLEANUP_MAX_ATTEMPTS = 3 -> structured give-up
  assert_eq(refcount_reverify(e, 0L, false, 1_800_000L), GiveUp)
  assert_eq(e.attempts, 3)
  assert_eq(DEDUP_CLEANUP_GRACE_MILLIS, 600000L)
  assert_eq(DEDUP_CLEANUP_MAX_ATTEMPTS, 3)
}

///|
test "error face: 7-code closed chain" {
  assert_eq(
    err_kind(() => raise ENotAllowAccessFile("f1")),
    "ENotAllowAccessFile",
  )
  assert_eq(err_kind(() => raise ENotExists("f1")), "ENotExists")
  assert_eq(
    err_kind(() => raise EAttachFileNotSameObj("ObjA", "f1")),
    "EAttachFileNotSameObj",
  )
  assert_eq(
    err_kind(() => raise ENoAttachPermission("f1")),
    "ENoAttachPermission",
  )
  assert_eq(
    err_kind(() => raise ENotAllowedFileExt("exe")),
    "ENotAllowedFileExt",
  )
}

///|
/// WI5 DELTA（闭裁决 (b) 切片，对 NopFileRecord）：文件记录元数据生命周期
/// face——默认实体态 → 上传填装（真实时钟/哈希=注入闭包：host clock 闭包 +
/// 包内 compute_file_hash）→ 逻辑删除态元数据保留（delFlag 列语义）。
test "file record metadata lifecycle: default -> uploaded via injected clock/hash closures -> logical delete (WI5 DELTA)" {
  let clock = fn() -> Int64 { 1767000000000L }
  let digest = fn(content : String) -> String {
    compute_file_hash(bytes_of(content))
  }
  let upload = fn(
    base : FileRecord,
    file_id : String,
    content_len : Int64,
  ) -> FileRecord {
    {
      ..base,
      file_id,
      file_length: content_len,
      file_last_modified: Some(clock()),
      file_hash: digest("payload"),
      del_flag: 0,
    }
  }
  // 默认实体态：全空元数据闭面
  let empty = FileRecord::default()
  assert_eq(empty.file_hash, "")
  assert_eq(empty.file_last_modified, None)
  assert_eq(empty.del_flag, 0)
  // 上传填装：注入时钟 + 注入哈希闭包产出元数据面
  let rec = upload(empty, "f1", 7L)
  assert_eq(rec.file_length, 7L)
  assert_eq(rec.file_last_modified, Some(1767000000000L))
  assert_eq(rec.file_hash, compute_file_hash(bytes_of("payload")))
  assert_eq(rec.del_flag, 0)
  // 逻辑删除态：delFlag 置位，其余元数据闭面保留（delFlag 列语义）
  let deleted = { ..rec, del_flag: 1, }
  assert_eq(deleted.file_hash, rec.file_hash)
  assert_eq(deleted.file_last_modified, rec.file_last_modified)
  assert_false(deleted.is_public)
  assert_eq(deleted.mime_type, "")
}

///|
/// WI5 DELTA（闭裁决 (b) 切片，对 NopFileRecord/NopFileRecordApi 引用共享面）：
/// 去重键=originFileId 引用——originFileId 为空时即使 fileId 相同也不共享
/// （尚无物理文件引用）；share_origin 以 file_id 兜底后共享面成立。
test "file record dedup face: empty originFileId never shares, even with equal fileIds (WI5 DELTA)" {
  let bare_a = { ..FileRecord::default(), file_id: "a", }
  let bare_b = { ..FileRecord::default(), file_id: "a", }
  assert_false(shares_physical_file(bare_a, bare_b))
  // share_origin 兜底 origin = 自身 file_id；共享面在两条派生副本间成立，
  // 空origin 源记录本身仍不参与共享判定（originFileId 为空 = 无物理引用）
  let copy_a = bare_a.share_origin("a2")
  assert_eq(copy_a.origin_file_id, "a")
  let copy_b = copy_a.share_origin("a3")
  assert_true(shares_physical_file(copy_a, copy_b))
  assert_false(shares_physical_file(bare_a, copy_a))
  assert_false(shares_physical_file(bare_b, copy_a))
}
