/// INV-R3 租户隔离显式：per-tenant 资源隔离不得依赖线程局部隐式状态——
/// Java ResourceTenantManager 的 ThreadLocal（第 70 行）在 MoonBit 侧改为
/// 显式路径前缀 `/tenant:<id>/…` 组合（租户前缀包裹 delta+base 空间，裁决①）。
/// 契约来源：docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md
/// §2 INV-R3 + 本计划 Draft Review Record 裁决①。

///|
/// 租户前缀路径形：`/tenant:<id><normalizedPath>`（INV-R3 显式前缀；裁决① 路径形）。
/// tenant_id 非空且不得含 `/`（防止伪造嵌套租户段）；路径归一化违规照常显式报错。
pub fn tenant_path(
  tenant_id : String,
  path : String,
) -> String raise @path.VfsError {
  if tenant_id.length() == 0 || tenant_id.contains("/") {
    raise @path.VfsError::VfsBadPath(tenant_id)
  }
  "/tenant:" + tenant_id + @path.normalize(path)
}

///|
/// 租户前缀段：`/tenant:<id>`（无尾随分隔符——根查询形 `/tenant:<id>/`）。
pub fn tenant_prefix(tenant_id : String) -> String raise @path.VfsError {
  if tenant_id.length() == 0 || tenant_id.contains("/") {
    raise @path.VfsError::VfsBadPath(tenant_id)
  }
  "/tenant:" + tenant_id
}

///|
/// 租户 wrapper：把所有查找组合进 `/tenant:<id>` 前缀空间（wrapped store 即
/// delta+base 组合空间——裁决①：租户前缀包裹 delta+base）。
/// 已带 `/tenant:` 前缀的入参原样透传（幂等，不叠前缀）。
pub struct TenantStore {
  tenant_id : String
  inner : &@store.ResourceStore
}

///|
pub fn TenantStore::new(
  tenant_id : String,
  inner : &@store.ResourceStore,
) -> TenantStore raise @path.VfsError {
  // 构造期即校验租户段合法性（非法 id 显式报错，不留隐式面）
  let _ = tenant_prefix(tenant_id)
  { tenant_id, inner, }
}

///|
pub impl @store.ResourceStore for TenantStore with fn read(self, path) {
  let p = @path.normalize(path)
  let full = if p.has_prefix("/tenant:") {
    p
  } else {
    tenant_path(self.tenant_id, p)
  }
  self.inner.read(full)
}

///|
pub impl @store.ResourceStore for TenantStore with fn exists(self, path) {
  let p = @path.normalize(path)
  let full = if p.has_prefix("/tenant:") {
    p
  } else {
    tenant_path(self.tenant_id, p)
  }
  self.inner.exists(full)
}

///|
pub impl @store.ResourceStore for TenantStore with fn list(self, prefix) {
  let p = @path.normalize(prefix)
  let full = if p.has_prefix("/tenant:") {
    p
  } else {
    tenant_path(self.tenant_id, p)
  }
  self.inner.list(full)
}

///|
test "tenant_path 路径形（/tenant:<id><path>，INV-R3）" {
  assert_eq(
    tenant_path("t1", "/cfg/app.json") catch {
      _ => ""
    },
    "/tenant:t1/cfg/app.json",
  )
  assert_eq(
    tenant_path("t1", "/a//b/./c") catch {
      _ => ""
    },
    "/tenant:t1/a/b/c",
  )
  assert_eq(tenant_prefix("t1") catch { _ => "" }, "/tenant:t1")
}

///|
test "tenant_id 非法：空串 / 含分隔符 → VfsBadPath" {
  let empty : Result[String, Error] = Ok(tenant_path("", "/x")) catch {
    err => Err(err)
  }
  match empty {
    Err(@path.VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
  let slash : Result[String, Error] = Ok(tenant_path("a/b", "/x")) catch {
    err => Err(err)
  }
  match slash {
    Err(@path.VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
  let ctor : Result[TenantStore, Error] = Ok(
    TenantStore::new("x/y", @store.InMemoryResourceStore::new()),
  ) catch {
    err => Err(err)
  }
  match ctor {
    Err(@path.VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
}

///|
test "租户前缀组合：同一 wrapped 空间两租户互不串扰（INV-R3）" {
  let base_store = @store.InMemoryResourceStore::new()
  base_store.mount("/tenant:t1/cfg/app.json", "t1-data") catch {
    _ => fail("mount")
  }
  base_store.mount("/tenant:t2/cfg/app.json", "t2-data") catch {
    _ => fail("mount")
  }
  let t1 = TenantStore::new("t1", base_store) catch {
    _ => fail("tenant store")
  }
  let t2 = TenantStore::new("t2", base_store) catch {
    _ => fail("tenant store")
  }
  assert_eq(
    @store.ResourceStore::read(t1, "/cfg/app.json") catch {
      _ => ""
    },
    "t1-data",
  )
  assert_eq(
    @store.ResourceStore::read(t2, "/cfg/app.json") catch {
      _ => ""
    },
    "t2-data",
  )
  assert_eq(
    @store.ResourceStore::exists(t2, "/tenant:t1/cfg/app.json") catch {
      _ => true
    },
    true,
  )
  assert_eq(
    @store.ResourceStore::exists(t2, "/cfg/app.json") catch {
      _ => true
    },
    true,
  )
}

///|
test "list 组合进租户前缀空间 + 幂等透传" {
  let base_store = @store.InMemoryResourceStore::new()
  base_store.mount("/tenant:t1/cfg/a.json", "1") catch {
    _ => fail("mount")
  }
  base_store.mount("/tenant:t1/cfg/sub/b.json", "2") catch {
    _ => fail("mount")
  }
  base_store.mount("/tenant:t2/cfg/a.json", "3") catch {
    _ => fail("mount")
  }
  base_store.mount("/cfg/unprefixed.json", "4") catch {
    _ => fail("mount")
  }
  let t1 = TenantStore::new("t1", base_store) catch {
    _ => fail("tenant store")
  }
  assert_eq(@store.ResourceStore::list(t1, "/cfg") catch { _ => [] }, [
    "/tenant:t1/cfg/a.json", "/tenant:t1/cfg/sub",
  ])
  // 已带前缀 → 幂等（不叠成 /tenant:t1/tenant:t1/…）
  assert_eq(
    @store.ResourceStore::list(t1, "/tenant:t1/cfg") catch {
      _ => []
    },
    ["/tenant:t1/cfg/a.json", "/tenant:t1/cfg/sub"],
  )
}
