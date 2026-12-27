/// INV-E2 渲染契约换装（Draft Review 约束④ a 案）：nop-xpl 依赖
/// nop-codegen（无环），在本包落**孤儿 impl** `TemplateRenderer for
/// XplRenderer`——codegen 的 `render` 注入参数传入 `XplRenderer` 即换装
/// XPL 模板执行面（`.xgen` = XplModel + `xpl.invoke` 的上游执行点投影；
/// WI14 预留的 MinimalRenderer 降级缺省自此可替换）。模板文本 = 良构
/// XML 形 XPL（根元素按 parse_model 根面承接）；XplError → RenderError
/// 归一（语法面 → RSyntax，slot/求值/不支持面 → RUnsupported）。

///|
/// XPL 模板渲染器（持注入 evaluator；slots 走 `XplEngine::render_slots`
/// 入口——TemplateRenderer 契约面无 slot 参数，缺省空 slot 表）。
pub(all) struct XplRenderer {
  evaluator : &ExprEvaluator
}

///|
pub fn XplRenderer::new(evaluator~ : &ExprEvaluator) -> XplRenderer {
  { evaluator, }
}

///|
/// 孤儿 impl：codegen 侧以 `@render.TemplateRenderer::render(xpl_renderer,
/// tpl~, scope~)` 换装（scope = Value 值域根作用域直通）。
pub impl @render.TemplateRenderer for XplRenderer with fn render(
  self,
  tpl~,
  scope~,
) -> String raise @render.RenderError {
  let model = @parse.parse_model_text(text=tpl) catch {
    e => raise xpl_to_render_error(e)
  }
  let root = exec_scope_root(scope~)
  let engine = XplEngine::new(evaluator=self.evaluator)
  engine.render(model~, scope=root) catch {
    e => raise xpl_to_render_error(e)
  }
}

///|
/// XplError → RenderError 归一（语法面 → RSyntax；其余 → RUnsupported）。
fn xpl_to_render_error(e : Error) -> @render.RenderError {
  match e {
    @parse.PSyntax(m) => @render.RSyntax(m)
    _ => @render.RUnsupported(@parse.xpl_error_text_e(e))
  }
}

///|
/// Map[String, Value] → 根作用域（renderer 契约 scope 域直通）。
fn exec_scope_root(scope~ : Map[String, @value.Value]) -> Scope {
  Scope::root(entries=scope.to_array())
}
