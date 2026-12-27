/// path 包测试：选择器矩阵（每个钉定步进/谓词/终端算子/并集）+
/// 边界负例（不支持轴 / 未知算子 / 根上父步显式错误）。
/// 树样例：<root a="1"><b x="1">t1<c/></b><b x="2">t2</b><d/></root>

///|
fn sample_tree() -> @xml.XNode raise {
  @xml.xnode_from_text(
    text="<root a=\"1\"><b x=\"1\">t1<c/></b><b x=\"2\">t2</b><d/></root>",
  )
}

///|
fn empty_env() -> @xlang.Env {
  @xlang.Env::from_array([])
}

///|
/// 便捷求值：选择器文本，当前链 = 单根节点链。
fn q(text : String) -> @value.Value raise {
  @path.select([sample_tree()], @path.parse_selector(text), empty_env())
}

///|
fn count_elems(v : @value.Value) -> Int32 {
  match v {
    @value.VList(items) => items.length()
    @value.VNull => 0
    _ => 1
  }
}

///|
test "path :: root step /root" {
  // 绝对路径从 chain[0] 起算（RootSelector 语义）
  assert_eq(count_elems(q("/root")), 1)
}

///|
test "path :: named child chain /root/b" {
  assert_eq(count_elems(q("/root/b")), 2)
}

///|
test "path :: wildcard child /root/*" {
  assert_eq(count_elems(q("/root/*")), 3)
}

///|
test "path :: current step ." {
  assert_eq(count_elems(q("./b")), 2)
  assert_eq(
    @path.select_value(
      [sample_tree()],
      {
        path: { absolute: false, steps: [@path.SCurrent], },
        op: Some(@path.OTag),
      },
      empty_env(),
    ),
    @value.VStr("root"),
  )
}

///|
test "path :: parent step .." {
  // /root/b/.. = root（单命中）；根上 .. 显式拒
  let sel = @path.parse_selector("/root/b/..")
  let chains = @path.select_chains(
    [sample_tree()],
    match sel {
      @path.XOne(s) => s.path
      @path.XUnion(_) => abort("unreachable")
    },
    empty_env(),
  )
  assert_eq(chains.length(), 2)
  assert_eq(chains[0].length(), 1)
  // 根上 `..` 显式拒（上游 ERR_XPATH_ROOT_NOT_ALLOW_PARENT_SELECTOR）
  try {
    let _ = q("/..")
    abort("expected PEval")
  } catch {
    @path.XPathError::PEval(_) => ()
    _ => abort("wrong error")
  }
}

///|
test "path :: cascade //c selects descendants" {
  assert_eq(count_elems(q("/root//c")), 1)
  // 相对级联自当前节点起含自身：//b 自 root 命中两个 b
  assert_eq(count_elems(q("//b")), 2)
}

///|
test "path :: index predicate [i] zero-based" {
  let v = q("/root/b[1]@x")
  assert_eq(v, @value.VStr("2"))
}

///|
test "path :: attr existence predicate [@attr]" {
  assert_eq(count_elems(q("/root/b[@x]")), 2)
  assert_eq(count_elems(q("/root/b[@missing]")), 0)
}

///|
test "path :: attr equality predicate [@attr='v']" {
  assert_eq(count_elems(q("/root/b[@x='2']")), 1)
  assert_eq(q("/root/b[@x='2']@x"), @value.VStr("2"))
}

///|
test "path :: expr predicate delegated to nop-xlang" {
  // [expr]：表达式表示 = nop-xlang::Expr，节点绑定环境 node/tag/text
  let env = @xlang.Env::from_array([("n", @value.VInt(2L))])
  let sel = @path.parse_selector("/root/b")
  let _ = sel
  // 手工构造 PExpr：text == 't2'（文本字面量 + 比较）
  let pred = @path.PExpr(
    @xlang.EBin("==", @xlang.EVar("text"), @xlang.EStr("t2")),
  )
  let path : @path.XPathPath = {
    absolute: true,
    steps: [@path.STag("root", []), @path.SChild("b", [pred])],
  }
  let chains = @path.select_chains([sample_tree()], path, env)
  assert_eq(chains.length(), 1)
  // 变量谓词 n > 1 → 双命中
  let pred2 = @path.PExpr(@xlang.EBin(">", @xlang.EVar("n"), @xlang.ENum("1")))
  let path2 : @path.XPathPath = {
    absolute: true,
    steps: [@path.STag("root", []), @path.SChild("b", [pred2])],
  }
  assert_eq(@path.select_chains([sample_tree()], path2, env).length(), 2)
}

