/// INV-E1 求值/渲染引擎（AST 遍历 + 注入 `ExprEvaluator` 契约缺省
/// `nop-xlang::eval`——不另造迷你求值器，Draft Review 约束④；c: 族任务
/// 执行 + 循环变量作用域 + 命名 slot 机制 + 输出面文本写出，对齐上游
/// xpl/output/ 面与 IXplTagSlot 槽位面。探针 worktree HEAD
/// `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉）。

///|
/// 表达式求值注入契约：`expr` = nop-xlang `Expr`（parse 包产），`env` =
/// 作用域变量表（扁平化）。缺省实现 `XlangEvaluator` = `nop-xlang::eval`。
pub(open) trait ExprEvaluator {
  fn eval_expr(self : Self, expr~ : @xlang.Expr, env~ : @xlang.Env) -> @value.Value raise @parse.XplError
}

///|
/// 缺省 evaluator：直通 `nop-xlang::eval`（EvalError → PEval 归一）。
#derive(Default)
pub(all) struct XlangEvaluator {}

///|
pub fn XlangEvaluator::new() -> XlangEvaluator {
  Default::default()
}

///|
pub impl ExprEvaluator for XlangEvaluator with fn eval_expr(self, expr~, env~) -> @value.Value raise @parse.XplError {
  let _ = self
  @xlang.eval(expr, env) catch {
    e =>
      raise @parse.PEval(
        "expression evaluation failed: " + (e : Error).to_string(),
      )
  }
}

///|
/// 作用域（父链；c:for 循环变量 / c:var / slot scope 变量按子作用域遮蔽
/// 外层同名——for 内层遮蔽面与 MinimalRenderer each 同族语义）。
pub(all) struct Scope {
  vars : Map[String, @value.Value]
  parent : Scope?
}

///|
pub fn Scope::root(entries~ : Array[(String, @value.Value)] = []) -> Scope {
  let m : Map[String, @value.Value] = Map::from_array([])
  for e in entries {
    m.set(e.0, e.1)
  }
  { vars: m, parent: None, }
}

///|
pub fn Scope::child(self : Scope) -> Scope {
  { vars: Map::from_array([]), parent: Some(self), }
}

///|
pub fn Scope::set_var(self : Scope, name : String, v : @value.Value) -> Unit {
  self.vars[name] = v
}

///|
pub fn Scope::lookup(self : Scope, name : String) -> @value.Value? {
  match self.vars.get(name) {
    Some(v) => Some(v)
    None =>
      match self.parent {
        Some(p) => p.lookup(name)
        None => None
      }
  }
}

///|
/// 扁平化（近层覆盖远层）为 evaluator env。
fn Scope::to_env(self : Scope) -> @xlang.Env {
  let entries : Array[(String, @value.Value)] = []
  flatten_into(self, entries)
  @xlang.Env::from_array(entries)
}

///|
fn flatten_into(s : Scope, entries : Array[(String, @value.Value)]) -> Unit {
  match s.parent {
    Some(p) => flatten_into(p, entries)
    None => ()
  }
  for k, v in s.vars {
    entries.push((k, v))
  }
}

///|
/// 控制流信号（c:break / c:continue——循环体遍历的返回面）。
priv enum Ctrl {
  CNone
  CBreak
  CContinue
}

///|
/// 命名 slot 实现（注入面：body = AST 片段，args = slotScope 变量值）。
pub(all) struct SlotImpl {
  body : Array[@ast.XplNode]
  args : Map[String, @value.Value]
}

///|
/// 渲染引擎（注入 evaluator + slot 表）。
pub(all) struct XplEngine {
  evaluator : &ExprEvaluator
  slots : Map[String, SlotImpl]
}

///|
pub fn XplEngine::new(
  evaluator~ : &ExprEvaluator,
  slots? : Map[String, SlotImpl],
) -> XplEngine {
  { evaluator, slots: slots.unwrap_or(Map::from_array([])), }
}

