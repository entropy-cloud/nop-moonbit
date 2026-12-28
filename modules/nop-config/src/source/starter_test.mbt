/// WI1 增量①-④ 测试：env 键映射 / 注入式 loader / starter 装配 / 拒绝契约。
/// 上游锚见各实现文件头注释（@5b0e96ca2489a6df411fd9bd87d782e1d67149e2）。

///|
/// 测试 stub：注入 PropsLoader（路径 → props），缺失路径 raise ELoadFailed。
struct Wi1PropsLoader {
  files : Map[String, Map[String, @value.Value]]
}

///|
pub impl @source.PropsLoader for Wi1PropsLoader with fn load_props(
  self : Wi1PropsLoader,
  path : String,
) -> Map[String, @value.Value] raise @source.ConfigError {
  match self.files.get(path) {
    Some(m) => m
    None => raise @source.ConfigError::ELoadFailed(path, "missing")
  }
}

///|
fn wi1_loader(
  files : Map[String, Map[String, @value.Value]],
) -> &@source.PropsLoader {
  Wi1PropsLoader::{ files, }
}

///|
fn str_props(entries : Array[(String, String)]) -> Map[String, @value.Value] {
  let m : Map[String, @value.Value] = Map([])
  for i in 0..<entries.length() {
    let (k, v) = entries[i]
    m[k] = @value.VStr(v)
  }
  m
}

///|
fn loc_of(source : &@source.ConfigSource, key : String) -> String? {
  match @source.ConfigSource::get_config_values(source).get(key) {
    Some(cv) => cv.loc
    None => None
  }
}

///|
test "env 映射: 双下划线→连字符、单下划线→点、三下划线→下划线（全小写）" {
  assert_eq(
    @source.env_to_config_var("NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED"),
    "nop.graphql.schema-introspection.enabled",
  )
  assert_eq(@source.env_to_config_var("A__B"), "a-b")
  assert_eq(@source.env_to_config_var("NOP_A___B"), "nop.a_b")
  assert_eq(@source.env_to_config_var("SIMPLE"), "simple")
}

///|
test "env 映射: 单下划线形式永不匹配目标键（真实边界，bootstrap.md:10/:62 冻结）" {
  let mapped = @source.env_to_config_var(
    "NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED",
  )
  assert_eq(mapped, "nop.graphql.schema.introspection.enabled")
  assert_eq(mapped == "nop.graphql.schema-introspection.enabled", false)
}

///|
test "env 映射: configVarToEnv 双向可逆（StringHelper.java:3727-3728 约定）" {
  let key = "nop.graphql.schema-introspection.enabled"
  assert_eq(
    @source.config_var_to_env(key),
    "NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED",
  )
  let underscored = "nop.a_b"
  assert_eq(@source.config_var_to_env(underscored), "NOP_A___B")
  assert_eq(@source.env_to_config_var(@source.config_var_to_env(key)), key)
  assert_eq(
    @source.env_to_config_var(@source.config_var_to_env(underscored)),
    underscored,
  )
}

///|
test "isValidConfigVar: 状态机边界（StringHelper.java:3748-3816）" {
  assert_eq(@source.is_valid_config_var("nop.graphql.max-page-size"), true)
  assert_eq(@source.is_valid_config_var("nop.config.location"), true)
  assert_eq(@source.is_valid_config_var("_private"), true)
  assert_eq(@source.is_valid_config_var(""), false)
  // 数字不作首字符
  assert_eq(@source.is_valid_config_var("2fast"), false)
  // 结尾不能是 dot（`.` 后无字母 = 状态 2）
  assert_eq(@source.is_valid_config_var("nop."), false)
  // `-` 后不能紧跟 `-` 或 `.`
  assert_eq(@source.is_valid_config_var("a--b"), false)
  assert_eq(@source.is_valid_config_var("a-.b"), false)
  // 纯数字段（dot 后）只容数字与 dot
  assert_eq(@source.is_valid_config_var("a.1.2"), true)
  assert_eq(@source.is_valid_config_var("a.1b"), false)
  // %profile. 前缀段
  assert_eq(@source.is_valid_config_var("%dev.nop.x"), true)
  assert_eq(@source.is_valid_config_var("%dev"), false)
  assert_eq(@source.is_valid_config_var("%1dev.nop.x"), false)
}

///|
test "normalizeConfigVar: camelCase→hyphen（StringHelper.java:3820-3824）" {
  assert_eq(
    @source.normalize_config_var("nop.maxPageSize"),
    "nop.max-page-size",
  )
  assert_eq(@source.normalize_config_var("plain-key"), "plain-key")
}

