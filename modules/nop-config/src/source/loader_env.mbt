/// 注入式 env/sysprops source loader（WI1 增量②）——上游探针锚 @5b0e96ca2489a6df411fd9bd87d782e1d67149e2：
/// nop-core-framework/nop-config/src/main/java/io/nop/config/source/EnvConfigSourceLoader.java:26-34
/// （遍历 env 集合，键经 envToConfigVar，isValidConfigVar 不过滤丢弃，
/// 值入 StaticConfigSource("env", …)）；
/// SysPropertyConfigSourceLoader.java:23-34（键经 normalizeConfigVar 后过
/// isValidConfigVar，StaticConfigSource("properties", …)，键名不做 env 映射）。
///
/// 真实 FS/进程环境读取 = 宿主（计划 Non-Goal / scope §4.4 尾段）：
/// env / -D 键值经 `() -> Map[String, String]` 闭包注入，不读宿主。

///|
/// env 通道 loader：注入闭包返回进程环境面投影（测试 = stub 闭包；宿主 = 真实 env）。
pub(all) struct EnvConfigSourceLoader {
  env_vars : () -> Map[String, String]
}

///|
pub fn EnvConfigSourceLoader::new(
  env_vars : () -> Map[String, String],
) -> EnvConfigSourceLoader {
  { env_vars, }
}

///|
/// 装载 env source（EnvConfigSourceLoader.java:26-34 实态投影）：
/// 键经 env_to_config_var 映射，非法配置变量名跳过（非 fail），
/// loc 承载 "env"（上游 SourceLocation.fromClass(EnvConfigSourceLoader) 的降级投影）。
pub fn EnvConfigSourceLoader::load_config_source(
  self : EnvConfigSourceLoader,
) -> StaticConfigSource {
  let ret : Map[String, ConfigValue] = Map([])
  for key, value in (self.env_vars)() {
    let name = env_to_config_var(key)
    if !is_valid_config_var(name) {
      continue
    }
    ret[name] = { loc: Some("env"), value: @value.VStr(value), }
  }
  StaticConfigSource::new("env", ret)
}

///|
/// sysprops 通道 loader：注入闭包返回 -D 系统属性面投影。
pub(all) struct SysPropConfigSourceLoader {
  sys_props : () -> Map[String, String]
}

///|
pub fn SysPropConfigSourceLoader::new(
  sys_props : () -> Map[String, String],
) -> SysPropConfigSourceLoader {
  { sys_props, }
}

///|
/// 装载 sysprops source（SysPropertyConfigSourceLoader.java:23-34 实态投影）：
/// 键经 normalize_config_var 归一 + is_valid_config_var 过滤（跳过非 fail），
/// **键名不做 env 下划线映射**（两通道映射规则互异——上游两 loader 各自实现）。
pub fn SysPropConfigSourceLoader::load_config_source(
  self : SysPropConfigSourceLoader,
) -> StaticConfigSource {
  let ret : Map[String, ConfigValue] = Map([])
  for key, value in (self.sys_props)() {
    let name = normalize_config_var(key)
    if !is_valid_config_var(name) {
      continue
    }
    ret[name] = { loc: Some("sysprops"), value: @value.VStr(value), }
  }
  StaticConfigSource::new("properties", ret)
}
