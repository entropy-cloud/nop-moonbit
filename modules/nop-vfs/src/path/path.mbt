/// INV-R1 VFS 路径归一化：`/` 前缀虚拟路径；`.`/`..`/重复分隔符/反斜杠在进入查找前
/// 归一化为纯函数结果；`..` 越出根是显式错误；无 `/` 前缀拒绝。
/// 契约来源：docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md
/// §2 INV-R1 + §5（对应 Java ResourceHelper/IResourceLocator 路径语义）。
///
/// 裁决面（本计划 Draft Review Record）：VfsError = 裸 suberror 携带归一化路径
/// （VfsBadPath/VfsNotFound/VfsIsMount），不引入 ErrCtx——已裁决宿主降级面。
/// 本包为原型 normalize_path（examples/prototypes/porting_verify/serialization）的提升补全：
/// 新增 resolve/join/prefix 校验纯函数；归一化本体语义保持不变。
/// WI2 契约扩展：新增 `VfsDuplicateResource`（同路径多模块冲突显式拒绝，
/// Java `nop.err.core.resource.duplicate-vfs-resource`，CoreErrors.java:574）。

///|
/// VFS 错误域 suberror（nop-core error 域规范：显式分类、可判别、raise 受检传播）。
/// 每个 variant 携带**归一化后**的路径文本（裁决②：无 ErrCtx 包装）。
#derive(Eq, Debug)
pub(all) suberror VfsError {
  /// 路径语义违规：无 `/` 前缀、空路径、`..` 越出根
  VfsBadPath(String)
  /// 归一化后查找未命中
  VfsNotFound(String)
  /// 非法挂载目标（如根 `/`）
  VfsIsMount(String)
  /// 同路径多模块冲突（`_module` 结尾路径例外；Java ERR_RESOURCE_DUPLICATE_VFS_RESOURCE）
  VfsDuplicateResource(String)
}

///|
/// INV-R1 路径归一化纯函数：
/// - 必须 `/` 前缀（缺前缀/空串 → VfsBadPath）
/// - 反斜杠视为分隔符（`\` → `/`）
/// - 丢弃空段与 `.`，压缩重复分隔符
/// - 解析 `..`；越出根 → VfsBadPath（携带原路径）
/// - 根归一化为 `/`
pub fn normalize(path : String) -> String raise VfsError {
  if path.length() == 0 || path[0] != '/' {
    raise VfsBadPath(path)
  }
  // 反斜杠视为分隔符（Windows 形态路径的归一化入同一个纯函数）
  let segs : Array[String] = []
  for ch in path {
    segs.push(if ch == '\\' { "/" } else { ch.to_string() })
  }
  let parts : Array[String] = []
  for seg in segs.join("").split("/") {
    if seg == "" || seg == "." {
      continue
    }
    if seg == ".." {
      if parts.length() == 0 {
        raise VfsBadPath(path) // .. 越出根
      }
      let _ = parts.pop()
      continue
    }
    parts.push(seg.to_owned())
  }
  if parts.length() == 0 {
    return "/"
  }
  "/" + parts.join("/")
}

///|
/// INV-R1 resolve：以 `base`（已归一化）为起点解析 `rel_or_abs`。
/// 绝对路径（`/` 前缀）直接归一化返回；相对路径拼接后归一化。
/// `..` 越出 base 根同样显式报错（越出根语义对组合路径一致）。
pub fn resolve(base : String, rel_or_abs : String) -> String raise VfsError {
  let b = normalize(base)
  if rel_or_abs.length() > 0 && rel_or_abs[0] == '/' {
    return normalize(rel_or_abs)
  }
  if rel_or_abs.length() == 0 {
    return b
  }
  let joined = if b == "/" { "/" + rel_or_abs } else { b + "/" + rel_or_abs }
  normalize(joined)
}

///|
/// INV-R1 join：拼接两段路径并归一化（两端均可未归一化；`rhs` 允许相对段）。
pub fn join(lhs : String, rhs : String) -> String raise VfsError {
  let l = normalize(lhs)
  if rhs.length() == 0 {
    return l
  }
  let joined = if l == "/" { "/" + rhs } else { l + "/" + rhs }
  normalize(joined)
}

///|
/// 前缀校验：`path`（已归一化）是否位于 `prefix` 目录之下（prefix 归一化为 `/` 时恒真）。
/// `/a/b` 位于 `/a` 之下；`/ab` 不位于 `/a` 之下（段边界判定，非字符串前缀）。
pub fn under_prefix(path : String, prefix : String) -> Bool raise VfsError {
  let p = normalize(path)
  let pre = normalize(prefix)
  if pre == "/" {
    return true
  }
  if p == pre {
    return false
  }
  let bounded = pre + "/"
  p.has_prefix(bounded)
}

///|
test "normalize 基础：./ .. 重复分隔符（INV-R1）" {
  assert_eq(normalize("/a/./b//c") catch { _ => "" }, "/a/b/c")
  assert_eq(normalize("/a/b/../c") catch { _ => "" }, "/a/c")
  assert_eq(normalize("/") catch { _ => "" }, "/")
  assert_eq(normalize("/.") catch { _ => "" }, "/")
  assert_eq(normalize("/a/b/..") catch { _ => "" }, "/a")
}

///|
test "normalize 反斜杠 → 正斜杠（提升补全）" {
  assert_eq(normalize("/a\\b/c") catch { _ => "" }, "/a/b/c")
  assert_eq(normalize("/a/b\\..\\c") catch { _ => "" }, "/a/c")
}

///|
test ".. 越出根显式 VfsBadPath（INV-R1）" {
  let outcome : Result[String, Error] = Ok(normalize("/a/../../b")) catch {
    err => Err(err)
  }
  match outcome {
    Err(VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
}

///|
test "无 / 前缀与空串拒绝（INV-R1）" {
  let rel : Result[String, Error] = Ok(normalize("a/b")) catch {
    err => Err(err)
  }
  match rel {
    Err(VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
  let empty : Result[String, Error] = Ok(normalize("")) catch {
    err => Err(err)
  }
  match empty {
    Err(VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
}

///|
test "resolve：绝对直返、相对拼接、越出 base 根报错" {
  assert_eq(resolve("/a/b", "/c") catch { _ => "" }, "/c")
  assert_eq(resolve("/a/b", "c") catch { _ => "" }, "/a/b/c")
  assert_eq(resolve("/a/b", "") catch { _ => "" }, "/a/b")
  assert_eq(resolve("/a/b", "../c") catch { _ => "" }, "/a/c")
  let out : Result[String, Error] = Ok(resolve("/", "..")) catch {
    err => Err(err)
  }
  match out {
    Err(VfsError::VfsBadPath(_)) => ()
    _ => fail("expected VfsBadPath")
  }
}

///|
test "join 与 under_prefix（段边界判定）" {
  assert_eq(join("/a", "b//c") catch { _ => "" }, "/a/b/c")
  assert_eq(join("/", "b") catch { _ => "" }, "/b")
  assert_eq(join("/a", "") catch { _ => "" }, "/a")
  assert_eq(under_prefix("/a/b/c", "/a") catch { _ => false }, true)
  assert_eq(under_prefix("/ab", "/a") catch { _ => false }, false)
  assert_eq(under_prefix("/a", "/a") catch { _ => false }, false)
  assert_eq(under_prefix("/x", "/") catch { _ => false }, true)
}
