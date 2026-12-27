/// source 包测试：覆盖序（约束①先列者胜）、profile 解析（约束②后列 profile 胜、
/// 透传、每 source 独立解析）、注入 loader stub（文件 IO 全注入）。

///|
/// 测试 stub：注入 TextLoader（路径 → 文本）。
struct MapTextLoader {
  files : Map[String, String]
}

///|
fn MapTextLoader::new(files : Map[String, String]) -> MapTextLoader {
  { files, }
}

///|
pub impl @source.TextLoader for MapTextLoader with fn load_text(
  self : MapTextLoader,
  path : String,
) -> String raise @source.ConfigError {
  match self.files.get(path) {
    Some(t) => t
    None => raise @source.ConfigError::ELoadFailed(path, "not found")
  }
}

///|
/// 测试 stub：注入 PropsLoader（路径 → props），用于 props 源覆盖序测试。
struct StubPropsLoader {
  files : Map[String, Map[String, @value.Value]]
}

///|
fn StubPropsLoader::new(
  files : Map[String, Map[String, @value.Value]],
) -> StubPropsLoader {
  { files, }
}

///|
pub impl @source.PropsLoader for StubPropsLoader with fn load_props(
  self : StubPropsLoader,
  path : String,
) -> Map[String, @value.Value] raise @source.ConfigError {
  match self.files.get(path) {
    Some(m) => m
    None => raise @source.ConfigError::ELoadFailed(path, "not found")
  }
}

///|
fn sv(s : String) -> @source.ConfigValue {
  @source.ConfigValue::of(@value.VStr(s))
}

///|
test "CompositeConfigSource 覆盖序：先列者胜（约束①：逆序 putAll 语义）" {
  let a = @source.StaticConfigSource::new(
    "a",
    Map([
      ("app.name", sv("from-a")),
      ("shared.key", sv("a-wins")),
      ("only.a", sv("a")),
    ]),
  )
  let b = @source.StaticConfigSource::new(
    "b",
    Map([
      ("app.db", sv("from-b")),
      ("shared.key", sv("b-loses")),
      ("only.b", sv("b")),
    ]),
  )
  let s1 : &@source.ConfigSource = a
  let s2 : &@source.ConfigSource = b
  let comp = @source.CompositeConfigSource::new([s1, s2])
  let values = @source.ConfigSource::get_config_values(comp)
  // 先列者 a 胜 shared.key
  assert_eq(values["shared.key"].value, @value.VStr("a-wins"))
  assert_eq(values["app.name"].value, @value.VStr("from-a"))
  assert_eq(values["app.db"].value, @value.VStr("from-b"))
  assert_eq(values["only.a"].value, @value.VStr("a"))
  assert_eq(values["only.b"].value, @value.VStr("b"))
  // getConfigVar 前向首中 = 同一语义两证
  assert_eq(
    comp.get_config_var("shared.key"),
    Some(@source.ConfigValue::of(@value.VStr("a-wins"))),
  )
  assert_eq(comp.get_config_var("missing"), None)
}

///|
test "CompositeConfigSource add_on_change 传播到全部成员源" {
  let fired : Array[String] = []
  let a = @source.StaticConfigSource::new("a", Map([]))
  let b = @source.StaticConfigSource::new("b", Map([]))
  let s1 : &@source.ConfigSource = a
  let s2 : &@source.ConfigSource = b
  let comp = @source.CompositeConfigSource::new([s1, s2])
  @source.ConfigSource::add_on_change(comp, fn() { fired.push("hit") })
  // 静态源 add_on_change 空操作——验证传播面登记路径不抛错
  assert_eq(fired.length(), 0)
}

///|
test "ProfileConfigSource 透传：无前缀键原样保留" {
  let base = @source.StaticConfigSource::new(
    "base",
    Map([
      ("app.name", sv("plain")),
      ("plain.num", @source.ConfigValue::of(@value.VInt(3L))),
    ]),
  )
  let src : &@source.ConfigSource = base
  let profiled = @source.ProfileConfigSource::new([], src)
  let values = @source.ConfigSource::get_config_values(profiled)
  assert_eq(values["app.name"].value, @value.VStr("plain"))
  assert_eq(values["plain.num"].value, @value.VInt(3L))
  assert_eq(values.length(), 2)
}

