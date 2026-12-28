/// 配置启动装配投影（WI1 增量③：文件命名 + 优先级 + profile 包裹）——上游探针锚：
/// nop-core-framework/nop-config/src/main/java/io/nop/config/starter/ConfigStarter.java
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2：
/// :108-114 doStart 三 loader 装配（:112 注释原文「优先级从高到低 System.env -->
/// System.properties --> bootstrap.yaml, 与spring保持一致」）→ CompositeConfigSource 列表序；
/// :191-208 per-source profile 包裹（仅含 `%` 前缀键的 source 包 ProfileConfigSource）；
/// :243-247 bootstrap 缺失 → warn + 空 source（**非 fail**）；:283-303 getProfiles
/// （`nop.profile` app 优先 → base 兜底 + `nop.profile.parent` csv，app 优先）；
/// :424-433 application.yaml（`nop.config.location` 覆盖 + yml 回退）；:434-441
/// application-{profile}.yaml/.yml；ConfigConstants.java:87（`classpath:bootstrap.yaml`）、
/// :69（`nop.config.location`）。

///|
/// bootstrap.yaml 类路径名（ConfigConstants.java:87 `CFG_PATH_BOOTSTRAP_YAML`）。
pub fn bootstrap_yaml_path() -> String {
  "classpath:bootstrap.yaml"
}

///|
/// application.yaml 类路径名（ConfigStarter.java:424-433 缺省路径）。
pub fn application_yaml_path() -> String {
  "classpath:application.yaml"
}

///|
/// application.yml 回退名（ConfigStarter.java:428-431）。
pub fn application_yml_path() -> String {
  "classpath:application.yml"
}

///|
/// application-{profile}.yaml（ConfigStarter.java:434-435）。
pub fn app_profile_yaml_path(profile : String) -> String {
  "classpath:application-\{profile}.yaml"
}

///|
/// application-{profile}.yml 回退（ConfigStarter.java:436-439）。
pub fn app_profile_yml_path(profile : String) -> String {
  "classpath:application-\{profile}.yml"
}

///|
/// 配置文件位置覆盖键（ConfigConstants.java:69 `CFG_CONFIG_LOCATION`）。
pub fn config_location_key() -> String {
  "nop.config.location"
}

///|
/// 活动 profile 键（ApiConfigs CFG_PROFILE；ConfigStarter.java:283-287 注释钉定
/// 变量名 `"nop.profile"`）。
pub fn profile_key() -> String {
  "nop.profile"
}

///|
/// 父 profile 列表键（ApiConfigs CFG_PROFILE_PARENT；ConfigStarter.java:291-293）。
pub fn profile_parent_key() -> String {
  "nop.profile.parent"
}

///|
fn source_str_value(source : &ConfigSource, key : String) -> String? {
  match ConfigSource::get_config_values(source).get(key) {
    Some(cv) =>
      match cv.value {
        @value.VStr(s) => Some(s)
        _ => None
      }
    None => None
  }
}

///|
fn load_values(
  path : String,
  loader : &PropsLoader,
) -> Map[String, ConfigValue]? {
  let props = PropsLoader::load_props(loader, path) catch {
    ConfigError::ELoadFailed(_, _) => return None
  }
  let values : Map[String, ConfigValue] = Map([])
  for k, v in props {
    values[k] = { loc: Some(path), value: v, }
  }
  Some(values)
}

///|
/// bootstrap 装配（ConfigStarter.java:243-247 投影）：加载失败（含缺失）→
/// warn + **空 source**（非 fail；warn 面降级为宿主日志，本面只承载空 source 形态）。
pub fn bootstrap_config_source(loader : &PropsLoader) -> &ConfigSource {
  let path = bootstrap_yaml_path()
  match load_values(path, loader) {
    Some(values) => StaticConfigSource::new(path, values)
    None =>
      // 上游 LOG.warn("nop.config.no-bootstrap-config-file") 后返回空 source。
      StaticConfigSource::new(path, Map([]))
  }
}

///|
/// 基座装配（ConfigStarter.java:108-114 投影）：CompositeConfigSource 列表序 =
/// 优先级高→低 = env > sysprops > bootstrap.yaml（先列者胜，见 CompositeConfigSource 语义）。
pub fn assemble_base_composite(
  env : EnvConfigSourceLoader,
  sysprops : SysPropConfigSourceLoader,
  file_loader : &PropsLoader,
) -> CompositeConfigSource {
  let env_source : &ConfigSource = env.load_config_source()
  let props_source : &ConfigSource = sysprops.load_config_source()
  let bootstrap_source : &ConfigSource = bootstrap_config_source(file_loader)
  CompositeConfigSource::new([env_source, props_source, bootstrap_source])
}

