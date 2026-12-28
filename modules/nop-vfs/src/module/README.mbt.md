# module — `_module` 标记投影 + 多模块冲突拒绝（WI2 增量）

`entropy-cloud/nop-vfs/module` 承载 `_module` 模块标记的 MoonBit 声明面投影：
模块 id/name 提取、同路径多模块冲突显式拒绝（`_module` 例外）、模块启禁用投影
与 `_module` 重名 first-match 发现。

## 职责

- **模块 id/name 提取**：`/{modA}/{modB}/…` → moduleId `modA/modB`（`getModuleIdFromStdPath`；
  带 `:` 形拒绝）；moduleId 的 `/` → `-` 得 moduleName（`ResourceHelper.getModuleName`，
  Java ResourceHelper.java:168-171）。
- **ModuleResourceRegistry**：同路径二次注册且来源模块不同 → 显式 `VfsDuplicateResource`
  （Java `check-duplicate-vfs-resource`，DeltaResourceStoreBuilder.java:149-151/:226-228 +
  CoreErrors.java:574）；`/_module` 结尾路径 allow-duplicate 例外（:277-278）；同模块
  重复注册幂等；`check_duplicate=false` 时降级放行（Java 配置位 `CoreConfigs.java:236-237`）。
- **discover_modules**：`*/*/_module` 扫描形（`ModuleManager.java:80` findAll）——禁用名单
  命中剔除（:85-87）、启用名单非空时白名单过滤（:88-90，CFG_MODULE_ENABLED/DISABLED 投影，
  CoreInitialization.java:273-277）；同名模块重复发现时按扫描序（字典序确定性）保留首个
  ——first-match（裁决④）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| `_module` 发现 | `findAll("*/*/_module")`（ModuleManager.java:80） | 经 `ResourceStore` list/exists 扫描 | 保真（扫描形） |
| 启禁用投影 | `CFG_MODULE_ENABLED/DISABLED_MODULE_NAMES`（CoreInitialization.java:273-277） | 构造入参投影 | 保真（显式入参替代全局配置读取） |
| 冲突拒绝 | `ERR_RESOURCE_DUPLICATE_VFS_RESOURCE`（CoreErrors.java:574） | `VfsDuplicateResource` suberror | 保真（`_module` 例外 :277-278） |
| 模块装配（app.module.yaml 解析/DI） | `ModuleModel`/IoC 容器 | 未移植 | 宿主面降级（Non-Goal） |
