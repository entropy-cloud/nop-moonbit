/// V1 裁决：ResourceStore trait 分层组合（对应 Java `IVirtualFileSystem extends
/// IResourceManager`（:21）与 `MultiLayerResourceStore`（:24）的组合结构——同构映射）。
/// 契约来源：docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md
/// §4 V1（采纳）/V2（否决：单实现 if 链）/V3（推迟：watch/refresh/namespace handler 全家桶）。
///
/// 最小面 = V1 裁决：read / exists / list 三方法；V2 if-chain 拒、V3 宿主面延后。
/// InMemoryResourceStore 为原型 InMemoryVfs 的提升（mount/read 直查 + 归一化重试 + 覆盖写）。

///|
/// 资源存储最小 trait（read/exists/list）。
/// 所有路径出入参按 `@path.normalize` 归一化语义处理；错误域为 `@path.VfsError`。
/// V2 if-chain 否决：层序/delta/租户语义经本 trait 组合表达，不压平进单一实现。
/// pub(open)：trait 本模块的 delta/tenant/vfs 包（V1 组合层）需要为本模块类型提供 impl。
pub(open) trait ResourceStore {
  /// 读取归一化路径下的资源文本；未命中 raise `VfsNotFound`
  fn read(Self, String) -> String raise @path.VfsError
  /// 归一化路径是否存在（不存在不报错，返回 false）
  fn exists(Self, String) -> Bool raise @path.VfsError
  /// 归一化目录前缀下的直接子路径清单（非递归；不存在的前缀返回空数组）
  fn list(Self, String) -> Array[String] raise @path.VfsError
}

///|
/// 内存资源存储（Map 承载）：V1 裁决的 Base 层默认实现。
/// 对应 Java VirtualFileSystem 的 in-memory 层（:38/:42）。
/// 原型 InMemoryVfs 提升：mount 覆盖写 + read 直查/归一化重试 + 未命中显式 `VfsNotFound`。
pub struct InMemoryResourceStore {
  files : Map[String, String]
}

///|
pub fn InMemoryResourceStore::new() -> InMemoryResourceStore {
  { files: Map([]), }
}

///|
/// mount 写入（覆盖写允许；同路径重复 mount 以新内容覆盖）。
/// 目标为根 `/` 时显式 `VfsIsMount`；路径先归一化（INV-R1）。
pub fn InMemoryResourceStore::mount(
  self : InMemoryResourceStore,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  let p = @path.normalize(path)
  if p == "/" {
    raise @path.VfsError::VfsIsMount(p)
  }
  self.files[p] = content
}

///|
/// 覆盖 mount 判定辅助：路径是否已被占用（含归一化）。
pub fn InMemoryResourceStore::is_mounted(
  self : InMemoryResourceStore,
  path : String,
) -> Bool raise @path.VfsError {
  self.files.contains(@path.normalize(path))
}

///|
/// read：直查命中 → 归一化重试（层序查找语义）；未命中 raise `VfsNotFound`（携带归一化路径）。
pub impl ResourceStore for InMemoryResourceStore with fn read(self, path) {
  match self.files.get(path) {
    Some(content) => return content
    None => ()
  }
  let p = @path.normalize(path)
  match self.files.get(p) {
    Some(content) => content
    None => raise @path.VfsError::VfsNotFound(p)
  }
}

///|
/// exists：直查 → 归一化重试。
pub impl ResourceStore for InMemoryResourceStore with fn exists(self, path) {
  if self.files.contains(path) {
    return true
  }
  self.files.contains(@path.normalize(path))
}

///|
/// list：归一化前缀下的直接子路径（段边界判定，非字符串前缀）；
/// `..` 越出根等归一化违规照常显式报错；无命中返回空数组。
pub impl ResourceStore for InMemoryResourceStore with fn list(self, prefix) {
  let pre = @path.normalize(prefix)
  let bounded = if pre == "/" { "/" } else { pre + "/" }
  let out : Array[String] = []
  let seen : Map[String, Bool] = Map([])
  for key, _ in self.files {
    if key.has_prefix(bounded) && key != bounded {
      let rest = key[bounded.length():].to_owned()
      // 首段扫描（StringView 的 split 返回 Iter，直接按 '/' 定位首段边界）
      let mut seg_end = rest.length()
      for i, ch in rest {
        if ch == '/' {
          seg_end = i
          break
        }
      }
      let first = rest[:seg_end].to_owned()
      let child = bounded + first
      if !seen.contains(child) {
        seen[child] = true
        out.push(child)
      }
    }
  }
  out.sort_by(fn(x, y) { lex_cmp(x, y) })
  out
}

