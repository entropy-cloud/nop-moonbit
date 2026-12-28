/// sink.mbt：下载落盘状态机（FileDownloadSink 投影）+ 响应决策表（handleDownloadResult
/// / doDownloadAsync offset 组装投影）。INV-T3/T4/T5 载体。

///|
/// 2xx 判定（HttpHelper.isOk 投影）。
pub fn is_ok(status : Int32) -> Bool {
  status >= 200 && status < 300
}

///|
/// 响应到达后的动作决策（ApacheHttpClient#handleDownloadResult 416/非 ok 分支投影）：
/// 416 首次 → RetryFromScratch（删 .part + offset 归零重试一次）；416 重试后 →
/// CompleteNonOk（二次 416 非 ok 完成，不抛）；非 ok → CompleteNonOk；2xx → Proceed。
#derive(Eq, @debug.Debug)
pub enum ResponseAction {
  RetryFromScratch
  Proceed
  CompleteNonOk
}

///|
pub fn on_response(status : Int32, retried~ : Bool = false) -> ResponseAction {
  if status == 416 {
    if !retried {
      RetryFromScratch
    } else {
      CompleteNonOk
    }
  } else if is_ok(status) {
    Proceed
  } else {
    CompleteNonOk
  }
}

///|
/// begin 决策落形：续传偏移 / 已知总长 / 落盘形态。
#derive(Eq, @debug.Debug)
pub enum SinkMode {
  /// 206：追加 .part（digest 覆盖已有 + 续写）
  AppendPart
  /// 200/其它 2xx：整体重传，截断 .part
  TruncatePart
  /// 非 fileMode / 未启用续传：直写目标本体，零回滚（C6-013 残留语义）
  DirectWrite
}

///|
/// begin 决策落形（offset / total / mode 三元组）。
#derive(Eq, @debug.Debug)
pub(all) struct DownloadBegin {
  offset : Int64
  total : Int64
  mode : SinkMode
}

///|
/// fileMode 判定（FileDownloadSink.isFileMode 投影）：目标为文件形且启用续传。
pub fn is_file_mode(target : String?, options : DownloadOptions) -> Bool {
  target is Some(_) && options.resume_enabled
}

///|
/// 续传起始偏移（doDownloadAsync offset 组装投影）：.part 存在 → .part 长度，
/// 否则 initialOffset。
pub fn resolve_offset(
  fs : &Fs,
  target : String?,
  options : DownloadOptions,
) -> Int64 {
  if is_file_mode(target, options) {
    let part = part_file_of(target.unwrap())
    if fs.exists(part) {
      return fs.size(part)
    }
  }
  options.initial_offset
}

///|
/// begin 决策表（FileDownloadSink#begin + doDownloadAsync 投影）：
/// 206 → Content-Range 解析失败或 start != offset → EContentRangeInvalid 硬错；
/// 206 → offset 保持 + AppendPart；其余 2xx → offset 归零 + 整体重传；
/// 非 fileMode → DirectWrite（offset 恒 0）。状态不 ok 时调用方不进入本决策。
pub fn plan_begin(
  fs : &Fs,
  target : String?,
  options : DownloadOptions,
  status : Int32,
  content_range : String?,
  content_length : Int64,
) -> DownloadBegin raise HttpError {
  let mut offset = resolve_offset(fs, target, options)
  let mut total : Int64 = -1L
  if status == 206 {
    let header_text = match content_range {
      Some(s) => s
      None => ""
    }
    match parse_content_range(content_range) {
      Some((start, total_bytes)) =>
        if start != offset {
          raise EContentRangeInvalid(header=header_text, offset~)
        } else {
          total = total_bytes
        }
      None => raise EContentRangeInvalid(header=header_text, offset~)
    }
  } else {
    offset = 0L
    total = content_length
  }
  let mode = if is_file_mode(target, options) {
    if status == 206 {
      AppendPart
    } else {
      TruncatePart
    }
  } else {
    offset = 0L
    DirectWrite
  }
  { offset, total, mode, }
}

///|
/// 下载落盘状态机（FileDownloadSink 投影）：纯字节累积 + 注入 Fs 物化。
/// 摘要覆盖"已有 + 续写"全部字节（等价上游 primeDigestFromFile 预热 + 流式 update）。
pub(all) struct DownloadSink {
  /// 请求 URL（sidecar 探测基底）
  url : String
  /// 目标文件（None = 非文件形态 → 无落盘收尾）
  target : String?
  options : DownloadOptions
  mut part : String?
  mut offset : Int64
  mut total : Int64
  mut file_mode : Bool
  mut bytes_written : Int64
  /// 累积全量字节（prime + 新写入；摘要与校验基底）
  mut data : FixedArray[Byte]
  /// 已物化到 Fs 的长度（append 增量基线）
  mut persisted_len : Int64
  mut started : Bool
}

///|
fn empty_bytes() -> FixedArray[Byte] {
  FixedArray::make(0, b'\x00')
}

///|
fn concat_bytes(a : FixedArray[Byte], b : FixedArray[Byte]) -> FixedArray[Byte] {
  let out = FixedArray::make(a.length() + b.length(), b'\x00')
  for i in 0..<a.length() {
    out[i] = a[i]
  }
  for j in 0..<b.length() {
    out[a.length() + j] = b[j]
  }
  out
}

///|
fn slice_bytes(a : FixedArray[Byte], from : Int64) -> FixedArray[Byte] {
  if from >= a.length().to_int64() {
    return empty_bytes()
  }
  let start = from.to_int()
  let out = FixedArray::make(a.length() - start, b'\x00')
  for i in 0..<out.length() {
    out[i] = a[start + i]
  }
  out
}

