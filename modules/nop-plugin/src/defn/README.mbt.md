# nop-plugin/defn

插件定义面（M5-WI23 Phase 2）：`*.plugin.xml` 声明解析（nop-serialization XNode，
plugin.xdef 属性投影）+ 注入 `Hasher` 契约（唯一哈希落地——禁内置摘要，WI8 教义）+
双轨来源声明 + nop-ioc 激活钩子查守 + 全生命周期端到端（run_lifecycle）。

- 上游探针（path@commit）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下 `nop-core-framework/nop-plugin/nop-plugin-api/src/main/resources/_vfs/nop/schema/plugin/plugin.xdef`（@name 必填 / @requires csv-set / @if-property propName|expectedValue / @activator bean-name）、`nop-plugin-manager/src/main/java/io/nop/plugin/manager/impl/VfsPluginDefinition.java`（parseRequires/parseIfProperty/activator 查守实态）、`resolver/HttpPluginResourceResolver.java` + `PluginManagerErrors.java`（ERR_PLUGIN_SHA256_MISMATCH——**uber-jar 轨实态**；VFS 轨零哈希）、`impl/ICoeffectEvaluator.java` 注入点。
- INV-D1~D4 见 `defn.mbt` 头注；测试：全属性/变体解析、Hasher stub 契约（大小写不敏感
  mismatch 投影）、registry 查守（命中/ActivatorNotFound/无声明放行）、端到端
  load→activate→deactivate→unload + LIFO 回退序 + 门控 no-op + 失败聚合 FAILED。
- 双轨声明：VFS 轨（本地 *.plugin.xml）零哈希——声明解析不触碰 Hasher；uber-jar 轨
  （下载/解压/缓存重验/header+sidecar+expectedHashes 三源）= 宿主/jar-track Deferred，
  本包仅先行钉定注入 Hasher 契约。
- 降级声明：`<beans>` 子元素模型面（BeansModel/BeanContainerBuilder 装配管线）不落——
  对接 WI（ActivationHook 仅 registry 查守轻耦合）；`name` 防御兜底（无 name 以 id 匹配）
  不可达分支不投影。
