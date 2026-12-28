/// model/ 协议决策矩阵测试：BINARY/BASE64_FORM 双模式 header 组装、URL 编码、
/// base64 往返（最小向量：RFC 4648 形）。

///|
fn bytes_of(s : String) -> FixedArray[Byte] {
  let arr : Array[Byte] = []
  for ch in s {
    arr.push(ch.to_int().to_byte())
  }
  array_to_fixed(arr)
}

///|
fn bytes_eq(a : FixedArray[Byte], b : FixedArray[Byte]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for i in 0..<a.length() {
    if a[i] != b[i] {
      return false
    }
  }
  true
}

///|
/// BINARY 组装（ApacheHttpClient:497-501 决策矩阵）：PUT 默认、octet-stream、
/// x-file-name URL 编码、x-file-length、x-file-mode=binary、computeSha256=true 携带摘要。
test "binary upload header assembly defaults" {
  let opts = default_upload_options()
  let req = assemble_binary_upload(opts, "a b.bin", 42L, "deadbeef")
  assert_eq(req.http_method, "PUT")
  assert_eq(req.get_header("Content-Type"), Some("application/octet-stream"))
  assert_eq(req.get_header("x-file-name"), Some("a+b.bin"))
  assert_eq(req.get_header("x-file-length"), Some("42"))
  assert_eq(req.get_header("x-file-mode"), Some("binary"))
  assert_eq(req.get_header("x-file-sha256"), Some("deadbeef"))
}

///|
/// BINARY 条件面：httpMethod 可改 POST（上游可配）；computeSha256=false 不携带摘要头。
test "binary upload custom method and sha256 skipped" {
  let opts = {
    ..default_upload_options(),
    http_method: "POST",
    compute_sha256: false,
  }
  let req = assemble_binary_upload(opts, "x.bin", 7L, "cafe")
  assert_eq(req.http_method, "POST")
  assert_eq(req.get_header("x-file-sha256"), None)
  assert_eq(req.get_header("x-file-mode"), Some("binary"))
}

///|
/// BASE64_FORM 组装：multipart filename/file 文本字段 + boundary content-type + base64 body。
test "base64 form upload assembly multipart fields" {
  let opts = default_upload_options()
  let req = assemble_base64_form_upload(opts, "note.txt", bytes_of("hi"))
  assert_eq(req.http_method, "POST")
  let ct = match req.get_header("Content-Type") {
    Some(v) => v
    None => fail("content-type missing")
  }
  assert_true(ct.contains("multipart/form-data"))
  assert_true(ct.contains("boundary="))
  assert_true(req.body.contains("name=\"filename\""))
  assert_true(req.body.contains("note.txt"))
  assert_true(req.body.contains("name=\"file\""))
  // "hi" → base64 "aGk="
  assert_true(req.body.contains("aGk="))
}

///|
/// BASE64_FORM 字段名可配面（UploadOptions.fieldName/fileNameField 投影）。
test "base64 form custom field names" {
  let opts = {
    ..default_upload_options(),
    field_name: "payload",
    file_name_field: "fname",
  }
  let req = assemble_base64_form_upload(opts, "f.bin", bytes_of("abc"))
  assert_true(req.body.contains("name=\"fname\""))
  assert_true(req.body.contains("name=\"payload\""))
}

///|
/// base64 往返（最小）：含 padding 三态长度（1/2/3 余数）+ 空串；
/// 标准向量 "hi"→"aGk="、"a"→"YQ=="、"ab"→"YWI="。
test "base64 roundtrip minimal" {
  assert_eq(base64_encode(bytes_of("hi")), "aGk=")
  assert_eq(base64_encode(bytes_of("a")), "YQ==")
  assert_eq(base64_encode(bytes_of("ab")), "YWI=")
  assert_eq(base64_encode(bytes_of("abc")), "YWJj")
  assert_eq(base64_encode(bytes_of("")), "")
  for s in ["", "a", "ab", "abc", "abcdef"] {
    match base64_decode(base64_encode(bytes_of(s))) {
      Ok(back) => assert_true(bytes_eq(back, bytes_of(s)))
      Err(_) => fail("base64 decode failed")
    }
  }
}

///|
/// URL 编码决策：safe 集 `A-Za-z0-9._-*` 逐字保留、space→`+`、其余 %XX 大写、UTF-8 多字节。
test "url encoding cases" {
  let req = assemble_binary_upload(
    default_upload_options(),
    "a b+c/d.bin",
    1L,
    "",
  )
  assert_eq(req.get_header("x-file-name"), Some("a+b%2Bc%2Fd.bin"))
  let req2 = assemble_binary_upload(
    default_upload_options(),
    "safe._-*x",
    1L,
    "",
  )
  assert_eq(req2.get_header("x-file-name"), Some("safe._-*x"))
  let req3 = assemble_binary_upload(
    default_upload_options(),
    "中文.bin",
    1L,
    "",
  )
  assert_eq(req3.get_header("x-file-name"), Some("%E4%B8%AD%E6%96%87.bin"))
}

///|
/// base64 解码（测试往返面；非法字符 → Err）。
fn base64_decode(s : String) -> Result[FixedArray[Byte], String] {
  let arr : Array[Byte] = []
  let mut buf = 0
  let mut bits = 0
  for ch in s {
    if ch == '=' {
      continue
    }
    let mut idx = -1
    for k in 0..<64 {
      if BASE64_ALPHABET[k].unsafe_to_char() == ch {
        idx = k
        break
      }
    }
    if idx < 0 {
      return Err("invalid base64 char")
    }
    buf = (buf << 6) | idx
    bits = bits + 6
    if bits >= 8 {
      bits = bits - 8
      arr.push(((buf >> bits) & 0xFF).to_byte())
    }
  }
  Ok(array_to_fixed(arr))
}

///|
/// 上传分派面：BASE64_FORM 模式走 multipart 组装（UploadMode 构造消费）。
test "upload dispatch selects base64 form mode" {
  let opts = { ..default_upload_options(), mode: Base64FormMode, }
  let req = assemble_upload(opts, "d.txt", 2L, bytes_of("hi"), "")
  assert_true(req.body.contains("name=\"file\""))
  assert_true(req.body.contains("aGk="))
}
