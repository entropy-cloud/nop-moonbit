/// enhance 包：值增强移植（上游探针锚：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
/// /nop-core-framework/nop-config/src/main/java/io/nop/config/ 下
/// enhancer/{IConfigValueEnhancer,DefaultConfigValueEnhancer}.java +
/// expr/ConfigExpressionResolver.java 逐文件核实，ISS-0045）。
///
/// 本 WI 子集钉定（Draft Review 约束④）：
/// - ${prop[:default]} 占位符解析（ConfigExpressionResolver 的
///   `\$\{name(:default)?\}` 模式 + MAX_DEPTH=10 + resolving 环检测 +
///   递归嵌套引用 + 解析后整体重扫（`!resolved.equals(value)` 守卫））。
/// - 平凡类型转换（Int/Bool/String/Double→VDec 值域——上游
///   ConvertHelper.convertTo 的最小投影；Value 域无 f64，Double→VDec
///   为 nop 平台数值收敛约定）。
/// - @switch: 前缀 → 上游 SwitchValue 条件开关模型 = Deferred（显式报错）。
/// - @sec: 前缀 → 注入 TextCipher 契约（cipher 缺失 = 显式报错；
///   真实解密 = 宿主降级）。

///|
/// 配置提供面契约（上游 IConfigProvider.getConfigValue(name, null) 投影）：
/// 占位符解析时的属性查找出口。
pub(open) trait ConfigProviderFace {
  fn get_config_value(Self, String) -> @value.Value?
}

///|
/// Map 背书 provider（测试与最小装配面）。
pub struct MapProvider {
  values : Map[String, @value.Value]
}

///|
pub fn MapProvider::new(values : Map[String, @value.Value]) -> MapProvider {
  { values, }
}

///|
pub impl ConfigProviderFace for MapProvider with fn get_config_value(
  self : MapProvider,
  name : String,
) -> @value.Value? {
  self.values.get(name)
}

///|
/// 注入解密契约（上游 io.nop.commons.crypto.ITextCipher 投影）：
/// @sec: 前缀值经 decrypt 还原。真实密钥/算法 = 宿主面。
pub(open) trait TextCipher {
  fn decrypt(Self, String) -> String
}

///|
/// 目标类型面（上游 ConvertHelper.convertTo(targetClass) 的平凡子集投影）。
/// TDouble → VDec（Value 域数值收敛约定：小数语义入 VDec）。
pub(all) enum TargetType {
  TString
  TBool
  TInt
  TDouble
}

///|
/// ERR_CONFIG_EXPR/ERR_CONFIG_VALUE 族最小错误域。
pub(all) suberror EnhanceError {
  EUnresolved(String)
  ECircular(String)
  EBadConvert(String, String)
  ESwitchDeferred(String)
  ECipherUnavailable(String)
}

///|
/// DefaultConfigValueEnhancer 移植（上游 enhancer/DefaultConfigValueEnhancer.java）：
/// strict 对应 ConfigExpressionResolver 构造参（上游 DefaultConfigValueEnhancer
/// 以 strict=false 构造——未解析占位符保留原文；strict=true 显式报错）。
pub struct DefaultConfigValueEnhancer {
  cipher : &TextCipher?
  strict : Bool
}

///|
pub fn DefaultConfigValueEnhancer::new(
  cipher : &TextCipher?,
  strict~ : Bool = false,
) -> DefaultConfigValueEnhancer {
  { cipher, strict, }
}

///|
/// IConfigValueEnhancer 双方法面移植：
/// enhance = 旧接口（不支持表达式解析——上游 javadoc 钉定）；
/// enhance_with = 带 configProvider 的表达式解析路径。
pub(open) trait ConfigValueEnhancer {
  fn enhance(Self, @value.Value, TargetType?) -> @value.Value raise EnhanceError
  fn enhance_with(Self, @value.Value, TargetType?, &ConfigProviderFace) -> @value.Value raise EnhanceError
}

///|
pub impl ConfigValueEnhancer for DefaultConfigValueEnhancer with fn enhance(
  self : DefaultConfigValueEnhancer,
  value : @value.Value,
  target : TargetType?,
) -> @value.Value raise EnhanceError {
  let resolved = handle_prefixes(self, value)
  convert_value(resolved, target)
}

///|
pub impl ConfigValueEnhancer for DefaultConfigValueEnhancer with fn enhance_with(
  self : DefaultConfigValueEnhancer,
  value : @value.Value,
  target : TargetType?,
  provider : &ConfigProviderFace,
) -> @value.Value raise EnhanceError {
  let resolved = handle_prefixes(self, value)
  let resolved = match resolved {
    @value.VStr(s) =>
      if contains_placeholder(s) {
        @value.VStr(resolve_text(self, s, provider, 0, Map([])))
      } else {
        resolved
      }
    _ => resolved
  }
  convert_value(resolved, target)
}