///|
/// 渲染入口：模型 + 根作用域 → 文本。
pub fn XplEngine::render(
  self : XplEngine,
  model~ : @ast.XplModel,
  scope~ : Scope,
) -> String raise @parse.XplError {
  let out = StringBuilder()
  let ctx : RenderCtx = { engine: self, out, scope, escape: @ast.ENone, }
  let ctrl = exec_nodes(ctx, model.nodes)
  if !(ctrl is CNone) {
    raise @parse.PEval("break/continue outside of loop")
  }
  out.to_string()
}

///|
/// 渲染上下文（escape 标志承载 c:out 体转义面）。
priv struct RenderCtx {
  engine : XplEngine
  out : StringBuilder
  scope : Scope
  mut escape : @ast.EscapeMode
}

///|
fn exec_nodes(
  ctx : RenderCtx,
  nodes : Array[@ast.XplNode],
) -> Ctrl raise @parse.XplError {
  for node in nodes {
    let ctrl = exec_node(ctx, node)
    if !(ctrl is CNone) {
      return ctrl
    }
  }
  CNone
}

///|
fn exec_node(
  ctx : RenderCtx,
  node : @ast.XplNode,
) -> Ctrl raise @parse.XplError {
  match node {
    @ast.NText(s) => {
      write_escaped(ctx, s)
      CNone
    }
    @ast.NInterp(expr) => {
      let v = eval_in(ctx, expr)
      match scalar_text(v) {
        Some(s) => {
          write_escaped(ctx, s)
          CNone
        }
        None => raise @parse.PEval("interpolation target is not a scalar value")
      }
    }
    @ast.NTag(task) => exec_task(ctx, task)
    @ast.NVerbatim(elem) => {
      exec_verbatim(ctx, elem)
      CNone
    }
  }
}

///|
fn exec_task(
  ctx : RenderCtx,
  task : @ast.XplTask,
) -> Ctrl raise @parse.XplError {
  match task {
    @ast.TUnit(body) => exec_nodes(ctx, body)
    @ast.TFor(f) => exec_for(ctx, f)
    @ast.TIf(cond, body) => {
      if is_truthy(eval_in(ctx, cond)) {
        return exec_nodes(ctx, body)
      }
      CNone
    }
    @ast.TChoose(whens, otherwise) => {
      for w in whens {
        if is_truthy(eval_in(ctx, w.cond)) {
          return exec_nodes(ctx, w.body)
        }
      }
      match otherwise {
        Some(body) => exec_nodes(ctx, body)
        None => CNone
      }
    }
    @ast.TVar(name, value) => {
      ctx.scope.set_var(name, eval_in(ctx, value))
      CNone
    }
    @ast.TOut(out) => {
      let old = ctx.escape
      ctx.escape = out.escape
      match out.value {
        Some(expr) =>
          match scalar_text(eval_in(ctx, expr)) {
            Some(s) => write_escaped(ctx, s)
            None => raise @parse.PEval("c:out value is not a scalar value")
          }
        None =>
          match out.body {
            Some(body) => {
              let r = exec_nodes(ctx, body)
              ctx.escape = old
              return r
            }
            None => ()
          }
      }
      ctx.escape = old
      CNone
    }
    @ast.TPrint(body) => {
      // print = 原样直出面（PrintTagCompiler none 输出模式投影）。
      let old = ctx.escape
      ctx.escape = @ast.ENone
      let r = exec_nodes(ctx, body)
      ctx.escape = old
      r
    }
    @ast.TBreak => CBreak
    @ast.TContinue => CContinue
    @ast.TSlotDecl(decl) => {
      exec_slot(ctx, decl)
      CNone
    }
    @ast.TDynamic(expr, node) => {
      // xpl:is：求值字符串标签名 → 以该名替换元素 tag 重入 parse 重派发
      //（XplCompiler ATTR_XPL_IS 属性面投影）。
      let tag = match eval_in(ctx, expr) {
        @value.VStr(s) => s
        _ => raise @parse.PEval("xpl:is must evaluate to a string tag name")
      }
      let elem = match node {
        @xml.Elem(e) => e
        @xml.Text(_) => raise @parse.PEval("xpl:is target must be an element")
      }
      let rebuilt = rebuild_with_tag(elem, tag)
      let n2 = @parse.parse_node(rebuilt)
      exec_node(ctx, n2)
    }
  }
}

