/// transfer/ 协议决策矩阵测试：续传分支 (a)-(g)、五层校验链、原子 rename（C3-005）、
/// 直写零回滚（C6-013）、NO_CHECKSUM。注入 stub：MemFs / MemHasher / MemHttp。

///|
struct MemFs {
  files : Map[String, FixedArray[Byte]]
}

///|
fn MemFs::new() -> MemFs {
  { files: {}, }
}

///|
impl Fs for MemFs with fn exists(self, p) -> Bool {
  self.files.get(p) is Some(_)
}

///|
impl Fs for MemFs with fn size(self, p) -> Int64 {
  match self.files.get(p) {
    Some(b) => b.length().to_int64()
    None => -1L
  }
}

///|
impl Fs for MemFs with fn read(self, p) -> FixedArray[Byte] {
  match self.files.get(p) {
    Some(b) => b
    None => FixedArray::make(0, b'\x00')
  }
}

///|
impl Fs for MemFs with fn write(self, p, data) -> Unit {
  self.files[p] = data
}

///|
impl Fs for MemFs with fn append(self, p, data) -> Unit {
  let old = match self.files.get(p) {
    Some(b) => b
    None => FixedArray::make(0, b'\x00')
  }
  let out = FixedArray::make(old.length() + data.length(), b'\x00')
  for i in 0..<old.length() {
    out[i] = old[i]
  }
  for j in 0..<data.length() {
    out[old.length() + j] = data[j]
  }
  self.files[p] = out
}

///|
impl Fs for MemFs with fn delete(self, p) -> Unit {
  let _ = self.files.remove(p)
}

///|
impl Fs for MemFs with fn rename(self, from, to) -> Unit {
  match self.files.get(from) {
    Some(b) => {
      let _ = self.files.remove(from)
      self.files[to] = b
    }
    None => ()
  }
}

///|
/// 确定性假摘要（stub）：哈希本体归宿主 FFI（INV-T2），stub 仅需确定性可比对。
struct MemHasher {
  salt : Int32
}

///|
fn fnv32(data : FixedArray[Byte], seed : Int32) -> Int32 {
  let mut h = seed
  for i in 0..<data.length() {
    h = h ^ (data[i].to_int() & 0xFF)
    h = h * 16777619
  }
  h
}

///|
const HEX_DIGITS_LOWER : String = "0123456789abcdef"

///|
fn hex8(v : Int32) -> String {
  let sb = StringBuilder()
  for k in 7..<=0 {
    sb.write_char(HEX_DIGITS_LOWER[(v >> (k * 4)) & 0xF].unsafe_to_char())
  }
  sb.to_string()
}

///|
fn fake_digest(data : FixedArray[Byte], width : Int32, salt : Int32) -> String {
  let sb = StringBuilder()
  let chunks = width / 8
  for k in 0..<chunks {
    sb.write_string(hex8(fnv32(data, salt ^ (k * 40503))))
  }
  sb.to_string()
}

///|
impl Hasher for MemHasher with fn sha256_hex(self, data) -> String {
  fake_digest(data, 64, self.salt ^ 0x5A5A)
}

///|
impl Hasher for MemHasher with fn sha1_hex(self, data) -> String {
  fake_digest(data, 40, self.salt ^ 0xA3A3)
}

///|
struct MemHttp {
  sidecars : Map[String, String]
  mut fetched : Int32
}

///|
fn MemHttp::new() -> MemHttp {
  { sidecars: {}, fetched: 0, }
}

///|
impl HttpSend for MemHttp with fn fetch_text(self, url) -> String? {
  self.fetched = self.fetched + 1
  self.sidecars.get(url)
}

