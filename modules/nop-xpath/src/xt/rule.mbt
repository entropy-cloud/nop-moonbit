/// INV-X1 XT 规则引擎（规则表 + XNode 树递归重写）。上游对齐面（只读
/// 探针，worktree `nop-entropy-master` HEAD
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）：
/// `xlang/xt/IXTransformRule`（规则契约）+ `xt/rules/` 14 文件 =
/// AbstractSelectorRule（抽象）+ 13 具体规则类。落地 8 指令（Draft
/// Review 约束②）：If/Choose(when·otherwise)/Each/Value/ValueOutput/
/// CopyNode/CopyBody/Script（Script 求值经 nop-xlang::eval 直通——
/// WI15 缺省 evaluator 复用先例）。Deferred 5：ApplyMapping/
/// ApplyTemplate/CustomTag/Gen/Composite（显式不落，README 逐项标注）。

///|
/// XT 错误面（求值/选择两分类）。
pub(all) suberror XtError {
  XEval(String)
  XSelect(String)
}

///|
/// 落地指令集（8 个）。
pub(all) enum Rule {
  /// IfRule：条件真 → 执行 then 规则。
  RIf(@xlang.Expr, Rule)
  /// ChooseRule：首个真 when 命中（rule 缺省 = 无操作），否则 otherwise。
  RChoose(Array[When], Rule?)
  /// EachRule：按路径选节点，逐节点应用体规则（子上下文）。
  REach(@path.XPathPath, Rule?)
  /// ValueRule：求值 → output.setValue。
  RValue(@xlang.Expr)
  /// ValueOutputRule：求值 → output.setValue（上游与 Value 同落
  /// output.setValue 面，保留独立构造对齐规则类名）。
  RValueOutput(@xlang.Expr)
  /// CopyNodeRule：选中节点深拷贝 → 追加到输出 children。
  RCopyNode(@path.XPathPath)
  /// CopyBodyRule：选中节点 children 逐个深拷贝 → 追加。
  RCopyBody(@path.XPathPath)
  /// ScriptRule：可选选点 + 脚本求值（值丢弃；上游 output 注入 XPL
  /// 联动面 = Deferred，本面只承载求值触发）。
  RScript(@path.XPathPath?, @xlang.Expr)
}

///|
/// Choose 的 when 子句（上游 ChooseRule.WhenClause 投影）。
pub(all) struct When {
  cond : @xlang.Expr
  rule : Rule?
}

///|
/// 规则表条目：模式（经 path 包解析/匹配）+ 命中后顺序执行的规则序列
/// （条目内序列承载条目级组合；CompositeRule = Deferred 不单列指令）。
pub(all) struct RuleEntry {
  pattern : @path.XPathPath
  rules : Array[Rule]
}

///|
/// 规则表：Array[(pattern, transform)]（上游 XtTransform 规则表投影，
/// 首个命中模式生效——first-match-wins）。
pub(all) struct XTransform {
  entries : Array[RuleEntry]
}

///|
/// 输出盒（上游 IXTransformContext.getOutput().setValue 面）。
/// 可变状态以单格 Array 承载（struct mut 字段工具链约束，WI5/WI7 先例）。
pub(all) struct Output {
  cell : Array[@value.Value]
}

///|
pub fn Output::new() -> Output {
  { cell: [], }
}

///|
pub fn Output::get(self : Output) -> @value.Value? {
  if self.cell.length() > 0 {
    Some(self.cell[0])
  } else {
    None
  }
}

///|
pub fn Output::set(self : Output, v : @value.Value) -> Unit {
  if self.cell.length() > 0 {
    self.cell[0] = v
  } else {
    self.cell.push(v)
  }
}

///|
/// 变换上下文：规则表 + 表达式环境 + 输出盒。
pub(all) struct XtContext {
  transform : XTransform
  env : @xlang.Env
  output : Output
}

///|
/// 重写入口：XNode 树递归重写，返回（重写后根, 输出盒值）。
/// 语义钉定：命中规则的节点 = 仅规则产生的 children（规则显式驱动
/// 递归——Each/CopyNode/CopyBody）；未命中节点 = 原样 passthrough 且
/// children 逐个递归重写；文本节点恒 passthrough。
pub fn rewrite(
  t : XTransform,
  node : @xml.XNode,
  env : @xlang.Env,
) -> (@xml.XNode, @value.Value?) raise XtError {
  let ctx : XtContext = { transform: t, env, output: Output::new(), }
  let root = rewrite_node(node, [], ctx)
  (root, ctx.output.get())
}

///|
fn rewrite_node(
  node : @xml.XNode,
  chain : Array[@xml.XNode],
  ctx : XtContext,
) -> @xml.XNode raise XtError {
  match node {
    @xml.Text(s) => @xml.Text(s)
    @xml.Elem(e) => {
      let tags : Array[String] = []
      for n in chain {
        match n {
          @xml.Elem(pe) => tags.push(pe.tag)
          @xml.Text(_) => ()
        }
      }
      tags.push(e.tag)
      let mut entry : RuleEntry? = None
      for cand in ctx.transform.entries {
        if @path.matches_tag_chain(cand.pattern, tags) {
          entry = Some(cand)
          break
        }
      }
      match entry {
        None => {
          // 非命中 passthrough：children 递归重写。
          let kids : Array[@xml.XNode] = []
          let next_chain : Array[@xml.XNode] = Array::from_iter(chain.iter())
          next_chain.push(node)
          for child in e.children {
            kids.push(rewrite_node(child, next_chain, ctx))
          }
          @xml.Elem({ tag: e.tag, attrs: e.attrs, children: kids, })
        }
        Some(found) => {
          // 命中：children = 规则产出（递归经规则显式驱动）。
          let out : Array[@xml.XNode] = []
          let own_chain : Array[@xml.XNode] = Array::from_iter(chain.iter())
          own_chain.push(node)
          for rule in found.rules {
            apply_rule(rule, chain, own_chain, ctx, out)
          }
          @xml.Elem({ tag: e.tag, attrs: e.attrs, children: out, })
        }
      }
    }
  }
}

