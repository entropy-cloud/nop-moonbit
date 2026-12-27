/// INV-P1 XPath 子集 AST + 求值（XNode 树）。上游对齐面（只读探针，
/// worktree `nop-entropy-master` HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，
/// ISS-0045 钉）：`xlang/xpath/selector/`（RootSelector / ChildEvaluatorSelector /
/// AnyChildSelector / CurrentNodeSelector / ParentSelector / CascadeSelector /
/// ChildIndexSelector / CompositeNodeSelector / MultiXPathSelector）+
/// `xlang/xpath/operator/`（AttrOperator / TextOperator / ValueOperator /
/// TagOperator / XPathOperatorRegistry）+ `xlang/xpath/evaluator/ExprEvaluator`。
/// 边界：本包只落钉定子集（Draft Review 约束③）；上游谓词面为任意 xlang
/// 表达式（更宽），`$name` 命名算子注册表/其余终端算子（html/innerXml/
/// outerXml/identity 等）= 显式不支持 → `POpUnknown`；全轴/函数库 = Deferred。

///|
/// XPath 子集错误面。
pub(all) suberror XPathError {
  PSyntax(String)
  PUnsupported(String)
  POpUnknown(String)
  PEval(String)
}

///|
/// 谓词子集（Draft Review 约束③）：`[i]` 下标 / `[@attr]` 存在 /
/// `[@attr='v']` 相等 / `[expr]` 委托 nop-xlang 编译表达式。
pub(all) enum Pred {
  PIndex(Int32)
  PAttrExists(String)
  PAttrEq(String, String)
  PExpr(@xlang.Expr)
}

///|
/// 步进模型：`/` 根、命名子步（`*` 通配）、`.` 当前、`..` 父、
/// `//` 级联（自身 + 全部后代递归）。
pub(all) enum Step {
  SRoot
  SCurrent
  SParent
  SCascade
  /// 根后首组件：当前节点标签检查（上游 CurrentTagSelector /
  /// CurrentEvaluatorSelector——`/root` = 根节点标签匹配，非子步）。
  STag(String, Array[Pred])
  SChild(String, Array[Pred])
}

///|
/// 终端算子（4 个钉定）：`@attr` / `text()` / `value()` / `tag()`。
pub(all) enum Op {
  OAttr(String)
  OText
  OValue
  OTag
}

///|
/// 路径 = 可选绝对前缀 `/` + 步序列；steps 为空 = 作用于当前节点
/// （上游 XPathSelector.of(null, operator) 形——纯终端算子分支）。
pub(all) struct XPathPath {
  absolute : Bool
  steps : Array[Step]
}

///|
/// 单分支选择器 = 路径 + 可选终端算子。
pub(all) struct Selector {
  path : XPathPath
  op : Op?
}

///|
/// 顶层选择器：单分支或 `|` 并集（上游 MultiXPathSelector 形——并集
/// 结果按分支序拼接）。
pub(all) enum XSelector {
  XOne(Selector)
  XUnion(Array[Selector])
}

///|
/// 相对空路径（纯算子分支用）。
pub fn empty_path() -> XPathPath {
  { absolute: false, steps: [], }
}

///|
/// 当前节点链：chain[0] = 根，chain[chain.length()-1] = 当前节点。
/// 父步进（SParent）经链弹出承载（XNode 无父指针——nop-serialization
/// xml 包树形约定），RootSelector 经 chain[0] 承载。

///|
/// 步序列求值：返回全部命中节点的链（上游 selectFromRoot 语义——绝对
/// 路径从 chain[0] 起算，相对路径从当前节点起算）。
pub fn select_chains(
  chain : Array[@xml.XNode],
  path : XPathPath,
  env : @xlang.Env,
) -> Array[Array[@xml.XNode]] raise XPathError {
  let mut bases : Array[Array[@xml.XNode]] = []
  if path.absolute {
    if chain.length() == 0 {
      raise XPathError::PEval("absolute path evaluated on empty chain")
    }
    bases.push([chain[0]])
  } else {
    bases.push(chain)
  }
  for step in path.steps {
    bases = step_apply(bases, step, env)
  }
  bases
}