///|
/// 构造（FileDownloadSink 构造投影：调用方先以 default_download_options 兜 null）。
pub fn DownloadSink::new(
  url : String,
  target : String?,
  options : DownloadOptions,
) -> DownloadSink {
  {
    url,
    target,
    options,
    part: None,
    offset: 0L,
    total: -1L,
    file_mode: false,
    bytes_written: 0L,
    data: empty_bytes(),
    persisted_len: 0L,
    started: false,
  }
}

///|
/// 按响应状态打开输出（FileDownloadSink#begin 投影）。416/非 ok 不进入本方法
/// （on_response 决策先行）；206 硬错不写盘。
pub fn DownloadSink::begin(
  self : DownloadSink,
  fs : &Fs,
  status : Int32,
  content_range~ : String? = None,
  content_length~ : Int64 = -1L,
) -> Unit raise HttpError {
  let plan = plan_begin(
    fs,
    self.target,
    self.options,
    status,
    content_range,
    content_length,
  )
  self.offset = plan.offset
  self.total = plan.total
  self.file_mode = is_file_mode(self.target, self.options)
  match plan.mode {
    AppendPart => {
      let part = part_file_of(self.target.unwrap())
      self.part = Some(part)
      // prime：重读本地已有数据，摘要覆盖全部字节
      self.data = fs.read(part)
      self.persisted_len = self.data.length().to_int64()
    }
    TruncatePart => {
      let part = part_file_of(self.target.unwrap())
      self.part = Some(part)
      fs.write(part, empty_bytes())
      self.data = empty_bytes()
      self.persisted_len = 0L
    }
    DirectWrite => {
      // 4.3-C6-013：直写目标本体，无临时名中介——中途失败零回滚
      self.part = None
      self.data = empty_bytes()
      self.persisted_len = 0L
    }
  }
  self.started = true
}

///|
/// 写入 + 物化增量（FileDownloadSink#write 投影；fs 注入，非直接 IO）。
pub fn DownloadSink::write(
  self : DownloadSink,
  fs : &Fs,
  chunk : FixedArray[Byte],
) -> Unit raise HttpError {
  if !self.started {
    raise EUploadInputFile(msg="sink not started")
  }
  self.data = concat_bytes(self.data, chunk)
  self.bytes_written = self.bytes_written + chunk.length().to_int64()
  self.persist(fs)
}

///|
fn DownloadSink::persist(self : DownloadSink, fs : &Fs) -> Unit {
  match self.part {
    Some(part) =>
      if self.file_mode {
        if self.offset > 0L && self.persisted_len > 0L {
          fs.append(part, slice_bytes(self.data, self.persisted_len))
        } else {
          fs.write(part, self.data)
        }
        self.persisted_len = self.data.length().to_int64()
      }
    None =>
      // 直写形态：数据直入目标文件本体（零回滚面）
      match self.target {
        Some(target) => fs.write(target, self.data)
        None => ()
      }
  }
}

///|
/// 流结束对账（FileDownloadSink#finish 投影）：已知总数且 offset + 已写 != 总数 →
/// ESizeMismatch（上游 throw → MoonBit raise 显式投影）。
pub fn DownloadSink::finish(
  self : DownloadSink,
  fs : &Fs,
) -> Unit raise HttpError {
  self.persist(fs)
  if self.total > 0L && self.offset + self.bytes_written != self.total {
    raise ESizeMismatch(
      expected_total=self.total,
      received=self.offset + self.bytes_written,
    )
  }
}

///|
/// 校验 + .part 原子改名（FileDownloadSink#verifyAndRename 投影，INV-T5/C3-005）：
/// expected 非 null 且不符 → 删 .part + EChecksumMismatch（损坏数据不能作为续传基底）；
/// expected == null 仅豁免校验、不豁免落盘收尾——仍 rename（REPLACE_EXISTING）；
/// 直写形态（part == None）只校验不回滚（C6-013）。
pub fn DownloadSink::verify_and_rename(
  self : DownloadSink,
  fs : &Fs,
  hasher : &Hasher,
  expected : ExpectedChecksum?,
) -> Unit raise HttpError {
  match expected {
    Some(exp) => {
      let actual = if exp.algorithm == SHA1 {
        hasher.sha1_hex(self.data)
      } else {
        hasher.sha256_hex(self.data)
      }
      if exp.hex != actual.to_lower() {
        match self.part {
          Some(part) => fs.delete(part)
          None => ()
        }
        raise EChecksumMismatch(
          algorithm=exp.algorithm,
          expected=exp.hex,
          actual~,
        )
      }
    }
    None => ()
  }
  match self.part {
    Some(part) =>
      match self.target {
        Some(target) => fs.rename(part, target)
        None => ()
      }
    None => ()
  }
}

///|
/// 下载统一收尾（ApacheHttpClient#handleDownloadResult 投影）：sidecar 探测跳过规则
/// （INV-T4）+ requireChecksum 无来源 → ENoChecksum + verify_and_rename。
pub fn DownloadSink::finalize(
  self : DownloadSink,
  fs : &Fs,
  hasher : &Hasher,
  headers : Array[(String, String)],
  http : &HttpSend,
) -> Unit raise HttpError {
  let sidecar_text : String? = if should_fetch_sidecar(self.options, headers) {
    // 探测顺序 {url}.sha256 → {url}.sha1（fetchSidecarChecksum 投影；探测失败不阻断）
    match http.fetch_text(sidecar_url(self.url, SHA256)) {
      Some(t) => Some(t)
      None => http.fetch_text(sidecar_url(self.url, SHA1))
    }
  } else {
    None
  }
  let expected = resolve_expected_checksum(self.options, headers, sidecar_text)
  if expected is None && self.options.require_checksum {
    raise ENoChecksum
  }
  self.verify_and_rename(fs, hasher, expected)
}
