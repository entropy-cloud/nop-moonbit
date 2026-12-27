/// INV-R2 delta 层叠顺序：虚拟路径解析按 delta 层 id 顺序逐层覆盖——
/// `/_delta/<layerId><path>` 前缀路由，上层命中即胜出且未命中层不干扰；
/// 全未命中透传 wrapped base store（原路径直查）。
/// 契约来源：docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md
/// §2 INV-R2（Java 证据：DeltaResourceStore.java 第 37-38 行注释 + 第 139-142 行循环）。

///|
/// 默认 delta 层序（Java 侧裁决形：app → product → platform）。
/// 每次 `default_delta_layers()` 返回独立拷贝（构造参数可再覆写）。
pub fn default_delta_layers() -> Array[String] {
  ["app", "product", "platform"]
}

///|
/// delta 前缀路由 store：wrapped base 之上的覆盖层（V1 组合裁决，非 if-chain）。
/// 路由对租户前缀敏感（裁决①）：入径带 `/tenant:<id>` 前缀时，delta 前缀插在
/// 租户段之后——有效查找形 `/tenant:<id>/_delta/<layerId><path>`（租户前缀包裹
/// delta+base 空间）；无租户前缀时按裸形 `/_delta/<layerId><path>` 路由。
pub struct DeltaResourceStore {
  base : &@store.ResourceStore
  /// 层序即覆盖优先级（首层最高），默认 app → product → platform
  layers : Array[String]
}

///|
/// 构造：默认层序 app → product → platform（DELTA_LAYERS 快照拷贝，外部可传自定义层序）。
pub fn DeltaResourceStore::new(
  base : &@store.ResourceStore,
  layers~ : Array[String] = default_delta_layers(),
) -> DeltaResourceStore {
  { base, layers, }
}

///|
/// delta 层路径形：`/_delta/<layerId><normalizedPath>`（INV-R2 前缀路由形）。
pub fn delta_path(layer : String, path : String) -> String raise @path.VfsError {
  "/_delta/" + layer + @path.normalize(path)
}

///|
/// delta 候选路径产出口径：给定归一化路径，产出 (tenant_seg, prefix, rest) 组合下
/// 的 delta 候选与 base 回退——delta 前缀始终紧贴资源段（插在租户段之后，裁决①）。
fn delta_candidates(p : String, layer : String) -> (String, String) {
  if p.has_prefix("/tenant:") {
    // 定位租户段边界（/tenant:<id>/ 后第一个 '/'）
    let seg_start = "/tenant:".length()
    let mut boundary = -1
    for i, ch in p {
      if i >= seg_start && ch == '/' {
        boundary = i
        break
      }
    }
    if boundary < 0 {
      // 无资源段（恰为租户根）——无 delta 候选面
      return (p, "")
    }
    let tenant_seg = p[:boundary].to_owned()
    let rest = p[boundary:].to_owned()
    (tenant_seg + "/_delta/" + layer + rest, tenant_seg + rest)
  } else {
    ("/_delta/" + layer + p, p)
  }
}

///|
/// read：逐层 `/_delta/<layerId><p>` 前缀探测（租户前缀包裹形见 delta_candidates；
/// exists 命中即读，未命中层不干扰），全未命中透传 base 原路径（INV-R2 覆盖语义：
/// 先命中先返回）。
pub impl @store.ResourceStore for DeltaResourceStore with fn read(self, path) {
  let p = @path.normalize(path)
  for layer in self.layers {
    let (candidate, _) = delta_candidates(p, layer)
    if self.base.exists(candidate) {
      return self.base.read(candidate)
    }
  }
  self.base.read(p)
}

///|
/// exists：与 read 同一层序探测；delta 层命中或 base 命中即为存在。
pub impl @store.ResourceStore for DeltaResourceStore with fn exists(self, path) {
  let p = @path.normalize(path)
  for layer in self.layers {
    let (candidate, _) = delta_candidates(p, layer)
    if self.base.exists(candidate) {
      return true
    }
  }
  self.base.exists(p)
}

///|
/// list：清单面透传 wrapped base（delta 覆盖不改写目录清单——宿主面最小化裁决，
/// 见包 README「保真 / 降级」）。
pub impl @store.ResourceStore for DeltaResourceStore with fn list(self, prefix) {
  self.base.list(prefix)
}

///|
test "delta 前缀路由路径形（/_delta/<layerId><path>）" {
  assert_eq(
    delta_path("app", "/cfg/app.json") catch {
      _ => ""
    },
    "/_delta/app/cfg/app.json",
  )
  assert_eq(
    delta_path("product", "/a//b/./c") catch {
      _ => ""
    },
    "/_delta/product/a/b/c",
  )
}

///|
test "覆盖语义：同路径多层命中取最前层（app > product > platform > base）" {
  let base_store = @store.InMemoryResourceStore::new()
  base_store.mount("/_delta/app/cfg/x.json", "layer-app") catch {
    _ => fail("mount")
  }
  base_store.mount("/_delta/product/cfg/x.json", "layer-product") catch {
    _ => fail("mount")
  }
  base_store.mount("/_delta/platform/cfg/x.json", "layer-platform") catch {
    _ => fail("mount")
  }
  base_store.mount("/cfg/x.json", "base") catch {
    _ => fail("mount")
  }
  let delta = DeltaResourceStore::new(base_store)
  assert_eq(
    @store.ResourceStore::read(delta, "/cfg/x.json") catch {
      _ => ""
    },
    "layer-app",
  )
  assert_eq(
    @store.ResourceStore::exists(delta, "/cfg/x.json") catch {
      _ => false
    },
    true,
  )
}

