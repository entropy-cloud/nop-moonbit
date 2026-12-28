/// nop-auth/pathauth：HTTP 路径认证判定纯逻辑面（WI10 nop-data-service）。
///
/// 上游探锚（path@commit 钉定：nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2，
/// 已验为 HEAD 祖先）：
/// - `nop-service-framework/nop-biz-auth-core/src/main/java/io/nop/auth/core/filter/
///   AuthFilterConfig.java` `isPublicPath` L167-192（判定序）、`isServicePath` L159
///   （同匹配器）。
/// - `nop-kernel/nop-commons/src/main/java/io/nop/commons/util/StringHelper.java`
///   `matchSimplePattern` L2150：五形态通配，非正则。
///
/// INV-A1：`is_public_path` 判定序与上游逐序同构——publicPaths 命中→public；
///   loginUrl 预筛 `startsWith(path)` 后 `?query` 剥离精确相等→public（非前缀放行）；
///   authPaths 命中→非 public（优先于 defaultPublic）；defaultPublic→public；否则 false。
/// INV-A2：`match_simple_pattern` 五形态同构——exact / `xxx*` 前缀 / `*xxx` 后缀 /
///   `*xxx*` 子串包含（跨 `/`，非分段）/ 裸 `*` 或 `**` 全匹配；null 串→false；
///   空模式走 equals 分支（按上游代码实态，javadoc 与代码不一致处注记为投影偏离）。
/// INV-A3：pathauth 纯函数不取 ctx（裁决⑥：不构成 nop-biz 依赖消费）。

///|
/// 路径认证配置（上游 AuthFilterConfig 可移植面最小投影：publicPaths/authPaths/
/// loginUrl/defaultPublic；cookie/redirect/service 等编排面=宿主不投影）。
pub(all) struct AuthFilterConfig {
  /// 上游 publicPaths：公开路径模式列表
  public_paths : Array[String]
  /// 上游 loginUrl：登录页 URL（可含 `?query`）
  login_url : String?
  /// 上游 authPaths：需要权限检查的路径模式列表（命中→非 public）
  auth_paths : Array[String]
  /// 上游 defaultPublic：缺省是否全部公开
  default_public : Bool
}

///|
/// AuthFilterConfig 构造（全字段显式）。
pub fn AuthFilterConfig::new(
  public_paths~ : Array[String] = [],
  login_url~ : String? = None,
  auth_paths~ : Array[String] = [],
  default_public~ : Bool = false,
) -> AuthFilterConfig {
  { public_paths, login_url, auth_paths, default_public, }
}

///|
/// `StringHelper.matchSimplePattern`（L2150）五形态通配同构（INV-A2，非正则）：
/// - `xxx` 精确相等
/// - `xxx*` 前缀
/// - `*xxx` 后缀
/// - `*xxx*` 子串包含（跨 `/`，非逐段）
/// - 裸 `*` 或 `**` 匹配一切
pub fn match_simple_pattern(str : String, pattern : String) -> Bool {
  // 上游 null 串→false；MoonBit 侧 String 非空型，空模式按代码实态走 equals 分支
  if pattern == "*" || pattern == "**" {
    return true
  }
  if pattern.has_prefix("*") {
    if pattern.has_suffix("*") {
      // *xxx*：子串包含（跨 /）
      let sub = pattern[1:pattern.length() - 1].to_owned()
      return str.contains(sub)
    }
    // *xxx：后缀（对应上游 regionMatches 右对齐比较）
    let suffix = pattern[1:].to_owned()
    return str.has_suffix(suffix)
  }
  if pattern.has_suffix("*") {
    // xxx*：前缀
    let prefix = pattern[:pattern.length() - 1].to_owned()
    return str.has_prefix(prefix)
  }
  str == pattern
}

///|
/// 模式集合任一命中（上游 matchSimplePatternSet 同构）。
pub fn match_any_pattern(str : String, patterns : Array[String]) -> Bool {
  for p in patterns {
    if match_simple_pattern(str, p) {
      return true
    }
  }
  false
}

///|
/// 路径是否公开（INV-A1，上游 `isPublicPath` L167-192 逐序同构）：
/// publicPaths→loginUrl（`?query` 剥离后精确相等）→authPaths（反判）→defaultPublic。
pub fn is_public_path(config : AuthFilterConfig, path : String) -> Bool {
  // 1. publicPaths 命中→public
  for p in config.public_paths {
    if match_simple_pattern(path, p) {
      return true
    }
  }
  // 2. 登录页必须是 public 的：startsWith 预筛后，?query 剥离精确相等（非前缀放行）
  match config.login_url {
    Some(login_url) =>
      if login_url.has_prefix(path) {
        // '?' 剥离：首个 '?' 前的 base 与 path 精确比较（上游 pos>0 分支；
        // '?' 在 0 位时 base 为空串，等价于上游 else 分支 equals 为假）
        let base = match login_url.split("?").next() {
          Some(v) => v.to_owned()
          None => login_url
        }
        if base == path {
          if base.length() > 0 || !login_url.contains("?") {
            return true
          }
        }
      }
    None => ()
  }
  // 3. authPaths 命中→非 public（优先级高于 defaultPublic）
  for a in config.auth_paths {
    if match_simple_pattern(path, a) {
      return false
    }
  }
  // 4. defaultPublic
  config.default_public
}