///|
/// xpl:is 重派发：以求值标签名替换元素 tag 后重入 parse（属性/子树原样；
/// `xpl:is` 自身剥除防重派发环）。
fn rebuild_with_tag(e : @xml.XElem, tag : String) -> @xml.XNode {
  let attrs : Map[String, String] = Map::from_array([])
  for k, v in e.attrs {
    if k == "xpl:is" {
      continue
    }
    attrs.set(k, v)
  }
  @xml.Elem({ tag, attrs, children: e.children, })
}

///|
/// c:for：items 列表形态（VList 逐元素；VNull 零次迭代宽松缺省）或
/// begin/end 闭区间步进形态（step 缺省 1，step=0 → PEval）。循环变量 +
/// index 变量在子作用域（每次迭代独立子域，内层遮蔽外层同名）。
fn exec_for(ctx : RenderCtx, f : @ast.ForTask) -> Ctrl raise @parse.XplError {
  match f.items {
    Some(expr) => {
      let v = eval_in(ctx, expr)
      let items = match v {
        @value.VList(items) => items
        @value.VNull => return CNone
        _ => raise @parse.PEval("c:for items must be a list (or null)")
      }
      let idx_name = f.index.unwrap_or("index")
      for i, item in items {
        let child = ctx.scope.child()
        child.set_var(f.var_, item)
        child.set_var(idx_name, @value.VInt(i.to_int64()))
        let r = exec_nodes({ ..ctx, scope: child, }, f.body)
        if r is CBreak {
          return CNone
        }
        if r is CContinue {
          continue
        }
      }
      CNone
    }
    None => {
      let begin = match int_of_value(eval_in(ctx, unwrap_expr(f.begin))) {
        Some(n) => n
        None => raise @parse.PEval("c:for begin must be an integer")
      }
      let end = match int_of_value(eval_in(ctx, unwrap_expr(f.end))) {
        Some(n) => n
        None => raise @parse.PEval("c:for end must be an integer")
      }
      let step = match f.step {
        Some(expr) =>
          match int_of_value(eval_in(ctx, expr)) {
            Some(0L) => raise @parse.PEval("c:for step must not be zero")
            Some(n) => n
            None => raise @parse.PEval("c:for step must be an integer")
          }
        None => 1L
      }
      let idx_name = f.index.unwrap_or("index")
      let mut i = begin
      while (step > 0L && i <= end) || (step < 0L && i >= end) {
        let child = ctx.scope.child()
        child.set_var(f.var_, @value.VInt(i))
        child.set_var(idx_name, @value.VInt(i))
        let r = exec_nodes({ ..ctx, scope: child, }, f.body)
        if r is CBreak {
          break
        }
        i = i + step
      }
      CNone
    }
  }
}

///|
fn unwrap_expr(e : @xlang.Expr?) -> @xlang.Expr {
  match e {
    Some(e) => e
    None => @xlang.ENull
  }
}