///|
test "env loader: 注入闭包 + 非法名跳过 + loc=env（EnvConfigSourceLoader.java:26-34）" {
  let loader = @source.EnvConfigSourceLoader::new(fn() {
    let m : Map[String, String] = Map([])
    m["NOP_GRAPHQL_SCHEMA__INTROSPECTION_ENABLED"] = "false"
    m["2BAD"] = "x" // env 映射后 "2bad" 数字首 → 非法 → 跳过
    m
  })
  let source = loader.load_config_source()
  assert_eq(@source.StaticConfigSource::get_name(source), "env")
  let values = @source.ConfigSource::get_config_values(source)
  assert_eq(values.contains("nop.graphql.schema-introspection.enabled"), true)
  assert_eq(values.contains("2bad"), false)
}

///|
test "sysprops loader: normalize + 无 env 下划线映射（SysPropertyConfigSourceLoader.java:23-34）" {
  let loader = @source.SysPropConfigSourceLoader::new(fn() {
    let m : Map[String, String] = Map([])
    m["nop.maxPageSize"] = "20"
    m["nop.graphql.schema-introspection.enabled"] = "true"
    m
  })
  let source = loader.load_config_source()
  assert_eq(@source.StaticConfigSource::get_name(source), "properties")
  let values = @source.ConfigSource::get_config_values(source)
  assert_eq(values.contains("nop.max-page-size"), true)
  assert_eq(values.contains("nop.graphql.schema-introspection.enabled"), true)
}

///|
test "基座装配: 优先级 env > sysprops > bootstrap.yaml（ConfigStarter.java:108-114）" {
  let env = @source.EnvConfigSourceLoader::new(fn() {
    let m : Map[String, String] = Map([])
    m["NOP_KEY"] = "from-env"
    m
  })
  let props = @source.SysPropConfigSourceLoader::new(fn() {
    let m : Map[String, String] = Map([])
    m["nop.key"] = "from-props"
    m["nop.props.only"] = "p"
    m
  })
  let files : Map[String, Map[String, @value.Value]] = Map([])
  files["classpath:bootstrap.yaml"] = str_props([
    ("nop.key", "from-bootstrap"),
    ("nop.boot.only", "b"),
  ])
  let composite = @source.assemble_base_composite(env, props, wi1_loader(files))
  match composite.get_config_var("nop.key") {
    Some(cv) => assert_eq(cv.value, @value.VStr("from-env"))
    None => assert_eq(false, true)
  }
  match composite.get_config_var("nop.props.only") {
    Some(cv) => assert_eq(cv.value, @value.VStr("p"))
    None => assert_eq(false, true)
  }
  match composite.get_config_var("nop.boot.only") {
    Some(cv) => assert_eq(cv.value, @value.VStr("b"))
    None => assert_eq(false, true)
  }
}

///|
test "bootstrap 装配: 缺失 → 空 source 非 fail（ConfigStarter.java:243-247）" {
  let files : Map[String, Map[String, @value.Value]] = Map([])
  files["classpath:bootstrap.yaml"] = str_props([("nop.boot", "loaded")])
  let loaded = @source.bootstrap_config_source(wi1_loader(files))
  assert_eq(loc_of(loaded, "nop.boot"), Some("classpath:bootstrap.yaml"))
  let missing = @source.bootstrap_config_source(wi1_loader(Map([])))
  assert_eq(@source.ConfigSource::get_config_values(missing).length(), 0)
}

///|
test "app 装配: location 覆盖 + yml 回退 + 双缺空 source（ConfigStarter.java:424-433）" {
  let files : Map[String, Map[String, @value.Value]] = Map([])
  files["classpath:custom.yaml"] = str_props([("nop.app", "custom")])
  files["classpath:application.yml"] = str_props([("nop.app", "yml")])
  let loader = wi1_loader(files)
  // location 覆盖
  let base_custom : &@source.ConfigSource = @source.StaticConfigSource::new(
    "base",
    Map([("nop.config.location", wsv("classpath:custom.yaml"))]),
  )
  assert_eq(
    loc_of(@source.app_config_source(base_custom, loader), "nop.app"),
    Some("classpath:custom.yaml"),
  )
  // yml 回退
  let base_plain : &@source.ConfigSource = @source.StaticConfigSource::new(
    "base",
    Map([]),
  )
  assert_eq(
    loc_of(@source.app_config_source(base_plain, loader), "nop.app"),
    Some("classpath:application.yml"),
  )
  // 双缺 → 空 source 非 fail
  let fallback = @source.app_config_source(base_plain, wi1_loader(Map([])))
  assert_eq(@source.ConfigSource::get_config_values(fallback).length(), 0)
}

