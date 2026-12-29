/// Delta 合并算子契约（上游探针：nop-kernel/nop-xlang/src/main/java/io/nop/xlang/
/// delta/DeltaMerger.java:45-101 + delta/OverrideHelper.java——探针时点 worktree
/// nop-entropy-master HEAD =
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2，
/// ISS-0045 钉）。
/// 契约面：`x:override` 算子读取（invalid → ERR_XDSL_INVALID_OVERRIDE_ATTR 面）、
/// OverrideHelper.s_mapping 归并表（结果 null → ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE
/// 面）、DeltaMerger.merge 八分支投影（defNode 无子节点 → 子节点隐式 MERGE_REPLACE
/// :47-52；final 拒覆盖 :53-57；REMOVE→x:abstract 置位、REPLACE/PREPEND/APPEND/
/// MERGE/MERGE_SUPER/MERGE_REPLACE/BOUNDED_MERGE 逐分支；合并后 x:override 写回
/// 归并算子）。XDefOverride 八值枚举复用 model 包绑定②（不裁剪）。

///|
/// XDslKeys("x") 键面常量（本包独立声明，保持 model/parse 包面不变；
/// 上游 XDslKeys.OVERRIDE/FINAL/ABSTRACT/GEN_EXTENDS/POST_EXTENDS/EXTENDS）。
pub const EXTENDS_ATTR : String = "x:extends"

///|
pub const OVERRIDE_ATTR : String = "x:override"

///|
pub const FINAL_ATTR : String = "x:final"

///|
pub const ABSTRACT_ATTR : String = "x:abstract"

///|
pub const GEN_EXTENDS_TAG : String = "x:gen-extends"

///|
pub const POST_EXTENDS_TAG : String = "x:post-extends"

///|
/// 上游 XDslConstants.EXTENDS_NONE / EXTENDS_SUPER + ResourceConstants.RESOURCE_NS_SUPER。
pub const EXTENDS_NONE : String = "none"

///|
pub const EXTENDS_SUPER : String = "super"

///|
pub const SUPER_PATH_PREFIX : String = "super:"

///|
/// `x:override` 算子读取（上游 OverrideHelper.getOverride(node, key)：attrText
/// 非空 → XDefOverride.fromText，未知文本 → ERR_XDSL_INVALID_OVERRIDE_ATTR）。
pub fn override_attr(
  elem : @xml.XElem,
) -> @model.XDefOverride? raise @parse.XDefError {
  match elem.x_attr(local_name="override") {
    Some(text) =>
      match @model.override_from_text(text) {
        Some(o) => Some(o)
        None =>
          raise @parse.XDefError::PSyntax(
            "ERR_XDSL_INVALID_OVERRIDE_ATTR: <" + text + ">",
          )
      }
    None => None
  }
}

