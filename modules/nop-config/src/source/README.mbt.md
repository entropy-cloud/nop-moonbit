# source — `ConfigSource` 族（IConfigSource/props/key-file/profile/composite）

`entropy-cloud/nop-config/source` 是 nop 平台 MoonBit 移植的配置源底座。

## 上游契约来源（path@commit 钉定，ISS-0045）

- 探针锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-config/src/main/java/io/nop/config/source/`（40 .java 全树实态）
- 逐文件：`IConfigSource.java`（不变集合整体替换 javadoc + addOnChange + hasProfilePrefixedVars）、`CompositeConfigSource.java`（getConfigValues 逆序 putAll + getConfigVar 前向首中）、`ProfileConfigSource.java`（%profile.key 前缀解析 + CollectionHelper.reverseList）、`StaticConfigSource.java`、`file/PropsFileConfigSource.java`（JsonTool.parseBean + putAll 逐路径）、`file/KeyFileConfigSource.java`（文件名→文本 + ret.put）、`IConfigSourceLoader.java`（注入 loader 契约投影）。

## 职责（Draft Review 绑定约束①②落点）

- **ConfigValue**：上游 ValueWithLocation 投影（loc + value，value = nop-core `Value` 统一动态值出口）。
- **ConfigSource trait**（`pub(open)`，dyn 包跨包 impl）：`get_config_values`（不变集合面）+ `add_on_change`（回调登记）。单态 trait = 上游 IConfigSource 无类型参数实态（WI3 泛型 trait 工具链不支持先例）。
- **覆盖序钉定（约束①）**：`CompositeConfigSource` 列表序 = 优先级高→低、**先列者胜**——getConfigValues 从列表尾向头逆序 putAll（先 put 不被覆盖）+ getConfigVar 前向首中，同一语义两证（ConfigStarter「优先级从高到低」注释佐证）。
- **ProfileConfigSource（约束②）**：非目录约定，实为 `%profile.key` 前缀键解析——无前缀键透传、`%` 键无 `.` 跳过（上游 `pos < 0 return` 实态）、候选键按构造期逆序 profile 列表前向探测（= **后列 profile 胜**）；每 source 独立解析（getConfigValues 纯函数面），合并由 Composite 承载。
- **注入 loader**：`PropsLoader`/`TextLoader` trait（上游 IConfigSourceLoader 投影）——文件 IO 全注入、stub 可测试；`JsonPropsLoader` 经 nop-serialization json 值域解析（上游 JsonTool.parseBean 实态投影，Draft Review「复用 nop-serialization」裁决）。
- **PropsFileConfigSource/KeyFileConfigSource**：paths 按序加载、同键后路径覆盖（上游 putAll/put 实态；key-file 重复告警 = 宿主日志降级）；`reload` = 显式重载契约。
- **ConfigError** suberror `ELoadFailed(path, msg)`（上游 ConfigErrors 聚合形态最小子集）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 覆盖序 | CompositeConfigSource 逆序 putAll / 前向首中 | 同语义（先列者胜）双向钉定 | 保真（约束①） |
| profile 解析 | %profile.key 前缀键 + 逆序 profile 列表 | 同语义（后列胜、透传、每 source 独立） | 保真（约束②） |
| profile 目录约定 | ConfigStarter 应用配置目录发现 | 不落（starter 面） | 降级声明 |
| 文件 IO | FileResource/NIO 直读 | 注入 PropsLoader/TextLoader | 保真（契约注入化；stub 可测试） |
| props 解析 | JsonTool.parseBean(JObject) | nop-serialization json 值域解析 | 保真（值域收敛） |
| 定期 refresh | refreshInterval 定时重载 | 显式 reload 契约 | 降级（OS/定时 = 宿主） |
| OS 文件 watch | 宿主 WatchService | 不落 | 降级（宿主） |
| Env/SysProperty/Jdbc/Router 源 | 专用 loader 族 | 不落（宿主环境/router 面） | 降级声明 |
| hasProfilePrefixedVars 优化 | 跳过包装避免复制 | 未落（解析恒走全量） | 语义不变、性能优化面不落 |
