/// source 包：IConfigSource 族移植（上游探针锚：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2
/// /nop-core-framework/nop-config/src/main/java/io/nop/config/source/ 逐文件核实，ISS-0045）。
///
/// 覆盖语义钉定（Draft Review 约束①）：
/// CompositeConfigSource 列表序 = 优先级高→低、先列者胜——
/// 上游 getConfigValues() 从列表尾向头逆序 putAll（后 put 不覆盖先 put，
/// 即先列者最终胜出）；getConfigVar(name) 前向首中即返回，同一语义两证。
/// ProfileConfigSource（Draft Review 约束②）：非目录约定，实为 %profile.key
/// 前缀键解析——每 source 独立解析再由 Composite 合并；profile 列表在构造期
/// 逆序（上游 CollectionHelper.reverseList），探测前向遍历逆序列表 = 后列 profile 胜。
/// 目录约定（应用配置目录/App 面配置文件发现）属 ConfigStarter 面 = 降级声明。
/// 工具链事实（WI5 先例）：struct 可变字段不可用 → 可变值集合以单元素 Array cell 承载。

///|
/// ValueWithLocation 投影：上游 io.nop.commons.util.objects.ValueWithLocation
/// 的最小面（loc + value）。loc 为资源定位文本（上游 SourceLocation），
/// 本 WI 承载为可空 String（文件源填路径，动态源 None）。
#derive(Eq, Debug)
pub(all) struct ConfigValue {
  loc : String?
  value : @value.Value
}

///|
pub fn ConfigValue::of(value : @value.Value) -> ConfigValue {
  { loc: None, value, }
}

///|
/// ERR_CONFIG 族最小错误域（上游 ConfigErrors.java 聚合形态的子集）。
pub(all) suberror ConfigError {
  ELoadFailed(String, String)
}

///|
/// IConfigSource 移植：configVars 为不变集合——只整体替换、不逐项修改
/// （上游 javadoc 钉定语义）。add_on_change 对齐上游 addOnChange 回调登记面。
/// pub(open)：dyn 包 DynamicConfigSource 需跨包 impl（WI2/WI21 工具链先例）。
pub(open) trait ConfigSource {
  fn get_config_values(Self) -> Map[String, ConfigValue]
  fn add_on_change(Self, () -> Unit) -> Unit
}

///|
/// 静态源（上游 source/StaticConfigSource.java 投影）：构造即定值集合，
/// 变更回调为空操作（上游 StaticConfigSource.addOnChange 空实现同形）。
/// 另作为测试与组合面最小源构件。
pub struct StaticConfigSource {
  source_name : String
  values : Map[String, ConfigValue]
}

///|
pub fn StaticConfigSource::new(
  source_name : String,
  values : Map[String, ConfigValue],
) -> StaticConfigSource {
  { source_name, values, }
}

///|
pub fn StaticConfigSource::get_name(self : StaticConfigSource) -> String {
  self.source_name
}

///|
pub impl ConfigSource for StaticConfigSource with fn get_config_values(
  self : StaticConfigSource,
) -> Map[String, ConfigValue] {
  self.values
}

///|
pub impl ConfigSource for StaticConfigSource with fn add_on_change(
  _self : StaticConfigSource,
  _callback : () -> Unit,
) -> Unit {
  ()
}

///|
/// 注入 loader 契约（上游 IConfigSourceLoader 投影）：文件 IO 全注入、
/// stub 可测试（计划 Non-Goal：OS 文件 watch = 宿主）。
pub(open) trait PropsLoader {
  fn load_props(Self, path : String) -> Map[String, @value.Value] raise ConfigError
}

///|
pub(open) trait TextLoader {
  fn load_text(Self, path : String) -> String raise ConfigError
}

///|
/// JSON props loader（上游 PropsFileConfigSource 走 JsonTool.parseBean 的实态投影）：
/// 经注入 TextLoader 取文件文本 → nop-serialization json 值域解析
/// （value_from_json_text，Draft Review 证实「复用 nop-serialization」裁决）→
/// 顶层 VMap 键值展开为扁平 props。非 JSON 对象顶层 → ELoadFailed
/// （上游 bean 解析失败抛 NopException 同形）。
pub struct JsonPropsLoader {
  loader : &TextLoader
}

///|
pub fn JsonPropsLoader::new(loader : &TextLoader) -> JsonPropsLoader {
  { loader, }
}

