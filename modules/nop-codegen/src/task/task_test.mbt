///|
/// INV-T1 输出目标/装载契约/编排面测试（cache-skip / forceOverride /
/// targetRootPath 前缀 / 错误面 / 注入 stub 族）。

///|
/// 注入输出目标 stub：记录写动作（FnOutputTarget 换装演示 + 写出面断言）。
struct RecordingTarget {
  seen : Array[(String, String)]
}

///|
pub impl @task.OutputTarget for RecordingTarget with fn write(
  self,
  path~ : String,
  content~ : String,
) raise @task.CodeGenError {
  self.seen.push((path, content))
}

///|
fn renderer_of() -> &@render.TemplateRenderer {
  @render.MinimalRenderer::new()
}

///|
fn entry(
  tpl_path~ : String,
  target~ : String,
  scope~ : Map[String, @value.Value],
) -> @task.GenEntry {
  @task.GenEntry::{ template_path: tpl_path, target_path: target, scope, }
}

///|
test "INV-T1 targetRootPath 前缀：相对拼接 / 绝对直通 / 空路径与越级拒绝" {
  inspect(
    @task.resolve_target_path(root="/gen/out", path="a/b.mbt"),
    content="/gen/out/a/b.mbt",
  )
  inspect(
    @task.resolve_target_path(root="/gen/out", path="/abs/x.mbt"),
    content="/abs/x.mbt",
  )
  let bad = try {
    let _ = @task.resolve_target_path(root="/gen/out", path="")
    "ok"
  } catch {
    e =>
      match e {
        @task.CodeGenError::GBadPath(_) => "bad"
        _ => "other"
      }
  }
  let escape = try {
    let _ = @task.resolve_target_path(root="/gen/out", path="../x.mbt")
    "ok"
  } catch {
    e =>
      match e {
        @task.CodeGenError::GBadPath(_) => "bad"
        _ => "other"
      }
  }
  inspect(bad + "/" + escape, content="bad/bad")
}

///|
test "INV-T1 InMemoryOutputTarget 写入/读取面" {
  let t = @task.InMemoryOutputTarget::new()
  @task.OutputTarget::write(t, path="/a.mbt", content="A")
  @task.OutputTarget::write(t, path="/a.mbt", content="A2")
  assert_eq(t.get("/a.mbt"), Some("A2"))
  inspect(t.log.length(), content="2")
}

///|
test "INV-T1 编排：装载→渲染→写出 全链" {
  let task = @task.GenTask::new(target_root_path="/out")
  let target = @task.InMemoryOutputTarget::new()
  let loader = @task.MapTemplateLoader::new(
    templates=Map::from_array([("/t.xgen", "hi {{name}}")]),
  )
  let report = @task.generate(task, target, loader, renderer_of(), entries=[
    entry(
      tpl_path="/t.xgen",
      target="a.mbt",
      scope=Map::from_array([("name", @value.VStr("X"))]),
    ),
  ])
  assert_eq(report.written, ["/out/a.mbt"])
  assert_eq(target.get("/out/a.mbt"), Some("hi X"))
}

///|
test "INV-T1 content cache：相同文本二次生成跳过写入（上游 skip-write 面）" {
  let task = @task.GenTask::new(target_root_path="/out")
  let target = @task.InMemoryOutputTarget::new()
  let loader = @task.MapTemplateLoader::new(
    templates=Map::from_array([("/t.xgen", "same")]),
  )
  let entries = [
    entry(tpl_path="/t.xgen", target="a.mbt", scope=Map::from_array([])),
  ]
  let r1 = @task.generate(task, target, loader, renderer_of(), entries~)
  let r2 = @task.generate(task, target, loader, renderer_of(), entries~)
  inspect(r1.written.length(), content="1")
  inspect(r2.written.length(), content="0")
  assert_eq(r2.skipped, ["/out/a.mbt"])
  inspect(target.log.length(), content="1")
}