///|
fn bytes_of(s : String) -> FixedArray[Byte] {
  let arr : Array[Byte] = []
  for ch in s {
    arr.push(ch.to_int().to_byte())
  }
  let out = FixedArray::make(arr.length(), b'\x00')
  for i in 0..<arr.length() {
    out[i] = arr[i]
  }
  out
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
enum Outcome {
  OkDone
  Failed(HttpError)
}

///|
fn do_verify(
  sink : DownloadSink,
  fs : &Fs,
  hasher : &Hasher,
  expected : ExpectedChecksum?,
) -> Outcome {
  sink.verify_and_rename(fs, hasher, expected) catch {
    e => return Failed(e)
  }
  OkDone
}

///|
fn do_finish(sink : DownloadSink, fs : &Fs) -> Outcome {
  sink.finish(fs) catch {
    e => return Failed(e)
  }
  OkDone
}

///|
fn do_finalize(
  sink : DownloadSink,
  fs : &Fs,
  hasher : &Hasher,
  headers : Array[(String, String)],
  http : &HttpSend,
) -> Outcome {
  sink.finalize(fs, hasher, headers, http) catch {
    e => return Failed(e)
  }
  OkDone
}

///|
fn begin_ok(
  sink : DownloadSink,
  fs : &Fs,
  status : Int32,
  content_range~ : String? = None,
  content_length~ : Int64 = -1L,
) -> Unit raise {
  sink.begin(fs, status, content_range~, content_length~) catch {
    _ => fail("begin failed")
  }
}

///|

///|
/// (a) .part 存在 → offset = .part 长度；缺失 → initialOffset（resolve_offset 决策表）。
test "resolve offset: part exists -> part length else initial offset" {
  let fs = MemFs::new()
  let opts = default_download_options()
  Fs::write(fs, "t.bin" + PART_SUFFIX, bytes_of("12345"))
  assert_eq(resolve_offset(fs, Some("t.bin"), opts), 5L)
  let fs2 = MemFs::new()
  assert_eq(resolve_offset(fs2, Some("t.bin"), opts), 0L)
  assert_eq(
    resolve_offset(fs2, Some("t.bin"), { ..opts, initial_offset: 99L, }),
    99L,
  )
}

///|
/// (b)(c) 206 追加决策：Content-Range start==offset → 追加（摘要覆盖已有 + 续写）；
/// start != offset / 不可解析 → EContentRangeInvalid 硬错（不写盘）。
test "206 content-range offset verify" {
  let fs = MemFs::new()
  Fs::write(fs, "t.bin" + PART_SUFFIX, bytes_of("abcde"))
  let sink = DownloadSink::new(
    "http://x/t.bin",
    Some("t.bin"),
    default_download_options(),
  )
  let opened : Result[Int32, HttpError] = try {
    sink.begin(fs, 206, content_range=Some("bytes 5-9/10"), content_length=-1L)
    Ok(0)
  } catch {
    e => Err(e)
  }
  assert_eq(opened, Ok(0))
  assert_eq(sink.offset, 5L)
  assert_eq(sink.total, 10L)
  assert_eq(sink.part, Some("t.bin" + PART_SUFFIX))
  sink.write(fs, bytes_of("fghij"))
  sink.finish(fs) |> ignore
  assert_true(
    bytes_eq(Fs::read(fs, "t.bin" + PART_SUFFIX), bytes_of("abcdefghij")),
  )
  // start != offset → 硬错
  Fs::write(fs, "t.bin" + PART_SUFFIX, bytes_of("abcde"))
  let sink2 = DownloadSink::new(
    "http://x/t.bin",
    Some("t.bin"),
    default_download_options(),
  )
  let bad_offset : Result[Int32, HttpError] = try {
    sink2.begin(fs, 206, content_range=Some("bytes 3-9/10"), content_length=-1L)
    Ok(0)
  } catch {
    e => Err(e)
  }
  assert_eq(
    bad_offset,
    Err(EContentRangeInvalid(header="bytes 3-9/10", offset=5L)),
  )
  // 不可解析 Content-Range → 硬错
  let bad_range : Result[Int32, HttpError] = try {
    sink2.begin(fs, 206, content_range=Some("garbage"), content_length=-1L)
    Ok(0)
  } catch {
    e => Err(e)
  }
  assert_eq(bad_range, Err(EContentRangeInvalid(header="garbage", offset=5L)))
}

///|
/// (d) 200 → 整体重传：offset 归零、.part 截断重写。
test "200 full retransfer truncates part" {
  let fs = MemFs::new()
  Fs::write(fs, "t.bin" + PART_SUFFIX, bytes_of("stale-data"))
  let sink = DownloadSink::new(
    "http://x/t.bin",
    Some("t.bin"),
    default_download_options(),
  )
  begin_ok(sink, fs, 200, content_length=3L)
  assert_eq(sink.offset, 0L)
  assert_eq(sink.total, 3L)
  sink.write(fs, bytes_of("new"))
  sink.finish(fs) |> ignore
  assert_true(bytes_eq(Fs::read(fs, "t.bin" + PART_SUFFIX), bytes_of("new")))
}

///|
/// (e) 416 决策表：首次 → RetryFromScratch（.part 删除、offset 归零 from-scratch）；
/// 重试后二次 416 → CompleteNonOk（非 ok 完成，不抛）；from-scratch 后 200 正常交付。
test "416 retry-once then non-ok completion" {
  let fs = MemFs::new()
  Fs::write(fs, "t.bin" + PART_SUFFIX, bytes_of("newer-than-remote"))
  assert_eq(on_response(416, retried=false), RetryFromScratch)
  // handleDownloadResult：首次 416 删 .part 后整体重传
  Fs::delete(fs, "t.bin" + PART_SUFFIX)
  assert_false(Fs::exists(fs, "t.bin" + PART_SUFFIX))
  // 二次 416：非 ok 完成（无异常）
  assert_eq(on_response(416, retried=true), CompleteNonOk)
  // from-scratch 重试 200 → 正常交付
  let sink = DownloadSink::new(
    "http://x/t.bin",
    Some("t.bin"),
    default_download_options(),
  )
  begin_ok(sink, fs, 200, content_length=2L)
  assert_eq(sink.offset, 0L)
  sink.write(fs, bytes_of("ok"))
  sink.finish(fs) |> ignore
  assert_true(bytes_eq(Fs::read(fs, "t.bin" + PART_SUFFIX), bytes_of("ok")))
}

///|
/// 非 ok 状态 → CompleteNonOk；2xx（含 206）→ Proceed（on_response 决策表全分支）。
test "non-ok status completes without writing" {
  assert_eq(on_response(404, retried=false), CompleteNonOk)
  assert_eq(on_response(500, retried=false), CompleteNonOk)
  assert_eq(on_response(206, retried=false), Proceed)
  assert_eq(on_response(200, retried=false), Proceed)
}

///|
/// (f) 非 fileMode 直写：无 .part、无 rename 中介；校验失败目标残留已写内容、零回滚
/// （C6-013 残留语义显式声明）。
test "direct write no rollback on checksum failure" {
  let fs = MemFs::new()
  let hasher : &Hasher = MemHasher::{ salt: 7, }
  let opts = {
    ..default_download_options(),
    resume_enabled: false,
    expected_sha256: Some("nope"),
  }
  let sink = DownloadSink::new("http://x/t.bin", Some("t.bin"), opts)
  begin_ok(sink, fs, 200, content_length=3L)
  assert_eq(sink.part, None)
  sink.write(fs, bytes_of("abc"))
  sink.finish(fs) |> ignore
  let outcome = do_verify(
    sink,
    fs,
    hasher,
    Some({ algorithm: SHA256, hex: "mismatch", }),
  )
  match outcome {
    Failed(EChecksumMismatch(..)) => ()
    _ => fail("expected checksum mismatch")
  }
  // 直写零回滚：目标本体残留已写内容；无 .part 产生
  assert_true(bytes_eq(Fs::read(fs, "t.bin"), bytes_of("abc")))
  assert_false(Fs::exists(fs, "t.bin" + PART_SUFFIX))
}

///|
/// 续传关闭 + 目标文件形 → 仍直写（resume=false → isFileMode=false 投影）。
test "resume disabled falls back to direct write" {
  let fs = MemFs::new()
  let opts = { ..default_download_options(), resume_enabled: false, }
  assert_false(is_file_mode(Some("t.bin"), opts))
  let sink = DownloadSink::new("http://x/t.bin", Some("t.bin"), opts)
  begin_ok(sink, fs, 200, content_length=2L)
  assert_eq(sink.part, None)
  sink.write(fs, bytes_of("zz"))
  sink.finish(fs) |> ignore
  assert_true(bytes_eq(Fs::read(fs, "t.bin"), bytes_of("zz")))
}

///|
/// (g) finish 总数对账：offset + 已写 != total → ESizeMismatch（上游 throw → raise 投影）。
test "finish total mismatch raises" {
  let fs = MemFs::new()
  Fs::write(fs, "t.bin" + PART_SUFFIX, bytes_of("abcde"))
  let sink = DownloadSink::new(
    "http://x/t.bin",
    Some("t.bin"),
    default_download_options(),
  )
  begin_ok(
    sink,
    fs,
    206,
    content_range=Some("bytes 5-20/30"),
    content_length=-1L,
  )
  sink.write(fs, bytes_of("xxxxx"))
  let outcome = do_finish(sink, fs)
  match outcome {
    Failed(ESizeMismatch(expected_total=total, received~)) => {
      assert_eq(total, 30L)
      assert_eq(received, 10L)
    }
    _ => fail("expected size mismatch")
  }
}

///|
/// requireChecksum=true 且无校验来源 → ENoChecksum（ERR_HTTP_DOWNLOAD_NO_CHECKSUM 投影）。
test "require checksum with no source raises no-checksum" {
  let fs = MemFs::new()
  let hasher : &Hasher = MemHasher::{ salt: 1, }
  let http = MemHttp::new()
  let opts = { ..default_download_options(), require_checksum: true, }
  let sink = DownloadSink::new("http://x/t.bin", Some("t.bin"), opts)
  begin_ok(sink, fs, 200, content_length=3L)
  sink.write(fs, bytes_of("abc"))
  sink.finish(fs) |> ignore
  let outcome = do_finalize(sink, fs, hasher, [], http)
  match outcome {
    Failed(ENoChecksum) => ()
    _ => fail("expected no-checksum error")
  }
}

///|
/// 五层校验优先级链逐层（INV-T4 / resolveExpectedChecksum 逐层投影）：
/// expectedSha256 > x-content-sha256 > x-amz(base64 兼容) > expectedSha1 > sidecar。
test "checksum five-tier priority chain" {
  let opts_base = default_download_options()
  let h256 : Array[(String, String)] = [
    (
      "x-content-sha256", "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    ),
  ]
  let sidecar_token = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  let sidecar : String? = Some(sidecar_token + "  f.bin")
  // L1：显式 expectedSha256 最优先
  let o1 = {
    ..opts_base,
    expected_sha256: Some(
      "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
    ),
  }
  assert_eq(
    resolve_expected_checksum(o1, h256, sidecar),
    Some({
      algorithm: SHA256,
      hex: "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    }),
  )
  // L2：x-content-sha256
  assert_eq(
    resolve_expected_checksum(opts_base, h256, sidecar),
    Some({
      algorithm: SHA256,
      hex: "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    }),
  )
  // L3：x-amz 兼容来源（hex 形态小写归一）
  let amz_hex : Array[(String, String)] = [
    (
      "x-amz-checksum-sha256", "ABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCDABCD",
    ),
  ]
  assert_eq(
    resolve_expected_checksum(opts_base, amz_hex, sidecar),
    Some({
      algorithm: SHA256,
      hex: "abcdabcdabcdabcdabcdabcdabcdabcdabcdabcdabcdabcdabcdabcdabcdabcd",
    }),
  )
  // L4：expectedSha1（无 SHA-256 来源时；且压过 sidecar）
  let o4 = {
    ..opts_base,
    expected_sha1: Some("0123456789012345678901234567890123456789"),
  }
  assert_eq(
    resolve_expected_checksum(o4, [], sidecar),
    Some({ algorithm: SHA1, hex: "0123456789012345678901234567890123456789", }),
  )
  // L3 压 L4：expectedSha1 不敌 x-amz
  assert_true(
    match resolve_expected_checksum(o4, amz_hex, sidecar) {
      Some(e) => e.algorithm == SHA256
      None => false
    },
  )
  // L5：sidecar 兜底（len64 token → SHA-256）
  assert_eq(
    resolve_expected_checksum(opts_base, [], sidecar),
    Some({ algorithm: SHA256, hex: sidecar_token, }),
  )
  // 无任何来源 → None
  assert_eq(resolve_expected_checksum(opts_base, [], None), None)
}

///|
/// x-amz base64 兼容：len-44 base64 → 32 字节 → hex（normalize_hex；hex 编码复用
/// nop-codec/prims）。
test "x-amz base64 to hex normalization" {
  let base64 = "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8="
  assert_eq(base64.length(), 44)
  assert_eq(
    normalize_hex(base64),
    "000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
  )
  // 非 base64 形态 len-44 → 按小写原值
  assert_eq(
    normalize_hex("zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz"),
    "zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz",
  )
  // hex len-64 → 小写
  assert_eq(
    normalize_hex(
      "ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789",
    ),
    "abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789",
  )
}

///|
/// sidecar 判型：首 token len64 → SHA-256、len40 → SHA-1（Maven/Node 风格 "<hex>  <file>"）。
test "sidecar token type detection" {
  let sha256_token = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  let sha1_token = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
  assert_eq(
    resolve_expected_checksum(
      default_download_options(),
      [],
      Some(sha256_token + "  f.bin"),
    ),
    Some({ algorithm: SHA256, hex: sha256_token, }),
  )
  assert_eq(
    resolve_expected_checksum(
      default_download_options(),
      [],
      Some(sha1_token + "  f.bin"),
    ),
    Some({ algorithm: SHA1, hex: sha1_token, }),
  )
  // 非法长度 token → 无来源
  assert_eq(
    resolve_expected_checksum(
      default_download_options(),
      [],
      Some("abc  f.bin"),
    ),
    None,
  )
}

///|
/// sidecar 跳过规则：显式/header 校验存在 → 不探测；fetchSidecarChecksum=false → 不探测；
/// 默认且无来源 → 探测。
test "sidecar skip rules" {
  let opts = default_download_options()
  assert_true(should_fetch_sidecar(opts, []))
  assert_false(should_fetch_sidecar(opts, [("x-content-sha256", "aa")]))
  assert_false(should_fetch_sidecar(opts, [("x-amz-checksum-sha256", "aa")]))
  assert_false(
    should_fetch_sidecar({ ..opts, expected_sha256: Some("aa"), }, []),
  )
  assert_false(
    should_fetch_sidecar({ ..opts, fetch_sidecar_checksum: false, }, []),
  )
}

///|
/// 原子 rename 语义（C3-005）：校验失败 → 删 .part 且目标不动；expected==null → 仍 rename
/// REPLACE_EXISTING 覆盖旧目标。
test "atomic rename semantics C3-005" {
  let fs = MemFs::new()
  let hasher : &Hasher = MemHasher::{ salt: 3, }
  Fs::write(fs, "t.bin", bytes_of("old"))
  // 失败路径：.part 删除、目标保持旧内容
  let sink = DownloadSink::new(
    "http://x/t.bin",
    Some("t.bin"),
    default_download_options(),
  )
  begin_ok(sink, fs, 200, content_length=3L)
  sink.write(fs, bytes_of("new"))
  sink.finish(fs) |> ignore
  let outcome = do_verify(
    sink,
    fs,
    hasher,
    Some({ algorithm: SHA256, hex: "bad", }),
  )
  match outcome {
    Failed(EChecksumMismatch(algorithm~, ..)) => assert_eq(algorithm, SHA256)
    _ => fail("expected mismatch")
  }
  assert_false(Fs::exists(fs, "t.bin" + PART_SUFFIX))
  assert_true(bytes_eq(Fs::read(fs, "t.bin"), bytes_of("old")))
  // C3-005 成功路径：expected==null 仅豁免校验、不豁免 rename
  Fs::write(fs, "t.bin" + PART_SUFFIX, bytes_of("fresh"))
  let sink2 = DownloadSink::new(
    "http://x/t.bin",
    Some("t.bin"),
    default_download_options(),
  )
  sink2.offset = 0L
  sink2.data = bytes_of("fresh")
  sink2.part = Some("t.bin" + PART_SUFFIX)
  sink2.file_mode = true
  sink2.verify_and_rename(fs, hasher, None) |> ignore
  assert_false(Fs::exists(fs, "t.bin" + PART_SUFFIX))
  assert_true(bytes_eq(Fs::read(fs, "t.bin"), bytes_of("fresh")))
}

///|
/// 端到端续传全链：206 追加 + 全量摘要校验（hasher stub 向量一致）+ rename 交付 + sidecar
/// 探测顺序（.sha256 命中）。摘要覆盖"已有 + 续写"（prime 语义）。
test "end-to-end resume with sidecar checksum" {
  let fs = MemFs::new()
  let hasher = MemHasher::{ salt: 11, }
  let http = MemHttp::new()
  let full = bytes_of("abcdefghij")
  http.sidecars["http://x/t.bin.sha256"] = fake_digest(full, 64, 11 ^ 0x5A5A) +
    "  t.bin"
  Fs::write(fs, "t.bin" + PART_SUFFIX, bytes_of("abcde"))
  let sink = DownloadSink::new(
    "http://x/t.bin",
    Some("t.bin"),
    default_download_options(),
  )
  begin_ok(
    sink,
    fs,
    206,
    content_range=Some("bytes 5-9/10"),
    content_length=-1L,
  )
  sink.write(fs, bytes_of("fghij"))
  sink.finish(fs) |> ignore
  sink.finalize(fs, hasher, [], http) |> ignore
  assert_false(Fs::exists(fs, "t.bin" + PART_SUFFIX))
  assert_true(bytes_eq(Fs::read(fs, "t.bin"), full))
  assert_eq(http.fetched, 1)
}