///|
test "未命中层不干扰：仅中/低层与 base 时的层序胜出" {
  let base_store = @store.InMemoryResourceStore::new()
  base_store.mount("/_delta/product/cfg/x.json", "layer-product") catch {
    _ => fail("mount")
  }
  base_store.mount("/_delta/platform/cfg/x.json", "layer-platform") catch {
    _ => fail("mount")
  }
  base_store.mount("/cfg/x.json", "base") catch {
    _ => fail("mount")
  }
  let delta = DeltaResourceStore::new(base_store)
  assert_eq(
    @store.ResourceStore::read(delta, "/cfg/x.json") catch {
      _ => ""
    },
    "layer-product",
  )

  let base2 = @store.InMemoryResourceStore::new()
  base2.mount("/_delta/platform/cfg/x.json", "layer-platform") catch {
    _ => fail("mount")
  }
  base2.mount("/cfg/x.json", "base") catch {
    _ => fail("mount")
  }
  let delta2 = DeltaResourceStore::new(base2)
  assert_eq(
    @store.ResourceStore::read(delta2, "/cfg/x.json") catch {
      _ => ""
    },
    "layer-platform",
  )
}

///|
test "base 透传：delta 全未命中 → 原路径直查；不存在显式 VfsNotFound" {
  let base_store = @store.InMemoryResourceStore::new()
  base_store.mount("/cfg/base-only.json", "base-content") catch {
    _ => fail("mount")
  }
  let delta = DeltaResourceStore::new(base_store)
  assert_eq(
    @store.ResourceStore::read(delta, "/cfg/base-only.json") catch {
      _ => ""
    },
    "base-content",
  )
  let miss : Result[String, Error] = Ok(
    @store.ResourceStore::read(delta, "/nope"),
  ) catch {
    err => Err(err)
  }
  match miss {
    Err(@path.VfsError::VfsNotFound(p)) => assert_eq(p, "/nope")
    _ => fail("expected VfsNotFound")
  }
  assert_eq(
    @store.ResourceStore::exists(delta, "/cfg/base-only.json") catch {
      _ => true
    },
    true,
  )
  assert_eq(
    @store.ResourceStore::exists(delta, "/nope") catch {
      _ => true
    },
    false,
  )
}

///|
test "自定义层序：首层最高（层序即优先级）" {
  let base_store = @store.InMemoryResourceStore::new()
  base_store.mount("/_delta/beta/cfg/x.json", "beta") catch {
    _ => fail("mount")
  }
  base_store.mount("/_delta/alpha/cfg/x.json", "alpha") catch {
    _ => fail("mount")
  }
  let delta = DeltaResourceStore::new(base_store, layers=["beta", "alpha"])
  assert_eq(
    @store.ResourceStore::read(delta, "/cfg/x.json") catch {
      _ => ""
    },
    "beta",
  )
  let delta_rev = DeltaResourceStore::new(base_store, layers=["alpha", "beta"])
  assert_eq(
    @store.ResourceStore::read(delta_rev, "/cfg/x.json") catch {
      _ => ""
    },
    "alpha",
  )
}

///|
test "delta 路由对租户前缀敏感（裁决①：/tenant:<id>/_delta/<layer><path>）" {
  let base_store = @store.InMemoryResourceStore::new()
  base_store.mount("/tenant:t1/_delta/app/cfg/x.json", "t1-app") catch {
    _ => fail("mount")
  }
  base_store.mount("/tenant:t1/_delta/app/cfg/y.json", "t1-app-y") catch {
    _ => fail("mount")
  }
  base_store.mount("/tenant:t1/cfg/y.json", "t1-base-y") catch {
    _ => fail("mount")
  }
  // 裸形条目不得被租户前缀查找命中
  base_store.mount("/_delta/app/cfg/x.json", "bare") catch {
    _ => fail("mount")
  }
  let delta = DeltaResourceStore::new(base_store)
  assert_eq(
    @store.ResourceStore::read(delta, "/tenant:t1/cfg/x.json") catch {
      _ => ""
    },
    "t1-app",
  )
  assert_eq(
    @store.ResourceStore::read(delta, "/tenant:t1/cfg/y.json") catch {
      _ => ""
    },
    "t1-app-y",
  )
  assert_eq(
    @store.ResourceStore::read(delta, "/cfg/x.json") catch {
      _ => ""
    },
    "bare",
  )
}

///|
test "list 透传 wrapped base" {
  let base_store = @store.InMemoryResourceStore::new()
  base_store.mount("/cfg/a.json", "1") catch {
    _ => fail("mount")
  }
  base_store.mount("/_delta/app/cfg/a.json", "2") catch {
    _ => fail("mount")
  }
  let delta = DeltaResourceStore::new(base_store)
  assert_eq(@store.ResourceStore::list(delta, "/cfg") catch { _ => [] }, [
    "/cfg/a.json",
  ])
}
