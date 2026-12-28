/// LayeredVfs：Tenant → Delta → Base 装配（V1 分层 trait 组合裁决）。
/// 有效查找形（裁决①，跨层组合钉定）：
///   /tenant:<id>/_delta/app/<path> → /tenant:<id>/_delta/product/<path>
///   → /tenant:<id>/_delta/platform/<path> → /tenant:<id>/<path>
/// 契约来源：docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md
/// §4 V1 + 本计划 Draft Review Record 裁决①（Java IVirtualFileSystem getRawResource 门面对应）。
/// WI2 契约扩展（Closed Adjudication ②(a)/③）：base 层内部为 OverrideResourceStore 包裹——
/// dir-override-vfs 注入闭包提供 override 面（宿主目录 IO = 闭包），override 命中遮蔽
/// in-memory base、未命中回落（Java DeltaResourceStoreBuilder.java:84-87 buildBaseStore +
/// ResourceHelper.java:1122 getOverrideVFsDir 的 MoonBit 声明面）；并新增 `_module`
/// 发现门面（ModuleManager.java:76-90 投影，经 @module 包）。

///|
/// 分层 VFS 组合入口：override 包裹的内存 base 层 + delta 前缀路由层 + 显式租户前缀层。
/// 写入面（mount_*）操作 in-memory base；读取面（get_raw_resource/exists/list）
/// 一律经显式租户 id 组合（无全局租户状态，INV-R3）；override 面仅经注入闭包装载。
pub struct LayeredVfs {
  /// in-memory base（写入面目标；override 未命中时的回落层）
  memory : @store.InMemoryResourceStore
  /// dir-override 面（注入闭包装载；Java LocalResourceStore("/", overrideDir) 声明面）
  override_store : @store.InMemoryResourceStore
  /// override 包裹的 base 层（Java buildBaseStore 的 OverrideResourceStore(vfsStore, store)）
  base : &@store.ResourceStore
  delta : @delta.DeltaResourceStore
  tenant_space : &@store.ResourceStore
}

///|
/// 装配：OverrideResourceStore(override, memory) → DeltaResourceStore（app→product→platform）
/// → 租户前缀组合空间。delta 层序可在构造时显式覆写。
pub fn LayeredVfs::new(
  layers~ : Array[String] = @delta.default_delta_layers(),
) -> LayeredVfs {
  let memory = @store.InMemoryResourceStore::new()
  let override_store = @store.InMemoryResourceStore::new()
  let base : &@store.ResourceStore = @store.OverrideResourceStore::new(
    override_store, memory,
  )
  let delta = @delta.DeltaResourceStore::new(base, layers~)
  // 默认租户段占位构造仅为持有组合引用；公开门面按调用显式传入 tenant_id。
  // tenant_space 直接持 delta（&@store.ResourceStore），租户前缀在门面处逐调用组合。
  { memory, override_store, base, delta, tenant_space: delta, }
}

///|
/// base 共享空间写入：直接以给定路径挂载（挂载 delta 层条目或测试哨兵用；
/// 生产装配请用 mount_base/mount_delta 便捷入口）。路径归一化违规显式报错。
pub fn LayeredVfs::mount_raw(
  self : LayeredVfs,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  self.memory.mount(path, content)
}

///|
/// base 层挂载：共享（未租户化）内容，tenant 查找只有在 `/tenant:<id>/` 前缀
/// 空间内挂载的条目才可见（隔离语义，见组合测试）；被 override 命中遮蔽。
pub fn LayeredVfs::mount_base(
  self : LayeredVfs,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  self.memory.mount(path, content)
}

///|
/// delta 层挂载：写入 `/_delta/<layerId><path>` 形条目（共享空间，未被租户
/// 前缀包裹——被租户查找命中须经 `/tenant:<id>/_delta/<layerId><path>` 形）。
pub fn LayeredVfs::mount_delta(
  self : LayeredVfs,
  layer : String,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  self.memory.mount(@delta.delta_path(layer, path), content)
}

///|
/// dir-override-vfs 注入闭包挂载（裁决③：MoonBit 侧不落真实目录 IO——宿主目录
/// 快照由注入闭包提供，条目形 `(path, content)` 数组）。重挂载先整体清空 override
/// 面（失效面），再逐条 mount；条目在 override 命中时遮蔽 in-memory base。
pub fn LayeredVfs::mount_override(
  self : LayeredVfs,
  loader : () -> Array[(String, String)],
) -> Unit raise @path.VfsError {
  self.override_store.clear_all()
  for entry in loader() {
    self.override_store.mount(entry.0, entry.1)
  }
}

///|
/// `_module` 发现门面（ModuleManager.java:76-90 投影）：沿 delta+override+base
/// 组合空间扫描 `*/*/_module` 标记；启用/禁用名单投影与同名 first-match 语义
/// 见 @module.discover_modules。
pub fn LayeredVfs::discover_modules(
  self : LayeredVfs,
  enabled~ : Array[String] = [],
  disabled~ : Array[String] = [],
) -> Array[String] raise @path.VfsError {
  @module.discover_modules(self.tenant_space, enabled~, disabled~)
}