///|
/// @switch:/@sec: 前缀面（上游 doEnhance 分支序：switch → sec → ${} → 转换）。
fn handle_prefixes(
  self : DefaultConfigValueEnhancer,
  value : @value.Value,
) -> @value.Value raise EnhanceError {
  match value {
    @value.VStr(s) => {
      if has_prefix(s, "@switch:") {
        // 上游 buildSwitchValue → SwitchValue 模型（JsonTool.parseBean）；
        // 条件开关值模型 = 本期 Deferred（约束④）
        raise EnhanceError::ESwitchDeferred(substring_from(s, 8))
      }
      if has_prefix(s, "@sec:") {
        match self.cipher {
          Some(cipher) =>
            @value.VStr(TextCipher::decrypt(cipher, substring_from(s, 5)))
          None => raise EnhanceError::ECipherUnavailable(substring_from(s, 5))
        }
      } else {
        value
      }
    }
    _ => value
  }
}

///|
/// EXPR_PATTERN `\$\{(?<name>[^}:]+)(?::(?<default>[^}]*))?\}` 的手写扫描投影。
/// 返回首个占位符的 (name, default?, whole)。
fn first_placeholder(s : String) -> (String, String?, String)? {
  let start = find_sub(s, "${", 0)
  match start {
    None => None
    Some(start) => {
      let close = find_sub_from(s, "}", start + 2)
      match close {
        None => None
        Some(close) => {
          let body = substring_range(s, start + 2, close)
          let colon = find_char(body, ':')
          if colon < 0 {
            Some((trim_str(body), None, substring_range(s, start, close + 1)))
          } else {
            let name = substring_range(body, 0, colon)
            let default_value = substring_from(body, colon + 1)
            Some(
              (
                trim_str(name),
                Some(default_value),
                substring_range(s, start, close + 1),
              ),
            )
          }
        }
      }
    }
  }
}

///|
/// resolve 移植（上游 ConfigExpressionResolver.resolve(depth, resolving)）：
/// MAX_DEPTH=10 深度护栏（超限按上游 ERR_CONFIG_EXPR_UNRESOLVED + depth
/// reason 报 EUnresolved）；resolving 集环检测报 ECircular；
/// 命中属性递归解析其值（嵌套引用）；未命中 default 缺省，
/// strict 报 EUnresolved / 非 strict 保留原文；
/// 整体结果含 "${" 且有变化 → 整体重扫（上游 `!resolved.equals(value)` 守卫）。
fn resolve_text(
  self : DefaultConfigValueEnhancer,
  value : String,
  provider : &ConfigProviderFace,
  depth : Int32,
  resolving : Map[String, Bool],
) -> String raise EnhanceError {
  if !contains_placeholder(value) {
    return value
  }
  if depth > 10 {
    raise EnhanceError::EUnresolved(
      "Exceeded max resolution depth (possible circular reference): \{value}",
    )
  }
  let result = value
  let replaced = replace_first_placeholder(
    self, result, provider, depth, resolving,
  )
  if contains_placeholder(replaced) && replaced != value {
    return resolve_text(self, replaced, provider, depth + 1, resolving)
  }
  replaced
}

///|
fn replace_first_placeholder(
  self : DefaultConfigValueEnhancer,
  value : String,
  provider : &ConfigProviderFace,
  depth : Int32,
  resolving : Map[String, Bool],
) -> String raise EnhanceError {
  match first_placeholder(value) {
    None => value
    Some((name, default_value, whole)) => {
      if resolving.get(name) == Some(true) {
        raise EnhanceError::ECircular(name)
      }
      let replacement = match
        ConfigProviderFace::get_config_value(provider, name) {
        Some(prop_value) => {
          resolving[name] = true
          let text = value_text(prop_value)
          let resolved = resolve_text(
            self,
            text,
            provider,
            depth + 1,
            resolving,
          )
          resolving.remove(name)
          resolved
        }
        None =>
          match default_value {
            Some(d) => resolve_text(self, d, provider, depth + 1, resolving)
            None =>
              if self.strict {
                raise EnhanceError::EUnresolved(name)
              } else {
                // 非 strict：保留原始表达式（上游 appendReplacement 原文实态）
                whole
              }
          }
      }
      let head = substring_range(value, 0, index_of_sub(value, whole))
      let tail = substring_from(
        value,
        index_of_sub(value, whole) + whole.length(),
      )
      head + replacement + tail
    }
  }
}

///|
fn index_of_sub(s : String, sub : String) -> Int32 {
  match find_sub_from(s, sub, 0) {
    Some(i) => i
    None => -1
  }
}

///|
fn contains_placeholder(s : String) -> Bool {
  match find_sub_from(s, "${", 0) {
    Some(_) => true
    None => false
  }
}