///|
pub impl PropsLoader for JsonPropsLoader with fn load_props(
  self : JsonPropsLoader,
  path : String,
) -> Map[String, @value.Value] raise ConfigError {
  let text = TextLoader::load_text(self.loader, path)
  let v = @json.value_from_json_text(text~) catch {
    @json.JsonCodecError::JsonDecodeFailed(msg) =>
      raise ConfigError::ELoadFailed(path, "json parse fail: \{msg}")
    @json.JsonCodecError::JsonDuplicateKey(key) =>
      raise ConfigError::ELoadFailed(path, "json duplicate key: \{key}")
  }
  match v {
    @value.VMap(m) => m
    _ =>
      raise ConfigError::ELoadFailed(path, "json props root is not an object")
  }
}

///|
/// PropsFileConfigSource 移植（上游 source/file/PropsFileConfigSource.java）：
/// paths 按序加载、逐路径 putAll——同键后路径覆盖先路径（上游 ret.putAll 实态）。
/// 值集合构造期一次加载；reload 为显式重载契约（上游 refreshInterval 定期重载 =
/// OS/定时面降级，变更经 dyn 包显式 reload/set_config_vars 契约承载）。
pub struct PropsFileConfigSource {
  paths : Array[String]
  values_cell : Array[Map[String, ConfigValue]]
  listeners : Array[() -> Unit]
}

///|
pub fn PropsFileConfigSource::new(
  paths : Array[String],
  loader : &PropsLoader,
) -> PropsFileConfigSource raise ConfigError {
  { paths, values_cell: [load_props_values(paths, loader)], listeners: [], }
}

///|
fn load_props_values(
  paths : Array[String],
  loader : &PropsLoader,
) -> Map[String, ConfigValue] raise ConfigError {
  let values : Map[String, ConfigValue] = Map([])
  for path in paths {
    let props = PropsLoader::load_props(loader, path)
    for k, v in props {
      values[k] = { loc: Some(path), value: v, }
    }
  }
  values
}

///|
pub fn PropsFileConfigSource::get_paths(
  self : PropsFileConfigSource,
) -> Array[String] {
  self.paths
}

///|
/// 显式 reload 契约：以注入 loader 重新加载同一路径集、整体替换值集合
/// （不变集合只整体替换——上游 IConfigSource javadoc 钉定语义）并触发回调。
pub fn PropsFileConfigSource::reload(
  self : PropsFileConfigSource,
  loader : &PropsLoader,
) -> Unit raise ConfigError {
  self.values_cell[0] = load_props_values(self.paths, loader)
  for cb in self.listeners {
    cb()
  }
}

///|
pub impl ConfigSource for PropsFileConfigSource with fn get_config_values(
  self : PropsFileConfigSource,
) -> Map[String, ConfigValue] {
  self.values_cell[0]
}

///|
pub impl ConfigSource for PropsFileConfigSource with fn add_on_change(
  self : PropsFileConfigSource,
  callback : () -> Unit,
) -> Unit {
  self.listeners.push(callback)
}

///|
/// KeyFileConfigSource 移植（上游 source/file/KeyFileConfigSource.java）：
/// 文件名 → 文件全文（VStr）的键值面；同键后路径覆盖（上游 ret.put + 告警，
/// 本移植覆盖保留、告警面 = 宿主日志降级）。
pub struct KeyFileConfigSource {
  values_cell : Array[Map[String, ConfigValue]]
  listeners : Array[() -> Unit]
}

///|
pub fn KeyFileConfigSource::new(
  paths : Array[String],
  loader : &TextLoader,
) -> KeyFileConfigSource raise ConfigError {
  let values : Map[String, ConfigValue] = Map([])
  for path in paths {
    let name = key_file_base_name(path)
    let text = TextLoader::load_text(loader, path)
    values[name] = { loc: Some(path), value: @value.VStr(text), }
  }
  { values_cell: [values], listeners: [], }
}

