///|
/// INV-T1 输出目标 + 生成编排（对齐上游
/// `nop-kernel/nop-codegen/.../XCodeGenerator.java extends
/// nop-core/.../tpl/TemplateFileGenerator.java` 的生成编排面 —— 上游
/// `task/CodeGenTask.java` 为 Maven/ant 薄包装不映射（Draft Review 约束①；
/// 探针 worktree `nop-entropy-master` HEAD `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，
/// ISS-0045 钉）。逐面归属：
/// ① `OutputTarget` = 上游 `IResource.writeText(targetFile, ...)` 写出点契约
///   （`write(path, content)`；内存实现承载单测、函数注入实现承载宿主 FS 面）。
/// ② `TemplateLoader` = 上游 `ITemplateLoader.getTemplate(resource)` 装载契约
///   （文本形态投影；缺失 → GTemplateMissing fail-loud）。
/// ③ `GenTask`/`generate` = TemplateFileGenerator 构造态三要素：
///   `targetRootPath` 前缀（getTargetPath：绝对路径直通/相对路径拼接）+
///   content cache（再次生成文本相同则跳过写入，上游 updateCachedText/
///   isNotChange 面）+ `forceOverride`（强制覆盖即使文本未变）。
/// ④ 渲染执行点 = 注入 `TemplateRenderer`（INV-R1 契约；XPL 到来前由内置
///   最小渲染器承载，WI15 换装）。
pub(open) trait OutputTarget {
  fn write(Self, path~ : String, content~ : String) -> Unit raise CodeGenError
}

///|
/// 生成域错误（域内 suberror；上游 ErrorCode 族 = 宿主面，四分类归一：
/// 模板缺失/渲染失败/写出失败/非法路径）。
pub(all) suberror CodeGenError {
  GTemplateMissing(String)
  GRenderFailed(String)
  GWriteFailed(String)
  GBadPath(String)
}

///|
/// 错误文本归一面（gen 包桥接 GenError 用）。
pub fn codegen_error_text(e : CodeGenError) -> String {
  match e {
    GTemplateMissing(p) => "template missing: " + p
    GRenderFailed(m) => "render failed: " + m
    GWriteFailed(m) => "write failed: " + m
    GBadPath(m) => "bad path: " + m
  }
}

///|
/// INV-T1① 内存输出目标：path→content 表 + 实际写出日志（cache-skip 断言
/// 面用 `log` 而非 `files`——files 承载最终态，log 承载写动作）。
pub(all) struct InMemoryOutputTarget {
  files : Map[String, String]
  log : Array[String]
}

///|
pub fn InMemoryOutputTarget::new() -> InMemoryOutputTarget {
  { files: Map::from_array([]), log: [], }
}

///|
pub impl OutputTarget for InMemoryOutputTarget with fn write(
  self,
  path~,
  content~,
) raise CodeGenError {
  self.files[path] = content
  self.log.push(path)
}

///|
/// 内存目标读取面（最终态）。
pub fn InMemoryOutputTarget::get(
  self : InMemoryOutputTarget,
  path : String,
) -> String? {
  self.files.get(path)
}

///|
/// INV-T1① 注入输出目标 stub：函数承载宿主 FS 面（单测/换装演示）。
pub(all) struct FnOutputTarget {
  f : (String, String) -> Unit raise CodeGenError
}

///|
pub impl OutputTarget for FnOutputTarget with fn write(self, path~, content~) raise CodeGenError {
  (self.f)(path, content)
}

///|
/// INV-T1② 模板装载契约（上游 ITemplateLoader 文本投影）。
pub(open) trait TemplateLoader {
  fn load(Self, path~ : String) -> String raise CodeGenError
}

///|
/// 内存模板表装载器（单测/嵌入式面）。
pub(all) struct MapTemplateLoader {
  templates : Map[String, String]
}

///|
pub fn MapTemplateLoader::new(
  templates~ : Map[String, String],
) -> MapTemplateLoader {
  { templates, }
}

///|
pub impl TemplateLoader for MapTemplateLoader with fn load(self, path~) -> String raise CodeGenError {
  match self.templates.get(path) {
    Some(t) => t
    None => raise GTemplateMissing(path)
  }
}

