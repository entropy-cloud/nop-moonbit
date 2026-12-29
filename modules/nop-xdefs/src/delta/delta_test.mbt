/// WI4 增量测试族：Delta 合并算子契约（OverrideHelper 归并表 + DeltaMerger
/// 八分支/子节点隐式 replace/final 拒覆盖）、x:extends 继承链（super 自路径/
/// none/相对 base/缺失 base loud 拒绝/漏 super 静默整文件替换登记形）、JSON
/// 差量面（静态链 merge/x:override=replace 标记/cleanDelta）、`_delta/{layer}/`
/// 路径对应（first-hit + LayeredVfs WI2 挂载面接入）。

///|

///|
/// 受检错误捕获面（工具链 `try?` 已移除——偏差事实族；PSyntax/PRef 消息文本承载）。
fn[T] err_msg(f : () -> T raise @parse.XDefError) -> String {
  let v = f() catch {
    e =>
      match e {
        @parse.XDefError::PSyntax(m) => return m
        @parse.XDefError::PRef(m) => return m
        @parse.XDefError::PUnsupported(m) => return m
      }
  }
  let _ = v
  "<no-error>"
}

///|
/// 直接子元素列表（测试面 helper，delta 包私有 child_elems 同形）。
fn child_elems(elem : @xml.XElem) -> Array[@xml.XNode] {
  let out : Array[@xml.XNode] = []
  for c in elem.children {
    match c {
      @xml.Elem(_) => out.push(c)
      @xml.Text(_) => ()
    }
  }
  out
}

///|
fn parse_xml(text : String) -> @xml.XElem {
  let node = @xml.xnode_from_text(text~) catch {
    _ => abort("fixture xml invalid")
  }
  match node {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("fixture xml invalid")
  }
}

///|
fn elem_node(elem : @xml.XElem) -> @xml.XNode {
  @xml.Elem(elem)
}

///|
test "merged_override — OverrideHelper.s_mapping 归并表逐行投影" {
  // d(null, REMOVE, REMOVE) / d(null, REPLACE, REPLACE) + REMOVE/REPLACE 恒等终态
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideMerge),
      @model.XDefOverride::OverrideRemove,
    ),
    Some(@model.XDefOverride::OverrideRemove),
  )
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideAppend),
      @model.XDefOverride::OverrideReplace,
    ),
    Some(@model.XDefOverride::OverrideReplace),
  )
  // PREPEND + APPEND = MERGE_SUPER；APPEND + PREPEND = MERGE_SUPER
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverridePrepend),
      @model.XDefOverride::OverrideAppend,
    ),
    Some(@model.XDefOverride::OverrideMergeSuper),
  )
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideAppend),
      @model.XDefOverride::OverridePrepend,
    ),
    Some(@model.XDefOverride::OverrideMergeSuper),
  )
  // MERGE + APPEND = REPLACE（「存在问题」注释行逐行保留）
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideMerge),
      @model.XDefOverride::OverrideAppend,
    ),
    Some(@model.XDefOverride::OverrideReplace),
  )
  // REMOVE + MERGE = REPLACE；APPEND + MERGE = null（不允许合并）
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideRemove),
      @model.XDefOverride::OverrideMerge,
    ),
    Some(@model.XDefOverride::OverrideReplace),
  )
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideAppend),
      @model.XDefOverride::OverrideMerge,
    ),
    None,
  )
  // MERGE_REPLACE 对任意 a = MERGE_REPLACE
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideAppend),
      @model.XDefOverride::OverrideMergeReplace,
    ),
    Some(@model.XDefOverride::OverrideMergeReplace),
  )
  // MERGE_SUPER + BOUNDED_MERGE = null；MERGE + BOUNDED_MERGE = BOUNDED_MERGE
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideMergeSuper),
      @model.XDefOverride::OverrideBoundedMerge,
    ),
    None,
  )
  assert_eq(
    @delta.merged_override(
      Some(@model.XDefOverride::OverrideMerge),
      @model.XDefOverride::OverrideBoundedMerge,
    ),
    Some(@model.XDefOverride::OverrideBoundedMerge),
  )
}

