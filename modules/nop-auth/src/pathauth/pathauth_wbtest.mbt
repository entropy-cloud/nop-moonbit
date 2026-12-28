/// pathauth 测试矩阵：判定序四阶段逐阶段钉死（INV-A1）+ 通配五形态向量含 `*a*`
/// 跨 `/` 子串行为（INV-A2）+ loginUrl `?query` 剥离 + defaultPublic 回退。

///|
fn cfg(
  public_paths~ : Array[String] = [],
  login_url? : String,
  auth_paths~ : Array[String] = [],
  default_public~ : Bool = false,
) -> AuthFilterConfig {
  AuthFilterConfig::new(public_paths~, login_url~, auth_paths~, default_public~)
}

///|
test "match_simple_pattern：精确匹配" {
  assert_eq(match_simple_pattern("/app/login", "/app/login"), true)
  assert_eq(match_simple_pattern("/app/login", "/app/Login"), false)
  assert_eq(match_simple_pattern("/app/login", "/app/loginx"), false)
}

///|
test "match_simple_pattern：前缀 xxx*" {
  assert_eq(match_simple_pattern("/app/login", "/app/*"), true)
  assert_eq(match_simple_pattern("/other/x", "/app/*"), false)
}

///|
test "match_simple_pattern：后缀 *xxx（跨 /）" {
  assert_eq(match_simple_pattern("/a/b/login", "*login"), true)
  assert_eq(match_simple_pattern("/a/login/x", "*login"), false)
}

///|
test "match_simple_pattern：子串 *a* 跨 / 非分段（INV-A2 必测）" {
  // 跨 / 子串包含：模式中间含 / 仍命中
  assert_eq(match_simple_pattern("/xx/app/yy", "*app*"), true)
  assert_eq(match_simple_pattern("/xxa/ppy", "*a/p*"), true)
  assert_eq(match_simple_pattern("/b/c", "*a*"), false)
}

///|
test "match_simple_pattern：裸 * 与 ** 全匹配" {
  assert_eq(match_simple_pattern("/anything/at/all", "*"), true)
  assert_eq(match_simple_pattern("/anything", "**"), true)
  assert_eq(match_simple_pattern("", "*"), true)
}

///|
test "match_simple_pattern：空模式走 equals 分支（代码实态投影，INV-A2 注记）" {
  assert_eq(match_simple_pattern("", ""), true)
  assert_eq(match_simple_pattern("/x", ""), false)
}

///|
test "判定序① publicPaths 命中→public（含通配形态）" {
  let c = cfg(public_paths=["/public/*", "/health"])
  assert_eq(is_public_path(c, "/public/x"), true)
  assert_eq(is_public_path(c, "/health"), true)
  assert_eq(is_public_path(c, "/secure/x"), false)
}

///|
test "判定序② loginUrl ?query 剥离后精确相等→public" {
  let c = cfg(login_url="/login?redirect=/home")
  assert_eq(is_public_path(c, "/login"), true)
  // 非前缀放行：/login/xx 虽 startsWith 命中但不精确相等→非 public
  assert_eq(is_public_path(c, "/login/xx"), false)
  let c2 = cfg(login_url="/login")
  assert_eq(is_public_path(c2, "/login"), true)
  assert_eq(is_public_path(c2, "/login/x"), false)
}

///|
test "判定序③ authPaths 命中→非 public，优先于 defaultPublic" {
  let c = cfg(auth_paths=["/admin/*"], default_public=true)
  assert_eq(is_public_path(c, "/admin/user"), false)
  assert_eq(is_public_path(c, "/other"), true)
}

///|
test "判定序③b authPaths 反判 + defaultPublic=false 时其余路径全 deny" {
  // publicPaths 未命中、authPaths 命中、defaultPublic=false → false
  let c = cfg(auth_paths=["/api/*"])
  assert_eq(is_public_path(c, "/api/get"), false)
  assert_eq(is_public_path(c, "/web/x"), false)
}

///|
test "判定序④ defaultPublic 回退→public" {
  let c = cfg(default_public=true)
  assert_eq(is_public_path(c, "/anything"), true)
  assert_eq(is_public_path(cfg(default_public=false), "/anything"), false)
}

///|
test "判定序组合：loginUrl 与 authPaths 同现，authPaths 只对 loginUrl 未命中路径生效" {
  // 上游序：loginUrl 精确命中先行 return true；authPaths 只覆盖其余路径
  let c = cfg(login_url="/login", auth_paths=["/log*"])
  assert_eq(is_public_path(c, "/login"), true)
  assert_eq(is_public_path(c, "/logout"), false)
}
