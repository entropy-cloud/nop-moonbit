/// x:extends 继承链契约（上游探针：nop-kernel/nop-xlang/src/main/java/io/nop/
/// xlang/xdsl/XDslExtender.java:202-247/272-283/303-310/411-436/475-483 +
/// xdsl/XDslExtendPhase.java:21 + nop-core .../resource/store/DeltaResourceStore.java:37-38/
/// 139-146 + ResourceHelper.java:348——探针 HEAD @5b0e96ca2489a6df411fd9bd87d782e1d67149e2，
/// ISS-0045 钉）。
/// 契约面：csv `x:extends`（`none` 忽略 defaultExtends；`super` →
/// `super:{currentPath}`，空 currentPath → ERR_XDSL_SUPER_EXTENDS_NO_CURRENT_PATH）、
/// 相对路径同目录绝对化（`_` 前缀同目录相对 base 由此承载）、`x:gen-extends`
/// 处理后删除（子节点 `x:extends` 先处理 = extendsSub 面）、`x:post-extends`
/// 确定性末相、链式 merge（外层 base 逐层 merge 后并入本节点）；base 缺失 →
/// loud ERR_XDSL_NOT_FIND_SUPER_NODE 族拒绝。Delta 路径对应规则
/// `_delta/{layerId}/{原路径}` 逐层 first-hit = WI2 已交付 nop-vfs
/// DeltaResourceStore/LayeredVfs 面，本包只接（DeltaVfsLoader 装载门面）不重建。

///|
/// 同目录相对路径绝对化（上游 StringHelper.absolutePath(loc.getPath(), path) 面：
/// 以 '/' 开头 = 绝对；否则相对 base 所在目录拼接——`x:extends="_NopFileRecord.xmeta"`
/// 同目录相对 base 由此承载）。
pub fn absolute_path(base_path : String, rel : String) -> String {
  if rel.has_prefix("/") {
    return rel
  }
  let mut idx = -1
  for i in 0..<base_path.length() {
    if base_path.get_char(i) == Some('/') {
      idx = i
    }
  }
  if idx < 0 {
    rel
  } else {
    base_path[0:idx + 1].to_owned() + rel
  }
}

///|
/// `_delta/{layerId}/{原路径}` 对应（上游 ResourceHelper.buildDeltaPath:348 = 
/// ResourceConstants.DELTA_PATH_PREFIX + layerId + path 的声明面；实际逐层
/// first-hit 解析 = nop-vfs DeltaResourceStore（WI2 ✓ 已交付），本函数只承载
/// 路径形契约）。
pub fn delta_layer_path(layer_id : String, path : String) -> String {
  "/_delta/" + layer_id + path
}

///|
/// Delta 层 first-hit 判别（上游 DeltaResourceStore.java:139-146 逐层序
/// buildDeltaPath 探测 first-hit 的 MoonBit 声明面）：按 layers 序逐层 lookup，
/// 首个命中返回 (layerId, content)；全层未命中 → None（调用方回落 base 层——
/// LayeredVfs 组合查找已承载该回落）。
pub fn resolve_delta_first_hit(
  lookup : (String) -> String?,
  layers : Array[String],
  path : String,
) -> (String, String)? {
  for layer in layers {
    match lookup(delta_layer_path(layer, path)) {
      Some(content) => return Some((layer, content))
      None => ()
    }
  }
  None
}

///|
/// Delta 层装载门面（WI2 ✓ 已交付 nop-vfs LayeredVfs 组合查找的接入面——挂载
/// 复用不重建；上游 DeltaResourceStore.getResource 链 + XDefMergeLoader 装载的
/// MoonBit 声明面）：base 层未命中 → loud ERR_XDSL_NOT_FIND_SUPER_NODE 族拒绝
/// （分支 3 裁决形）。
pub struct DeltaVfsLoader {
  vfs : @vfs.LayeredVfs
  tenant : String
}

///|
/// 构造：显式注入已装配 LayeredVfs（base 层挂内置声明面、delta 层挂
/// `/_delta/{layer}` 条目、case 输入不遮蔽 base——WI2/WI3 契约）+ 显式租户段。
pub fn DeltaVfsLoader::new(
  vfs : @vfs.LayeredVfs,
  tenant~ : String = "base",
) -> DeltaVfsLoader {
  { vfs, tenant, }
}

///|
/// 文本读取：命中 → Some(text)；未命中（含 delta 层全序探测后回落 base 层仍
/// 未命中）→ None。
pub fn DeltaVfsLoader::read(self : DeltaVfsLoader, path : String) -> String? {
  let text = self.vfs.get_raw_resource(self.tenant, path) catch { _ => "" }
  if text == "" {
    None
  } else {
    Some(text)
  }
}

///|
/// base 层挂载便捷门面（租户段前缀化挂载——LayeredVfs 查找仅在
/// `/tenant:<id>/` 前缀空间内命中，WI3 VfsSchemaRegistry 同形；实际写入 =
/// WI2 mount_raw 面）。
pub fn DeltaVfsLoader::mount_base(
  self : DeltaVfsLoader,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  self.vfs.mount_raw("/tenant:" + self.tenant + path, content)
}