///|
test "profile 解析与包裹（ConfigStarter.java:283-303 / :191-208）" {
  let files : Map[String, Map[String, @value.Value]] = Map([])
  files["classpath:application-dev.yaml"] = str_props([("nop.dev.only", "dev")])
  let loader = wi1_loader(files)
  let base : &@source.ConfigSource = @source.StaticConfigSource::new(
    "base",
    Map([
      ("nop.profile", wsv("dev")),
      ("nop.profile.parent", wsv("common,base")),
    ]),
  )
  let app : &@source.ConfigSource = @source.StaticConfigSource::new(
    "app",
    Map([]),
  )
  let profiles = @source.resolve_profiles(app, base)
  assert_eq(profiles.length(), 3)
  assert_eq(profiles[0], "dev")
  assert_eq(profiles[1], "common")
  assert_eq(profiles[2], "base")
  let profile_sources = @source.app_profile_config_sources(profiles, loader)
  assert_eq(profile_sources.length(), 1)
  // 无 profile → 原样返回
  let plain : &@source.ConfigSource = @source.StaticConfigSource::new(
    "plain",
    Map([]),
  )
  assert_eq(@source.wrap_profile_sources([], [plain]).length(), 1)
  // 含 % 前缀键的 source 才包裹
  let prefixed : &@source.ConfigSource = @source.StaticConfigSource::new(
    "prefixed",
    Map([("%dev.nop.x", wsv("dv"))]),
  )
  assert_eq(@source.has_profile_prefixed_vars(prefixed), true)
  assert_eq(@source.has_profile_prefixed_vars(plain), false)
  let wrapped = @source.wrap_profile_sources(profiles, [plain, prefixed])
  assert_eq(wrapped.length(), 2)
  // wrapped[1] 是 ProfileConfigSource 包裹：透传键原样、%profile 键解析（dev 命中）
  let wv = @source.ConfigSource::get_config_values(wrapped[1])
  assert_eq(wv.contains("nop.x"), true)
  assert_eq(wv.contains("%dev.nop.x"), false)
  assert_eq(wv["nop.x"].value, @value.VStr("dv"))
}

///|
fn wsv(s : String) -> @source.ConfigValue {
  @source.ConfigValue::of(@value.VStr(s))
}

///|
test "拒绝契约: 错误码面 + boot/lazy 时机面（ConfigErrors.java:23-48 / ApiErrors.java:104）" {
  assert_eq(
    @source.ERR_API_CONFIG_VAR_CONVERT_TO_TYPE_FAIL,
    "nop.err.api.config.var-convert-to-type-fail",
  )
  assert_eq(
    @source.ERR_CONFIG_INVALID_CONFIG_BEAN_NAME,
    "nop.err.config.invalid-config-bean-name",
  )
  assert_eq(
    @source.ERR_CONFIG_MISSING_BOOTSTRAP_FILE,
    "nop.err.config.missing-bootstrap-file",
  )
  assert_eq(
    @source.ERR_CONFIG_VALUE_NOT_ALLOW_LIST,
    "nop.err.config.value-not-allow-list",
  )
  assert_eq(
    @source.ERR_CONFIG_MISSING_APPLICATION_NAME,
    "nop.err.config.missing-application-name",
  )
  assert_eq(
    @source.ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED,
    "nop.err.config.value-type-not-same-as-defined",
  )
  let eager = @source.TypedConfigVar::new(
    "nop.graphql.schema-introspection.enabled",
    "Boolean",
    @source.BootEager,
  )
  let lazyvar = @source.TypedConfigVar::new(
    "nop.graphql.max-page-size",
    "Integer",
    @source.RuntimeLazy,
  )
  // boot 期：仅 eager 检查；lazy 不读（惰性读取契约）
  let resolve = fn(key : String) -> String? {
    if key == "nop.graphql.schema-introspection.enabled" {
      Some("notabool")
    } else if key == "nop.graphql.max-page-size" {
      Some("abc")
    } else {
      None
    }
  }
  let boots = @source.boot_rejections([eager, lazyvar], resolve)
  assert_eq(boots.length(), 1)
  assert_eq(boots[0].code(), "nop.err.api.config.var-convert-to-type-fail")
  assert_eq(
    boots[0].message(),
    "配置项(nop.graphql.schema-introspection.enabled)类型转换失败：值=notabool,目标类型=Boolean",
  )
  // 运行时：lazy 检查
  match @source.runtime_rejection(lazyvar, "abc") {
    Some(rej) => {
      assert_eq(
        rej.message(),
        "配置项(nop.graphql.max-page-size)类型转换失败：值=abc,目标类型=Integer",
      )
      assert_eq(rej.phase() is @source.RuntimeLazy, true)
    }
    None => assert_eq(false, true)
  }
  // 合法值不拒绝
  assert_eq(eager.check("false") is Some(_), false)
  assert_eq(lazyvar.check("50") is Some(_), false)
  assert_eq(lazyvar.check("-3") is Some(_), false)
  assert_eq(lazyvar.check("abc") is Some(_), true)
}