///|
test "merge — 默认 MERGE 递归合并（属性并入 + 同标签子节点递归）" {
  let base = parse_xml(
    "<root a=\"1\" x:override=\"merge\"><child p=\"1\"/><other/></root>",
  )
  let delta = parse_xml("<root b=\"2\"><child q=\"3\"/><extra/></root>")
  let merged = @delta.merge(elem_node(base), elem_node(delta))
  let e = match merged {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(e.attrs.get("a"), Some("1"))
  assert_eq(e.attrs.get("b"), Some("2"))
  assert_eq(e.attrs.get("x:override"), Some("merge"))
  // 同标签 child 递归合并：p + q 并存
  let child = match child_elems(e)[0] {
    @xml.Elem(ce) => ce
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(child.tag, "child")
  assert_eq(child.attrs.get("p"), Some("1"))
  assert_eq(child.attrs.get("q"), Some("3"))
  // delta 独有子节点追加于后：other + extra
  assert_eq(child_elems(e).length(), 3)
  assert_eq(
    match child_elems(e)[1] {
      @xml.Elem(x) => x.tag
      @xml.Text(_) => ""
    },
    "other",
  )
  assert_eq(
    match child_elems(e)[2] {
      @xml.Elem(x) => x.tag
      @xml.Text(_) => ""
    },
    "extra",
  )
}

///|
test "merge — defNode 无子节点 → 子节点隐式 MERGE_REPLACE（DeltaMerger.java:47-52）" {
  let base = parse_xml("<root a=\"1\"><child/></root>")
  let delta = parse_xml("<root b=\"2\"/>")
  let merged = @delta.merge(
    elem_node(base),
    elem_node(delta),
    def_has_child=false,
  )
  let e = match merged {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  // MERGE_REPLACE：属性并入 + 体整体取 delta（基点子节点清空）
  assert_eq(e.attrs.get("a"), Some("1"))
  assert_eq(e.attrs.get("b"), Some("2"))
  assert_eq(e.attrs.get("x:override"), Some("merge-replace"))
  assert_eq(child_elems(e).length(), 0)
}

///|
test "merge — final 基点拒覆盖（:53-57）+ for_prototype 豁免" {
  let base = parse_xml("<root x:final=\"true\"/>")
  let delta = parse_xml("<root/>")
  let err = err_msg(fn() raise @parse.XDefError {
    @delta.merge(elem_node(base), elem_node(delta))
  })
  assert_eq(err, "ERR_XDSL_FINAL_NODE_NOT_ALLOW_OVERRIDE: <root>")
  // prototype 合并时 xa 只是模板，不需要检查 final 属性
  let _ = @delta.merge(elem_node(base), elem_node(delta), for_prototype=true)
}

///|
test "merge — REMOVE 分支（x:abstract 置位 + 清体）与算子归并 None 拒绝" {
  let base = parse_xml("<root a=\"1\"><child/></root>")
  let delta = parse_xml("<root x:override=\"remove\"/>")
  let merged = @delta.merge(elem_node(base), elem_node(delta))
  let e = match merged {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(e.attrs.get("x:abstract"), Some("true"))
  assert_eq(e.attrs.get("a"), None)
  assert_eq(child_elems(e).length(), 0)
  // APPEND + MERGE = null → ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE
  let base2 = parse_xml("<root x:override=\"append\"/>")
  let delta2 = parse_xml("<root x:override=\"merge\"/>")
  let err2 = err_msg(fn() raise @parse.XDefError {
    @delta.merge(elem_node(base2), elem_node(delta2))
  })
  assert_eq(err2, "ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE: <root> + <root>")
}

///|
test "merge — APPEND/PREPEND 子节点序 + REPLACE 体整体替换" {
  let base = parse_xml("<root><a/><b/></root>")
  let delta = parse_xml("<root><z/></root>")
  let appended = @delta.merge(elem_node(base), elem_node(delta))
  assert_eq(
    match
      child_elems(
        match appended {
          @xml.Elem(e) => e
          @xml.Text(_) => abort("elem expected")
        },
      )[0] {
      @xml.Elem(x) => x.tag
      @xml.Text(_) => ""
    },
    "a",
  )
  assert_eq(
    match
      child_elems(
        match appended {
          @xml.Elem(e) => e
          @xml.Text(_) => abort("elem expected")
        },
      )[2] {
      @xml.Elem(x) => x.tag
      @xml.Text(_) => ""
    },
    "z",
  )
  let prepended = @delta.merge(
    elem_node(base),
    elem_node(parse_xml("<root x:override=\"prepend\"><z/></root>")),
  )
  assert_eq(
    match
      child_elems(
        match prepended {
          @xml.Elem(e) => e
          @xml.Text(_) => abort("elem expected")
        },
      )[0] {
      @xml.Elem(x) => x.tag
      @xml.Text(_) => ""
    },
    "z",
  )
  let replaced = @delta.merge(
    elem_node(base),
    elem_node(parse_xml("<root x:override=\"replace\"><only r=\"1\"/></root>")),
  )
  let re = match replaced {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(child_elems(re).length(), 1)
  assert_eq(re.attrs.get("x:override"), Some("replace"))
}

///|
/// extends-basic 形装载表（dsl:xdef §b extends-basic 契约形态的固定 expected
/// 面：base 层声明 + case 层 delta，`x:extends` 经 loader 装载合并）。
fn extends_loader() -> (String) -> @xml.XNode raise @parse.XDefError {
  fn(path) raise @parse.XDefError {
    match path {
      "/_vfs/test/_Base.xdef" =>
        elem_node(
          parse_xml("<entry a=\"1\"><child p=\"1\"/><base-only/></entry>"),
        )
      "/_vfs/test/_ChildBase.xdef" => elem_node(parse_xml("<child p=\"1\"/>"))
      _ =>
        raise @parse.XDefError::PSyntax(
          "ERR_XDSL_NOT_FIND_SUPER_NODE: <" + path + ">",
        )
    }
  }
}

///|
test "resolve_extends — x:extends 合并链 + 结果剥离 x:extends（extends-basic 形）" {
  let delta = parse_xml(
    "<entry x:extends=\"_Base.xdef\" b=\"2\"><child q=\"3\"/></entry>",
  )
  let resolved = @delta.resolve_extends(
    elem_node(delta),
    extends_loader(),
    current_path="/_vfs/test/my.xdef",
  )
  let e = match resolved {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  // 同目录相对 base 解析命中（`_` 前缀同目录相对 base 形）
  assert_eq(e.attrs.get("a"), Some("1"))
  assert_eq(e.attrs.get("b"), Some("2"))
  assert_eq(e.attrs.get("x:extends"), None)
  assert_eq(child_elems(e).length(), 2)
  let child = match child_elems(e)[0] {
    @xml.Elem(ce) => ce
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(child.attrs.get("p"), Some("1"))
  assert_eq(child.attrs.get("q"), Some("3"))
  // base-only 子节点承接
  assert_eq(
    match child_elems(e)[1] {
      @xml.Elem(x) => x.tag
      @xml.Text(_) => ""
    },
    "base-only",
  )
}

///|
test "resolve_extends — x:extends=\"super\" → super:{currentPath} 自路径装载" {
  let delta = parse_xml("<entry x:extends=\"super\" b=\"2\"/>")
  let mut got_path = ""
  let loader : (String) -> @xml.XNode raise @parse.XDefError = fn(path) {
    // super: 前缀剥离在 loader 处承载（自路径断言移至闭包外）
    got_path = path
    elem_node(parse_xml("<entry a=\"1\"/>"))
  }
  let resolved = @delta.resolve_extends(
    elem_node(delta),
    loader,
    current_path="/_vfs/test/my.xmeta",
  )
  let e = match resolved {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(e.attrs.get("a"), Some("1"))
  assert_eq(e.attrs.get("b"), Some("2"))
  assert_eq(got_path, "super:/_vfs/test/my.xmeta")
}

///|
test "resolve_extends — super 无 currentPath → ERR_XDSL_SUPER_EXTENDS_NO_CURRENT_PATH" {
  let delta = parse_xml("<entry x:extends=\"super\"/>")
  let err = err_msg(fn() raise @parse.XDefError {
    @delta.resolve_extends(elem_node(delta), extends_loader())
  })
  assert_eq(err, "ERR_XDSL_SUPER_EXTENDS_NO_CURRENT_PATH")
}

///|
test "resolve_extends — x:extends=\"none\" 忽略 defaultExtends" {
  let delta = parse_xml("<entry x:extends=\"none\"/>")
  let mut default_loaded = false
  let loader : (String) -> @xml.XNode raise @parse.XDefError = fn(_path) {
    default_loaded = true
    elem_node(parse_xml("<entry/>"))
  }
  let _ = @delta.resolve_extends(elem_node(delta), loader, default_extends=[
    "/_vfs/test/_Base.xdef",
  ])
  assert_eq(default_loaded, false)
}

///|
/// 分支 2 冻结契约（Closed Adjudication ③）：delta 文件漏 x:extends="super" →
/// 上游静默整文件替换、无错误——MoonBit 合同面同样接受（响亮化 = README 分歧
/// 表登记，非运行时 loud 拒绝）。
test "failure-forms — 漏 super 静默整文件替换：接受 + 结果 = delta 全文件（登记形）" {
  let delta = parse_xml("<entry b=\"2\"/>")
  let resolved = @delta.resolve_extends(
    elem_node(delta),
    extends_loader(),
    current_path="/_vfs/test/my.xmeta",
  )
  // 接受：无错误；结果 = delta 文件自身（base 内容静默丢失的整文件替换形态）
  let e = match resolved {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(e.attrs.get("b"), Some("2"))
  assert_eq(e.attrs.get("a"), None)
  assert_eq(e.attrs.get("x:extends"), None)
}

///|
/// 分支 3：x:extends 指向不存在的 base → loud ERR_XDSL_NOT_FIND_SUPER_NODE 族
/// 拒绝（经 @delta.DeltaVfsLoader LayeredVfs 接入面）。
test "failure-forms — 缺失 base → loud ERR_XDSL_NOT_FIND_SUPER_NODE" {
  let vfs = @vfs.LayeredVfs::new()
  vfs.mount_base("/_vfs/test/_Base.xmeta", "<entry a=\"1\"/>")
  let loader = @delta.DeltaVfsLoader::new(vfs)
  loader.mount_base("/_vfs/test/_Base.xmeta", "<entry a=\"1\"/>") catch {
    _ => abort("mount")
  }
  let delta = parse_xml("<entry x:extends=\"_Missing.xmeta\"/>")
  let err = err_msg(fn() raise @parse.XDefError {
    @delta.resolve_extends_vfs(
      elem_node(delta),
      loader,
      current_path="/_vfs/test/my.xmeta",
    )
  })
  assert_eq(err, "ERR_XDSL_NOT_FIND_SUPER_NODE: </_vfs/test/_Missing.xmeta>")
}

///|
test "resolve_extends — x:gen-extends 处理后删除 + x:post-extends 确定性末相" {
  let delta = parse_xml(
    "<entry x:extends=\"_Base.xdef\"><x:gen-extends><entry g=\"9\"/></x:gen-extends></entry>",
  )
  let resolved = @delta.resolve_extends(
    elem_node(delta),
    extends_loader(),
    current_path="/_vfs/test/my.xdef",
  )
  let e = match resolved {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  // gen-extends 子源 inline 承接（属性并入 = 声明面；cp 求值 = 宿主排除面）
  // 后节点本体删除
  assert_eq(e.attrs.get("g"), Some("9"))
  let tags : Array[String] = []
  for c in child_elems(e) {
    match c {
      @xml.Elem(x) => tags.push(x.tag)
      @xml.Text(_) => ()
    }
  }
  assert_eq(tags, ["child", "base-only"])
}

///|
test "resolve_extends — 子节点 x:extends 先处理（extendsSub 面）" {
  let delta = parse_xml(
    "<entry x:extends=\"_Base.xdef\"><child x:extends=\"_ChildBase.xdef\" q=\"3\"/></entry>",
  )
  let resolved = @delta.resolve_extends(
    elem_node(delta),
    extends_loader(),
    current_path="/_vfs/test/my.xdef",
  )
  let e = match resolved {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  // 子节点先于父节点合并处理：child 承接 base 声明（p=1）+ 自身 q=3
  let child = match child_elems(e)[0] {
    @xml.Elem(ce) => ce
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(child.tag, "child")
  assert_eq(child.attrs.get("p"), Some("1"))
  assert_eq(child.attrs.get("q"), Some("3"))
  assert_eq(child.attrs.get("x:extends"), None)
}

///|
/// xmeta 相对 base 形（dsl:xmeta §b：`x:extends="_NopFileRecord.xmeta"` 同目录
/// 相对 base，base 文件随 case 逐字节复制布局）。
test "failure-forms — xmeta 同目录相对 base 经 LayeredVfs 装载合并" {
  let vfs = @vfs.LayeredVfs::new()
  let loader = @delta.DeltaVfsLoader::new(vfs)
  loader.mount_base(
    "/_vfs/test/_NopFileRecord.xmeta", "<entity name=\"NopFileRecord\"/>",
  ) catch {
    _ => abort("mount")
  }
  let delta = parse_xml("<entity x:extends=\"_NopFileRecord.xmeta\" x=\"2\"/>")
  let resolved = @delta.resolve_extends_vfs(
    elem_node(delta),
    loader,
    current_path="/_vfs/test/my-record.xmeta",
  )
  let e = match resolved {
    @xml.Elem(e) => e
    @xml.Text(_) => abort("elem expected")
  }
  assert_eq(e.attrs.get("name"), Some("NopFileRecord"))
  assert_eq(e.attrs.get("x"), Some("2"))
}

///|
/// `_delta/{layerId}/{原路径}` 路径对应规则 + 逐层 first-hit（DeltaResourceStore
/// :37-38/:139-146 声明面）。
test "delta-path — buildDeltaPath 形 + 逐层 first-hit" {
  assert_eq(
    @delta.delta_layer_path("app", "/nop/commons/a.html"),
    "/_delta/app/nop/commons/a.html",
  )
  let lookup : (String) -> String? = fn(path) {
    match path {
      "/_delta/product/nop/a.xml" => Some("product-content")
      "/_delta/platform/nop/a.xml" => Some("platform-content")
      _ => None
    }
  }
  // 层序 app → product → platform first-hit
  let hit = @delta.resolve_delta_first_hit(
    lookup,
    ["app", "product", "platform"],
    "/nop/a.xml",
  )
  assert_eq(hit, Some(("product", "product-content")))
  let miss = @delta.resolve_delta_first_hit(lookup, ["app"], "/nop/a.xml")
  assert_eq(miss, None)
}

///|
/// WI2 ✓ 已交付 LayeredVfs 挂载面接入（mounted-not-rebuilt）：base 层 +
/// delta 层 mount 后组合查找命中 delta 条目；base 条目零触碰。
test "delta-path — LayeredVfs 挂载接入（delta 命中遮蔽 base，base 未命中回落）" {
  let vfs = @vfs.LayeredVfs::new()
  let loader = @delta.DeltaVfsLoader::new(vfs)
  loader.mount_base("/nop/a.xml", "base-content") catch {
    _ => abort("mount")
  }
  loader.mount_delta("app", "/nop/a.xml", "delta-content") catch {
    _ => abort("mount")
  }
  assert_eq(loader.read("/nop/a.xml"), Some("delta-content"))
  assert_eq(loader.read("/nop/b.xml"), None)
  // base-only 路径经 delta 层全序探测后回落 base 层
  loader.mount_base("/nop/c.xml", "base-only") catch {
    _ => abort("mount")
  }
  assert_eq(loader.read("/nop/c.xml"), Some("base-only"))
}

///|
/// JSON 差量面（DeltaJsonLoader/JsonExtender 投影）：静态链 merge + 相对→绝对 +
/// 处理后 x:override=replace 标记 + cleanDelta 去键 + 缺失 base loud 拒绝。
fn json_fixture() -> @value.Value {
  let m : Map[String, @value.Value] = Map([])
  m.set("a", @value.VInt(1L))
  let nested : Map[String, @value.Value] = Map([])
  nested.set("p", @value.VInt(1L))
  m.set("nested", @value.VMap(nested))
  @value.VMap(m)
}

///|
test "json-delta — 静态链 merge、相对→绝对、replace 标记、cleanDelta" {
  let load : (String) -> @value.Value raise @parse.XDefError = fn(
    path,
  ) raise @parse.XDefError {
    match path {
      "/_vfs/test/_base.json" => json_fixture()
      _ =>
        raise @parse.XDefError::PSyntax(
          "ERR_XDSL_NOT_FIND_SUPER_NODE: <" + path + ">",
        )
    }
  }
  let m : Map[String, @value.Value] = Map([])
  m.set("x:extends", @value.VStr("_base.json"))
  m.set("b", @value.VStr("2"))
  let nested : Map[String, @value.Value] = Map([])
  nested.set("q", @value.VInt(3L))
  m.set("nested", @value.VMap(nested))
  let resolved = @delta.json_resolve_extends(
    @value.VMap(m),
    load,
    base_path="/_vfs/test/my.json",
  )
  match resolved {
    @value.VMap(out) => {
      // base 键承接 + delta 覆盖；嵌套 map 递归合并
      assert_eq(out.get("a"), Some(@value.VInt(1L)))
      assert_eq(out.get("b"), Some(@value.VStr("2")))
      match out.get("nested") {
        Some(@value.VMap(nm)) => {
          assert_eq(nm.get("p"), Some(@value.VInt(1L)))
          assert_eq(nm.get("q"), Some(@value.VInt(3L)))
        }
        _ => abort("nested map expected")
      }
      // cleanDelta：差量键剥离（含处理后的 x:override=replace 标记）
      assert_eq(out.get("x:extends"), None)
      assert_eq(out.get("x:override"), None)
    }
    _ => abort("map expected")
  }
  // clean=false 保留标记面（JsonExtender.java:88-89 处理后标记 replace）
  let m2 : Map[String, @value.Value] = Map([])
  m2.set("x:extends", @value.VStr("_base.json"))
  let resolved2 = @delta.json_resolve_extends(
    @value.VMap(m2),
    load,
    base_path="/_vfs/test/my.json",
    clean=false,
  )
  match resolved2 {
    @value.VMap(out2) =>
      assert_eq(out2.get("x:override"), Some(@value.VStr("replace")))
    _ => abort("map expected")
  }
}

///|
test "json-delta — 无 x:extends 原样返回；缺失 base loud ERR_XDSL_NOT_FIND_SUPER_NODE" {
  let load : (String) -> @value.Value raise @parse.XDefError = fn(
    _path,
  ) raise @parse.XDefError {
    raise @parse.XDefError::PSyntax("ERR_XDSL_NOT_FIND_SUPER_NODE: <x>")
  }
  let m : Map[String, @value.Value] = Map([])
  m.set("b", @value.VStr("2"))
  let plain = @delta.json_resolve_extends(@value.VMap(m), load)
  assert_eq(plain, @value.VMap(m))
  let m2 : Map[String, @value.Value] = Map([])
  m2.set("x:extends", @value.VStr("_missing.json"))
  let err = err_msg(fn() raise @parse.XDefError {
    @delta.json_resolve_extends(@value.VMap(m2), load)
  })
  assert_eq(err, "ERR_XDSL_NOT_FIND_SUPER_NODE: <x>")
}

///|
/// 无效 x:override 文本 → ERR_XDSL_INVALID_OVERRIDE_ATTR（OverrideHelper
/// getOverride 拒绝面）。
test "override_attr — 非法算子文本 loud 拒绝" {
  let elem = parse_xml("<root x:override=\"bogus\"/>")
  let err = err_msg(fn() raise @parse.XDefError { @delta.override_attr(elem) })
  assert_eq(err, "ERR_XDSL_INVALID_OVERRIDE_ATTR: <bogus>")
}