///|
/// profile 解析（ConfigStarter.java:283-303 投影）：`nop.profile` app source 优先、
/// base 兜底；`nop.profile.parent` csv 同序；结果 = [profile, parents...]（可空）。
pub fn resolve_profiles(
  app_source : &ConfigSource,
  base_source : &ConfigSource,
) -> Array[String] {
  let mut profile = match source_str_value(app_source, profile_key()) {
    Some(s) => s
    None => ""
  }
  if profile.is_empty() {
    profile = match source_str_value(base_source, profile_key()) {
      Some(s) => s
      None => ""
    }
  }
  let parents = csv_values(app_source, profile_parent_key())
  let parents = if parents.is_empty() {
    csv_values(base_source, profile_parent_key())
  } else {
    parents
  }
  let profiles : Array[String] = []
  if !profile.is_empty() {
    profiles.push(profile)
  }
  for p in parents {
    profiles.push(p)
  }
  profiles
}

///|
fn csv_values(source : &ConfigSource, key : String) -> Array[String] {
  let ret : Array[String] = []
  match source_str_value(source, key) {
    Some(csv) =>
      for part in split_csv(csv) {
        ret.push(part)
      }
    None => ()
  }
  ret
}

///|
fn split_csv(csv : String) -> Array[String] {
  let ret : Array[String] = []
  let mut cur = ""
  for ch in csv {
    if ch == ',' {
      if !cur.is_empty() {
        ret.push(cur)
      }
      cur = ""
    } else {
      cur = cur + ch.to_string()
    }
  }
  if !cur.is_empty() {
    ret.push(cur)
  }
  ret
}

///|
/// 应用主配置装配（ConfigStarter.java:424-433 投影）：`nop.config.location` 覆盖
/// （基座解析，缺省 application.yaml）；加载失败 → `.yml` 回退；两者皆缺 →
/// 空 source（上游对不存在 resource 装载得空 source，非 fail）。
pub fn app_config_source(
  base : &ConfigSource,
  loader : &PropsLoader,
) -> &ConfigSource {
  let path = match source_str_value(base, config_location_key()) {
    Some(p) => p
    None => application_yaml_path()
  }
  match load_values(path, loader) {
    Some(values) => StaticConfigSource::new(path, values)
    None => {
      let yml_path = application_yml_path()
      match load_values(yml_path, loader) {
        Some(values) => StaticConfigSource::new(yml_path, values)
        None => StaticConfigSource::new(application_yaml_path(), Map([]))
      }
    }
  }
}

///|
/// per-profile 应用配置文件（ConfigStarter.java:434-441 投影）：
/// 每 profile 独立 source（yaml → yml 回退）；文件缺失 → 跳过（上游对不存在
/// resource 装载得空 source；此处空 source 不入列表，语义等价、噪声更小）。
pub fn app_profile_config_sources(
  profiles : Array[String],
  loader : &PropsLoader,
) -> Array[&ConfigSource] {
  let ret : Array[&ConfigSource] = []
  for profile in profiles {
    let yaml_path = app_profile_yaml_path(profile)
    match load_values(yaml_path, loader) {
      Some(values) => ret.push(StaticConfigSource::new(yaml_path, values))
      None => {
        let yml_path = app_profile_yml_path(profile)
        match load_values(yml_path, loader) {
          Some(values) => ret.push(StaticConfigSource::new(yml_path, values))
          None => ()
        }
      }
    }
  }
  ret
}

///|
/// hasProfilePrefixedVars 投影（ConfigStarter.java:191-208）：source 值集合含
/// `%` 前缀键 = 需要 profile 包裹。
pub fn has_profile_prefixed_vars(source : &ConfigSource) -> Bool {
  for key, _ in ConfigSource::get_config_values(source) {
    for ch in key {
      if ch == '%' {
        return true
      }
      break
    }
  }
  false
}

///|
/// per-source profile 包裹（ConfigStarter.java:191-208 投影）：profiles 非空时，
/// 仅含 `%` 前缀键的 source 包 ProfileConfigSource，其余原样——高优先级 source 的
/// 非 profile 值可覆盖低优先级 source 的 profile 专有值（上游注释同义）。
pub fn wrap_profile_sources(
  profiles : Array[String],
  sources : Array[&ConfigSource],
) -> Array[&ConfigSource] {
  if profiles.is_empty() {
    return sources
  }
  let ret : Array[&ConfigSource] = []
  for source in sources {
    if has_profile_prefixed_vars(source) {
      ret.push(ProfileConfigSource::new(profiles, source))
    } else {
      ret.push(source)
    }
  }
  ret
}