///|
/// 命名 slot 渲染：按名查注入 slot 实现（缺失 → PSlot fail-loud——slot
/// mandatory 面归一）；slotScope 变量按名从实现 args 绑定（缺名 →
/// VNull 宽松缺省），body 在子作用域渲染。
fn exec_slot(
  ctx : RenderCtx,
  decl : @ast.SlotDecl,
) -> Unit raise @parse.XplError {
  let impl_ = match ctx.engine.slots.get(decl.name) {
    Some(s) => s
    None =>
      raise @parse.PSlot("missing slot implementation: <" + decl.name + ">")
  }
  let child = ctx.scope.child()
  for v in decl.scope_vars {
    let val = match impl_.args.get(v) {
      Some(x) => x
      None => @value.VNull
    }
    child.set_var(v, val)
  }
  let r = exec_nodes({ ..ctx, scope: child, }, impl_.body)
  if !(r is CNone) {
    raise @parse.PSlot("break/continue cannot cross slot boundary")
  }
}

///|
/// xpl:ignoreTag 原样输出：标签名 + 属性模板逐段求值 + 子树递归。
fn exec_verbatim(
  ctx : RenderCtx,
  elem : @ast.VerbatimElem,
) -> Unit raise @parse.XplError {
  ctx.out.write_char('<')
  ctx.out.write_string(elem.tag)
  for pair in elem.attrs {
    ctx.out.write_char(' ')
    ctx.out.write_string(pair.0)
    ctx.out.write_string("=\"")
    for seg in pair.1 {
      match seg {
        @ast.AText(s) => write_escaped(ctx, s)
        @ast.AExpr(expr) =>
          match scalar_text(eval_in(ctx, expr)) {
            Some(s) => write_escaped(ctx, s)
            None =>
              raise @parse.PEval("attribute template target is not a scalar")
          }
      }
    }
    ctx.out.write_char('"')
  }
  if elem.body.length() == 0 {
    ctx.out.write_string("/>")
    return
  }
  ctx.out.write_char('>')
  let r = exec_nodes(ctx, elem.body)
  if !(r is CNone) {
    raise @parse.PEval("break/continue outside of loop")
  }
  ctx.out.write_string("</")
  ctx.out.write_string(elem.tag)
  ctx.out.write_char('>')
}

///|
fn eval_in(
  ctx : RenderCtx,
  expr : @xlang.Expr,
) -> @value.Value raise @parse.XplError {
  ctx.engine.evaluator.eval_expr(expr~, env=ctx.scope.to_env())
}

///|
/// 输出面：escape=xml 时转义 `& < > "`；none 原样（c:out 缺省 xml =
/// OutTagCompiler 面；文本/插值缺省 none 直出）。
fn write_escaped(ctx : RenderCtx, s : String) -> Unit {
  match ctx.escape {
    @ast.ENone => ctx.out.write_string(s)
    @ast.EXml => ctx.out.write_string(escape_xml(s))
  }
}

///|
fn escape_xml(s : String) -> String {
  let sb = StringBuilder()
  for c in s {
    match c {
      '&' => sb.write_string("&amp;")
      '<' => sb.write_string("&lt;")
      '>' => sb.write_string("&gt;")
      '"' => sb.write_string("&quot;")
      _ => sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
/// 标量文本化：VNull → ""、VStr/VInt/VDec/VBool 直出；VList/VMap 非标量
/// → None（调用方报不支持，与 MinimalRenderer 同族语义）。
fn scalar_text(v : @value.Value) -> String? {
  match v {
    @value.VNull => Some("")
    @value.VStr(s) => Some(s)
    @value.VInt(n) => Some(n.to_string())
    @value.VDec(d) => Some(@value.dec_to_string(d))
    @value.VBool(b) => Some(if b { "true" } else { "false" })
    @value.VList(_) => None
    @value.VMap(_) => None
  }
}

///|
/// truthiness（上承 MinimalRenderer falsy 族）：VNull / 空串 / 空列表 /
/// 0（整 + 小数零）/ false 为假；VMap 恒真。
fn is_truthy(v : @value.Value) -> Bool {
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
fn int_of_value(v : @value.Value) -> Int64? {
  match v {
    @value.VInt(n) => Some(n)
    @value.VDec(d) => if d.scale == 0 { Some(d.unscaled) } else { None }
    _ => None
  }
}
