/// 拒绝契约投影（WI1 增量④）——上游探针锚 @5b0e96ca2489a6df411fd9bd87d782e1d67149e2：
/// nop-core-framework/nop-config/src/main/java/io/nop/config/ConfigErrors.java:23-48
/// （nop.err.config.* 五码面）；nop-kernel/nop-api-core/src/main/java/io/nop/api/core/
/// ApiErrors.java:104（`nop.err.api.config.var-convert-to-type-fail`——配置值类型转换
/// 失败统一码）。惰性读取 vs boot 失败运行时拒绝形态冻结于
/// nop-compat/suite/drivers/config/bootstrap.md:57-65：
///   - `error-invalid-boolean-boot-fail`：boot 装配期检查（BootEager）→ boot 失败，
///     确定性签名 = var-convert-to-type-fail（Boolean）；
///   - `error-invalid-integer-runtime`：boot 成功、探针运行时才拒绝（RuntimeLazy），
///     同一错误码 + 运行时消息形态（Integer）。

///|
/// ConfigErrors.java:23-48 错误码面（码字符串契约投影）。
pub const ERR_CONFIG_INVALID_CONFIG_BEAN_NAME : String = "nop.err.config.invalid-config-bean-name"

///|
pub const ERR_CONFIG_MISSING_BOOTSTRAP_FILE : String = "nop.err.config.missing-bootstrap-file"

///|
pub const ERR_CONFIG_VALUE_NOT_ALLOW_LIST : String = "nop.err.config.value-not-allow-list"

///|
pub const ERR_CONFIG_MISSING_APPLICATION_NAME : String = "nop.err.config.missing-application-name"

///|
pub const ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED : String = "nop.err.config.value-type-not-same-as-defined"

///|
/// ApiErrors.java:104（配置值类型转换失败统一码；boot-fail 与运行时拒绝共用）。
pub const ERR_API_CONFIG_VAR_CONVERT_TO_TYPE_FAIL : String = "nop.err.api.config.var-convert-to-type-fail"

///|
/// 拒绝时机面（bootstrap.md:57-65）：BootEager = boot 装配期检查（非法 → boot 失败）；
/// RuntimeLazy = 惰性读取、探针运行时才拒绝。
pub(all) enum ConfigRejectionPhase {
  BootEager
  RuntimeLazy
}

///|
/// 类型化配置变量契约：key + 上游目标类型名（Boolean/Integer…）+ 拒绝时机。
pub(all) struct TypedConfigVar {
  key : String
  type_name : String
  phase : ConfigRejectionPhase
}

///|
pub fn TypedConfigVar::new(
  key : String,
  type_name : String,
  phase : ConfigRejectionPhase,
) -> TypedConfigVar {
  { key, type_name, phase, }
}

///|
pub fn TypedConfigVar::key(self : TypedConfigVar) -> String {
  self.key
}

///|
pub fn TypedConfigVar::type_name(self : TypedConfigVar) -> String {
  self.type_name
}

///|
pub fn TypedConfigVar::phase(self : TypedConfigVar) -> ConfigRejectionPhase {
  self.phase
}

///|
/// 一次拒绝：错误码 + 变量 + 目标类型 + 原始值 + 时机。
pub(all) struct ConfigRejection {
  code : String
  key : String
  type_name : String
  raw : String
  phase : ConfigRejectionPhase
}

///|
pub fn ConfigRejection::code(self : ConfigRejection) -> String {
  self.code
}

///|
pub fn ConfigRejection::key(self : ConfigRejection) -> String {
  self.key
}

///|
pub fn ConfigRejection::type_name(self : ConfigRejection) -> String {
  self.type_name
}

///|
pub fn ConfigRejection::raw(self : ConfigRejection) -> String {
  self.raw
}

///|
pub fn ConfigRejection::phase(self : ConfigRejection) -> ConfigRejectionPhase {
  self.phase
}

///|
/// 运行时拒绝消息形态（上游配置值类型转换失败消息投影，与 bootstrap.md:57-65 的
/// `error-invalid-integer-runtime` 快照同形）：
/// `配置项(<key>)类型转换失败：值=<raw>,目标类型=<type_name>`。
pub fn ConfigRejection::message(self : ConfigRejection) -> String {
  "配置项(\{self.key})类型转换失败：值=\{self.raw},目标类型=\{self.type_name}"
}

///|
fn int_lexeme_ok(raw : String) -> Bool {
  let chars = string_to_chars(raw)
  let n = chars.length()
  if n == 0 {
    return false
  }
  let mut i = 0
  if chars[0] == '+' || chars[0] == '-' {
    i = 1
  }
  if i >= n {
    return false
  }
  for j in i..<n {
    if !ascii_char_is_digit(chars[j]) {
      return false
    }
  }
  true
}

///|
fn boolean_lexeme_ok(raw : String) -> Bool {
  let mut lower = ""
  for ch in raw {
    lower = lower + ascii_char_lower(ch).to_string()
  }
  lower == "true" || lower == "false"
}

///|
/// 类型检查（DefaultConfigValueEnhancer.java:79 ConvertHelper.convertTo 投影子集：
/// Boolean = true/false 大小写不敏感；Integer = 可选符号 + 纯数字；其余类型不在
/// 投影面，不拒绝）。非法 → ConfigRejection（码 = var-convert-to-type-fail）。
pub fn TypedConfigVar::check(
  self : TypedConfigVar,
  raw : String,
) -> ConfigRejection? {
  let ok = match self.type_name {
    "Boolean" => boolean_lexeme_ok(raw)
    "Integer" => int_lexeme_ok(raw)
    _ => true
  }
  if ok {
    None
  } else {
    Some({
      code: ERR_API_CONFIG_VAR_CONVERT_TO_TYPE_FAIL,
      key: self.key,
      type_name: self.type_name,
      raw,
      phase: self.phase,
    })
  }
}

///|
/// boot 装配期拒绝检查（bootstrap.md:57-65 boot-fail 形态）：仅 BootEager 变量在
/// boot 期解析并检查；RuntimeLazy 变量 boot 期不读（惰性读取契约），不在此拒绝。
/// resolve = 注入的生效值解析闭包（env > sysprops > bootstrap.yaml 优先级由调用方
/// 装配，见 assemble_base_composite）。
pub fn boot_rejections(
  specs : Array[TypedConfigVar],
  resolve : (String) -> String?,
) -> Array[ConfigRejection] {
  let ret : Array[ConfigRejection] = []
  for spec in specs {
    if !(spec.phase is BootEager) {
      continue
    }
    match resolve(spec.key) {
      Some(raw) =>
        match spec.check(raw) {
          Some(rej) => ret.push(rej)
          None => ()
        }
      None => ()
    }
  }
  ret
}

///|
/// 运行时拒绝检查（bootstrap.md:57-65 惰性读取形态）：RuntimeLazy 变量在探针
/// 运行时才解析检查（boot 成功后的运行时拒绝面）。
pub fn runtime_rejection(
  spec : TypedConfigVar,
  raw : String,
) -> ConfigRejection? {
  if !(spec.phase is RuntimeLazy) {
    return None
  }
  spec.check(raw)
}