///|
test "INV-T1 内容变化 → 重写（cache 只跳过未变文本）" {
  let task = @task.GenTask::new(target_root_path="/out")
  let target = @task.InMemoryOutputTarget::new()
  let loader = @task.MapTemplateLoader::new(
    templates=Map::from_array([("/t.xgen", "v={{v}}")]),
  )
  let e1 = entry(
    tpl_path="/t.xgen",
    target="a.mbt",
    scope=Map::from_array([("v", @value.VInt(1L))]),
  )
  let e2 = entry(
    tpl_path="/t.xgen",
    target="a.mbt",
    scope=Map::from_array([("v", @value.VInt(2L))]),
  )
  let _ = @task.generate(task, target, loader, renderer_of(), entries=[e1])
  let r2 = @task.generate(task, target, loader, renderer_of(), entries=[e2])
  inspect(r2.written.length(), content="1")
  assert_eq(target.get("/out/a.mbt"), Some("v=2"))
}

///|
test "INV-T1 forceOverride：未变文本也强制写出" {
  let task = @task.GenTask::new(target_root_path="/out", force_override=true)
  let target = @task.InMemoryOutputTarget::new()
  let loader = @task.MapTemplateLoader::new(
    templates=Map::from_array([("/t.xgen", "same")]),
  )
  let entries = [
    entry(tpl_path="/t.xgen", target="a.mbt", scope=Map::from_array([])),
  ]
  let _ = @task.generate(task, target, loader, renderer_of(), entries~)
  let r2 = @task.generate(task, target, loader, renderer_of(), entries~)
  inspect(r2.written.length(), content="1")
  inspect(r2.skipped.length(), content="0")
  inspect(target.log.length(), content="2")
}

///|
test "INV-T1 模板缺失 → GTemplateMissing" {
  let task = @task.GenTask::new(target_root_path="/out")
  let target = @task.InMemoryOutputTarget::new()
  let loader = @task.MapTemplateLoader::new(templates=Map::from_array([]))
  let result = try {
    let _ = @task.generate(task, target, loader, renderer_of(), entries=[
      entry(tpl_path="/none.xgen", target="a.mbt", scope=Map::from_array([])),
    ])
    "ok"
  } catch {
    e =>
      match e {
        @task.CodeGenError::GTemplateMissing(p) => "missing:" + p
        _ => "other"
      }
  }
  inspect(result, content="missing:/none.xgen")
}

///|
test "INV-T1 渲染失败 → GRenderFailed 桥接（strict 未知变量注入）" {
  let task = @task.GenTask::new(target_root_path="/out")
  let target = @task.InMemoryOutputTarget::new()
  let loader = @task.MapTemplateLoader::new(
    templates=Map::from_array([("/t.xgen", "{{missing}}")]),
  )
  let result = try {
    let _ = @task.generate(
      task,
      target,
      loader,
      @render.MinimalRenderer::new(strict=true),
      entries=[
        entry(tpl_path="/t.xgen", target="a.mbt", scope=Map::from_array([])),
      ],
    )
    "ok"
  } catch {
    e =>
      match e {
        @task.CodeGenError::GRenderFailed(m) => "render:" + m
        _ => "other"
      }
  }
  inspect(result, content="render:unknown variable: missing")
}

///|
test "INV-T1 FnOutputTarget 注入 stub 换装 + FnTemplateLoader" {
  let rec = RecordingTarget::{ seen: [], }
  let target : &@task.OutputTarget = rec
  let loader : &@task.TemplateLoader = @task.FnTemplateLoader::{
    f: fn(p : String) { "fn:" + p },
  }
  let task = @task.GenTask::new(target_root_path="")
  let report = @task.generate(task, target, loader, renderer_of(), entries=[
    entry(tpl_path="/p", target="x.mbt", scope=Map::from_array([])),
  ])
  assert_eq(report.written, ["/x.mbt"])
  inspect(rec.seen.length(), content="1")
}

///|
test "INV-T1 codegen_error_text 归一面" {
  inspect(
    @task.codegen_error_text(@task.CodeGenError::GWriteFailed("io")),
    content="write failed: io",
  )
}
