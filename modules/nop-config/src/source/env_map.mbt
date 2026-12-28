/// env 键映射面（WI1 增量①）——上游探针锚：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
/// nop-kernel/nop-commons/src/main/java/io/nop/commons/util/StringHelper.java
/// :3695-3719 envToConfigVar（逐字符：单 `_`→`.`、双 `__`→`-`、三 `___`→`_`，全小写）
/// :3727-3728 configVarToEnv 约定注释（`.`→`_`、`-`→`__`、`_`→`___`，全大写，双向可逆）
/// :3748-3816 isValidConfigVar（状态机：ascii 字母/数字 + `_`/`.`/`-`，数字不作首字符，
/// 结尾不能处于 dot 后无字母态，`-` 后不能紧跟 `-`/`.`；`%profile.` 前缀段经最小
/// isValidXmlName 投影）；:3820-3824 normalizeConfigVar（camelCase → hyphen）。
///
/// **真实边界（Draft Review 约束②，bootstrap.md:10/:62 实测冻结）**：单下划线形式
/// （如 `NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED`）映射为
/// `nop.graphql.schema.introspection.enabled`——逐字符映射 ≠ 目标键
/// `nop.graphql.schema-introspection.enabled`，**永不匹配故不生效**。
/// 本面如实投影该映射，不得补齐该"缺口"。

///|
fn ascii_char_lower(c : Char) -> Char {
  let code = c.to_int()
  if code >= 65 && code <= 90 {
    (code + 32).unsafe_to_char()
  } else {
    c
  }
}

///|
fn ascii_char_upper(c : Char) -> Char {
  let code = c.to_int()
  if code >= 97 && code <= 122 {
    (code - 32).unsafe_to_char()
  } else {
    c
  }
}

///|
fn ascii_char_is_upper(c : Char) -> Bool {
  let code = c.to_int()
  code >= 65 && code <= 90
}

///|
fn ascii_char_is_letter(c : Char) -> Bool {
  let code = c.to_int()
  (code >= 65 && code <= 90) || (code >= 97 && code <= 122)
}

///|
fn ascii_char_is_digit(c : Char) -> Bool {
  let code = c.to_int()
  code >= 48 && code <= 57
}

///|
fn string_to_chars(s : String) -> Array[Char] {
  let chars : Array[Char] = []
  for ch in s {
    chars.push(ch)
  }
  chars
}

///|
/// envToConfigVar 逐字符投影（StringHelper.java:3695-3719）：全小写；
/// `_` 后跟双 `_`（三连）→ `_`（消费 3）；`_` 后跟单 `_`（双连）→ `-`（消费 2）；
/// 其余单 `_` → `.`（消费 1）。
pub fn env_to_config_var(env : String) -> String {
  let chars = string_to_chars(env)
  let n = chars.length()
  let mut sb = ""
  let mut i = 0
  while i < n {
    let c = ascii_char_lower(chars[i])
    if c == '_' {
      if i + 2 < n && chars[i + 1] == '_' && chars[i + 2] == '_' {
        sb = sb + "_"
        i += 3
      } else if i + 1 < n && chars[i + 1] == '_' {
        sb = sb + "-"
        i += 2
      } else {
        sb = sb + "."
        i += 1
      }
    } else {
      sb = sb + c.to_string()
      i += 1
    }
  }
  sb
}

///|
/// configVarToEnv 投影（StringHelper.java:3727-3733 约定注释 + 实现）：全大写；
/// `.`→`_`、`-`→`__`、`_`→`___`（与 env_to_config_var 双向可逆）。
pub fn config_var_to_env(config_var : String) -> String {
  let mut sb = ""
  for ch in config_var {
    if ch == '.' {
      sb = sb + "_"
    } else if ch == '-' {
      sb = sb + "__"
    } else if ch == '_' {
      sb = sb + "___"
    } else {
      sb = sb + ascii_char_upper(ch).to_string()
    }
  }
  sb
}

///|
/// isValidXmlName 最小投影（StringHelper.java:2032 面）：首字符 ascii 字母或 `_`，
/// 其余 ascii 字母/数字/`_`/`-`。仅承载 `%profile.` 前缀段校验所需子集。
fn is_valid_xml_name_min(s : String) -> Bool {
  if s.is_empty() {
    return false
  }
  let chars = string_to_chars(s)
  if !(ascii_char_is_letter(chars[0]) || chars[0] == '_') {
    return false
  }
  for i in 1..<chars.length() {
    let c = chars[i]
    if !(ascii_char_is_letter(c) ||
      ascii_char_is_digit(c) ||
      c == '_' ||
      c == '-') {
      return false
    }
  }
  true
}

///|
/// isValidConfigVar 状态机投影（StringHelper.java:3748-3816）：
/// 空 = false；`%profile.` 前缀段经 is_valid_xml_name_min；
/// 状态 0 首字符须 ascii 字母/`_`；`-` 后不能紧跟 `-`/`.`（状态 4）；
/// dot 后紧跟数字进入纯数字段（状态 3，只容数字与 dot）；结尾处于状态 2 = false。
pub fn is_valid_config_var(str : String) -> Bool {
  if str.is_empty() {
    return false
  }
  let chars = string_to_chars(str)
  let n = chars.length()
  let mut pos = 0
  if chars[0] == '%' {
    let mut dot = -1
    for i in 0..<n {
      if chars[i] == '.' {
        dot = i
        break
      }
    }
    if dot < 0 {
      return false
    }
    let mut profile = ""
    for i in 1..<dot {
      profile = profile + chars[i].to_string()
    }
    if !is_valid_xml_name_min(profile) {
      return false
    }
    pos = dot + 1
  }
  let mut state = 0
  for i in pos..<n {
    let c = chars[i]
    match state {
      0 =>
        if ascii_char_is_letter(c) || c == '_' {
          state = 1
        } else {
          return false
        }
      1 =>
        if c == '.' {
          state = 2
        } else if c == '-' {
          state = 4
        } else if c != '_' &&
          !ascii_char_is_letter(c) &&
          !ascii_char_is_digit(c) {
          return false
        }
      2 =>
        if ascii_char_is_digit(c) {
          state = 3
        } else if ascii_char_is_letter(c) || c == '_' {
          state = 1
        } else {
          return false
        }
      3 =>
        if c == '.' {
          state = 2
        } else if !ascii_char_is_digit(c) {
          return false
        }
      4 => {
        if c == '-' || c == '.' {
          return false
        }
        if ascii_char_is_letter(c) || c == '_' || ascii_char_is_digit(c) {
          state = 1
        }
      }
      _ => return false
    }
  }
  state != 2
}

///|
/// normalizeConfigVar 投影（StringHelper.java:3820-3824）：camelCase → hyphen
/// （大写字母前插 `-` 并转小写；其余字符原样透传）。sysprops 键经此归一后再过
/// isValidConfigVar（SysPropertyConfigSourceLoader 实态）。
pub fn normalize_config_var(config_var : String) -> String {
  if config_var.is_empty() {
    return config_var
  }
  let mut sb = ""
  for ch in config_var {
    if ascii_char_is_upper(ch) {
      sb = sb + "-" + ascii_char_lower(ch).to_string()
    } else {
      sb = sb + ch.to_string()
    }
  }
  sb
}