///|
/// 单步应用（上游 selector 族逐类对齐）。
fn step_apply(
  bases : Array[Array[@xml.XNode]],
  step : Step,
  env : @xlang.Env,
) -> Array[Array[@xml.XNode]] raise XPathError {
  let out : Array[Array[@xml.XNode]] = []
  for base in bases {
    match step {
      SRoot =>
        // RootSelector：collect(context.root())
        if base.length() > 0 {
          out.push([base[0]])
        }
      SCurrent => out.push(base)
      SParent => {
        // ParentSelector：根上 `..` 显式拒（上游
        // ERR_XPATH_ROOT_NOT_ALLOW_PARENT_SELECTOR fail-loud）。
        if base.length() <= 1 {
          raise XPathError::PEval("parent selector at root node")
        }
        let parent : Array[@xml.XNode] = []
        let n = base.length() - 1
        for i in 0..<n {
          if i < n {
            parent.push(base[i])
          }
        }
        out.push(parent)
      }
      SCascade =>
        // CascadeSelector：自身 + 全部后代（递归 self+descendants）。
        cascade_from(base, out)
      STag(name, preds) => {
        // 标签检查作用于当前节点自身（含谓词过滤）。
        let cur = base[base.length() - 1]
        let ok = match cur {
          @xml.Elem(e) => name == "*" || e.tag == name
          @xml.Text(_) => false
        }
        if ok {
          let picked = apply_preds([cur], preds, env)
          if picked.length() > 0 {
            out.push(base)
          }
        }
      }
      SChild(name, preds) => {
        let cur = base[base.length() - 1]
        let mut candidates : Array[@xml.XNode] = []
        for child in cur.child_elems() {
          let ok = match child {
            @xml.Elem(e) => name == "*" || e.tag == name
            @xml.Text(_) => false
          }
          if ok {
            candidates.push(child)
          }
        }
        candidates = apply_preds(candidates, preds, env)
        for c in candidates {
          let next : Array[@xml.XNode] = Array::from_iter(base.iter())
          next.push(c)
          out.push(next)
        }
      }
    }
  }
  out
}

///|
/// 级联：自身 + 先序遍历全部元素后代。
fn cascade_from(
  base : Array[@xml.XNode],
  out : Array[Array[@xml.XNode]],
) -> Unit {
  let next : Array[@xml.XNode] = Array::from_iter(base.iter())
  out.push(next)
  let cur = base[base.length() - 1]
  for child in cur.child_elems() {
    let deeper : Array[@xml.XNode] = Array::from_iter(base.iter())
    deeper.push(child)
    cascade_from(deeper, out)
  }
}

///|
/// 谓词应用：按下标/存在/相等/表达式顺序过滤（PIndex 作用于当前候选
/// 列表，0 起下标——CollectionHelper.getByIndex 语义钉定）。
fn apply_preds(
  candidates : Array[@xml.XNode],
  preds : Array[Pred],
  env : @xlang.Env,
) -> Array[@xml.XNode] raise XPathError {
  let mut list = candidates
  for pred in preds {
    match pred {
      PIndex(i) => {
        let picked : Array[@xml.XNode] = []
        if i >= 0 && i < list.length() {
          picked.push(list[i])
        }
        list = picked
      }
      PAttrExists(name) => {
        let kept : Array[@xml.XNode] = []
        for c in list {
          let hit = match attr_of(c, name) {
            Some(_) => true
            None => false
          }
          if hit {
            kept.push(c)
          }
        }
        list = kept
      }
      PAttrEq(name, want) => {
        let kept : Array[@xml.XNode] = []
        for c in list {
          match attr_of(c, name) {
            Some(v) => if v == want { kept.push(c) }
            None => ()
          }
        }
        list = kept
      }
      PExpr(e) => {
        let kept : Array[@xml.XNode] = []
        for c in list {
          // 节点绑定环境：node/tag/text（上游 XtExprParser VAR_NODE /
          // XPATH_VAR_THIS_NODE 族同形——节点绑定求值）。
          let vars : Map[String, @value.Value] = Map::from_array([])
          for k, v in env.vars {
            vars[k] = v
          }
          vars["node"] = @xml.xnode_to_value(c)
          match tag_of(c) {
            Some(t) => vars["tag"] = @value.VStr(t)
            None => ()
          }
          vars["text"] = @value.VStr(c.text_content())
          let bound : @xlang.Env = { vars, }
          let v = @xlang.eval(e, bound) catch {
            err =>
              raise XPathError::PEval("predicate expr: " + eval_err_text(err))
          }
          if truthy(v) {
            kept.push(c)
          }
        }
        list = kept
      }
    }
  }
  list
}