///|
/// OverrideHelper.s_mapping 归并表（两次相邻 override 满足结合律；结果 None =
/// 不允许执行这种合并）。REMOVE/REPLACE 为恒等终态（d(null, REMOVE, REMOVE) /
/// d(null, REPLACE, REPLACE)，其余 a 全行覆盖）。
pub fn merged_override(
  a : @model.XDefOverride?,
  b : @model.XDefOverride,
) -> @model.XDefOverride? {
  match b {
    @model.XDefOverride::OverrideRemove => Some(b)
    @model.XDefOverride::OverrideReplace => Some(b)
    @model.XDefOverride::OverrideAppend =>
      match a {
        Some(@model.XDefOverride::OverridePrepend) =>
          Some(@model.XDefOverride::OverrideMergeSuper)
        Some(@model.XDefOverride::OverrideAppend) =>
          Some(@model.XDefOverride::OverrideAppend)
        Some(@model.XDefOverride::OverrideMergeSuper) =>
          Some(@model.XDefOverride::OverrideMergeSuper)
        Some(@model.XDefOverride::OverrideMergeReplace) =>
          Some(@model.XDefOverride::OverrideMergeReplace)
        _ => Some(@model.XDefOverride::OverrideReplace)
      }
    @model.XDefOverride::OverridePrepend =>
      match a {
        Some(@model.XDefOverride::OverridePrepend) =>
          Some(@model.XDefOverride::OverridePrepend)
        Some(@model.XDefOverride::OverrideMergeSuper) =>
          Some(@model.XDefOverride::OverrideMergeSuper)
        Some(@model.XDefOverride::OverrideMergeReplace) =>
          Some(@model.XDefOverride::OverrideMergeReplace)
        Some(@model.XDefOverride::OverrideAppend) =>
          Some(@model.XDefOverride::OverrideMergeSuper)
        _ => Some(@model.XDefOverride::OverrideReplace)
      }
    @model.XDefOverride::OverrideMerge =>
      match a {
        Some(@model.XDefOverride::OverrideRemove) =>
          Some(@model.XDefOverride::OverrideReplace)
        Some(@model.XDefOverride::OverrideReplace) =>
          Some(@model.XDefOverride::OverrideReplace)
        Some(@model.XDefOverride::OverrideAppend) => None
        Some(@model.XDefOverride::OverridePrepend) => None
        Some(@model.XDefOverride::OverrideMerge) => Some(b)
        Some(@model.XDefOverride::OverrideMergeSuper) => None
        Some(@model.XDefOverride::OverrideMergeReplace) =>
          Some(@model.XDefOverride::OverrideMergeReplace)
        Some(@model.XDefOverride::OverrideBoundedMerge) =>
          Some(@model.XDefOverride::OverrideBoundedMerge)
        None => Some(@model.XDefOverride::OverrideMerge)
      }
    @model.XDefOverride::OverrideMergeSuper =>
      match a {
        Some(@model.XDefOverride::OverrideRemove) =>
          Some(@model.XDefOverride::OverrideReplace)
        Some(@model.XDefOverride::OverrideReplace) =>
          Some(@model.XDefOverride::OverrideReplace)
        Some(@model.XDefOverride::OverrideAppend) => Some(b)
        Some(@model.XDefOverride::OverridePrepend) => Some(b)
        Some(@model.XDefOverride::OverrideMerge) => None
        Some(@model.XDefOverride::OverrideMergeSuper) => Some(b)
        Some(@model.XDefOverride::OverrideMergeReplace) =>
          Some(@model.XDefOverride::OverrideMergeReplace)
        Some(@model.XDefOverride::OverrideBoundedMerge) => None
        None => Some(b)
      }
    @model.XDefOverride::OverrideMergeReplace =>
      match a {
        _ => Some(b)
      }
    @model.XDefOverride::OverrideBoundedMerge =>
      match a {
        Some(@model.XDefOverride::OverrideRemove) =>
          Some(@model.XDefOverride::OverrideReplace)
        Some(@model.XDefOverride::OverrideReplace) =>
          Some(@model.XDefOverride::OverrideReplace)
        Some(@model.XDefOverride::OverrideAppend) => None
        Some(@model.XDefOverride::OverridePrepend) => None
        Some(@model.XDefOverride::OverrideMerge) => Some(b)
        Some(@model.XDefOverride::OverrideMergeSuper) => None
        Some(@model.XDefOverride::OverrideMergeReplace) =>
          Some(@model.XDefOverride::OverrideMergeReplace)
        Some(@model.XDefOverride::OverrideBoundedMerge) => Some(b)
        None => Some(b)
      }
  }
}

