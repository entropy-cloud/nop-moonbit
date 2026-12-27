/// LayeredVfs：Tenant → Delta → Base 装配（V1 分层 trait 组合裁决）。
/// 有效查找形（裁决①，跨层组合钉定）：
///   /tenant:<id>/_delta/app/<path> → /tenant:<id>/_delta/product/<path>
///   → /tenant:<id>/_delta/platform/<path> → /tenant:<id>/<path>
/// 契约来源：docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md
/// §4 V1 + 本计划 Draft Review Record 裁决①（Java IVirtualFileSystem getRawResource 门面对应）。

///|
/// 分层 VFS 组合入口：base 内存层 + delta 前缀路由层 + 显式租户前缀层。
/// 写入面（mount_*）操作 base 共享空间；读取面（get_raw_resource/exists/list）
/// 一律经显式租户 id 组合（无全局租户状态，INV-R3）。
pub struct LayeredVfs {
  base : @store.InMemoryResourceStore
  delta : @delta.DeltaResourceStore
  tenant_space : &@store.ResourceStore
}

///|
/// 装配：InMemoryResourceStore → DeltaResourceStore（app→product→platform）
/// → TenantStore 组合空间。delta 层序可在构造时显式覆写。
pub fn LayeredVfs::new(
  layers~ : Array[String] = @delta.default_delta_layers(),
) -> LayeredVfs {
  let base = @store.InMemoryResourceStore::new()
  let delta = @delta.DeltaResourceStore::new(base, layers~)
  // 默认租户段占位构造仅为持有组合引用；公开门面按调用显式传入 tenant_id。
  // tenant_space 直接持 delta（&@store.ResourceStore），租户前缀在门面处逐调用组合。
  { base, delta, tenant_space: delta, }
}

///|
/// base 共享空间写入：直接以给定路径挂载（挂载 delta 层条目或测试哨兵用；
/// 生产装配请用 mount_base/mount_delta 便捷入口）。路径归一化违规显式报错。
pub fn LayeredVfs::mount_raw(
  self : LayeredVfs,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  self.base.mount(path, content)
}

///|
/// base 层挂载：共享（未租户化）内容，tenant 查找只有在 `/tenant:<id>/` 前缀
/// 空间内挂载的条目才可见（隔离语义，见组合测试）。
pub fn LayeredVfs::mount_base(
  self : LayeredVfs,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  self.base.mount(path, content)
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
  self.base.mount(@delta.delta_path(layer, path), content)
}

///|
/// getRawResource 门面（Java IVirtualFileSystem.getRawResource 对应）：
/// 显式租户 id 组合 `TenantStore(tenant_id)` 后沿 delta 层序解析。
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