///|
/// delta 层挂载便捷门面：写 `/tenant:<tenant>/_delta/<layerId><path>` 形条目
/// （`_delta/{layerId}/{原路径}` 对应规则的租户化挂载形）。
pub fn DeltaVfsLoader::mount_delta(
  self : DeltaVfsLoader,
  layer : String,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  self.vfs.mount_raw(
    "/tenant:" + self.tenant + "/_delta/" + layer + path,
    content,
  )
}

///|
/// XNode 装载：未命中 → loud ERR_XDSL_NOT_FIND_SUPER_NODE（`super:` 前缀在此
/// 剥离为自路径——上游 super:{currentPath} 经 RESOURCE_NS_SUPER 命名空间装载
/// 的 MoonBit 声明面）；非 XML → PSyntax。
pub fn DeltaVfsLoader::load_xnode(
  self : DeltaVfsLoader,
  path : String,
) -> @xml.XNode raise @parse.XDefError {
  let real = if path.has_prefix(SUPER_PATH_PREFIX) {
    path[SUPER_PATH_PREFIX.length():].to_owned()
  } else {
    path
  }
  let text = match self.read(real) {
    Some(t) => t
    None =>
      raise @parse.XDefError::PSyntax(
        "ERR_XDSL_NOT_FIND_SUPER_NODE: <" + real + ">",
      )
  }
  @xml.xnode_from_text(text~) catch {
    _ => raise @parse.XDefError::PSyntax("base <" + real + "> not valid XML")
  }
}

///|
fn is_space_at(s : String, i : Int32) -> Bool {
  match s.get_char(i) {
    Some(' ') | Some('\t') | Some('\r') | Some('\n') => true
    _ => false
  }
}

///|
/// csv 属性解析（上游 XplParseHelper.getAttrCsvSet 面：逗号分隔 + trim + 空段
/// 跳过）。
fn csv_set(text : String) -> Array[String] {
  let out : Array[String] = []
  let n = text.length()
  let mut start = 0
  for i in 0..<n {
    match text.get_char(i) {
      Some(',') => {
        push_trimmed(out, text, start, i)
        start = i + 1
      }
      _ => ()
    }
  }
  push_trimmed(out, text, start, n)
  out
}

///|
fn push_trimmed(out : Array[String], s : String, a : Int32, b : Int32) -> Unit {
  let mut lo = a
  let mut hi = b
  while lo < hi && is_space_at(s, lo) {
    lo = lo + 1
  }
  while hi > lo && is_space_at(s, hi - 1) {
    hi = hi - 1
  }
  if hi > lo {
    out.push(s[lo:hi].to_owned())
  }
}

///|
/// 子节点 `x:extends` 先处理（上游 extendsSub :411-436 面：即使 child 是
/// x:exp-extends，其内部 x:extends 也先于 exp-extends 执行——递归处理携带
/// x:extends / x:gen-extends 的直接子节点）。
fn extends_sub(
  elem : @xml.XElem,
  load : (String) -> @xml.XNode raise @parse.XDefError,
  current_path~ : String,
  default_extends~ : Array[String],
) -> Unit raise @parse.XDefError {
  let children = child_elems(elem)
  for child in children {
    let has_extends = match child {
      @xml.Elem(ce) => ce.x_attr(local_name="extends") is Some(_)
      @xml.Text(_) => false
    }
    let has_gen = has_gen_extends(child)
    if has_extends || has_gen {
      // 声明面：子节点解析结果回写替换（上游 child.replaceBy(sub)）。
      let sub = resolve_extends(child, load, current_path~, default_extends~)
      replace_child(elem, child, Some(sub))
    } else {
      match child {
        @xml.Elem(ce) => extends_sub(ce, load, current_path~, default_extends~)
        @xml.Text(_) => ()
      }
    }
  }
}

///|
fn replace_child(
  parent : @xml.XElem,
  old : @xml.XNode,
  new : @xml.XNode?,
) -> Unit {
  let replacement = match new {
    Some(n) => n
    None => return
  }
  for i in 0..<parent.children.length() {
    if parent.children[i] == old {
      parent.children[i] = replacement
      return
    }
  }
}

///|
/// x:gen-extends 存在判别。
fn has_gen_extends(node : @xml.XNode) -> Bool {
  match node {
    @xml.Elem(e) =>
      match unique_child(e, GEN_EXTENDS_TAG) {
        Some(_) => true
        None => false
      }
    @xml.Text(_) => false
  }
}

///|
fn unique_child(elem : @xml.XElem, tag : String) -> @xml.XElem? {
  let mut found : @xml.XElem? = None
  for c in child_elems(elem) {
    match c {
      @xml.Elem(ce) =>
        if ce.tag == tag {
          match found {
            Some(_) => return None
            None => found = Some(ce)
          }
        }
      @xml.Text(_) => ()
    }
  }
  found
}

