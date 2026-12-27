// task

生成编排包：`OutputTarget` 写出契约 + `TemplateLoader` 装载契约 +
`GenTask`/`generate` 编排（上游 `XCodeGenerator extends
TemplateFileGenerator` 面投影；探针 HEAD
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，ISS-0045 钉；上游
`CodeGenTask.java` = Maven/ant 薄包装不映射，Draft Review 约束①）。

- `OutputTarget`（INV-T1①）：`write(path, content)` 写出点契约
  （上游 IResource.writeText 面；`pub(open)`）——`InMemoryOutputTarget`
  （path→content 最终态 + 写动作 log，cache-skip 断言面）+
  `FnOutputTarget`（函数注入 stub，宿主 FS 面投影）。
- `TemplateLoader`（INV-T1②）：`load(path)` 装载契约（上游
  ITemplateLoader.getTemplate 文本投影；缺失 → GTemplateMissing
  fail-loud）——`MapTemplateLoader`/`FnTemplateLoader`。
- `GenTask` + `generate`（INV-T1③）：targetRootPath 前缀
  （getTargetPath 面："/" 前缀绝对路径直通、相对拼接、空路径/".."
  越级 GBadPath 显式拒）+ content cache（同文本跳写，上游
  updateCachedText/isNotChange 面；GenTask.cache 原位更新）+
  forceOverride（未变文本强制写出）+ GenReport（written/skipped 序）。
- 渲染执行点 = 注入 `@render.TemplateRenderer`（INV-R1 契约；错误经
  `render_error_text` 桥接 GRenderFailed）。
- `CodeGenError` 域 suberror 四分类（GTemplateMissing/GRenderFailed/
  GWriteFailed/GBadPath；上游 ErrorCode 族 = 宿主面归一）。
