/// WI2 契约扩展（本计划 Closed Adjudication ②(b)/(c)/(d)）：`_module` 标记投影 +
/// 同路径多模块冲突显式拒绝 + 模块启禁用 + first-match 发现。
/// 上游锚 @5b0e96ca2489a6df411fd9bd87d782e1d67149e2（ISS-0045 形 pin）：
/// DeltaResourceStoreBuilder.java:149-151/:226-228/:277-278、CoreErrors.java:574、
/// ModuleManager.java:76-90、CoreInitialization.java:273-277、ResourceHelper.java:107-110/:168-171。

///|
/// 模块标记文件名：`_module`。
pub const MODULE_MARKER : String = "_module"

///|
/// moduleId 提取（Java ResourceHelper.getModuleIdFromStdPath :187-200 对应）：
/// `/{modA}/{modB}/…` → `modA/modB`（取前两段）；无第二段时返回整条路径
/// （Java pos2<0 分支同形）；含 `:` 的路径（Java indexOf(':')>0 → null）或退化
/// 路径 → `VfsBadPath`。
pub fn module_id_from_std_path(path : String) -> String raise @path.VfsError {
  let p = @path.normalize(path)
  if p.contains(":") {
    raise @path.VfsError::VfsBadPath(p)
  }
  if p.length() <= 1 {
    raise @path.VfsError::VfsBadPath(p)
  }
  let segs : Array[String] = []
  for seg in p.split("/") {
    segs.push(seg.to_owned())
  }
  // segs[0] == ""（normalize 保证 `/` 前缀）；第二段缺失 → 返回整条路径（Java pos2<0 同形）
  if segs.length() < 3 {
    if segs.length() == 2 && segs[1].length() > 0 {
      return p
    }
    raise @path.VfsError::VfsBadPath(p)
  }
  segs[1] + "/" + segs[2]
}

///|
/// moduleName 提取（Java ResourceHelper.getModuleName :168-171 对应）：
/// moduleId 的 `/` → `-`（`/xapp/oa/_module` → `xapp-oa`）。
pub fn module_name(path : String) -> String raise @path.VfsError {
  let mid = module_id_from_std_path(path)
  let out = StringBuilder()
  for ch in mid {
    out.write_string(if ch == '/' { "-" } else { ch.to_string() })
  }
  out.to_string()
}

///|
/// 同路径多模块冲突登记表（Java buildInMemoryStore 的 addResourceIfAbsent + 冲突检查
/// 对应，DeltaResourceStoreBuilder.java:149-151/:226-228）。
/// 同路径不同模块二次注册：`/_module` 结尾路径 allow-duplicate（:277-278）；
/// `check_duplicate=false` 降级放行（CoreConfigs.java:236-237 配置位投影）；
/// 其余 → `VfsDuplicateResource`（CoreErrors.java:574）。同模块重复注册幂等。
pub struct ModuleResourceRegistry {
  owners : Map[String, String]
  check_duplicate : Bool
}

///|
/// 构造：`check_duplicate` 对应 Java CFG_CHECK_DUPLICATE_VFS_RESOURCE（默认 true）。
pub fn ModuleResourceRegistry::new(
  check_duplicate~ : Bool = true,
) -> ModuleResourceRegistry {
  { owners: Map([]), check_duplicate, }
}

///|
/// 路径是否 allow-duplicate：`/_module` 结尾（Java isAllowDuplicate :277-278 逐形对应）。
pub fn is_allow_duplicate(path : String) -> Bool raise @path.VfsError {
  @path.normalize(path).has_suffix("/" + MODULE_MARKER)
}

///|
/// 登记资源来源模块；同路径冲突按上述契约显式拒绝/放行。路径先归一化（INV-R1）。
pub fn ModuleResourceRegistry::register(
  self : ModuleResourceRegistry,
  path : String,
  module_id : String,
) -> Unit raise @path.VfsError {
  let p = @path.normalize(path)
  match self.owners.get(p) {
    Some(existing) => {
      if existing == module_id {
        return
      }
      if is_allow_duplicate(p) {
        return
      }
      if self.check_duplicate {
        raise @path.VfsError::VfsDuplicateResource(p)
      }
    }
    None => ()
  }
  self.owners[p] = module_id
}

///|
/// `_module` 发现 + 启禁用投影 + first-match（裁决④）。
/// 扫描形 `*/*/_module`（Java ModuleManager.java:80 findAll 对应）：顶层目录 × 次级
/// 条目探测 `/{top}/{sub}/_module` 标记（嵌套更深的标记经 moduleId 取前两段归入同名
/// 模块）；禁用名单命中剔除（:85-87）；启用名单非空时白名单过滤（:88-90，
/// CFG_MODULE_ENABLED/DISABLED 投影，CoreInitialization.java:273-277）；同名模块重复
/// 发现保留扫描序首个（list 字典序确定性，first-hit-wins）。
pub fn discover_modules(
  store : &@store.ResourceStore,
  enabled~ : Array[String] = [],
  disabled~ : Array[String] = [],
) -> Array[String] raise @path.VfsError {
  let names : Array[String] = []
  let seen : Map[String, Bool] = Map([])
  for top in @store.ResourceStore::list(store, "/") {
    for sub in @store.ResourceStore::list(store, top) {
      let marker = sub + "/" + MODULE_MARKER
      if !@store.ResourceStore::exists(store, marker) {
        continue
      }
      let name = module_name(marker)
      if disabled.contains(name) {
        continue
      }
      if enabled.length() > 0 && !enabled.contains(name) {
        continue
      }
      if !seen.contains(name) {
        seen[name] = true
        names.push(name)
      }
    }
  }
  names
}