///|
test "ProfileConfigSource profile 解析：后列 profile 胜（约束②逆序探测）" {
  let base = @source.StaticConfigSource::new(
    "base",
    Map([
      ("app.name", sv("plain")),
      ("%dev.app.name", sv("dev-value")),
      ("%test.app.name", sv("test-value")),
      ("%dev.app.port", @source.ConfigValue::of(@value.VInt(8080L))),
    ]),
  )
  let src : &@source.ConfigSource = base
  // profiles [dev, test]：后列 test 胜 app.name
  let profiled = @source.ProfileConfigSource::new(["dev", "test"], src)
  let values = @source.ConfigSource::get_config_values(profiled)
  assert_eq(values["app.name"].value, @value.VStr("test-value"))
  // 仅 dev 提供的键：dev 胜
  assert_eq(values["app.port"].value, @value.VInt(8080L))
  // profile 前缀键本身不进结果
  assert_eq(values.get("%dev.app.name"), None)
  assert_eq(values.length(), 2)
}

///|
test "ProfileConfigSource：无 '.' 的 '%' 前缀键跳过（上游 pos<0 return 实态）" {
  let base = @source.StaticConfigSource::new(
    "base",
    Map([("app.name", sv("plain")), ("%loosekey", sv("no-dot"))]),
  )
  let src : &@source.ConfigSource = base
  let profiled = @source.ProfileConfigSource::new(["dev"], src)
  let values = @source.ConfigSource::get_config_values(profiled)
  assert_eq(values["app.name"].value, @value.VStr("plain"))
  assert_eq(values.get("%loosekey"), None)
  assert_eq(values.length(), 1)
}

///|
test "ProfileConfigSource 每 source 独立解析（约束②），合并由 Composite 承载" {
  // 源一：dev 提供 db.url；源二：dev 提供 app.name、test 提供 db.url
  let s1base = @source.StaticConfigSource::new(
    "s1",
    Map([
      ("%dev.db.url", sv("dev-url")),
      ("db.port", @source.ConfigValue::of(@value.VInt(5432L))),
    ]),
  )
  let s2base = @source.StaticConfigSource::new(
    "s2",
    Map([
      ("%dev.app.name", sv("dev-app")),
      ("%test.app.name", sv("test-app")),
      ("%test.db.url", sv("test-url")),
    ]),
  )
  let p1 : &@source.ConfigSource = @source.ProfileConfigSource::new(
    ["dev", "test"],
    s1base,
  )
  let p2 : &@source.ConfigSource = @source.ProfileConfigSource::new(
    ["dev", "test"],
    s2base,
  )
  let comp = @source.CompositeConfigSource::new([p1, p2])
  let values = @source.ConfigSource::get_config_values(comp)
  // 源一独立解析：db.url 无 test 变体（源二的不进源一探测）→ dev-url
  assert_eq(values["db.url"].value, @value.VStr("dev-url"))
  // 源二独立解析：后列 test 胜
  assert_eq(values["app.name"].value, @value.VStr("test-app"))
  assert_eq(values["db.port"].value, @value.VInt(5432L))
}