///|
/// getRawResource 门面（Java IVirtualFileSystem.getRawResource 对应）：
/// 显式租户 id 组合 `TenantStore(tenant_id)` 后沿 delta 层序解析（base 内部
/// override 命中遮蔽 in-memory base）。
pub fn LayeredVfs::get_raw_resource(
  self : LayeredVfs,
  tenant_id : String,
  path : String,
) -> String raise @path.VfsError {
  let tenant = @tenant.TenantStore::new(tenant_id, self.tenant_space)
  @store.ResourceStore::read(tenant, path)
}

///|
/// exists 门面：同 get_raw_resource 的组合路径形探测。
pub fn LayeredVfs::exists(
  self : LayeredVfs,
  tenant_id : String,
  path : String,
) -> Bool raise @path.VfsError {
  let tenant = @tenant.TenantStore::new(tenant_id, self.tenant_space)
  @store.ResourceStore::exists(tenant, path)
}

///|
/// list 门面：租户前缀空间内的直接子路径清单（经 delta 层透传 base 清单面）。
pub fn LayeredVfs::list(
  self : LayeredVfs,
  tenant_id : String,
  prefix : String,
) -> Array[String] raise @path.VfsError {
  let tenant = @tenant.TenantStore::new(tenant_id, self.tenant_space)
  @store.ResourceStore::list(tenant, prefix)
}

///|
/// 跨层组合测试（裁决① 钉定路径形）：哨兵按**精确有效路径形**预置于 base 空间，
/// 断言查找命中顺序 app → product → platform → tenant 前缀 base 逐层成立，
/// 且未被 `/tenant:<id>` 包裹的共享条目对租户查找不可见（租户前缀包裹 delta+base 空间）。
test "跨层组合：有效查找形 /tenant:<id>/_delta/app/<path> → … → /tenant:<id>/<path>（裁决①）" {
  let vfs = LayeredVfs::new()
  // 精确路径形哨兵（base 共享空间内的绝对路径即有效查找候选）
  vfs.mount_raw("/tenant:t1/_delta/app/cfg/app.json", "hit-app") catch {
    _ => fail("mount")
  }
  vfs.mount_raw("/tenant:t1/_delta/product/cfg/app.json", "hit-product") catch {
    _ => fail("mount")
  }
  vfs.mount_raw("/tenant:t1/_delta/platform/cfg/app.json", "hit-platform") catch {
    _ => fail("mount")
  }
  vfs.mount_raw("/tenant:t1/cfg/app.json", "hit-tenant-base") catch {
    _ => fail("mount")
  }
  // 顶层命中：/tenant:t1/_delta/app/cfg/app.json
  assert_eq(
    vfs.get_raw_resource("t1", "/cfg/app.json") catch {
      _ => ""
    },
    "hit-app",
  )
  assert_eq(vfs.exists("t1", "/cfg/app.json") catch { _ => false }, true)
}

///|
test "跨层组合：低层与 base 回退逐层成立" {
  let vfs = LayeredVfs::new()
  vfs.mount_raw("/tenant:t1/_delta/product/cfg/only-p.json", "hit-product") catch {
    _ => fail("mount")
  }
  vfs.mount_raw("/tenant:t1/_delta/platform/cfg/only-p.json", "hit-platform") catch {
    _ => fail("mount")
  }
  vfs.mount_raw("/tenant:t1/cfg/only-p.json", "hit-tenant-base") catch {
    _ => fail("mount")
  }
  assert_eq(
    vfs.get_raw_resource("t1", "/cfg/only-p.json") catch {
      _ => ""
    },
    "hit-product",
  )

  let vfs2 = LayeredVfs::new()
  vfs2.mount_raw(
    "/tenant:t1/_delta/platform/cfg/only-plat.json", "hit-platform",
  ) catch {
    _ => fail("mount")
  }
  vfs2.mount_raw("/tenant:t1/cfg/only-plat.json", "hit-tenant-base") catch {
    _ => fail("mount")
  }
  assert_eq(
    vfs2.get_raw_resource("t1", "/cfg/only-plat.json") catch {
      _ => ""
    },
    "hit-platform",
  )

  let vfs3 = LayeredVfs::new()
  vfs3.mount_raw("/tenant:t1/cfg/base-only.json", "hit-tenant-base") catch {
    _ => fail("mount")
  }
  assert_eq(
    vfs3.get_raw_resource("t1", "/cfg/base-only.json") catch {
      _ => ""
    },
    "hit-tenant-base",
  )
}

