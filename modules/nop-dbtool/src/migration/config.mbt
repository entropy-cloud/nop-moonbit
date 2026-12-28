/// nop-dbtool/migration：`nop.db.migration.*` 公开配置键接线（§4.4 第 2 层）——
/// 上游探针钉同包头注：`core/MigrationEntryConfig.java` L52–L65（15 键同名同
/// 语义，不得静默改名 + 默认值逐键）+ `core/BeforeImageLimits.java` DEFAULT_MAX_
/// ROWS=10000 / DEFAULT_MAX_BYTES=1024*1024 + `DbMigrationErrors.java` ENTRY_CONFIG_
/// INVALID 面。
///
/// INV-MC1（15 键封闭面）：enabled/startup.enabled/locations/query-spaces/fail-fast/
///   startup-fail-policy/allow-destructive-rollback/sql-escape-hatch/parse-mode/
///   location-modes/capture-before-image/before-image.max-rows/before-image.max-bytes/
///   out-of-order/baseline-version——键名逐字、默认值逐字（`@cfg:` 缺省形）。
/// INV-MC2（零重实现）：Boolean/Integer 词法检查复用 nop-config `TypedConfigVar::
///   check`/`boot_rejections`/`runtime_rejection`（var-convert-to-type-fail 面）；
///   枚举白名单拒绝复用 `ERR_CONFIG_VALUE_NOT_ALLOW_LIST` 常量；值/类型不符复用
///   `ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED` 常量——本包不重写任何校验器核。
/// INV-MC3（exact-string 门）：enabled/startup.enabled = 上游 isEnabled
///   isExactTrue 语义——仅字符串 "true" 使能，TRUE/1/y 不使能、不报错。
/// INV-MC4（严格枚举键）：parse-mode(strict|legacy)/sql-escape-hatch(forbid|allow)/
///   out-of-order(fail|ignore|execute)/startup-fail-policy(fail|warn|ignore)/
///   capture-before-image(never|destructive|always) 白名单外 = 值拒绝（entry-config-
///   invalid 语族 + config not-allow-list 码面复用，二选一形以 ConfigRejection 载体
///   返回，宿主决定呈现时机）。

///|
/// 15 公开键（INV-MC1；MigrationEntryConfig.CONFIG_* 逐字）。
pub const CFG_MIGRATION_ENABLED : String = "nop.db.migration.enabled"

///|
pub const CFG_MIGRATION_STARTUP_ENABLED : String = "nop.db.migration.startup.enabled"

///|
pub const CFG_MIGRATION_LOCATIONS : String = "nop.db.migration.locations"

///|
pub const CFG_MIGRATION_QUERY_SPACES : String = "nop.db.migration.query-spaces"

///|
pub const CFG_MIGRATION_FAIL_FAST : String = "nop.db.migration.fail-fast"

///|
pub const CFG_MIGRATION_STARTUP_FAIL_POLICY : String = "nop.db.migration.startup-fail-policy"

///|
pub const CFG_MIGRATION_ALLOW_DESTRUCTIVE_ROLLBACK : String = "nop.db.migration.allow-destructive-rollback"

///|
pub const CFG_MIGRATION_SQL_ESCAPE_HATCH : String = "nop.db.migration.sql-escape-hatch"

///|
pub const CFG_MIGRATION_PARSE_MODE : String = "nop.db.migration.parse-mode"

///|
pub const CFG_MIGRATION_LOCATION_MODES : String = "nop.db.migration.location-modes"

///|
pub const CFG_MIGRATION_CAPTURE_BEFORE_IMAGE : String = "nop.db.migration.capture-before-image"

///|
pub const CFG_MIGRATION_BEFORE_IMAGE_MAX_ROWS : String = "nop.db.migration.before-image.max-rows"

///|
pub const CFG_MIGRATION_BEFORE_IMAGE_MAX_BYTES : String = "nop.db.migration.before-image.max-bytes"

///|
pub const CFG_MIGRATION_OUT_OF_ORDER : String = "nop.db.migration.out-of-order"

///|
pub const CFG_MIGRATION_BASELINE_VERSION : String = "nop.db.migration.baseline-version"

///|
/// 默认值面（@InjectValue "@cfg:…|<default>" 逐字 + BeforeImageLimits 默认）。
pub const DEFAULT_BEFORE_IMAGE_MAX_ROWS : String = "10000"

///|
pub const DEFAULT_BEFORE_IMAGE_MAX_BYTES : String = "1048576"

