/// xt 包测试：变换矩阵——8 个落地指令逐个 + 规则表命中/非命中
/// passthrough + 递归重写 + 模式匹配（经 path 包）+ 深拷贝隔离。
/// 树样例：
/// <root><src><a/><b/></src><item k="1">v1</item><item k="2">v2</item><other><deep/></other></root>

///|
fn sample() -> @xml.XNode raise {
  @xml.xnode_from_text(
    text="<root><src><a/><b/></src><item k=\"1\">v1</item><item k=\"2\">v2</item><other><deep/></other></root>",
  )
}

///|
fn env_of(pairs : Array[(String, @value.Value)]) -> @xlang.Env {
  @xlang.Env::from_array(pairs)
}

///|
fn entry_of(pattern : String, rules : Array[@xt.Rule]) -> @xt.RuleEntry raise {
  { pattern: @path.parse_path(pattern), rules, }
}

///|
/// 便捷重写：当前链 = 单根节点链。
fn run(
  t : @xt.XTransform,
  env : @xlang.Env,
) -> (@xml.XNode, @value.Value?) raise {
  @xt.rewrite(t, sample(), env)
}

///|
fn first_child_tags(elem : @xml.XElem) -> Array[String] {
  let tags : Array[String] = []
  for c in elem.children {
    match c {
      @xml.Elem(ce) => tags.push(ce.tag)
      @xml.Text(_) => tags.push("#text")
    }
  }
  tags
}

///|
fn find_elem(node : @xml.XNode, tag : String) -> @xml.XNode? {
  match node {
    @xml.Text(_) => None
    @xml.Elem(e) => {
      if e.tag == tag {
        return Some(node)
      }
      for c in e.children {
        match find_elem(c, tag) {
          Some(found) => return Some(found)
          None => ()
        }
      }
      None
    }
  }
}

///|
test "xt :: empty table = full passthrough" {
  let t : @xt.XTransform = { entries: [], }
  let (out, v) = run(t, env_of([]))
  assert_eq(out, sample())
  assert_eq(v, None)
}

///|
test "xt :: non-match passthrough keeps siblings recursive-rewritten" {
  // 命中 deep 的规则只在 other/deep 生效；root/item 等原样透传。
  let copy_a : @xt.Rule = @xt.RCopyNode(@path.parse_path("/root/src/a"))
  let t : @xt.XTransform = {
    entries: [entry_of("/root/other/deep", [copy_a])],
  }
  let (out, _) = run(t, env_of([]))
  let deep = find_elem(out, "deep")
  match deep {
    Some(@xml.Elem(de)) => assert_eq(first_child_tags(de), ["a"])
    _ => abort("deep missing")
  }
  let item = find_elem(out, "item")
  match item {
    Some(@xml.Elem(e)) =>
      // 未命中 item 保持原 children（文本节点 passthrough）
      assert_eq(e.children.length(), 1)
    _ => abort("item missing")
  }
}

///|
test "xt :: CopyBody appends cloned children" {
  // item 命中：CopyBody("../src") → item 获得 src 的两个子节点副本。
  let rule : @xt.Rule = @xt.RCopyBody(@path.parse_path("../src"))
  let t : @xt.XTransform = { entries: [entry_of("/root/item", [rule])], }
  let (out, _) = run(t, env_of([]))
  match find_elem(out, "item") {
    Some(@xml.Elem(e)) => assert_eq(first_child_tags(e), ["a", "b"])
    _ => abort("item missing")
  }
}

///|
test "xt :: CopyNode appends deep copy" {
  let rule : @xt.Rule = @xt.RCopyNode(@path.parse_path("../src/a"))
  let t : @xt.XTransform = { entries: [entry_of("/root/item", [rule])], }
  let (out, _) = run(t, env_of([]))
  match find_elem(out, "item") {
    Some(@xml.Elem(e)) => assert_eq(first_child_tags(e), ["a"])
    _ => abort("item missing")
  }
}

///|
test "xt :: clone_node is deep-independent" {
  let node = @xml.xnode_from_text(text="<x p=\"1\"><y/></x>")
  let copy = @xt.clone_node(node)
  assert_eq(copy, node)
  // 改动副本不影响原树（结构面独立——children 数组独立）
  match copy {
    @xml.Elem(e) => e.children.clear()
    @xml.Text(_) => ()
  }
  match node {
    @xml.Elem(e) => assert_eq(e.children.length(), 1)
    @xml.Text(_) => abort("not elem")
  }
}

///|
test "xt :: Each selects and applies body per node" {
  // root 命中：Each("/root/src/*") 体 = CopyNode(".") → root 追加 a、b。
  let body : @xt.Rule = @xt.RCopyNode(@path.parse_path("."))
  let rule : @xt.Rule = @xt.REach(@path.parse_path("/root/src/*"), Some(body))
  let t : @xt.XTransform = { entries: [entry_of("/root", [rule])], }
  let (out, _) = run(t, env_of([]))
  match out {
    @xml.Elem(e) => assert_eq(first_child_tags(e), ["a", "b"])
    @xml.Text(_) => abort("not elem")
  }
}

///|
test "xt :: If with truthy and falsy condition" {
  // flag=true → CopyNode 执行；flag=false → 无追加。
  let rule : @xt.Rule = @xt.RIf(
    @xlang.EVar("flag"),
    @xt.RCopyNode(@path.parse_path("../src/a")),
  )
  let t : @xt.XTransform = { entries: [entry_of("/root/item", [rule])], }
  let (out1, _) = run(t, env_of([("flag", @value.VBool(true))]))
  match find_elem(out1, "item") {
    Some(@xml.Elem(e)) => assert_eq(first_child_tags(e), ["a"])
    _ => abort("item missing")
  }
  let (out2, _) = run(t, env_of([("flag", @value.VBool(false))]))
  match find_elem(out2, "item") {
    // 命中节点 children = 规则产出（语义钉定）——条件假 = 无产出
    Some(@xml.Elem(e)) => assert_eq(e.children.length(), 0)
    _ => abort("item missing")
  }
}