///|
test "PropsFileConfigSource 注入 loader + 同键后路径覆盖 + reload 契约" {
  let files : Map[String, Map[String, @value.Value]] = Map([
    (
      "a.json",
      Map([
        ("app.name", @value.VStr("a-name")),
        ("shared", @value.VStr("from-a")),
      ]),
    ),
    (
      "b.json",
      Map([("app.db", @value.VStr("b-db")), ("shared", @value.VStr("from-b"))]),
    ),
    ("b2.json", Map([("app.db", @value.VStr("b2-db"))])),
  ])
  let loader : &@source.PropsLoader = StubPropsLoader::new(files)
  let source = @source.PropsFileConfigSource::new(["a.json", "b.json"], loader)
  let values = @source.ConfigSource::get_config_values(source)
  // 同键后路径覆盖（上游 putAll 逐路径实态）
  assert_eq(values["shared"].value, @value.VStr("from-b"))
  assert_eq(values["app.name"].value, @value.VStr("a-name"))
  assert_eq(values["app.db"].value, @value.VStr("b-db"))
  assert_eq(source.get_paths(), ["a.json", "b.json"])
  // loc 携带路径
  assert_eq(values["app.db"].loc, Some("b.json"))
  // reload：同一路径集重新加载（路径集不变）
  let reloaded : Map[String, Map[String, @value.Value]] = Map([
    ("a.json", Map([("app.name", @value.VStr("a-new"))])),
    ("b.json", Map([("shared", @value.VStr("b-new"))])),
  ])
  let loader2 : &@source.PropsLoader = StubPropsLoader::new(reloaded)
  let fired : Array[Bool] = []
  @source.ConfigSource::add_on_change(source, fn() { fired.push(true) })
  @source.PropsFileConfigSource::reload(source, loader2)
  let values2 = @source.ConfigSource::get_config_values(source)
  assert_eq(values2["app.name"].value, @value.VStr("a-new"))
  assert_eq(values2["shared"].value, @value.VStr("b-new"))
  assert_eq(fired, [true])
}

///|
test "PropsFileConfigSource loader 失败 → ConfigError::ELoadFailed（受检传播）" {
  let loader : &@source.PropsLoader = StubPropsLoader::new(Map([]))
  let caught : @source.ConfigError? = try {
    let _ = @source.PropsFileConfigSource::new(["missing.json"], loader)
    None
  } catch {
    e => Some(e)
  }
  match caught {
    Some(@source.ConfigError::ELoadFailed(path, msg)) => {
      assert_eq(path, "missing.json")
      assert_eq(msg, "not found")
    }
    _ => assert_true(false)
  }
}

///|
test "JsonPropsLoader：json 对象文本 → props；非对象顶层 → ELoadFailed" {
  let files : Map[String, String] = Map([
    ("ok.json", "{\"app.name\":\"json-name\",\"n\":3}"),
    ("bad.json", "[1,2]"),
  ])
  let tl : &@source.TextLoader = MapTextLoader::new(files)
  let loader = @source.JsonPropsLoader::new(tl)
  let props = @source.PropsLoader::load_props(loader, "ok.json")
  assert_eq(props["app.name"], @value.VStr("json-name"))
  assert_eq(props["n"], @value.VInt(3L))
  let caught : @source.ConfigError? = try {
    let _ = @source.PropsLoader::load_props(loader, "bad.json")
    None
  } catch {
    e => Some(e)
  }
  match caught {
    Some(@source.ConfigError::ELoadFailed(path, _)) =>
      assert_eq(path, "bad.json")
    _ => assert_true(false)
  }
}

///|
test "KeyFileConfigSource：文件名 → 文本；同键后路径覆盖；loader 失败传播" {
  let files : Map[String, String] = Map([
    ("dir/secret.key", "abc123"),
    ("other/secret.key", "xyz"),
    ("dir/token.key", "tok"),
  ])
  let tl : &@source.TextLoader = MapTextLoader::new(files)
  let source = @source.KeyFileConfigSource::new(
    ["dir/secret.key", "other/secret.key", "dir/token.key"],
    tl,
  )
  let values = @source.ConfigSource::get_config_values(source)
  assert_eq(values["secret.key"].value, @value.VStr("xyz"))
  assert_eq(values["token.key"].value, @value.VStr("tok"))
  // reload：更新文本后重新加载
  let files2 : Map[String, String] = Map([("dir/token.key", "tok-new")])
  files2["other/secret.key"] = "xyz"
  let tl2 : &@source.TextLoader = MapTextLoader::new(files2)
  @source.KeyFileConfigSource::reload(source, tl2)
  assert_eq(
    @source.ConfigSource::get_config_values(source)["token.key"].value,
    @value.VStr("tok-new"),
  )
  let caught : @source.ConfigError? = try {
    let _ = @source.KeyFileConfigSource::new(["nope.key"], tl)
    None
  } catch {
    e => Some(e)
  }
  match caught {
    Some(@source.ConfigError::ELoadFailed(path, _)) =>
      assert_eq(path, "nope.key")
    _ => assert_true(false)
  }
}
