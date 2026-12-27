///|
test "dbg5" {
  let t = @render.TemplateRenderer::render(
    @render.MinimalRenderer::new(),
    tpl="{{#if x}}T{{else}}F{{/if}}",
    scope=Map::from_array([("x", @value.VBool(true))]),
  ) catch {
    e => @render.render_error_text(e)
  }
  println("RESULT=" + t)
}