///|
/// DeltaMerger.merge 投影（XNode 面）：默认算子 = MERGE；defNode 无子节点 →
/// 默认 MERGE_REPLACE（DeltaMerger.java:47-52 子节点隐式 replace）；final 基点
/// 拒覆盖（:53-57，for_prototype 时豁免）；归并算子 None →
/// ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE；八分支逐面投影；合并后写回
/// x:override = 归并算子 text 形。def_default_override 承载
/// IXDefNode.getXdefDefaultOverride 槽位（可空实态）。
pub fn merge(
  base : @xml.XNode,
  delta : @xml.XNode,
  def_has_child~ : Bool = true,
  def_default_override~ : @model.XDefOverride? = None,
  for_prototype~ : Bool = false,
) -> @xml.XNode raise @parse.XDefError {
  let default_override = if def_has_child {
    @model.XDefOverride::OverrideMerge
  } else {
    @model.XDefOverride::OverrideMergeReplace
  }
  let base_elem = match base {
    @xml.Elem(e) => e
    @xml.Text(_) =>
      raise @parse.XDefError::PSyntax(
        "ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE: base must be element",
      )
  }
  let delta_elem = match delta {
    @xml.Elem(e) => e
    @xml.Text(t) => return @xml.Text(t)
  }
  let o_a = match override_attr(base_elem) {
    Some(o) => Some(o)
    None =>
      match def_default_override {
        Some(o) => Some(o)
        None => Some(default_override)
      }
  }
  let o_b = match override_attr(delta_elem) {
    Some(o) => o
    None =>
      match def_default_override {
        Some(o) => o
        None => default_override
      }
  }
  let merged = match merged_override(o_a, o_b) {
    Some(m) => m
    None =>
      raise @parse.XDefError::PSyntax(
        "ERR_XDSL_NOT_ALLOW_MERGE_BETWEEN_NODE: <" +
        base_elem.tag +
        "> + <" +
        delta_elem.tag +
        ">",
      )
  }
  if !for_prototype && final_attr_true(base_elem) {
    raise @parse.XDefError::PSyntax(
      "ERR_XDSL_FINAL_NODE_NOT_ALLOW_OVERRIDE: <" + base_elem.tag + ">",
    )
  }
  let result = match o_b {
    @model.XDefOverride::OverrideRemove => op_remove(base_elem)
    @model.XDefOverride::OverrideReplace => op_replace(base_elem, delta_elem)
    @model.XDefOverride::OverridePrepend => op_prepend(base_elem, delta_elem)
    @model.XDefOverride::OverrideAppend => op_append(base_elem, delta_elem)
    @model.XDefOverride::OverrideMerge =>
      op_merge(base_elem, delta_elem, bounded=false)
    @model.XDefOverride::OverrideMergeSuper =>
      op_merge_super(base_elem, delta_elem)
    @model.XDefOverride::OverrideMergeReplace =>
      op_merge_replace(base_elem, delta_elem)
    @model.XDefOverride::OverrideBoundedMerge =>
      op_merge(base_elem, delta_elem, bounded=true)
  }
  result.attrs.set(OVERRIDE_ATTR, merged.to_text())
  @xml.Elem(result)
}

///|
/// x:final="true" 判别（上游 keys.FINAL attrBoolean）。
fn final_attr_true(elem : @xml.XElem) -> Bool {
  match elem.x_attr(local_name="final") {
    Some("true") => true
    _ => false
  }
}

///|
/// overrideRemove（上游 :160-175）：保留基点标签、清属性清体、x:abstract 置位
/// （上游覆盖后置 ABSTRACT=true 面；uniqueAttr 保留 = ChildNodeMap 内部面，
/// README 降级表行）。
fn op_remove(base : @xml.XElem) -> @xml.XElem {
  let attrs : Map[String, String] = Map([])
  attrs.set(ABSTRACT_ATTR, "true")
  { tag: base.tag, attrs, children: [], }
}

///|
/// replaceAttrs + replaceBody（REPLACE）：属性清空后并入 delta 属性、体整体取
/// delta 体；标签名不同则采纳 delta 标签（上游 mergeAttrs tagName 面在
/// replaceAttrs→mergeAttrs 路径同样生效）。
fn op_replace(_base : @xml.XElem, delta : @xml.XElem) -> @xml.XElem {
  let attrs = Map([])
  for k, v in delta.attrs {
    attrs.set(k, v)
  }
  { tag: delta.tag, attrs, children: copy_children(delta.children), }
}

///|
/// overridePrepend：属性并入 + delta 子节点置于 base 子节点之前。
fn op_prepend(base : @xml.XElem, delta : @xml.XElem) -> @xml.XElem {
  let attrs = merge_attr_maps(base.attrs, delta.attrs)
  let children = copy_children(delta.children)
  for c in base.children {
    children.push(c)
  }
  { tag: delta.tag, attrs, children, }
}

///|
/// overrideAppend：属性并入 + delta 子节点追加于 base 子节点之后。
fn op_append(base : @xml.XElem, delta : @xml.XElem) -> @xml.XElem {
  let attrs = merge_attr_maps(base.attrs, delta.attrs)
  let children = copy_children(base.children)
  for c in delta.children {
    children.push(c)
  }
  { tag: delta.tag, attrs, children, }
}