///|
/// 单规则应用（上游 IXTransformRule.apply(parent, node, context) 形：
/// chain = 父链、own_chain = 含当前节点）。
fn apply_rule(
  rule : Rule,
  chain : Array[@xml.XNode],
  own_chain : Array[@xml.XNode],
  ctx : XtContext,
  out : Array[@xml.XNode],
) -> Unit raise XtError {
  match rule {
    RIf(cond, then_rule) =>
      // IfRule：条件真 → thenRule.apply
      if truthy(eval_env(cond, own_chain, ctx)) {
        apply_rule(then_rule, chain, own_chain, ctx, out)
      }
    RChoose(whens, otherwise) => {
      // ChooseRule：首个真 when 命中即返回，否则 otherwise。
      let mut done = false
      for w in whens {
        if !done && truthy(eval_env(w.cond, own_chain, ctx)) {
          match w.rule {
            Some(r) => apply_rule(r, chain, own_chain, ctx, out)
            None => ()
          }
          done = true
        }
      }
      if !done {
        match otherwise {
          Some(r) => apply_rule(r, chain, own_chain, ctx, out)
          None => ()
        }
      }
    }
    REach(p, body) => {
      // EachRule：selectNodes → 逐节点 childContext 应用体规则。
      let selected = @path.select_chains(own_chain, p, ctx.env) catch {
        e => raise XtError::XSelect(path_err_text(e))
      }
      for sel in selected {
        match body {
          Some(r) => apply_rule(r, own_chain, sel, ctx, out)
          None => ()
        }
      }
    }
    RValue(e) =>
      // ValueRule：output.setValue(valueExpr.invoke(scope))
      ctx.output.set(eval_env(e, own_chain, ctx))
    RValueOutput(e) => ctx.output.set(eval_env(e, own_chain, ctx))
    RCopyNode(p) =>
      // CopyNodeRule：选中节点深拷贝 → output.addChild
      match select_first(own_chain, p, ctx) {
        Some(n) => out.push(clone_node(n))
        None => ()
      }
    RCopyBody(p) =>
      // CopyBodyRule：选中节点 children 逐个深拷贝 → output.addChild
      match select_first(own_chain, p, ctx) {
        Some(n) =>
          match n {
            @xml.Elem(e) =>
              for child in e.children {
                out.push(clone_node(child))
              }
            @xml.Text(_) => out.push(clone_node(n))
          }
        None => ()
      }
    RScript(p, script) => {
      // ScriptRule：可选选点（缺省无操作）+ 脚本求值（值丢弃）。
      match p {
        Some(sel) => {
          let _ = select_first(own_chain, sel, ctx)
        }
        None => ()
      }
      let _ = eval_env(script, own_chain, ctx)
    }
  }
}

///|
fn select_first(
  own_chain : Array[@xml.XNode],
  p : @path.XPathPath,
  ctx : XtContext,
) -> @xml.XNode? raise XtError {
  let selected = @path.select_chains(own_chain, p, ctx.env) catch {
    e => raise XtError::XSelect(path_err_text(e))
  }
  if selected.length() == 0 {
    None
  } else {
    let c = selected[0]
    Some(c[c.length() - 1])
  }
}

///|
/// 节点绑定求值：环境扩展 node/tag/text（上游 evalScope VAR_NODE /
/// XPATH_VAR_THIS_NODE 族同形）→ nop-xlang::eval（缺省 evaluator
/// 复用，WI15 先例）；EvalError 归一 XEval。
fn eval_env(
  e : @xlang.Expr,
  own_chain : Array[@xml.XNode],
  ctx : XtContext,
) -> @value.Value raise XtError {
  let vars : Map[String, @value.Value] = Map::from_array([])
  for k, v in ctx.env.vars {
    vars[k] = v
  }
  if own_chain.length() > 0 {
    let node = own_chain[own_chain.length() - 1]
    vars["node"] = @xml.xnode_to_value(node)
    match node {
      @xml.Elem(elem) => vars["tag"] = @value.VStr(elem.tag)
      @xml.Text(_) => ()
    }
    vars["text"] = @value.VStr(node.text_content())
  }
  let bound : @xlang.Env = { vars, }
  let v = @xlang.eval(e, bound) catch {
    err => raise XtError::XEval("rule expr: " + eval_err_text(err))
  }
  v
}

///|
/// XNode 深拷贝（上游 XNode.cloneInstance 投影；nop-serialization xml
/// 包无 clone 面——本包承载）。
pub fn clone_node(node : @xml.XNode) -> @xml.XNode {
  match node {
    @xml.Text(s) => @xml.Text(s)
    @xml.Elem(e) => {
      let attrs : Map[String, String] = Map::from_array([])
      for k, v in e.attrs {
        attrs[k] = v
      }
      let kids : Array[@xml.XNode] = []
      for child in e.children {
        kids.push(clone_node(child))
      }
      @xml.Elem({ tag: e.tag, attrs, children: kids, })
    }
  }
}

///|
/// truthiness（nop-xpl exec / path 包同族语义）。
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
/// EvalError 文本化（path 包同款——EvalError 无 Show impl）。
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
fn path_err_text(e : @path.XPathError) -> String {
  match e {
    @path.PSyntax(m) => "syntax: \{m}"
    @path.PUnsupported(m) => "unsupported: \{m}"
    @path.POpUnknown(m) => "operator: \{m}"
    @path.PEval(m) => "eval: \{m}"
  }
}