///|
/// 平凡类型转换（约束④：Int/Bool/String/Double→VDec 值域投影）。
pub fn convert_value(
  value : @value.Value,
  target : TargetType?,
) -> @value.Value raise EnhanceError {
  match target {
    None => value
    Some(TString) =>
      match value {
        @value.VStr(_) => value
        _ => @value.VStr(value_text(value))
      }
    Some(TBool) =>
      match value {
        @value.VBool(b) => @value.VBool(b)
        @value.VStr(s) =>
          if s == "true" {
            @value.VBool(true)
          } else if s == "false" {
            @value.VBool(false)
          } else {
            raise EnhanceError::EBadConvert("bool", s)
          }
        _ => raise EnhanceError::EBadConvert("bool", value_text(value))
      }
    Some(TInt) =>
      match value {
        @value.VInt(i) => @value.VInt(i)
        @value.VStr(s) =>
          match parse_int64_text(s) {
            Some(i) => @value.VInt(i)
            None => raise EnhanceError::EBadConvert("int", s)
          }
        _ => raise EnhanceError::EBadConvert("int", value_text(value))
      }
    Some(TDouble) =>
      match value {
        @value.VDec(d) => @value.VDec(d)
        @value.VStr(s) =>
          match @value.dec_parse(s) {
            Some(d) => @value.VDec(d)
            None => raise EnhanceError::EBadConvert("double", s)
          }
        _ => raise EnhanceError::EBadConvert("double", value_text(value))
      }
  }
}

///|
/// 值文本化（占位符替换文本投影；上游 String.valueOf 投影）。
pub fn value_text(value : @value.Value) -> String {
  match value {
    @value.VNull => "null"
    @value.VBool(b) => if b { "true" } else { "false" }
    @value.VInt(i) => int64_to_string(i)
    @value.VDec(d) => @value.dec_to_string(d)
    @value.VStr(s) => s
    _ => "[object]"
  }
}

///|
fn int64_to_string(i : Int64) -> String {
  if i == 0L {
    return "0"
  }
  let neg = i < 0L
  let mut n = i
  let digits : Array[String] = []
  while n != 0L {
    let d = if n < 0L { -(n % 10L) } else { n % 10L }
    digits.push(int64_digit_to_char(d))
    n = n / 10L
  }
  let mut sb = if neg { "-" } else { "" }
  let mut i = digits.length() - 1
  while i >= 0 {
    sb = sb + digits[i]
    i -= 1
  }
  sb
}

///|
fn int64_digit_to_char(d : Int64) -> String {
  match d {
    0L => "0"
    1L => "1"
    2L => "2"
    3L => "3"
    4L => "4"
    5L => "5"
    6L => "6"
    7L => "7"
    8L => "8"
    _ => "9"
  }
}

///|
fn parse_int64_text(s : String) -> Int64? {
  let mut body = s
  let mut neg = false
  if has_prefix(body, "-") {
    neg = true
    body = substring_from(body, 1)
  } else if has_prefix(body, "+") {
    body = substring_from(body, 1)
  }
  if body == "" {
    return None
  }
  let mut n = 0L
  for ch in body {
    let code = ch.to_int()
    if code < 48 || code > 57 {
      return None
    }
    n = n * 10L + (code - 48).to_int64()
  }
  Some(if neg { -n } else { n })
}

///|
fn has_prefix(s : String, prefix : String) -> Bool {
  if s.length() < prefix.length() {
    return false
  }
  substring_range(s, 0, prefix.length()) == prefix
}

///|
fn find_sub(s : String, sub : String, from : Int32) -> Int32? {
  find_sub_from(s, sub, from)
}

///|
fn find_sub_from(s : String, sub : String, from : Int32) -> Int32? {
  let n = s.length()
  let m = sub.length()
  let mut i = from
  while i + m <= n {
    if substring_range(s, i, i + m) == sub {
      return Some(i)
    }
    i += 1
  }
  None
}

///|
fn substring_from(s : String, start : Int32) -> String {
  let mut sb = ""
  let mut i = 0
  for ch in s {
    if i >= start {
      sb = sb + ch.to_string()
    }
    i = i + 1
  }
  sb
}

///|
fn substring_range(s : String, start : Int32, end : Int32) -> String {
  let mut sb = ""
  let mut i = 0
  for ch in s {
    if i >= start && i < end {
      sb = sb + ch.to_string()
    }
    i = i + 1
  }
  sb
}

///|
fn find_char(s : String, target : Char) -> Int32 {
  let mut idx = -1
  let mut i = 0
  for ch in s {
    if ch == target {
      idx = i
      break
    }
    i += 1
  }
  idx
}

///|
fn trim_str(s : String) -> String {
  let mut start = 0
  let mut end = s.length()
  while start < end {
    let c = char_at(s, start)
    if c == ' ' || c == '\t' {
      start += 1
    } else {
      break
    }
  }
  while end > start {
    let c = char_at(s, end - 1)
    if c == ' ' || c == '\t' {
      end -= 1
    } else {
      break
    }
  }
  substring_range(s, start, end)
}

///|
fn char_at(s : String, idx : Int32) -> Char {
  let mut i = 0
  for ch in s {
    if i == idx {
      return ch
    }
    i += 1
  }
  '\u{0000}'
}