///|
/// 入口配置载体（MigrationEntryConfig 投影：原始值 + 语义解析）。
#derive(Eq, @debug.Debug)
pub(all) struct MigrationEntryConfig {
  mut enabled : String
  mut startup_enabled : String
  mut locations : Array[String]
  mut query_spaces : Array[String]
  mut fail_fast : String
  mut startup_fail_policy : String
  mut allow_destructive_rollback : String
  mut sql_escape_hatch : String
  mut parse_mode : String
  mut location_modes : Array[String]
  mut capture_before_image : String
  mut before_image_max_rows : String
  mut before_image_max_bytes : String
  mut out_of_order : String
  mut baseline_version : String
}

///|
/// 默认入口配置（@cfg 缺省形逐键）。
pub fn MigrationEntryConfig::new() -> MigrationEntryConfig {
  {
    enabled: "false",
    startup_enabled: "false",
    locations: [],
    query_spaces: [],
    fail_fast: "true",
    startup_fail_policy: "fail",
    allow_destructive_rollback: "false",
    sql_escape_hatch: "forbid",
    parse_mode: "strict",
    location_modes: [],
    capture_before_image: "destructive",
    before_image_max_rows: DEFAULT_BEFORE_IMAGE_MAX_ROWS,
    before_image_max_bytes: DEFAULT_BEFORE_IMAGE_MAX_BYTES,
    out_of_order: "fail",
    baseline_version: "",
  }
}

///|
/// 路径开关（isEnabled isExactTrue：仅 "true" 使能，INV-MC3）。
pub fn MigrationEntryConfig::is_enabled(self : MigrationEntryConfig) -> Bool {
  self.enabled == "true"
}

///|
/// 启动开关（isStartupEnabled 同形，独立于 enabled）。
pub fn MigrationEntryConfig::is_startup_enabled(
  self : MigrationEntryConfig,
) -> Bool {
  self.startup_enabled == "true"
}

///|
/// fail-fast 解析（严格 Boolean 词面；非法 = false 上游 getFailFast 投影不静默
/// 使能——词法合法性由 typed 检查面承载）。
pub fn MigrationEntryConfig::is_fail_fast(self : MigrationEntryConfig) -> Bool {
  self.fail_fast == "true"
}

///|
/// 生效 querySpaces：trim、去空白、去重、声明序（MigrationEntryConfig
/// getQuerySpaces 语义）。
pub fn MigrationEntryConfig::effective_query_spaces(
  self : MigrationEntryConfig,
) -> Array[String] {
  normalize_list(self.query_spaces)
}

///|
/// 生效 locations：trim、去空白、去重、声明序。
pub fn MigrationEntryConfig::effective_locations(
  self : MigrationEntryConfig,
) -> Array[String] {
  normalize_list(self.locations)
}

///|
fn normalize_list(raw : Array[String]) -> Array[String] {
  let seen : Map[String, Bool] = Map([])
  let ret : Array[String] = []
  for item in raw {
    let trimmed = trim_ascii(item)
    if trimmed != "" && !seen.contains(trimmed) {
      seen.set(trimmed, true)
      ret.push(trimmed)
    }
  }
  ret
}

///|
fn trim_ascii(s : String) -> String {
  let buf = StringBuilder()
  let mut seen_non_space = false
  for ch in s {
    if ch != ' ' && ch != '\t' {
      seen_non_space = true
    }
    if seen_non_space {
      buf.write_char(ch)
    }
  }
  // 尾部空白剥离
  let out = buf.to_string()
  let chars : Array[Char] = []
  for ch in out {
    chars.push(ch)
  }
  let mut end = chars.length()
  while end > 0 && (chars[end - 1] == ' ' || chars[end - 1] == '\t') {
    end -= 1
  }
  let buf2 = StringBuilder()
  for i in 0..<end {
    buf2.write_char(chars[i])
  }
  buf2.to_string()
}

