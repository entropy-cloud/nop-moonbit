/// validate 通道外部契约投影（上游 KernelCliValidateCommand.java:42/45 逐文件
/// [OK]/[FAIL] 打印 + :58/:61 `Validation completed:` summary 两形态 +
/// CoreErrors.java:382 nop.err.core.component.unknown-model-file-type——探针 HEAD
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045 钉；suite 契约 =
/// drivers/dsl/xdef.md §b 信封 `{exitCode, files:[{file,status}...], summary}` +
/// xdsl.md §a channel-gap 冻结口径）。纯契约面——不 import nop-compat。

///|
/// 逐文件 status 词汇（上游 stdout `[OK]`/`[FAIL]` + 契约词汇 [ERROR]，
/// xdef.md §b）。
pub(all) enum ValidateFileStatus {
  StatusOk
  StatusFail
  StatusError
}

///|
/// status → 通道打印词形（KernelCliValidateCommand.java:42 `[OK] ` / :45 前缀
/// `[FAIL] `）。
pub fn ValidateFileStatus::to_text(self : ValidateFileStatus) -> String {
  match self {
    ValidateFileStatus::StatusOk => "[OK]"
    ValidateFileStatus::StatusFail => "[FAIL]"
    ValidateFileStatus::StatusError => "[ERROR]"
  }
}

///|
/// 逐文件结果（信封 `files` 元素；file 归一为 case 相对路径——前缀剥离归
/// 调用方输入面）。
pub(all) struct ValidateFileResult {
  file : String
  status : ValidateFileStatus
}

///|
/// 信封结构（xdef.md §b：`{exitCode, files:[{file,status}...], summary}`，
/// json-normalized 对照面）。
pub(all) struct ValidateResult {
  exit_code : Int32
  files : Array[ValidateFileResult]
  summary : String
}

///|
/// summary 全过形态（KernelCliValidateCommand.java:58 逐字面）。
pub fn validate_summary_all(count : Int32) -> String {
  "Validation completed: All " + int_str(count) + " file(s) passed."
}

///|
/// summary 失败计数形态（KernelCliValidateCommand.java:61 逐字面）。
pub fn validate_summary_failed(failed : Int32, count : Int32) -> String {
  "Validation completed: " +
  int_str(failed) +
  " of " +
  int_str(count) +
  " file(s) failed."
}

///|
/// 拒绝形态（xdef.md §b 两类 + CoreErrors.java:382 未注册模型类型）：
/// FormatError = 非 XML/词法错误（XNode parse 失败）；UnknownBase =
/// x:schema/x:extends 指向不存在的元模型；UnknownModelFileType = kernel-cli
/// 未注册的模型文件类型（xdsl.md §a channel-gap 冻结面）。
pub(all) enum ValidateRejection {
  FormatError(String)
  UnknownBase(String, String)
  UnknownModelFileType(String, String)
}

///|
/// 未注册模型文件类型错误码（CoreErrors.java:382 逐字面——i18n en:246/
/// zh-CN:340 文本渲染 = 宿主）。
pub const ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE : String = "nop.err.core.component.unknown-model-file-type"

///|
/// 拒绝码面：仅 UnknownModelFileType 有上游钉定错误码；两类格式/base 拒绝在
/// 上游走日志框架（LOG.error）不入结构化结果（xdef.md §b「错误详情走日志
/// 不入 expected」）→ None。
pub fn ValidateRejection::error_code(self : ValidateRejection) -> String? {
  match self {
    ValidateRejection::FormatError(_) => None
    ValidateRejection::UnknownBase(_, _) => None
    ValidateRejection::UnknownModelFileType(_, _) =>
      Some(ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE)
  }
}

///|
/// 拒绝 → 逐文件 status（所有拒绝形态均为 [FAIL]——上游 catch 臂统一打印）。
pub fn ValidateRejection::to_status(
  self : ValidateRejection,
) -> ValidateFileStatus {
  match self {
    ValidateRejection::FormatError(_) => ValidateFileStatus::StatusFail
    ValidateRejection::UnknownBase(_, _) => ValidateFileStatus::StatusFail
    ValidateRejection::UnknownModelFileType(_, _) =>
      ValidateFileStatus::StatusFail
  }
}

///|
/// 文件类型后缀（上游 StringHelper.fileType 面：basename 内最后两个 dot
/// 组成的两段后缀——`a.orm.xml` → `orm.xml`、`x.a.b.xml` → `b.xml`；单
/// dot 名取最后 dot 后段（`run.xwf` → `xwf`）；文件名首字符即 '.'（
/// `.xdef`）时取其后段；无 '.' 或 '.' 仅在目录段 → 空串。逐字对齐
/// oracle `nop-kernel/nop-commons .../util/StringHelper.java` fileType
/// body 的 lastIndexOf('/')/lastIndexOf('.')/lastIndexOf('.', pos2-1)
/// 三点算法（WI11 F-1 收敛，语义探针表见 WI11 计划）。
pub fn model_file_type(path : String) -> String {
  let mut pos = -1
  let mut i = 0
  for ch in path {
    if ch == '/' {
      pos = i
    }
    i = i + 1
  }
  if pos < 0 {
    pos = 0
  }
  let mut pos2 = -1
  let mut i = 0
  for ch in path {
    if ch == '.' {
      pos2 = i
    }
    i = i + 1
  }
  if pos2 < pos {
    return ""
  }
  if pos2 == 0 {
    return substring_from(path, pos2 + 1)
  }
  let mut pos3 = -1
  let mut i = 0
  for ch in path {
    if i < pos2 && ch == '.' {
      pos3 = i
    }
    i = i + 1
  }
  if pos3 < pos {
    substring_from(path, pos2 + 1)
  } else {
    substring_from(path, pos3 + 1)
  }
}

///|
/// 单文件校验结果（load 注入契约：模型装载链的 MoonBit 声明面——成功 Unit、
/// 失败 typed 拒绝）。
pub(all) enum ValidateOutcome {
  OutOk
  OutReject(ValidateRejection)
}

///|
/// validate 通道投影（KernelCliValidateCommand.call :38-65 全流程）：未注册
/// 模型文件类型先拒（不进装载链——上游 ResourceComponentManager 未注册类型
/// 即抛）；逐文件 status 收集；exitCode 0/1；summary 两形态。多文件混合
/// OK+FAIL 属正常外部输出（xdef.md §b）。
pub fn validate_channel(
  files~ : Array[String],
  registered_types~ : Array[String],
  load~ : (String) -> ValidateOutcome,
) -> ValidateResult {
  let results : Array[ValidateFileResult] = []
  let mut error_count = 0
  for file in files {
    let file_type = model_file_type(file)
    let mut registered = false
    for t in registered_types {
      if t == file_type {
        registered = true
        break
      }
    }
    let outcome : ValidateOutcome = if registered {
      load(file)
    } else {
      OutReject(UnknownModelFileType(file, file_type))
    }
    match outcome {
      ValidateOutcome::OutOk =>
        results.push({ file, status: ValidateFileStatus::StatusOk, })
      ValidateOutcome::OutReject(rejection) => {
        error_count = error_count + 1
        let _ = rejection
        results.push({ file, status: rejection.to_status(), })
      }
    }
  }
  let summary = if error_count == 0 {
    validate_summary_all(files.length())
  } else {
    validate_summary_failed(error_count, files.length())
  }
  let exit_code = if error_count == 0 { 0 } else { 1 }
  { exit_code, files: results, summary, }
}