///|
test "module_id/module_name 提取（Java ResourceHelper 对应形）" {
  assert_eq(module_name("/xapp/oa/_module") catch { _ => "" }, "xapp-oa")
  assert_eq(
    module_id_from_std_path("/xapp/oa/_module") catch {
      _ => ""
    },
    "xapp/oa",
  )
  let bad : Result[String, Error] = Ok(
    module_id_from_std_path("/tenant:t1/x/y/_module"),
  ) catch {
    err => Err(err)
  }
  match bad {
    Err(@path.VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
}

///|
test "同路径不同模块冲突 → VfsDuplicateResource（CoreErrors.java:574 对应）" {
  let reg = ModuleResourceRegistry::new()
  reg.register("/nop/core/a.xml", "nop/core") catch {
    _ => fail("register")
  }
  let dup : Result[Unit, Error] = Ok(reg.register("/nop/core/a.xml", "xapp/oa")) catch {
    err => Err(err)
  }
  match dup {
    Err(@path.VfsError::VfsDuplicateResource(p)) =>
      assert_eq(p, "/nop/core/a.xml")
    _ => fail("expected VfsDuplicateResource")
  }
}

///|
test "同模块重复注册幂等 + `/_module` allow-duplicate 例外（:277-278）" {
  let reg = ModuleResourceRegistry::new()
  reg.register("/nop/core/a.xml", "nop/core") catch {
    _ => fail("register")
  }
  reg.register("/nop/core/a.xml", "nop/core") catch {
    _ => fail("same-module re-register should be idempotent")
  }
  reg.register("/nop/core/_module", "nop/core") catch {
    _ => fail("register")
  }
  reg.register("/nop/core/_module", "xapp/oa") catch {
    _ => fail("_module marker must allow duplicate")
  }
  assert_eq(is_allow_duplicate("/nop/core/_module") catch { _ => false }, true)
  assert_eq(is_allow_duplicate("/nop/core/a.xml") catch { _ => true }, false)
}

///|
test "check_duplicate=false 降级放行（CoreConfigs.java:236-237 配置位投影）" {
  let reg = ModuleResourceRegistry::new(check_duplicate=false)
  reg.register("/nop/core/a.xml", "nop/core") catch {
    _ => fail("register")
  }
  reg.register("/nop/core/a.xml", "xapp/oa") catch {
    _ => fail("check off must allow")
  }
}

///|
test "discover_modules：`*/*/_module` 扫描 + 启禁用投影（ModuleManager.java:76-90）" {
  let base = @store.InMemoryResourceStore::new()
  base.mount("/nop/core/_module", "") catch {
    _ => fail("mount")
  }
  base.mount("/xapp/oa/_module", "") catch {
    _ => fail("mount")
  }
  base.mount("/xapp/biz/_module", "") catch {
    _ => fail("mount")
  }
  base.mount("/nop/core/beans/a.xml", "x") catch {
    _ => fail("mount")
  }
  // 无禁用/启用约束：全部发现（list 字典序确定性）
  assert_eq(discover_modules(base) catch { _ => [] }, [
    "nop-core", "xapp-biz", "xapp-oa",
  ])
  // 禁用名单剔除（:85-87）
  assert_eq(discover_modules(base, disabled=["xapp-biz"]) catch { _ => [] }, [
    "nop-core", "xapp-oa",
  ])
  // 启用名单非空 → 白名单（:88-90）
  assert_eq(discover_modules(base, enabled=["xapp-oa"]) catch { _ => [] }, [
    "xapp-oa",
  ])
  // 无 `_module` 标记的目录不进入发现面
  let empty = @store.InMemoryResourceStore::new()
  empty.mount("/nop/core/a.xml", "x") catch {
    _ => fail("mount")
  }
  assert_eq(discover_modules(empty) catch { _ => [] }, [])
}

///|
test "first-match：同名模块（moduleId 取前两段归一）重复发现保留首个（裁决④）" {
  let base = @store.InMemoryResourceStore::new()
  // 同一模块 `xapp/oa` 的两条标记路径（`/xapp/oa/_module` 与嵌套形），
  // 发现面按扫描序去重：同名 `xapp-oa` 只登记一次且保留首个
  base.mount("/xapp/oa/_module", "") catch {
    _ => fail("mount")
  }
  base.mount("/xapp/oa/sub/_module", "") catch {
    _ => fail("mount")
  }
  base.mount("/xapp/oa/other.xml", "x") catch {
    _ => fail("mount")
  }
  assert_eq(discover_modules(base) catch { _ => [] }, ["xapp-oa"])
}