///|
/// 码点字典序比较（工具链事实：本版 core 的 `String` 内建序为「长度优先再字典序」，
/// `"/aaa" < "/z"` 为 false——VFS 清单语义需要对齐 Java 逐码点字典序，故显式实现）。
fn lex_cmp(a : String, b : String) -> Int32 {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  for i in 0..<n {
    let ca = a[i]
    let cb = b[i]
    if ca != cb {
      return if ca < cb { -1 } else { 1 }
    }
  }
  if a.length() < b.length() {
    -1
  } else if a.length() > b.length() {
    1
  } else {
    0
  }
}

///|
test "mount/read 直查 + 归一化重试 + 覆盖写（原型提升）" {
  let store = InMemoryResourceStore::new()
  store.mount("/cfg/app.json", "v1") catch {
    _ => fail("mount failed")
  }
  store.mount("/cfg//./app.json", "v2") catch {
    _ => fail("mount failed")
  }
  assert_eq(ResourceStore::read(store, "/cfg/app.json") catch { _ => "" }, "v2")
  assert_eq(
    ResourceStore::read(store, "/cfg/./app.json") catch {
      _ => ""
    },
    "v2",
  )
  assert_eq(
    ResourceStore::exists(store, "/cfg/app.json") catch {
      _ => true
    },
    true,
  )
  assert_eq(
    ResourceStore::exists(store, "/cfg/missing.json") catch {
      _ => true
    },
    false,
  )
  let miss : Result[String, Error] = Ok(ResourceStore::read(store, "/nope")) catch {
    err => Err(err)
  }
  match miss {
    Err(@path.VfsError::VfsNotFound(p)) => assert_eq(p, "/nope")
    _ => fail("expected VfsNotFound")
  }
}

///|
test "mount 根路径 VfsIsMount + is_mounted" {
  let store = InMemoryResourceStore::new()
  let root : Result[Unit, Error] = Ok(store.mount("/", "x")) catch {
    err => Err(err)
  }
  match root {
    Err(@path.VfsError::VfsIsMount(p)) => assert_eq(p, "/")
    _ => fail("expected VfsIsMount")
  }
  store.mount("/a", "1") catch {
    _ => fail("mount failed")
  }
  assert_eq(store.is_mounted("/a") catch { _ => false }, true)
  assert_eq(store.is_mounted("/b") catch { _ => false }, false)
}

///|
test "list：直接子路径、段边界、排序去重" {
  let store = InMemoryResourceStore::new()
  store.mount("/cfg/app.json", "1") catch {
    _ => fail("mount failed")
  }
  store.mount("/cfg/env/prod.json", "2") catch {
    _ => fail("mount failed")
  }
  store.mount("/cfg/env/dev.json", "3") catch {
    _ => fail("mount failed")
  }
  store.mount("/other.txt", "4") catch {
    _ => fail("mount failed")
  }
  assert_eq(ResourceStore::list(store, "/cfg") catch { _ => [] }, [
    "/cfg/app.json", "/cfg/env",
  ])
  assert_eq(ResourceStore::list(store, "/cfg/env") catch { _ => [] }, [
    "/cfg/env/dev.json", "/cfg/env/prod.json",
  ])
  assert_eq(ResourceStore::list(store, "/") catch { _ => [] }, [
    "/cfg", "/other.txt",
  ])
  assert_eq(ResourceStore::list(store, "/absent") catch { _ => [] }, [])
  let bad : Result[Array[String], Error] = Ok(
    ResourceStore::list(store, "/../x"),
  ) catch {
    err => Err(err)
  }
  match bad {
    Err(@path.VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
}