///|
/// 终端算子 + 节点取值求值。op 缺省 = 命中节点本身取值（单命中 → 节点
/// 值；多命中 → VList 按命中序；零命中 → VNull）。
pub fn select_value(
  chain : Array[@xml.XNode],
  sel : Selector,
  env : @xlang.Env,
) -> @value.Value raise XPathError {
  let chains = select_chains(chain, sel.path, env)
  let first : @xml.XNode? = match chains {
    [] => None
    _ => Some(chains[0][chains[0].length() - 1])
  }
  match sel.op {
    Some(OAttr(name)) =>
      match first {
        Some(n) =>
          match attr_of(n, name) {
            Some(v) => @value.VStr(v)
            None => @value.VNull
          }
        None => @value.VNull
      }
    Some(OText) =>
      match first {
        Some(n) => @value.VStr(n.text_content())
        None => @value.VNull
      }
    Some(OTag) =>
      match first {
        Some(n) =>
          match tag_of(n) {
            Some(t) => @value.VStr(t)
            None => @value.VNull
          }
        None => @value.VNull
      }
    Some(OValue) =>
      match first {
        Some(n) => @xml.xnode_to_value(n)
        None => @value.VNull
      }
    None => {
      if chains.length() == 0 {
        return @value.VNull
      }
      if chains.length() == 1 {
        let n = chains[0][chains[0].length() - 1]
        return @xml.xnode_to_value(n)
      }
      let items : Array[@value.Value] = []
      for c in chains {
        items.push(@xml.xnode_to_value(c[c.length() - 1]))
      }
      @value.VList(items)
    }
  }
}

///|
/// 顶层选择（含 `|` 并集——分支结果平铺拼接，上游 MultiXPathSelector
/// selectAll 收集序）。
pub fn select(
  chain : Array[@xml.XNode],
  xs : XSelector,
  env : @xlang.Env,
) -> @value.Value raise XPathError {
  match xs {
    XOne(sel) => select_value(chain, sel, env)
    XUnion(branches) => {
      let items : Array[@value.Value] = []
      for b in branches {
        match select_value(chain, b, env) {
          @value.VList(vs) =>
            for v in vs {
              items.push(v)
            }
          @value.VNull => ()
          v => items.push(v)
        }
      }
      @value.VList(items)
    }
  }
}

///|
/// XT 模式匹配面（xt 包消费）：路径全部步为命名子步（`*` 通配）时，
/// 与当前节点祖先标签链做绝对前缀 / 相对后缀匹配；含非 SChild 步
/// （`..`/`//`/谓词等）= 不作模式使用 → false。
pub fn matches_tag_chain(path : XPathPath, tags : Array[String]) -> Bool {
  let names : Array[String] = []
  for step in path.steps {
    match step {
      STag(name, preds) =>
        if preds.length() > 0 {
          return false
        } else {
          names.push(name)
        }
      SChild(name, preds) =>
        if preds.length() > 0 {
          return false
        } else {
          names.push(name)
        }
      _ => return false
    }
  }
  if names.length() == 0 {
    return false
  }
  if path.absolute {
    if tags.length() < names.length() {
      return false
    }
    for i, n in names {
      if n != "*" && tags[i] != n {
        return false
      }
    }
    return true
  }
  if tags.length() < names.length() {
    return false
  }
  let off = tags.length() - names.length()
  for i, n in names {
    if n != "*" && tags[off + i] != n {
      return false
    }
  }
  true
}

///|
/// truthiness（nop-xpl exec 同族语义：VNull / 空串 / 空列表 / 0 /
/// false 为假，VMap 恒真）。
fn truthy(v : @value.Value) -> Bool {
  match v {
    @value.VNull => false
    @value.VStr(s) => s.length() > 0
    @value.VList(items) => items.length() > 0
    @value.VInt(n) => n != 0L
    @value.VDec(d) => d.unscaled != 0L
    @value.VBool(b) => b
    @value.VMap(_) => true
  }
}

///|
/// EvalError 文本化（EvalError 无 Show impl——四后端面）。
fn eval_err_text(e : @xlang.EvalError) -> String {
  match e {
    @xlang.EUndefinedVar(m) => "undefined var: " + m
    @xlang.EUnpopulatedAccess(m) => "unpopulated: " + m
    @xlang.EBadCallTarget(m) => "bad call target: " + m
    @xlang.EBadOperand(m) => "bad operand: " + m
    @xlang.EDivZero(m) => "div zero: " + m
  }
}

///|
fn attr_of(node : @xml.XNode, name : String) -> String? {
  match node {
    @xml.Elem(e) => e.attrs.get(name)
    @xml.Text(_) => None
  }
}

///|
fn tag_of(node : @xml.XNode) -> String? {
  match node {
    @xml.Elem(e) => Some(e.tag)
    @xml.Text(_) => None
  }
}