///|
test "xt :: Choose when/otherwise" {
  // mode=1 → 第一个 when；mode=2 → 第二个 when；其余 → otherwise。
  let t : @xt.XTransform = {
    entries: [
      {
        pattern: @path.parse_path("/root/item"),
        rules: [
          @xt.RChoose(
            [
              {
                cond: @xlang.EBin("==", @xlang.EVar("mode"), @xlang.ENum("1")),
                rule: Some(@xt.RCopyNode(@path.parse_path("../src/a"))),
              },
              {
                cond: @xlang.EBin("==", @xlang.EVar("mode"), @xlang.ENum("2")),
                rule: Some(@xt.RCopyNode(@path.parse_path("../src/b"))),
              },
            ],
            Some(@xt.RCopyNode(@path.parse_path("../src/a"))),
          ),
        ],
      },
    ],
  }
  let (o1, _) = run(t, env_of([("mode", @value.VInt(1L))]))
  match find_elem(o1, "item") {
    Some(@xml.Elem(e)) => assert_eq(first_child_tags(e), ["a"])
    _ => abort("item missing")
  }
  let (o2, _) = run(t, env_of([("mode", @value.VInt(2L))]))
  match find_elem(o2, "item") {
    Some(@xml.Elem(e)) => assert_eq(first_child_tags(e), ["b"])
    _ => abort("item missing")
  }
  let (o3, _) = run(t, env_of([("mode", @value.VInt(9L))]))
  match find_elem(o3, "item") {
    Some(@xml.Elem(e)) => assert_eq(first_child_tags(e), ["a"])
    _ => abort("item missing")
  }
}

///|
test "xt :: Value sets output value" {
  let t : @xt.XTransform = {
    entries: [
      {
        pattern: @path.parse_path("/root"),
        rules: [
          @xt.RValue(@xlang.EBin("+", @xlang.EVar("x"), @xlang.ENum("1"))),
        ],
      },
    ],
  }
  let (_, v) = run(t, env_of([("x", @value.VInt(41L))]))
  assert_eq(v, Some(@value.VInt(42L)))
}

///|
test "xt :: ValueOutput sets output value (last write wins)" {
  let t : @xt.XTransform = {
    entries: [
      {
        pattern: @path.parse_path("/root"),
        rules: [
          @xt.RValue(@xlang.EStr("first")),
          @xt.RValueOutput(@xlang.EStr("second")),
        ],
      },
    ],
  }
  let (_, v) = run(t, env_of([]))
  assert_eq(v, Some(@value.VStr("second")))
}

///|
test "xt :: Script evaluates without touching output" {
  let t : @xt.XTransform = {
    entries: [
      {
        pattern: @path.parse_path("/root/item"),
        rules: [@xt.RScript(None, @xlang.EStr("side-effect"))],
      },
    ],
  }
  let (_, v) = run(t, env_of([]))
  assert_eq(v, None)
}

///|
test "xt :: first-match-wins rule table" {
  // 两条 item 模式：前者命中生效，后者不触达。
  let t : @xt.XTransform = {
    entries: [
      entry_of("/root/item", [@xt.RCopyNode(@path.parse_path("../src/a"))]),
      entry_of("/root/item", [@xt.RCopyNode(@path.parse_path("../src/b"))]),
    ],
  }
  let (out, _) = run(t, env_of([]))
  match find_elem(out, "item") {
    Some(@xml.Elem(e)) => assert_eq(first_child_tags(e), ["a"])
    _ => abort("item missing")
  }
}

///|
test "xt :: relative pattern matches suffix chain" {
  // 相对模式 deep 只按标签链后缀命中。
  let rule : @xt.Rule = @xt.RCopyNode(@path.parse_path("/root/src/b"))
  let t : @xt.XTransform = { entries: [entry_of("deep", [rule])], }
  let (out, _) = run(t, env_of([]))
  match find_elem(out, "deep") {
    Some(@xml.Elem(e)) => assert_eq(first_child_tags(e), ["b"])
    _ => abort("deep missing")
  }
}

///|
test "xt :: eval error is XEval" {
  let t : @xt.XTransform = {
    entries: [
      {
        pattern: @path.parse_path("/root"),
        rules: [@xt.RValue(@xlang.EVar("nope"))],
      },
    ],
  }
  try {
    let _ = run(t, env_of([]))
    abort("expected XEval")
  } catch {
    @xt.XEval(_) => ()
    _ => abort("wrong error")
  }
}

///|
test "xt :: select error is XSelect" {
  // CopyNode 路径在根上 `..` → path PEval 归一 XSelect
  let t : @xt.XTransform = {
    entries: [
      {
        pattern: @path.parse_path("/root"),
        rules: [@xt.RCopyNode(@path.parse_path(".."))],
      },
    ],
  }
  try {
    let _ = run(t, env_of([]))
    abort("expected XSelect")
  } catch {
    @xt.XSelect(_) => ()
    _ => abort("wrong error")
  }
}

///|
test "xt :: Output box get/set" {
  let o = @xt.Output::new()
  assert_eq(o.get(), None)
  o.set(@value.VInt(1L))
  o.set(@value.VInt(2L))
  assert_eq(o.get(), Some(@value.VInt(2L)))
}