///|
/// 注入装载器 stub：函数承载（宿主资源面投影）。
pub(all) struct FnTemplateLoader {
  f : (String) -> String raise CodeGenError
}

///|
pub impl TemplateLoader for FnTemplateLoader with fn load(self, path~) -> String raise CodeGenError {
  (self.f)(path)
}

///|
/// INV-T1③ 生成任务配置态（targetRootPath + forceOverride + content cache
/// 容器；cache 由 generate 原位更新）。
pub(all) struct GenTask {
  target_root_path : String
  force_override : Bool
  cache : Map[String, String]
}

///|
pub fn GenTask::new(
  target_root_path~ : String,
  force_override~ : Bool = false,
) -> GenTask {
  { target_root_path, force_override, cache: Map::from_array([]), }
}

///|
/// 单条生成项：模板路径（loader 装载键）+ 目标相对路径 + 渲染 scope。
pub(all) struct GenEntry {
  template_path : String
  target_path : String
  scope : Map[String, @value.Value]
}

///|
/// 生成结果报告：实际写出与 cache 跳过的目标路径（写入序）。
pub(all) struct GenReport {
  written : Array[String]
  skipped : Array[String]
}

///|
/// INV-T1③ 目标路径解析（上游 TemplateFileGenerator.getTargetPath 面）：
/// 绝对路径（"/" 前缀）直通；相对路径拼 targetRootPath；空路径/越级 ".."
/// 显式拒绝。
pub fn resolve_target_path(
  root~ : String,
  path~ : String,
) -> String raise CodeGenError {
  if path.length() == 0 {
    raise GBadPath("empty target path")
  }
  if has_path_segment(path, "..") || has_path_segment(root, "..") {
    raise GBadPath("path escaping root is not allowed: " + path)
  }
  if has_prefix(path, "/") {
    path
  } else {
    root + "/" + path
  }
}

///|
fn has_prefix(s : String, prefix : String) -> Bool {
  let sc = chars_of(s)
  let pc = chars_of(prefix)
  let n = pc.length()
  if sc.length() < n {
    return false
  }
  for i in 0..<n {
    if sc[i] != pc[i] {
      return false
    }
  }
  true
}

///|
fn has_path_segment(s : String, seg : String) -> Bool {
  let cs = chars_of(s)
  let part = chars_of(seg)
  let n = cs.length()
  let m = part.length()
  let mut i = 0
  while i + m <= n {
    let mut ok = true
    for j in 0..<m {
      if cs[i + j] != part[j] {
        ok = false
      }
    }
    if ok {
      let before_ok = i == 0 || cs[i - 1] == '/'
      let after = i + m
      let after_ok = after == n || cs[after] == '/'
      if before_ok && after_ok {
        return true
      }
    }
    i = i + 1
  }
  false
}

///|
fn chars_of(s : String) -> Array[Char] {
  let cs : Array[Char] = []
  for ch in s {
    cs.push(ch)
  }
  cs
}

///|
/// INV-T1 生成编排：模板装载 → 渲染（注入契约）→ targetRootPath 前缀 →
/// content cache 判定（相同文本且非 forceOverride → 跳过写入）→ 写出。
/// 返回 GenReport（written/skipped 按条目序）。
pub fn generate(
  task : GenTask,
  target : &OutputTarget,
  loader : &TemplateLoader,
  renderer : &@render.TemplateRenderer,
  entries~ : Array[GenEntry],
) -> GenReport raise CodeGenError {
  let written : Array[String] = []
  let skipped : Array[String] = []
  for entry in entries {
    let tpl = TemplateLoader::load(loader, path=entry.template_path)
    let text = @render.TemplateRenderer::render(
      renderer,
      tpl~,
      scope=entry.scope,
    ) catch {
      e => raise GRenderFailed(@render.render_error_text(e))
    }
    let path = resolve_target_path(
      root=task.target_root_path,
      path=entry.target_path,
    )
    let unchanged = match task.cache.get(path) {
      Some(prev) => prev == text
      None => false
    }
    if unchanged && !task.force_override {
      skipped.push(path)
    } else {
      OutputTarget::write(target, path~, content=text)
      task.cache[path] = text
      written.push(path)
    }
  }
  { written, skipped, }
}