///|
fn key_file_base_name(path : String) -> String {
  let idx = find_last_char(path, '/')
  if idx < 0 {
    path
  } else {
    substring_from(path, idx + 1)
  }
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
fn find_last_char(s : String, target : Char) -> Int32 {
  let mut idx = -1
  let mut i = 0
  for ch in s {
    if ch == target {
      idx = i
    }
    i += 1
  }
  idx
}

///|
pub fn KeyFileConfigSource::reload(
  self : KeyFileConfigSource,
  loader : &TextLoader,
) -> Unit raise ConfigError {
  let values : Map[String, ConfigValue] = Map([])
  for k, cv in self.values_cell[0] {
    let path = match cv.loc {
      Some(p) => p
      None => continue
    }
    let text = TextLoader::load_text(loader, path)
    values[k] = { loc: Some(path), value: @value.VStr(text), }
  }
  self.values_cell[0] = values
  for cb in self.listeners {
    cb()
  }
}

///|
pub impl ConfigSource for KeyFileConfigSource with fn get_config_values(
  self : KeyFileConfigSource,
) -> Map[String, ConfigValue] {
  self.values_cell[0]
}

///|
pub impl ConfigSource for KeyFileConfigSource with fn add_on_change(
  self : KeyFileConfigSource,
  callback : () -> Unit,
) -> Unit {
  self.listeners.push(callback)
}

///|
/// ProfileConfigSource 移植（上游 source/ProfileConfigSource.java，约束②）：
/// profiles 构造期逆序存储（上游 CollectionHelper.reverseList）→
/// 探测前向遍历 = 后列 profile 胜（同键多 profile 命中取后者）。
/// 解析规则：无前缀键原样透传；'%profile.key' 前缀键收集候选键名
/// （无 '.' 的 '%' 键跳过——上游 `pos < 0 return` 实态）；候选键按
/// 逆序 profile 列表探测 '%' + profile + '.' + key，首中即胜出覆盖透传值。
/// 每 source 独立解析（getConfigValues 纯函数面），合并由 CompositeConfigSource 承载。
pub struct ProfileConfigSource {
  profiles : Array[String]
  source : &ConfigSource
}

///|
pub fn ProfileConfigSource::new(
  profiles : Array[String],
  source : &ConfigSource,
) -> ProfileConfigSource {
  let reversed : Array[String] = []
  let mut i = profiles.length() - 1
  while i >= 0 {
    reversed.push(profiles[i])
    i -= 1
  }
  { profiles: reversed, source, }
}

///|
pub fn ProfileConfigSource::get_profiles(
  self : ProfileConfigSource,
) -> Array[String] {
  self.profiles
}

///|
pub impl ConfigSource for ProfileConfigSource with fn get_config_values(
  self : ProfileConfigSource,
) -> Map[String, ConfigValue] {
  let vars = ConfigSource::get_config_values(self.source)
  let ret : Map[String, ConfigValue] = Map([])
  let keys : Array[String] = []
  for name, v in vars {
    let mut prefixed = false
    for ch in name {
      if ch == '%' {
        prefixed = true
      }
      break
    }
    if prefixed {
      let pos = find_char(name, '.')
      if pos < 0 {
        continue
      }
      keys.push(substring_from(name, pos + 1))
      continue
    }
    ret[name] = v
  }
  for key in keys {
    for profile in self.profiles {
      let override_name = "%\{profile}.\{key}"
      match vars.get(override_name) {
        Some(vl) => {
          ret[key] = vl
          break
        }
        None => ()
      }
    }
  }
  ret
}

///|
pub impl ConfigSource for ProfileConfigSource with fn add_on_change(
  self : ProfileConfigSource,
  callback : () -> Unit,
) -> Unit {
  ConfigSource::add_on_change(self.source, callback)
}

///|
/// CompositeConfigSource 移植（上游 source/CompositeConfigSource.java，约束①）：
/// get_config_values 从列表尾向头逆序 putAll → 先列者胜（列表序 = 优先级高→低）；
/// get_config_var 前向首中即返回（同一语义的直查面）。
pub struct CompositeConfigSource {
  sources : Array[&ConfigSource]
}

///|
pub fn CompositeConfigSource::new(
  sources : Array[&ConfigSource],
) -> CompositeConfigSource {
  { sources, }
}

///|
pub fn CompositeConfigSource::get_sources(
  self : CompositeConfigSource,
) -> Array[&ConfigSource] {
  self.sources
}

///|
pub fn CompositeConfigSource::get_config_var(
  self : CompositeConfigSource,
  name : String,
) -> ConfigValue? {
  for source in self.sources {
    match ConfigSource::get_config_values(source).get(name) {
      Some(v) => return Some(v)
      None => ()
    }
  }
  None
}

///|
pub impl ConfigSource for CompositeConfigSource with fn get_config_values(
  self : CompositeConfigSource,
) -> Map[String, ConfigValue] {
  let ret : Map[String, ConfigValue] = Map([])
  let mut i = self.sources.length() - 1
  while i >= 0 {
    let s = self.sources[i]
    for k, v in ConfigSource::get_config_values(s) {
      ret[k] = v
    }
    i -= 1
  }
  ret
}

///|
pub impl ConfigSource for CompositeConfigSource with fn add_on_change(
  self : CompositeConfigSource,
  callback : () -> Unit,
) -> Unit {
  for s in self.sources {
    ConfigSource::add_on_change(s, callback)
  }
}