///|
/// overrideMergeReplace：属性并入 + 体整体取 delta 体（含清空形）。
fn op_merge_replace(base : @xml.XElem, delta : @xml.XElem) -> @xml.XElem {
  let attrs = merge_attr_maps(base.attrs, delta.attrs)
  { tag: delta.tag, attrs, children: copy_children(delta.children), }
}

///|
/// overrideMergeSuper：属性并入 + super 槽位体投影（上游 replaceSuper 的
/// MoonBit 声明面投影 = delta 体并入合并语义；super 子槽位细粒度语义见
/// README 降级表行）。
fn op_merge_super(
  base : @xml.XElem,
  delta : @xml.XElem,
) -> @xml.XElem raise @parse.XDefError {
  op_merge(base, delta, bounded=false)
}

///|
/// overrideMerge / boundedMerge 变体（上游 :213-235）：delta 无子元素时文本内容
/// 直接覆盖基点体（bounded 且无内容 → 清体）；delta 有子元素而基点无 → 子节点
/// 整体承接；双方有子元素 → mergeChildren 逐标签递归。
fn op_merge(
  base : @xml.XElem,
  delta : @xml.XElem,
  bounded~ : Bool,
) -> @xml.XElem raise @parse.XDefError {
  let attrs = merge_attr_maps(base.attrs, delta.attrs)
  let delta_children = child_elems(delta)
  let base_children = child_elems(base)
  let children : Array[@xml.XNode] = if delta_children.length() == 0 {
    let text = delta_text(delta)
    if text != "" {
      [@xml.Text(text)]
    } else if bounded {
      []
    } else {
      copy_children(base.children)
    }
  } else if base_children.length() == 0 {
    copy_children(delta.children)
  } else {
    merge_children(base, delta)
  }
  { tag: delta.tag, attrs, children, }
}

///|
/// mergeChildren（按标签配对递归；同标签 → merge；delta 独有子节点追加于后；
/// 子层级无 defNode 信息 → 默认 MERGE = 上游 defNode==null 实态）。
fn merge_children(
  base : @xml.XElem,
  delta : @xml.XElem,
) -> Array[@xml.XNode] raise @parse.XDefError {
  let out : Array[@xml.XNode] = []
  let delta_elems = child_elems(delta)
  let consumed : Array[Bool] = []
  for _i in 0..<delta_elems.length() {
    consumed.push(false)
  }
  for c in base.children {
    let be : @xml.XElem? = match c {
      @xml.Elem(be) => Some(be)
      @xml.Text(_) => None
    }
    match be {
      Some(be) => {
        let mut matched = false
        for i in 0..<delta_elems.length() {
          if !consumed[i] {
            let de : @xml.XElem? = match delta_elems[i] {
              @xml.Elem(de) => Some(de)
              @xml.Text(_) => None
            }
            match de {
              Some(de) =>
                if de.tag == be.tag {
                  let merged = merge(
                    @xml.Elem(be),
                    @xml.Elem(de),
                    def_has_child=true,
                  )
                  out.push(merged)
                  consumed[i] = true
                  matched = true
                  break
                }
              None => ()
            }
          }
        }
        if !matched {
          out.push(c)
        }
      }
      None => out.push(c)
    }
  }
  for i in 0..<delta_elems.length() {
    if !consumed[i] {
      out.push(delta_elems[i])
    }
  }
  out
}

///|
fn merge_attr_maps(
  base : Map[String, String],
  delta : Map[String, String],
) -> Map[String, String] {
  let attrs = Map([])
  for k, v in base {
    attrs.set(k, v)
  }
  for k, v in delta {
    attrs.set(k, v)
  }
  attrs
}

///|
fn copy_children(children : Array[@xml.XNode]) -> Array[@xml.XNode] {
  let out : Array[@xml.XNode] = []
  for c in children {
    out.push(c)
  }
  out
}

///|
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
fn delta_text(elem : @xml.XElem) -> String {
  let sb = StringBuilder()
  for c in elem.children {
    match c {
      @xml.Text(t) => sb.write_string(t)
      @xml.Elem(_) => ()
    }
  }
  sb.to_string()
}