///|
test "跨层组合：未租户化的共享条目对租户查找不可见（隔离）+ 其他租户不可见" {
  let vfs = LayeredVfs::new()
  // 共享空间裸条目（无 /tenant:t1 前缀）不得被 t1 查找命中
  vfs.mount_base("/cfg/app.json", "shared-base") catch {
    _ => fail("mount")
  }
  vfs.mount_delta("app", "/cfg/app.json", "shared-delta") catch {
    _ => fail("mount")
  }
  let miss : Result[String, Error] = Ok(
    vfs.get_raw_resource("t1", "/cfg/app.json"),
  ) catch {
    err => Err(err)
  }
  match miss {
    Err(@path.VfsError::VfsNotFound(p)) =>
      assert_eq(p, "/tenant:t1/cfg/app.json")
    _ => fail("expected VfsNotFound")
  }
  // 其他租户（未挂载）同样不可见，且错误路径形为该租户前缀
  let miss2 : Result[String, Error] = Ok(
    vfs.get_raw_resource("t2", "/cfg/app.json"),
  ) catch {
    err => Err(err)
  }
  match miss2 {
    Err(@path.VfsError::VfsNotFound(p)) =>
      assert_eq(p, "/tenant:t2/cfg/app.json")
    _ => fail("expected VfsNotFound")
  }
  // 前缀化挂载后 t2 可见自己的空间
  vfs.mount_raw("/tenant:t2/_delta/app/cfg/app.json", "t2-app") catch {
    _ => fail("mount")
  }
  assert_eq(
    vfs.get_raw_resource("t2", "/cfg/app.json") catch {
      _ => ""
    },
    "t2-app",
  )
  assert_eq(vfs.exists("t1", "/cfg/app.json") catch { _ => true }, false)
}

///|
test "跨层组合：list 门面在租户前缀空间内 + 路径违规显式报错" {
  let vfs = LayeredVfs::new()
  vfs.mount_raw("/tenant:t1/cfg/a.json", "1") catch {
    _ => fail("mount")
  }
  vfs.mount_raw("/tenant:t1/cfg/sub/b.json", "2") catch {
    _ => fail("mount")
  }
  assert_eq(vfs.list("t1", "/cfg") catch { _ => [] }, [
    "/tenant:t1/cfg/a.json", "/tenant:t1/cfg/sub",
  ])
  let bad : Result[String, Error] = Ok(vfs.get_raw_resource("t1", "/../escape")) catch {
    err => Err(err)
  }
  match bad {
    Err(@path.VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
}

///|
test "dir-override 注入闭包：override 命中遮蔽 base、未命中回落（②(a)/③）" {
  let vfs = LayeredVfs::new()
  // 注入闭包 = 宿主目录快照（真实目录 IO = 宿主面）
  vfs.mount_override(fn() { [("/cfg/app.json", "from-host-dir")] }) catch {
    _ => fail("mount_override")
  }
  vfs.mount_base("/cfg/app.json", "from-memory") catch {
    _ => fail("mount")
  }
  // override 遮蔽 base（裸形空间）
  assert_eq(
    @store.ResourceStore::read(vfs.base, "/cfg/app.json") catch {
      _ => ""
    },
    "from-host-dir",
  )
  // override 未命中回落 base
  vfs.mount_base("/cfg/other.json", "from-memory-2") catch {
    _ => fail("mount")
  }
  assert_eq(
    @store.ResourceStore::read(vfs.base, "/cfg/other.json") catch {
      _ => ""
    },
    "from-memory-2",
  )
  // 租户空间内同样经 override 包裹的 base 解析
  vfs.mount_raw("/tenant:t1/cfg/only-base.json", "t1-base") catch {
    _ => fail("mount")
  }
  assert_eq(
    vfs.get_raw_resource("t1", "/cfg/only-base.json") catch {
      _ => ""
    },
    "t1-base",
  )
}

///|
test "dir-override 重挂载：整体清空 + 闭包快照重建（失效面）" {
  let vfs = LayeredVfs::new()
  vfs.mount_override(fn() { [("/cfg/a.json", "v1")] }) catch {
    _ => fail("mount_override")
  }
  assert_eq(
    @store.ResourceStore::read(vfs.base, "/cfg/a.json") catch {
      _ => ""
    },
    "v1",
  )
  // 宿主目录快照变化后重挂载：旧条目不再残留（清空语义）
  vfs.mount_override(fn() { [("/cfg/b.json", "v2")] }) catch {
    _ => fail("mount_override")
  }
  let miss : Result[String, Error] = Ok(
    @store.ResourceStore::read(vfs.base, "/cfg/a.json"),
  ) catch {
    err => Err(err)
  }
  match miss {
    Err(@path.VfsError::VfsNotFound(_)) => ()
    _ => fail("expected VfsNotFound after remount")
  }
  assert_eq(
    @store.ResourceStore::read(vfs.base, "/cfg/b.json") catch {
      _ => ""
    },
    "v2",
  )
}

///|
test "`_module` 发现门面：组合空间扫描 + 启禁用投影（ModuleManager.java:76-90）" {
  let vfs = LayeredVfs::new()
  vfs.mount_raw("/nop/core/_module", "") catch {
    _ => fail("mount")
  }
  vfs.mount_raw("/xapp/oa/_module", "") catch {
    _ => fail("mount")
  }
  assert_eq(vfs.discover_modules() catch { _ => [] }, ["nop-core", "xapp-oa"])
  assert_eq(vfs.discover_modules(disabled=["xapp-oa"]) catch { _ => [] }, [
    "nop-core",
  ])
}