///|
/// detach 直接子元素（就地从 children 移除）。
fn detach_child(elem : @xml.XElem, target : @xml.XElem) -> Unit {
  let out : Array[@xml.XNode] = []
  for c in elem.children {
    match c {
      @xml.Elem(ce) => if ce != target { out.push(c) }
      @xml.Text(_) => out.push(c)
    }
  }
  elem.children.clear()
  for c in out {
    elem.children.push(c)
  }
}

///|
/// x:extends 继承链解析（上游 XDslExtender.extendNode:202-247 + buildSource
/// :272-310 投影）：csv `x:extends` → `none` 忽略 defaultExtends / `super` →
/// `super:{currentPath}` / 其余同目录绝对化 → 逐层 load（缺失 → loud
/// ERR_XDSL_NOT_FIND_SUPER_NODE，经 loader）→ 子节点 extends 先处理（gen-extends
/// 删除）→ 链式 merge（mergeNode(null, xb) = xb）→ 并入本节点 → x:post-extends
/// 确定性末相（处理后删除）→ 结果剥离 x:extends 属性。gen-extends/post-extends
/// 的 cp 表达式求值 = 宿主排除面：其子元素按 inline 源承接（README 降级表行）。
pub fn resolve_extends(
  node : @xml.XNode,
  load : (String) -> @xml.XNode raise @parse.XDefError,
  current_path~ : String = "",
  default_extends~ : Array[String] = [],
) -> @xml.XNode raise @parse.XDefError {
  let elem = match node {
    @xml.Elem(e) => e
    @xml.Text(_) => return node
  }
  let extends_attr = elem.x_attr(local_name="extends")
  let mut static_paths : Array[String] = []
  let mut ignore_defaults = false
  match extends_attr {
    Some(text) =>
      for p in csv_set(text) {
        if p == EXTENDS_NONE {
          ignore_defaults = true
          static_paths = []
        } else if p == EXTENDS_SUPER {
          if current_path == "" {
            raise @parse.XDefError::PSyntax(
              "ERR_XDSL_SUPER_EXTENDS_NO_CURRENT_PATH",
            )
          }
          static_paths.push(SUPER_PATH_PREFIX + current_path)
        } else {
          static_paths.push(absolute_path(current_path, p))
        }
      }
    None => ()
  }
  let static_paths = if ignore_defaults {
    static_paths
  } else {
    let all : Array[String] = []
    for p in default_extends {
      all.push(p)
    }
    for p in static_paths {
      all.push(p)
    }
    all
  }
  // 子节点 x:extends 先处理（extendsSub 面）。
  extends_sub(elem, load, current_path~, default_extends~)
  // x:gen-extends：处理（cp 求值 = 宿主排除，子元素 inline 源承接）后删除。
  let gen_extends = unique_child(elem, GEN_EXTENDS_TAG)
  let gen_sources : Array[@xml.XNode] = match gen_extends {
    Some(ge) => {
      detach_child(elem, ge)
      child_elems(ge)
    }
    None => []
  }
  // 链式 merge：外层 base 逐层 mergeNode（首源直取 = mergeNode(null, xb) 面）。
  let mut merged : @xml.XNode? = None
  for p in static_paths {
    let src = load(p)
    merged = match merged {
      None => Some(src)
      Some(acc) => Some(merge(acc, src, def_has_child=true))
    }
  }
  for src in gen_sources {
    merged = match merged {
      None => Some(src)
      Some(acc) => Some(merge(acc, src, def_has_child=true))
    }
  }
  let mut result = match merged {
    None => node
    Some(base) => merge(base, node, def_has_child=true)
  }
  // x:post-extends：确定性末相（处理前所有其它 xtend 逻辑已执行；处理后删除）。
  let post = match result {
    @xml.Elem(re) => unique_child(re, POST_EXTENDS_TAG)
    @xml.Text(_) => None
  }
  match post {
    Some(pe) => {
      match result {
        @xml.Elem(re) => detach_child(re, pe)
        @xml.Text(_) => ()
      }
      for src in child_elems(pe) {
        result = merge(result, src, def_has_child=true)
      }
    }
    None => ()
  }
  // 结果剥离 x:extends（上游 node.removeAttr(keys.EXTENDS) 面）。
  match result {
    @xml.Elem(re) => {
      let _ = re.attrs.remove(EXTENDS_ATTR)
    }
    @xml.Text(_) => ()
  }
  result
}

///|
/// 经 DeltaVfsLoader 的继承链解析便捷门面（`super:` 自路径剥离在 loader 处）。
pub fn resolve_extends_vfs(
  node : @xml.XNode,
  loader : DeltaVfsLoader,
  current_path~ : String = "",
  default_extends~ : Array[String] = [],
) -> @xml.XNode raise @parse.XDefError {
  resolve_extends(
    node,
    fn(path) raise @parse.XDefError { DeltaVfsLoader::load_xnode(loader, path) },
    current_path~,
    default_extends~,
  )
}