///|
test "path :: union operator | concatenates branches" {
  let v = q("/root/b | /root/d")
  assert_eq(count_elems(v), 3)
}

///|
test "path :: terminal operator text()" {
  assert_eq(q("/root/b[0]text()"), @value.VStr("t1"))
}

///|
test "path :: terminal operator tag()" {
  assert_eq(q("/root/b[0]tag()"), @value.VStr("b"))
}

///|
test "path :: terminal operator value()" {
  match q("/root/b[0]value()") {
    @value.VMap(_) => ()
    _ => abort("expected map value")
  }
}

///|
test "path :: terminal operator @attr standalone" {
  // 纯算子分支作用于当前节点（XPathSelector.of(null, op) 形）
  assert_eq(q("@a"), @value.VStr("1"))
}

///|
test "path :: no match yields VNull" {
  assert_eq(q("/root/missing"), @value.VNull)
}

///|
test "path :: parse_path + matches_tag_chain (xt pattern face)" {
  let p = @path.parse_path("/root/item")
  assert_eq(@path.matches_tag_chain(p, ["root", "item"]), true)
  assert_eq(@path.matches_tag_chain(p, ["root", "other"]), false)
  assert_eq(
    @path.matches_tag_chain(@path.parse_path("item"), ["root", "item"]),
    true,
  )
  // `*` 通配步
  assert_eq(
    @path.matches_tag_chain(@path.parse_path("/root/*"), ["root", "any"]),
    true,
  )
}

///|
test "path :: unsupported axis is explicit PUnsupported" {
  try {
    let _ = @path.parse_selector("/root/ancestor::b")
    abort("expected PUnsupported")
  } catch {
    @path.XPathError::PUnsupported(_) => ()
    _ => abort("wrong error")
  }
}

///|
test "path :: unknown terminal operator is explicit POpUnknown" {
  try {
    let _ = @path.parse_selector("/root/b$innerXml")
    abort("expected POpUnknown")
  } catch {
    @path.XPathError::POpUnknown(_) => ()
    _ => abort("wrong error")
  }
  try {
    let _ = @path.parse_selector("/root/html()")
    abort("expected POpUnknown")
  } catch {
    @path.XPathError::POpUnknown(_) => ()
    _ => abort("wrong error")
  }
}

///|
test "path :: parse errors are PSyntax" {
  try {
    let _ = @path.parse_selector("/root")
    let _ = @path.parse_selector("/")
    abort("expected PSyntax")
  } catch {
    @path.XPathError::PSyntax(_) => ()
    _ => abort("wrong error")
  }
  try {
    let _ = @path.parse_selector("/root/b[")
    abort("expected PSyntax")
  } catch {
    @path.XPathError::PSyntax(_) => ()
    _ => abort("wrong error")
  }
}

///|
test "path :: predicate expr eval error is PEval" {
  // 未定义变量 → xlang EUndefinedVar 归一 PEval
  let pred = @path.PExpr(@xlang.EVar("nope"))
  let path : @path.XPathPath = {
    absolute: true,
    steps: [@path.STag("root", []), @path.SChild("b", [pred])],
  }
  try {
    let _ = @path.select_chains([sample_tree()], path, empty_env())
    abort("expected PEval")
  } catch {
    @path.XPathError::PEval(_) => ()
    _ => abort("wrong error")
  }
}

///|
test "path :: operator-less branch returns node values" {
  // 单命中 → 节点值（xnode_to_value：b 含文本 + 子元素 → VMap/VStr 面）
  match q("/root/b[1]") {
    @value.VMap(_) => ()
    _ => abort("expected map")
  }
  // 多命中 → VList
  assert_eq(count_elems(q("/root/b")), 2)
}