///|
/// 类型化变量面（INV-MC2）：Boolean/Integer 键 → nop-config TypedConfigVar。
/// 时机投影：两路径开关（if-property boot 装配消费位）= BootEager；其余注入键 =
/// RuntimeLazy（上游 @InjectValue 惰性注入形）。
pub fn migration_typed_config_vars() -> Array[@source.TypedConfigVar] {
  [
    @source.TypedConfigVar::new(
      CFG_MIGRATION_ENABLED,
      "Boolean",
      @source.BootEager,
    ),
    @source.TypedConfigVar::new(
      CFG_MIGRATION_STARTUP_ENABLED,
      "Boolean",
      @source.BootEager,
    ),
    @source.TypedConfigVar::new(
      CFG_MIGRATION_FAIL_FAST,
      "Boolean",
      @source.RuntimeLazy,
    ),
    @source.TypedConfigVar::new(
      CFG_MIGRATION_ALLOW_DESTRUCTIVE_ROLLBACK,
      "Boolean",
      @source.RuntimeLazy,
    ),
    @source.TypedConfigVar::new(
      CFG_MIGRATION_BEFORE_IMAGE_MAX_ROWS,
      "Integer",
      @source.RuntimeLazy,
    ),
    @source.TypedConfigVar::new(
      CFG_MIGRATION_BEFORE_IMAGE_MAX_BYTES,
      "Integer",
      @source.RuntimeLazy,
    ),
  ]
}

///|
/// 白名单键面（INV-MC4）：key → 允许值封闭表。
pub fn migration_allow_list(key : String) -> Array[String]? {
  match key {
    CFG_MIGRATION_PARSE_MODE => Some(["strict", "legacy"])
    CFG_MIGRATION_SQL_ESCAPE_HATCH => Some(["forbid", "allow"])
    CFG_MIGRATION_OUT_OF_ORDER => Some(["fail", "ignore", "execute"])
    CFG_MIGRATION_STARTUP_FAIL_POLICY => Some(["fail", "warn", "ignore"])
    CFG_MIGRATION_CAPTURE_BEFORE_IMAGE =>
      Some(["never", "destructive", "always"])
    _ => None
  }
}

///|
/// boot 装配期拒绝检查（复用 nop-config `boot_rejections`；resolve = 注入的生效
/// 值解析闭包——env > sysprops > bootstrap.yaml 优先级由调用方装配）。仅返回
/// BootEager 键的类型拒绝。
pub fn entry_config_boot_rejections(
  resolve : (String) -> String?,
) -> Array[@source.ConfigRejection] {
  @source.boot_rejections(migration_typed_config_vars(), resolve)
}

///|
/// 运行时拒绝检查（复用 nop-config `runtime_rejection`）：RuntimeLazy 键惰性读取
/// 时的类型拒绝面。
pub fn entry_config_runtime_rejection(
  key : String,
  raw : String,
) -> @source.ConfigRejection? {
  for spec in migration_typed_config_vars() {
    if spec.key() == key {
      return @source.runtime_rejection(spec, raw)
    }
  }
  None
}

///|
/// 白名单拒绝（INV-MC4 + INV-MC2 零重实现）：key 在封闭白名单表内而 raw 不在
/// 允许值集 → ConfigRejection（码 = 复用 @source.ERR_CONFIG_VALUE_NOT_ALLOW_LIST）。
pub fn entry_config_allow_list_rejection(
  key : String,
  raw : String,
) -> @source.ConfigRejection? {
  match migration_allow_list(key) {
    None => None
    Some(allowed) => {
      let mut ok = false
      for item in allowed {
        if item == raw {
          ok = true
        }
      }
      if ok {
        None
      } else {
        Some({
          code: @source.ERR_CONFIG_VALUE_NOT_ALLOW_LIST,
          key,
          type_name: "String",
          raw,
          phase: @source.RuntimeLazy,
        })
      }
    }
  }
}

///|
/// 值/类型不符拒绝（INV-MC2：复用 @source.ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED
/// 常量面）：列表键（locations/query-spaces/location-modes）收到非 list 结构类别
/// 的注入值 = 类型不符（上游 List<String> @InjectValue 投影；kind = 宿主配置源
/// 对 ConfigValue 结构类别的投影词汇：string/bool/int/list/other）。
pub fn entry_config_type_rejection(
  key : String,
  kind : String,
  type_name : String,
) -> @source.ConfigRejection? {
  let is_list_key = key == CFG_MIGRATION_LOCATIONS ||
    key == CFG_MIGRATION_QUERY_SPACES ||
    key == CFG_MIGRATION_LOCATION_MODES
  if is_list_key && kind != "list" {
    return Some({
      code: @source.ERR_CONFIG_VALUE_TYPE_NOT_SAME_AS_DEFINED,
      key,
      type_name,
      raw: kind,
      phase: @source.RuntimeLazy,
    })
  }
  None
}
